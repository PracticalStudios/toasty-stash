import '../../../core/result.dart';
import '../../../data/models/entities/entity_common.dart';
import '../domain/windowed_pages.dart';
import '../model/browse_item.dart';
import 'browse_query.dart';

/// Where a Browse list is in its life.
enum BrowsePhase {
  /// Nothing requested yet.
  idle,

  /// First page in flight and nothing to show yet (skeleton).
  loading,

  /// Items (possibly none) are shown.
  ready,

  /// The first page failed and there is nothing to show.
  error,
}

/// Hub presets from the tile menu (`preset` route parameter).
enum BrowsePreset {
  recent('recent'),
  top('top'),
  favorites('favorites');

  const BrowsePreset(this.wire);
  final String wire;

  static BrowsePreset? fromWire(String? s) {
    for (final BrowsePreset p in values) {
      if (p.wire == s) return p;
    }
    return null;
  }
}

/// Render state of one entity kind's list. Immutable.
class BrowseListState {
  const BrowseListState({
    required this.query,
    this.view = BrowseViewMode.grid,
    this.pages,
    this.count,
    this.totals,
    this.pagesLoaded = 0,
    this.perPage = 24,
    this.phase = BrowsePhase.idle,
    this.failure,
    this.moreFailure,
    this.loadingMore = false,
    this.refreshing = false,
    this.generation = 0,
    this.orderSwaps = 0,
  });

  final BrowseQuery query;
  final BrowseViewMode view;

  /// The listing's page store (E5): positions for every known page, items
  /// for at most [browseWindowPages] pages around the viewport. Shared and
  /// updated in place by the controller; every change comes with a new
  /// state object. Null before the first page.
  final WindowedPages<BrowseItem>? pages;

  /// Positions in the list (loaded items plus placeholders for pages not in
  /// memory).
  int get length => pages?.length ?? 0;

  bool get isEmpty => length == 0;

  /// Item at [index], or null while its page is not in memory (the list
  /// shows a placeholder and the controller fetches the page).
  BrowseItem? itemAt(int index) => pages?.itemAt(index);

  /// Items currently in memory, in list order (O(window)); for tests.
  List<BrowseItem> get items => pages?.residentItems ?? const <BrowseItem>[];

  /// Server total for the current query (null until the first page).
  final int? count;
  final ListTotals? totals;
  final int pagesLoaded;
  final int perPage;
  final BrowsePhase phase;

  /// Failure of the last full load or refresh. With items still shown it
  /// is reported inline; with none it becomes the error block.
  final Failure? failure;

  /// Failure of the last "load more".
  final Failure? moreFailure;
  final bool loadingMore;
  final bool refreshing;

  /// Bumped when a new listing starts (scroll goes back to the top).
  final int generation;

  /// Bumped when a held sort or direction change swaps its new order in
  /// (the cards on screen turn into the new order's cards).
  final int orderSwaps;

  bool get started => phase != BrowsePhase.idle;

  bool get hasMore =>
      count != null && perPage > 0 && pagesLoaded * perPage < count!;

  BrowseListState copyWith({
    BrowseQuery? query,
    BrowseViewMode? view,
    WindowedPages<BrowseItem>? pages,
    bool clearPages = false,
    int? count,
    ListTotals? totals,
    int? pagesLoaded,
    int? perPage,
    BrowsePhase? phase,
    Failure? failure,
    bool clearFailure = false,
    Failure? moreFailure,
    bool clearMoreFailure = false,
    bool? loadingMore,
    bool? refreshing,
    bool clearCount = false,
    int? generation,
    int? orderSwaps,
  }) => BrowseListState(
    query: query ?? this.query,
    view: view ?? this.view,
    pages: clearPages ? null : (pages ?? this.pages),
    count: clearCount ? null : (count ?? this.count),
    totals: clearCount ? null : (totals ?? this.totals),
    pagesLoaded: pagesLoaded ?? this.pagesLoaded,
    perPage: perPage ?? this.perPage,
    phase: phase ?? this.phase,
    failure: clearFailure ? null : (failure ?? this.failure),
    moreFailure: clearMoreFailure ? null : (moreFailure ?? this.moreFailure),
    loadingMore: loadingMore ?? this.loadingMore,
    refreshing: refreshing ?? this.refreshing,
    generation: generation ?? this.generation,
    orderSwaps: orderSwaps ?? this.orderSwaps,
  );

  /// Light restoration snapshot (query, view, how far the list was loaded).
  /// Grids have no density any more (D22); a `density` entry in an older
  /// snapshot is ignored on restore.
  Map<String, Object?> toSnapshot() => <String, Object?>{
    'query': query.toJson(),
    'view': view.name,
    'pages': pagesLoaded,
  };
}

/// Restored view state for one kind (see [BrowseListState.toSnapshot]).
class BrowseSnapshot {
  const BrowseSnapshot({
    required this.query,
    this.view = BrowseViewMode.grid,
    this.pages = 1,
  });

  final BrowseQuery query;
  final BrowseViewMode view;
  final int pages;

  static BrowseSnapshot? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final BrowseQuery? q = BrowseQuery.fromJson(raw['query']);
    if (q == null) return null;
    BrowseViewMode view = BrowseViewMode.grid;
    for (final BrowseViewMode m in BrowseViewMode.values) {
      if (m.name == raw['view']) view = m;
    }
    // A wall saved for a kind that has none (older snapshot) is a grid.
    if (view == BrowseViewMode.wall && !q.kind.hasWall) {
      view = BrowseViewMode.grid;
    }
    final Object? pages = raw['pages'];
    return BrowseSnapshot(
      query: q,
      view: view,
      pages: pages is int && pages > 0 ? pages : 1,
    );
  }
}

/// Search debounce (prototype 200 ms input + request).
const Duration browseSearchDebounce = Duration(milliseconds: 300);
