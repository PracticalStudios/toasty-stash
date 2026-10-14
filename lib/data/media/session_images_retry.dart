part of 'session_images.dart';

/// Retry state of one failing URL (media rework R4a). Plain data under an
/// LRU of [SessionImageLoader.maxFailStates]; a timer only while wanted.
class _FailState {
  _FailState(this.outcome, this.error);

  MediaOutcome outcome;
  Object error;
  int attempts = 0;
  int serverErrors = 0;
  int brokenCount = 0;

  /// Broken at its cap (no request until cleared).
  bool capped = false;
  BrokenReason? brokenReason;
  RetryLane? lane;

  /// Earliest next request (fast/slow lane); held jobs wait for it.
  Duration? nextAllowedAt;
  Timer? timer;

  /// A retry came due while paused or offline.
  bool due = false;

  /// Decodes that reported this failure; evicted once before a retry. A
  /// set: a decode re-reported on every remount is kept once.
  final Set<ImageProvider<Object>> errored = <ImageProvider<Object>>{};

  bool get gone => outcome == MediaOutcome.gone;
}

extension _Retry on SessionImageLoader {
  /// The answer for a URL known gone or broken at its cap (no request), or
  /// null.
  Object? _knownOutcome(Uri url) {
    final _FailState? f = _fails[url];
    if (f == null) return null;
    if (f.gone) return f.error;
    if (f.capped) return ImageBroken(url, f.brokenReason!);
    return null;
  }

  _FailState _failFor(Uri url, MediaOutcome outcome, Object error) {
    _FailState? f = _fails.remove(url);
    if (f == null) {
      f = _FailState(outcome, error);
      while (_fails.length >= SessionImageLoader.maxFailStates) {
        final Uri oldest = _fails.keys.first;
        _fails.remove(oldest)?.timer?.cancel();
        _connMembers.remove(oldest);
      }
    } else {
      f
        ..outcome = outcome
        ..error = error;
    }
    _fails[url] = f;
    return f;
  }

  /// The bytes of [url] arrived. A transient failure state is cleared; an
  /// undecodable count is kept until a decode succeeds ([_recordDecoded]),
  /// so the broken cap still applies when the same bad file arrives again.
  void _recordSuccess(Uri url) {
    final _FailState? f = _fails[url];
    if (f != null && f.brokenCount > 0) {
      f.timer?.cancel();
      f.timer = null;
    } else {
      _fails.remove(url);
      f?.timer?.cancel();
    }
    if (_connMembers.remove(url)) {
      // The shared probe got through: everything on the lane goes again.
      _connAttempts = 0;
      _connTimer?.cancel();
      _connTimer = null;
      for (final Uri u in _connMembers.toList()) {
        _fire(u);
      }
    }
  }

  void _recordFailure(_Job job, Object error) {
    final MediaOutcome outcome = mediaOutcomeOf(error);
    if (outcome == MediaOutcome.cancelled || outcome == MediaOutcome.dead) {
      return;
    }
    final Uri url = job.url;
    final _FailState f = _failFor(url, outcome, error);
    f.attempts++;
    f.timer?.cancel();
    f.timer = null;
    _connMembers.remove(url);
    switch (outcome) {
      case MediaOutcome.gone:
        f.lane = null;
        f.nextAllowedAt = null;
      case MediaOutcome.broken:
        // Over the size cap: deterministic, never retried (N2-6).
        f
          ..capped = true
          ..brokenReason = BrokenReason.oversize
          ..lane = null;
      case MediaOutcome.transient:
        if (error is ImageHttpStatus &&
            error.code >= 500 &&
            error.sessionOrigin) {
          f.serverErrors++;
        }
        final RetryLane lane = retryLaneOf(
          error,
          beforeHeaders: !job.gotHeaders,
          serverErrors: f.serverErrors,
          slowAfterServerErrors: limits.slowAfterServerErrors,
        );
        f.lane = lane;
        if (lane == RetryLane.connection) {
          _connMembers.add(url);
          f.nextAllowedAt = null;
        } else {
          f.nextAllowedAt = _now() + _delayFor(url, f, lane, error);
        }
      case MediaOutcome.cancelled:
      case MediaOutcome.dead:
        break;
    }
    _arm(url);
  }

  /// [url] decoded: every failure state of it is cleared.
  void _recordDecoded(Uri url) {
    if (_closed) return;
    _fails.remove(url)?.timer?.cancel();
  }

