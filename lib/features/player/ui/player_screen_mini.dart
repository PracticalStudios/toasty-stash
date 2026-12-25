part of 'player_screen.dart';

/// Player screen: the mini player (D52.8, YouTube).
///
/// * Dock (D158 Q1 B): a pull down on the embedded video follows the
///   finger; only the video flies toward the mini player (clipped to its
///   own rect, no bands), while the page around it slides down and fades
///   out fast with no scale and the app shows through
///   ([PlayerDockMotion]). A release past
///   [MiniPlayerTokens.dockThreshold] of the way or a fling lands it in
///   [MiniPlayerTokens.release] with a small snap, then the mini
///   player's controls fade in; anything less goes back. The collapse
///   chevron and Back dock with the same motion (Back leaves a fullscreen
///   entered by hand first, D47). Fullscreen docks at once. Where there is
///   no dock (no shell, or Feed / Reels under the player) they close the
///   player as before.
/// * Docked, this same state draws [MiniPlayerWindow] in the shell (D62:
///   a floating video window in the video's aspect ratio, D98.6): the video keeps playing, Up next keeps
///   going (autoplay plays the next scene straight away), and a double
///   tap or its expand button grows it back into the full player. Covered by another full-screen page it pauses, and
///   plays again when uncovered.
extension _PlayerScreenMini on _PlayerScreenState {
  /// A Feed tap's fullscreen never docks (D66.10), nor a page with another
  /// player page on the same player ([_playerOnAnotherPage]): it closes,
  /// and that page plays on.
  bool get _canDock =>
      !_feedFull && (_pres?.canDock ?? false) && !_playerOnAnotherPage;

  bool get _isMini => _pres?.mini ?? false;

  /// The route's overlay lets the app show under the player while it
  /// moves; opaque again at rest (the app below is not painted then).
  void _setSeeThrough(bool on) {
    if (!mounted) return;
    _pres?.controller.uncovering = on;
    if (on == _seeThrough) return;
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    if (route != null && route.isActive && route.overlayEntries.isNotEmpty) {
      route.overlayEntries.first.opaque = !on;
    }
    _rebuild(() => _seeThrough = on);
  }

  /// Where the video lands (global coordinates).
  Rect get _dockTarget => _pres!.target(context).video;

  double get _pullTravel {
    // The stage may already be unmounted while a pull ends (a route popped
    // mid-pull; [_pullEnd] waits out a frame that tears it down): a defunct
    // element throws from findRenderObject; no distance to follow then.
    final BuildContext? stageContext = _stageKey.currentContext;
    if (stageContext == null || !stageContext.mounted) return 1;
    final RenderObject? stage = stageContext.findRenderObject();
    if (stage is! RenderBox || !stage.hasSize) return 1;
    final double top = stage.localToGlobal(Offset.zero).dy;
    return (_dockTarget.top - top).clamp(1.0, double.infinity);
  }

  /// Pull down on the video: follows the finger.
  void _pullDown(double dy) {
    final PlayerDockMotion? m = _dockMotion;
    if (m == null || !_canDock) return;
    if (!_seeThrough) {
      _hideControls();
      _setSeeThrough(true);
    }
    m.follow(dy / _pullTravel, reduced: StashMotion.reduced(context));
  }

