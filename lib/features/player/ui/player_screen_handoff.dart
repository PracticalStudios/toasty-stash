part of 'player_screen.dart';

/// Player screen: playing on the Feed card's live preview player (D71.5,
/// owner: "just reuse the player").
///
/// A Feed tap hands the card's inline player to this screen
/// ([LivePlayer]): the same native player and texture, already buffered
/// and playing, so the video keeps playing through the open animation —
/// no second stream, no rebuffer, no black stage. The screen plays it
/// with sound unless the user muted (D75.2), stops its looping and applies
/// the player's speed. It keeps the preview's stream: switching streams
/// replaces the native player, and the new texture has no picture until
/// its first frame (measured on the emulator: 0.4 s of empty stage in the
/// middle of playback), so no automatic switch is made; the quality menu
/// still switches on request. On close on that scene the player goes back
/// to the Feed card, which plays on from there (muted unless the user
/// unmuted, D75.2).

/// Longest wait of the Feed fullscreen's turn to the video's orientation
/// for the open to be drawn (review r1 P2-3).
const Duration _fitWait = Duration(milliseconds: 600);

/// The Feed player this screen plays on, until it closes.
class _Live {
  LivePlayer? player;

  /// Waits for an adopted player that was still opening to be ready, to
  /// play it then (review r1 P2-4).
  VoidCallback? waitReady;

  /// Pending orientation fit after the open (cancelled on close).
  Timer? fitCap;

  /// A scene the Feed pager offered a warm player for (D194), shown like
  /// the first one until adopted.
  String? offered;
}

extension _PlayerScreenHandoff on _PlayerScreenState {
  /// The live player offered for this scene, adopted into [lease]; null
  /// when none was offered (or the lease cannot adopt one).
  PlayerService? _adoptLive(PlayerLease lease) {
    final LivePlayer? live = _container
        .read(playerLaunchesProvider)
        .takeLive(_sceneId);
    _live.offered = null;
    if (live == null) return null;
    // A preview still opening is adopted too: it goes on buffering instead
    // of a second open from scratch (review r1 P2-4).
    final PlayerStatus st = live.service.state.value.status;
    if (lease is! PlayerLeaseAdopt ||
        st == PlayerStatus.failed ||
        st == PlayerStatus.disposed) {
      live.giveBack();
      return null;
    }
    _live.player = live;
    return (lease as PlayerLeaseAdopt).adopt(_sceneId, live.service);
  }

  /// The Feed player offered for this scene, before this screen adopts it
  /// (it is shown meanwhile); null otherwise.
  PlayerService? _peekLive() =>
      _openedId == null && (_firstScene || _live.offered == _sceneId)
      ? _container.read(playerLaunchesProvider).peekLive(_sceneId)?.service
      : null;

  /// Plays on the adopted [svc]: no open, no seek, no resume prompt.
  void _continueLive(SceneDetail detail, PlayerService svc) {
    final PlayableScene scene = playableSceneFromDetail(detail);
    final PlayerSnapshot s = svc.state.value;
    _rebuild(() {
      _detail = detail;
      _playable = scene;
      _localFailure = null;
      _resumeAsk = null;
    });
    _firstScene = false;
    // The adopted player is already open: its video tracks are read in the
    // background now, as after a normal open.
    if (svc.state.value.status == PlayerStatus.ready) _readTracks();
    // Sound as the player plays it (the card may have played muted):
    // on, unless the user muted (D75.2).
    if (svc is PlayerVolumeControl) {
      final bool muted = ref.read(playerSessionPrefsProvider).muted;
      unawaited((svc as PlayerVolumeControl).setVolume(muted ? 0 : 1));
    }
    unawaited(svc.setLooping(_loop));
    unawaited(svc.setPlaybackSpeed(_currentSpeed));
    _startAccounting(detail);
    _run?.onPlaying(s.playing);
    _armScrubber(svc, detail);
    unawaited(_captionsByDefault(svc, scene));
    if (s.playing) {
      _scheduleHide();
    } else if (!s.isReady) {
      // Still opening: it plays once ready (its open did not autoplay).
      void ready() {
        if (!svc.state.value.isReady) return;
        _stopWaitingReady(svc);
        if (!_disposed && identical(_service, svc)) unawaited(svc.play());
      }

      _live.waitReady = ready;
      svc.state.addListener(ready);
    } else if (ref.read(playbackPreferencesProvider).autoplay) {
      unawaited(svc.play());
    }
    // The video's size is known already: the Feed fullscreen turns to
    // the video's orientation (D66.10) once the open is done (a turn
    // during it is harmless too, review r2 N1).
    _whenOpened(_fitFeedFull);
  }