  /// A file arrived but could not be decoded (after the disk-poison retry):
  /// counted per URL for the session; at [ImageFetchLimits.brokenRetries]
  /// it is capped (no request until cleared).
  ///
  /// Counted once per DOWNLOAD (review P2-3): the decodes of one picture at
  /// several sizes share the same bytes object, which is marked when it is
  /// first counted.
  void _recordUndecodable(Uri url, Uint8List bytes) {
    if (_closed) return;
    if (_countedUndecodable[bytes] ?? false) return;
    _countedUndecodable[bytes] = true;
    final ImageBroken error = ImageBroken(url, BrokenReason.undecodable);
    final _FailState f = _failFor(url, MediaOutcome.broken, error);
    f
      ..attempts += 1
      ..brokenCount += 1
      ..brokenReason = BrokenReason.undecodable;
    f.timer?.cancel();
    f.timer = null;
    if (f.brokenCount >= limits.brokenRetries) {
      f
        ..capped = true
        ..lane = null
        ..nextAllowedAt = null;
    } else {
      f
        ..lane = RetryLane.fast
        ..nextAllowedAt = _now() + _fastDelay(url, f.attempts);
    }
    _arm(url);
  }

  Duration _delayFor(Uri url, _FailState f, RetryLane lane, Object error) {
    final Duration base = lane == RetryLane.slow
        ? limits.slowInterval
        : _fastDelay(url, f.attempts);
    final Duration? after = error is ImageHttpStatus ? error.retryAfter : null;
    if (after == null) return base;
    // Retry-After can only slow retries down (N2-4).
    final Duration capped = after > limits.retryAfterCap
        ? limits.retryAfterCap
        : after;
    return capped > base ? capped : base;
  }

  /// The fast-lane wait for the [attempt]-th failure, ±20 % jitter derived
  /// from the URL (stable across runs, so chaos replays match).
  Duration _fastDelay(Uri url, int attempt) {
    final List<Duration> s = limits.fastSchedule;
    final Duration base = s[(attempt - 1).clamp(0, s.length - 1)];
    final int h = url.toString().hashCode & 0xffff;
    final double factor = 0.8 + 0.4 * (h / 0xffff);
    return Duration(microseconds: (base.inMicroseconds * factor).round());
  }

  bool _wanted(Uri url) => (_wants[url]?.total ?? 0) > 0;

  /// (Re)arms [url]'s timer, only while it is wanted (N2-3).
  void _arm(Uri url) {
    final _FailState? f = _fails[url];
    if (f == null || _closed) return;
    f.timer?.cancel();
    f.timer = null;
    if (!_wanted(url)) return;
    if (f.lane == RetryLane.connection) {
      _armConnection();
      return;
    }
    if (f.gone || f.capped) {
      // A file can come back (rescan, remounted drive): re-check slowly.
      f.timer = Timer(limits.recheckInterval, () {
        f.timer = null;
        if (_paused || !_online) {
          // Gated: keep the state (and mark it due), so resume or
          // server-back still finds it and asks for the picture again.
          f.due = true;
          return;
        }
        _clearFailures((Uri u) => u == url, fire: true);
      });
      return;
    }
    final Duration? at = f.nextAllowedAt;
    if (at == null) return;
    final Duration wait = at - _now();
    f.timer = Timer(wait.isNegative ? Duration.zero : wait, () {
      f.timer = null;
      _fire(url);
    });
  }

  void _armConnection() {
    if (_connTimer != null || _closed) return;
    if (!_connMembers.any(_wanted)) return;
    final List<Duration> s = limits.fastSchedule;
    final Duration wait = s[_connAttempts.clamp(0, s.length - 1)];
    _connTimer = Timer(wait, _connTick);
  }

  /// The connection lane's tick: ONE wanted URL (the newest wanted) asks
  /// again as the probe; its success re-requests the whole lane.
  void _connTick() {
    _connTimer = null;
    if (_closed) return;
    if (_paused || !_online) {
      for (final Uri u in _connMembers) {
        _fails[u]?.due = true;
      }
      return;
    }
    // R4a: the newest wanted FOREGROUND member; any wanted member when no
    // foreground one is left (so the lane never stalls).
    Uri? probe;
    int best = -1;
    Uri? anyProbe;
    int anyBest = -1;
    for (final Uri u in _connMembers) {
      final _WantEntry? e = _wants[u];
      if (e == null || e.total == 0) continue;
      if (e.fg > 0 && e.lastFgSeq > best) {
        best = e.lastFgSeq;
        probe = u;
      }
      if (e.lastSeq > anyBest) {
        anyBest = e.lastSeq;
        anyProbe = u;
      }
    }
    probe ??= anyProbe;
    if (probe == null) return;
    _connAttempts++;
    _fire(probe);
    // Nobody may re-request at once (a picture off screen): keep ticking
    // until the probe's own result moves the lane.
    _armConnection();
  }

  /// Asks [url]'s pictures to load again now (or marks it due while
  /// paused or offline): its errored decodes are evicted once, its retry
  /// signal is bumped, and a held job of it is released.
  void _fire(Uri url) {
    if (_closed) return;
    final _FailState? f = _fails[url];
    if (_paused || !_online) {
      f?.due = true;
      return;
    }
    f?.due = false;
    _evictErrored(url);
    for (final _Job job in _jobsOf(url)) {
      _releaseHold(job);
    }
    final _WantEntry? e = _wants[url];
    if (e != null) e.epoch.value++;
  }

