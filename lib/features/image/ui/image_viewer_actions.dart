part of 'image_viewer_screen.dart';

/// Image viewer: the overlay's actions (view controls, slideshow, sort,
/// rating, O-counter, tags and performers with undo, links out).
extension _ImageViewerActions on _ImageViewerScreenState {
  Widget _overlayFor(
    AppLocalizations l,
    ImageViewerController c,
    ImageCard card,
    bool side,
  ) {
    // D106.2: the gallery line may sit at the top; the full-screen overlay
    // then keeps its pinned bar and text below the counter's zone.
    final bool lineTop = ref.watch(galleryLineTopProvider);
    final bool counter = _hasCounter(c);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    return ImageOverlay(
      card: c.detail?.card ?? card,
      detail: c.detail,
      detailFailed: c.detailFailure != null,
      detailOffline: _offline(c.detailFailure),
      serverBack: ref.watch(serverBackCountProvider),
      detailReads: c.detailReads,
      position: c.index,
      total: c.images.length,
      slideshowOn: _slideshow.enabled,
      writesEnabled: !c.writing,
      sidePane: side,
      galleryId: c.images.list.galleryId,
      delaySeconds: _delayNow,
      delayRow: _delayRow,
      // Portraits and the logo load after the photo (bandwidth order).
      pictureOf: images == null
          ? null
          : (String? url) =>
                images.provider(url, priority: ImageFetchPriority.background),
      // The side pane leaves the end strip free; the top line leaves the
      // bottom free and reserves the top instead.
      bottomReserve: side || !counter || lineTop
          ? 0
          : ViewerCounter.zoneHeight(context, c.images.length),
      topReserve: side || !counter || !lineTop
          ? 0
          : ViewerCounter.topZoneHeight(context, c.images.length),
      actions: ImageOverlayActions(
        close: () => unawaited(Navigator.of(context).maybePop()),
        hide: () => _setOverlay(false),
        rotate: (int q) =>
            _rebuildWith(() => _turns.value = (_turns.value + q) % 4),
        zoomBy: (double sign) => _zoom.zoomBy(sign * ViewerZoom.buttonStep),
        resetView: () {
          _zoom.reset();
          _rebuildWith(() => _turns.value = 0);
        },
        toggleSlideshow: _toggleSlideshow,
        sort: () => unawaited(_sort(c)),
        more: () => unawaited(_more(c)),
        rate: (int v) => unawaited(_rate(c, v)),
        addO: () => unawaited(_changeO(c, OCountChange.increment)),
        oMenu: () => unawaited(_oMenu(c)),
        open: _openEntity,
        remove: (BrowseKind k, EntityRef e) => unawaited(_chipMenu(c, k, e)),
        openPhotographer: _openPhotographer,
        showDetails: (String t) => unawaited(showImageDetailsSheet(context, t)),
        retryDetail: c.reloadDetail,
        filters: () => unawaited(_openFilters()),
        // D99.3 A: the grid button in the details (a gallery's photos).
        grid: _gridAvailable(c) ? _backToGrid : null,
      ),
    );
  }

  /// Color filters (fork `ImageFilterDialog`): the overlay closes so the
  /// image shows while the sliders move; the slideshow waits meanwhile.
  Future<void> _openFilters() async {
    _setOverlay(false);
    _slideshow.pause();
    await showImageFilterSheet(context, filters: _filters);
    if (mounted) _slideshow.resume();
  }

  /// Fork: starting the slideshow closes the overlay.
  void _toggleSlideshow() {
    if (_slideshow.enabled) {
      _slideshow.stop();
      return;
    }
    _slideshow.start();
    _setOverlay(false);
  }

  Future<void> _sort(ImageViewerController c) async {
    final SortSpec? next = await showImageSortSheet(
      context,
      c.sort,
      // A gallery's images: the sheet offers "Use as default" (D49).
      galleryDefault: c.images.list.galleryId != null,
    );
    if (next == null || !mounted) return;
    _zoom.reset(animate: false);
    _rebuildWith(() {
      _turns.value = 0;
      // A new order starts from the first photo: the grid from page 1.
      _gridPage.value = 0;
      _gridKey = GlobalKey<ViewerGridState>();
    });
    await c.resort(next);
  }

  /// The photo is zoomed or rotated: Reset view is offered (D160 Q1 A).
  bool get _viewChanged => _zoom.isZoomed || _turns.value != 0;

  void _resetView() {
    _zoom.reset();
    _rebuildWith(() => _turns.value = 0);
  }

