import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Redirect status codes the loader follows by hand.
const Set<int> kRedirectStatusCodes = <int>{301, 302, 303, 307, 308};

/// Most redirect hops one fetch may follow before it fails.
const int kMaxRedirectHops = 5;

/// No final response headers within the first-byte limit given to
/// [getWithScopedRedirects] (the whole redirect chain counts).
class FirstByteTimeoutException extends TimeoutException {
  FirstByteTimeoutException(Duration limit)
    : super('No answer from the image server', limit);
}

/// The body arrived slower than the throughput floor given to
/// [getWithScopedRedirects].
class TransferTooSlowException extends TimeoutException {
  TransferTooSlowException(Duration window)
    : super('Image transfer too slow', window);
}

/// The redirect chain itself is broken (too many hops, no `Location`, a
/// non-http(s) target): deterministic, not a connection failure.
class RedirectException extends http.ClientException {
  RedirectException(super.message, [super.uri]);
}

/// A response body went over the byte cap given to
/// [getWithScopedRedirects]; the download was stopped at the cap.
class ResponseTooLargeException extends http.ClientException {
  ResponseTooLargeException(int maxBytes, [Uri? uri])
    : super('Response larger than $maxBytes bytes', uri);
}

/// GET [url] with redirects followed by hand (SECURITY-PRIVACY §2,
/// ADR-08 Amendment 1): every request is sent with
/// `followRedirects = false`, and [headersFor] is asked again for each hop,
/// so a header such as `ApiKey` is only ever attached to a URL the caller
/// allows (the session origin). dart:io's own redirect handling would copy
/// every non-standard header to the redirect target.
///
/// Bounds (R07), each optional:
/// * [timeout]: end-to-end deadline over every hop, headers and body;
/// * [idleTimeout]: longest wait for response headers or for the next body
///   chunk (a server that accepts and then stalls);
/// * [maxBytes]: the body is streamed and the download stopped as soon as
///   it passes this many bytes (or at once when `Content-Length` says so),
///   so memory stays O(maxBytes) whatever the server sends;
/// * [abort]: completing it cancels the request (obsolete work);
/// * [firstByteTimeout]: longest wait for the FINAL response headers,
///   counted over the whole redirect chain (media rework R7); while it is
///   set, [idleTimeout] applies to the body only;
/// * [floorBytes] / [floorWindow]: throughput floor; fewer than
///   min([floorBytes], bytes still to come now) in any sliding [floorWindow]
///   after the headers fails with [TransferTooSlowException] (checked once
///   a second, so fake clocks drive it).
///
/// A non-2xx, non-redirect answer is returned with an EMPTY body (its body
/// is never read), so its status is never hidden behind the size cap
/// (status before size). [onProgress] hears every body chunk (bytes so far
/// and the `Content-Length`, if sent).
///
/// With [onChunk] the body is handed over chunk by chunk as it arrives
/// (a download written to a file) instead of being kept: the response's
/// body is then empty and memory stays O(chunk).
///
/// Every bound fails the call AND aborts the underlying request
/// ([http.AbortableRequest]), so nothing keeps downloading behind a
/// timed-out future. Redirect bodies are not read at all (the stream is
/// cancelled), so an unfinished redirect body never holds a hop.
///
/// Throws [http.ClientException] after [maxHops] redirects, on a redirect
/// without a usable `Location`, or on a redirect to a non-http(s) URL;
/// [TimeoutException] past a deadline; [ResponseTooLargeException] over
/// [maxBytes]; [http.RequestAbortedException] when [abort] completes.
Future<http.Response> getWithScopedRedirects(
  http.Client client,
  Uri url, {
  required Future<Map<String, String>> Function(Uri url) headersFor,
  int maxHops = kMaxRedirectHops,
  Duration? timeout,
  Duration? idleTimeout,
  int? maxBytes,
  Future<void>? abort,
  void Function(List<int> chunk)? onChunk,
  Duration? firstByteTimeout,
  int? floorBytes,
  Duration floorWindow = const Duration(seconds: 20),
  void Function(int received, int? contentLength)? onProgress,
}) async {
  final _Guard guard = _Guard(
    url,
    timeout,
    idleTimeout,
    abort,
    firstByte: firstByteTimeout,
  );
  try {
    Uri current = url;
    for (int hop = 0; ; hop++) {
      final Map<String, String> headers = await guard.race(headersFor(current));
      final http.Request request =
          http.AbortableRequest('GET', current, abortTrigger: guard.trigger)
            ..followRedirects = false
            ..headers.addAll(headers);
      if (firstByteTimeout == null) guard.kick();
      final http.StreamedResponse response = await guard.race(
        client.send(request),
        onLate: _discard,
      );
      if (!kRedirectStatusCodes.contains(response.statusCode)) {
        guard.headersArrived();
        if (response.statusCode < 200 || response.statusCode > 299) {
          // Status before size: an error answer is never read.
          _discard(response);
          return http.Response.bytes(
            Uint8List(0),
            response.statusCode,
            request: response.request,
            headers: response.headers,
            isRedirect: response.isRedirect,
            persistentConnection: response.persistentConnection,
            reasonPhrase: response.reasonPhrase,
          );
        }
        final int? length = response.contentLength;
        if (maxBytes != null && length != null && length > maxBytes) {
          _discard(response);
          throw ResponseTooLargeException(maxBytes, current);
        }
        final Uint8List body = await _readBody(
          response,
          guard,
          maxBytes,
          current,
          onChunk,
          floorBytes == null ? null : _Floor(floorBytes, floorWindow, length),
          onProgress,
        );
        return http.Response.bytes(
          body,
          response.statusCode,
          request: response.request,
          headers: response.headers,
          isRedirect: response.isRedirect,
          persistentConnection: response.persistentConnection,
          reasonPhrase: response.reasonPhrase,
        );
      }
      // Never wait for a redirect body: drop it.
      _discard(response);
      guard.rest();
      final String? location = response.headers['location'];
      if (location == null || location.trim().isEmpty) {
        throw RedirectException(
          'HTTP ${response.statusCode} without Location',
          current,
        );
      }
      if (hop + 1 > maxHops) {
        throw RedirectException('Too many redirects', url);
      }
      final Uri next = current.resolve(location.trim());
      if (!(next.isScheme('http') || next.isScheme('https'))) {
        throw RedirectException('Redirect to an unsupported scheme', current);
      }
      current = next;
    }
  } finally {
    guard.close();
  }
}