  void _evictErrored(Uri url) {
    final _FailState? f = _fails[url];
    if (f == null) return;
    for (final ImageProvider<Object> p in f.errored) {
      _Wants._evictPending(p);
    }
    f.errored.clear();
  }

  /// Clears the failure state of every URL [matches] picks (retry-now,
  /// server-back, resume, re-check, an edit): gone and capped pictures may
  /// load again. With [fire] the wanted ones are asked to load now; while
  /// paused or offline they are only marked due and kept.
  void _clearFailures(bool Function(Uri url) matches, {required bool fire}) {
    final List<Uri> urls = _fails.keys.where(matches).toList();
    final bool gated = _paused || !_online;
    for (final Uri url in urls) {
      if (fire && gated) {
        // Nothing can be asked for now: keep the state, marked due, so the
        // next retry-now / server-back / resume that is not gated still
        // finds it, clears it and asks again (review P2-2).
        final _FailState f = _fails[url]!;
        f.due = true;
        f.timer?.cancel();
        f.timer = null;
        continue;
      }
      // The state goes FIRST: a listener that asks again synchronously
      // inside the signal must reach the network, not be answered from the
      // gone / capped state being cleared.
      final _FailState? f = _fails.remove(url);
      f?.timer?.cancel();
      _connMembers.remove(url);
      for (final _Job job in _jobsOf(url)) {
        _releaseHold(job, force: true);
      }
      if (fire) {
        for (final ImageProvider<Object> p
            in f?.errored ?? const <ImageProvider<Object>>{}) {
          _Wants._evictPending(p);
        }
        final _WantEntry? e = _wants[url];
        if (e != null) e.epoch.value++;
      }
    }
    if (_connMembers.isEmpty) {
      _connTimer?.cancel();
      _connTimer = null;
      _connAttempts = 0;
    }
  }

  /// A URL got a want: its retry timer and any held job's timer re-arm.
  void _onWanted(Uri url) {
    final _FailState? f = _fails[url];
    if (f != null && f.timer == null) {
      if (f.due && !_paused && _online) {
        if (f.gone || f.capped) {
          // A re-check came due while gated: clearing (not just firing)
          // lets the request go out instead of being answered from the
          // known state (review P3-6).
          _clearFailures((Uri u) => u == url, fire: true);
        } else {
          _fire(url);
        }
      } else {
        _arm(url);
      }
    }
    for (final _Job job in _jobsOf(url)) {
      if (job.held && job.holdTimer == null) _armHold(job);
    }
  }

  /// A URL lost its last want: no timer runs for it (N2-3).
  void _onUnwanted(Uri url) {
    final _FailState? f = _fails[url];
    f?.timer?.cancel();
    f?.timer = null;
    if (!_connMembers.any(_wanted)) {
      _connTimer?.cancel();
      _connTimer = null;
    }
  }

  /// Slow lane (R4a): a request for a URL whose retry time has not come
  /// waits here with no slot and in no queue (R1a "held").
  bool _shouldHold(_Job job) {
    final _FailState? f = _fails[job.url];
    final Duration? at = f?.nextAllowedAt;
    return f != null && f.lane == RetryLane.slow && at != null && at > _now();
  }

  Future<void> _hold(_Job job) async {
    final Completer<void> gate = job.holdGate = Completer<void>();
    job.held = true;
    _refreshPending(job);
    _pump();
    _armHold(job);
    try {
      await gate.future;
    } finally {
      job
        ..held = false
        ..holdGate = null;
      job.holdTimer?.cancel();
      job.holdTimer = null;
      _refreshPending(job);
    }
  }

  void _armHold(_Job job) {
    job.holdTimer?.cancel();
    job.holdTimer = null;
    final Duration? at = _fails[job.url]?.nextAllowedAt;
    if (at == null) {
      _releaseHold(job, force: true);
      return;
    }
    // Only while a want or a pinned waiter remains.
    if (!_wanted(job.url) && job.pinned == 0) return;
    final Duration wait = at - _now();
    job.holdTimer = Timer(wait.isNegative ? Duration.zero : wait, () {
      job.holdTimer = null;
      _releaseHold(job);
    });
  }

  void _releaseHold(_Job job, {bool force = false}) {
    final Completer<void>? gate = job.holdGate;
    if (gate == null || gate.isCompleted) return;
    if (!force && (_paused || !_online)) {
      _fails[job.url]?.due = true;
      return;
    }
    if (!_wanted(job.url) && job.pinned == 0 && !force) return;
    gate.complete();
  }
}
