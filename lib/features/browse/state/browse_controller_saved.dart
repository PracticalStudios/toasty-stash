part of 'browse_controller.dart';

/// Saved-filter actions of a Browse list (split out of the controller to
/// keep it under the file cap).
mixin _BrowseSavedFilters on Notifier<BrowseListState> {
  BrowseSource? get _source;

  /// Saves the current query as a new saved filter, or overwrites
  /// [overwriteId]. On success the list shows it as the active saved filter.
  Future<Result<SavedFilter>> saveCurrent(
    String name, {
    String? overwriteId,
  }) async {
    final BrowseSource? src = _source;
    if (src == null) return const Err<SavedFilter>(CancelledFailure());
    final SavedFilter draft = state.query.toSavedFilter(
      name: name.trim(),
      id: overwriteId,
      perPage: state.perPage,
    );
    final Result<SavedFilter> r = await src.saveFilter(draft);
    if (!ref.mounted) return r;
    if (r case Ok<SavedFilter>(:final SavedFilter value)) {
      state = state.copyWith(
        query: state.query.copyWith(
          savedFilterId: value.id,
          savedFilterName: value.name,
        ),
      );
      ref.invalidate(browseSavedFiltersProvider);
    }
    return r;
  }

  /// Renames saved filter [f] to [name] on the server (C9): the filter
  /// itself is written back unchanged. The active filter's shown name
  /// follows.
  Future<Result<SavedFilter>> renameSaved(SavedFilter f, String name) async {
    final BrowseSource? src = _source;
    if (src == null || f.id == null) {
      return const Err<SavedFilter>(CancelledFailure());
    }
    final Result<SavedFilter> r = await src.saveFilter(f.withName(name.trim()));
    if (!ref.mounted) return r;
    if (r case Ok<SavedFilter>(:final SavedFilter value)) {
      if (state.query.savedFilterId == f.id) {
        state = state.copyWith(
          query: state.query.copyWith(savedFilterName: value.name),
        );
      }
      ref.invalidate(browseSavedFiltersProvider);
    }
    return r;
  }

  /// Deletes saved filter [id]. When it is the active one the criteria
  /// stay on screen but are no longer linked to it.
  Future<Result<bool>> deleteSaved(String id) async {
    final BrowseSource? src = _source;
    if (src == null) return const Err<bool>(CancelledFailure());
    final Result<bool> r = await src.deleteFilter(id);
    if (!ref.mounted) return r;
    if (r.isOk) {
      if (state.query.savedFilterId == id) {
        state = state.copyWith(query: state.query.copyWith(clearSaved: true));
      }
      ref.invalidate(browseSavedFiltersProvider);
    }
    return r;
  }
}
