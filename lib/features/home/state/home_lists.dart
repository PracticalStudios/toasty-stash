/// What each Home chip lists (D34, D36.2): "For you" from the shared For
/// you engine, a saved front-page row as that row's filter results, paged.
/// Both lists grow by one page as the end comes near; each page is one
/// server read (a row) or one ranking pass plus one display read (For
/// you).
///
/// Memory is windowed (B2-4, like Browse's E5): at most [homeWindowItems]
/// cards stay in memory. Past that, the oldest page is dropped from the
/// head; its positions stay (the grid keeps its height, so the scroll
/// position never jumps) and show placeholders. A row reads a dropped page
/// again when it scrolls back into view (the far end is dropped then); For
/// you pages are one-off rankings and are not read again. Memory:
/// O([homeWindowItems]) cards per list instead of O(items scrolled).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;

import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/local/json_snapshot_store.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/state/card_favorites.dart';
import '../../feed/domain/feed_items.dart';
import '../../foryou/engine/foryou_engine.dart';
import '../../gallery/data/gallery_cover_choice.dart';
import '../../gallery/data/gallery_cover_picker.dart' show GalleryCoverPicker;
import '../../foryou/state/foryou_service.dart';
import '../../foryou/state/foryou_settings.dart';
import '../domain/home_rows.dart';
import 'home_snapshot.dart';

/// A read that was dropped instead of answered: the server session closed
/// before it finished (a switch, a delete, a logout) or a newer request
/// superseded it (D88.8). It proves nothing about the server —
/// [isConnectivityFailure] is the "could not be reached" half — so a list
/// that hits one keeps exactly what it shows: no failure recorded, nothing
/// shown at the end, nothing reported to the caller (D57.7-8). The read
/// that replaced it (or the next read once the server answers) is the retry.
bool isCancelledRead(Failure failure) => failure is CancelledFailure;

/// Items read per page of a chip's list.
const int homePageSize = homeRowWindow;

/// Most cards a chip's list keeps in memory (8 pages, B2-4).
const int homeWindowItems = homePageSize * 8;

enum HomeListPhase { loading, ready, empty, error }

/// One chip's list. Immutable.
class HomeListState {
  const HomeListState({
    this.phase = HomeListPhase.loading,
    this.items = const <BrowseItem>[],
    this.total,
    this.query,
    this.failure,
    this.loadingMore = false,
    this.moreFailure,
    this.exhausted = false,
    this.generation = 0,
    this.head = 0,
    this.kinds = const <BrowseKind>[],
    this.savedPrefix = 0,
    this.savedAppendPageSize = homePageSize,
    this.keepScroll = false,
    this.savedChecked = false,
  });

  final HomeListPhase phase;

  /// The cards in memory: positions [head] .. [head] + length - 1.
  final List<BrowseItem> items;

  /// Positions before [items] whose cards were dropped (B2-4).
  final int head;

  /// The kind at every position, dropped ones included (For you lays its
  /// shelves out from it, D45.2): O(positions) small entries.
  final List<BrowseKind> kinds;

  /// Saved positions laid out as a finished page, even as new pages arrive.
  /// This keeps its final gallery shelf and incomplete card row in place.
  final int savedPrefix;

  /// The buffered ranking can append fewer cards than a normal page.
  /// Freeze its size so later pages cannot regroup that first batch's shelves.
  final int savedAppendPageSize;

  /// Positions in the list (dropped and in memory).
  int get length => head + items.length;

  /// Card at position [i], or null when it was dropped.
  BrowseItem? itemAt(int i) => i >= head && i < length ? items[i - head] : null;

  /// Rows: the row's total. For you: unknown.
  final int? total;

  /// Rows: the query listed (a random row carries its current seed).
  final BrowseQuery? query;
  final Failure? failure;
  final bool loadingMore;
  final Failure? moreFailure;
  final bool exhausted;

  /// Bumped when the list is replaced (refresh): the view scrolls to top.
  final int generation;

  /// D170: the list was replaced by a refresh nobody asked for (the
  /// connection came back): the view keeps its scroll position instead of
  /// going to the top on the new [generation].
  final bool keepScroll;

  /// For you, still loading: the device was checked and holds no saved
  /// page, so the loading look is what a cold start shows first
  /// (LaunchReveal, owner 2026-10-18).
  final bool savedChecked;

