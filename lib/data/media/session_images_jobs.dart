part of 'session_images.dart';

/// Who a waiter belongs to (R1): [owned] by a live want (stoppable),
/// [pinned] (no want at all: keeps its job alive until it settles), or
/// [orphan] (created with an already-released want: counts toward nothing).
enum _Owner { owned, pinned, orphan }

class _Waiter {
  _Waiter(this.owner, this.priority);

  final _Owner owner;
  final ImageFetchPriority priority;
  final Completer<ImageBytes> done = Completer<ImageBytes>();
}

/// A preempted attempt (R1a): the job goes back to the queue, its waiters
/// see nothing.
class _Preempted implements Exception {
  const _Preempted();
}

/// One download of one URL, shared by every waiter of that URL.
class _Job {
  _Job(this.url, this.priority, {required this.fresh, required this.version});

  final Uri url;
  ImageFetchPriority priority;

  /// Skip the disk copy (revalidation after [SessionImageLoader.invalidate]).
  final bool fresh;
  final int version;

  /// Final stop (last want gone after grace, or the loader closed).
  final Completer<void> stopped = Completer<void>();
  bool closing = false;

  /// Abort trigger of the running attempt; preemption fires it (R1a).
  Completer<void>? attempt;
  bool preempting = false;
  int requeues = 0;

  final Set<_Waiter> waiters = <_Waiter>{};
  int pinned = 0;
  int pinnedFg = 0;

  Completer<void>? slot;
  bool hasSlot = false;
  bool finished = false;
  bool foregroundPending = false;

  /// The URL had a want at some point (only such jobs ever stop, R1).
  bool everWanted = false;
  bool inGrace = false;
  bool promoted = false;

  /// Slow lane: waiting for its retry time with no slot, in no queue.
  bool held = false;
  Completer<void>? holdGate;
  Timer? holdTimer;

  /// Progress of the running attempt (victim choice, near-finish skip,
  /// connection-lane classification).
  bool gotHeaders = false;
  int received = 0;
  int? contentLength;
  Duration attemptStart = Duration.zero;
  Timer? preemptCheck;

  bool get live => !finished && !stopped.isCompleted;
}

extension _Jobs on SessionImageLoader {
  /// Raw bytes of [url] (see [SessionImageLoader.fetchBytes]).
  Future<ImageBytes> _fetchBytes(
    Uri url,
    ImageFetchPriority priority,
    ImageFetchCancel? cancel,
    ImageWant? want,
  ) {
    if (_closed) return Future<ImageBytes>.error(ImageLoaderClosed());
    if (cancel != null && cancel.isCancelled) {
      return Future<ImageBytes>.error(ImageFetchCancelled(url));
    }
    _Job? job = _inFlight[url];
    if (job == null || !job.live) {
      // Known gone, or broken at its cap: answered at once, no request.
      final Object? known = _knownOutcome(url);
      if (known != null) return Future<ImageBytes>.error(known);
    }
    ImageWant? w = want;
    ImageWant? adapter;
    final _Owner owner;
    if (w != null) {
      owner = w.isReleased ? _Owner.orphan : _Owner.owned;
    } else if (cancel != null) {
      // Step-1 adapter: the token's caller holds a want while it waits.
      w = adapter = _addWant(
        url,
        priority,
        priority == ImageFetchPriority.foreground
            ? WantKind.display
            : WantKind.readAhead,
      );
      owner = _Owner.owned;
    } else {
      owner = _Owner.pinned;
    }
    final bool created = job == null || !job.live;
    if (created) {
      job = _Job(
        url,
        ImageFetchPriority.background,
        fresh: _needsRefresh(url),
        version: versionOf(url),
      );
      _inFlight[url] = job;
      _jobs.add(job);
    }
    final _Job j = job;
    final _Waiter waiter = _Waiter(owner, priority);
    j.waiters.add(waiter);
    switch (owner) {
      case _Owner.owned:
        j.everWanted = true;
      case _Owner.pinned:
        j.pinned++;
        if (priority == ImageFetchPriority.foreground) j.pinnedFg++;
      case _Owner.orphan:
        orphanWaiters++;
        j.everWanted = true;
    }
    if ((_wants[url]?.total ?? 0) > 0) j.everWanted = true;
    if (owner == _Owner.orphan && (_wants[url]?.total ?? 0) == 0) {
      // Nobody wants the picture any more: it stops after the grace. A grace
      // already running for the URL takes this job in at once (no slot).
      if (_grace[url]?.running ?? false) {
        j.inGrace = true;
      } else {
        _startGrace(url);
      }
    }
    if (created) {
      j.priority = _isForeground(j)
          ? ImageFetchPriority.foreground
          : ImageFetchPriority.background;
      _refreshPending(j);
      unawaited(_run(j));
    } else {
      _reprioritize(j);
    }
    if (adapter != null) {
      final ImageWant a = adapter;
      cancel!.whenCancelled.then((_) {
        _cancelWaiter(j, waiter);
        a.release();
      });
      waiter.done.future.then(
        (_) => a.release(),
        onError: (Object _) => a.release(),
      );
    }
    return waiter.done.future;
  }

