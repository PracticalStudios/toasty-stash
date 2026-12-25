part of 'image_viewer_screen.dart';

/// How long a single-to-grid move waits for its picture's first paint
/// before landing without a move (blip fix round 2).
const Duration _viewerHoldCap = Duration(milliseconds: 400);

/// D99: the viewer's two modes, grid ⇄ single (the Feed's theater and the
/// image viewer made one).
///
/// * Grid → single: a tap on a photo grows it out of its cell in 160 ms
///   (D99.1 A); a pinch out on a photo does it with the photo following
///   the fingers, then carries on over 240 ms (D99.4a A).
/// * Single → grid: back and the grid button in the details (160 ms,
///   mirroring the open), a pinch in on the fitted photo or a swipe down
///   on it (the photo follows the fingers, then flies into its cell in
///   240 ms) — always to the grid PAGE holding the photo on screen
///   (D99.4b: 9/9 of page 1 → swipe → 1/9 of page 2 → back = page 2).
///   Opened on a photo ("First image", a gallery page, a gallery card),
///   back and a swipe down leave the viewer; a pinch in still shows the
///   grid, which from then on is what back returns to.
/// * One slideshow (D99.6B): always photo by photo in single mode; started
///   from the grid it opens the photo first. One sort (D99.6C): the
///   viewer's, with the D49 memory.
/// * Reduced motion: every move is instant (the fingers are still followed).
extension _ImageViewerModes on _ImageViewerScreenState {
  /// A gallery's photos have a grid; other lists (Browse, one image) not.
  bool _gridAvailable(ImageViewerController c) =>
      c.images.list.galleryId != null && !c.images.list.isSingle;

  /// The Feed's saved grid settings: the running Feed's, else the saved
  /// ones (a Home or Browse opener has no Feed running); defaults while
  /// they load.
  FeedSettings get _feedSettings => ref.exists(feedControllerProvider)
      ? ref.read(feedControllerProvider).settings
      : ref.read(forYouSettingsProvider).settings;

  /// Photos per grid page: the user's grid size on every screen (D99.6A).
  int _gridSize() => resolvedGridSize(
    _gridSizeOverride ?? _feedSettings.gridSize,
    MediaQuery.sizeOf(context),
  );

  /// The grid follows the grid size and full resolution of the running
  /// Feed, else of the saved Feed settings (Home and Browse openers).
  void _watchGridSettings() {
    if (ref.exists(feedControllerProvider)) {
      ref.watch(
        feedControllerProvider.select(
          (s) => (s.settings.gridSize, s.settings.theaterFullRes),
        ),
      );
    } else {
      ref.watch(
        forYouSettingsProvider.select(
          (v) => (v.settings.gridSize, v.settings.theaterFullRes),
        ),
      );
    }
  }

  bool get _gridFullRes => _fullResOverride ?? _feedSettings.theaterFullRes;

  ViewerGridGeometry _geometry() => ViewerGridGeometry(
    MediaQuery.sizeOf(context),
    MediaQuery.paddingOf(context),
    rtl: Directionality.of(context) == TextDirection.rtl,
  );

  /// D99 r1 P2-2: in single mode the list keeps the grid page holding the
  /// photo on screen in memory (at most one list read, no image), so the
  /// way back always has its cell, even when that page spans two reads.
  void _ensureGridPage(ImageViewerController c, [int? page]) {
    if (!_gridAvailable(c) || c.images.length == 0) return;
    final int n = _gridSize();
    final int start = (page ?? c.index ~/ n) * n;
    final int end = math.min(c.images.length, start + n);
    for (int i = start; i < end; i++) {
      c.images.ensure(i);
    }
  }

  /// The grid's title: the gallery's, from the opener or the photos.
  String _gridTitle(ImageViewerController c) {
    final String? t = widget.title;
    if (t != null && t.isNotEmpty) return t;
    final String? id = c.images.list.galleryId;
    for (final EntityRef g in c.current?.galleries ?? const <EntityRef>[]) {
      if (g.id == id) return g.name;
    }
    return '';
  }