  /// The finger lifted: dock, or back to the full player.
  Future<void> _pullEnd(double dy, double vy) async {
    // Ended by a gesture layer disposed while the frame builds or tears
    // down the tree: this screen and its stage may be inactive then
    // (`mounted` still true, any look-up throws "inactive element"). The
    // frame ends that state (unmounted or active again), so follow on then.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      await SchedulerBinding.instance.endOfFrame;
    }
    final PlayerDockMotion? m = _dockMotion;
    if (m == null || !mounted) return;
    final double travel = _pullTravel;
    final bool dock =
        _canDock &&
        vy > -MiniPlayerTokens.flingVelocity &&
        (vy >= MiniPlayerTokens.flingVelocity ||
            m.value >= MiniPlayerTokens.dockThreshold ||
            dy >= MiniPlayerTokens.dockDistance);
    final bool reduced = StashMotion.reduced(context);
    if (dock) {
      if (await m.settle(1, velocity: vy / travel, reduced: reduced)) {
        _dockNow(landed: true);
      }
      return;
    }
    if (await m.settle(0, velocity: vy / travel, reduced: reduced)) {
      _setSeeThrough(false);
    }
  }

  /// The chevron, Back or a swipe down: dock (animated), or close where
  /// there is no dock.
  Future<void> _minimise() async {
    _closeMenu();
    final PlayerDockMotion? m = _dockMotion;
    if (m == null || !_canDock) {
      _feedFull ? _closeToFeed() : _close();
      return;
    }
    if (_fullscreenIn(context)) {
      _rebuild(() => _fullscreenFlag = false);
      _dockNow();
      return;
    }
    _hideControls();
    final bool reduced = StashMotion.reduced(context);
    final bool wasSeeThrough = _seeThrough;
    _setSeeThrough(true);
    if (!reduced && !wasSeeThrough) {
      // ux-motion r1 P1-3 (build before move): the uncovered app rebuilds
      // on the next frame (its tickers come back) and the shell's bars
      // re-attach on the one after it (a shell relayout). The page still
      // covers the screen then, so the dock starts moving only after
      // those two frames, and no moving frame pays for them.
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted) return;
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted || m.moving) return;
      if (!(ModalRoute.isCurrentOf(context) ?? true)) {
        // A page came over the player meanwhile (OC131): dock under it.
        _dockOver();
        return;
      }
    }
    if (await m.settle(1, reduced: reduced)) _dockNow(landed: true);
  }

  /// Hands this screen to the shell's mini player and closes its own
  /// route. A page pushed over the player while the dock moved is left
  /// where it is: this route stays empty under it and pops itself once
  /// that page goes ([_PlayerRouteBodyState]). [landed]: the dock motion
  /// brought the video onto the window, whose controls then fade in
  /// (D158).
  void _dockNow({bool landed = false}) {
    final PlayerPresentation? pres = _pres;
    if (!mounted || pres == null || pres.mini) return;
    if (identical(pres.controller.docked, pres.slot)) return;
    _landingControls = landed;
    if (_lock != _OrientationLock.none) {
      _lock = _OrientationLock.none;
      _releaseOrientation();
    }
    // Read before the hand-off: this screen's element moves to the shell
    // on the next build, and the route tells the navigator which one goes.
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    _markPictureShowing();
    pres.controller.dock(pres.slot, _sceneId);
    if (route == null || route.isCurrent) Navigator.of(context).pop();
  }

  /// The dock was still moving when another page was pushed over the
  /// player: that route is ticker-muted, so the spring would never land
  /// and the mini player would never appear (OC131). The dock jumps to
  /// its end and the player is handed to the shell now, under the page.
  void _dockOver() {
    final PlayerDockMotion? m = _dockMotion;
    final PlayerPresentation? pres = _pres;
    if (!mounted || m == null || pres == null || pres.mini) return;
    if (identical(pres.controller.docked, pres.slot)) return;
    _hideControls();
    m.jumpTo(1);
    _dockNow();
  }

  /// Back in a route after the mini player: the video grows out of the
  /// window while the page slides up and fades in with it (D158, the dock
  /// backwards without the snap).
  void _grow() {
    final PlayerDockMotion? m = _dockMotion;
    if (m == null) return;
    _seeThrough = true;
    if (StashMotion.reduced(context)) {
      m.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) => _opaqueAgain());
      return;
    }
    m.jumpTo(1);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // The page came without its own transition and see-through; keep
      // it so until the video is in place.
      if (await m.settle(0, grow: true)) _opaqueAgain();
    });
  }

  void _opaqueAgain() {
    if (!mounted) return;
    _seeThrough = true;
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    if (route != null && route.overlayEntries.isNotEmpty) {
      route.overlayEntries.first.opaque = true;
    }
    _rebuild(() => _seeThrough = false);
  }

  /// The full page with the dock motion (and no motion outside a route).
  Widget _dockFrame(BuildContext context, Widget page) {
    final PlayerPresentation? pres = _pres;
    final PlayerDockMotion? m = _dockMotion;
    if (pres == null || m == null) return page;
    // A page pushed over the player while the dock is moving (OC131):
    // the route below it is ticker-muted, so the spring would never land.
    // The dock finishes under that page ([_dockOver]); a player still
    // growing back out is left to finish when that page goes.
    if (m.moving &&
        m.settlingTo == 1 &&
        !identical(pres.controller.docked, pres.slot) &&
        !(ModalRoute.isCurrentOf(context) ?? true)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _dockOver());
    }
    return PlayerDockTransform(
      motion: m,
      stageKey: _stageKey,
      target: pres.target(context).video,
      // Read at paint time: the bottom bar the window sits on can move
      // (re-attach, auto-hide) while the video flies, and the page is not
      // rebuilt during the motion (the first-dock hop, D158).
      targetOf: _liveDockTarget(context, pres),
      videoAspect: pres.controller.videoAspect,
      child: page,
    );
  }

  /// Where the window is at paint time: this build's window metrics with
  /// the controller's live bottom bar edge, corner, size and shape.
  Rect Function() _liveDockTarget(
    BuildContext context,
    PlayerPresentation pres,
  ) {
    final Size size = MediaQuery.sizeOf(context);
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final TextDirection direction = Directionality.of(context);
    final MiniPlayerController c = pres.controller;
    return () => MiniPlayerGeometry.of(
      size: size,
      padding: padding,
      bottom: c.dockBottom,
      keyboard: keyboard,
      corner: c.corner,
      share: c.shareFor(size),
      aspect: c.aspect,
      direction: direction,
    ).video;
  }

  /// The stage in its place on the page: drawn apart from the page, over
  /// it, while the video flies (D158).
  Widget _dockVideo(Widget stage) =>
      PlayerDockVideo(motion: _dockMotion, child: stage);

  /// The pull-down callbacks for the stage, when a dock is there and the
  /// player is not fullscreen (a swipe down there leaves fullscreen).
  bool _pullsToDock(bool fullscreen) =>
      !fullscreen && _dockMotion != null && _canDock;

  // ------------------------------------------------------------- docked

  Widget _miniPlayer(BuildContext context, PlayerPresentation pres) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applySystemUi(false);
      _followCover(TickerMode.valuesOf(context).enabled);
    });
    // Covered by a full-screen page: rebuilt (and paused) when it comes.
    TickerMode.valuesOf(context);
    final SceneDetail? d = _detail;
    final ImageProvider? poster = switch (d?.card.paths.screenshot) {
      final String url when url.isNotEmpty =>
        ref.watch(sessionImageLoaderProvider)?.provider(url),
      _ => null,
    };
    // D158: a window the dock motion landed shows its controls (fading
    // in), once, then they hide as after a tap.
    final bool landing = _landingControls;
    _landingControls = false;
    // D241: a list opening the scene this window plays now grows it
    // back; the controller knows that scene (kept in step on every scene
    // change, [_switchTo], and here for the window's first build).
    pres.controller
      ..playing(_sceneId)
      ..offerExpand(this, () => _expandFromList(pres));
    return MiniPlayerWindow(
      showControlsOnStart: landing,
      waitingForChoice: _resumeAsk != null,
      geometry: pres.geometry!,
      live: () => pres.target(context),
      title: d?.card.displayTitle ?? '',
      service: _service,
      surfaceKey: _surfaceKey,
      poster: poster,
      captionStyle: ref.watch(playerSessionPrefsProvider).captionStyle,
      onPlayPause: _miniPlayPause,
      onExpand: () => _expand(pres),
      onClose: pres.controller.close,
      onPlace: pres.controller.place,
    );
  }

  void _miniPlayPause() {
    _coverPaused = false;
    if (_resumeAsk != null) {
      // The resume prompt waits in the full player; the mini player's
      // play continues from the resume point (its first choice).
      _onResumeChoice(true, false);
      return;
    }
    _togglePlay();
  }

  void _expand(PlayerPresentation pres) {
    final String id = _sceneId;
    _markPictureShowing();
    pres.controller.withdrawExpand(this);
    pres.controller.expand(id);
    GoRouter.of(context).push(AppRoutes.playerScene(id));
  }

  /// D241: the docked scene was opened again from a list, card or link
  /// ([MiniPlayerController.expandIfShowing]): the same expand as the
  /// window's own button. A page covering the window (search, a sheet
  /// route) paused it ([_followCover]); that pause was ours, so the video
  /// plays on as it did before the cover. False when this screen is not
  /// the mini player on screen now (the caller opens the scene as usual).
  bool _expandFromList(PlayerPresentation pres) {
    if (!mounted || _disposed || !_isMini) return false;
    final bool ours = _coverPaused;
    _coverPaused = false;
    _expand(pres);
    // After the expand: no longer the mini player, so the cover still up
    // does not pause it again ([_onStartedPlaying]).
    if (ours) unawaited(_service?.play());
    return true;
  }

  /// The video is moving between the full and the mini player with its
  /// picture on screen (past its first frame: the service's first-frame
  /// signal, or the position moved for a service without one, blips
  /// level 1): the poster gate of
  /// the place it lands in opens at once ([FirstFrameGate.markShowing]),
  /// so neither a poster nor an empty frame flashes over the running video
  /// (black-blip fix: the mini player's expand). A player still opening,
  /// or idle at the resume prompt, is not marked: its poster stays until
  /// its first frame.
  void _markPictureShowing() {
    final PlayerService? s = _service;
    if (s == null) return;
    final PlayerSnapshot v = s.state.value;
    if (v.status == PlayerStatus.ready &&
        !v.size.isEmpty &&
        !v.buffering &&
        (v.firstFrame ?? v.position > Duration.zero)) {
      FirstFrameGate.markShowing(s, v);
    }
  }

  /// The player went from not playing to playing. A mini player that was
  /// still loading when a full-screen page covered it is paused now: the
  /// cover's own check ([_followCover], run by the build) saw no playing
  /// video.
  void _onStartedPlaying() {
    _scheduleHide();
    // Not inside the player's notification: the service still reports this
    // "playing" snapshot after it (VideoActivity). All is checked again.
    scheduleMicrotask(() {
      // `docked` is null once an expand or a close is under way.
      if (mounted &&
          !_disposed &&
          _isMini &&
          _pres?.controller.docked != null &&
          !TickerMode.valuesOf(context).enabled) {
        _followCover(false); // Pauses only a video still playing.
      }
    });
  }

  /// Paused while a full-screen page covers the mini player; plays again
  /// when it is uncovered (only when that pause was ours).
  void _followCover(bool shown) {
    final PlayerService? svc = _service;
    if (svc == null || !_isMini) return;
    if (!shown && svc.state.value.playing) {
      _coverPaused = true;
      unawaited(svc.pause());
    } else if (shown && _coverPaused) {
      _coverPaused = false;
      unawaited(svc.play());
    }
  }
}
