part of 'player_screen.dart';

/// The Feed pager of this screen (D194): its warm players, the drag
/// offset and the slide's motion.
class _Pager {
  _Pager() {
    gate.addListener(() {
      if (gate.open) opened?.call();
    });
  }

  PagerPlayers? players;

  /// The cover's gate opened (set by the screen).
  VoidCallback? opened;

  /// The scene the pager moved to: the stage shows the old video no more
  /// (its warm player, or the loading look until it opens).
  String? blank;

  /// That scene's screenshot (the stage's poster before its scene loads).
  String? blankPoster;

  /// The page that slid in, kept over the stage until the new player's
  /// first frame is on its surface (never a black swap, blips s13).
  PagerPage? cover;
  final FirstFrameGate gate = FirstFrameGate();
  PlayerService? watched;
  Timer? coverCap;

  final ValueNotifier<double> drag = ValueNotifier<double>(0);
  AnimationController? motion;

  /// What the running slide does when it ends.
  VoidCallback? settled;

  /// Ends a running slide at once (a new drag during it).
  void finish() {
    final AnimationController? c = motion;
    final VoidCallback? done = settled;
    motion = null;
    settled = null;
    c?.dispose();
    done?.call();
  }

  void watch(PlayerService? svc) {
    if (identical(watched, svc)) return;
    watched?.state.removeListener(_snapshot);
    watched = svc;
    svc?.state.addListener(_snapshot);
    if (svc != null) gate.attach(svc.state.value, service: svc);
  }

  void _snapshot() {
    final PlayerService? svc = watched;
    if (svc != null) gate.update(svc.state.value);
  }

  void dropCover() {
    cover = null;
    coverCap?.cancel();
    coverCap = null;
    watch(null);
  }

  void dispose() {
    dropCover();
    gate.dispose();
    motion?.dispose();
    motion = null;
    unawaited(players?.dispose());
    players = null;
    drag.dispose();
  }
}

/// How long the slide takes to finish or go back (Reels' page settle).
const Duration _pagerSettle = Duration(milliseconds: 220);

/// Share of the screen's height a drag must pass to move on (or a fling).
const double _pagerCommit = 0.2;

/// A drag with nothing that way gives way only this much of the finger.
const double _pagerGiveWay = 0.3;

/// Longest the slid-in page covers the stage: a video that does not start
/// shows the stage's own loading look then (D199).
const Duration _pagerCoverCap = Duration(seconds: 2);

/// Player screen: the Feed's next-video pager (D194, Q1-Q4 A).
///
/// A video opened from a Feed card plays in full screen (D66.10); there a
/// vertical drag pages through the pager's own For you pick (Up next is
/// that pick, `feed_pager_up_next.dart`): up = the next video, down = the
/// previous one, the video following the finger like Reels. Next,
/// Previous and autoplay walk the same list. On the first video a drag
/// down does what it did before the pager: it leaves the full screen for
/// the watch page; with no next video yet (the pick still loading) the
/// drag only gives way a little. Back always returns to the Feed card the
/// video was opened from, where the Feed was left (D194 Q4).
///
/// Gestures (D190): with the brightness / volume swipes off (the default)
/// the whole video pages. With one on, a vertical swipe that starts on
/// its side zone (the outer 40%, clear of the top and bottom bands) sets
/// that level; every other vertical swipe pages.
///
/// Speed (Reels level): the next video and the previous one are kept
/// warm ([PagerPlayers]) and adopted on the swipe like a Feed card's
/// player, with their scene already known (no request); the videos after
/// the next get their start cached. Cost: up to 2 extra paused native
/// players (fewer on smaller devices, none with "Preload next videos"
/// Off), 3 MiB + 2 s of each warm file, 2 MiB per cached start.
extension _PlayerScreenPager on _PlayerScreenState {
  /// Closing: a warm player offered and not adopted yet goes back too
  /// (a Back right after a swipe), then every warm player.
  void _pagerClose() {
    // A Feed request this player never took dies with it (N4).
    // After this frame: no provider changes while the tree is torn down.
    if (widget.fullscreen) {
      final String id = widget.sceneId;
      final ProviderContainer c = _container;
      scheduleMicrotask(() {
        try {
          c.read(feedPagerRequestProvider.notifier).drop(id);
        } on StateError {
          // The app (and its provider container) closed meanwhile.
        }
      });
    }
    final String? offered = _live.offered;
    if (offered != null) {
      _container.read(playerLaunchesProvider).takeLive(offered)?.giveBack();
    }
    _pg.dispose();
  }

