part of 'player_screen.dart';

/// Player screen: opening the scene in the player service, choosing the
/// stream, the sprite scrubber, play accounting and player events (the
/// accounting run starts in `_startAccounting`, player_screen_handoff.dart).
extension _PlayerScreenService on _PlayerScreenState {
  /// Closing (dispose): saves the play time, then releases the player.
  void _closeOut() {
    _unregisterScreen();
    _stopWaitingShared();
    final PlayerService? svc = _service;
    svc?.state.removeListener(_onSnapshot);
    final PlayAccountingRun? run = _run;
    _run = null;
    final int position = svc?.state.value.position.inMilliseconds ?? -1;
    // After this frame: the save updates providers, which is not allowed
    // while the tree is being torn down. A page under this one that plays
    // the same player on takes the run back instead ([_handBackRun]).
    final Future<void> saved = run == null
        ? Future<void>.value()
        : Future<Set<String>>.microtask(
            () => _handBackRun(run, svc)
                ? Future<Set<String>>.value(const <String>{})
                : run.closeAt(position),
          );
    // After the last write: refresh scene pages still open below, so the
    // resume point they show is the new one (kept on screen meanwhile).
    unawaited(saved.then((_) => _refreshSavedScenes()));
    _sprites.clear();
    final String? id = _serviceId;
    final PlayerLease? lease = _lease;
    // D71.5: a Feed card's player goes back to the card.
    final bool back = _giveLiveBack(svc, id, lease);
    _pagerClose(); // D194: and the pager's warm players go.
    if (back) return;
    if (id != null && lease != null) {
      // Read before the release: a reopened copy of this video may hold it
      // too, and pausing would stop it (an older copy still saving keeps a
      // hold until its release, then the last release disposes it).
      final int holders = lease.holders(id);
      if (holders <= 1) unawaited(svc?.pause() ?? Future<void>.value());
      // Released after the last write, but never held by it: a write that
      // fails or hangs (busy server) must not keep the player (a native
      // decoder and a relay stream) alive.
      unawaited(
        saved
            .timeout(playerReleaseWait)
            .then<void>((_) {}, onError: (Object _) {})
            .whenComplete(() => lease.release(id)),
      );
    }
  }

  void _refreshSavedScenes() {
    try {
      for (final String id in _savedScenes) {
        final provider = sceneDetailControllerProvider(id);
        if (_container.exists(provider)) {
          unawaited(_container.read(provider.notifier).refresh());
        }
      }
    } on StateError {
      // The app (and its provider container) closed meanwhile.
    }
  }

  // --------------------------------------------------------------- service