  void _cancelWaiter(_Job job, _Waiter w) {
    if (!job.waiters.remove(w)) return;
    if (w.owner == _Owner.pinned) {
      job.pinned--;
      if (w.priority == ImageFetchPriority.foreground) job.pinnedFg--;
    }
    if (!w.done.isCompleted) w.done.completeError(ImageFetchCancelled(job.url));
    if (job.live) _reprioritize(job);
  }

  /// Stops [job] for good: its request is aborted, it leaves every queue
  /// and its waiters get [ImageFetchCancelled] (or [ImageLoaderClosed]).
  void _stop(_Job job, {bool closing = false}) {
    if (!job.live) return;
    job.closing = closing;
    job.stopped.complete();
    job.attempt?.complete();
    job.preemptCheck?.cancel();
    job.holdTimer?.cancel();
    final Completer<void>? gate = job.holdGate;
    if (gate != null && !gate.isCompleted) {
      gate.completeError(
        closing ? ImageLoaderClosed() : ImageFetchCancelled(job.url),
      );
    }
    _foreground.remove(job);
    _background.remove(job);
    if (identical(_inFlight[job.url], job)) _inFlight.remove(job.url);
    for (final _Waiter w in job.waiters) {
      if (w.done.isCompleted) continue;
      w.done.completeError(
        closing ? ImageLoaderClosed() : ImageFetchCancelled(job.url),
      );
    }
    job.waiters.clear();
    job.pinned = 0;
    job.pinnedFg = 0;
    _refreshPending(job);
    _pump();
  }

  Future<void> _run(_Job job) async {
    try {
      _settle(job, await _load(job), null, null);
    } catch (e, s) {
      _settle(job, null, e, s);
    }
  }

  void _settle(_Job job, ImageBytes? r, Object? e, StackTrace? s) {
    final bool wasStopped = job.stopped.isCompleted;
    job.finished = true;
    _jobs.remove(job);
    job.preemptCheck?.cancel();
    job.holdTimer?.cancel();
    _refreshPending(job);
    if (identical(_inFlight[job.url], job)) _inFlight.remove(job.url);
    for (final _Waiter w in job.waiters) {
      if (w.done.isCompleted) continue;
      if (r != null) {
        w.done.complete(r);
      } else {
        w.done.completeError(e!, s);
      }
    }
    job.waiters.clear();
    _pump();
    if (_closed || wasStopped) return;
    if (r != null) {
      _recordSuccess(job.url);
    } else {
      _recordFailure(job, e!);
    }
  }

  /// Throws once the loader closed or the job was stopped: a stale
  /// completion never delivers or caches anything (R06).
  void _checkLive(_Job job) {
    if (_closed) throw ImageLoaderClosed();
    if (job.stopped.isCompleted) throw ImageFetchCancelled(job.url);
  }

