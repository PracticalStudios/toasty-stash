// Key-scoped side-file downloads of the loopback relay (captions, sprite
// sheets) on the calling isolate: the same key and redirect rules as a
// relayed player request, an overall deadline for the headers, and the
// closing of every body nobody reads. Player traffic is served by
// `media_relay.dart`, the missing-file probe by `media_relay_status.dart`.
part of 'media_relay.dart';

/// Overall time limit of [MediaRouter.fetch] up to the headers of the final
/// hop of its redirect chain: a side file is small and a user does not wait
/// longer than this for one, so a server that accepts the request and then
/// says nothing must not hold the caller (a caption selection, a scrubber
/// sheet) forever. The body that follows is bounded by `maxBytes` instead of
/// the clock — a slow but steady sheet still arrives.
const Duration fetchHeadersTimeout = Duration(seconds: 15);

/// Replaces [fetchHeadersTimeout] when set, so tests need not wait 15 s.
/// Production code never sets it; a test that sets it resets it to null.
@visibleForTesting
Duration? debugFetchHeadersTimeout;

/// Test hook: when set, every TCP connect of the side-fetch client (the
/// client built in `media_relay.dart` for [MediaRouter] on the calling
/// isolate) waits this long before it starts, so a test can push the
/// connect, and with it the headers deadline, past its limit without TLS.
/// It is read once, when that client is created. Production code never sets
/// it (null: the client is left exactly as `createIoHttpClient` built it).
/// The worker isolate's client (`media_relay_worker.dart`, player traffic)
/// is not affected: a top-level variable does not cross into the isolate.
@visibleForTesting
Duration? debugConnectDelay;

/// Applies [debugConnectDelay] to [client] by installing a connection factory
/// that waits first. A direct https connect gets a [SecureSocket] verified
/// with the same [trust] rule as `createIoHttpClient`; a connect through a
/// proxy gets a plain socket to the proxy, because the client then runs the
/// CONNECT tunnel and TLS itself. Returns [client] unchanged when the hook is
/// null.
HttpClient _applyDebugConnectDelay(
  HttpClient client,
  CertificateTrustHook trust,
) {
  final Duration? delay = debugConnectDelay;
  if (delay == null) return client;
  client.connectionFactory =
      (Uri uri, String? proxyHost, int? proxyPort) async {
        await Future<void>.delayed(delay);
        if (proxyHost != null) {
          return Socket.startConnect(proxyHost, proxyPort ?? uri.port);
        }
        if (uri.isScheme('https')) {
          final String host = uri.host;
          return SecureSocket.startConnect(
            host,
            uri.port,
            onBadCertificate: (X509Certificate cert) =>
                trust.trustsRejectedCertificate(
                  CertificateInfo.fromX509(cert, host, uri.port),
                ),
          );
        }
        return Socket.startConnect(uri.host, uri.port);
      };
  return client;
}

/// The headers deadline shared by [_RelayFetch.fetch] and
/// `_RelayCoreStatus.upstreamStatus`: one clock of [limit] for the whole
/// redirect chain that [send] runs, up to the headers of its final hop.
///
/// [send] gets the `track` and `got` callbacks to pass on to `_send`. A hop
/// opened after the limit (its connect or TLS handshake outlasted it) is
/// aborted at once. When the limit passes, the hop still open is
/// aborted (or, if its headers are in, its socket is closed) and the answer
/// is [onTimeout]'s. Errors of [send] itself are left to the caller.
Future<T> _withHeadersDeadline<T>({
  required Duration limit,
  required Future<T> Function(
    void Function(HttpClientRequest r) track,
    void Function(HttpClientResponse res) got,
  ) send,
  required T Function() onTimeout,
}) {
  HttpClientRequest? open;
  HttpClientResponse? arrived;
  bool timedOut = false;
  void track(HttpClientRequest r) {
    open = r;
    arrived = null;
    // A hop opened after the time limit is aborted at once.
    if (timedOut) r.abort();
  }

  void got(HttpClientResponse res) {
    arrived = res;
    // Defense in depth: abort() at the limit normally keeps a late response
    // from ever reaching here (dart:io completes it with an error). If one
    // does, close its connection at once.
    if (timedOut) unawaited(_closeUnread(res));
  }

  return send(track, got).timeout(
    limit,
    onTimeout: () {
      timedOut = true;
      // Headers still pending: abort() closes the connection. Headers
      // already in (abort() then does nothing): close the socket.
      open?.abort();
      final HttpClientResponse? res = arrived;
      if (res != null) unawaited(_closeUnread(res));
      return onTimeout();
    },
  );
}

/// Side-file downloads of the relay core (main isolate).
extension _RelayFetch on _RelayCore {
  /// Downloads the side file [upstream] (captions, sprite sheets) with the
  /// key and redirect rules of a relayed player request, at most [maxBytes].
  ///
  /// The redirect chain must have the headers of its final hop within
  /// [fetchHeadersTimeout]; one that does not has its connection closed and
  /// answers a [TimeoutFailure] — a stall is never reported as a missing
  /// file, which only HTTP 404 says.
  Future<Result<Uint8List>> fetch(Uri upstream, int maxBytes) async {
    if (_closed) return const Err<Uint8List>(CancelledFailure());
    try {
      final _Upstream up = await _withHeadersDeadline<_Upstream>(
        limit: debugFetchHeadersTimeout ?? fetchHeadersTimeout,
        send: (track, got) => _send(
          'GET',
          upstream,
          const <String, String>{},
          onRequest: track,
          onResponse: got,
        ),
        onTimeout: () => throw const _Stalled(),
      );
      final int status = up.response.statusCode;
      if (status != HttpStatus.ok) {
        // The error page's body is not needed: close it unread.
        await _closeUnread(up.response);
        return Err<Uint8List>(MediaSourceFailure('Media file answered HTTP $status'));
      }
      return Ok<Uint8List>(await _RelayCore._readAll(up.response, maxBytes));
    } on _Stalled {
      return const Err<Uint8List>(TimeoutFailure('Media file timed out'));
    } on _TooLarge {
      return const Err<Uint8List>(MediaSourceFailure('Media file is too large'));
    } catch (e) {
      if (_closed) return const Err<Uint8List>(CancelledFailure());
      return Err<Uint8List>(MediaSourceFailure('Media file could not be fetched', e.runtimeType));
    }
  }
}