  void _ensureOpen(PlayerLease lease, SceneDetail detail) {
    if (_openedId == _sceneId || detail.card.id != _sceneId) return;
    _openedId = _sceneId;
    _lease = lease;
    // A reopen on a new pool (`_openWhenReady`) goes on where it was.
    final _Reopen? re = _takeReopen();
    if (re == null) _ab.clear();
    ref.read(upNextFeedProvider(_upNextKey).notifier).start(detail.card, list: widget.listRequest);
    if (_serviceId != _sceneId) {
      _stopWaitingShared();
      final PlayerService? old = _service;
      final String? oldId = _serviceId;
      old?.state.removeListener(_onSnapshot);
      _failureSub?.cancel();
      final LivePlayer? oldLive = _live.player;
      final PlayerService? live = _adoptLive(lease);
      final PlayerService svc = live ?? lease.acquire(_sceneId);
      // The players this page creates itself keep a back buffer and start
      // at their start point (F1, F2a); an adopted Feed player does not,
      // nor a pooled one that already opened (another page on the same
      // scene, or an adopted player): watch mode is a create-time choice.
      // D206: never in the Feed's full screen (it behaves like the Feed:
      // no back buffer; D200's is the watch page's only).
      if (live == null &&
          !_feedFull &&
          svc is PlayerWatchMode &&
          svc.state.value.status == PlayerStatus.idle) {
        (svc as PlayerWatchMode).setWatchMode(true);
      }
      _service = svc;
      _serviceId = _sceneId;
      _last = svc.state.value;
      // D119.3: the shape comes from the scene's file metadata before the
      // player has reported one, so a card that docks now never resizes
      // after it appears.
      _seedMiniAspect(playableSceneFromDetail(detail));
      _reportMiniAspect(_last);
      svc.state.addListener(_onSnapshot);
      _holdCovered(svc);
      _failureSub = svc.failures.listen(_onFailure);
      _alignSpeedAndLoop(svc, lease);
      _applyVolume(svc);
      if (old != null && oldId != null) {
        // Another page still holds the old scene's player (a page below
        // on it): it is covered by this one, so it does not play on
        // unseen, and that page does not start it when its wait ends.
        if (lease.holders(oldId) > 1) _pauseUnderneath(old);
        // D194: the Feed pager keeps it warm for a swipe back.
        _letGo(lease, old, oldId, oldLive);
      }
    }
    if (_live.player != null && identical(_live.player!.service, _service)) {
      // The Feed card's player plays on (D71.5).
      _askResumeNow = false;
      _continueLive(detail, _service!);
      return;
    }
    if (re == null && _continueShared(lease, detail)) return; // Docked copy.
    // The resume prompt still showing keeps waiting for its answer.
    if (re != null && _resumeAsk != null) return;
    // A lost player: a newer page on the scene opens it (one open).
    if (re != null && _joinNewerReopen(detail)) return;
    final Duration? start = re?.at ?? _startFor(detail);
    _askResumeNow = false;
    if (start == null) {
      // O-F35: the resume prompt picks the start; the scene opens then.
      _hideTimer?.cancel();
      _rebuild(() {
        _detail = detail;
        _resumeAsk = _resumePointOf(detail);
        _controlsVisible = false;
      });
      return;
    }
    if (_resumeAsk != null) _rebuild(() => _resumeAsk = null);
    final bool? play = _restoredScene == _sceneId ? false : re?.play;
    unawaited(_open(detail, start, autoPlay: play));
  }

  /// Where [d] starts, or null when the resume prompt asks (O-F35,
  /// D41.1). An explicit `?t=` wins; otherwise the "Resume behavior"
  /// setting decides. "Ask" prompts only for a scene opened by an entry
  /// that asks for it or picked in Up next (never Feed, Reels, autoplay,
  /// Next or Previous) and only for a partly watched scene; elsewhere it
  /// resumes, as before.
  Duration? _startFor(SceneDetail d) {
    // A restored page goes on from the saved point, not the link's `?t=`.
    if (_restoredScene == d.card.id) return _resumePointOf(d);
    // D260 Q4 A: "Play all" plays every video from the beginning.
    if (_playsList) return Duration.zero;
    if (_firstScene && widget.startSeconds != null) {
      return _seconds(widget.startSeconds!);
    }
    final Duration resume = _resumePointOf(d);
    if (resume <= Duration.zero) return Duration.zero;
    final PlaybackPreferences prefs = ref.read(playbackPreferencesProvider);
    switch (prefs.resumeBehavior) {
      case ResumeBehavior.alwaysStartOver:
        return Duration.zero;
      case ResumeBehavior.alwaysContinue:
        return resume;
      case ResumeBehavior.ask:
        final PlayAccountingPolicy? policy = ref
            .read(playAccountingPolicyProvider)
            .value;
        final bool ask =
            _askResumeNow &&
            isPartlyWatched(
              resume: resume,
              durationSeconds: d.card.durationSeconds,
              clearPercent:
                  policy?.config.resumeClearPercent ??
                  PlayAccountingConfig.defaultResumeClearPercent,
            );
        return ask ? null : resume;
    }
  }

