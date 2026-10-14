// Video start cache of the loopback relay (D44.3), request side: the
// relay core's pre-fetch download (main isolate), and serving a player
// from the cached start, the tee that stores a start while it streams,
// and the guard that keeps bytes of a changed file away from a player
// holding an old start (worker).
part of 'media_relay.dart';

/// What [_RelayStart._startPrelude] decided for a start-cache request.
/// [tag] names the player open ([_openTag]).
typedef _StartPlan = ({
  bool done,
  VideoStartMeta? guard,
  bool fromZero,
  String tag,
});

/// Start-cache work of the relay core (worker: serving and tee; main
/// isolate: pre-fetch downloads).
extension _RelayStart on _RelayCore {
  /// Downloads at most [length] bytes from the start of the direct file
  /// [upstream] for the start cache (pre-fetch, main isolate) into
  /// [into], which a player request may be following. Null when the
  /// response is not the file [key] names (size / Last-Modified), on
  /// failure, after [deadline] overall (or later, once no player follows
  /// it any more) or [idle] without data, or when [cancel] completes; the
  /// transfer is aborted in each case (R07).
  /// Memory O(length): one buffer, no second copy.
  Future<HeadFetchResult?> fetchHead(
    Uri upstream,
    String key,
    int length,
    Future<void> cancel, {
    InflightHead? into,
    Duration deadline = const Duration(seconds: 15),
    Duration idle = const Duration(seconds: 5),
  }) async {
    if (_closed || length <= 0) return null;
    final InflightHead f = into ?? InflightHead();
    HttpClientRequest? req;
    HttpClientResponse? res;
    StreamSubscription<List<int>>? sub;
    final Completer<HeadFetchResult?> out = Completer<HeadFetchResult?>();
    Timer? idleTimer;
    void abort() {
      idleTimer?.cancel();
      try {
        req?.abort();
      } catch (_) {
        // Already finished.
      }
      final StreamSubscription<List<int>>? s = sub;
      final HttpClientResponse? r = res;
      if (s != null) {
        unawaited(s.cancel());
      } else if (r != null) {
        try {
          unawaited(r.listen(null).cancel());
        } catch (_) {
          // Already listened.
        }
      }
      if (!out.isCompleted) out.complete(null);
    }

    // While a player follows the download its deadline waits (the idle
    // limit still applies), so a slow link still caches the start the
    // player is reading (review r2 N-4).
    final Timer overall = Timer(deadline, () {
      f.whenFree(() {
        if (!out.isCompleted) abort();
      });
    });
    unawaited(cancel.then((_) => abort()));
    try {
      final Future<_Upstream> sent = _send(
        'GET',
        upstream,
        <String, String>{HttpHeaders.rangeHeader: 'bytes=0-${length - 1}'},
        onRequest: (HttpClientRequest r) => req = r,
      );
      // Headers that never come end with the deadline or a cancel.
      final _Upstream? up = await Future.any(<Future<_Upstream?>>[
        sent,
        out.future.then((_) => null),
      ]);
      if (up == null) {
        _cancelRest(sent);
        return null;
      }
      final HttpClientResponse u = up.response;
      res = u;
      if (out.isCompleted) {
        abort();
        return null;
      }
      final int? total = _totalFromStart(u);
      if (total == null ||
          !VideoStartKey.matches(
            key,
            total: total,
            lastModified: u.headers.value(HttpHeaders.lastModifiedHeader),
          )) {
        abort();
        return null;
      }
      final VideoStartMeta meta = _metaOf(u, total);
      f.begin(meta, min(length, total));
      void finish() {
        idleTimer?.cancel();
        if (out.isCompleted) return;
        out.complete(f.length == 0 ? null : HeadFetchResult(meta, f.bytes));
      }

      idleTimer = Timer(idle, abort);
      sub = u.listen(
        (List<int> part) {
          idleTimer?.cancel();
          idleTimer = Timer(idle, abort);
          if (f.add(part)) {
            final StreamSubscription<List<int>>? s = sub;
            if (s != null) unawaited(s.cancel());
            finish();
          }
        },
        onError: (Object _) => finish(),
        onDone: finish,
        cancelOnError: true,
      );
      return await out.future;
    } catch (_) {
      abort();
      return null;
    } finally {
      overall.cancel();
      idleTimer?.cancel();
    }
  }