/// Cancels [r]'s body stream without reading it.
void _discard(http.StreamedResponse r) {
  unawaited(r.stream.listen(null, onError: (Object _) {}).cancel());
}

/// Streams [r]'s body with the idle deadline re-armed on every chunk and
/// the byte cap checked as it grows. O(body) compute, O(min(body, cap))
/// memory.
Future<Uint8List> _readBody(
  http.StreamedResponse r,
  _Guard guard,
  int? maxBytes,
  Uri url,
  void Function(List<int> chunk)? onChunk,
  _Floor? floor,
  void Function(int received, int? contentLength)? onProgress,
) {
  final Completer<Uint8List> done = Completer<Uint8List>();
  final BytesBuilder builder = BytesBuilder(copy: false);
  int received = 0;
  StreamSubscription<List<int>>? sub;
  void fail(Object e, [StackTrace? s]) {
    unawaited(sub?.cancel());
    if (!done.isCompleted) done.completeError(e, s);
  }

  guard.onFail(fail);
  guard.kick();
  if (floor != null) {
    guard.startFloor(floor, () => received);
  }
  sub = r.stream.listen(
    (List<int> chunk) {
      if (done.isCompleted) return;
      if (maxBytes != null && received + chunk.length > maxBytes) {
        final ResponseTooLargeException e = ResponseTooLargeException(
          maxBytes,
          url,
        );
        guard.fail(e);
        fail(e);
        return;
      }
      received += chunk.length;
      onProgress?.call(received, r.contentLength);
      if (onChunk != null) {
        try {
          onChunk(chunk);
        } catch (e, s) {
          guard.fail(e);
          fail(e, s);
          return;
        }
      } else {
        builder.add(chunk);
      }
      guard.kick();
    },
    onError: (Object e, StackTrace s) => fail(e, s),
    onDone: () {
      guard.rest();
      if (!done.isCompleted) done.complete(builder.takeBytes());
    },
    cancelOnError: true,
  );
  return done.future;
}