  /// Opens [detail] at [at]: its original file, at once, with nothing
  /// checked first (D191, D193: main offers no other stream).
  Future<void> _open(SceneDetail detail, Duration at, {bool? autoPlay}) async {
    final PlayerService? svc = _service;
    if (svc == null) return;
    final PlayableScene scene = playableSceneFromDetail(detail);
    // D119.3: the video's shape is known from its file before it plays, so
    // the mini player window and the dock motion's landing are right from
    // the first frame (the reported size only confirms it).
    _seedMiniAspect(scene);
    final PlaybackSource? source = originalSource(scene);
    _rebuild(() {
      _detail = detail;
      _playable = scene;
      _localFailure = source == null
          ? MediaSourceFailure('No playable stream for scene ${scene.id}')
          : null;
    });
    if (source == null) {
      _skipMissing();
      return;
    }
    _startAccounting(detail);
    _armScrubber(svc, detail);
    final bool play =
        _playsNow(autoPlay ?? ref.read(playbackPreferencesProvider).autoplay);
    final Result<PlaybackSource> opened = await svc.open(
      PlayerOpenRequest(
        scene: scene,
        first: source,
        startAt: at,
        autoPlay: play,
      ),
    );
    _firstScene = false;
    // B16: a video that opens paused (playback "autoplay" preference off,
    // or a reopen of a paused one) keeps its pause controls.
    final bool held = svc is PlayerHeldOpen && (svc as PlayerHeldOpen).openHeld;
    if (mounted && _service == svc && (!play || held)) {
      _showControls(schedule: false);
    }
    if (mounted && _service == svc) {
      _captionsAfterOpen(svc, scene, opened is Ok<PlaybackSource>);
    }
  }