  Future<ImageBytes> _load(_Job job) async {
    final String key = diskKeyOf(job.url);
    final ImageDiskCache? disk = diskCache;
    if (!job.fresh && disk != null) {
      // Downloaded moments ago and still being written: those bytes.
      final Uint8List? writing = _diskWrites[key]?.bytes;
      if (writing != null) return (bytes: writing, fromDisk: true);
      final Uint8List? cached = await _readDiskOrLegacy(disk, key, job.url);
      _checkLive(job);
      if (cached != null && cached.isNotEmpty) {
        return (bytes: cached, fromDisk: true);
      }
    }
    _checkLive(job);
    if (_shouldHold(job)) {
      await _hold(job);
      _checkLive(job);
    }
    Uint8List bytes;
    try {
      bytes = await _downloadRequeued(job);
    } catch (e) {
      // Revalidation that can't reach the server: the disk copy, offline.
      if (job.fresh && disk != null && !_closed && !job.stopped.isCompleted) {
        // Bytes still being written are newer than the disk copy.
        final Uint8List? writing = _diskWrites[key]?.bytes;
        if (writing != null) return (bytes: writing, fromDisk: true);
        final Uint8List? cached = await _readDiskOrLegacy(disk, key, job.url);
        _checkLive(job);
        if (cached != null && cached.isNotEmpty) {
          return (bytes: cached, fromDisk: true);
        }
      }
      rethrow;
    }
    _checkLive(job);
    // The bytes go to the decoder now; the disk copy is written behind
    // them (it may wait for the cold-start index scan). A write that fails
    // only means the next view downloads again.
    // A write skipped over the cap leaves the old disk copy: the URL is not
    // marked refreshed, so the next view revalidates again.
    final bool stored =
        bytes.isEmpty || disk == null || _writeBehind(disk, key, bytes);
    if (job.fresh && stored) _refreshedAt[job.url] = job.version;
    return (bytes: bytes, fromDisk: false);
  }