  HomeListState copyWith({
    HomeListPhase? phase,
    List<BrowseItem>? items,
    int? total,
    BrowseQuery? query,
    Failure? failure,
    bool clearFailure = false,
    bool? loadingMore,
    Failure? moreFailure,
    bool clearMoreFailure = false,
    bool? exhausted,
    int? generation,
    int? head,
    List<BrowseKind>? kinds,
    int? savedPrefix,
    int? savedAppendPageSize,
    bool? savedChecked,
  }) => HomeListState(
    phase: phase ?? this.phase,
    items: items ?? this.items,
    total: total ?? this.total,
    query: query ?? this.query,
    failure: clearFailure ? null : (failure ?? this.failure),
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailure: clearMoreFailure ? null : (moreFailure ?? this.moreFailure),
    exhausted: exhausted ?? this.exhausted,
    generation: generation ?? this.generation,
    head: head ?? this.head,
    kinds: kinds ?? this.kinds,
    savedPrefix: savedPrefix ?? this.savedPrefix,
    savedAppendPageSize: savedAppendPageSize ?? this.savedAppendPageSize,
    keepScroll: keepScroll,
    savedChecked: savedChecked ?? this.savedChecked,
  );
}

/// Shared paging of both lists: the first page, the next page, refresh
/// (the list stays on screen until the new one arrives).
abstract class HomeListNotifier extends Notifier<HomeListState> {
  int _run = 0;
  bool _busy = false;

  /// A saved page is on screen and its first automatic read is pending.
  /// D145: For you updates matching details without replacing that order.
  bool _cached = false;

  /// D145: For you keeps a painted saved order on automatic reads.
  @protected
  bool get retainSavedOrder => false;

  /// Keys used to reject repeats; For you also remembers dropped cards.
  @protected
  Set<String> get shownKeys => <String>{
    for (final BrowseItem i in state.items) homeCardIdentity(i),
  };

  /// Called only after the current first read has been accepted.
  @protected
  void firstPageShown({List<BrowseItem>? retainedRanking}) {}

  /// The recorded failure came from a refresh (a pull, a re-rank, a quiet
  /// server-back reload): only a refresh that could not reach the server
  /// reloads by itself when the server answers (D57.7-8). Cancelled or
  /// superseded reads preserve the retained failure's origin; a failed
  /// "load more" keeps offering its Retry.
  bool _refreshRead = false;

  /// Reads page [page] (0-based); [restart] starts the list over.
  Future<Result<(List<BrowseItem>, int?, bool)>> read(
    int page, {
    required bool restart,
  });

  int _page = 0;

  /// Starts paging from the first page (a list of another feature built
  /// on this one, such as an entity page's chip, D52.3). Call from
  /// `build`.
  @protected
  void startPaging() => _start();

  void _start() {
    final int run = ++_run;
    _page = 0;
    _busy = false;
    _cached = false;
    _refreshRead = false;
    // CAP-2: a list that failed while the server was unreachable reads
    // again once a request reaches it.
    ref.listen<ConnectivityState>(connectivityProvider, (
      ConnectivityState? before,
      ConnectivityState now,
    ) {
      final bool back =
          now == ConnectivityState.online && before != ConnectivityState.online;
      final Failure? more = state.moreFailure;
      if (back &&
          state.phase == HomeListPhase.error &&
          isConnectivityFailure(state.failure ?? const UnknownFailure(''))) {
        unawaited(retry());
      } else if (back &&
          _cached &&
          more != null &&
          isConnectivityFailure(more)) {
        // The saved page was kept for lack of a server: read it now.
        if (retainSavedOrder && !_refreshRead) {
          unawaited(_first(++_run, refresh: false));
        } else {
          unawaited(refresh(keepPosition: true));
        }
      } else if (back &&
          _refreshRead &&
          state.items.isNotEmpty &&
          more != null &&
          isConnectivityFailure(more)) {
        // A refresh that could not reach the server: the list reloads by
        // itself, quietly, instead of leaving a Retry block at the end of
        // a list that is otherwise fine (D57.7-8). The view keeps
        // its scroll position: a new generation alone sends it to the top
        // (D170).
        unawaited(refresh(keepPosition: true));
      }
    });
    scheduleMicrotask(() => _first(run, refresh: false));
  }