  /// Settings > Playback > "Show captions when available" (fork "Turn
  /// captions on by default"): captions in the device's language, once
  /// per scene, so turning them off is respected.
  Future<void> _captionsByDefault(PlayerService svc, PlayableScene s) async {
    if (_captionsAutoFor == s.id) return;
    _captionsAutoFor = s.id;
    if (!ref.read(appPreferencesProvider).captionsOn) return;
    if (svc.state.value.activeCaption != null) return;
    final SubtitleSource? pick = defaultCaption(
      svc.captionOptions,
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
    if (pick != null) await svc.selectCaption(pick);
  }

  /// Scrub-preview sprites load on the first scrub or once the video is
  /// ready (D71.5 r3 B3, [SpriteLoad]), through the image disk cache.
  void _armScrubber(PlayerService svc, SceneDetail d) {
    if (_sprites.value != null) return;
    _sprites.arm(svc.state, (ImageFetchCancel c) => _loadScrubber(svc, d, c));
  }

  Future<void> _loadScrubber(
    PlayerService svc,
    SceneDetail d,
    ImageFetchCancel cancel,
  ) async {
    final String? vtt = d.card.paths.vtt;
    final Uri? url = vtt == null ? null : Uri.tryParse(vtt);
    if (url == null || !url.hasScheme) return;
    final String id = d.card.id;
    final SessionImageLoader? images = ref.read(sessionImageLoaderProvider);
    final Result<SpriteScrubber> r = images == null
        ? await svc.loadScrubber(url)
        : await loadSpriteScrubber(spriteFetchVia(images, cancel: cancel), url);
    if (!mounted || _sceneId != id || cancel.isCancelled) {
      r.valueOrNull?.dispose();
      return;
    }
    if (r case Ok<SpriteScrubber>(:final SpriteScrubber value)) {
      _rebuild(() => _sprites.value = value);
    }
  }

  /// The video's shape (width / height) the mini player window is drawn
  /// with (D98.6), seeded from the scene's file metadata (D119.3) so the
  /// window has the right shape from its first frame and never has to
  /// reshape after it appears. A size the player reported itself wins: the
  /// seed is skipped then, and metadata that does not know the size keeps
  /// the shape the window already has.
  void _seedMiniAspect(PlayableScene scene) {
    final PlayerPresentation? pres = _pres;
    final PlayerService? svc = _service;
    if (pres == null || svc == null) return;
    if (!svc.state.value.size.isEmpty) return;
    final double? a = scene.metadataAspect;
    if (a == null) {
      // A new video that does not know its size must not wear the shape
      // of an earlier one that left without docking (P3-3): back to 16:9.
      // Not while docked (the expanding mini keeps its own shape) and not
      // for a next scene of this screen, which keeps the shape until its
      // own size is known.
      if (_firstScene && pres.controller.docked == null) {
        pres.controller.setVideoAspect(null);
      }
      return;
    }
    pres.controller.setVideoAspect(a);
  }

  /// Tells the mini player the video's shape (D98.6): its window and the
  /// dock motion's landing follow it; unknown (no picture yet) is 16:9.
  /// Applied at once unless the page is building; while it builds the
  /// callback gets a scheduled frame (P1-C1: a post-frame callback alone
  /// does not request one, so a report made outside a frame could wait
  /// indefinitely). An empty size keeps the shape the window already has
  /// until the new video's real size is known (P2-C3), docked (P2-C3) or
  /// not (D119.3), so a next scene never flashes 16:9.
  void _reportMiniAspect(PlayerSnapshot s) {
    final PlayerPresentation? pres = _pres;
    if (pres == null) return;
    final double? a = s.size.isEmpty ? null : s.aspectRatio;
    if (a == null && pres.controller.videoAspect != null) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) pres.controller.setVideoAspect(a);
      });
      SchedulerBinding.instance.scheduleFrame();
    } else {
      pres.controller.setVideoAspect(a);
    }
  }

  void _onSnapshot() {
    final PlayerService? svc = _service;
    if (svc == null || _disposed) return;
    final PlayerSnapshot s = svc.state.value;
    final PlayerSnapshot before = _last;
    _last = s;
    if (s.playing) {
      _restoredScene = null;
      _missing.onPlaying();
    }
    if (s.failure is MediaFileMissingFailure &&
        before.failure is! MediaFileMissingFailure) {
      _skipMissing();
    }
    if (s.status == PlayerStatus.disposed) {
      // Lost with its pool: the build opens the scene again on the next
      // lease (`_openWhenReady`), playing if it played; the loading look
      // stays meanwhile, with no controls and no retry of its own.
      if (before.status == PlayerStatus.disposed) return;
      _choice.lostPlaying =
          before.playing || _scrubWasPlaying || _takeSharedIntent();
      _run?.onPlaying(false);
      if (mounted) _rebuild(() => _dropScrubUnlessReady(s.status));
      return;
    }
    _nextPre.onSnapshot(s, currentId: _sceneId);
    if (s.playing != before.playing) {
      _run?.onPlaying(s.playing);
      if (s.playing) {
        _onStartedPlaying();
      } else if (_scrub == null) {
        _showControls(schedule: false);
      }
    }
    if (s.size != before.size) {
      _whenOpened(_fitFeedFull);
      _reportMiniAspect(s);
    }
    final bool ended = s.completed && !before.completed;
    if (_ab.active) {
      // A-B / chapter loop (R22): past B, before A or the end → A.
      final Duration? to = _ab.seekFor(s.position, completed: ended);
      if (to != null) {
        _seekTo(to);
        if (ended) unawaited(svc.play());
      }
    } else if (ended) {
      unawaited(_onEnded());
    }
    if (_showDebug &&
        mounted &&
        (s.buffering != before.buffering ||
            s.size != before.size ||
            s.speed != before.speed ||
            s.status != before.status ||
            !identical(s.attempts, before.attempts) ||
            s.activeSource != before.activeSource)) {
      _rebuild(() {}); // Stats for nerds follow these live.
    }
    if (s.status != before.status) {
      if (mounted) _rebuild(() => _dropScrubUnlessReady(s.status));
      if (s.status == PlayerStatus.failed) {
        _showControls(schedule: false);
        _scheduleQuietRetry();
      }
    }
    if (s.status == PlayerStatus.ready && s.playing && !before.playing) {
      _choice.retries = 0;
    }
    if (s.status == PlayerStatus.ready &&
        (before.status != PlayerStatus.ready ||
            s.instanceId != before.instanceId)) {
      _readTracks();
    }
  }

  void _onFailure(MediaFailure f) {
    if (f is! MediaTrackFailure || !mounted) return;
    showStashToast(
      context,
      message: AppLocalizations.of(context).playerTrackFailed,
    );
  }
}