  /// Starts the disk write of [bytes] without waiting for it. Until it
  /// ends, a load of [key] gets these bytes (no disk miss, no second
  /// download) and [forget] waits for it before dropping the entry.
  /// Errors are swallowed: the picture itself is fine. False when skipped
  /// over [kMaxPendingWriteBytes]. O(1) + the write.
  bool _writeBehind(ImageDiskCache disk, String key, Uint8List bytes) {
    // Over the cap (a stalled disk): no disk copy of this picture. It still
    // shows; the next view downloads it again.
    if (_pendingWriteBytes + bytes.length > kMaxPendingWriteBytes) return false;
    _pendingWriteBytes += bytes.length;
    final int since = ImageDiskCache.clearCount;
    // An older write of the same key (a revalidation overtook it) commits
    // first, so the newest bytes are the ones left on disk.
    final Future<void> before = _diskWrites[key]?.done ?? Future<void>.value();
    late final _DiskWrite entry;
    final Future<void> done = before
        .then((_) => disk.write(key, bytes, since: since, keep: () => !_closed))
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() {
          _pendingWriteBytes -= bytes.length;
          if (identical(_diskWrites[key], entry)) _diskWrites.remove(key);
        });
    entry = (bytes: bytes, done: done);
    _diskWrites[key] = entry;
    return true;
  }

  /// The disk key of [url]: origin-free for the server's own addresses (see
  /// [ImageDiskCache.keyForUrl]), the full URL text otherwise.
  String diskKeyOf(Uri url) => ImageDiskCache.keyForUrl(url, serverOrigins);

  /// The entry of [key]; on a miss, the entry an older build stored under
  /// the full URL text of [url] (it had the origin in its key). A legacy hit
  /// is moved to [key] lazily: written under [key] behind the read, and the
  /// old entry removed once that write ended, so nothing is downloaded again
  /// and the old entry does not sit in the budget. A write skipped over the
  /// pending cap leaves the old entry in place.
  Future<Uint8List?> _readDiskOrLegacy(
    ImageDiskCache disk,
    String key,
    Uri url,
  ) async {
    final Uint8List? cached = await _readDisk(disk, key);
    if (cached != null) return cached;
    final String legacy = url.toString();
    if (legacy == key) return null;
    final Uint8List? old = await _readDisk(disk, legacy);
    if (old == null || old.isEmpty || _closed) return old;
    if (_writeBehind(disk, key, old)) {
      final Future<void>? done = _diskWrites[key]?.done;
      // The old entry goes only once the new one is really on disk: a write
      // that was skipped (a closed loader, a clear, an error) leaves both
      // as they were, never two empty keys.
      late final Future<void> move;
      move = (done ?? Future<void>.value())
          .then((_) async {
            final Uint8List? written = await _readDisk(disk, key);
            if (written != null && written.isNotEmpty) {
              await disk.remove(legacy);
            }
          })
          .then<void>((_) {}, onError: (Object _) {})
          .whenComplete(() => _legacyMoves.remove(move));
      _legacyMoves.add(move);
    }
    return old;
  }

  static Future<Uint8List?> _readDisk(ImageDiskCache disk, String key) async {
    try {
      return await disk.read(key);
    } catch (_) {
      return null; // A broken cache never blocks the network path.
    }
  }

  /// [_download], again after every preemption (no disk fallback, no
  /// settle: the waiters never hear about it, R1a).
  Future<Uint8List> _downloadRequeued(_Job job) async {
    while (true) {
      try {
        return await _download(job);
      } on _Preempted {
        _checkLive(job);
      }
    }
  }

  Future<Uint8List> _download(_Job job) async {
    bool metered = false;
    int? size;
    try {
      // A warm-up lets the widgets built in the same frame ask first.
      if (job.priority == ImageFetchPriority.background && job.requeues == 0) {
        await Future<void>.value();
        _checkLive(job);
      }
      await _acquire(job);
      _checkLive(job);
      final Completer<void> attempt = job.attempt = Completer<void>();
      linkSpeed.start();
      metered = true;
      job
        ..preempting = false
        ..gotHeaders = false
        ..received = 0
        ..contentLength = null
        ..attemptStart = _now();
      final http.Response r = await getWithScopedRedirects(
        client,
        job.url,
        headersFor: headersFor,
        maxHops: maxRedirects,
        timeout: limits.timeout,
        idleTimeout: limits.idleTimeout,
        firstByteTimeout: limits.firstByteTimeout,
        floorBytes: limits.floorBytes,
        floorWindow: limits.floorWindow,
        maxBytes: limits.maxBytes,
        abort: attempt.future,
        onProgress: (int received, int? length) {
          linkSpeed.received(received - job.received);
          job
            ..gotHeaders = true
            ..received = received
            ..contentLength = length;
        },
      );
      job.gotHeaders = true;
      _checkLive(job);
      if (r.statusCode != 200) {
        final Uri finalUrl = r.request?.url ?? job.url;
        throw ImageHttpStatus(
          r.statusCode,
          finalUrl,
          sessionOrigin: media.isSessionOrigin(finalUrl),
          retryAfter: _retryAfterOf(r.headers['retry-after']),
        );
      }
      // One bytes object per download: the undecodable count is keyed by
      // it (review P2-3), and an empty body would otherwise be a shared
      // constant list.
      final Uint8List body = r.bodyBytes.isEmpty ? Uint8List(0) : r.bodyBytes;
      size = body.length;
      return body;
    } on http.RequestAbortedException {
      if (job.preempting && job.live && !_closed) throw const _Preempted();
      rethrow;
    } finally {
      if (metered) linkSpeed.end(pictureBytes: size);
      job.attempt = null;
      _release(job);
    }
  }

  static Duration? _retryAfterOf(String? value) {
    final int? s = value == null ? null : int.tryParse(value.trim());
    return s == null || s < 0 ? null : Duration(seconds: s);
  }

  /// Waits for a download slot: foreground jobs first (oldest first), then
  /// warm-ups (newest first; a requeued job goes to that end, R1a).
  Future<void> _acquire(_Job job) {
    final bool foreground = job.priority == ImageFetchPriority.foreground;
    if (_running < limits.concurrency &&
        !job.inGrace &&
        (foreground || _pendingForeground == 0)) {
      _running++;
      job.hasSlot = true;
      _refreshPending(job);
      return Future<void>.value();
    }
    final Completer<void> granted = Completer<void>();
    job.slot = granted;
    (foreground ? _foreground : _background).add(job);
    _refreshPending(job);
    if (foreground) _armPreemptCheck(job);
    final Completer<void> result = Completer<void>();
    granted.future.then((_) {
      if (!result.isCompleted) result.complete();
    });
    job.stopped.future.then((_) {
      if (!result.isCompleted) {
        result.completeError(
          job.closing ? ImageLoaderClosed() : ImageFetchCancelled(job.url),
        );
      }
    });
    return result.future;
  }

  /// Starts [job]'s preemption check: after [ImageFetchLimits.preemptAfter]
  /// of waiting as a foreground job it may take a read-ahead slot (R1a).
  void _armPreemptCheck(_Job job) {
    job.preemptCheck?.cancel();
    job.preemptCheck = Timer(limits.preemptAfter, _tryPreempt);
  }

  void _release(_Job job) {
    if (!job.hasSlot) return;
    job.hasSlot = false;
    _running--;
    _pump();
  }

  /// First job of [q] that may run now (not in grace, not held, live),
  /// from the front or the back; dead jobs met on the way are dropped.
  static _Job? _take(ListQueue<_Job> q, {required bool fromBack}) {
    final List<_Job> order = fromBack
        ? q.toList().reversed.toList()
        : q.toList();
    for (final _Job j in order) {
      if (!j.live) {
        q.remove(j);
        continue;
      }
      if (j.inGrace || j.held) continue;
      q.remove(j);
      return j;
    }
    return null;
  }

  void _pump() {
    // Re-entrant calls (a slot handed out lowers the pending count, which
    // pumps again) only ask the running loop for one more pass.
    if (_pumping) {
      _pumpAgain = true;
      return;
    }
    _pumping = true;
    try {
      do {
        _pumpAgain = false;
        _pumpOnce();
      } while (_pumpAgain);
    } finally {
      _pumping = false;
    }
  }

  void _pumpOnce() {
    while (_running < limits.concurrency) {
      _Job? next = _take(_foreground, fromBack: false);
      if (next == null && _pendingForeground == 0) {
        next = _take(_background, fromBack: true);
      }
      if (next == null) return;
      _running++;
      next.hasSlot = true;
      next.preemptCheck?.cancel();
      _refreshPending(next);
      final Completer<void>? slot = next.slot;
      next.slot = null;
      if (slot != null && !slot.isCompleted) slot.complete();
    }
  }

  /// A foreground job has waited [ImageFetchLimits.preemptAfter]: requeue
  /// one eligible running read-ahead job (R1a). Eligible: background
  /// priority, read-ahead wants only, no pinned waiter, fewer than
  /// [ImageFetchLimits.maxRequeues] requeues, not about to finish. The
  /// fewest bytes received goes first.
  void _tryPreempt() {
    if (_closed || _running < limits.concurrency) return;
    final bool waiting = _foreground.any(
      (_Job j) => j.live && !j.inGrace && !j.held && !j.hasSlot,
    );
    if (!waiting) return;
    _Job? victim;
    for (final _Job j in _jobs) {
      if (!j.live || !j.hasSlot || j.attempt == null || j.preempting) continue;
      if (j.priority != ImageFetchPriority.background) continue;
      if (!_onlyReadAhead(j) || j.requeues >= limits.maxRequeues) continue;
      if (_nearFinish(j)) continue;
      if (victim == null || j.received < victim.received) victim = j;
    }
    final _Job? v = victim;
    if (v == null) {
      // Nothing may be preempted now: look again later while it waits.
      for (final _Job j in _foreground) {
        if (j.live && !j.hasSlot) {
          _armPreemptCheck(j);
          break;
        }
      }
      return;
    }
    v
      ..preempting = true
      ..requeues += 1;
    final Completer<void>? a = v.attempt;
    if (a != null && !a.isCompleted) a.complete();
  }

  bool _nearFinish(_Job j) {
    final int? total = j.contentLength;
    if (total == null || j.received <= 0) return false;
    final int micros = (_now() - j.attemptStart).inMicroseconds;
    if (micros <= 0) return false;
    final double perMicro = j.received / micros;
    final double left = (total - j.received) / perMicro;
    return left < limits.preemptNearFinish.inMicroseconds;
  }
}