  /// Reads page 0 and puts the list up. Returns the failure this read
  /// recorded, or null: a read that was dropped ([isCancelledRead]) and a
  /// read a newer start has taken over from record nothing and report
  /// nothing — a superseded load is not a failure of this list (D57.7-8).
  Future<Failure?> _first(
    int run, {
    required bool refresh,
    bool keepPosition = false,
  }) async {
    _busy = true;
    final Result<(List<BrowseItem>, int?, bool)> r = await read(
      0,
      restart: true,
    );
    if (!ref.mounted || run != _run) return null;
    _busy = false;
    switch (r) {
      case Ok<(List<BrowseItem>, int?, bool)>(value: final v):
        _refreshRead = false;
        _page = 1;
        if (_cached && retainSavedOrder && !refresh) {
          final Map<String, BrowseItem> fresh = <String, BrowseItem>{
            for (final BrowseItem i in v.$1) homeCardIdentity(i): i,
          };
          final List<BrowseItem> items = <BrowseItem>[
            for (final BrowseItem i in state.items)
              fresh[homeCardIdentity(i)] ?? i,
          ];
          ref.read(cardFavoritesProvider.notifier).forgetItems(fresh.values);
          _cached = false;
          state = state.copyWith(
            items: items,
            exhausted: v.$3 || v.$1.isEmpty,
            clearMoreFailure: true,
          );
          firstPageShown(retainedRanking: v.$1);
          return null;
        }
        _cached = false;
        // dd-r3 N13: fresh list data wins over a favorite stored earlier.
        ref.read(cardFavoritesProvider.notifier).forgetItems(v.$1);
        state = HomeListState(
          phase: v.$1.isEmpty ? HomeListPhase.empty : HomeListPhase.ready,
          items: v.$1,
          kinds: <BrowseKind>[for (final BrowseItem i in v.$1) i.kind],
          total: v.$2,
          query: state.query,
          exhausted: v.$3 || v.$1.isEmpty,
          generation: refresh ? state.generation + 1 : state.generation,
          keepScroll: refresh && keepPosition,
        );
        firstPageShown();
        return null;
      case Err<(List<BrowseItem>, int?, bool)>(:final Failure failure):
        if (isCancelledRead(failure)) {
          // Dropped on purpose: what is shown stays, untouched.
          if (state.loadingMore) state = state.copyWith(loadingMore: false);
          return null;
        }
        _refreshRead = refresh;
        if (_cached && state.items.isNotEmpty) {
          // Offline start: the saved page stays; pull to refresh retries.
          state = state.copyWith(moreFailure: failure, exhausted: true);
        } else if (refresh && state.items.isNotEmpty) {
          state = state.copyWith(loadingMore: false, moreFailure: failure);
        } else {
          // Nothing is shown to keep: the list's error state is the report
          // (it carries the failure and its Retry), so nothing is returned
          // to a caller that would say it a second time.
          state = HomeListState(
            phase: HomeListPhase.error,
            failure: failure,
            query: state.query,
            generation: state.generation,
          );
          return null;
        }
        return failure;
    }
  }

  /// The next page, when the end of the list comes near.
  Future<void> loadMore() async {
    if (_busy || state.exhausted || state.phase != HomeListPhase.ready) {
      return;
    }
    _refreshRead = false;
    final int run = _run;
    _busy = true;
    state = state.copyWith(loadingMore: true, clearMoreFailure: true);
    final Result<(List<BrowseItem>, int?, bool)> r = await read(
      _page,
      restart: false,
    );
    if (!ref.mounted || run != _run) return;
    _busy = false;
    switch (r) {
      case Ok<(List<BrowseItem>, int?, bool)>(value: final v):
        _page++;
        // dd-r3 N13: fresh list data wins over a favorite stored earlier.
        ref.read(cardFavoritesProvider.notifier).forgetItems(v.$1);
        final Set<String> have = shownKeys;
        final List<BrowseItem> added = <BrowseItem>[
          for (final BrowseItem i in v.$1)
            if (have.add(homeCardIdentity(i))) i,
        ];
        List<BrowseItem> items = <BrowseItem>[...state.items, ...added];
        int head = state.head;
        // B2-4: keep at most [homeWindowItems]; drop the oldest pages.
        while (items.length > homeWindowItems) {
          final int drop = math.min(homePageSize, items.length);
          items = items.sublist(drop);
          head += drop;
        }
        state = state.copyWith(
          items: items,
          head: head,
          kinds: <BrowseKind>[
            ...state.kinds,
            for (final BrowseItem i in added) i.kind,
          ],
          total: v.$2,
          loadingMore: false,
          exhausted: v.$3 || v.$1.isEmpty,
        );
      case Err<(List<BrowseItem>, int?, bool)>(:final Failure failure):
        if (isCancelledRead(failure)) {
          // Dropped on purpose: the page read is not a "couldn't load
          // more" the user has to answer, so no Retry block is left at the
          // end of the list (D57.7-8).
          state = state.copyWith(loadingMore: false);
        } else {
          state = state.copyWith(loadingMore: false, moreFailure: failure);
        }
    }
  }

