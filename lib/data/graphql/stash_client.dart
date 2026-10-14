import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:champ/core/logging.dart';
import 'package:champ/data/connection/proxy_settings.dart';
import 'package:champ/data/graphql/foreground_traffic.dart';
import 'package:champ/data/graphql/request_abort.dart';
import 'package:champ/data/graphql/stash_link.dart';
import 'package:champ/data/repos/feed_index_page_mapper.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;

/// Builds the authenticated GraphQL client for one server session
/// (ARCHITECTURE-FLUTTER §1/§5, ADR-04, SECURITY-PRIVACY §2).
///
/// [ApiKeyOriginLink] is prepended to [HttpLink] so the `ApiKey` header is
/// attached only for origins in [allowedOrigins] plus the [endpoint] origin
/// itself; the server's reverse-proxy headers ([proxyHeaders], D115) go
/// only to their own origin. [httpClient] carries the server's certificate trust hook (A5);
/// closing it aborts the session's in-flight requests. It is wrapped in
/// [NoRedirectHttpClient] so a redirect can never carry the `ApiKey` to
/// another origin, and in [RequestAbortHttpClient] so a request carrying a
/// [RequestAbortToken] is aborted when that token is (D88.8).
///
/// [compatLink] (the session's `SchemaCompatLink`, D31) runs first, so the
/// documents and variables adapted to the server's schema are what the
/// auth link and the HTTP link see.
///
/// ADR-04 keeps the normalized cache off in v1: objects are never keyed by
/// id, reads default to network-only and writes to no-cache.
///
/// WebSocketLink is intentionally not part of this boundary yet: subscriptions
/// (`jobsSubscribe`, `loggingSubscribe`) with their polling fallback are
/// wired in a later packet — see GRAPHQL-OPERATIONS-MATRIX §Subscriptions.
/// How long one query may take, end to end (CAP-2). graphql's own default
/// is 5 s and it counts the time a request waits in the link chain: on a
/// first launch every read waits for the session's schema probe (`version`
/// plus a ~40–120 KB introspection), which on a slow or busy device took
/// longer, so reads that the server did answer failed as timeouts and Home
/// said "You're offline". An unreachable host still fails fast on the
/// connect timeout (10 s, `createServerHttpClient`).
const Duration stashQueryTimeout = Duration(seconds: 30);

GraphQLClient createStashClient({
  required Uri endpoint,
  required String Function() apiKeyProvider,
  required Set<String> allowedOrigins,
  ProxyHeaders proxyHeaders = ProxyHeaders.none,
  http.Client? httpClient,
  RedactingLogger? log,
  Link? compatLink,
  HttpResponseDecoder responseDecoder = decodeStashResponse,
  ForegroundTraffic? foreground,
  Set<String> backgroundOperations = const <String>{},
}) {
  final authLink = ApiKeyOriginLink(
    endpoint: endpoint,
    apiKeyProvider: apiKeyProvider,
    allowedOrigins: allowedOrigins,
    proxyHeaders: proxyHeaders,
    log: log,
  );

  return GraphQLClient(
    link: Link.from([
      if (foreground != null)
        ForegroundTrafficLink(foreground, background: backgroundOperations),
      ?compatLink,
      authLink,
      RequestAbortLink(),
      HttpLink(
        endpoint.toString(),
        httpClient: stashHttpChain(httpClient ?? http.Client(), proxyHeaders),
        httpResponseDecoder: responseDecoder,
      ),
    ]),
    cache: GraphQLCache(dataIdFromObject: (Map<String, dynamic> _) => null),
    queryRequestTimeout: stashQueryTimeout,
    defaultPolicies: DefaultPolicies(
      query: Policies(fetch: FetchPolicy.networkOnly),
      watchQuery: Policies(fetch: FetchPolicy.networkOnly),
      mutate: Policies(fetch: FetchPolicy.noCache),
      watchMutation: Policies(fetch: FetchPolicy.noCache),
      subscribe: Policies(fetch: FetchPolicy.noCache),
    ),
  );
}

/// Forces `followRedirects = false` on every request (SECURITY-PRIVACY §2):
/// a redirect response is returned as-is instead of being followed, so
/// request headers such as `ApiKey` never reach the redirect target.
/// Closing it closes the wrapped client.
class NoRedirectHttpClient extends http.BaseClient {
  NoRedirectHttpClient(this._inner);

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.followRedirects = false;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

/// The HTTP client chain under the session's GraphQL link: redirects off
/// ([NoRedirectHttpClient]), the proxy-headers-sent marker
/// ([ProxySentMarkClient], D115 review L3) and request aborts
/// ([RequestAbortHttpClient], D88.8) over [inner]. Separate so the wiring
/// can be checked on its own.
http.Client stashHttpChain(http.Client inner, ProxyHeaders proxyHeaders) =>
    NoRedirectHttpClient(
      ProxySentMarkClient(RequestAbortHttpClient(inner), proxyHeaders),
    );

/// Local-only response header set by [ProxySentMarkClient]: the request
/// carried the server's reverse-proxy headers (D115). Never sent anywhere;
/// the failure mapper reads it to tell a proxy's refusal from Stash's.
const String kProxyHeadersSentMarker = 'x-champ-proxy-headers-sent';

/// Marks each answer to a request that carried [proxyHeaders] (by exact
/// name, on their own origin) with [kProxyHeadersSentMarker], so "proxy
/// headers were sent" is known, not guessed from header names. The body
/// stream is passed through untouched; closing closes the wrapped client.
class ProxySentMarkClient extends http.BaseClient {
  ProxySentMarkClient(this._inner, this.proxyHeaders);

