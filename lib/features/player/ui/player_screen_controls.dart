part of 'player_screen.dart';

/// Controls hide after this long while playing: the 3 s the watch page
/// shares with the Feed (D168.2 Q1 A; was the fork's 3.5 s
/// `controllerTimeoutMs`).
const Duration playerControlsHideDelay = StashTokens.controlsHide;

/// Seek while dragging is applied after the finger rests this long (fork
/// `SeekBarState.onValueChange`).
const Duration playerScrubSeekDelay = Duration(milliseconds: 750);

/// Previous restarts the scene past this point (ExoPlayer default).
const Duration playerRestartThreshold = Duration(seconds: 3);

/// Longest a closed player waits for its end-of-scene write before its
/// player service is released anyway.
const Duration playerReleaseWait = Duration(seconds: 2);

Duration _seconds(double s) => Duration(milliseconds: (s * 1000).round());

/// Player screen: Up next moves (end, next, previous, a picked row) and
/// the on-screen controls (show / hide, play, seek, scrub, O-count, close,
/// the quiet retry).
extension _PlayerScreenControls on _PlayerScreenState {
  // ------------------------------------------------------------- up next

  /// Plays [id] next. [ask]: it may show the resume prompt (a scene
  /// picked in Up next, like any card tap; O-F35).
  void _switchTo(String id, {required bool saveCurrent, bool ask = false}) {
    _pagerOffer(id); // D194: the pager's warm player, when it has one.
    final PlayAccountingRun? run = _run;
    _run = null;
    // A page below on the same player (a reopen over a reopened page)
    // goes on with the watch: it takes the run back, as on a close.
    if (run != null && !_handBackRun(run, _service)) {
      if (saveCurrent) {
        unawaited(
          run.closeAt(_service?.state.value.position.inMilliseconds ?? -1),
        );
      } else {
        run.release();
      }
    }
    _sprites.clear();
    // Another scene: Back fades instead of shrinking into the card the
    // player opened from (review r1 P3-3).
    PageOpenMotion.leaveOrigin(context);
    _seedPrefetched(id);
    _rebuild(() {
      _firstScene = false;
      _askResumeNow = ask;
      _sceneId = id;
      _openedId = null;
      _detail = null;
      _playable = null;
      _localFailure = null;
      _oCount = null;
      _scrub = null;
    });
    // D241: docked, the mini player now plays [id] (Next, autoplay, a
    // picked Up next row): a list opening [id] grows it back, one opening
    // the scene it left opens that scene anew. Belt and braces: the mini
    // window's rebuild after the scene change sets it as well.
    if (_isMini) _pres?.controller.playing(id);
    _choice.retry?.cancel();
    _choice.retry = null;
    _choice.retries = 0;
    _applyVolume(_service);
    // B16: the scene now starting opens without controls, like any new
    // video (the previous scene's stay-visible state must not carry over).
    _hideControls();
    _showPlayingLocation(id);
  }