  /// The More sheet (D160 Q1 A): Rotate, Reset view (only when changed),
  /// Color filters (marked On while one applies), Slideshow delay, Edit, and
  /// Delete set apart.
  Future<void> _more(ImageViewerController c) async {
    final bool writes =
        ref.read(connectivityProvider) == ConnectivityState.online;
    final ImageMoreChoice? choice = await showImageMoreSheet(
      context,
      writesEnabled: writes,
      stillImage: !(c.current?.isVideo ?? false),
      viewChanged: _viewChanged,
      filtersOn: _filters.current.hasEffect,
      delaySeconds: _delayNow,
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case ImageMoreChoice.rotate:
        final ImageRotateChoice? turn = await showImageRotateSheet(
          context,
          viewChanged: _viewChanged,
        );
        if (turn == null || !mounted) return;
        switch (turn) {
          case ImageRotateChoice.left:
            _rebuildWith(() => _turns.value = (_turns.value + 3) % 4);
          case ImageRotateChoice.right:
            _rebuildWith(() => _turns.value = (_turns.value + 1) % 4);
          case ImageRotateChoice.reset:
            _resetView();
        }
      case ImageMoreChoice.resetView:
        _resetView();
      case ImageMoreChoice.filters:
        await _openFilters();
      case ImageMoreChoice.slideshowDelay:
        // Q3 A's second way in: the row under the action row, focused.
        _delayRow.openFromMore(_delayNow);
      case ImageMoreChoice.edit:
        await _edit(c);
      case ImageMoreChoice.delete:
        final String? id = c.current?.id;
        if (id == null) return;
        _slideshow.pause();
        final bool deleted = await confirmAndDelete(
          context,
          kind: editKindOf(BrowseKind.image),
          id: id,
        );
        if (!mounted) return;
        // Owner bug 2026-10-01: a delete keeps the viewer open. The delete
        // event already took the image out ([_imagesDeleted]); the viewer
        // shows the next one (the previous one after the last) and closes
        // only when the list is empty now.
        if (deleted && c.images.length == 0) {
          Navigator.of(context).pop();
          return;
        }
        _slideshow.resume();
    }
  }

  /// More → Edit (D160 Q1 A): performers and tags (add or remove), or the
  /// editor for every other field.
  Future<void> _edit(ImageViewerController c) async {
    final bool writes =
        ref.read(connectivityProvider) == ConnectivityState.online;
    final ImageEditChoice? choice = await showImageEditSheet(
      context,
      writesEnabled: writes,
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case ImageEditChoice.performers:
        await _editPerformers(c);
      case ImageEditChoice.tags:
        // D93 1 D: the shared tag picker (search, several ticks, Done saves
        // once, Undo toast); the viewer reloads on the edit event.
        final String? imageId = (c.detail?.card ?? c.current)?.id;
        if (imageId != null) {
          await editItemTags(
            context,
            kind: editKindOf(BrowseKind.image),
            id: imageId,
          );
        }
      case ImageEditChoice.metadata:
        final String? id = c.current?.id;
        if (id != null) openItemEditor(context, BrowseKind.image, id);
    }
  }