  /// Whether a dropped head page can be read again ([reviveHead]).
  bool get canRevive => false;

  /// The list scrolled back into dropped positions: reads the page just
  /// before the cards in memory again and drops the far end instead, so
  /// memory stays bounded both ways. Rows only ([canRevive]).
  Future<void> reviveHead() async {
    if (!canRevive ||
        _busy ||
        state.head == 0 ||
        state.phase != HomeListPhase.ready) {
      return;
    }
    final int run = _run;
    _busy = true;
    final int page = state.head ~/ homePageSize - 1;
    final Result<(List<BrowseItem>, int?, bool)> r = await read(
      page,
      restart: false,
    );
    if (!ref.mounted || run != _run) return;
    _busy = false;
    final List<BrowseItem>? got = r.valueOrNull?.$1;
    if (got == null) return;
    // The page fills exactly the positions it had (a server page is
    // [homePageSize] long); a short answer moves the head by what came.
    final List<BrowseItem> page0 = got.take(homePageSize).toList();
    if (page0.isEmpty) return;
    // dd-r3 N13: fresh list data wins over a favorite stored earlier.
    ref.read(cardFavoritesProvider.notifier).forgetItems(page0);
    List<BrowseItem> items = <BrowseItem>[...page0, ...state.items];
    final int head = math.max(0, state.head - page0.length);
    bool trimmed = false;
    while (items.length > homeWindowItems) {
      items = items.sublist(0, items.length - homePageSize);
      _page--;
      trimmed = true;
    }
    state = state.copyWith(
      items: items,
      head: head,
      // The far end's positions go with its cards (they are read again).
      kinds: trimmed
          ? state.kinds.sublist(
              0,
              math.min(state.kinds.length, head + items.length),
            )
          : null,
      exhausted: trimmed ? false : state.exhausted,
    );
  }

  /// Retry after a failed first page or next page.
  Future<void> retry() async {
    if (_cached && retainSavedOrder) {
      await _first(++_run, refresh: _refreshRead);
      return;
    }
    if (state.phase == HomeListPhase.error) {
      final int run = ++_run;
      state = HomeListState(query: state.query, generation: state.generation);
      await _first(run, refresh: false);
      return;
    }
    await loadMore();
  }

  /// Pull to refresh: a new list; the shown one stays until it arrives.
  /// Returns the failure this refresh recorded, if any — never one left
  /// over from an earlier page, and never a dropped read: a refresh a
  /// newer one took over from keeps the shown list quietly, and it is the
  /// newer refresh that reports (D57.7-8).
  ///
  /// [keepPosition] (D170): a refresh nobody asked for (the connection came
  /// back) must not send a list the reader has scrolled to the top.
  Future<Failure?> refresh({bool keepPosition = false}) async {
    final int run = ++_run;
    _page = 0;
    // A page read still in flight belongs to the list being replaced; it
    // is dropped by [run], and its spinner must not outlive it.
    if (state.loadingMore) state = state.copyWith(loadingMore: false);
    return _first(run, refresh: true, keepPosition: keepPosition);
  }
}

/// Home "For you": pages of the shared engine (D36.3), scenes and
/// galleries blended by the Feed's mix.
class HomeForYouList extends HomeListNotifier {
  ForYouService? _service;
  final Set<String> _shown = <String>{};
  List<BrowseItem>? _pendingPage;
  Future<void> _snapshotWrite = Future<void>.value();

  @override
  bool get retainSavedOrder => true;

  @override
  Set<String> get shownKeys => _shown;

