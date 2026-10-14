part of 'entity_detail_view.dart';

/// Entity detail: what the page does (open, open a list, play, favorite
/// and rating with undo).
extension _EntityDetailViewActions on _EntityDetailViewState {
  /// A link opens its page in the stack shown now (NAV-BUG-06).
  void _open(BrowseKind kind, String id, String name) => ref
      .read(navIntentsProvider)
      .push(entityLocation(ref, kind, id, title: name));

  /// The shelf of [spec] ([total] scenes) as a list, [index] the card's
  /// place in it (D27.1); null without a session.
  SceneInList? _shelfList(RelatedSpec spec, int index, int total) {
    final BrowseSource? src = ref.read(browseSourceProvider);
    if (src == null || total <= 0) return null;
    return SceneInList(
      BrowsePlayListSource.forQuery(
        source: src,
        query: spec.query,
        total: total,
      ),
      index,
    );
  }

  /// A scene of a related shelf opens with the shelf as its list (D27.1).
  void _openSceneInList(
    RelatedSpec spec,
    int index,
    int total,
    BrowseItem item,
  ) => SceneCardActions.openDetails(
    ref,
    item.id,
    item.title,
    inList: _shelfList(spec, index, total),
  );

  /// A tap on a shelf's scene plays it, the shelf after it (O-F7).
  void _playSceneInList(
    RelatedSpec spec,
    int index,
    int total,
    BrowseItem item,
  ) => SceneCardActions.play(
    context,
    ref,
    item.id,
    inList: _shelfList(spec, index, total),
  );

  void _openList(BrowseQuery query) =>
      ref.read(navIntentsProvider).push(relatedListLocation(query));

  void _play(String sceneId, double? start) => ref
      .read(navIntentsProvider)
      .push(
        AppRoutes.playerScene(
          sceneId,
          startSeconds: start,
          askResume: start == null,
        ),
      );

  Future<void> _setFavorite(bool value) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final EntityDetailSource? source = ref.read(entityDetailSourceProvider);
    final EntityKey key = _key;
    final EntityChange<bool> change = await _ctl.setFavorite(value);
    if (!mounted) return;
    if (change case EntityChangeNotSaved<bool>(:final Failure failure)) {
      _reportAuth(failure);
    }
    switch (change) {
      case EntityChangeSaved<bool>(:final bool saved, :final bool previous):
        showStashToast(
          context,
          message: saved ? l.entityFavoriteAdded : l.entityFavoriteRemoved,
          actionLabel: l.sceneUndo,
          onAction: () => _undoFavorite(
            l,
            source,
            key,
            previous,
            ref.read(cardFavoritesProvider.notifier),
          ),
        );
      case EntityChangeNotSaved<bool>(:final Failure failure):
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.entityFavoriteOffline
              : l.entityFavoriteFailed,
        );
    }
  }

  Future<void> _undoFavorite(
    AppLocalizations l,
    EntityDetailSource? source,
    EntityKey key,
    bool previous,
    CardFavorites cards,
  ) async {
    // The page may be gone by the time Undo is pressed; the write still
    // goes to the server through the source captured with the change, and
    // the cards follow (dd-r2 N2).
    if (!mounted) {
      final Result<bool>? r = await source?.setFavorite(
        key.kind,
        key.id,
        previous,
      );
      if (r case Ok<bool>(value: final bool v)) {
        cards.setFor(key.kind, key.id, v);
      }
      return;
    }
    final EntityChange<bool> change = await _ctl.setFavorite(previous);
    if (!mounted) return;
    if (change case EntityChangeNotSaved<bool>(:final Failure failure)) {
      _reportAuth(failure);
    }
    showStashToast(
      context,
      message: switch (change) {
        EntityChangeSaved<bool>() => l.entityFavoriteRestored,
        EntityChangeNotSaved<bool>(:final Failure failure) =>
          isConnectivityFailure(failure)
              ? l.entityFavoriteOffline
              : l.entityFavoriteFailed,
      },
    );
  }

  Future<void> _rate(int value) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final EntityDetailSource? source = ref.read(entityDetailSourceProvider);
    final EntityKey key = _key;
    final EntityChange<int?> change = await _ctl.setRating(value);
    if (!mounted) return;
    if (change case EntityChangeNotSaved<int?>(:final Failure failure)) {
      _reportAuth(failure);
    }
    switch (change) {
      case EntityChangeSaved<int?>(:final int? saved, :final int? previous):
        showStashToast(
          context,
          message: saved == null ? l.sceneRatingCleared : l.sceneRatingSaved,
          actionLabel: l.sceneUndo,
          onAction: () => _undoRating(
            l,
            source,
            key,
            previous,
            ref.read(cardRatingsProvider.notifier),
          ),
        );
      case EntityChangeNotSaved<int?>(:final Failure failure):
        showStashToast(context, message: _ratingFailureText(l, failure));
    }
  }

  Future<void> _undoRating(
    AppLocalizations l,
    EntityDetailSource? source,
    EntityKey key,
    int? previous,
    CardRatings cards,
  ) async {
    if (!mounted) {
      final Result<int?>? r = await source?.setRating(
        key.kind,
        key.id,
        previous,
      );
      if (r case Ok<int?>(value: final int? v)) {
        cards.setFor(key.kind, key.id, v);
      }
      return;
    }
    final EntityChange<int?> change = await _ctl.setRating(previous);
    if (!mounted) return;
    if (change case EntityChangeNotSaved<int?>(:final Failure failure)) {
      _reportAuth(failure);
    }
    showStashToast(
      context,
      message: switch (change) {
        EntityChangeSaved<int?>() => l.sceneRatingRestored,
        EntityChangeNotSaved<int?>(:final Failure failure) =>
          _ratingFailureText(l, failure),
      },
    );
  }

  /// A rejected sign-in (401/403) on a write or refresh raises the shared
  /// "sign in again" state, whose banner offers "Edit server".
  void _reportAuth(Failure failure) =>
      ref.read(authRecoveryProvider.notifier).report(failure);

  static String _ratingFailureText(AppLocalizations l, Failure f) =>
      isConnectivityFailure(f) ? l.sceneWriteOffline : l.sceneRatingFailed;
}