  /// This screen opened over its own scene docked in the mini player (Play
  /// on the scene page or its card while it is docked), and the docked
  /// copy still holds the scene's open player. This screen plays that
  /// player on, as it plays a Feed card's player on, instead of opening it
  /// a second time: a second open loads the video again, so the stage went
  /// black (the poster gate had already opened on the running picture) and
  /// playback jumped back to the saved point. A start point given with the
  /// reopen is a seek on the running video; there is no resume prompt.
  /// False: not such a player (not over its docked copy, alone on it,
  /// still opening, failed or at its end): it opens as usual.
  bool _continueShared(PlayerLease lease, SceneDetail detail) {
    final PlayerService? svc = _service;
    if (svc == null || !_sharedWithDocked(svc, lease)) return false;
    final PlayerSnapshot s = svc.state.value;
    final PlayableScene scene = playableSceneFromDetail(detail);
    final Duration? at = _firstScene && widget.startSeconds != null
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
    // Captions stay as the playing video has them.
    _captionsAutoFor = scene.id;
    _readTracks();
    _startAccounting(detail);
    _run?.onPlaying(s.playing);
    _armScrubber(svc, detail);
    if (at != null) unawaited(svc.seekTo(at));
    if (s.playing) {
      _scheduleHide();
    } else if (ref.read(playbackPreferencesProvider).autoplay) {
      unawaited(svc.play());
    } else {
      _showControls(schedule: false); // B16: opened paused.
    }
    // Its size is known already and will not change: a Feed full screen
    // turns to the video's orientation now (D66.10), as for a Feed player.
    _whenOpened(_fitFeedFull);
    return true;
  }

  /// [svc] is the open player of this screen's first scene and its docked
  /// copy holds it too ([_continueShared] plays it on). Only the scene the
  /// screen opened with: a later scene of this screen opens as usual.
  bool _sharedWithDocked(PlayerService svc, PlayerLease lease) {
    if (!_overDocked || !_firstScene || _sceneId != widget.sceneId) {
      return false;
    }
    final PlayerSnapshot s = svc.state.value;
    return lease.holders(_sceneId) >= 2 && s.isReady && !s.completed;
  }

  /// Speed and loop of this screen on the player [svc] it just took. A
  /// player played on from the docked copy keeps the speed it runs at, and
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

  void _stopWaitingReady(PlayerService svc) {
    final VoidCallback? l = _live.waitReady;
    _live.waitReady = null;
    if (l != null) svc.state.removeListener(l);
  }

  /// Runs [f] once this page's open has been drawn (at once when it has),
  /// but no later than [_fitWait] from now: a rotation during the open
  /// would cut it, and a slow open must not hold the rotation for seconds
  /// (review r1 P2-3). Never runs once the page is closing or covered:
  /// a fit after Back turned the Feed sideways.
  void _whenOpened(VoidCallback f) {
    final ValueListenable<bool>? opened = PageOpenMotion.openedOf(context);
    final Animation<double>? a = ModalRoute.of(context)?.animation;
    bool ran = false;
    void run() {
      if (ran || !mounted) return;
      ran = true;
      _live.fitCap?.cancel();
      final ModalRoute<Object?>? route = ModalRoute.of(context);
      final AnimationStatus? s = route?.animation?.status;
      if (route != null &&
          (!route.isCurrent ||
              s == AnimationStatus.reverse ||
              s == AnimationStatus.dismissed)) {
        return;
      }
      f();
    }

    final bool open = opened != null
        ? opened.value
        : a == null || a.status == AnimationStatus.completed;
    if (open) {
      WidgetsBinding.instance.addPostFrameCallback((_) => run());
      return;
    }
    late final void Function(AnimationStatus) status;
    void done() {
      if (opened != null ? opened.value : a!.isCompleted) {
        opened?.removeListener(done);
        a?.removeStatusListener(status);
        run();
      }
    }

    status = (AnimationStatus _) => done();
    opened?.addListener(done);
    if (opened == null) a!.addStatusListener(status);
    _live.fitCap?.cancel();
    _live.fitCap = Timer(_fitWait, () {
      opened?.removeListener(done);
      a?.removeStatusListener(status);
      run();
    });
  }

  /// On close: the adopted player goes back to where it came from (the
  /// Feed card plays on) when this screen still plays it; true when it
  /// did. Any offer nobody took is given back too.
  bool _giveLiveBack(PlayerService? svc, String? id, PlayerLease? lease) {
    _container
        .read(playerLaunchesProvider)
        .takeLive(widget.sceneId)
        ?.giveBack();
    _live.fitCap?.cancel();
    final LivePlayer? live = _live.player;
    _live.player = null;
    if (live != null) _stopWaitingReady(live.service);
    if (live == null ||
        svc == null ||
        id != live.sceneId ||
        !identical(svc, live.service) ||
        lease is! PlayerLeaseAdopt) {
      // Released with the page (it moved on to another scene): the card
      // it came from forgets it.
      live?.dropped?.call();
      return false;
    }
    // The hold ends here; the player goes back only when this was the
    // last one (another screen on the scene keeps it otherwise).
    final PlayerService? mine = (lease as PlayerLeaseAdopt).detach(id!);
    if (mine != null) live.giveBack();
    return true;
  }
}
