part of 'session_images.dart';

/// The wants of one URL (media rework R1): counts by priority and kind,
/// the retry signal its pictures listen to, and when it was last wanted.
class _WantEntry {
  int fg = 0;
  int bg = 0;
  int display = 0;
  int readAhead = 0;

  /// Order of the latest want, and of the latest foreground want (the
  /// connection lane probes the newest foreground one).
  int lastSeq = 0;
  int lastFgSeq = 0;

  /// Bumped when the URL's pictures should load again (R4a).
  final ValueNotifier<int> epoch = ValueNotifier<int>(0);

  int get total => fg + bg;
}

/// A URL whose last want went: its pending grace (a timer, or an
/// end-of-frame callback) and the unpainted decodes its holders gave up,
/// evicted if the download stops.
class _Grace {
  Timer? timer;

  /// An end-of-frame grace is pending (its callback checks [ticket]).
  bool framePending = false;
  int ticket = 0;

  bool get running => timer != null || framePending;

  void cancel() {
    timer?.cancel();
    timer = null;
    framePending = false;
    ticket++;
  }

  final List<ImageProvider<Object>> abandoned = <ImageProvider<Object>>[];
}

extension _Wants on SessionImageLoader {
  _WantEntry _entryFor(Uri url) => _wants[url] ??= _WantEntry();

  ImageWant _addWant(Uri url, ImageFetchPriority priority, WantKind kind) {
    final ImageWant w = ImageWant._(this, url, priority, kind);
    if (_closed) {
      w._released = true;
      return w;
    }
    final _WantEntry e = _entryFor(url);
    if (priority == ImageFetchPriority.foreground) {
      e.fg++;
    } else {
      e.bg++;
    }
    if (kind == WantKind.display) {
      e.display++;
    } else {
      e.readAhead++;
    }
    e.lastSeq = ++_wantSeq;
    if (priority == ImageFetchPriority.foreground) e.lastFgSeq = e.lastSeq;
    // A want coming back inside the grace keeps the same request; the grace
    // entry goes with it (its job goes on, so its decodes will complete).
    _grace.remove(url)?.cancel();
    for (final _Job job in _jobsOf(url)) {
      job.everWanted = true;
      job.inGrace = false;
      _reprioritize(job);
    }
    _onWanted(url);
    return w;
  }

  void _releaseWant(ImageWant w, ImageProvider<Object>? abandoned) {
    if (w._released) return;
    w._released = true;
    if (_closed) return;
    final _WantEntry? e = _wants[w.url];
    if (e == null) return;
    if (w.priority == ImageFetchPriority.foreground) {
      e.fg--;
    } else {
      e.bg--;
    }
    if (w.kind == WantKind.display) {
      e.display--;
    } else {
      e.readAhead--;
    }
    if (e.total > 0) {
      // Other holders still want the picture: the job goes on, so the
      // abandoned decode will complete; nothing to keep (review P3-1: kept
      // here it grew without bound while the URL stayed wanted).
      for (final _Job job in _jobsOf(w.url)) {
        _reprioritize(job);
      }
      return;
    }
    if (abandoned != null) {
      (_grace[w.url] ??= _Grace()).abandoned.add(abandoned);
    }
    _wants.remove(w.url);
    _onUnwanted(w.url);
    _startGrace(w.url);
  }

  /// Unfinished jobs of [url] (usually one; more after an invalidation).
  Iterable<_Job> _jobsOf(Uri url) =>
      _jobs.where((_Job j) => j.url == url && j.live);

  /// The URL has no want left: after the grace its jobs stop (unless a
  /// pinned waiter still waits), and its abandoned decodes are evicted.
  void _startGrace(Uri url) {
    final _Grace g = _grace[url] ??= _Grace();
    g.cancel();
    for (final _Job job in _jobsOf(url)) {
      if (!job.everWanted) continue;
      job.inGrace = true;
      _refreshPending(job);
    }
    _pump();
    final Duration? grace = limits.releaseGrace;
    if (grace != null) {
      g.timer = Timer(grace, () => _endGrace(url));
      return;
    }
    // The end of the current frame when released during one (a holder that
    // takes over in the same frame, such as the flight handing over to the
    // single page, a route swap or a rebuilt list item, keeps the same
    // request); otherwise right after the current task (a microtask). No
    // timer is left behind (step-1 deviation from the 250 ms timer).
    final int ticket = g.ticket;
    g.framePending = true;
    void end() {
      if (g.ticket != ticket || !identical(_grace[url], g)) return;
      g.framePending = false;
      _endGrace(url);
    }

    final SchedulerBinding? frames = _frames();
    final SchedulerPhase? phase = frames?.schedulerPhase;
    if (frames != null &&
        phase != SchedulerPhase.idle &&
        phase != SchedulerPhase.postFrameCallbacks) {
      frames.addPostFrameCallback((Duration _) => end());
    } else {
      scheduleMicrotask(end);
    }
  }

