// The Reels controller's saved-filter part (D229, D253): reading the
// server's saved filters, choosing one (the Filter window's Saved list)
// and Clear all under "Filter by". A private extension of the same
// library, like `reels_controller_list.dart`.
part of 'reels_controller.dart';

/// Whether two decoded JSON values say the same (the keys of an object in
/// any order): the criteria of a saved filter as read now and as applied.
bool _sameJson(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final Object? k in a.keys) {
      if (!b.containsKey(k) || !_sameJson(a[k], b[k])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!_sameJson(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

extension _ReelsFilters on ReelsController {
  /// Asks for the server's saved filters. One read runs at a time. While
  /// none has arrived the state says so (the window's Saved list shows
  /// its placeholder rows); a list read earlier stays up meanwhile.
  void _readSavedFilters() {
    if (_savedRead) {
      // A write from the window (D253) came after this read started: read
      // again when it answers, so the list shows the write.
      _savedReadAgain = true;
      return;
    }
    _savedRead = true;
    _s = _s.copyWith(
      savedFiltersLoading: _s.savedFilters.isEmpty,
      savedFiltersFailure: null,
    );
    _emit(const ReelsLoadSavedFilters());
  }

  /// The saved filters arrived (only mode SCENES is kept). The active
  /// saved filter follows its saved filter: a new name is taken, and
  /// criteria edited on the server (in Browse, D253 Q3 B) are applied,
  /// stored and the list is loaded again, once (the chosen sort stays).
  /// One that was deleted stays on as it was applied.
  void _onSavedFiltersLoaded(List<SavedFilter> filters) {
    _savedRead = false;
    _rereadSavedLater();
    final List<SavedFilter> scenes = <SavedFilter>[
      for (final SavedFilter f in filters)
        if (f.modeWire == 'SCENES') f,
    ];
    ReelsFilter filter = _s.filter;
    final String? activeId = filter.savedFilterId;
    // The active saved filter's criteria were edited on the server.
    bool edited = false;
    if (activeId != null && filter.isSaved) {
      for (final SavedFilter f in scenes) {
        if (f.id != activeId) continue;
        final ReelsFilter fresh = ReelsFilter.fromSaved(f);
        edited = !_sameJson(
          fresh.sceneFilter?.toSavedJson(),
          filter.sceneFilter?.toSavedJson(),
        );
        if (edited || fresh.name != filter.name) {
          filter = ReelsFilter(
            name: fresh.name,
            objectFilter: edited ? fresh.objectFilter : filter.objectFilter,
            savedFilterId: activeId,
          );
        }
        break;
      }
    }
    final bool changed = edited || filter.name != _s.filter.name;
    _s = _s.copyWith(
      savedFilters: scenes,
      savedFiltersLoading: false,
      savedFiltersFailure: null,
      savedFiltersReads: _s.savedFiltersReads + 1,
      filter: filter,
      resolvedSort: edited ? null : _s.resolvedSort,
    );
    if (changed) _persist();
    _resolvePendingFilter();
    if (edited) _requestReload();
  }

  /// The saved filters could not be read: a list read earlier stays.
  void _onSavedFiltersFailed(Failure? failure) {
    _savedRead = false;
    _rereadSavedLater();
    _s = _s.copyWith(
      savedFiltersLoading: false,
      savedFiltersFailure:
          failure ??
          const UnknownFailure('The saved filters could not be read'),
      savedFiltersReads: _s.savedFiltersReads + 1,
    );
    _resolvePendingFilter();
  }

  /// A read asked for while one ran goes out now.
  void _rereadSavedLater() {
    if (!_savedReadAgain) return;
    _savedReadAgain = false;
    _readSavedFilters();
  }

  /// `ReelsViewModel.kt:226-234`; `FilterArgs.kt:64-77`: [saved] becomes
  /// the active saved filter (one at a time), with its own sort. The
  /// window's picks stay and narrow it (D197 Q3 A; D253 Q3 B: it applies
  /// as one block, and "Changed since saved" shows while picks sit on
  /// top of it).
  void _selectSaved(SavedFilter saved) {
    _s = _s.copyWith(
      filter: ReelsFilter.fromSaved(saved),
      sort: saved.effectiveSort().reshuffled(nextSeed),
      resolvedSort: null,
      pendingFilterName: null,
    );
    _persist();
    _requestReload();
  }

  /// D60.4: "All scenes" clears the saved filter and keeps the chosen
  /// sort.
  void _selectAllScenes() {
    _s = _s.copyWith(
      filter: ReelsFilter.allScenes,
      resolvedSort: null,
      pendingFilterName: null,
    );
    _persist();
    _requestReload();
  }

  /// D229, D253: Clear all under "Filter by" removes the picks and the
  /// active saved filter in one reload; the sort stays.
  void _clearFilterBy() {
    if (_s.picks.isEmpty && !_s.filter.isSaved) return;
    _s = _s.copyWith(
      picks: ReelsPicks.none,
      filter: ReelsFilter.allScenes,
      resolvedSort: null,
      pendingFilterName: null,
    );
    _persist();
    _requestReload();
  }
}
