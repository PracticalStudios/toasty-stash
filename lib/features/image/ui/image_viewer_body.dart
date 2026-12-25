part of 'image_viewer_screen.dart';

/// The viewer's body: the list states, the pager and the details overlay
/// (moved out of the screen file unchanged).
extension _ImageViewerBody on _ImageViewerScreenState {
  /// The shared server slideshow delay (a value just chosen in the glass
  /// menu wins until the settings read back); 5 s when unset.
  Duration _slideshowInterval() {
    final LoadedServerSettings? s = ref.watch(serverSettingsProvider).value;
    final int? seconds =
        _pendingDelay ??
        SlideshowDelay.fromServer(
          s?.settings.valueAt(
            SettingTarget.interface,
            SlideshowDelay.serverPath,
          ),
        );
    _delayNow = seconds ?? ImageSlideshow.defaultInterval.inSeconds;
    return seconds == null
        ? ImageSlideshow.defaultInterval
        : Duration(seconds: seconds);
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l,
    ImageViewerController c,
  ) {
    final ImagePagedList images = c.images;
    final bool gridMode = _grid.value;
    // D99: the grid shows its bar (and the Feed card's first photos, when
    // it has them) while the list loads; other states sit on the ground.
    if (gridMode && images.phase == ImageListPhase.loading) {
      return _gridLayer(c, ref.watch(sessionImageLoaderProvider))!;
    }
    if (gridMode && images.phase != ImageListPhase.ready) {
      return ColoredBox(
        color: StashPalette.of(context).wall,
        child: _stateOf(l, images),
      );
    }
    // D172 Q4 C: the list's spinner waits 0.3 s, then stays at least
    // 0.5 s (the shared spinner rule). The tapped card's picture stands
    // behind it (and fills the wait) while the list loads (black-blip fix).
    // The spinner is fixed (not read from the phase): a spinner held for
    // its minimum after the list arrived must still draw as a spinner.
    final Widget? standIn = _standInLayer(c, MediaQuery.sizeOf(context));
    final Widget spinner = _loadingSpinner(l);
    return SpinnerGate(
      loading: images.phase == ImageListPhase.loading,
      waiting: standIn ?? const SizedBox.shrink(),
      spinner: standIn == null
          ? spinner
          : Stack(fit: StackFit.expand, children: <Widget>[standIn, spinner]),
      builder: (BuildContext context) =>
          _stateOf(l, images) ?? _ready(context, l, c),
    );
  }

  Widget _loadingSpinner(AppLocalizations l) => Center(
    child: Semantics(
      label: l.imageLoadingSemantic,
      child: const StashSpinner(),
    ),
  );

  /// The list's loading, empty and error states; null when ready.
  Widget? _stateOf(AppLocalizations l, ImagePagedList images) {
    switch (images.phase) {
      case ImageListPhase.loading:
        return _loadingSpinner(l);
      case ImageListPhase.empty:
        return _closable(
          StateBlock(
            key: const ValueKey<String>('viewer-empty'),
            kind: StateBlockKind.empty,
            icon: Icons.image_not_supported_outlined,
            title: l.imageListEmpty,
          ),
        );
      case ImageListPhase.error:
        final Failure f = images.failure ?? const UnknownFailure('');
        // D57.7–8 / D144.3 / D150: every failure shows the quiet placeholder
        // (no text, no Retry; pull to refresh retries now). An unreachable
        // server reloads when it answers; any other failure is read again
        // quietly on a backoff (R6).
        return _closable(
          QuietListRetry(
            key: const ValueKey<String>('viewer-list-retry'),
            onRetry: () => unawaited(images.retry()),
            timed: !isConnectivityFailure(f),
            serverBack: ref.watch(serverBackCountProvider),
            retryKey: images,
            reads: images.reads,
            child: QuietPlaceholder(
              key: const ValueKey<String>('viewer-quiet'),
              onRefresh: () => unawaited(images.retry()),
            ),
          ),
        );
      case ImageListPhase.ready:
        return null;
    }
  }

