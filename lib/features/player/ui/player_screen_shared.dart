part of 'player_screen.dart';

/// Player screen: a reopen over another copy of the same scene (the copy
/// docked in the mini player, or another player page still on it) plays
/// that copy's player on instead of opening it a second time, waits for it
/// when it is still opening, and keeps one play count for the watch.

/// The player screens open now (registered in `initState`, removed when
/// they close). Memory: one entry per open player page (a few at most).
final Set<_PlayerScreenState> _openScreens = <_PlayerScreenState>{};

/// The accounting run of the screen that last started one on a player
/// (weak: gone with the player). A screen that takes over another copy's
/// player goes on from that copy's run (`_startAccounting`).
final Expando<PlayAccountingRun> _runOnPlayer = Expando<PlayAccountingRun>(
  'play accounting run',
);

/// The wait for a shared player still opening ([_waitShared]).
class _Shared {
  VoidCallback? wait;
  PlayerService? on;

  /// The wait would play once ready (playing, or autoplay on). Kept when
  /// the player is lost while opening, so the reopen on the next lease
  /// plays ([_takeSharedIntent]).
  bool play = false;

  /// A suggestion was opened beside a playing list: the player page opened
  /// next is over this one ([over]); this one waits under it, paused.
  bool suggesting = false;
  Object? over;
  PlayerService? held;
  VoidCallback? hold;
  bool resume = false;

  /// The video [resume] is about.
  String? resumeFor;
}

extension _PlayerScreenShared on _PlayerScreenState {
  /// Registers this screen; it opens over another copy of its scene when
  /// that scene is docked in the mini player or another open player page
  /// is on it (a reopen over a reopened page).
  void _registerScreen() {
    final String id = widget.sceneId;
    _overDocked =
        ref.read(miniPlayerProvider).sceneId == id ||
        _openScreens.any(
          (_PlayerScreenState o) => !o._disposed && o._sceneId == id,
        );
    for (final _PlayerScreenState o in _openScreens) {
      if (o._sh.suggesting && !o._disposed) o._coveredBy(this);
    }
    _openScreens.add(this);
  }

  /// This screen opened over another copy of its scene (docked in the mini
  /// player, or another player page; Play on the scene page or its card),
  /// and that copy still holds the scene's open player. This screen plays
  /// that player on, as it plays a Feed card's player on, instead of
  /// opening it a second time: a second open loads the video again, so the
  /// stage went black (the poster gate had already opened on the running
  /// picture) and playback jumped back to the saved point. A start point
  /// given with the reopen is a seek on the running video; there is no
  /// resume prompt. A copy still opening its player is attached to as
  /// well: this screen waits for that open (the loading look stays) and
  /// goes on from there, instead of a second open of the same player. The
  /// play count and played time go on from the other copy's (one
  /// continuous watch, one play).
  /// False: not such a player (not over another copy, alone on it, failed
  /// or at its end): it opens as usual.
  bool _continueShared(PlayerLease lease, SceneDetail detail) {
    final PlayerService? svc = _service;
    if (svc == null || !_sharedWithDocked(svc, lease)) return false;
    final PlayerSnapshot s = svc.state.value;
    final PlayableScene scene = playableSceneFromDetail(detail);
    // D260: "Play all" plays the running video from its beginning too.
    final Duration? at = _playsList
        ? Duration.zero
        : _firstScene && widget.startSeconds != null
        ? _seconds(widget.startSeconds!)
        : null;
    _askResumeNow = false;
    // The picture is on screen already: no poster over it (as on expand).
    _markPictureShowing();
    _rebuild(() {
      _detail = detail;
      _playable = scene;
      _localFailure = null;
      _resumeAsk = null;
    });
    _firstScene = false;
    // This screen goes on with the player: another copy waiting for it to
    // open stops waiting (only one plays it and seeks once it is ready).
    for (final _PlayerScreenState o in _openScreens) {
      if (!identical(o, this) && identical(o._service, svc)) {
        o._stopWaitingShared();
      }
    }
    _startAccounting(detail, shared: true);
    _run?.onPlaying(s.playing);
    _armScrubber(svc, detail);
    if (!s.isReady) {
      _waitShared(svc, scene, at);
      return true;
    }
    // Captions stay as the playing video has them.
    _captionsAutoFor = scene.id;
    _readTracks();
    _goOnShared(svc, s, at);
    // Its size is known already and will not change: a Feed full screen
    // turns to the video's orientation now (D66.10), as for a Feed player.
    _whenOpened(_fitFeedFull);
    return true;
  }

  /// Plays on the shared player [svc] (now [s]), from [at] when given.
  void _goOnShared(PlayerService svc, PlayerSnapshot s, Duration? at) {
    if (at != null) unawaited(svc.seekTo(at));
    if (s.playing) {
      _scheduleHide();
    } else if (ref.read(playbackPreferencesProvider).autoplay) {
      unawaited(svc.play());
    } else {
      _showControls(schedule: false); // B16: opened paused.
    }
  }