  @override
  HomeListState build() {
    _service = ref.watch(forYouServiceProvider);
    _shown.clear();
    _pendingPage = null;
    // O-F22: a "For you" settings edit (Settings or the Feed) re-ranks
    // the list with the new values.
    ref.listen<ForYouSettingsChange>(forYouSettingsChangesProvider, (
      ForYouSettingsChange? before,
      ForYouSettingsChange next,
    ) {
      if (next.settings != null && next.revision != before?.revision) {
        unawaited(refresh());
      }
    });
    if (_service == null) {
      // Invalidate reads from a server whose service has just closed.
      _run++;
      return const HomeListState();
    }
    _start();
    unawaited(_paintSaved());
    return const HomeListState();
  }

  String? get _serverId => ref.read(activeServerProvider)?.id;

  /// D145: paint locally while ranking runs; keep this order until refresh.
  Future<void> _paintSaved() async {
    final String? server = _serverId;
    if (server == null) return;
    final int run = _run;
    final Object? json = await ref
        .read(jsonSnapshotStoreProvider)
        .read(_snapshotName, server);
    if (!ref.mounted || run != _run) return;
    // The server was quicker, or the list was already replaced.
    if (state.phase != HomeListPhase.loading || state.items.isNotEmpty) return;
    final List<BrowseItem>? items = homeSnapshotItems(json);
    if (items == null) {
      // Nothing saved: the loading look stays until the server answers.
      state = state.copyWith(savedChecked: true);
      return;
    }
    _shown.addAll(items.map(homeCardIdentity));
    _cached = true;
    state = HomeListState(
      phase: HomeListPhase.ready,
      items: items,
      kinds: <BrowseKind>[for (final BrowseItem i in items) i.kind],
      exhausted: true,
      savedPrefix: items.length,
    );
  }

  static const String _snapshotName = homeForYouSnapshotName;

  @override
  void firstPageShown({List<BrowseItem>? retainedRanking}) {
    if (retainedRanking == null) _shown.clear();
    _shown.addAll(state.items.map(homeCardIdentity));
    // Preserve newcomers from the first ranked page for the next append,
    // rather than losing them or changing any saved card's position.
    final Set<String> pendingKeys = <String>{..._shown};
    final List<BrowseItem> pending = <BrowseItem>[
      for (final BrowseItem i in retainedRanking ?? const <BrowseItem>[])
        if (pendingKeys.add(homeCardIdentity(i))) i,
    ];
    _pendingPage = pending.isEmpty ? null : pending;
    if (retainedRanking != null && pending.isNotEmpty) {
      state = state.copyWith(savedAppendPageSize: pending.length);
    }
    final String? server = _serverId;
    if (state.items.isNotEmpty && server != null) {
      // Save what was actually shown, only after the run guard accepted it.
      final JsonSnapshotStore snapshots = ref.read(jsonSnapshotStoreProvider);
      final Map<String, Object?> json = homeSnapshotJson(state.items);
      // Keep accepted writes in order without holding up the first paint.
      _snapshotWrite = _snapshotWrite
          .then((_) => snapshots.write(_snapshotName, server, json))
          .catchError((Object _) {});
    }
  }

  @override
  Future<Result<(List<BrowseItem>, int?, bool)>> read(
    int page, {
    required bool restart,
  }) async {
    if (restart) _pendingPage = null;
    final List<BrowseItem>? pending = _pendingPage;
    if (!restart && pending != null) {
      _pendingPage = null;
      return Ok<(List<BrowseItem>, int?, bool)>((pending, null, false));
    }
    final ForYouService? s = _service;
    final GalleryCoverPicker? picker = ref.read(galleryCoverPickerProvider);
    if (s == null) {
      return const Err<(List<BrowseItem>, int?, bool)>(CancelledFailure());
    }
    final Result<List<FeedItem>> r = await s.next(
      ForYouConsumer.home,
      pageSize: homePageSize,
      restart: restart,
    );
    final List<BrowseItem> cards = <BrowseItem>[
      for (final FeedItem i in r.valueOrNull ?? const <FeedItem>[])
        ?homeItemOf(i),
    ];
    // D97.1: the page is shown once its landscape-cover galleries have
    // their cover decided (batched, capped), so no card switches images.
    if (picker != null && r.valueOrNull != null) {
      await picker.settle(<GalleryCoverPick>[
        for (final BrowseItem c in cards) ?GalleryCoverPick.maybeOf(c),
      ]);
    }
    return r.map((List<FeedItem> items) => (cards, null, items.isEmpty));
  }
}