  /// The photos of grid page [page], or null while any is not in memory.
  List<ImageCard>? _pageCards(ImageViewerController c, int page, int n) {
    final int start = page * n;
    final int end = math.min(c.images.length, start + n);
    if (start >= end) return null;
    final List<ImageCard> out = <ImageCard>[];
    for (int i = start; i < end; i++) {
      final ImageCard? card = c.images.itemAt(i);
      if (card == null) return null;
      out.add(card);
    }
    return out;
  }

  /// Photo [index]'s cell on the grid page holding it (viewer coordinates),
  /// or null while that page is not in memory.
  Rect? _cellOf(ImageViewerController c, int index) {
    final int n = _gridSize();
    final int page = index ~/ n;
    final List<ImageCard>? cards = _pageCards(c, page, n);
    if (cards == null) return null;
    return _geometry().cellRect(cards, index - page * n);
  }

  /// N2: a flight toward the grid that started before its page was in
  /// memory (the center fallback, [_backToGrid]) re-aims at the real cell
  /// once that page arrives, so the photo lands where it came from.
  void _reaimFlight(ImageViewerController c) {
    final ViewerFlight? f = _flight;
    if (f == null || f.toSingle) return;
    final Rect? cell = _cellOf(c, f.index);
    if (cell == null || cell == f.to) return;
    _rebuildWith(() {
      _flight = ViewerFlight(
        index: f.index,
        card: f.card,
        from: f.from,
        to: cell,
        groundFrom: f.groundFrom,
        groundTo: f.groundTo,
        toSingle: false,
        turnsFrom: f.turnsFrom,
        // The picture the move had stays (a stand-in is the flight's only
        // picture until its thumbnail lands).
        standIn: f.standIn,
      );
    });
  }

  // ------------------------------------------------------ grid → single

  /// Opens photo [index] in single mode, growing out of [cell].
  void _openFromGrid(
    int index,
    Rect cell, {
    Duration duration = ViewerModeMotion.tap,
    Rect? from,
    double groundFrom = 0,
  }) {
    final ImageViewerController? c = _ctl;
    if (c == null || _flight != null) return;
    final ImageCard? card = c.images.itemAt(index);
    if (card == null) {
      // Owner bug 2026-10-01: a photo whose list page is not in memory
      // (itemAt asked for it) opens once that page arrives
      // ([_openPendingCell]) instead of the tap being lost.
      _pendingCell = index;
      return;
    }
    _pendingCell = null;
    widget.onSingle?.call();
    c.settle(index);
    _pinchHero = false;
    _rebuildWith(() {
      _gridPage.value = index ~/ _gridSize();
      _grid.value = false;
      _gridBelow.value = true;
      // The single pager starts over at the photo.
      _dropPager();
    });
    _slideshow.clipCleared();
    _startFlight(
      ViewerFlight(
        index: index,
        card: card,
        from: from ?? cell,
        to: viewerFitRect(card, MediaQuery.sizeOf(context)),
        groundFrom: groundFrom,
        groundTo: 1,
        toSingle: true,
      ),
      duration,
    );
  }

  /// A grid photo tapped before its list page was in memory opens when
  /// the page arrives, if the grid still shows the page holding it.
  void _openPendingCell(ImageViewerController c) {
    final int? index = _pendingCell;
    if (index == null) return;
    final int n = _gridSize();
    final int page = _gridKey.currentState?.page ?? _gridPage.value;
    if (!_grid.value || index ~/ n != page) {
      _pendingCell = null;
      return;
    }
    final Rect? cell = _cellOf(c, index);
    if (cell == null || _flight != null) return;
    _openFromGrid(index, cell);
  }

  /// A pinch out on a grid photo, as it moves: the photo grows about its
  /// cell and follows the fingers; the ground builds up behind it.
  void _onGridPinch(ViewerGridPinch p) {
    final ImageViewerController? c = _ctl;
    final ImageCard? card = c?.images.itemAt(p.index);
    if (card == null || (_flight != null && !_pinchHero)) return;
    final Rect r = Rect.fromCenter(
      center: p.cell.center + p.shift,
      width: p.cell.width * p.scale,
      height: p.cell.height * p.scale,
    );
    final double ground =
        ((p.scale - 1) / (ViewerModeMotion.gridPinchCommit - 1) * 0.5).clamp(
          0.0,
          0.5,
        );
    final ViewerFlight f = ViewerFlight(
      index: p.index,
      card: card,
      from: r,
      to: r,
      groundFrom: ground,
      groundTo: ground,
      toSingle: true,
    );
    // D99 r1 P2-3: only the moving photo follows the fingers ([_pinchLive]);
    // the viewer rebuilds once, when the pinch starts lifting it.
    _pinchLive.value = f;
    if (_pinchHero) return;
    _rebuildWith(() {
      _pinchHero = true;
      _pinchCell = p.cell;
      _flight = f;
    });
  }