  /// The ready list: the grid (grid mode, or under a move or a pull), the
  /// single view (pager, scrub photo, details, gallery line) and the photo
  /// moving between the two (D99).
  Widget _ready(
    BuildContext context,
    AppLocalizations l,
    ImageViewerController c,
  ) {
    final bool gridMode = _grid.value;
    final SessionImageLoader? loader = ref.watch(sessionImageLoaderProvider);
    final Widget? gridRaw = _gridLayer(c, loader);
    final ViewerFlight? flight = _flight;
    // Blip fix (owner 2026-12-01): a move toward the grid whose photo has
    // not painted yet leaves the single view drawn (as the person last saw
    // it) under the still-hidden flight, so no frame is a bare ground.
    final bool holdSingle =
        flight != null && !flight.toSingle && !_flightPainted;
    final Widget? moving = flight == null
        ? null
        : ViewerFlightLayer(
            key: const ValueKey<String>('viewer-flight-layer'),
            holdBack: holdSingle,
            onPainted: _flightPaintedNow,
            onResized: _cutHold,
            flight: flight,
            t: _pinchHero ? kAlwaysCompleteAnimation : _flightT,
            // D99 r1 P2-3: a pinch out moves only this layer.
            live: _pinchHero ? _pinchLive : null,
            loader: loader,
            ground: StashPalette.of(context).wall,
          );
    // The grid's bar (close, options) lies under the ignoring single and
    // flight during the hold: it takes no touch until the move starts (blip
    // round 13). Wrapped in both branches, so the grid keeps its element.
    final Widget? grid = gridRaw == null
        ? null
        : ExcludeSemantics(
            excluding: holdSingle,
            child: IgnorePointer(ignoring: holdSingle, child: gridRaw),
          );
    if (gridMode && !holdSingle) {
      return Stack(fit: StackFit.expand, children: <Widget>[?grid, ?moving]);
    }
    final Widget single = _single(context, l, c, loader);
    // A photo growing out of its cell: the single view is built (its
    // photo decodes) but shows only once the photo has landed. A move to
    // the grid keeps it drawn until the flight's picture has painted
    // ([holdSingle]).
    final bool shown = flight == null || holdSingle;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ?grid,
        // Keyed: the grid coming and going around it never rebuilds the
        // pager (its photos stay decoded).
        Opacity(
          key: const ValueKey<String>('viewer-single'),
          opacity: shown ? 1 : 0,
          child: IgnorePointer(ignoring: flight != null, child: single),
        ),
        ?moving,
      ],
    );
  }

  Widget _single(
    BuildContext context,
    AppLocalizations l,
    ImageViewerController c,
    SessionImageLoader? loader,
  ) {
    final ImagePagedList images = c.images;
    if (_pager == null || _pagerGeneration != images.generation) {
      final PageController? old = _pager;
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
      _pager = PageController(initialPage: c.index);
      _pagerGeneration = images.generation;
      _schedulePreload();
    }
    final int serverBack = ref.watch(serverBackCountProvider);
    final bool locked =
        _zoom.isZoomed ||
        _overlay.value ||
        _pointers >= 2 ||
        _zoom.pull.value.active;
    final Size window = MediaQuery.sizeOf(context);
    final Color wall = StashPalette.of(context).wall;
    final bool lineHidden = _flight != null || _zoom.pull.value.active;
    final ImageCard? current = c.current;
    final List<double>? matrix = _filters.current.matrix();
    final Widget pager = Semantics(
      label: current == null
          ? null
          : l.imageViewerSemantic(
              c.index + 1,
              images.length,
              current.displayTitle,
            ),
      child: PageView.builder(
        key: ValueKey<String>('viewer-pager-${images.generation}'),
        controller: _pager,
        physics: locked
            ? const NeverScrollableScrollPhysics()
            : const PageScrollPhysics(),
        itemCount: images.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (BuildContext context, int i) {
          final bool active = i == c.index;
          return ViewerPage(
            key: ValueKey<String>('viewer-slot-$i'),
            card: images.itemAt(i),
            loader: loader,
            active: active,
            zoom: _zoom,
            quarterTurns: active ? _turns.value : 0,
            pageFailed: images.isFailedAt(i),
            pageTimed: !_offline(images.failureAt(i)),
            onRetryPage: () => unawaited(images.retry(i)),
            // Review media-rework-step3-r3 P3: a tap on a failed page reads
            // it again now, only once the pager has settled on it (a tap
            // that stops a swipe on its way elsewhere does nothing).
            onRetryTap: () {
              final PageController? pager = _pager;
              final double? shown = pager != null && pager.hasClients
                  ? pager.page
                  : null;
              if (shown == null || (shown - i).abs() > 0.01) return;
              if (images.isFailedAt(i)) unawaited(images.retry(i));
            },
            onStatus: active ? _onStatus : null,
            colorMatrix: active ? matrix : null,
            clipLoop: !_slideshow.enabled,
            onClip: active ? _onClip : null,
            serverBack: serverBack,
            retryKey: images,
            // Its own list page: other pages' reads (or the viewer list's
            // retry) never reset this page's backoff (r2 P1-1).
            retrySlot: images.pageAt(i),
            reads: images.readsAt(i),
          );
        },
      ),
    );
    final bool side = windowClassOf(context) == WindowClass.expanded;
    // D106.2: where the gallery line sits (Settings > Images > Gallery line).
    final bool lineTop = ref.watch(galleryLineTopProvider);
    final Widget? overlay = _overlay.value && current != null
        ? _overlayFor(l, c, current, side)
        : null;
    final Duration dur = StashMotion.of(context, StashTokens.durState);
    return Listener(
      // OC46: a second finger down means the page swipe loses, so a pinch
      // that drifts sideways zooms instead of paging.
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onViewerPointerDown,
      onPointerUp: _onViewerPointerEnd,
      onPointerCancel: _onViewerPointerEnd,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // D99: the ground thins as the photo is pulled toward the grid,
          // which shows through underneath.
          ValueListenableBuilder<ViewerPull>(
            valueListenable: _zoom.pull,
            builder: (BuildContext context, ViewerPull pull, Widget? child) =>
                Opacity(opacity: pull.ground(window), child: child),
            child: ColoredBox(color: wall),
          ),
          // The tapped card's picture until the first page paints its own
          // (black-blip fix: gallery card → single image).
          ?_standInLayer(c, window),
          _photoTaps(current, pager),
          // D196: the slideshow's crossfade fades the old photo out here.
          Positioned.fill(child: ViewerFadeOut(request: _fadeOut)),
          // D89 G1: while the gallery line scrubs, the photo itself shows
          // the image being chosen (its thumbnail), over the pager.
          if (_hasCounter(c))
            Positioned.fill(
              child: ViewerScrubPhoto(
                index: _scrubPhoto,
                imageOf: (
                  int i, {
                  ImageFetchPriority priority = ImageFetchPriority.foreground,
                }) => _scrubImageOf(c, loader, i, priority),
                matrixOf: (int i) => _scrubMatrixOf(c, i),
                refresh: Listenable.merge(<Listenable>[images, _scrubRefresh]),
                keeps: _preloader.keeps,
              ),
            ),
          AnimatedSwitcher(
            duration: dur,
            switchInCurve: StashTokens.easeSheet,
            switchOutCurve: StashTokens.easeOut,
            // Fade only: the glass overlay settles its content into place by
            // itself, so a second movement here would stack on top of it.
            transitionBuilder: (Widget child, Animation<double> a) =>
                FadeTransition(opacity: a, child: child),
            child: overlay == null
                ? const SizedBox.shrink(key: ValueKey<String>('no-overlay'))
                : side
                ? Align(
                    key: const ValueKey<String>('overlay-side'),
                    alignment: AlignmentDirectional.centerEnd,
                    child: SizedBox(
                      width: ImageOverlay.paneWidth,
                      child: overlay,
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey<String>('overlay-full'),
                    child: overlay,
                  ),
          ),
          // D64: a gallery's position counter, on top of the overlay so it
          // stays readable while the details are open. D106.2: the viewer
          // may mirror it to the top (Settings > Images > Gallery line).
          if (_hasCounter(c))
            Positioned(
              left: 0,
              right: 0,
              top: lineTop ? ViewerCounter.topOf(context) : null,
              bottom: lineTop ? null : ViewerCounter.bottomOf(context),
              // D99: the line fades out (80 ms) as the photo leaves for the
              // grid and back in (160 ms) once a photo from it has landed.
              child: AnimatedOpacity(
                key: const ValueKey<String>('viewer-line-fade'),
                opacity: lineHidden ? 0 : 1,
                duration: StashMotion.of(
                  context,
                  lineHidden
                      ? ViewerModeMotion.lineOut
                      : ViewerModeMotion.lineIn,
                ),
                child: ViewerCounter(
                  index: c.index,
                  total: images.length,
                  shown: _controlsShown,
                  top: lineTop,
                  // The side pane owns the end strip while it is open: the
                  // counter's touch band stops at its start.
                  endInset: side && overlay != null
                      ? ImageOverlay.paneWidth
                      : 0,
                  onSeek: _seekFromLine,
                  onScrub: (int? i) => _scrubPhoto.value = i,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The photo's taps, read above the pager: a tap shows / hides the
  /// details, a double tap zooms in at the tap or back to fit. Owner bug
  /// (2026-10-02): while a swipe settles, the pager ignores pointers on its
  /// pages (Flutter's `Scrollable` does, for its ballistic and driven
  /// moves), so a double tap on the page itself was lost after a swipe:
  /// its first tap only stopped the settle, the second came in as a single
  /// tap. Up here both taps arrive. Not on a page still loading (nothing
  /// to zoom, no details to show).
  Widget _photoTaps(ImageCard? current, Widget pager) {
    final bool on = current != null;
    return RawGestureDetector(
      key: const ValueKey<String>('viewer-photo-taps'),
      behavior: HitTestBehavior.opaque,
      gestures: <Type, GestureRecognizerFactory>{
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (TapGestureRecognizer i) =>
                  i.onTap = on ? () => _setOverlay(!_overlay.value) : null,
            ),
        DoubleTapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
              DoubleTapGestureRecognizer.new,
              (DoubleTapGestureRecognizer i) {
                i.onDoubleTapDown = on
                    ? (TapDownDetails d) => _doubleTapAt = d.localPosition
                    : null;
                i.onDoubleTap = on ? _onPhotoDoubleTap : null;
              },
            ),
      },
      child: pager,
    );
  }

  /// A double tap during a swipe's settle lands the page first (the zoom
  /// is drawn about the page's own center), then zooms.
  void _onPhotoDoubleTap() {
    if (_ctl?.current == null) return;
    final PageController? pager = _pager;
    final double? page = pager != null && pager.hasClients ? pager.page : null;
    if (page != null && page != page.roundToDouble()) {
      pager!.jumpToPage(page.round());
    }
    _zoom.doubleTap(_doubleTapAt);
  }

  /// OC46: a second finger down on the viewer locks the pager (physics turns
  /// to never-scroll while [_pointers] is 2+) and cancels any page swipe
  /// already in progress, so its pinch is not read as sideways paging.
  void _onViewerPointerDown(PointerDownEvent event) {
    // A finger on the photo ends a crossfade at once (D196).
    _endFade(cut: true);
    _pointers++;
    _downPointers.add(event.pointer);
    if (_pointers == 2) {
      _cancelPagerSwipe();
      RestartScaleGesture.maybeOf(context)
          ?.restart(List<int>.of(_downPointers));
      _rebuildWith(() {});
    }
  }

  void _onViewerPointerEnd(PointerEvent event) {
    _downPointers.remove(event.pointer);
    if (_pointers == 0) return;
    _pointers--;
    if (_pointers == 1) _rebuildWith(() {});
  }

  /// Settles a page drag in progress back to the image on screen.
  void _cancelPagerSwipe() {
    final ImageViewerController? c = _ctl;
    final PageController? pager = _pager;
    if (c == null || pager == null || !pager.hasClients) return;
    final ScrollPosition pos = pager.position;
    if (!pos.isScrollingNotifier.value) return;
    pos.hold(() {});
    final PageMetrics metrics = pos as PageMetrics;
    final double? page = metrics.page;
    pager.jumpToPage((page ?? c.index.toDouble()).round());
  }

  /// D89 G1: a line seek (a tap, a drag or a fling on the gallery line)
  /// jumps straight to its image: the photo already showed it while
  /// scrubbing, so there is no slide through the photos between. The
  /// scrub layer then fades out over the full-quality photo.
  void _seekFromLine(int target) {
    final ImageViewerController? c = _ctl;
    final PageController? pager = _pager;
    if (c == null || pager == null || !pager.hasClients) return;
    final int t = target.clamp(0, c.images.length - 1);
    if (t == c.index) return;
    pager.jumpToPage(t);
  }

  /// D64: the position counter shows for a gallery's images.
  bool _hasCounter(ImageViewerController c) =>
      c.images.list.galleryId != null && c.images.length > 1;

  /// D89 G1: the thumbnail the photo shows while the line scrubs to image
  /// [index]: the page's own base-layer decode (Stash's thumbnail fitted
  /// to the screen, the same cache key as the page and the preloader), or
  /// null when its card is not loaded (the card's page is then requested;
  /// the scrub layer looks again when the list notifies, F4). [priority]
  /// steers only its download: a scrub thumbnail is background work, and
  /// the scrub layer's claim moves off it once passed (F3, media rework R1).
  ImageProvider<Object>? _scrubImageOf(
    ImageViewerController c,
    SessionImageLoader? loader,
    int index,
    ImageFetchPriority priority,
  ) {
    final ImageCard? card = c.images.itemAt(index);
    if (card == null) return null;
    return viewerDecodeProvider(
      loader,
      card.thumbnailUrl,
      MediaQuery.sizeOf(context),
      MediaQuery.devicePixelRatioOf(context),
      priority: priority,
    );
  }

  /// F5: the saved color filter of image [index] as a matrix, so its scrub
  /// thumbnail already carries it (the page applies it to the full image).
  /// Null when it has none, or is not known yet: it is then read and the
  /// scrub layer looks again when that is done. Rotation needs nothing: a
  /// page change resets it, so the image landed on is always unturned.
  List<double>? _scrubMatrixOf(ImageViewerController c, int index) {
    final ImageCard? card = c.images.itemAt(index);
    if (card == null) return null;
    final String id = card.id;
    final ImageColorFilter? known = _filters.known(id);
    if (known != null) return known.matrix();
    unawaited(
      _filters.learn(id).then((_) {
        if (mounted) _scrubRefresh.ping();
      }),
    );
    return null;
  }

  /// The viewer's controls (the gallery counter) show unless the image is
  /// zoomed in or a slideshow runs (immersive); the details overlay
  /// always brings them back.
  bool get _controlsShown =>
      _overlay.value || (!_zoom.isZoomed && !_slideshow.enabled);

  /// A state block with a way out (the viewer has no app bar).
  Widget _closable(Widget block) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      block,
      PositionedDirectional(
        top: MediaQuery.paddingOf(context).top + StashTokens.space2,
        start: StashTokens.space2,
        child: StashIconButton(
          key: const ValueKey<String>('viewer-close'),
          icon: Icons.arrow_back_rounded,
          semanticLabel: AppLocalizations.of(context).imageClose,
          onPressed: () => unawaited(Navigator.of(context).maybePop()),
        ),
      ),
    ],
  );
}

/// A read that failed because the server could not be reached: its quiet
/// retry waits for server-back instead of its own timer (R6).
bool _offline(Failure? f) => f != null && isConnectivityFailure(f);