/// A scene and a gallery can have the same id; their identities differ.
String homeCardIdentity(BrowseItem item) => '${item.kind.segment}-${item.id}';

/// A For you card as a Home card.
BrowseItem? homeItemOf(FeedItem i) {
  if (i.scene != null) return BrowseItem.fromScene(i.scene!);
  if (i.gallery != null) return BrowseItem.fromGallery(i.gallery!);
  return null;
}

final NotifierProvider<HomeForYouList, HomeListState> homeForYouProvider =
    NotifierProvider<HomeForYouList, HomeListState>(HomeForYouList.new);

/// A saved front-page row's filter results, [homePageSize] per page. A
/// random-sorted row gets a new seed on refresh.
class HomeRowList extends HomeListNotifier {
  HomeRowList(this.spec);

  final HomeRowSpec spec;
  BrowseSource? _source;
  final math.Random _random = math.Random();

  /// Server pages are read again by number when scrolled back to.
  @override
  bool get canRevive => true;

  @override
  HomeListState build() {
    _source = ref.watch(browseSourceProvider);
    // R09: kept while its chip is shown; once hidden it waits among the
    // [homeKeptRowLists] most recently hidden lists, then goes.
    final KeepAliveLink link = ref.keepAlive();
    final HomeListRetention keep = ref.read(homeListRetentionProvider);
    ref.onCancel(() => keep.park(link));
    ref.onResume(() => keep.unpark(link));
    ref.onDispose(() => keep.unpark(link));
    if (_source == null) return HomeListState(query: spec.query);
    _start();
    return HomeListState(query: spec.query);
  }

  @override
  Future<Result<(List<BrowseItem>, int?, bool)>> read(
    int page, {
    required bool restart,
  }) async {
    final BrowseSource? src = _source;
    if (src == null) {
      return const Err<(List<BrowseItem>, int?, bool)>(CancelledFailure());
    }
    BrowseQuery q = state.query ?? spec.query;
    if (restart && page == 0 && state.phase != HomeListPhase.loading) {
      // A refresh: random rows draw a new order.
      if (q.sort.isRandom) {
        q = q.copyWith(sort: q.sort.reshuffled(_random.nextInt));
      }
      state = state.copyWith(query: q);
    }
    final Map<String, dynamic> filter = q.filter.toGraphQL().input;
    final Result<BrowsePage> r = await src.list(
      spec.kind,
      page: page + 1,
      perPage: homePageSize,
      sort: q.sort.sortKey,
      direction: q.sort.direction.wire,
      q: q.trimmedQ,
      filter: filter.isEmpty ? null : filter,
    );
    return r.map(
      (BrowsePage p) => (
        p.items,
        p.count,
        (page + 1) * homePageSize >= p.count || p.items.isEmpty,
      ),
    );
  }
}

/// Most row lists kept in memory while their chip is not shown (R09).
/// Switching back to one of them shows its cards at once; an older one is
/// read again from its first page. With R rows this bounds Home to the
/// shown list plus [homeKeptRowLists] hidden ones (each at most
/// [homeWindowItems] cards) instead of R lists for the session.
const int homeKeptRowLists = 2;

/// The hidden row lists still kept, least recently hidden first. Parking
/// one more closes the oldest one's keep-alive, which disposes it. O(1)
/// per chip switch (the list is at most [homeKeptRowLists] + 1 long).
class HomeListRetention {
  final List<KeepAliveLink> _idle = <KeepAliveLink>[];

  /// Hidden row lists kept now (tests, diagnostics).
  int get idle => _idle.length;

  void park(KeepAliveLink link) {
    _idle
      ..remove(link)
      ..add(link);
    while (_idle.length > homeKeptRowLists) {
      _idle.removeAt(0).close();
    }
  }

  void unpark(KeepAliveLink link) => _idle.remove(link);
}

final Provider<HomeListRetention> homeListRetentionProvider =
    Provider<HomeListRetention>((Ref ref) => HomeListRetention());

/// One list per row: alive while its chip is shown, then among the
/// [homeKeptRowLists] most recently hidden (R09).
final homeRowListProvider = NotifierProvider.autoDispose
    .family<HomeRowList, HomeListState, HomeRowSpec>(HomeRowList.new);