  void _onGridPinchEnd(double velocity) {
    final ViewerFlight? f = _pinchLive.value ?? _flight;
    _pinchLive.value = null;
    final Rect? cell = _pinchCell;
    if (!_pinchHero || f == null || cell == null) return;
    final double scale = f.from.width / math.max(1, cell.width);
    if (scale >= ViewerModeMotion.gridPinchCommit ||
        velocity >= ViewerModeMotion.gridPinchFling) {
      _rebuildWith(() => _flight = null);
      _openFromGrid(
        f.index,
        cell,
        duration: ViewerModeMotion.release,
        from: f.from,
        groundFrom: f.groundFrom,
      );
      return;
    }
    // Short: the photo settles back into its cell.
    _pinchHero = false;
    _startFlight(
      ViewerFlight(
        index: f.index,
        card: f.card,
        from: f.from,
        to: cell,
        groundFrom: f.groundFrom,
        groundTo: 0,
        toSingle: false,
      ),
      ViewerModeMotion.tap,
    );
  }

  // ------------------------------------------------------ single → grid

  /// Back to the grid, onto the page holding the photo on screen, the
  /// photo shrinking into its cell from where it is drawn now.
  void _backToGrid({Duration duration = ViewerModeMotion.tap}) {
    final ImageViewerController? c = _ctl;
    if (c == null || _flight != null || !_gridAvailable(c)) return;
    final int index = c.index;
    final ImageCard? card = c.current;
    final Size window = MediaQuery.sizeOf(context);
    final ViewerPull pull = _zoom.pull.value;
    final Rect? cell = _cellOf(c, index);
    // D99 r1 P3-6: a turned photo flies back turned and unturns on the way.
    final int turns = _turns.value;
    _slideshow.stop();
    _zoom
      ..clearPull()
      ..reset(animate: false);
    // Decided before the preloader lets go: a full clear() evicts the
    // current photo's decode, which is what a warm flight paints on its first
    // frame. A warm move keeps everything until it lands ([_flightLanded]
    // clears); a not-warm tap drops all but the photo's own decodes.
    // The flight's own decode box: a quarter-turned photo's page (and so its
    // flight) decodes at the flipped window (blip round 10).
    final Size box = turns.isOdd ? window.flipped : window;
    final bool warm = card != null && _decodedForFlight(card, box);
    // Not warm: the rest goes now (the grid's cells want the bandwidth), but
    // the photo's own thumbnail and full decodes stay: the flight paints the
    // thumbnail, and the held single still owns the full (blip round 7).
    if (card != null && !warm) {
      _preloader.clearExceptCurrent(
        card: card,
        // Kept by source at any box (blip round 13): a window change at
        // rest leaves the preloader's keys at the old window.
        loader: ref.read(sessionImageLoaderProvider),
      );
    } else if (!warm) {
      _preloader.clear();
    }
    // The menu goes away with the photo: collapse the delay row first so
    // a moved value is saved (this bypasses _setOverlay, which would do
    // it).
    _delayRow.collapse();
    // Still on screen under the page (a quick way back): the move keeps it.
    final ImageProvider<Object>? standIn = _standIn;
    // Read after the clear: only a decode that survived it is a picture the
    // flight will find (blip round 12).
    final bool pictured =
        warm ||
        (card != null &&
            flightPhotoPainted(ref.read(sessionImageLoaderProvider), card));
    final bool hold =
        !pull.active && standIn == null && !warm && (turns == 0 || !pictured);
    _rebuildWith(() {
      _overlay.value = false;
      // A turned photo whose flight has no painted picture stays turned
      // under the hold; the hold's end resets the turns.
      if (!(hold && turns != 0)) _turns.value = 0;
      _gridPage.value = index ~/ _gridSize();
      _dropStandIn();
      _grid.value = true;
      _gridBelow.value = true;
    });
    if (card == null) return;
    final Rect fit = viewerFitRect(card, window, quarterTurns: turns);
    final Rect from = pull.active ? pull.apply(fit, window) : fit;
    _startFlight(
      ViewerFlight(
        index: index,
        card: card,
        from: from,
        // A page still not in memory (its read in flight): the photo
        // shrinks toward the middle of the grid, a quarter of its size.
        to:
            cell ??
            Rect.fromCenter(
              center: _geometry().stage.center,
              width: fit.width / 4,
              height: fit.height / 4,
            ),
        groundFrom: pull.active ? pull.ground(window) : 1,
        groundTo: 0,
        toSingle: false,
        turnsFrom: turns,
        standIn: standIn,
      ),
      duration,
      // Not a pulled photo (the single view under it is not what it would
      // still show). A stand-in up means the flight already has a picture to
      // draw, and so does a photo already decoded at the flight's size: both
      // start the move at the tap. A turned photo is held (with its turns)
      // only when no decode of it has painted at all (blip round 10).
      hold: hold,
    );
  }