  /// The location names the scene now playing (NAV-BUG-07): the player's
  /// page is replaced in place (go_router reuses its page key, so this
  /// state and playback stay), so restore, share and deep links reopen
  /// the scene that plays.
  void _showPlayingLocation(String id) {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router == null) return;
    final String path = router.state.uri.path;
    if (!path.startsWith('/player/scene/') || path == '/player/scene/$id') {
      return;
    }
    unawaited(router.replace<void>(AppRoutes.playerScene(id)));
  }

  /// Next: the first Up next scene.
  void _next() {
    final UpNextFeed feed = ref.read(upNextFeedProvider(_upNextKey).notifier);
    final SceneCard? c = feed.advance(_sceneId);
    if (c == null) return;
    // The list moves now, not when the detail arrives: an answer already in
    // flight for the old scene is dropped (one refresh, not two).
    feed.start(c);
    _switchTo(c.id, saveCurrent: true);
  }

  void _previous() {
    final String? id = ref
        .read(upNextFeedProvider(_upNextKey).notifier)
        .back(_sceneId);
    if (id != null) _switchTo(id, saveCurrent: true);
  }

  /// A tap on an Up next row: that scene plays now (the resume prompt may
  /// ask, like any card tap). In fullscreen a sheet may be open over the
  /// player; it closes first.
  void _pickUpNext(SceneCard card) {
    final UpNextFeed feed = ref.read(upNextFeedProvider(_upNextKey).notifier);
    final SceneCard? c = feed.take(card.id, _sceneId);
    if (c == null) return;
    // Tell the list it moved now, with the card in hand (one refresh).
    feed.start(c);
    _switchTo(c.id, saveCurrent: true, ask: true);
  }

  // ------------------------------------------------------------ controls

  void _showControls({bool schedule = true}) {
    if (!mounted) return;
    if (!_controlsVisible) {
      _rebuild(() {
        _controlsVisible = true;
        _controlsInstant = false; // Shown again: the quick fade (D167).
      });
    }
    if (schedule) {
      _scheduleHide();
    } else {
      _hideTimer?.cancel();
    }
  }

  void _hideControls() {
    _hideTimer?.cancel();
    if (_controlsVisible) {
      _rebuild(() {
        _controlsVisible = false;
        _controlsInstant = false;
      });
    }
  }

  /// D168.3: hides the controls with no fade (full screen entered or
  /// left by the user's button, swipe, key or Back).
  void _hideControlsAtOnce() {
    _hideTimer?.cancel();
    if (_controlsVisible) {
      _rebuild(() {
        _controlsVisible = false;
        _controlsInstant = true;
      });
    }
  }

  /// D168.3 (owner, YouTube): entering or leaving full screen hides the
  /// controls at once, with no fade and no show afterwards; they come back
  /// only on the user's tap. [fullscreen]: the stage's full screen as it
  /// is built now. Called from the build (no setState): the first build
  /// only records it.
  void _followFullscreen(bool fullscreen) {
    final bool? was = _stageFullscreen;
    _stageFullscreen = fullscreen;
    if (was == null || was == fullscreen) return;
    _hideTimer?.cancel();
    if (_controlsVisible) {
      _controlsVisible = false;
      _controlsInstant = true;
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    final PlayerSnapshot s = _service?.state.value ?? const PlayerSnapshot();
    if (!s.playing || _scrub != null || _sheetOpen) {
      return;
    }
    _hideTimer = Timer(playerControlsHideDelay, () {
      if (!mounted) return;
      final PlayerSnapshot now =
          _service?.state.value ?? const PlayerSnapshot();
      if (now.playing && _scrub == null && !_sheetOpen) _hideControls();
    });
  }

  void _toggleControls() {
    // The resume prompt stands in for the controls until a choice.
    if (_resumeAsk != null) return;
    if (_controlsVisible) {
      _hideControls();
    } else {
      _showControls();
    }
  }

  void _togglePlay() {
    final PlayerService? svc = _service;
    if (svc == null) return;
    final PlayerSnapshot s = svc.state.value;
    if (s.completed) {
      final SceneDetail? d = _detail;
      if (d != null) _startAccounting(d);
      unawaited(svc.seekTo(Duration.zero).then((_) => svc.play()));
    } else if (s.playing) {
      unawaited(svc.pause());
    } else {
      unawaited(svc.play());
    }
    _showControls();
  }

  void _seekTo(Duration d) {
    // A seek after the end starts a new play (the end already saved).
    final SceneDetail? detail = _detail;
    if (_run == null && detail != null) _startAccounting(detail);
    unawaited(_service?.seekTo(d));
  }

  void _seekBy(Duration delta) {
    final PlayerService? svc = _service;
    if (svc == null || svc.state.value.status != PlayerStatus.ready) return;
    final PlayerSnapshot s = svc.state.value;
    Duration target = s.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    final Duration total = s.duration > Duration.zero
        ? s.duration
        : _durationHint;
    // D71.6: past the end with autoplay on, the next scene plays now.
    if (delta > Duration.zero && _skipEnds(target, total)) {
      // The next scene opens bare through _switchTo (D84.13).
      return;
    }
    if (total > Duration.zero && target > total) target = total;
    _seekTo(target);
    if (_controlsVisible) _scheduleHide();
  }

  /// Keyboard / D-pad skip while the controls are hidden: seek plus the
  /// circular skip indicator; a change of direction restarts its count.
  void _skipWithIndicator(bool forward) {
    final PlaybackPreferences prefs = ref.read(playbackPreferencesProvider);
    final int secs = forward ? prefs.skipForwardSeconds : prefs.skipBackSeconds;
    _seekBy(Duration(seconds: forward ? secs : -secs));
    _rebuild(() {
      if ((_skipSeconds > 0) != forward) _skipSeconds = 0;
      _skipSeconds += forward ? secs : -secs;
      _skipSerial++;
    });
  }

  Duration get _durationHint {
    final double? d = _detail?.card.durationSeconds;
    return d == null ? Duration.zero : _seconds(d);
  }

  /// A bar callback can still arrive between a status change and the next
  /// frame that disables the bar; it must not start or move a drag then
  /// (D173 review r2 P2-1).
  bool get _scrubReady => _service?.state.value.status == PlayerStatus.ready;

  void _scrubStart() {
    if (!_scrubReady) return;
    final PlayerService? svc = _service;
    _scrubWasPlaying = svc?.state.value.playing ?? false;
    _sprites.fire(); // First scrub: the preview sprites now (B3).
    _scrub ??= svc?.state.value.position;
    if (_scrubWasPlaying) unawaited(svc?.pause());
    // D173 addendum: a drag never shows the controls (the embedded bar is
    // dragged at rest); shown controls stay while it lasts.
    if (_controlsVisible) _showControls(schedule: false);
  }

  void _scrubUpdate(Duration d) {
    if (!_scrubReady) return;
    _rebuild(() => _scrub = d);
    _scrubSeek?.cancel();
    _scrubSeek = Timer(playerScrubSeekDelay, () => _seekTo(d));
  }

  /// Drops a drag whose bar went away (stream opening again or failed): no
  /// seek, no resume. The reopened stream decides about playing itself, and
  /// a stale release point must not land on it (D173 r1 P2-1). Call inside
  /// a rebuild.
  void _dropScrubUnlessReady(PlayerStatus status) {
    if (status == PlayerStatus.ready) return;
    _scrubSeek?.cancel();
    _scrubWasPlaying = false;
    _scrub = null;
  }

  void _scrubEnd(Duration d) {
    _scrubSeek?.cancel();
    if (!_scrubReady) {
      // Not ready: only clear the drag, no seek and no play (D173 r2 P2-1).
      _scrubWasPlaying = false;
      if (_scrub != null) _rebuild(() => _scrub = null);
      return;
    }
    _rebuild(() => _scrub = null);
    final PlayerService? svc = _service;
    _seekTo(d);
    if (_scrubWasPlaying) unawaited(svc?.play());
    _scrubWasPlaying = false;
    _scheduleHide();
  }

  /// Fork `seekToPrevious`: restart when past 3 s or when nothing was
  /// played before in this player, else the scene played before.
  /// While the video opens or fails there is nothing to restart: Previous
  /// goes to the scene before, when there is one (never a trap).
  void _previousOrRestart() {
    final PlayerSnapshot s = _service?.state.value ?? const PlayerSnapshot();
    final UpNextState q = ref.read(upNextFeedProvider(_upNextKey));
    if (s.status != PlayerStatus.ready) {
      if (q.hasPrevious) _previous();
      return;
    }
    if (s.position > playerRestartThreshold || !q.hasPrevious) {
      _seekTo(Duration.zero);
      _showControls();
      return;
    }
    _previous();
  }

  Future<void> _addO() async {
    final SceneDetail? d = _detail;
    final SceneOWriter? writer = ref.read(sceneOWriterProvider);
    if (d == null || writer == null || _oSaving) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final String id = d.card.id;
    final int before = _oCount ?? d.card.oCounter;
    final SceneDetailSource? source = ref.read(sceneDetailSourceProvider);
    _rebuild(() => _oSaving = true);
    Result<int> r = await writer.addO(id);
    if (!mounted) return;
    _rebuild(() => _oSaving = false);
    if (source != null) {
      r = await settleAddedO(
        r,
        before: before,
        read: () async => (await source.load(id)).valueOrNull?.card.oCounter,
        late: (int value) {
          if (!mounted || _sceneId != id) return;
          _rebuild(() => _oCount = value);
          _savedScenes.add(id);
        },
      );
      if (!mounted) return;
    }
    switch (r) {
      case Ok<int>(:final int value):
        if (_sceneId == id) _rebuild(() => _oCount = value);
        _savedScenes.add(id);
        showStashToast(context, message: l.playerOSaved(value));
      case Err<int>(:final Failure failure):
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.playerOOffline
              : l.playerOFailed,
        );
    }
    _showControls();
  }

  void _close() {
    Navigator.of(context).pop();
  }

  /// Back / Esc (D47, NAV-BUG-03, D52.8): an open settings window first,
  /// then a Feed tap's fullscreen closes back to the Feed (D66.10), then
  /// a fullscreen entered by hand (YouTube), then the player docks into
  /// the mini player (it closes where there is no dock: Feed, Reels).
  /// Showing controls are not a step: one back leaves the page.
  void _back() {
    if (_menu.open) {
      _closeMenu();
      return;
    }
    if (_feedFull) {
      _closeToFeed();
      return;
    }
    if (_enteredFullscreen) {
      _exitFullscreen();
      return;
    }
    unawaited(_minimise());
  }

  /// Opens the original again at the current point (the quiet retry of a
  /// failed video).
  Future<void> _retry() async {
    final SceneDetail? d = _detail;
    if (d == null) return;
    final Duration at = _service?.state.value.position ?? Duration.zero;
    await _open(d, at, autoPlay: _restoredScene != _sceneId);
  }
}