  /// The image's performers in the shared picker (ticks, Done): one save
  /// of the new list, with Undo.
  Future<void> _editPerformers(ImageViewerController c) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final ImageCard? card = c.detail?.card ?? c.current;
    if (card == null) return;
    final List<EntityRef> now = _refsOf(card, BrowseKind.performer);
    final List<EditPick>? picked = await showLinkPicker(
      context,
      kind: EditEntity.performer,
      selected: <EditPick>[
        for (final EntityRef e in now) EditPick(e.id, e.name),
      ],
      multiple: true,
    );
    if (picked == null || !mounted) return;
    final Set<String> before = <String>{for (final EntityRef e in now) e.id};
    final Set<String> after = <String>{for (final EditPick e in picked) e.id};
    if (before.length == after.length && before.containsAll(after)) return;
    final List<EditPick> added = <EditPick>[
      for (final EditPick e in picked)
        if (!before.contains(e.id)) e,
    ];
    final List<EntityRef> removed = <EntityRef>[
      for (final EntityRef e in now)
        if (!after.contains(e.id)) e,
    ];
    final String message = added.length == 1 && removed.isEmpty
        ? l.imageRelationAdded(added.single.name)
        : removed.length == 1 && added.isEmpty
        ? l.imageRelationRemoved(removed.single.name)
        : l.imagePerformersSaved;
    await _relationChange(c, BrowseKind.performer, card.id, <EntityRef>[
      for (final EditPick e in picked) EntityRef(id: e.id, name: e.name),
    ], message);
  }

  /// Saves the slideshow delay chosen in the glass menu (D160 Q3 A) to
  /// the shared server setting (`imageLightbox.slideshowDelay`, the one
  /// Settings → Interface edits) and reads the settings back. The value
  /// is in use at once; a failed save puts the old one back with a toast.
  Future<void> _saveDelay(int seconds) async {
    if (!mounted) return;
    final AppLocalizations l = AppLocalizations.of(context);
    _rebuildWith(() => _pendingDelay = seconds);
    Result<void> r = const Err<void>(CancelledFailure());
    final ServerSession? session = await ref.read(serverSessionProvider.future);
    if (session != null && mounted) {
      final SettingsRepository repo = ref.read(
        settingsRepositoryFactoryProvider,
      )(session);
      r = await session.run(
        () => repo.apply(SettingTarget.interface, <String, Object?>{
          SlideshowDelay.serverPath: seconds,
        }),
      );
      if (r.isOk && mounted) {
        await ref.read(serverSettingsProvider.notifier).reload();
      }
    }
    if (!mounted) return;
    // A newer choice keeps its own pending value.
    if (_pendingDelay == seconds) _rebuildWith(() => _pendingDelay = null);
    if (r case Err<void>(:final Failure failure)) {
      _reportAuth(failure);
      showStashToast(
        context,
        message: isConnectivityFailure(failure)
            ? l.sceneWriteOffline
            : l.imageDelayNotSaved,
      );
    }
  }

  /// Images of the list deleted (here, in the editor or in a bulk edit):
  /// they leave the viewer's list, which stays on the same position, now
  /// the image after (the one before when the last one went). The grid,
  /// the gallery line and the pager follow the list. An empty list shows
  /// its empty state with its close button (More > Delete closes it).
  void _imagesDeleted(ImageViewerController c, Iterable<String> ids) {
    bool hit = false;
    for (final String id in ids) {
      if (c.removeImage(id)) hit = true;
    }
    if (!hit) return;
    // The close no longer shrinks into the card it opened from.
    PageOpenMotion.leaveOrigin(context);
    _zoom.reset(animate: false);
    _pendingCell = null;
    _rebuildWith(() => _turns.value = 0);
    _slideshow.clipCleared();
    if (c.images.length == 0) return;
    _schedulePreload();
    _ensureGridPage(c);
  }

  /// The current image saved in the editor: show the new values. Images
  /// deleted anywhere leave the list ([_imagesDeleted]).
  void _listenForEdits(ImageViewerController c) =>
      ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
        if (e == null || e.kind != editKindOf(BrowseKind.image)) return;
        if (e.type == EditEventType.deleted) {
          _imagesDeleted(c, e.ids.isEmpty ? <String>[e.id] : e.ids);
          return;
        }
        if (e.type == EditEventType.updated &&
            e.isAbout(editKindOf(BrowseKind.image), c.current?.id ?? '')) {
          c.reloadDetail();
        }
      });

  // ------------------------------------------------------------ writes

  void _reportAuth(Failure f) =>
      ref.read(authRecoveryProvider.notifier).report(f);

  Future<void> _rate(ImageViewerController c, int value) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? id = c.current?.id;
    final DetailChange<int?> change = await c.setRating(value, imageId: id);
    if (!mounted) return;
    switch (change) {
      case DetailChangeSaved<int?>(:final int? saved, :final int? previous):
        showStashToast(
          context,
          message: saved == null ? l.sceneRatingCleared : l.sceneRatingSaved,
          actionLabel: l.sceneUndo,
          onAction: () => unawaited(_undoRating(c, id!, previous)),
        );
      case DetailChangeNotSaved<int?>(:final Failure failure):
        _reportAuth(failure);
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.sceneWriteOffline
              : l.sceneRatingFailed,
        );
    }
  }

  Future<void> _undoRating(
    ImageViewerController c,
    String id,
    int? previous,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final DetailChange<int?> change = await c.setRating(previous, imageId: id);
    if (!mounted) return;
    showStashToast(
      context,
      message: switch (change) {
        DetailChangeSaved<int?>() => l.sceneRatingRestored,
        DetailChangeNotSaved<int?>(:final Failure failure) =>
          isConnectivityFailure(failure)
              ? l.sceneWriteOffline
              : l.sceneRatingFailed,
      },
    );
  }

  Future<void> _oMenu(ImageViewerController c) async {
    final OCountChange? change = await showImageOMenu(context);
    if (change != null && mounted) await _changeO(c, change);
  }

  Future<void> _changeO(ImageViewerController c, OCountChange kind) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? id = c.current?.id;
    final DetailChange<int> change = await c.changeO(kind, imageId: id);
    if (!mounted) return;
    switch (change) {
      case DetailChangeSaved<int>(:final int saved, :final int previous):
        showStashToast(
          context,
          message: l.sceneOCount(saved),
          actionLabel: saved == previous ? null : l.sceneUndo,
          onAction: saved == previous
              ? null
              : () => unawaited(_undoO(c, id!, previous)),
        );
      case DetailChangeNotSaved<int>(:final Failure failure):
        _reportAuth(failure);
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.sceneWriteOffline
              : l.imageOFailed,
        );
    }
  }

  Future<void> _undoO(ImageViewerController c, String id, int previous) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final DetailChange<int> change = await c.restoreO(id, previous);
    if (!mounted) return;
    showStashToast(
      context,
      message: switch (change) {
        DetailChangeSaved<int>() => l.imageORestored,
        DetailChangeNotSaved<int>(:final Failure failure) =>
          isConnectivityFailure(failure) ? l.sceneWriteOffline : l.imageOFailed,
      },
    );
  }

  List<EntityRef> _refsOf(ImageCard card, BrowseKind kind) =>
      kind == BrowseKind.tag
      ? card.tags
      : <EntityRef>[
          for (final PerformerRef p in card.performers)
            EntityRef(id: p.id, name: p.name),
        ];

  Future<DetailChange<List<EntityRef>>> _write(
    ImageViewerController c,
    BrowseKind kind,
    List<EntityRef> next,
    String id,
  ) => kind == BrowseKind.tag
      ? c.setTags(next, imageId: id)
      : c.setPerformers(next, imageId: id);

  Future<void> _chipMenu(
    ImageViewerController c,
    BrowseKind kind,
    EntityRef item,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final ImageChipChoice? choice = await showImageChipMenu(context, item.name);
    if (choice == null || !mounted) return;
    if (choice == ImageChipChoice.open) {
      _openEntity(kind, item.id, item.name);
      return;
    }
    final ImageCard? card = c.detail?.card ?? c.current;
    if (card == null) return;
    await _relationChange(c, kind, card.id, <EntityRef>[
      for (final EntityRef e in _refsOf(card, kind))
        if (e.id != item.id) e,
    ], l.imageRelationRemoved(item.name));
  }

  Future<void> _relationChange(
    ImageViewerController c,
    BrowseKind kind,
    String id,
    List<EntityRef> next,
    String doneMessage,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final DetailChange<List<EntityRef>> change = await _write(
      c,
      kind,
      next,
      id,
    );
    if (!mounted) return;
    switch (change) {
      case DetailChangeSaved<List<EntityRef>>(:final List<EntityRef> previous):
        showStashToast(
          context,
          message: doneMessage,
          actionLabel: l.sceneUndo,
          onAction: () => unawaited(() async {
            final DetailChange<List<EntityRef>> undo = await _write(
              c,
              kind,
              previous,
              id,
            );
            if (!mounted) return;
            showStashToast(
              context,
              message: undo is DetailChangeSaved<List<EntityRef>>
                  ? l.imageRelationRestored
                  : l.imageRelationFailed,
            );
          }()),
        );
      case DetailChangeNotSaved<List<EntityRef>>(:final Failure failure):
        _reportAuth(failure);
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.sceneWriteOffline
              : l.imageRelationFailed,
        );
    }
  }

  // ------------------------------------------------------------ links out

  /// Closes the viewer, then opens the entity in the current destination
  /// (the viewer covers the stack, so the page would open under it).
  void _leaveTo(String location) {
    final NavIntents nav = ref.read(navIntentsProvider);
    Navigator.of(context).pop();
    nav.push(location);
  }

  /// In the stack below the viewer (NAV-BUG-06). A performer linked from
  /// the image opens on Images (OC100).
  void _openEntity(BrowseKind kind, String id, String name) => _leaveTo(
    entityLocation(ref, kind, id, title: name, fromCard: BrowseKind.image),
  );

  /// Fork: the photographer opens the images with that photographer.
  void _openPhotographer(String name) => _leaveTo(
    relatedListLocation(
      BrowseQuery(
        kind: BrowseKind.image,
        filter: ObjectFilter(FilterEntity.image, <Criterion>[
          StringCriterion(
            id: 'photographer',
            modifier: CriterionModifier.equals,
            value: name,
          ),
        ]),
      ),
    ),
  );
}
