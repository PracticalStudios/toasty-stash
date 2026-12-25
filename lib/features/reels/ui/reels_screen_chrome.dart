// The Reels screen's layers (D51.2, owner pick B3): the swipe list, the
// top row (speaker, Filter), the "2×" label, the info row and scrub bar
// that ride on the app's bottom bar, the
// heart bursts, and the sheets.
part of 'reels_screen.dart';

extension _ReelsChrome on _ReelsViewState {
  /// The pager and its chrome. The bottom block sits on the app's bottom
  /// bar and moves with it as it hides (D36.1).
  Widget _content(BuildContext context, ReelsRuntime rt, BoxConstraints box) {
    final AppLocalizations l = AppLocalizations.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool tablet = ReelsSheetLook.isTablet(MediaQuery.sizeOf(context));
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        _pagerLayer(rt),
        // D163: the Feed's play / pause indicator, flashed by the tap that
        // paused or resumed (never a glyph that sits there while paused).
        _ReelsSelect<int>(
          runtime: rt,
          select: (ReelsRuntime r) => r.state.screen?.settledPage ?? 0,
          builder: (_, int page) =>
              ReelsPlayPauseFlashLayer(flash: _playPause, page: page),
        ),
        // D85.3: the video runs under the status bar and the top row;
        // this scrim keeps the controls legible (mockup D84.10 A).
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _ReelsSelect<bool>(
            runtime: rt,
            select: (ReelsRuntime r) => r.state.screen?.chromeVisible ?? true,
            builder: (_, bool visible) => ListenableBuilder(
              listenable: _autoHide,
              builder: (BuildContext context, _) => IgnorePointer(
                child: AnimatedOpacity(
                  key: const ValueKey<String>('reels-top-scrim'),
                  opacity: visible && !_autoHide.toolsHidden ? 1 : 0,
                  duration: _fadeTime(
                    context,
                    leaving: visible && _autoHide.toolsHidden,
                  ),
                  child: const ReelsTopScrim(),
                ),
              ),
            ),
          ),
        ),
        // D263: the shade behind the clock once the top row left a picture
        // that fills the screen.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _ReelsSelect<(bool, bool)>(
            runtime: rt,
            select: (ReelsRuntime r) =>
                (r.state.screen?.chromeVisible ?? true, r.state.fillScreen),
            builder: (_, (bool, bool) v) => ListenableBuilder(
              listenable: _autoHide,
              builder: (BuildContext context, _) => IgnorePointer(
                child: AnimatedOpacity(
                  key: const ValueKey<String>('reels-clock-scrim'),
                  opacity: v.$1 && v.$2 && _autoHide.toolsHidden ? 1 : 0,
                  duration: _fadeTime(context, leaving: _autoHide.toolsHidden),
                  child: ReelsKeptScrim(
                    height: safe.top + ReelsLook.clockScrimTail,
                    top: ReelsLook.topScrimStart,
                    bottom: Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(bottom: false, child: _topRow(l, rt)),
        ),
        Positioned(
          top: safe.top + ReelsLook.speedTop,
          left: 0,
          right: 0,
          child: Center(
            child: _ReelsSelect<bool>(
              runtime: rt,
              select: (ReelsRuntime r) => r.state.screen?.fast ?? false,
              builder: (_, bool fast) => ValueListenableBuilder<bool>(
                valueListenable: _pinching,
                builder: (BuildContext context, bool pinching, _) => pinching
                    ? const SizedBox.shrink()
                    : ReelsSpeedLabel(visible: fast),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: safe.bottom,
          child: ShellBarsSlide(
            // Stops above the system bottom inset: hidden, the scrub strip
            // would sit in the gesture-navigation zone and the system
            // would take every drag on it.
            travel: _bottomTravel(context),
            child: _bottom(context, l, rt),
          ),
        ),
        Positioned.fill(child: ReelsSeekFeedbackLayer(feedback: _seekFeedback)),
        ReelsPinchNoteLayer(
          note: _pinchNote,
          top: safe.top + ReelsLook.speedTop,
        ),
        Positioned.fill(
          child: KeyedSubtree(
            key: _heartLayer,
            child: ReelsHeartLayer(bursts: _hearts),
          ),
        ),
        _sheetLayer(rt, tablet),
      ],
    );
  }

  /// D263: the controls leaving on their own take longer than the fade of
  /// a hold or a drag, and of their return.
  Duration _fadeTime(BuildContext context, {required bool leaving}) =>
      StashMotion.of(
        context,
        leaving ? ReelsAutoHide.fadeOut : ReelsLook.chromeFade,
      );

  Widget _pagerLayer(ReelsRuntime rt) {
    final PageController? pager = _pager;
    final bool hasSource = ref.watch(reelsSourceProvider) != null;
    if (pager == null) {
      // Not shown yet: no server, or the players are still being set up.
      return ReelsListStatePage(
        state: hasSource ? ReelsListState.loading : ReelsListState.noServer,
        onRetry: () {},
        onChangeFilter: () {},
      );
    }
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    return ReelsPinchLayer(
      onPinch: _pinched,
      pinching: _pinching,
      builder: (BuildContext context, bool pinching) =>
          _pagerList(rt, pager, hasSource, images, pinching),
    );
  }

  /// A pinch (D101): spread fills, pinch in fits, for all Reels (the same
  /// remembered setting as Settings, so both stay in sync). The note shows
  /// only when the picture barely changes, or is in that look already;
  /// screen readers always hear it.
  void _pinched(bool fill, Size box) {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (rt == null || sc == null || sc.overlay != ReelsOverlay.none) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final bool now = rt.state.fillScreen;
    final PlayerSnapshot? snap = _settledSnapshot;
    final double aspect = snap != null && snap.size != Size.zero
        ? snap.aspectRatio
        : 0;
    final EdgeInsets margins = reelsEvenMargins(context);
    final bool barely =
        now == fill ||
        aspect <= 0 ||
        reelsPinchBarelyChanges(
          reelsVideoRect(box: box, margins: margins, aspect: aspect, fill: now),
          reelsVideoRect(
            box: box,
            margins: margins,
            aspect: aspect,
            fill: fill,
          ),
        );
    if (now != fill) _dispatch(const ReelsToggleFillScreen());
    _pinchNote.show(
      fill ? l.reelsPinchFilled : l.reelsPinchFitted,
      visual: barely,
    );
  }

  /// The swipe list; locked while a pinch is on (D101).
  Widget _pagerList(
    ReelsRuntime rt,
    PageController pager,
    bool hasSource,
    SessionImageLoader? images,
    bool pinching,
  ) {
    return _ReelsSelect<_PagerView>(
      runtime: rt,
      select: (ReelsRuntime r) => _PagerView.of(r),
      builder: (BuildContext context, _PagerView v) {
        final List<String> ids = v.ids;
        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: PageView.builder(
            key: const ValueKey<String>('reels-pager'),
            controller: pager,
            scrollDirection: Axis.vertical,
            allowImplicitScrolling: true,
            // The snap is ReelsSnapPhysics' own (the stock page snap that
            // also says where a released swipe lands, for the early
            // settle); locked or pinching, the stock one as before.
            pageSnapping: v.locked || pinching,
            physics: v.locked || pinching
                ? const NeverScrollableScrollPhysics()
                : _snapPhysics,
            itemCount: ReelsPoolPolicy.pagerPageCount(ids.length),
            itemBuilder: (BuildContext context, int page) {
              if (ids.isEmpty) {
                return ReelsListStatePage(
                  state: reelsListStateOf(
                    hasSource: hasSource,
                    started: v.started,
                    loading: v.loading,
                    failure: rt.loadFailure,
                  ),
                  failure: rt.loadFailure,
                  onRetry: () => unawaited(rt.retry()),
                  onChangeFilter: () => _dispatch(const ReelsOpenFilter()),
                );
              }
              final String id = ids[page];
              final bool surface =
                  ReelsPoolPolicy.showsSurface(
                    page: page,
                    settled: v.settled,
                    listSize: ids.length,
                  ) &&
                  v.slotScene[ReelsPoolPolicy.slotFor(page)] == id;
              return ReelsPage(
                key: ValueKey<String>('reels-page-$page-$id'),
                card: rt.card(id),
                current: page == v.settled,
                service: surface ? rt.players?.serviceOf(page) : null,
                images: images,
                gestures: _gestures(page),
                fillScreen: v.fillScreen,
                pinching: pinching,
                paused: page == v.settled && v.paused,
              );
            },
          ),
        );
      },
    );
  }

  /// The top row: the speaker (mute only) at the start, the
  /// "Sort by" and "Filter" pills at the end (D60.4). Hidden while
  /// scrubbing or at 2x.
  Widget _topRow(AppLocalizations l, ReelsRuntime rt) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ReelsLook.topSide,
      ReelsLook.topTop,
      ReelsLook.topSide,
      0,
    ),
    child:
        _ReelsSelect<
          (bool, bool, String?, bool, bool, String, ReelsOverlay, SortSpec)
        >(
          runtime: rt,
          select: (ReelsRuntime r) => (
            r.state.screen?.chromeVisible ?? true,
            r.state.muted,
            r.state.filter.name,
            r.state.filter.isSaved,
            // D197, D253: the window's picks narrow the list.
            !r.state.picks.isEmpty,
            r.state.sort.key,
            r.state.screen?.overlay ?? ReelsOverlay.none,
            r.state.sort,
          ),
          builder:
              (
                _,
                (
                  bool,
                  bool,
                  String?,
                  bool,
                  bool,
                  String,
                  ReelsOverlay,
                  SortSpec,
                )
                v,
              ) {
                // D57.11, D229: the pill shows the name of the active saved
                // filter alone ("Weekend picks"); with none it reads
                // "Filter". The dot shows while anything narrows the list.
                final bool saved = v.$4;
                final bool active = saved || v.$5;
                final String filterName = saved
                    ? v.$3 ?? l.reelsKindSaved
                    : l.reelsAllScenes;
                return ListenableBuilder(
                  listenable: _autoHide,
                  builder: (BuildContext context, Widget? row) =>
                      ReelsChromeFade(
                        name: 'reels-top-chrome',
                        visible: v.$1 && !_autoHide.toolsHidden,
                        fadeOut: v.$1 && _autoHide.toolsHidden
                            ? ReelsAutoHide.fadeOut
                            : null,
                        child: row!,
                      ),
                  child: Listener(
                    onPointerDown: _autoHide.touch,
                    child: Row(
                      children: <Widget>[
                        ReelsVolumePill(
                          muted: v.$2,
                          onToggleMute: () =>
                              _dispatch(const ReelsToggleMute()),
                        ),
                        const SizedBox(width: StashTokens.space2),
                        // Both pills share what is left of the row; at large text
                        // their labels shorten with an ellipsis rather than pushing a
                        // pill off screen.
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: <Widget>[
                              Flexible(
                                child: ReelsMenuPill(
                                  key: const ValueKey<String>(
                                    'reels-sort-button',
                                  ),
                                  link: _sortLink,
                                  anchorKey: _sortAnchor,
                                  icon: Icons.sort,
                                  label: l.reelsSortBy,
                                  active: false,
                                  open: v.$7 == ReelsOverlay.sort,
                                  semanticLabel: l.reelsSortA11y(
                                    reelsSortName(l, v.$6),
                                    reelsOrderText(l, v.$8) ??
                                        reelsSortName(l, v.$6),
                                  ),
                                  onTap: () =>
                                      _tapOrKeep(const ReelsOpenSort()),
                                ),
                              ),
                              const SizedBox(width: StashTokens.space2),
                              Flexible(
                                child: ReelsMenuPill(
                                  key: const ValueKey<String>(
                                    'reels-filter-button',
                                  ),
                                  link: _filterLink,
                                  anchorKey: _filterAnchor,
                                  icon: Icons.tune,
                                  label: saved
                                      ? filterName
                                      : l.reelsFilterLabel,
                                  active: active,
                                  open: v.$7 == ReelsOverlay.filter,
                                  semanticLabel: l.reelsFilterA11y(filterName),
                                  onTap: () =>
                                      _tapOrKeep(const ReelsOpenFilter()),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
        ),
  );

  /// Left and right room the scrub strip leaves for the display cutout,
  /// the side navigation bar and the system back-swipe zones, in portrait
  /// as well as landscape (under gesture navigation the bar is a little
  /// shorter on each side).
  EdgeInsets _sideInset(BuildContext context) {
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final EdgeInsets gesture = MediaQuery.systemGestureInsetsOf(context);
    return EdgeInsets.only(
      left: math.max(pad.left, gesture.left),
      right: math.max(pad.right, gesture.right),
    );
  }

  /// How far the bottom block slides with the tab bar: the bar's extent
  /// less the system bottom inset or the system gesture zone, whichever is
  /// taller (null when the bars do not auto-hide).
  double? _bottomTravel(BuildContext context) {
    final ShellBars? bars = ShellBars.maybeOf(context);
    if (bars == null) return null;
    final double inset = math.max(
      MediaQueryData.fromView(View.of(context)).padding.bottom,
      MediaQuery.systemGestureInsetsOf(context).bottom,
    );
    final double travel = bars.barExtent - inset;
    return travel < 0 ? 0 : travel;
  }

  /// The info row over the scrim, then the scrub bar.
  Widget _bottom(BuildContext context, AppLocalizations l, ReelsRuntime rt) =>
      _ReelsSelect<bool>(
        runtime: rt,
        select: (ReelsRuntime r) => r.state.screen?.chromeVisible ?? true,
        builder: (BuildContext context, bool visible) {
          // Built outside the listener below: the controls leaving
          // rebuilds only their fades.
          // Full width so the Like sits at the screen's end edge (D52.9);
          // the row caps only its text. Side safe areas (landscape
          // notches) stay clear.
          final Widget row = Listener(
            onPointerDown: _autoHide.touch,
            child: SafeArea(top: false, bottom: false, child: _infoRow(l, rt)),
          );
          // The strip stays out of the display cutout, the side
          // navigation bar and the system back-swipe zones.
          final Widget strip = Listener(
            onPointerDown: _autoHide.touch,
            child: Padding(padding: _sideInset(context), child: _progress(rt)),
          );
          return ListenableBuilder(
            listenable: _autoHide,
            builder: (BuildContext context, _) {
              final bool info = visible && !_autoHide.infoHidden;
              final bool left = visible && _autoHide.infoHidden;
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: ReelsLook.scrim,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: info ? 1 : 0,
                        duration: _fadeTime(context, leaving: left),
                        child: const ReelsScrim(),
                      ),
                    ),
                  ),
                  // D263: the low shade under the progress line.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        key: const ValueKey<String>('reels-low-scrim'),
                        opacity: left ? 1 : 0,
                        duration: _fadeTime(context, leaving: left),
                        child: const ReelsKeptScrim(
                          height: ReelsLook.lowScrim,
                          top: Colors.transparent,
                          bottom: ReelsLook.scrimEnd,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ReelsChromeFade(
                        name: 'reels-lower-chrome',
                        visible: info,
                        fadeOut: left ? ReelsAutoHide.fadeOut : null,
                        child: row,
                      ),
                      strip,
                    ],
                  ),
                ],
              );
            },
          );
        },
      );

  Widget _infoRow(AppLocalizations l, ReelsRuntime rt) => _ReelsSelect<String?>(
    runtime: rt,
    select: (ReelsRuntime r) =>
        r.sceneAt(r.state.screen?.currentPage ?? r.state.currentIndex),
    builder: (_, String? id) {
      if (id == null) return const SizedBox.shrink();
      final SceneCard? c = rt.card(id);
      // D212: until the card resolves, a title bar stands in; the words
      // stay for screen readers only (semanticLabel below).
      final String? shownTitle = c?.displayTitle;
      final String title = shownTitle ?? l.reelsLoadingScene;
      final PartialDate? date = c?.date;
      final String meta = <String>[
        if (c != null && c.performers.isNotEmpty) c.performers.first.name,
        if (c?.studio != null) c!.studio!.name,
        if (date != null) SceneFormat.partialDate(l, date),
      ].join(' · ');
      return ReelsInfoRow(
        sceneId: id,
        title: shownTitle,
        meta: meta,
        semanticLabel: meta.isEmpty ? title : l.reelsInfoRowA11y(title, meta),
        onTap: rt.state.isEmpty ? null : () => _dispatch(const ReelsOpenInfo()),
        // D104 4 D: Save, left of the like.
        save: SaveIconButton(
          key: const ValueKey<String>('reels-save'),
          sceneId: id,
          cardGroups: <String>[
            for (final SceneGroupLink g
                in c?.groups ?? const <SceneGroupLink>[])
              g.group.id,
          ],
          size: StashTokens.iconMd,
          onMedia: true,
        ),
        // The app's on-media like (Feed and the player, D36.6).
        like: SharedLikeButton(
          key: const ValueKey<String>('reels-like'),
          post: feedLikePostOfScene(id, card: c, title: c?.displayTitle ?? ''),
          size: StashTokens.iconMd,
          onMedia: true,
        ),
      );
    },
  );

  Widget _progress(ReelsRuntime rt) => _ReelsSelect<_ProgressInputs?>(
    runtime: rt,
    select: _ProgressInputs.of,
    builder: (_, _ProgressInputs? v) {
      if (v == null) return const SizedBox.shrink();
      final ReelsScreen sc = rt.state.screen!;
      final String? id = rt.sceneAt(sc.settledPage);
      final SceneDetail? d = rt.detail(id);
      final int dur = sc.durationMs;
      return ReelsProgressBar(
        view: sc.progress(),
        gliding: !sc.isPaused && !sc.barDragging,
        scrubber: id != null && id == _scrubberFor ? _scrubber : null,
        markers: <ReelsBarMarker>[
          if (d != null && dur > 0)
            for (final SceneMarkerCard m in d.markers)
              ReelsBarMarker(
                ReelsProgressView.fractionOf((m.seconds * 1000).round(), dur),
                m.title.isEmpty ? m.primaryTag.name : m.title,
              ),
        ],
        onDragStart: () {
          _loadScrubber();
          _dispatch(const ReelsBarDragStart());
        },
        onDragMove: (double f) => _dispatch(ReelsBarDragMove(f)),
        onDragEnd: () => _dispatch(const ReelsBarDragEnd()),
      );
    },
  );

  /// The Details page (a side panel on tablets) and the two anchored
  /// Reels windows (D60.4), drawn over everything (the app bar too) while
  /// Reels is on screen.
  Widget _sheetLayer(ReelsRuntime rt, bool tablet) =>
      _ReelsSelect<_OverlayView>(
        runtime: rt,
        select: _OverlayView.of,
        builder: (BuildContext context, _OverlayView v) {
          final ReelsState s = rt.state;
          final bool info = v.overlay == ReelsOverlay.info;
          final bool side = info && tablet;
          final bool detailsOpen = info;
          final bool sortOpen = v.overlay == ReelsOverlay.sort;
          final bool filterOpen = v.overlay == ReelsOverlay.filter;
          return Stack(
            children: <Widget>[
              ReelsSheetHost(
                open: detailsOpen,
                place: side ? ReelsSheetPlace.side : ReelsSheetPlace.page,
                sheetKey: 'reels-details-sheet',
                shown: _shown,
                onDismiss: () => _dispatch(const ReelsInfoDismissed()),
                child: detailsOpen
                    ? ReelsDetailsSheet(
                        detail: rt.detail(s.sceneDetailId),
                        missing: v.infoMissing,
                        side: side,
                        onNavigate: (ReelsDestination d) =>
                            _dispatch(ReelsInfoNavigate(d)),
                        onMarker: (double sec) =>
                            _dispatch(ReelsInfoSeekToMarker(sec)),
                        onOpenPlayer: _openInPlayer,
                        onClose: () => _dispatch(const ReelsInfoDismissed()),
                      )
                    : null,
              ),
              ReelsAnchorHost(
                open: sortOpen,
                shown: _shown,
                link: _sortLink,
                anchorKey: _sortAnchor,
                windowKey: 'reels-sort-window',
                onDismiss: () => _dispatch(const ReelsOverlayDismissed()),
                child: sortOpen
                    ? ReelsSortWindow(
                        state: s,
                        onSort: (ReelsSortOption o) =>
                            _dispatch(ReelsSortTapped(o)),
                      )
                    : null,
              ),
              ReelsAnchorHost(
                open: filterOpen,
                shown: _shown,
                link: _filterLink,
                anchorKey: _filterAnchor,
                windowKey: 'reels-filter-window',
                onDismiss: () => _dispatch(const ReelsOverlayDismissed()),
                child: filterOpen
                    ? ReelsFilterWindow(
                        key: _filterWindow,
                        state: s,
                        onPicks: (ReelsPicks p) =>
                            _dispatch(ReelsPicksChanged(p)),
                        onClearAll: () => _dispatch(const ReelsClearFilterBy()),
                        onSavedSelected: (SavedFilter f) =>
                            _dispatch(ReelsSavedFilterSelected(f)),
                        onOpenSaved: () =>
                            _dispatch(const ReelsOpenSavedList()),
                        onReloadSaved: () =>
                            _dispatch(const ReelsReloadSavedFilters()),
                        onSavedNew: (SavedFilter f) =>
                            _dispatch(ReelsSavedFilterSaved(f)),
                        onSavedDeleted: (String id) =>
                            _dispatch(ReelsSavedFilterDeleted(id)),
                        onToggleLoop: () => _dispatch(const ReelsToggleLoop()),
                        onToggleAutoAdvance: () =>
                            _dispatch(const ReelsToggleAutoAdvance()),
                      )
                    : null,
              ),
            ],
          );
        },
      );
}
