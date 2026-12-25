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
import '../../browse/domain/sort.dart';
import '../../browse/state/card_favorites.dart';
import '../../browse/state/sort_memory.dart';
import '../../feed/domain/feed_items.dart';
import '../../foryou/engine/foryou_engine.dart';
import '../../gallery/data/gallery_cover_choice.dart';
import '../../gallery/data/gallery_cover_picker.dart' show GalleryCoverPicker;
import '../../foryou/state/foryou_service.dart';
import '../../foryou/state/foryou_settings.dart';
import 'home_random_seeds.dart';
import '../domain/home_foryou_sort.dart';
import '../domain/home_rows.dart';
import 'home_row_foryou.dart';
import 'home_controller.dart';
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
    this.shownForYou = false,
  });

  final HomeListPhase phase;

  /// The cards in [items] came from a For you read (a row sorted by For
  /// you): they have no server order to play on, even while the list's
  /// query already names another sort and the new read is on its way.
  final bool shownForYou;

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
    shownForYou: shownForYou,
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

  /// The saved page is on screen and the first real read has not been
  /// accepted yet (the Home prefetcher waits for it).
  bool get firstReadPending => _cached;

  /// A read of this list (first page, refresh, load more, head revival)
  /// is running now.
  bool get readInFlight => _busy;

  /// The first read took a page the Home prefetcher read earlier: it is not
  /// fresh list data, so it must not drop a newer local edit, and when it
  /// is old it is read again quietly.
  bool _servedCached = false;
  bool _servedStale = false;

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

  /// Whether the list may drop its oldest pages past [homeWindowItems]
  /// (a dropped position is read again by [reviveHead]). A list that
  /// cannot revive its head ends at the window instead, so it never shows
  /// blank dropped positions and its memory stays at [homeWindowItems].
  @protected
  bool get trimsHead => true;

  /// True only while a read continues the run of a failed first read, and
  /// only synchronously inside that call ([retry] or the reconnect's reload
  /// of a failed first read, pick or pull): a read that continues its run
  /// instead of starting a new draw. Read it at the top of `read`
  /// (before any await): a refresh landing later never sees it.
  @protected
  bool get continuingRun => _continueFirst;
  bool _continueFirst = false;

  /// Set by [_applyPick] right before its refresh; the refresh's first read
  /// takes it (synchronously) as `fromPick`.
  bool _pickRead = false;

  /// Set by a failed pick and kept through any later failed refresh (a pull,
  /// a settings edit, a reconnect recovery) until a read succeeds. The held
  /// failure may therefore have come from a later refresh, not the pick
  /// itself. That is correct: until the next successful read the cards on
  /// screen are from the old order, so the reconnect reloads to the top,
  /// like a successful pick.
  bool _failedFromPick = false;

  /// Reads an old prefetched first page again, keeping the place.
  @protected
  Future<void> quietReread() => refresh(keepPosition: true);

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
    final int run = _begin();
    final Future<void>? gate = firstReadGate;
    if (gate == null) {
      scheduleMicrotask(() => _first(run, refresh: false));
    } else {
      // The first read waits for what decides its query (a remembered
      // sort), so it is made once, in the right order.
      unawaited(
        gate.then((_) {
          if (ref.mounted && run == _run) _first(run, refresh: false);
        }),
      );
    }
  }

  /// A new run of the list, its first page not yet decided. Returns the run.
  int _begin() {
    final int run = ++_run;
    _page = 0;
    _busy = false;
    _cached = false;
    _refreshRead = false;
    _failedFromPick = false;
    // A reconnect noted for an earlier run is over with it.
    _reconnectPending = false;
    // CAP-2: a list that failed while the server was unreachable reads
    // again once a request reaches it.
    ref.listen<ConnectivityState>(connectivityProvider, (
      ConnectivityState? before,
      ConnectivityState now,
    ) {
      final bool back =
          now == ConnectivityState.online && before != ConnectivityState.online;
      if (back) _onReconnect();
    });
    return run;
  }

  /// Set when the connection came back while a read was running: that read
  /// ends, and the list then reloads once if it failed for lack of a server.
  bool _reconnectPending = false;

  /// The connection is back: a list that failed for lack of a server reads
  /// again. Never while a read is running (a second read on the same run
  /// would drop the first one's page); the running read settles it when it
  /// ends ([_reconnectPending]).
  void _onReconnect() {
    final Failure? more = state.moreFailure;
    final bool failedFirst =
        state.phase == HomeListPhase.error &&
        isConnectivityFailure(state.failure ?? const UnknownFailure(''));
    final bool failedMore =
        _cached && more != null && isConnectivityFailure(more);
    final bool failedRefresh =
        _refreshRead &&
        state.items.isNotEmpty &&
        more != null &&
        isConnectivityFailure(more);
    if (!failedFirst && !failedMore && !failedRefresh) {
      // Nothing failed yet, but a read in flight may still fail offline.
      if (_busy) _reconnectPending = true;
      return;
    }
    if (_busy) {
      _reconnectPending = true;
      return;
    }
    if (failedFirst) {
      unawaited(retry());
    } else if (failedMore) {
      // The saved page was kept for lack of a server: read it now.
      if (retainSavedOrder && !_refreshRead) {
        unawaited(_first(++_run, refresh: false));
      } else {
        unawaited(refresh(keepPosition: true));
      }
    } else {
      // A refresh that could not reach the server: the list reloads by
      // itself, quietly, instead of leaving a Retry block at the end of
      // a list that is otherwise fine (D57.7-8). The view keeps
      // its scroll position: a new generation alone sends it to the top
      // (D170), except while the sticky failed-pick flag is set (set by a
      // failed pick, kept through later failed refreshes until a read
      // succeeds): the cards are still from the old order, so the reload
      // goes to the top like a successful pick and a user Retry. It continues the row's For you
      // run (the flag is read synchronously by the first read).
      _continueFirst = true;
      final Future<Failure?> again = refresh(keepPosition: !_failedFromPick);
      _continueFirst = false;
      unawaited(again);
    }
  }

  /// A read ended (success, failure or cancel): takes the flag, which
  /// never outlives the read that saw the reconnect. True when it was set.
  bool _takeReconnectPending() {
    final bool pending = _reconnectPending;
    _reconnectPending = false;
    return pending;
  }

  /// A first read (or pick, or pull) ended in [failure] while a reconnect
  /// was skipped ([pending], from [_takeReconnectPending]): recovers once
  /// now. No online check: a tracked connectivity failure has just put the
  /// tracker offline (connectivity.dart recordFailure), and the edge seen
  /// during the read already proved the server reachable. The flag is
  /// taken, so this is one bounded retry. A failed next page or revive
  /// never comes here: it stays the user's Retry or a scroll (B17).
  void _settleReconnect(bool pending, Failure failure) {
    if (!pending) return;
    if (!isConnectivityFailure(failure)) return;
    scheduleMicrotask(() {
      if (ref.mounted) _onReconnect();
    });
  }

  /// When set while the list starts, the first read waits for it.
  @protected
  Future<void>? get firstReadGate => null;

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
    _servedCached = false;
    _servedStale = false;
    final bool fromPick = _pickRead;
    _pickRead = false;
    final Result<(List<BrowseItem>, int?, bool)> r = await read(
      0,
      restart: true,
    );
    if (!ref.mounted || run != _run) return null;
    _busy = false;
    final bool pending = _takeReconnectPending();
    switch (r) {
      case Ok<(List<BrowseItem>, int?, bool)>(value: final v):
        _refreshRead = false;
        _failedFromPick = false;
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
        // A prefetched page is not fresh: it never flips a newer edit back.
        if (!_servedCached) {
          ref.read(cardFavoritesProvider.notifier).forgetItems(v.$1);
        }
        state = HomeListState(
          phase: v.$1.isEmpty ? HomeListPhase.empty : HomeListPhase.ready,
          items: v.$1,
          kinds: <BrowseKind>[for (final BrowseItem i in v.$1) i.kind],
          total: v.$2,
          query: state.query,
          exhausted: v.$3 || v.$1.isEmpty,
          generation: refresh ? state.generation + 1 : state.generation,
          keepScroll: refresh && keepPosition,
          shownForYou: shownSortIsForYou,
        );
        firstPageShown();
        if (_servedStale) {
          // An old prefetched page is shown at once and read again quietly
          // (design rule 7).
          _servedStale = false;
          scheduleMicrotask(() {
            if (ref.mounted && run == _run) {
              unawaited(quietReread());
            }
          });
        }
        return null;
      case Err<(List<BrowseItem>, int?, bool)>(:final Failure failure):
        if (isCancelledRead(failure)) {
          // Dropped on purpose: what is shown stays, untouched.
          if (state.loadingMore) state = state.copyWith(loadingMore: false);
          return null;
        }
        _refreshRead = refresh;
        _failedFromPick = fromPick || (_failedFromPick && refresh);
        // Settled once the failure is on the state (below).
        scheduleMicrotask(() {
          if (ref.mounted && run == _run) _settleReconnect(pending, failure);
        });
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
    // The shown cards belong to another sort than the failed read: only a
    // refresh (Retry) may continue, never an append of the other order.
    if (retryAsRefresh && _refreshRead && state.moreFailure != null) return;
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
    _takeReconnectPending();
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
        bool atWindow = false;
        if (!trimsHead && items.length >= homeWindowItems) {
          items = items.sublist(0, homeWindowItems);
          atWindow = true;
        }
        // B2-4: keep at most [homeWindowItems]; drop the oldest pages.
        while (trimsHead && items.length > homeWindowItems) {
          final int drop = math.min(homePageSize, items.length);
          items = items.sublist(drop);
          head += drop;
        }
        final List<BrowseKind> kinds = <BrowseKind>[
          ...state.kinds,
          for (final BrowseItem i in added) i.kind,
        ];
        state = state.copyWith(
          items: items,
          head: head,
          kinds: atWindow ? kinds.sublist(0, head + items.length) : kinds,
          total: v.$2,
          loadingMore: false,
          exhausted: atWindow || v.$3 || v.$1.isEmpty,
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

  /// The first read that just landed was a For you read.
  @protected
  bool get shownSortIsForYou => false;

  /// Whether a Retry after a failed refresh that kept the shown cards runs
  /// the refresh again (replacing them) instead of appending a next page.
  @protected
  bool get retryAsRefresh => false;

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
    // A failed pick or pull is on screen: the cards belong to another
    // query than the one a revive would read. Only Retry may continue.
    if (retryAsRefresh && _refreshRead && state.moreFailure != null) return;
    final int run = _run;
    _busy = true;
    final int page = state.head ~/ homePageSize - 1;
    final Result<(List<BrowseItem>, int?, bool)> r = await read(
      page,
      restart: false,
    );
    if (!ref.mounted || run != _run) return;
    _busy = false;
    _takeReconnectPending();
    final List<BrowseItem>? got = r.valueOrNull?.$1;
    if (got == null) {
      // A failed revive leaves the list as it is; a scroll tries again.
      return;
    }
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
      // A Retry of a failed first read continues the row's For you run
      // (the flag is read synchronously by the first read).
      _continueFirst = true;
      final Future<Failure?> first = _first(run, refresh: false);
      _continueFirst = false;
      await first;
      return;
    }
    if (retryAsRefresh && _refreshRead && state.moreFailure != null) {
      // A second Retry (or one during a pull) must not start a second read
      // on the same run: it would drop a page of cards.
      if (_busy) return;
      // A failed pick continues the row's For you run: Retry never resets
      // the session (the flag is read synchronously by the first read).
      _continueFirst = true;
      final Future<Failure?> again = refresh();
      _continueFirst = false;
      // The footer shows its spinner while the read runs (a failure or a
      // cancel puts back what it needs).
      if (_busy) {
        state = state.copyWith(loadingMore: true, clearMoreFailure: true);
      }
      await again;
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
///
/// A row whose chip is picked "For you" ([forYouSortKey], owner
/// 2026-12-01) is ranked by the For you engine instead ([readHomeRowForYou]):
/// the list's query is then the row's own with that sort, no total, no
/// head revive, and it ends at its [homeWindowItems] window. The row's
/// stored sort stays its default; nothing is read for For you before the
/// pick.
class HomeRowList extends HomeListNotifier {
  HomeRowList(this.spec);

  final HomeRowSpec spec;
  BrowseSource? _source;
  final math.Random _random = math.Random();

  /// The chip is shown (false while the list waits among the parked ones).
  bool _visible = true;

  /// A For you settings edit arrived while parked: applied when shown.
  bool _staleSettings = false;

  /// A sort pick arrived while the list was parked: it applies on resume.
  bool _stalePick = false;

  /// The list is sorted by For you (its query says so).
  bool get _isForYou => state.query?.sort.key == forYouSortKey;

  /// Server pages are read again by number when scrolled back to; a For
  /// you list has no pages to read again.
  @override
  bool get canRevive => !_isForYou;

  @override
  bool get trimsHead => !_isForYou;

  @override
  bool get shownSortIsForYou => _isForYou;

  /// A failed pick (For you or back to a server sort) keeps the cards of
  /// the other order: Retry reloads the row, it never appends.
  @override
  bool get retryAsRefresh => true;

  @override
  HomeListState build() {
    _source = ref.watch(browseSourceProvider);
    // R09: kept while its chip is shown; once hidden it waits among the
    // [homeKeptRowLists] most recently hidden lists, then goes.
    final KeepAliveLink link = ref.keepAlive();
    final HomeListRetention keep = ref.read(homeListRetentionProvider);
    ref.onCancel(() {
      _visible = false;
      keep.park(link);
    });
    ref.onResume(() {
      _visible = true;
      keep.unpark(link);
      final bool pick = _stalePick;
      final bool settings = _staleSettings;
      _stalePick = false;
      _staleSettings = false;
      if (!pick && !settings) return;
      final String ck = spec.contentKey;
      // `state` cannot be read inside a lifecycle callback. One microtask
      // starts ONE read for a stale pick and stale settings together: the
      // pick's refresh already ranks with the new settings, and when the
      // pick changes nothing the settings refresh runs instead.
      Future<void>.microtask(() {
        if (!ref.mounted) return;
        if (pick) _applyPick(ref.read(sortMemoryProvider).homeChips[ck]);
        // The settings refresh runs whenever the row is For you now. A stale
        // settings edit is only recorded while the row is For you
        // (`_isForYou` is checked before `_staleSettings` is set), and a pick
        // that changes the order is a refresh of its own, so the two meet
        // only when the pick changed nothing on a UI-reachable row (the
        // settings refresh is then the one read). A pick away from For you
        // is skipped by `_isForYou`. The pick-and-settings overlap after a
        // rebuild while parked is not reachable from the UI.
        if (settings && _isForYou) unawaited(refresh());
      });
    });
    ref.onDispose(() => keep.unpark(link));
    // The chip's own picked sort (Home's Sort chip), remembered by the
    // chip's content: it replaces the row's stored sort for this list. A
    // pick made or read later reloads the list in place (the cards shown
    // stay until the new order arrives, D177).
    final String ck = spec.contentKey;
    ref.listen<SortSpec?>(
      sortMemoryProvider.select((SortMemoryState m) => m.homeChips[ck]),
      (SortSpec? before, SortSpec? now) {
        _applyPick(now);
      },
    );
    // A For you settings edit re-ranks a list sorted by For you, like the
    // For you chip (O-F22); a parked list waits until it is shown.
    ref.listen<ForYouSettingsChange>(forYouSettingsChangesProvider, (
      ForYouSettingsChange? before,
      ForYouSettingsChange next,
    ) {
      if (next.settings == null || next.revision == before?.revision) return;
      if (!_isForYou) return;
      if (!_visible) {
        _staleSettings = true;
        return;
      }
      unawaited(refresh());
    });
    // A row the editor removed does not read (its list is rebuilt, empty,
    // without a read); one that comes back starts from the sort memory.
    final bool present = ref.watch(homeControllerProvider.select(_rowPresent));
    // The sort memory is read from storage a moment after the app (or the
    // server) starts: the first read waits for it, so a chip with a pick
    // reads once, in its picked order, not twice.
    final SortMemoryState memory = ref.read(sortMemoryProvider);
    _gate = null;
    _gated = false;
    final SortSpec? firstPick = _usablePick(memory.homeChips[ck]);
    final int? kept = ref.read(homeRowSeedsProvider)[_seedKey];
    final BrowseQuery start = firstPick == null
        ? _ownQuery
        : _queryFor(firstPick, kept);
    // A picked Random keeps the seed it starts with.
    if (firstPick != null) _rememberSeed(start);
    if (_source == null || !present) return HomeListState(query: start);
    if (!memory.loaded) {
      _gated = true;
      _gate = ref.read(sortMemoryProvider.notifier).ready().then((
        SortMemoryState m,
      ) {
        if (!ref.mounted) return;
        final SortSpec? laterPick = _usablePick(m.homeChips[ck]);
        final int? newest = ref.read(homeRowSeedsProvider)[_seedKey];
        state = state.copyWith(
          query: laterPick == null ? _ownQuery : _queryFor(laterPick, newest),
        );
        if (laterPick != null) _rememberSeed(state.query!);
        _gated = false;
      });
    } else {
      final HomeListState? held = _heldStart(start);
      if (held != null) return held;
    }
    _start();
    return HomeListState(query: start);
  }

  /// The list up from its first frame, with the first page [homeRowProvider]
  /// already holds in [q]'s order: no loading look. As [_first] does with a
  /// prefetched page, a newer local edit is not flipped back and an old page
  /// is read again quietly. Null: nothing held (not read, still being read,
  /// failed, another order, another server's): read as before.
  HomeListState? _heldStart(BrowseQuery q) {
    if (q.sort.key == forYouSortKey || !ref.exists(homeRowProvider(spec))) {
      return null;
    }
    final AsyncValue<Result<BrowsePage>> held = ref.read(homeRowProvider(spec));
    final Result<BrowsePage>? r = held.isLoading ? null : held.value;
    if (r is! Ok<BrowsePage> ||
        ref.read(homeRowOrderProvider)[spec] != homeRowOrderOf(q)) {
      return null;
    }
    final BrowsePage p = r.value;
    final int run = _begin();
    _page = 1;
    final DateTime? at = ref.read(homeRowReadAtProvider)[spec];
    if (at != null && DateTime.now().difference(at) > homeRowQuietRereadAfter) {
      scheduleMicrotask(() {
        if (ref.mounted && run == _run) unawaited(quietReread());
      });
    }
    return HomeListState(
      phase: p.items.isEmpty ? HomeListPhase.empty : HomeListPhase.ready,
      items: p.items,
      kinds: <BrowseKind>[for (final BrowseItem i in p.items) i.kind],
      total: p.count,
      query: q,
      exhausted: homePageSize >= p.count || p.items.isEmpty,
    );
  }

  String get _seedKey => '${spec.index}|${spec.key}';

  /// The row's own query; a random sort takes the newest seed this list
  /// drew (kept across a dispose and rebuild), not the row's first one.
  BrowseQuery get _ownQuery {
    final int? seed = ref.read(homeRowSeedsProvider)[_seedKey];
    final SortSpec own = spec.query.sort;
    if (seed == null || !own.isRandom) return spec.query;
    return spec.query.copyWith(
      sort: SortSpec(own.key, own.direction, randomSeed: seed),
    );
  }

  /// Keeps the seed of [q] when it is random, for a rebuilt list.
  void _rememberSeed(BrowseQuery q) {
    final int? seed = q.sort.isRandom ? q.sort.randomSeed : null;
    if (seed != null) ref.read(homeRowSeedsProvider)[_seedKey] = seed;
  }

  /// [pick] when this row can take it. A remembered For you pick on a row
  /// that no longer allows it is ignored and dropped.
  SortSpec? _usablePick(SortSpec? pick) {
    if (pick == null || pick.key != forYouSortKey || allowsForYouSort(spec)) {
      return pick;
    }
    final String ck = spec.contentKey;
    Future<void>.microtask(() {
      if (ref.mounted) ref.read(sortMemoryProvider.notifier).forgetHomeChip(ck);
    });
    return null;
  }

  Future<void>? _gate;

  /// A sort pick or Reset is reloading: the read keeps the query's own
  /// random seed instead of drawing a new one.
  bool _keepSeed = false;

  /// The first read is waiting for the sort memory ([_applyPick] stands
  /// by: the first read itself uses the pick).
  bool _gated = false;

  @override
  Future<void>? get firstReadGate => _gate;

  /// Whether this row is still one of Home's rows (the same content at the
  /// same place). Not known (rows not read yet) counts as present.
  bool _rowPresent(HomeState h) =>
      h.phase != HomePhase.ready ||
      h.rows.any(
        (HomeRowSpec r) =>
            r.contentKey == spec.contentKey && r.index == spec.index,
      );

  /// The row's query under [pick] (null: the stored sort). A random sort
  /// keeps [seed] when one is given, else draws a new one. For you keeps
  /// the row's own filter and text with the For you sort key (never sent
  /// to the server).
  BrowseQuery _queryFor(SortSpec? pick, int? seed) {
    if (pick == null) return spec.query;
    if (pick.key == forYouSortKey) {
      return spec.query.copyWith(
        sort: const SortSpec(forYouSortKey, SortDirection.desc),
      );
    }
    final SortSpec sort = pick.isRandom
        ? SortSpec(
            pick.key,
            pick.direction,
            randomSeed: seed ?? _random.nextInt(SortSpec.randomSeedLimit),
          )
        : pick;
    return spec.query.copyWith(sort: sort);
  }

  /// [raw] is the new pick of this chip. The list reloads in place; a
  /// failed reload keeps the pick (query and memory) and the held cards:
  /// the failure shows at the end of the list, and a Retry or a reconnect
  /// reads the pick again from the top. A list kept offstage by the chip switcher is
  /// still [_visible] (its provider keeps listening), so an equal-content
  /// pick also warms it: intentional, the chip then shows its new order at
  /// once (the switcher exposes no onstage state).
  Future<void> _applyPick(SortSpec? raw) async {
    if (_gated) return;
    // A row the editor removed stays alive a while; it does not reload and
    // its forgotten pick is never put back.
    if (!_rowPresent(ref.read(homeControllerProvider))) return;
    if (!_visible) {
      // A parked list waits until it is shown (no read nobody can see).
      _stalePick = true;
      return;
    }
    final SortSpec? pick = _usablePick(raw);
    final SortSpec? now = state.query?.sort;
    final SortSpec wanted = pick ?? spec.query.sort;
    // For you has no direction: a flip of the stored record changes nothing.
    final bool sameDirection =
        wanted.key == forYouSortKey || now?.direction == wanted.direction;
    // Back to the row's own random order (Reset) means its own seed too.
    final bool sameSeed =
        pick != null ||
        !wanted.isRandom ||
        now?.randomSeed == wanted.randomSeed;
    if (now != null && now.key == wanted.key && sameDirection && sameSeed) {
      return;
    }
    state = state.copyWith(query: _queryFor(pick, null));
    _rememberSeed(state.query!);
    _pickRead = true;
    // [read] takes the flag before its first await, so only this reload
    // keeps the seed (a Reshuffle tapped meanwhile draws a new one).
    _keepSeed = true;
    final Future<Failure?> reload = refresh();
    _keepSeed = false;
    unawaited(reload);
  }

  /// Keeps this list's first page in [homeRowProvider], so the chip shows
  /// its cards at once after the list itself is given up.
  void _handOver(BrowseQuery q, BrowsePage page) {
    if (!ref.mounted || !_rowPresent(ref.read(homeControllerProvider))) return;
    // A newer pick or reshuffle is on its way: this page is not the chip's.
    if (homeRowOrderOf(state.query ?? spec.query) != homeRowOrderOf(q)) return;
    ref.read(homeRowHandedProvider)[spec] = (
      page: page,
      order: homeRowOrderOf(q),
      at: DateTime.now(),
    );
    ref.invalidate(homeRowProvider(spec));
    ref.read(homeRowProvider(spec));
  }

  @override
  Future<void> quietReread() {
    // The same order again: a random row is not reshuffled by a quiet read.
    _keepSeed = true;
    final Future<void> reload = super.quietReread();
    _keepSeed = false;
    return reload;
  }

  /// The row's first page from [homeRowProvider] when the provider holds it
  /// or is reading it in this list's order. Null: read it directly (nothing
  /// prefetched, a failed prefetch, another order).
  Future<Result<(List<BrowseItem>, int?, bool)>?> _prefetchedFirstPage() async {
    final BrowseQuery? q = state.query;
    if (q == null || !ref.exists(homeRowProvider(spec))) return null;
    if (ref.read(homeRowOrderProvider)[spec] != homeRowOrderOf(q)) return null;
    final int run = _run;
    // The user is waiting for this page now: the prefetch read behind it is
    // background traffic, so the wait counts as the user's own traffic
    // (the Feed index build keeps out of the way).
    final void Function()? release = ref.exists(serverSessionProvider)
        ? ref.read(serverSessionProvider).value?.foregroundTraffic.hold()
        : null;
    try {
      final Result<BrowsePage> r = await ref.read(homeRowProvider(spec).future);
      if (r case Ok<BrowsePage>(value: final BrowsePage p)) {
        // The flags belong to the run that asked: a newer run (a sort pick,
        // a refresh) that started meanwhile reads its own page.
        if (run == _run) {
          _servedCached = true;
          final DateTime? at = ref.read(homeRowReadAtProvider)[spec];
          _servedStale =
              at != null &&
              DateTime.now().difference(at) > homeRowQuietRereadAfter;
        }
        return Ok<(List<BrowseItem>, int?, bool)>((
          p.items,
          p.count,
          homePageSize >= p.count || p.items.isEmpty,
        ));
      }
    } on Object {
      // Fall through to a direct read.
    } finally {
      release?.call();
    }
    return null;
  }

  @override
  Future<Result<(List<BrowseItem>, int?, bool)>> read(
    int page, {
    required bool restart,
  }) async {
    if (_isForYou) {
      // Read at once (before any await): a Retry of a failed first read
      // continues the run; a start or a refresh draws anew.
      final bool continueRun = continuingRun;
      return readHomeRowForYou(
        ref.read(forYouServiceProvider),
        spec,
        restart: restart && !continueRun,
      );
    }
    final bool isRetry = continuingRun;
    final BrowseSource? src = _source;
    if (src == null) {
      return const Err<(List<BrowseItem>, int?, bool)>(CancelledFailure());
    }
    if (restart &&
        page == 0 &&
        state.phase == HomeListPhase.loading &&
        !isRetry) {
      // The chip's first read: a page the Home prefetcher already read, or
      // is reading now, is taken instead of reading again. A Retry reads
      // fresh.
      final Result<(List<BrowseItem>, int?, bool)>? early =
          await _prefetchedFirstPage();
      if (early != null) return early;
      // The list was given up while it waited: nothing left to read for.
      if (!ref.mounted) {
        return const Err<(List<BrowseItem>, int?, bool)>(CancelledFailure());
      }
    }
    BrowseQuery q = state.query ?? spec.query;
    if (restart && page == 0 && state.phase != HomeListPhase.loading) {
      // A refresh: random rows draw a new order. A Retry or a reconnect
      // ([isRetry]) reads the same one: nobody asked for another.
      if (q.sort.isRandom && !_keepSeed && !isRetry) {
        q = q.copyWith(sort: q.sort.reshuffled(_random.nextInt));
        _rememberSeed(q);
      }
      state = state.copyWith(query: q);
    }
    final Map<String, dynamic> filter = q.filter.toGraphQL().input;
    // A first page in flight keeps the list alive even if the user leaves:
    // the page is then kept, not read a second time.
    final KeepAliveLink? hold = page == 0 ? ref.keepAlive() : null;
    final Map<HomeRowSpec, int>? reading = page == 0
        ? ref.read(homeRowReadingProvider)
        : null;
    reading?.update(spec, (int n) => n + 1, ifAbsent: () => 1);
    final int run = _run;
    final Result<BrowsePage> r;
    try {
      r = await src.list(
        spec.kind,
        page: page + 1,
        perPage: homePageSize,
        sort: q.sort.sortKey,
        direction: q.sort.direction.wire,
        q: q.trimmedQ,
        filter: filter.isEmpty ? null : filter,
      );
      // Only a page of the current run and server is kept: the server may
      // have changed while it was read (the gallery cover wait included).
      if (page == 0 &&
          ref.mounted &&
          run == _run &&
          identical(ref.read(browseSourceProvider), src)) {
        if (r case Ok<BrowsePage>(:final BrowsePage value)) {
          _handOver(q, value);
        }
      }
    } finally {
      hold?.close();
      if (reading != null) {
        final int left = (reading[spec] ?? 1) - 1;
        if (left > 0) {
          reading[spec] = left;
        } else {
          reading.remove(spec);
        }
      }
    }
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