  /// A pinch in or a swipe down let go (D99.2 / D99.4a).
  void _onPullEnd(ViewerPull pull, Offset velocity) {
    if (_overlay.value) {
      // The details first (the pull was not drawn, [pullQuiet]).
      _zoom.clearPull();
      if (pull.commits(velocity, scaleVelocity: _zoom.pullScaleVelocity)) {
        _setOverlay(false);
      }
      return;
    }
    if (!pull.commits(velocity, scaleVelocity: _zoom.pullScaleVelocity)) {
      _zoom.settlePull();
      return;
    }
    final ImageViewerController? c = _ctl;
    if (c == null) return;
    // Opened on a photo, a swipe down leaves the viewer; a pinch in always
    // shows the grid.
    if (pull.kind == ViewerPullKind.drag && !_gridBelow.value) {
      unawaited(Navigator.of(context).maybePop());
      return;
    }
    _backToGrid(duration: ViewerModeMotion.release);
  }

  // ---------------------------------------------------------- the move

  void _startFlight(ViewerFlight f, Duration duration, {bool hold = false}) {
    if (StashMotion.reduced(context) || duration <= Duration.zero) {
      _rebuildWith(() {
        _flight = null;
        _flightPainted = true;
        _turns.value = 0;
      });
      _flightLanded(f);
      return;
    }
    _holdTimer?.cancel();
    _holdTimer = null;
    _rebuildWith(() {
      _flight = f;
      _flightPainted = !hold;
    });
    _flightCtl.duration = duration;
    if (!hold) {
      _flightCtl.forward(from: 0);
      return;
    }
    // Blip fix round 2: the move waits (the controller stays at 0, the
    // single view stays drawn) until the flight's picture has painted
    // ([_flightPaintedNow]), so no frame is photo-less and the photo never
    // pops in part-way. A picture that never comes lands without a move
    // after [_viewerHoldCap], on the grid whose landing cell has been
    // loading since the tap.
    _flightCtl.value = 0;
    _holdTimer = Timer(_viewerHoldCap, _cutHold);
  }

  /// Ends a move toward the grid without finishing it: the grid, at once,
  /// as its landing leaves it. By state, not by the flight object, so a
  /// re-aimed flight ([_reaimFlight]) is ended too: a held flight always
  /// ends within [_viewerHoldCap]. Also back, and a window change, during
  /// the hold or during the move itself (blip round 19): the controller
  /// stops where it is and the landing runs, so a back press is never
  /// swallowed and the photo never lands on rects of the old window.
  void _cutHold() {
    _holdTimer?.cancel();
    _holdTimer = null;
    final ViewerFlight? f = _flight;
    if (!mounted || f == null || f.toSingle || _pinchHero) return;
    _flightCtl.stop();
    _rebuildWith(() {
      _flight = null;
      _flightPainted = true;
      _turns.value = 0;
    });
    _flightLanded(f);
  }

  /// Whether the flight's full photo ([ViewerFlightLayer] draws this same
  /// decode) is already decoded, so it paints on the flight's first frame.
  bool _decodedForFlight(ImageCard card, Size window) => flightPhotoDecoded(
    ref.read(sessionImageLoaderProvider),
    card,
    window,
    MediaQuery.devicePixelRatioOf(context),
  );