  /// First step of a GET on a start URL of [key] for the player open
  /// [open] (worker). The guard is per open (review r2 N-1): another
  /// player's requests never lift or trip it.
  /// * a request past byte 0 of an open whose served start turned out to
  ///   be of a changed file is refused (416) for the rest of that open
  ///   (review P2-1; the player service reopens under a new open id);
  /// * a request the cached start can answer is served ([done]);
  /// * otherwise, if this open got a cached start, a request past byte 0
  ///   carries that start's validator (`If-Range`) and its answer is
  ///   checked by [_startCheck] against [guard].
  Future<_StartPlan> _startPrelude(
    HttpRequest request,
    Uri target,
    String key,
    String open,
    Map<String, String> pass,
  ) async {
    final _StartClient sc = start!;
    final String tag = _openTag(key, open);
    final ({int start, int? end, bool explicit})? r = _parseRange(
      request.headers.value(HttpHeaders.rangeHeader),
    );
    final bool fromZero = r != null && r.start == 0;
    if (!fromZero && sc.poisoned.contains(tag)) {
      await _refuseStart(request);
      return (done: true, guard: null, fromZero: false, tag: tag);
    }
    if (r != null &&
        await _serveStart(request, target, key, tag, pass, r) != null) {
      return (done: true, guard: null, fromZero: fromZero, tag: tag);
    }
    final VideoStartMeta? guard = fromZero ? null : sc.served[tag];
    if (guard != null && !pass.containsKey(HttpHeaders.ifRangeHeader)) {
      final String? v = guard.etag ?? guard.lastModified;
      if (v != null) pass[HttpHeaders.ifRangeHeader] = v;
    }
    return (done: false, guard: guard, fromZero: fromZero, tag: tag);
  }

  /// Checks the server's answer [u] to a start-URL request of [key]
  /// planned by [_startPrelude]. True when the request was refused (the
  /// answer is of another file than the start the player holds: the
  /// entry is dropped, the open poisoned, [u] aborted and 416 sent).
  ///
  /// An answer from byte 0 that is not the file [key] names (size or
  /// Last-Modified) drops the entry at once (review r2 N-2): this player
  /// holds the server's current file and goes on, and its later requests
  /// inside the start (a seek back, a loop) no longer get old cached
  /// bytes. O(1), nothing waits for the main isolate.
  Future<bool> _startCheck(
    HttpRequest request,
    HttpClientResponse u,
    String key,
    _StartPlan plan,
  ) async {
    if (u.statusCode < 200 || u.statusCode > 299) return false;
    final _StartClient sc = start!;
    final VideoStartMeta? guard = plan.guard;
    if (guard != null && !_sameFile(u, key, guard)) {
      sc.drop(key, poison: plan.tag);
      this.log('media relay start cache: server file changed; resume refused');
      try {
        unawaited(u.listen(null).cancel());
      } catch (_) {
        // Already being read.
      }
      await _refuseStart(request);
      return true;
    }
    if (plan.fromZero && !sc.dropped.contains(key)) {
      final int? total = _totalFromStart(u);
      if (total != null &&
          !VideoStartKey.matches(
            key,
            total: total,
            lastModified: u.headers.value(HttpHeaders.lastModifiedHeader),
          )) {
        sc.drop(key);
        this.log('media relay start cache: server file changed; entry dropped');
      }
    }
    return false;
  }

  /// 416 with an empty body: ExoPlayer treats it as a position-out-of-
  /// range source error and does not retry the same position; the player
  /// service then reopens the file from byte 0 once.
  Future<void> _refuseStart(HttpRequest request) async {
    await request.drain<void>();
    final HttpResponse res = request.response;
    res.statusCode = HttpStatus.requestedRangeNotSatisfiable;
    res.headers.set(HttpHeaders.contentRangeHeader, 'bytes */0');
    res.contentLength = 0;
    await res.close();
  }

