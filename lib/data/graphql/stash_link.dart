import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:champ/core/logging.dart';
import 'package:champ/data/connection/proxy_settings.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

/// Context entry carrying the target URL of a GraphQL request.
///
/// [ApiKeyOriginLink] reads it to decide whether the `ApiKey` header may be
/// attached: the request URL's origin (`scheme://host:port`) must match the
/// link's allowed-origin set. When the entry is absent, the link's configured
/// endpoint is used as the request URL.
class StashRequestUrl extends ContextEntry {
  const StashRequestUrl(this.url);

  final Uri url;

  @override
  List<Object?> get fieldsForEquality => [url];
}

/// Origin-scoped authentication link (SECURITY-PRIVACY §2, ADR-04).
///
/// Forwards every request downstream. When the request URL's origin exactly
/// matches an allowed origin, the `ApiKey` header is (re)set to the current
/// key from [apiKeyProvider]. Otherwise any `ApiKey` header attached to the
/// request is stripped and a redacted warning is logged — the key is never
/// sent to a cross-origin request.
///
/// The server's reverse-proxy headers ([proxyHeaders], D115) follow the
/// same rule, checked by [ProxyHeaders.forUrl] against the one origin they
/// were saved for: set on a match, stripped from any other request.
///
/// Origins compare by scheme, host and port only: scheme and host are
/// lowercased, default ports are filled in (http 80, https 443), IPv6 hosts
/// are compared by address, and path / trailing slash are ignored. Only
/// `http` / `https` origins with a host are accepted; anything else throws
/// [ArgumentError] at construction. A request URL without a host never
/// receives the key.
class ApiKeyOriginLink extends Link {
  ApiKeyOriginLink({
    required this.endpoint,
    required this.apiKeyProvider,
    required Set<String> allowedOrigins,
    this.proxyHeaders = ProxyHeaders.none,
    RedactingLogger? log,
  })  : _log = log ?? logger,
        _allowedOrigins = <String>{
          _requireOrigin(endpoint, 'endpoint'),
          for (final origin in allowedOrigins)
            _requireOrigin(_parse(origin), 'allowedOrigins'),
        };

  /// Configured Stash server endpoint; also the default request URL.
  final Uri endpoint;

  /// Supplies the current API key for each request.
  final String Function() apiKeyProvider;

  /// The server's proxy headers, bound to its origin.
  final ProxyHeaders proxyHeaders;

  final RedactingLogger _log;

  final Set<String> _allowedOrigins;

  @override
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    final requestUrl =
        request.context.entry<StashRequestUrl>()?.url ?? endpoint;
    final origin = originOf(requestUrl);
    var outgoing = request;

    if (origin != null && _allowedOrigins.contains(origin)) {
      final key = apiKeyProvider();
      outgoing = outgoing.updateContextEntry<HttpLinkHeaders>((headers) {
        final retained = _withoutSecrets(headers?.headers ?? const {});
        return HttpLinkHeaders(
          headers: <String, String>{
            ...retained,
            ...proxyHeaders.forUrl(requestUrl),
            'ApiKey': key,
          },
        );
      });
    } else {
      final attached = outgoing.context.entry<HttpLinkHeaders>()?.headers;
      final Set<String> secret = _secretNames;
      if (attached != null &&
          attached.keys.any((name) => secret.contains(name.toLowerCase()))) {
        outgoing = outgoing.updateContextEntry<HttpLinkHeaders>((headers) =>
            HttpLinkHeaders(
                headers: _withoutSecrets(headers?.headers ?? const {})));
      }
      _log.warn(_log.redact(
        'ApiKeyOriginLink: ApiKey withheld and stripped for disallowed origin '
        '${origin ?? '<no host>'} (url: $requestUrl)',
      ));
    }

    yield* forward!(outgoing);
  }

  /// Normalized origin `scheme://host:port` of [url], or null when [url] is
  /// not an `http` / `https` URL with a host.
  static String? originOf(Uri url) {
    final scheme = url.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return null;
    final host = url.host.toLowerCase();
    if (host.isEmpty) return null;
    final port = url.hasPort ? url.port : (scheme == 'https' ? 443 : 80);
    return '$scheme://${_hostKey(host)}:$port';
  }

  /// IPv6 hosts compare by address bytes, so `[::1]` and
  /// `[0:0:0:0:0:0:0:1]` are the same origin.
  static String _hostKey(String host) {
    if (!host.contains(':')) return host;
    final address = InternetAddress.tryParse(host);
    if (address == null || address.type != InternetAddressType.IPv6) {
      return '[$host]';
    }
    final bytes = address.rawAddress;
    final groups = <String>[
      for (var i = 0; i < bytes.length; i += 2)
        ((bytes[i] << 8) | bytes[i + 1]).toRadixString(16),
    ];
    return '[${groups.join(':')}]';
  }

  static Uri _parse(String origin) {
    final uri = Uri.tryParse(origin.trim());
    if (uri == null) {
      throw ArgumentError.value(origin, 'allowedOrigins', 'not a valid URL');
    }
    return uri;
  }

  static String _requireOrigin(Uri url, String name) {
    final origin = originOf(url);
    if (origin == null) {
      throw ArgumentError.value(
          url.toString(), name, 'must be an http/https URL with a host');
    }
    return origin;
  }

  /// `apikey` plus the proxy header names, lowercased.
  Set<String> get _secretNames => <String>{'apikey', ...proxyHeaders.lowerNames};

  Map<String, String> _withoutSecrets(Map<String, String> headers) {
    final Set<String> secret = _secretNames;
    return <String, String>{
      for (final entry in headers.entries)
        if (!secret.contains(entry.key.toLowerCase())) entry.key: entry.value,
    };
  }
}