  /// The flight's first picture painted: the held move starts now.
  void _flightPaintedNow() {
    if (!mounted || _flightPainted) return;
    _holdTimer?.cancel();
    _holdTimer = null;
    _rebuildWith(() {
      _flightPainted = true;
      _turns.value = 0;
    });
    _flightCtl.forward(from: 0);
  }

  /// D99 r1 P3-3: back while a photo is still growing out of its cell
  /// runs the move back into the cell, from where it is (the rest of it).
  bool _reverseOpen() {
    final ViewerFlight? f = _flight;
    if (f == null || !f.toSingle || _pinchHero || !_flightCtl.isAnimating) {
      return false;
    }
    _slideshow.stop();
    _rebuildWith(() {
      _dropStandIn();
      _grid.value = true;
      _reversing = true;
    });
    unawaited(_flightCtl.reverse());
    return true;
  }

  void _flightLanded(ViewerFlight f) {
    if (f.toSingle) {
      final ImageViewerController? c = _ctl;
      if (c != null) _ensureGridPage(c);
      _schedulePreload();
      _slideshow.pulse();
      _focus.requestFocus();
    } else {
      _slideshow.stop();
      // After the landing frame: the landing cell finds the photo's decode
      // (its stand) while it paints its own. Still on the grid, else a
      // photo opened meanwhile has its own preload.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _grid.value && _flight == null) _preloader.clear();
      });
    }
    _rebuild();
  }

  /// The grid on screen or under a move / pull; null when not drawn.
  Widget? _gridLayer(ImageViewerController c, SessionImageLoader? loader) {
    final bool pulling = _zoom.pull.value.active;
    if (!_grid.value && _flight == null && !pulling) return null;
    final ImagePagedList images = c.images;
    final bool ready = images.phase == ImageListPhase.ready;
    final ViewerSeed? seed = widget.seed;
    final int n = _gridSize();
    // Grid mode keeps its page (restored too); under a pull or a move the
    // grid shows the page holding the photo on screen (D99.4b).
    final int page = _grid.value && _gridPage.value >= 0
        ? _gridPage.value
        : c.index ~/ n;
    return ViewerGrid(
      key: _gridKey,
      geometry: _geometry(),
      initialPage: page,
      size: n,
      total: ready ? images.length : (seed?.count ?? 1),
      itemAt: (int i) => ready
          ? images.itemAt(i)
          : (seed != null && i < seed.cards.length ? seed.cards[i] : null),
      failedAt: ready ? images.isFailedAt : null,
      offlineAt: ready ? (int i) => _offline(images.failureAt(i)) : null,
      // The failed list pages of the grid page starting at i, which can
      // span two list pages (review media-rework-step3-r2 P1-1).
      onRetry: (int i) => unawaited(images.retryFailedIn(i, i + n)),
      serverBack: ref.watch(serverBackCountProvider),
      reads: images.reads,
      readsAt: ready ? images.readsAt : null,
      title: _gridTitle(c),
      fullRes: _gridFullRes,
      loader: loader,
      hidden: _flight?.index ?? (pulling ? c.index : null),
      enabled: _grid.value && (_flight == null || _pinchHero),
      onOpen: (int i, Rect cell) => _openFromGrid(i, cell),
      onPageChanged: (int p) {
        _gridPage.value = p;
        _pendingCell = null;
        images.focus(p * n);
        // Owner bug 2026-10-01: the page turned to is read whole at once
        // (the way single mode keeps its grid page, P2-2), not cell by cell.
        _ensureGridPage(c, p);
      },
      onClose: () => unawaited(Navigator.of(context).maybePop()),
      onOptions: () => unawaited(_gridOptions(c)),
      onPinch: _onGridPinch,
      onPinchEnd: _onGridPinchEnd,
    );
  }

  // ------------------------------------------------------------ options

  /// The grid's Options (D99.3 A): full resolution, the slideshow (it runs
  /// photo by photo, so switching it on opens the photo first), grid size
  /// and the viewer's sort.
  Future<void> _gridOptions(ImageViewerController c) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final _GridChoice? choice = await showBrowseSheet<_GridChoice>(
      context,
      title: l.imageGridOptions,
      body: (BuildContext sheet) => StatefulBuilder(
        builder: (BuildContext sc, StateSetter setSheet) {
          final int stored = _gridSizeOverride ?? _feedSettings.gridSize;
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SwitchListTile(
                  key: const ValueKey<String>('feed-theater-fullres'),
                  title: Text(l.feedTheaterFullRes),
                  value: _gridFullRes,
                  onChanged: (bool v) {
                    _saveGridSetting('theaterFullRes', v);
                    _rebuildWith(() => _fullResOverride = v);
                    setSheet(() {});
                  },
                ),
                SwitchListTile(
                  key: const ValueKey<String>('feed-theater-slideshow'),
                  title: Text(l.feedTheaterSlideshow),
                  value: false,
                  onChanged: c.images.length < 2
                      ? null
                      : (bool v) =>
                            Navigator.of(sheet).pop(_GridChoice.slideshow),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: StashTokens.space4,
                    vertical: StashTokens.space2,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StashSegmented<int>(
                      key: const ValueKey<String>('feed-theater-grid-size'),
                      // Owner 2026-10-17: four sizes only; a size never
                      // picked shows the size in use (6 on phones, 9 on
                      // tablets) as selected.
                      segments: <StashSegment<int>>[
                        for (final int g in feedGridSizes)
                          StashSegment<int>(
                            value: g,
                            label: '$g',
                            semanticLabel: l.feedGridSize(g),
                          ),
                      ],
                      selected: resolvedGridSize(
                        stored,
                        MediaQuery.sizeOf(context),
                      ),
                      onChanged: (int g) {
                        _saveGridSetting('gridSize', g);
                        _rebuildWith(() => _gridSizeOverride = g);
                        setSheet(() {});
                      },
                    ),
                  ),
                ),
                ListTile(
                  key: const ValueKey<String>('feed-theater-sort'),
                  title: Text(l.imageSortTitle),
                  subtitle: Text(
                    BrowseStrings.sortLabel(l, BrowseKind.image, c.sort.key),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(sheet).pop(_GridChoice.sort),
                ),
                const SizedBox(height: StashTokens.space3),
              ],
            ),
          );
        },
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _GridChoice.slideshow:
        _slideshowFromGrid(c);
      case _GridChoice.sort:
        await _sort(c);
    }
  }

  /// Saves a grid setting in the Feed's settings: in the running Feed, else
  /// in the saved ones (the same path as Settings > Feed & Reels); the
  /// viewer keeps it for this visit either way.
  void _saveGridSetting(String key, Object value) {
    if (!ref.exists(feedControllerProvider)) {
      ref.read(forYouSettingsProvider.notifier).applySoon(<String, Object?>{
        key: value,
      });
      return;
    }
    ref.read(feedControllerProvider.notifier).applySettings(<String, Object?>{
      key: value,
    });
  }

  /// The one slideshow (D99.6B), started from the grid: it opens the photo
  /// on screen (the current photo when it is on this page, else the
  /// page's first) and runs photo by photo from there.
  void _slideshowFromGrid(ImageViewerController c) {
    final int n = _gridSize();
    final int page =
        _gridKey.currentState?.page ?? math.max(0, _gridPage.value);
    final int start = c.index ~/ n == page ? c.index : page * n;
    final Rect? cell = _cellOf(c, start);
    final ImageCard? card = c.images.itemAt(start);
    if (card == null) return;
    _openFromGrid(
      start,
      cell ?? viewerFitRect(card, MediaQuery.sizeOf(context)),
    );
    _slideshow.start();
  }

  /// Keys in grid mode: arrows turn pages, Escape closes.
  KeyEventResult _gridKeyEvent(KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final ViewerGridState? g = _gridKey.currentState;
    if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
      return (g?.go(_arrowNext) ?? false)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
      return (g?.go(-_arrowNext) ?? false)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      unawaited(Navigator.of(context).maybePop());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Right-to-left, the arrow pointing to the reading end is "next".
  int get _arrowNext =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;
}

enum _GridChoice { slideshow, sort }

/// The first photos of a gallery the opener already has (the Feed card's
/// collage), with the gallery's photo count: the grid's first page shows
/// on the first frame, before the viewer's list is read (D71.5 r3 M2).
class ViewerSeed {
  const ViewerSeed(this.cards, this.count);

  final List<ImageCard> cards;
  final int count;
}