  /// Headers of the server request for the rest of the file from byte
  /// [at] (to [end], or the end of the file), with the cached start's
  /// validator as `If-Range`.
  Map<String, String> _restPass(
    Map<String, String> pass,
    VideoStartMeta meta,
    int at,
    int? end,
  ) {
    final Map<String, String> p = <String, String>{
      for (final MapEntry<String, String> e in pass.entries)
        if (e.key != HttpHeaders.rangeHeader &&
            e.key != HttpHeaders.ifRangeHeader)
          e.key: e.value,
      HttpHeaders.rangeHeader: 'bytes=$at-${end ?? ''}',
    };
    final String? validator = meta.etag ?? meta.lastModified;
    if (validator != null) p[HttpHeaders.ifRangeHeader] = validator;
    return p;
  }

  /// Serves [request] (range [r]) from the cached start of [key] when it
  /// has, or a pre-fetch downloading it will have, the first requested
  /// byte: the cached bytes go out at once and the rest comes from the
  /// server (`Range: bytes=<first byte not cached>-`, `If-Range` with the
  /// stored validator) in the same response. The server's answer must be
  /// a 206 continuing exactly there, for the same file size and
  /// validators; anything else cuts the response and drops the entry, and
  /// later requests of the player past byte 0 are refused (see
  /// [_startPrelude]), so bytes of a changed file are never joined to an
  /// old start.
  ///
  /// Returns the player socket when served (the response is over), null
  /// when the request goes the ordinary way (nothing was sent).
  Future<Socket?> _serveStart(
    HttpRequest request,
    Uri target,
    String key,
    String tag,
    Map<String, String> pass,
    ({int start, int? end, bool explicit}) r,
  ) async {
    final _StartClient sc = start!;
    if (request.headers.value(HttpHeaders.ifRangeHeader) != null) return null;
    if (r.start >= headBytes) return null;
    // Known miss (F7): only the open's first request skips the lookup; a
    // later one near byte 0 (a loop restart, Previous) asks again, so a
    // head the tee stored since is read from disk (review r1 S2).
    if (tag.endsWith(_missMark) && sc.firstOfMarkedOpen(tag)) return null;
    final _StartHit? e = await sc.lookup(key);
    if (e == null) return null;
    final int total = e.meta.total;
    final int h = e.head.length;
    final bool joined = e.more != null;
    final int end = min(r.end ?? total - 1, total - 1);
    if (_closed || r.start > end || (!joined && r.start >= h)) {
      e.release();
      return null;
    }
    Future<_Upstream>? rest;
    final _RestCall call = _RestCall();
    if (!joined && end >= h) {
      // Started before the cached bytes are written: the server works
      // while the player reads the start. Its headers timeout aborts it
      // like a later rest's (review r2 N-3).
      rest = _send(
        'GET',
        target,
        _restPass(pass, e.meta, h, r.end == null ? null : end),
        onRequest: call.onRequest,
      );
      unawaited(rest.then((_) {}, onError: (Object _) {}));
    }
    final HttpResponse res = request.response;
    res.statusCode = r.explicit ? HttpStatus.partialContent : HttpStatus.ok;
    if (e.meta.contentType case final String ct) {
      res.headers.set(HttpHeaders.contentTypeHeader, ct);
    }
    res.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
    if (e.meta.lastModified case final String lm) {
      res.headers.set(HttpHeaders.lastModifiedHeader, lm);
    }
    if (e.meta.etag case final String et) {
      res.headers.set(HttpHeaders.etagHeader, et);
    }
    if (r.explicit) {
      res.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes ${r.start}-$end/$total',
      );
    }
    res.contentLength = end - r.start + 1;
    res.persistentConnection = false;
    res.headers.chunkedTransferEncoding = false;
    final Socket player;
    try {
      player = await res.detachSocket();
    } catch (_) {
      _cancelRest(rest);
      e.release();
      rethrow;
    }
    sc.remember(tag, e.meta);
    try {
      await _pipe(
        _startBody(e, r.start, end, rest, call, key, tag, target, pass,
            r.end == null),
        player,
        chunked: false,
        gate: gates.open(tag, r.start, total),
      );
    } catch (_) {
      // Player gone, or the rest did not match: the socket is closed.
    }
    return player;
  }

  /// Bytes [from, end] of the file: the cached start (and, when joined,
  /// the pre-fetch's bytes as they arrive), then the server's rest from
  /// the first byte not cached. [early] is that rest when it was
  /// requested up front; otherwise it is requested once the start ends.
  /// [call] holds the rest's request, aborted when its headers do not
  /// come within [restTimeout].
  Stream<List<int>> _startBody(
    _StartHit e,
    int from,
    int end,
    Future<_Upstream>? early,
    _RestCall call,
    String key,
    String tag,
    Uri target,
    Map<String, String> pass,
    bool openEnded,
  ) async* {
    Future<_Upstream>? rest = early;
    try {
      final int stop = end + 1;
      int got = e.head.length;
      if (from < min(got, stop)) {
        yield Uint8List.sublistView(e.head, from, min(got, stop));
      }
      final Stream<Uint8List>? more = e.more;
      if (more != null && got < stop) {
        await for (final Uint8List c in more) {
          final int a = got;
          got += c.length;
          final int s = max(a, from);
          final int t = min(got, stop);
          if (s < t) yield Uint8List.sublistView(c, s - a, t - a);
          if (got >= stop) break;
        }
      }
      e.release();
      final int at = max(got, from);
      if (at > end) return;
      rest ??= _send(
        'GET',
        target,
        _restPass(pass, e.meta, at, openEnded ? null : end),
        onRequest: call.onRequest,
      );
      final _Upstream up;
      try {
        up = await rest.timeout(restTimeout);
      } on TimeoutException {
        call.abort();
        throw const _RestStalled();
      }
      final HttpClientResponse u = up.response;
      final bool continues =
          u.statusCode == HttpStatus.partialContent &&
          u.headers.value(HttpHeaders.contentRangeHeader) ==
              'bytes $at-$end/${e.meta.total}' &&
          _sameValidators(u, key, e.meta);
      if (!continues) {
        start?.drop(key, poison: tag);
        this.log('media relay start cache: server file changed; entry dropped');
        throw const _StartMismatch();
      }
      // A server that stops sending ends the response (P3-6); the timer
      // does not run while the player is not reading (backpressure).
      yield* u.timeout(
        restTimeout,
        onTimeout: (EventSink<List<int>> sink) {
          sink.addError(const _RestStalled());
          sink.close();
        },
      );
    } finally {
      e.release();
      // Not read (player left, mismatch): abort that upstream body.
      _cancelRest(rest);
    }
  }

  /// Headers of a response starting at byte 0 of the file [key] names,
  /// as start-cache metadata; null when its bytes must not be stored.
  VideoStartMeta? _teeMetaOf(HttpClientResponse u, String key) {
    if (start == null) return null;
    final int? total = _totalFromStart(u);
    if (total == null ||
        !VideoStartKey.matches(
          key,
          total: total,
          lastModified: u.headers.value(HttpHeaders.lastModifiedHeader),
        )) {
      return null;
    }
    return _metaOf(u, total);
  }

  /// Passes [src] through unchanged and stores a copy of its first
  /// [headBytes] (at most 2 MiB per request, one buffer) once they have
  /// passed, or the part that passed when the player stops reading
  /// earlier.
  Stream<List<int>> _tee(
    Stream<List<int>> src,
    String key,
    VideoStartMeta meta,
  ) async* {
    final int cap = min(headBytes, meta.total);
    Uint8List? buf = Uint8List(cap);
    int n = 0;
    void flush() {
      final Uint8List? b = buf;
      if (b == null) return;
      buf = null;
      if (n >= kVideoStartMinBytes || n == meta.total) {
        start?.store(key, meta, Uint8List.sublistView(b, 0, n));
      }
    }

    try {
      await for (final List<int> c in src) {
        final Uint8List? b = buf;
        if (b != null) {
          final int k = min(cap - n, c.length);
          b.setRange(n, n + k, c);
          n += k;
          if (n >= cap) flush();
        }
        yield c;
      }
    } finally {
      flush();
    }
  }
}