  static SchedulerBinding? _frames() {
    try {
      return SchedulerBinding.instance;
    } catch (_) {
      return null; // No binding (a plain Dart test): fall back to a timer.
    }
  }

  void _endGrace(Uri url) {
    final _Grace? g = _grace.remove(url);
    if (g == null || _closed) return;
    if ((_wants[url]?.total ?? 0) > 0) return;
    bool stoppedAny = false;
    for (final _Job job in _jobsOf(url).toList()) {
      if (!job.everWanted) continue;
      if (job.pinned > 0) {
        // A caller without a want still waits: the job goes on.
        job.inGrace = false;
        _reprioritize(job);
        continue;
      }
      _stop(job);
      stoppedAny = true;
    }
    if (stoppedAny || _jobsOf(url).isEmpty) {
      for (final ImageProvider<Object> p in g.abandoned) {
        _evictPending(p);
      }
      _evictErrored(url);
    }
  }

  /// Drops [p]'s decode from Flutter's image cache while still pending, so
  /// a widget built again later loads it anew instead of finding a dead
  /// completer. A session image's key is known at once.
  static void _evictPending(ImageProvider<Object> p) {
    final ImageCache cache = PaintingBinding.instance.imageCache;
    p.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
      if (cache.statusForKey(key).pending) cache.evict(key);
    }, onError: (Object _) {});
  }

  /// Whether [job] counts as foreground: a foreground want for its URL, a
  /// pinned foreground waiter, or the step-1 `promote` adapter.
  bool _isForeground(_Job job) =>
      (_wants[job.url]?.fg ?? 0) > 0 || job.pinnedFg > 0 || job.promoted;

  /// Whether a running [job] may be preempted (R1a): every want of its URL
  /// is read-ahead (no display want) and no pinned waiter waits.
  bool _onlyReadAhead(_Job job) =>
      (_wants[job.url]?.display ?? 0) == 0 && job.pinned == 0;

  /// Recomputes [job]'s priority from its wants and waiters, moves it
  /// between the queues and refreshes the pending-foreground count. O(queue).
  void _reprioritize(_Job job) {
    if (job.finished) return;
    final ImageFetchPriority want = _isForeground(job)
        ? ImageFetchPriority.foreground
        : ImageFetchPriority.background;
    if (want != job.priority) {
      job.priority = want;
      if (want == ImageFetchPriority.foreground) {
        if (_background.remove(job)) {
          _foreground.add(job);
          // A queued warm-up that comes on screen may take a read-ahead
          // slot after the same wait as any foreground job (R1a).
          _armPreemptCheck(job);
        }
      } else {
        if (_foreground.remove(job)) _background.add(job);
      }
    }
    _refreshPending(job);
    _pump();
  }

  /// Keeps `_pendingForeground` = jobs that wait for a slot (or read the
  /// disk before asking for one), are foreground, and are neither in grace
  /// nor held (R1a).
  void _refreshPending(_Job job) {
    final bool should =
        job.live &&
        !job.hasSlot &&
        !job.inGrace &&
        !job.held &&
        job.priority == ImageFetchPriority.foreground;
    if (should == job.foregroundPending) return;
    job.foregroundPending = should;
    _pendingForeground += should ? 1 : -1;
    // Background work may start once no foreground job waits any more.
    if (!should && _pendingForeground == 0) _pump();
  }

  int _recountPending() => _jobs
      .where(
        (_Job j) =>
            j.live &&
            !j.hasSlot &&
            !j.inGrace &&
            !j.held &&
            j.priority == ImageFetchPriority.foreground,
      )
      .length;
}
