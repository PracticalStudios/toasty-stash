import 'dart:async';

import 'package:gql/language.dart' show parseString;
import 'package:http/http.dart' as http;

import '../../core/logging.dart';
import '../graphql/stash_client.dart' show NoRedirectHttpClient;
import '../media/media_url.dart';
import 'proxy_settings.dart';
import 'raw_graphql.dart';
import 'server_address.dart';
import 'subscription_probe.dart';
import 'tls_trust.dart';

/// What the proxy lets through besides queries (D115 "Test connection"):
/// a thumbnail and the live-updates socket.
class ProxyReach {
  const ProxyReach({this.mediaStatus, this.liveUpdates = true});

  /// HTTP status of a refused thumbnail; null when it loaded or there was
  /// nothing to try (an empty library).
  final int? mediaStatus;

  /// The WebSocket for live Jobs and Logs opened.
  final bool liveUpdates;

  bool get mediaBlocked => mediaStatus != null;
}

const String _oneSceneQuery =
    'query ProxyReachScene { findScenes(filter: {per_page: 1}) '
    '{ scenes { paths { screenshot } } } }';

/// After a connection worked (D246 Q4: on every setup, with or without a
/// proxy or Advanced values): fetches one thumbnail and
/// opens the live-updates socket with the same headers, so a proxy that
/// lets only `/graphql` through is caught while the user is still on the
/// setup screen. Read-only: one `findScenes` (1 scene), one image GET
/// (headers only; the body is dropped) and one WebSocket handshake.
Future<ProxyReach> checkProxyReach({
  required ServerAddress address,
  required ProxyHeaders proxyHeaders,
  required ServerHttpClientFactory httpClientFactory,
  String? apiKey,
  String? trustedCertSha256,
  SubscriptionProbe probe = const WebSocketSubscriptionProbe(),
  Duration timeout = const Duration(seconds: 10),
}) async {
  final bool live = await probe.webSocketReachable(
    address,
    apiKey: apiKey,
    trustedCertSha256: trustedCertSha256,
    proxyHeaders: proxyHeaders,
  );
  final http.Client client = NoRedirectHttpClient(
    httpClientFactory(trust: trustFor(address.base, trustedCertSha256)),
  );
  final MediaUrlResolver media = MediaUrlResolver(address);
  Map<String, String> headersFor(Uri url) => <String, String>{
    ...proxyHeaders.forUrl(url),
    if (apiKey != null && apiKey.isNotEmpty && media.isSessionOrigin(url))
      'ApiKey': apiKey,
  };
  try {
    final RawGraphQLResponse r = await postGraphQL(
      client: client,
      endpoint: address.graphqlEndpoint,
      document: parseString(_oneSceneQuery),
      headers: headersFor(address.graphqlEndpoint),
      timeout: timeout,
    );
    final Object? scenes = (r.data?['findScenes'] as Map<String, dynamic>?)?[
        'scenes'];
    final Object? first =
        scenes is List && scenes.isNotEmpty ? scenes.first : null;
    final Object? paths = first is Map ? first['paths'] : null;
    final Uri? image = media.resolveUri(
      paths is Map ? paths['screenshot'] as String? : null,
    );
    if (image == null) return ProxyReach(liveUpdates: live);
    // One hop, redirects off: a proxy's login page elsewhere counts as
    // blocked, and no header ever leaves the server's origin.
    final http.Request get = http.Request('GET', image)
      ..followRedirects = false
      ..headers.addAll(headersFor(image));
    final http.StreamedResponse got = await client.send(get).timeout(timeout);
    unawaited(got.stream.listen(null, onError: (Object _) {}).cancel());
    return ProxyReach(
      mediaStatus: got.statusCode == 200 ? null : got.statusCode,
      liveUpdates: live,
    );
  } catch (e) {
    // The query itself worked moments ago; a failure here says nothing
    // new about the proxy, so it is not reported as blocked.
    logger.warn('Proxy reach check failed: ${e.runtimeType}');
    return ProxyReach(liveUpdates: live);
  } finally {
    client.close();
  }
}