  /// The other copy's open of [svc] is still under way: once it is ready
  /// this screen goes on as with a running player (captions by default,
  /// the start point, play; [_onSnapshot] reads the tracks). A failed or
  /// lost open is left to this screen's own quiet retry and reopen
  /// ([_onSnapshot]; a lost one reopens playing when this wait would have
  /// played, [_takeSharedIntent]); a close or a move to another scene
  /// first ends the wait.
  void _waitShared(PlayerService svc, PlayableScene scene, Duration? at) {
    _stopWaitingShared();
    final String id = scene.id;
    void check() {
      final PlayerSnapshot v = svc.state.value;
      if (v.status == PlayerStatus.opening) return;
      _stopWaitingShared(keepIntent: v.status == PlayerStatus.disposed);
      if (_disposed || !identical(_service, svc) || _sceneId != id) return;
      if (!v.isReady) return;
      unawaited(_captionsByDefault(svc, scene));
      _goOnShared(svc, v, at);
    }

    _sh
      ..wait = check
      ..on = svc
      ..play =
          svc.state.value.playing ||
          ref.read(playbackPreferencesProvider).autoplay;
    svc.state.addListener(check);
  }

  /// Ends the wait of [_waitShared]; [keepIntent]: the player was lost
  /// while opening, and its reopen still plays when the wait would have.
  void _stopWaitingShared({bool keepIntent = false}) {
    final VoidCallback? l = _sh.wait;
    final PlayerService? on = _sh.on;
    _sh
      ..wait = null
      ..on = null;
    if (!keepIntent) _sh.play = false;
    if (l != null) on?.state.removeListener(l);
  }

  /// Another open player page (not the mini player) plays this screen's
  /// player for the same scene: a reopen over a reopened page. This one
  /// does not dock then ([_canDock]): docked, its window would sit under
  /// that page, which covers it, so the cover pause stopped the video the
  /// page shows and both holds stayed. It closes instead, as a pop does,
  /// and the run goes back to that page ([_handBackRun]).
  ///
  /// The same for a suggestion's page over a playing list: it closes, back
  /// to the list.
  bool get _playerOnAnotherPage {
    if (_openScreens.any(
      (_PlayerScreenState o) => identical(o._sh.over, this),
    )) {
      return true;
    }
    final PlayerService? svc = _service;
    if (svc == null) return false;
    return _openScreens.any(
      (_PlayerScreenState o) =>
          !identical(o, this) &&
          !o._disposed &&
          !o._isMini &&
          identical(o._service, svc) &&
          o._sceneId == _sceneId,
    );
  }

  /// A player lost under this page and a newer page on the same scene
  /// (pushed over this one) are reopened on the next lease: only the
  /// newer page opens it, with its own play intent; this one takes the
  /// same player without an open, as a page below a reopen does (the run
  /// comes back to it when that page closes, [_handBackRun]). Before, both
  /// opened it (the first one paused, the second playing). True when this
  /// page joined that open; false: this page is the newest, it opens.
  bool _joinNewerReopen(SceneDetail detail) {
    final PlayerService? svc = _service;
    if (svc == null) return false;
    bool newer = false;
    for (final _PlayerScreenState o in _openScreens) {
      if (identical(o, this)) {
        newer = true;
        continue;
      }
      if (!newer || o._disposed || o._sceneId != _sceneId) continue;
      final bool reopens = o._openedId == o._sceneId && o._playerLost;
      final bool opened =
          identical(o._service, svc) && o._serviceId == o._sceneId;
      if (!reopens && !opened) continue;
      _askResumeNow = false;
      _rebuild(() {
        _detail = detail;
        _playable = playableSceneFromDetail(detail);
        _localFailure = null;
        _resumeAsk = null;
      });
      _firstScene = false;
      _sh.play = false;
      _armScrubber(svc, detail);
      return true;
    }
    return false;
  }

  /// This page moved on to another scene (Next, a swipe) while a page
  /// below still holds the old scene's player [old]: that page is covered,
  /// so the old video is paused (as the mini player pauses when covered;
  /// it shows paused when this page closes) and a wait of that page for
  /// it to open ends, so it does not start it unseen. Before, the old
  /// scene went on playing, heard under the new one.
  void _pauseUnderneath(PlayerService old) {
    for (final _PlayerScreenState o in _openScreens) {
      if (!identical(o, this) && identical(o._service, old)) {
        o._stopWaitingShared();
      }
    }
    unawaited(old.pause());
  }

  /// Whether a wait for the lost player would have played it (read once).
  bool _takeSharedIntent() {
    final bool play = _sh.play;
    _sh.play = false;
    return play;
  }

