// The Reels controller's view-model part (pure move out of
// `reels_controller.dart`, packet R15): start, sort / filter and paging,
// ported from Kotlin `ui/pages/ReelsViewModel.kt`. A private extension of
// the same library, so it reads and replaces the controller's state as
// before.
part of 'reels_controller.dart';

extension _ReelsList on ReelsController {
  /// `ReelsViewModel.kt:71-112`, with D17 fix 1: the stored criteria are
  /// re-applied. A store written before D17 that holds only a filter name
  /// defers the first load until the saved filters arrive
  /// ([_resolvePendingFilter]).
  void _start(Map<String, Object?> stored) {
    if (_s.started) return;
    final prefs = ReelsPrefs.read(stored);
    final criteria = prefs.filterCriteriaJson;
    var filter = ReelsFilter.allScenes;
    String? pending;
    if (criteria != null) {
      filter = ReelsFilter.fromStored(
        name: prefs.filterName,
        id: prefs.filterId,
        criteriaJson: criteria,
      );
    } else if (prefs.isLegacyNameOnly) {
      pending = prefs.filterName;
    }
    _s = _s.copyWith(
      started: true,
      sort: prefs.sort,
      loop: prefs.loop,
      autoAdvance: prefs.autoAdvance,
      fillScreen: prefs.fillScreen,
      hideControls: prefs.hideControls,
      filter: filter,
      pendingFilterName: pending,
      picks: prefs.picks,
      volume: prefs.volume,
      muted: prefs.muted,
    );
    // D253: quick toggles that were on moved into the picks; one write
    // removes the old keys. An old name-only store is written once its
    // name is looked up ([_resolvePendingFilter]), not before, so the
    // name is never lost.
    if (prefs.migratedQuickFilters && pending == null) _persist();
    _readSavedFilters();
    _loadScenes();
  }

  /// D17 fix 1 for old name-only stores: once the saved filters are known
  /// (or failed to load), apply the SCENES saved filter with that name, or
  /// all scenes under the default name when none matches. The stored sort
  /// is kept. The upgraded prefs are written, then the first load runs.
  void _resolvePendingFilter() {
    final name = _s.pendingFilterName;
    if (name == null) return;
    var filter = ReelsFilter.allScenes;
    for (final f in _s.savedFilters) {
      if (f.name == name) {
        filter = ReelsFilter.fromSaved(f);
        break;
      }
    }
    _s = _s.copyWith(filter: filter, pendingFilterName: null);
    _persist();
    _loadScenes();
  }

  /// `ReelsViewModel.kt:212-217`.
  void _setSort(SortSpec sort) {
    _s = _s.copyWith(sort: sort, resolvedSort: null);
    _persist();
    _loadScenes();
  }

  /// Full load (`ReelsViewModel.kt:125-163`). Ignored while any load runs,
  /// and while an old stored filter name is still being looked up (D17).
  void _loadScenes() {
    if (_s.isLoading || _s.pendingFilterName != null) return;
    final resolved = ReelsSort.resolveForLoad(_s.sort, nextSeed);
    final req = ReelsPageRequest(
      requestId: _s.nextRequestId,
      page: 1,
      sort: resolved,
      sceneFilter: effectiveSceneFilter,
      ids: effectiveSceneIds,
      append: false,
    );
    _s = _s.copyWith(
      isLoading: true,
      generation: _s.generation + 1,
      loadedPage: 0,
      hasMore: true,
      resolvedSort: resolved,
      inFlight: req,
      nextRequestId: _s.nextRequestId + 1,
    );
    _emit(ReelsFetchScenes(req));
  }

  /// Load more (`ReelsViewModel.kt:165-202`). Without a stored listing sort
  /// a random sort gets a fresh seed for this request only (`:171`).
  void _loadMore() {
    if (_s.isLoading || !_s.hasMore) return;
    final sort = _s.resolvedSort ?? ReelsSort.resolveForLoad(_s.sort, nextSeed);
    final req = ReelsPageRequest(
      requestId: _s.nextRequestId,
      page: _s.loadedPage + 1,
      sort: sort,
      sceneFilter: effectiveSceneFilter,
      ids: effectiveSceneIds,
      append: true,
    );
    _s = _s.copyWith(
      isLoading: true,
      inFlight: req,
      nextRequestId: _s.nextRequestId + 1,
    );
    _emit(ReelsFetchScenes(req));
  }

  void _onScenesLoaded(int requestId, List<String> ids) {
    final req = _s.inFlight;
    if (req == null || req.requestId != requestId) return;
    final old = _s.sceneIds;
    var list = old;
    if (!req.append) {
      list = List.unmodifiable(ids);
      _s = _s.copyWith(
        loadedPage: 1,
        hasMore: ids.length >= ReelsState.pageSize,
      );
    } else {
      if (ids.isNotEmpty) {
        list = List.unmodifiable([...old, ...ids]);
        _s = _s.copyWith(loadedPage: req.page);
      }
      _s = _s.copyWith(hasMore: ids.length >= ReelsState.pageSize);
    }
    _s = _s.copyWith(isLoading: false, inFlight: null, sceneIds: list);
    // A list equal to the old one is not a change (Kotlin StateFlow).
    if (_sameList(old, list)) {
      if (!req.append) _resumeAfterSameReload();
      return;
    }
    if (req.append) {
      _refreshPreloadAfterAppend();
    } else {
      _restartFlows();
    }
  }

  /// D17 fix 3: Kotlin restarted both flows on an append, handling the
  /// settled page again and starting a second tracker on the same video.
  /// Only the preload flow re-runs now; the settle flow keeps its state.
  void _refreshPreloadAfterAppend() {
    final sc = _sc;
    if (sc == null) return;
    _setScreen(
      sc.copyWith(lastTarget: null, flowsActive: _s.sceneIds.isNotEmpty),
    );
  }

  /// A full reload that brought back the same rows: the reset step
  /// already cleared every player, so the flows would wait for a swipe
  /// with no video on screen. The settled page is prepared and played
  /// again (a flow restart) unless its player already holds its scene;
  /// the preload pass re-runs either way for the neighbours.
  void _resumeAfterSameReload() {
    final sc = _sc;
    if (sc == null || _s.sceneIds.isEmpty) return;
    final page = sc.settledPage;
    final held =
        page >= 0 &&
        page < _s.sceneIds.length &&
        sc.sceneInSlotOf(page) == _s.sceneIds[page];
    if (!held) {
      _restartFlows();
      return;
    }
    _setScreen(sc.copyWith(lastTarget: null, flowsActive: true));
  }

  /// Tries a failed first load again: the scene list, plus the saved
  /// filters when none arrived. Nothing happens while a load runs or
  /// once rows are shown.
  void _retryLoad() {
    if (!_s.started || _s.isLoading || _s.sceneIds.isNotEmpty) return;
    if (_s.savedFilters.isEmpty) _readSavedFilters();
    _loadScenes();
  }

  static bool _sameList(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