  /// The Feed's full screen with the pager's list (D194).
  bool get _pagerOn =>
      _feedFull &&
      _fullscreenIn(context) &&
      ref.read(upNextFeedProvider(_upNextKey).notifier).isPager;

  /// After a build: the warm players follow the list (made when the pager
  /// starts, released when the Feed's full screen is left).
  void _pagerSync() {
    if (_disposed || !mounted) return;
    _coverSync();
    if (!_pagerOn) {
      if (!_feedFull) {
        // Left for the watch page (B1): the warm players go; Up next keeps
        // the Feed's list until the first move re-ranks it (D213 Q2 A).
        if (_pg.players != null) {
          unawaited(_pg.players!.dispose());
          _pg.players = null;
        }
        final UpNextFeed list = ref.read(
          upNextFeedProvider(_upNextKey).notifier,
        );
        if (list.isPager) list.endPager();
      }
      return;
    }
    final PagerPlayers players = _pg.players ??= pagerPlayersOf(
      ref,
      _pagerStart,
    );
    final UpNextState q = ref.read(upNextFeedProvider(_upNextKey));
    players.want(
      next: q.next?.id,
      previous: q.history.isEmpty ? null : q.history.last,
      later: <String>[
        for (final SceneCard c in q.upcoming.skip(1).take(2)) c.id,
      ],
      screen: _serviceId,
    );
  }

  /// Where a warm video starts: the player's resume rule without the
  /// prompt (never asked for a swipe, like Next).
  Duration _pagerStart(SceneDetail d) =>
      ref.read(playbackPreferencesProvider).resumeBehavior ==
          ResumeBehavior.alwaysStartOver
      ? Duration.zero
      : _resumePointOf(d);

  /// The player moves to [id] (a swipe, Next, Previous, autoplay): its
  /// warm player and scene are offered to the screen, which adopts them
  /// as it adopts a Feed card's player.
  void _pagerOffer(String id) {
    final PagerPlayers? p = _pg.players;
    if (p == null) return;
    p.remember(_detail);
    _pg.blank = id;
    // The video left stops now (no sound under the next one's open).
    final PlayerService? old = _service;
    old?.state.removeListener(_onSnapshot);
    unawaited(old?.pause() ?? Future<void>.value());
    final SceneDetail? d = p.detailOf(id);
    if (d != null) {
      final provider = sceneDetailControllerProvider(id);
      // Kept alive until this screen watches it on the next frame.
      final ProviderSubscription<SceneDetailState> hold = _container.listen(
        provider,
        (SceneDetailState? _, SceneDetailState _) {},
      );
      _container.read(provider.notifier).seed(d);
      WidgetsBinding.instance.addPostFrameCallback((_) => hold.close());
    }
    final LivePlayer? live = p.take(id);
    if (live == null) return;
    final PlayerSnapshot s = live.service.state.value;
    if (s.isReady && s.firstFrame != false) {
      FirstFrameGate.markShowing(live.service, s);
    }
    _container.read(playerLaunchesProvider).offerLive(live);
    _live.offered = id;
  }

  /// The screen let go of [old] (the video it moved on from): kept warm
  /// by the pager for a swipe back, or released as before.
  void _letGo(
    PlayerLease lease,
    PlayerService old,
    String oldId,
    LivePlayer? oldLive,
  ) {
    final PagerPlayers? pager = _pg.players;
    if (pager == null || lease is! PlayerLeaseAdopt) {
      unawaited(lease.release(oldId));
      return;
    }
    final PlayerService? mine = (lease as PlayerLeaseAdopt).detach(oldId);
    if (mine == null) return; // Another screen still holds it.
    final bool card = oldLive != null && identical(oldLive.service, old);
    if (card) {
      _stopWaitingReady(old);
      if (identical(_live.player, oldLive)) _live.player = null;
    }
    pager.keep(card ? oldLive : LivePlayer(oldId, mine));
  }

  // --------------------------------------------------------------- drag

  void _pageDrag(double dy) {
    _pg.finish(); // A drag during a slide: the slide ends first.
    final UpNextState q = ref.read(upNextFeedProvider(_upNextKey));
    final bool open = dy < 0 ? q.hasNext : q.hasPrevious;
    _pg.drag.value = open
        ? dy
        : (dy * _pagerGiveWay).clamp(
            -PlayerTokens.swipeFollowMax,
            PlayerTokens.swipeFollowMax,
          );
  }

