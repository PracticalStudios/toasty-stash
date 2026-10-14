// Small types of the loopback relay (moved out of `media_relay.dart` to
// keep it under the 800-line rule): the upstream hop record, the header
// lists passed through, and the relay's internal exceptions.
part of 'media_relay.dart';

/// One upstream request made by the relay (diagnostics and tests). Carries
/// the origin and path only, never headers or the key.
class RelayHop {
  const RelayHop({
    required this.method,
    required this.origin,
    required this.path,
    required this.status,
    required this.keyAttached,
    required this.redirected,
    this.proxyHeadersAttached = false,
  });

  final String method;

  /// `scheme://host:port` of the upstream request.
  final String origin;
  final String path;
  final int status;

  /// Whether the ApiKey header was sent on this hop.
  final bool keyAttached;

  /// Whether the server's proxy headers (D115) were sent on this hop.
  final bool proxyHeadersAttached;

  /// Whether this hop answered with a redirect the relay followed.
  final bool redirected;

  @override
  String toString() => '$method $origin$path -> $status '
      'key=${keyAttached ? 'attached' : 'none'}'
      '${proxyHeadersAttached ? ' proxy=attached' : ''}'
      '${redirected ? ' (redirect)' : ''}';
}

/// Request headers forwarded from the player to upstream. Everything else
/// (cookies, any header the player might add) is dropped.
const List<String> _forwardRequestHeaders = <String>[
  HttpHeaders.rangeHeader,
  HttpHeaders.ifRangeHeader,
  HttpHeaders.acceptHeader,
  HttpHeaders.userAgentHeader,
  HttpHeaders.acceptLanguageHeader,
];

/// Response headers copied back to the player.
const List<String> _forwardResponseHeaders = <String>[
  HttpHeaders.contentTypeHeader,
  HttpHeaders.contentRangeHeader,
  HttpHeaders.acceptRangesHeader,
  HttpHeaders.lastModifiedHeader,
  HttpHeaders.etagHeader,
  HttpHeaders.cacheControlHeader,
  HttpHeaders.expiresHeader,
];

class _Upstream {
  _Upstream(this.response, this.url);
  final HttpClientResponse response;
  final Uri url;
}

class _TooManyRedirects implements Exception {
  const _TooManyRedirects();
}

class _BadRedirect implements Exception {
  const _BadRedirect();
}

/// A redirect off the session origin that the caller refused to follow.
class _ForeignHop implements Exception {
  const _ForeignHop();
}

class _TooLarge implements Exception {
  const _TooLarge();
}

/// The headers of a [MediaRouter.fetch]'s last hop did not come within
/// [fetchHeadersTimeout] (CORE-04).
class _Stalled implements Exception {
  const _Stalled();
}
