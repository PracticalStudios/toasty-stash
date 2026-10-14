import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../browse/state/card_favorites.dart';
import '../../browse/state/sort_memory.dart';
import '../../common/detail/detail_loading.dart';
import '../data/entity_detail_source.dart';
import '../domain/entity_detail.dart';
import '../domain/entity_related.dart';

export '../../common/detail/detail_loading.dart'
    show
        DetailPhase,
        DetailState,
        DetailChange,
        DetailChangeSaved,
        DetailChangeNotSaved;

/// Where an entity detail screen is.
typedef EntityDetailPhase = DetailPhase;

/// Screen state for one entity.
typedef EntityDetailState = DetailState<EntityDetail>;

/// Result of a favorite or rating change, for the toast the screen shows.
typedef EntityChange<T> = DetailChange<T>;

/// The server stored the value; `previous` is what an undo writes back.
typedef EntityChangeSaved<T> = DetailChangeSaved<T>;

/// Nothing was changed on the server; the shown value went back.
typedef EntityChangeNotSaved<T> = DetailChangeNotSaved<T>;

/// Loads one performer / studio / tag / group / marker and owns its
/// favorite and rating writes (single-field updates). Loading, refresh and
/// the optimistic writes come from [DetailLoadController]; each load is
/// one `find*` request.
class EntityDetailController extends DetailLoadController<EntityDetail> {
  EntityDetailController(this.key);

  final EntityKey key;

  EntityDetailSource? get _source => ref.read(entityDetailSourceProvider);

  @override
  EntityDetailState build() {
    final EntityDetailState first = initialState(
      hasSource: ref.watch(entityDetailSourceProvider) != null,
    );
    // dd-r2 N2/N3: one favorite and rating for every card. What the page
    // shows (loaded, written, undone, gone back) becomes the cards' value,
    // and a change from a card's "⋮" shows here at once.
    listenSelf((EntityDetailState? before, EntityDetailState now) {
      final EntityDetail? d = now.detail;
      if (d != null && !identical(d, before?.detail)) {
        recordEntityDetail(ref, d);
      }
    });
    ref.onDispose(
      ref.read(cardFavoritesProvider.notifier).pageOpened(key.kind, key.id),
    );
    final String card = cardEntityKey(key.kind, key.id);
    ref.listen<bool?>(
      cardFavoritesProvider.select((Map<String, bool> m) => m[card]),
      (bool? _, bool? v) {
        final EntityDetail? d = state.detail;
        if (v == null || d == null || d.favorite == null) return;
        if (d.favorite == v) return;
        state = state.copyWith(detail: d.withFavorite(v));
      },
    );
    ref.listen<int?>(
      cardRatingsProvider.select((Map<String, int> m) => m[card]),
      (int? _, int? v) {
        final EntityDetail? d = state.detail;
        if (v == null || d == null) return;
        final int? rating = v == 0 ? null : v;
        if (d.rating100 == rating) return;
        state = state.copyWith(detail: d.withRating(rating));
      },
    );
    return first;
  }

  @override
  Future<Result<EntityDetail?>>? fetch() => _source?.load(key.kind, key.id);

  /// Memoized counts are dropped and only this entity's related shelves
  /// reload (E14), not those of every detail page in the stack.
  @override
  void onRefresh() {
    _source?.invalidateCounts();
    final EntityDetail shown = state.detail!;
    for (final bool children in <bool>[false, true]) {
      for (final RelatedSpec s in relatedSpecsFor(
        shown,
        includeChildren: children,
        sorts: ref.read(sortMemoryProvider).browse,
      )) {
        ref.invalidate(entityRelatedProvider(s));
      }
    }
  }

  /// Sets the favorite flag. Shows at once; goes back when the write fails
  /// or is blocked offline.
  Future<EntityChange<bool>> setFavorite(bool favorite) async {
    final EntityDetail? d = state.detail;
    final bool previous = d?.favorite ?? false;
    final EntityDetailSource? source = _source;
    if (d == null || source == null || d.favorite == null) {
      return EntityChangeNotSaved<bool>(
        const UnknownFailure('Not loaded'),
        previous,
      );
    }
    return optimisticWrite<bool>(
      before: d,
      previous: previous,
      next: favorite,
      apply: (EntityDetail cur, bool v) => cur.withFavorite(v),
      write: () => source.setFavorite(key.kind, key.id, favorite),
    );
  }

  /// Sets the rating (0 or null clears it). Shows at once; goes back when
  /// the write fails or is blocked offline.
  Future<EntityChange<int?>> setRating(int? rating100) async {
    final EntityDetail? d = state.detail;
    final int? previous = d?.rating100;
    final int? next = (rating100 == null || rating100 <= 0) ? null : rating100;
    final EntityDetailSource? source = _source;
    if (d == null || source == null || !d.ratingEditable) {
      return EntityChangeNotSaved<int?>(
        const UnknownFailure('Not loaded'),
        previous,
      );
    }
    return optimisticWrite<int?>(
      before: d,
      previous: previous,
      next: next,
      apply: (EntityDetail cur, int? v) => cur.withRating(v),
      write: () => source.setRating(key.kind, key.id, next),
    );
  }
}

/// Detail state per entity. Auto-disposed when no page shows it.
final entityDetailControllerProvider = NotifierProvider.autoDispose
    .family<EntityDetailController, EntityDetailState, EntityKey>(
      EntityDetailController.new,
    );

/// First page + total of one related shelf. The detail page keeps it while
/// it is shown, so a page costs one list + one memoized count request per
/// shelf (at most 8 shelves, 12 items each); leaving the page drops it.
final entityRelatedProvider = FutureProvider.autoDispose
    .family<Result<RelatedPage>, RelatedSpec>((
      Ref ref,
      RelatedSpec spec,
    ) async {
      final EntityDetailSource? source = ref.watch(entityDetailSourceProvider);
      if (source == null) {
        return const Err<RelatedPage>(UnknownFailure('No server'));
      }
      return source.related(spec);
    });