  void _pageEnd(double dy, double vy) {
    // A drag ended for it (a pinch, a hold, or the gesture layer torn down
    // with the screen): back in place, with no lookup of this screen's
    // context, which may already be deactivated.
    if (dy == 0) {
      if (_pg.motion == null && !_disposed) _pg.drag.value = 0;
      return;
    }
    final double h = MediaQuery.sizeOf(context).height;
    final UpNextState q = ref.read(upNextFeedProvider(_upNextKey));
    final bool up = dy < 0;
    final bool far =
        dy != 0 &&
        (dy.abs() >= h * _pagerCommit ||
            (vy.abs() >= PlayerTokens.swipeVelocity && (vy < 0) == up));
    if (!far) return _settlePage(0);
    final UpNextFeed list = ref.read(upNextFeedProvider(_upNextKey).notifier);
    final SceneCard? next = q.next;
    final SceneCard? prev = q.history.isEmpty
        ? null
        : list.cardOf(q.history.last);
    if (up && next != null) {
      return _settlePage(-h, then: () => _pageTo(next, _next));
    }
    if (!up && prev != null) {
      return _settlePage(h, then: () => _pageTo(prev, _previous));
    }
    _settlePage(0);
    // The first video: a swipe down leaves the full screen, as before.
    if (!up) _exitFullscreen();
  }

  /// Slides to [to] (0: back), then runs [then] and puts the (new) stage
  /// back in place in the same frame. Reduced motion: at once.
  void _settlePage(double to, {VoidCallback? then}) {
    _pg.finish();
    final double from = _pg.drag.value;
    void done() {
      then?.call();
      _pg.drag.value = 0;
    }

    if (MediaQuery.disableAnimationsOf(context) || from == to) {
      done();
      return;
    }
    final AnimationController c = AnimationController(
      vsync: this,
      duration: _pagerSettle,
    );
    _pg.motion = c;
    _pg.settled = done;
    final Animation<double> a = Tween<double>(
      begin: from,
      end: to,
    ).animate(CurvedAnimation(parent: c, curve: Curves.easeOutCubic));
    a.addListener(() => _pg.drag.value = a.value);
    unawaited(
      c.forward().whenComplete(() {
        if (_disposed || !identical(_pg.motion, c)) return;
        _pg.finish();
      }),
    );
  }

  /// The slide ended on [c]: its page stays over the stage (the cover,
  /// the same element) while [move] makes it the playing video.
  void _pageTo(SceneCard c, VoidCallback move) {
    _pg.dropCover();
    _pg.cover = _pagerPage(c, 0);
    _pg.blankPoster = c.paths.screenshot;
    _pg.coverCap = Timer(_pagerCoverCap, () {
      if (!_disposed && _pg.cover != null) _rebuild(_pg.dropCover);
    });
    move();
  }

  /// After a build: the cover goes once the new player's first frame is
  /// on the stage's surface (one more frame, so the stage painted it).
  void _coverSync() {
    final PagerPage? cover = _pg.cover;
    if (cover == null) return;
    final PlayerService? svc = _openedId == cover.id ? _service : null;
    if (svc == null) return;
    _pg.opened = () => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && identical(_pg.cover, cover)) _rebuild(_pg.dropCover);
    });
    _pg.watch(svc);
    if (_pg.gate.open) _pg.opened!();
  }

  /// [stage] inside the pager's slide (pager on only), with the next and
  /// previous pages always mounted and the cover over it.
  Widget _pagerSlide(Widget stage) {
    if (!_pagerOn) return stage;
    final UpNextState q = ref.read(upNextFeedProvider(_upNextKey));
    final UpNextFeed list = ref.read(upNextFeedProvider(_upNextKey).notifier);
    final SceneCard? next = q.next;
    final SceneCard? prev = q.history.isEmpty
        ? null
        : list.cardOf(q.history.last);
    final PagerPage? cover = _pg.cover;
    return PagerSlide(
      offset: _pg.drag,
      height: MediaQuery.sizeOf(context).height,
      pages: <PagerPage>[
        if (prev != null && prev.id != cover?.id) _pagerPage(prev, -1),
        if (next != null && next.id != cover?.id) _pagerPage(next, 1),
        ?cover,
      ],
      child: stage,
    );
  }

  PagerPage _pagerPage(SceneCard c, int place) {
    final String? url = c.paths.screenshot;
    return PagerPage(
      id: c.id,
      place: place,
      service:
          _pg.players?.peek(c.id) ?? (c.id == _serviceId ? _service : null),
      poster: url == null || url.isEmpty
          ? null
          : ref.read(sessionImageLoaderProvider)?.provider(url),
    );
  }
}