  final http.Client _inner;
  final ProxyHeaders proxyHeaders;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.StreamedResponse r = await _inner.send(request);
    final Set<String> names = proxyHeaders.lowerNames;
    final bool sent = names.isNotEmpty &&
        proxyHeaders.appliesTo(request.url) &&
        request.headers.keys.any((String n) => names.contains(n.toLowerCase()));
    // A server can't set the marker itself (review R2-I1): any copy in
    // its answer is dropped, and it is added only when headers were sent.
    final bool spoofed = r.headers.keys.any(
      (String n) => n.toLowerCase() == kProxyHeadersSentMarker,
    );
    if (!sent && !spoofed) return r;
    return http.StreamedResponse(
      r.stream,
      r.statusCode,
      contentLength: r.contentLength,
      request: r.request,
      headers: <String, String>{
        for (final MapEntry<String, String> e in r.headers.entries)
          if (e.key.toLowerCase() != kProxyHeadersSentMarker) e.key: e.value,
        if (sent) kProxyHeadersSentMarker: '1',
      },
      isRedirect: r.isRedirect,
      persistentConnection: r.persistentConnection,
      reasonPhrase: r.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();
}

/// Answers at least this big are decoded off the UI isolate.
const int stashOffIsolateDecodeBytes = 32 * 1024;

final Converter<List<int>, Object?> _utf8Json = const Utf8Decoder().fuse(
  const JsonDecoder(),
);

Map<String, dynamic>? _decode(Uint8List bytes) =>
    _utf8Json.convert(bytes) as Map<String, dynamic>?;

/// Decodes a GraphQL answer (repair r1, P2-4): small ones inline, large
/// ones (a For you build chunk of 250 scenes is ≈ 200 KB, a browse page
/// ≈ 50–150 KB) in a short-lived isolate, so the one long synchronous
/// `jsonDecode` slice never runs on the UI isolate. The decoded map comes
/// back by `Isolate.exit` (moved, not copied); the bytes are copied once
/// on the way in (a memcpy, ≈ 0.1 ms per 200 KB).
///
/// First-load fix: a large For you index page (an operation in
/// [feedIndexPageMappers]) is also MAPPED in that isolate: only the
/// finished page comes back, with a small stand-in `data` map that
/// graphql passes through and [stashMappedPage] finds the page by. When
/// the mapper declines (any shape difference), the full decoded answer
/// comes back as before.
FutureOr<Map<String, dynamic>?> decodeStashResponse(http.Response response) {
  final Uint8List bytes = response.bodyBytes;
  if (bytes.length < stashOffIsolateDecodeBytes) return _decode(bytes);
  final FeedMappedPage? Function(Map<String, dynamic>)? mapper =
      feedIndexPageMappers[_operationOf(response)];
  if (mapper == null) {
    return Isolate.run(() => _decode(bytes), debugName: 'stash-json');
  }
  return Isolate.run(
    () => _decodeAndMap(bytes, mapper),
    debugName: 'stash-json-map',
  ).then(((Map<String, dynamic>?, Object?) r) {
    final (Map<String, dynamic>? body, Object? page) = r;
    final Object? data = body?['data'];
    if (page != null && data is Map<String, dynamic>) _mapped[data] = page;
    return body;
  });
}

(Map<String, dynamic>?, Object?) _decodeAndMap(
  Uint8List bytes,
  FeedMappedPage? Function(Map<String, dynamic>) mapper,
) {
  final Map<String, dynamic>? body = _decode(bytes);
  final FeedMappedPage? m = body == null ? null : mapper(body);
  if (m == null) return (body, null);
  return (<String, dynamic>{'data': m.stub}, m.page);
}

/// Pages mapped by [decodeStashResponse], by the stand-in `data` map that
/// carried them through graphql (weak: gone with the answer).
final Expando<Object> _mapped = Expando<Object>('stash mapped page');

/// The page [decodeStashResponse] mapped off the UI isolate for this
/// answer's `data`, or null (then [data] is the full answer). Throws
/// [StateError] for a stand-in whose page is gone: an index walk must
/// fail there, not read an empty page as the end of the library.
Object? stashMappedPage(Map<String, dynamic> data) {
  final Object? page = _mapped[data];
  if (page == null && data[feedMappedPageMarker] == true) {
    throw StateError('Index page mapped off the UI isolate was lost');
  }
  return page;
}

/// The GraphQL operation name of [response]'s request (the JSON body
/// carries `"operationName":"<name>"`); null when it cannot be read. Only
/// names with a mapper are looked for, so a body is scanned once per
/// mapper at most (the request text, ≈ 1–2 KB).
String? _operationOf(http.Response response) {
  final http.BaseRequest? req = response.request;
  if (req is! http.Request) return null;
  final String body;
  try {
    body = req.body;
  } on Object {
    return null;
  }
  for (final String op in feedIndexPageMappers.keys) {
    if (body.contains('"operationName":"$op"')) return op;
  }
  return null;
}