/// Deadlines and cancellation of one [getWithScopedRedirects] call. The
/// first failure (deadline, idle, abort, cap) wins: it aborts the HTTP
/// request through [trigger] and fails whatever the call is waiting on.
class _Guard {
  _Guard(
    this.url,
    Duration? total,
    this.idleTimeout,
    Future<void>? abort, {
    Duration? firstByte,
  }) {
    if (total != null) {
      _total = Timer(
        total,
        () => fail(TimeoutException('Image request took too long', total)),
      );
    }
    if (firstByte != null) {
      _firstByte = Timer(
        firstByte,
        () => fail(FirstByteTimeoutException(firstByte)),
      );
    }
    abort?.then((_) => fail(http.RequestAbortedException(url)));
  }

  final Uri url;
  final Duration? idleTimeout;
  final Completer<void> _trigger = Completer<void>();
  final List<void Function(Object e)> _listeners = <void Function(Object)>[];
  Timer? _total;
  Timer? _idle;
  Timer? _firstByte;
  Timer? _floorTick;
  Object? _error;
  bool _closed = false;

  /// Abort trigger handed to the HTTP request.
  Future<void> get trigger => _trigger.future;

  void onFail(void Function(Object e) listener) => _listeners.add(listener);

  void fail(Object e) {
    if (_error != null || _closed) return;
    _error = e;
    _idle?.cancel();
    _total?.cancel();
    _firstByte?.cancel();
    _floorTick?.cancel();
    _trigger.complete();
    for (final void Function(Object) l in List<void Function(Object)>.of(
      _listeners,
    )) {
      l(e);
    }
  }

  /// (Re)starts the idle deadline: waiting for headers or the next chunk.
  void kick() {
    final Duration? idle = idleTimeout;
    if (idle == null || _error != null || _closed) return;
    _idle?.cancel();
    _idle = Timer(
      idle,
      () => fail(TimeoutException('Image server stopped responding', idle)),
    );
  }

  /// Nothing is awaited from the server right now.
  void rest() => _idle?.cancel();

  /// The final response headers arrived: the first-byte limit is met.
  void headersArrived() => _firstByte?.cancel();

  /// Checks [floor] once a second against [received] (bytes so far).
  void startFloor(_Floor floor, int Function() received) {
    if (_error != null || _closed) return;
    _floorTick?.cancel();
    _floorTick = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (floor.tooSlow(received())) {
        fail(TransferTooSlowException(floor.window));
      }
    });
  }

  /// [f], unless the guard fails first. A value that arrives after the
  /// failure goes to [onLate] (e.g. a response whose body is discarded).
  Future<T> race<T>(Future<T> f, {void Function(T value)? onLate}) {
    final Completer<T> c = Completer<T>();
    void failed(Object e) {
      if (!c.isCompleted) c.completeError(e);
    }

    final Object? error = _error;
    if (error != null) {
      c.completeError(error);
    } else {
      _listeners.add(failed);
    }
    f.then(
      (T v) {
        _listeners.remove(failed);
        if (c.isCompleted) {
          onLate?.call(v);
        } else {
          c.complete(v);
        }
      },
      onError: (Object e, StackTrace s) {
        _listeners.remove(failed);
        if (!c.isCompleted) c.completeError(e, s);
      },
    );
    return c.future;
  }

  void close() {
    _closed = true;
    _idle?.cancel();
    _total?.cancel();
    _firstByte?.cancel();
    _floorTick?.cancel();
    _listeners.clear();
  }
}

/// Sliding-window throughput floor (R7): one sample per one-second tick.
/// Fails when the bytes received over the last [window] are fewer than
/// min([minBytes], what is still to come now). O(window
/// in seconds) memory.
class _Floor {
  _Floor(this.minBytes, this.window, this.contentLength)
    : _ticks = window.inSeconds < 1 ? 1 : window.inSeconds;

  final int minBytes;
  final Duration window;
  final int? contentLength;
  final int _ticks;
  final List<int> _samples = <int>[];

  /// Records [received] for this tick; true when the floor is broken.
  bool tooSlow(int received) {
    _samples.add(received);
    if (_samples.length <= _ticks) return false;
    final int start = _samples.removeAt(0);
    final int? total = contentLength;
    // What is still to come NOW: a small body finishing slowly is never cut
    // just before its end.
    final int left = total == null ? minBytes : total - received;
    final int need = left < minBytes ? left : minBytes;
    return need > 0 && received - start < need;
  }
}