  /// [svc] is the open player of this screen's first scene and another
  /// copy holds it too, ready or still opening ([_continueShared] plays it
  /// on). Only the scene the screen opened with: a later scene of this
  /// screen opens as usual.
  bool _sharedWithDocked(PlayerService svc, PlayerLease lease) {
    if (!_overDocked || !_firstScene || _sceneId != widget.sceneId) {
      return false;
    }
    final PlayerSnapshot s = svc.state.value;
    final bool open = s.isReady || s.status == PlayerStatus.opening;
    return lease.holders(_sceneId) >= 2 && open && !s.completed;
  }

  /// Speed and loop of this screen on the player [svc] it just took. A
  /// player played on from another copy keeps the speed it runs at, and
  /// this screen shows that speed (nothing changes at the handover); its
  /// loop is this screen's (off: a loop left on would never end, so no Up
  /// next, while the menu showed it off). Any other player gets the
  /// screen's speed and loop when they are not the defaults.
  void _alignSpeedAndLoop(PlayerService svc, PlayerLease lease) {
    if (_sharedWithDocked(svc, lease)) {
      final double running = svc.state.value.speed;
      if (running != _currentSpeed) _speed = running;
      unawaited(svc.setLooping(_loop));
      return;
    }
    final double speed = _currentSpeed;
    if (speed != 1) unawaited(svc.setPlaybackSpeed(speed));
    if (_loop) unawaited(svc.setLooping(true));
  }

  /// [shared]: this screen goes on with another copy's player
  /// ([_continueShared]); its run goes on from that copy's (one continuous
  /// watch counts one play).
  void _startAccounting(SceneDetail d, {bool shared = false}) {
    if (_run != null && _run!.sceneId == d.card.id) return;
    _run?.release();
    final PlayAccountingRun? before = shared ? _runOnPlayer[_service!] : null;
    _newRun(
      d,
      before != null && before.sceneId == d.card.id ? before.handOver() : null,
    );
  }

  void _newRun(SceneDetail d, PlayAccountingCarry? carry) {
    final PlayerService svc = _service!;
    final String? server = ref.read(playbackServerIdProvider);
    if (carry == null) _sender.startWatch(server, d.card.id);
    if (dataStamps[d] case final int read) {
      _sender.noteServer(
        server,
        d.card.id,
        resumeTimeSeconds: d.card.resumeTimeSeconds,
        stamp: read,
      );
    }
    final PlayAccountingPolicy? policy = ref
        .read(playAccountingPolicyProvider)
        .value;
    final PlayAccountingRun run = _run = PlayAccountingRun(
      sceneId: d.card.id,
      durationSeconds: d.card.durationSeconds,
      config: policy?.config ?? const PlayAccountingConfig(),
      now: ref.read(playAccountingClockProvider),
      // The page's player for the scene: a reopen (`_openWhenReady`)
      // replaces it, and the run goes on with the new one.
      position: () => ((_serviceId == d.card.id ? _service : null) ?? svc)
          .state
          .value
          .position
          .inMilliseconds,
      sender: _sender,
      serverId: ref.read(playbackServerIdProvider),
      onSaved: _savedScenes.addAll,
      carry: carry,
      // D260: started from the beginning, the stored resume point stays
      // until playback reaches it.
      keepResumeMs: _playsList ? _resumePointOf(d).inMilliseconds : 0,
    );
    _runOnPlayer[svc] = run;
  }

  /// Closing while another open player page still plays [svc] and handed
  /// its run to this one (a reopen over a reopened page, closed again):
  /// that page's run goes on from this one's, so the watch it shows again
  /// is still saved and counted once. Also when this page moves to
  /// another scene (Next, a swipe; `_switchTo`). True when it took the run
  /// (this run's pending time is saved by the hand-over). The newest such
  /// page takes it: with three stacked pages, the one now on top.
  bool _handBackRun(PlayAccountingRun run, PlayerService? svc) {
    if (svc == null || run.tracker.isReleased) return false;
    for (final _PlayerScreenState o in _openScreens.toList().reversed) {
      final PlayAccountingRun? theirs = o._run;
      final SceneDetail? d = o._detail;
      if (identical(o, this) ||
          o._disposed ||
          !identical(o._service, svc) ||
          theirs == null ||
          !theirs.tracker.isReleased ||
          theirs.sceneId != run.sceneId ||
          d == null ||
          d.card.id != run.sceneId) {
        continue;
      }
      o._newRun(d, run.handOver());
      final PlayerSnapshot s = svc.state.value;
      o._run?.onPlaying(s.playing);
      final PlayableScene? scene = o._playable;
      if (s.status == PlayerStatus.opening && scene != null) {
        o._waitShared(svc, scene, null);
      }
      return true;
    }
    return false;
  }
}
