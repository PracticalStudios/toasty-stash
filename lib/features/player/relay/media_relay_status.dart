part of 'media_relay.dart';

/// A router that can ask the server how it answers a media URL, without
/// reading the body (the player's error text never carries the HTTP
/// status).
abstract interface class UpstreamStatusRouter {
  /// HTTP status of a one-byte GET of [upstream] (same key and proxy-header
  /// rules as the player's requests), or null when no answer came (network
  /// error, relay closed, a redirect off the session origin, or no answer
  /// within [upstreamStatusTimeout]). Redirects are followed only while
  /// they stay on the session origin; the body is never read.
  Future<int?> upstreamStatus(Uri upstream);
}

/// Overall time limit of [UpstreamStatusRouter.upstreamStatus].
const Duration upstreamStatusTimeout = Duration(seconds: 5);

/// Replaces [upstreamStatusTimeout] when set, so tests need not wait 5 s.
/// Production code never sets it; a test that sets it resets it to null.
@visibleForTesting
Duration? debugUpstreamStatusTimeout;

/// Closes [res] without reading its body: the socket is detached from the
/// client and destroyed. Safe to call more than once for the same response.
/// Used for every body of the relay nobody reads (redirect hops, HEAD
/// answers, error pages) and for a response that arrives after its caller's
/// time limit (CORE-04).
Future<void> _closeUnread(HttpClientResponse res) =>
    _closing[res] ??= _detachAndDestroy(res);

final Expando<Future<void>> _closing = Expando<Future<void>>('closeUnread');

Future<void> _detachAndDestroy(HttpClientResponse res) async {
  try {
    (await res.detachSocket()).destroy();
  } catch (_) {
    // The connection is already gone.
  }
}

/// [UpstreamStatusRouter.upstreamStatus] on the calling isolate.
extension _RelayCoreStatus on _RelayCore {
  Future<int?> upstreamStatus(Uri upstream) async {
    if (_closed) return null;
    return _withHeadersDeadline<int?>(
      limit: debugUpstreamStatusTimeout ?? upstreamStatusTimeout,
      send: (track, got) => _statusOf(upstream, track, got),
      onTimeout: () => null,
    );
  }

  Future<int?> _statusOf(
    Uri upstream,
    void Function(HttpClientRequest r) track,
    void Function(HttpClientResponse res) got,
  ) async {
    try {
      final _Upstream up = await _send(
        'GET',
        upstream,
        const <String, String>{HttpHeaders.rangeHeader: 'bytes=0-0'},
        onRequest: track,
        onResponse: got,
        sessionHopsOnly: true,
      );
      final int status = up.response.statusCode;
      // Close without reading: a server that ignores Range would otherwise
      // send the whole file.
      await _closeUnread(up.response);
      return status;
    } catch (_) {
      return null;
    }
  }
}
