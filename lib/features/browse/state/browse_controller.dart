import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_run.dart';
import '../../../app/session/session_providers.dart' show activeServerProvider;
import '../../../core/result.dart';
import '../../settings/prefs/app_preferences.dart';
import '../data/browse_play_list.dart';
import '../data/browse_source.dart';
import '../domain/criterion.dart';
import '../domain/object_filter.dart';
import '../domain/pagination.dart';
import '../domain/saved_filter.dart';
import '../domain/sort.dart';
import '../domain/windowed_pages.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import 'browse_list_state.dart';
import 'browse_query.dart';
import 'card_favorites.dart';
import 'criteria_catalog.dart';
import 'library_counts.dart';
import 'masonry_memory.dart';
import 'saved_filter_changes.dart';
import 'sort_memory.dart';

export 'browse_list_state.dart';
export 'browse_scroll_memory.dart';

part 'browse_controller_saved.dart';

/// Which Browse list a screen shows: the user's own list of a kind (one
/// per kind, kept for the session) or a list opened with a preset query
/// ("See all" from a detail page), which has its own state and never
/// touches the user's list.
@immutable
class BrowseListId {
  /// The user's list of [kind].
  const BrowseListId.user(this.kind) : presetJson = null, instance = null;

  /// A list that starts from [query]. [instance] tells apart two pages
  /// showing the same query (the route's page key).
  BrowseListId.preset(BrowseQuery query, {this.instance})
    : kind = query.kind,
      presetJson = jsonEncode(query.toJson());

  final BrowseKind kind;

  /// Canonical JSON of the preset query ([BrowseQuery.toJson]); null for
  /// the user's list.
  final String? presetJson;

  /// Page identity of a preset list.
  final String? instance;

  bool get isPreset => presetJson != null;

  /// The preset query, read back from [presetJson].
  BrowseQuery? get presetQuery {
    final String? raw = presetJson;
    if (raw == null) return null;
    try {
      return BrowseQuery.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  /// Stable short hash of the preset query (32-bit FNV-1a over its JSON,
  /// hex); null for the user's list. Used in restoration ids.
  String? get presetHash {
    final String? raw = presetJson;
    return raw == null ? null : browseStableHash(raw);
  }

  @override
  bool operator ==(Object other) =>
      other is BrowseListId &&
      other.kind == kind &&
      other.presetJson == presetJson &&
      other.instance == instance;

  @override
  int get hashCode => Object.hash(kind, presetJson, instance);

  @override
  String toString() => isPreset
      ? 'BrowseListId.preset(${kind.segment}, $presetHash, $instance)'
      : 'BrowseListId.user(${kind.segment})';
}

/// 32-bit FNV-1a hash of [text] as 8 hex digits. Unlike [String.hashCode]
/// it is the same on every run, so it can be stored.
String browseStableHash(String text) {
  int h = 0x811c9dc5;
  for (final int unit in utf8.encode(text)) {
    h ^= unit;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}

/// Owns one entity kind's Browse list: query, paging, refresh, saved
/// filters. One instance per kind, kept for the session so switching kinds
/// or destinations keeps each list (and its scroll offset) as it was. A new
/// server session rebuilds it: for the same server with its query, view and
/// loaded pages, for another server from scratch.
class BrowseController extends Notifier<BrowseListState>
    with _BrowseSavedFilters {
  BrowseController(this.kind, {this.presetQuery});

  /// Controller of a preset list ([BrowseListId.preset]).
  BrowseController.forList(BrowseListId id)
    : kind = id.kind,
      presetQuery = id.presetQuery;

  final BrowseKind kind;

  /// Query a preset list starts from (in place of the server's default
  /// filter); null for the user's list.
  final BrowseQuery? presetQuery;

  /// Every full load gets a new epoch; answers from an older epoch are
  /// dropped (typing fast, switching sort mid-request, ...).
  int _epoch = 0;
  PagedQuery? _paged;
  Timer? _searchTimer;
  final math.Random _rng = math.Random();

  /// Photo shapes of this listing's Images masonry (D114), kept with its
  /// pages so leaving and coming back never re-flows (review r1 P2-1).
  final MasonryMemory masonry = MasonryMemory();

  @override
  BrowseSource? get _source => ref.read(browseSourceProvider);

  /// What the list showed before a new session of the same server, until
  /// [start] loads it again.
  BrowseSnapshot? _carry;

  /// The server the current state belongs to ([ServerRun.count]).
  int? _run;

  /// Whether the state holds a query that was asked of the server.
  bool _queried = false;

  /// Pages the latest load asked for (kept while it has not landed).
  int _askedPages = 1;

  /// What the last [start] asked for.
  (String?, BrowsePreset?) _asked = (null, null);

  @override
  BrowseListState build() {
    ref.watch(browseSourceProvider);
    final int run = ref.read(serverRunProvider).count;
    if (_run != run) {
      _carry = null;
    } else if (_queried) {
      _carry = BrowseSnapshot(
        query: stateOrNull!.query,
        view: stateOrNull!.view,
        pages: stateOrNull!.phase == BrowsePhase.ready
            ? math.max(1, stateOrNull!.pagesLoaded)
            : _askedPages,
      );
    }
    _run = run;
    _queried = false;
    ref.onDispose(() {
      _epoch++;
      _searchTimer?.cancel();
    });
    _followSavedChanges();
    return BrowseListState(query: BrowseQuery(kind: kind));
  }

  int get _perPage {
    final int p = ref.read(browsingPreferencesProvider).pageSize;
    return p > 0 ? p : 24;
  }

  /// Starts the list once (server default, [savedFilterId], [preset],
  /// [presetQuery] or [restored] first). A repeat call re-targets on a new
  /// saved filter or preset, reshuffles a random list (D154), else no-ops.
  Future<void> start({
    BrowseSnapshot? restored,
    String? savedFilterId,
    BrowsePreset? preset,
  }) async {
    final BrowseSource? src = _source;
    if (src == null) return;
    // The same request again after a new session of this server: the list
    // as it was, not the route's starting point. Another request wins.
    bool carried = false;
    if (!state.started) {
      final BrowseSnapshot? carry = _carry;
      _carry = null;
      if (carry != null &&
          restored == null &&
          (savedFilterId == null || savedFilterId == _asked.$1) &&
          (preset == null || preset == _asked.$2)) {
        restored = carry;
        savedFilterId = null;
        preset = null;
        carried = true;
      }
    }
    if (!carried) _asked = (savedFilterId, preset);
    if (state.started) {
      final bool newSaved =
          savedFilterId != null && savedFilterId != state.query.savedFilterId;
      if (!newSaved && preset == null) {
        // D154: re-entering a random list reshuffles; Back never runs here.
        // Entry-only: never remembers (F1) — the Reshuffle button keeps
        // using reshuffle().
        if (state.query.sort.isRandom) return reshuffleOnEntry();
        return;
      }
    }
    final int epoch = ++_epoch;
    state = state.copyWith(
      phase: BrowsePhase.loading,
      clearPages: true,
      clearFailure: true,
      clearMoreFailure: true,
      clearCount: true,
      pagesLoaded: 0,
      view: restored?.view,
      generation: state.generation + 1,
    );

    BrowseQuery query = BrowseQuery(kind: kind);
    bool followMemory = false;
    if (restored != null) {
      query = restored.query;
      // Sort chosen before sort memory existed (D49 migration).
      if (query.savedFilterId == null) {
        unawaited(_memory.seedBrowse(kind, query.sort));
      }
    } else if (presetQuery != null && savedFilterId == null) {
      query = presetQuery!;
      followMemory = query.followsSortMemory;
    } else if (savedFilterId != null) {
      final Result<SavedFilter?> r = await src.savedFilter(savedFilterId);
      if (epoch != _epoch || !ref.mounted) return;
      final SavedFilter? saved = r.valueOrNull;
      if (saved != null && saved.entity == kind.entity) {
        query = BrowseQuery.fromSaved(kind, saved);
      } else if (r case Err<SavedFilter?>(:final Failure failure)) {
        state = state.copyWith(phase: BrowsePhase.error, failure: failure);
        return;
      }
    } else {
      final Result<SavedFilter?> r = await src.defaultFilter(kind);
      if (epoch != _epoch || !ref.mounted) return;
      // A failed default-filter read is not fatal: the plain list follows.
      final SavedFilter? def = r.valueOrNull;
      if (def != null && def.entity == kind.entity) {
        query = BrowseQuery.fromSaved(kind, def, asSavedFilter: false);
      }
      followMemory = true;
    }
    if (followMemory) {
      // D49: the kind's last sort replaces the one the list starts from.
      final SortSpec? last = (await _memory.ready()).browse[kind];
      if (epoch != _epoch || !ref.mounted) return;
      if (last != null) query = query.copyWith(sort: last);
    }
    if (preset != null) query = _withPreset(query, preset);
    // D154: entry draws a fresh random seed, never a stored one. D186: a
    // new preset list ("See all" from a shelf) keeps its explicit seed, so
    // the list continues the shelf's order; re-entry still reshuffles.
    final bool keepPresetSeed =
        carried ||
        (restored == null && presetQuery != null && savedFilterId == null);
    if (!keepPresetSeed) {
      query = query.copyWith(sort: query.sort.freshForEntry());
    }
    await _reload(
      query,
      pages: restored == null ? 1 : math.max(1, restored.pages),
    );
  }

  BrowseQuery _withPreset(BrowseQuery q, BrowsePreset preset) {
    switch (preset) {
      case BrowsePreset.recent:
        return q.copyWith(
          sort: const SortSpec('created_at', SortDirection.desc),
        );
      case BrowsePreset.top:
        if (SortCatalog.lookup(kind.entity, 'rating') == null) return q;
        return q.copyWith(sort: const SortSpec('rating', SortDirection.desc));
      case BrowsePreset.favorites:
        final Criterion? fav = favoriteCriterion(kind);
        return fav == null
            ? q
            : q.copyWith(filter: q.filter.withCriterion(fav));
    }
  }

  /// Loads page 1 of [query]. [pages] (a restore) makes that many pages
  /// known at once: their positions are placeholders and each page is
  /// fetched when it comes into view. With [keepItems] the current items
  /// stay on screen until the answer arrives (pull to refresh).
  ///
  /// [holdForOrder] (a sort or direction change) holds the same way, then
  /// swaps in the new order and sends the scroll back to the top. A failed
  /// reload quietly puts back the query and paging that match the cards
  /// still shown: no new failure UI (D150).
  Future<void> _reload(
    BrowseQuery query, {
    int pages = 1,
    bool keepItems = false,
    bool holdForOrder = false,
  }) async {
    final BrowseSource? src = _source;
    if (src == null) return;
    final int epoch = ++_epoch;
    _queried = true;
    _askedPages = pages;
    _fetching.clear();
    _failedPages.clear();
    _viewPage = 1;
    final int perPage = _perPage;
    final PagedQuery paged = PagedQuery.start(
      sort: query.sort,
      nextSeed: _rng.nextInt,
      perPage: perPage,
      q: query.trimmedQ,
    );
    final PagedQuery? previousPaged = _paged;
    _paged = paged;
    final BrowseQuery resolved = query.copyWith(sort: paged.sort);
    final bool keep = (keepItems || holdForOrder) && !state.isEmpty;
    // Held while a sort change's cards are still the old order (N1).
    _orderHeld = keep && holdForOrder;
    // What the cards on screen belong to (kept across rapid reloads).
    final PagedQuery? shownPaged = keep ? (_shownPaged ?? previousPaged) : null;
    final BrowseQuery? shownQuery = keep ? (_shownQuery ?? state.query) : null;
    state = state.copyWith(
      query: resolved,
      perPage: perPage,
      phase: keep ? BrowsePhase.ready : BrowsePhase.loading,
      refreshing: keep,
      clearPages: !keep,
      pagesLoaded: keep ? null : 0,
      clearCount: !keep,
      clearFailure: true,
      clearMoreFailure: true,
      loadingMore: false,
      generation: keep ? null : state.generation + 1,
    );

    final Result<BrowsePage> r = await _fetch(src, paged, 1, resolved.filter);
    if (epoch != _epoch || !ref.mounted) return;
    switch (r) {
      case Ok<BrowsePage>(:final BrowsePage value):
        final WindowedPages<BrowseItem> store = WindowedPages<BrowseItem>(
          perPage: perPage,
          idOf: (BrowseItem i) => i.id,
        )..put(1, value.items, count: value.count);
        masonry.reset();
        _shownPaged = paged;
        _shownQuery = resolved;
        if (pages > 1) {
          store.extendTo(math.min(pages, paged.pageCount(value.count)));
        }
        // dd-r3 N13: fresh list data wins over a favorite stored earlier.
        ref.read(cardFavoritesProvider.notifier).forgetItems(value.items);
        state = state.copyWith(
          pages: store,
          count: value.count,
          totals: value.totals,
          pagesLoaded: store.pagesKnown,
          phase: BrowsePhase.ready,
          refreshing: false,
          clearFailure: true,
          // A new order starts at the top; a refresh keeps its place.
          generation: keep && holdForOrder ? state.generation + 1 : null,
          orderSwaps: keep && holdForOrder ? state.orderSwaps + 1 : null,
        );
        _memHeld = false;
        _orderHeld = false;
      case Err<BrowsePage>(:final Failure failure):
        if (keep && holdForOrder && shownQuery != null) {
          _paged = shownPaged;
          _restoreMemory();
          _orderHeld = false;
          // A filter saved or renamed meanwhile stays on the chip.
          final BrowseQuery now = state.query;
          state = state.copyWith(
            query: shownQuery.copyWith(
              clearSaved: now.savedFilterId == null,
              savedFilterId: now.savedFilterId,
              savedFilterName: now.savedFilterName,
            ),
            phase: BrowsePhase.ready,
            refreshing: false,
          );
          return;
        }
        state = state.copyWith(
          phase: keep ? BrowsePhase.ready : BrowsePhase.error,
          refreshing: false,
          failure: failure,
        );
    }
  }

  Future<Result<BrowsePage>> _fetch(
    BrowseSource src,
    PagedQuery paged,
    int page,
    ObjectFilter filter,
  ) {
    final Map<String, dynamic> find = paged.findFilterFor(page);
    return src.list(
      kind,
      page: page,
      perPage: paged.perPage,
      sort: find['sort'] as String?,
      direction: find['direction'] as String?,
      q: find['q'] as String?,
      filter: _filterInput(filter),
    );
  }

  /// The query of the cards on screen: the old one while a new order or a
  /// pull to refresh is still on its way, else [BrowseListState.query].
  BrowseQuery get shownQuery => _shownQuery ?? state.query;

  /// This scene list as the player queue's list ("Play all", D27.1): the
  /// filter, sort (random keeps its seed) and text search of the cards on
  /// screen. Null for other kinds and before the first page arrived.
  BrowsePlayListSource? playListSource() {
    final BrowseSource? src = _source;
    final PagedQuery? paged = _shownPaged ?? _paged;
    final int? count = state.count;
    if (kind != BrowseKind.scene ||
        src == null ||
        paged == null ||
        count == null ||
        count <= 0) {
      return null;
    }
    return BrowsePlayListSource(
      source: src,
      paged: paged,
      filter: _filterInput(shownQuery.filter),
      total: count,
    );
  }

  /// [filter] AND the list's fixed base criteria ([BrowseQuery.baseFilter],
  /// the same for every query of this list).
  Map<String, dynamic>? _filterInput(ObjectFilter filter) =>
      (presetQuery ?? state.query).combinedFilterInput(filter);

  /// Query and paging the cards on screen were loaded with; differs from
  /// [state.query] only while a held reload is in flight.
  BrowseQuery? _shownQuery;
  PagedQuery? _shownPaged;

  /// True from the start of a held reload until it lands or fails quietly:
  /// the cards are the old order while state.query is the new one.
  bool _orderHeld = false;

  /// Pages being fetched for placeholders (not "load more").
  final Set<int> _fetching = <int>{};

  /// Placeholder pages whose fetch failed; not retried on every rebuild,
  /// only by [retry].
  final Set<int> _failedPages = <int>{};

  /// Page the list is showing (last item built); pages farthest from it
  /// leave memory first.
  int _viewPage = 1;

  /// Stores a fetched page and drops pages far from the viewport.
  void _stored(WindowedPages<BrowseItem> store, int page, BrowsePage value) {
    // dd-r3 N13: a page read from the server makes its items' stored
    // favorites stale; the fresh list value wins.
    ref.read(cardFavoritesProvider.notifier).forgetItems(value.items);
    store
      ..put(page, value.items, count: value.count)
      ..trim(_viewPage);
  }

  /// Next page (infinite scroll). No-op while loading or at the end.
  Future<void> loadMore() async {
    final BrowseSource? src = _source;
    final PagedQuery? paged = _paged;
    final WindowedPages<BrowseItem>? store = state.pages;
    if (src == null || paged == null || store == null) return;
    if (state.phase != BrowsePhase.ready ||
        state.loadingMore ||
        state.refreshing ||
        !state.hasMore) {
      return;
    }
    final int epoch = _epoch;
    final int page = store.pagesKnown + 1;
    state = state.copyWith(loadingMore: true, clearMoreFailure: true);
    final Result<BrowsePage> r = await _fetch(
      src,
      paged,
      page,
      state.query.filter,
    );
    if (epoch != _epoch || !ref.mounted) return;
    switch (r) {
      case Ok<BrowsePage>(:final BrowsePage value):
        _stored(store, page, value);
        state = state.copyWith(
          pages: store,
          count: value.count,
          totals: value.totals,
          pagesLoaded: store.pagesKnown,
          loadingMore: false,
        );
      case Err<BrowsePage>(:final Failure failure):
        state = state.copyWith(loadingMore: false, moreFailure: failure);
    }
  }

  /// Called by the list for each position it builds: remembers where the
  /// viewport is and fetches the page behind a placeholder. Never changes
  /// the state synchronously (safe during build).
  void noteVisible(int index) {
    final WindowedPages<BrowseItem>? store = state.pages;
    if (store == null || index < 0 || index >= store.length) return;
    // A held reload: the new order is not in yet, so the shown pages must
    // not be filled from it.
    if (state.refreshing) return;
    final int page = store.pageOfIndex(index);
    _viewPage = page;
    if (!store.isResident(page) &&
        !_fetching.contains(page) &&
        !_failedPages.contains(page)) {
      _fetching.add(page);
      scheduleMicrotask(() => ensurePage(page));
    }
  }

  /// Fetches [page] when it is known but not in memory (evicted, restored
  /// or jumped over). Returns whether it is in memory afterwards.
  Future<bool> ensurePage(int page) async {
    final BrowseSource? src = _source;
    final PagedQuery? paged = _paged;
    final WindowedPages<BrowseItem>? store = state.pages;
    if (src == null || paged == null || store == null) return false;
    if (store.isResident(page)) {
      _fetching.remove(page);
      return true;
    }
    if (state.refreshing) return false;
    final int epoch = _epoch;
    _fetching.add(page);
    final Result<BrowsePage> r = await _fetch(
      src,
      paged,
      page,
      state.query.filter,
    );
    if (epoch != _epoch || !ref.mounted) return false;
    _fetching.remove(page);
    switch (r) {
      case Ok<BrowsePage>(:final BrowsePage value):
        _failedPages.remove(page);
        _stored(store, page, value);
        state = state.copyWith(
          pages: store,
          count: value.count,
          totals: value.totals,
          pagesLoaded: store.pagesKnown,
        );
        return true;
      case Err<BrowsePage>(:final Failure failure):
        _failedPages.add(page);
        state = state.copyWith(moreFailure: failure);
        return false;
    }
  }

  /// Makes [page] (1-based) known and in memory; returns the index of its
  /// first item, or null when it could not be loaded. Pages between the
  /// loaded ones and [page] become placeholders, so a jump costs one
  /// request however far it goes.
  Future<int?> loadThroughPage(int page) async {
    final WindowedPages<BrowseItem>? store = state.pages;
    if (store == null) return null;
    final int target = page.clamp(1, _pageCount);
    if (target > store.pagesKnown) {
      store.extendTo(target);
      state = state.copyWith(pages: store, pagesLoaded: store.pagesKnown);
    }
    _viewPage = target;
    final bool ok = await ensurePage(target);
    if (!ok || !ref.mounted || state.pages != store) return null;
    final int index = store.startOf(target);
    return index < store.length ? index : null;
  }

  int get _pageCount {
    final int c = state.count ?? 0;
    return c <= 0 ? 1 : (c + state.perPage - 1) ~/ state.perPage;
  }

  /// Pull to refresh: counts are re-read and the first page reloaded
  /// without blanking what is shown.
  ///
  /// With [newOrder] (the pull gesture) a random sort draws a new seed and
  /// the new order is held like a sort pick; retries and edits keep it.
  Future<void> refresh({bool newOrder = false}) async {
    _source?.invalidateCounts();
    final bool reseed = newOrder && state.query.sort.isRandom;
    // During a held reload (D177) the cards are the old order while
    // state.query is already the new one: the refresh carries the hold.
    await _reload(
      reseed
          ? state.query.copyWith(sort: state.query.sort.freshForEntry())
          : state.query,
      keepItems: true,
      holdForOrder: _orderHeld || reseed,
    );
  }

  /// Retries whatever failed last.
  Future<void> retry() {
    if (state.phase == BrowsePhase.error || state.phase == BrowsePhase.idle) {
      if (!state.started) return start();
      return _reload(state.query);
    }
    if (state.failure != null) return refresh();
    if (state.moreFailure != null) {
      // Placeholder pages that failed are fetched again when seen.
      _failedPages.clear();
      state = state.copyWith(clearMoreFailure: true);
      return loadMore();
    }
    return refresh();
  }

  /// Text search, debounced; an empty string clears it.
  void setSearch(String q, {bool immediate = false}) {
    _searchTimer?.cancel();
    if (q == state.query.q) return;
    void go() => _reload(state.query.copyWith(q: q));
    if (immediate) {
      go();
    } else {
      _searchTimer = Timer(browseSearchDebounce, go);
    }
  }

  /// Picks a sort key from the menu (default direction; random gets a seed).
  Future<void> setSortKey(String key) =>
      _sorted(SortCatalog.select(kind.entity, key));

  Future<void> setDirection(SortDirection direction) {
    final SortSpec s = state.query.sort;
    if (s.direction == direction) return Future<void>.value();
    return _sorted(SortSpec(s.key, direction));
  }

  bool get _writesBrowseMemory =>
      presetQuery == null || presetQuery!.followsSortMemory;

  SortMemoryController get _memory => ref.read(sortMemoryProvider.notifier);

  /// A sort the user picked: shown and remembered for this kind (D49).
  Future<void> _sorted(SortSpec sort) {
    // A preset list with a sort of its own (a held Home chip) keeps its sort
    // on the page: it never writes the kind's Browse memory. An entity
    // page's "See all" follows the kind's sort, so its pick is the kind's
    // choice too (D49.2).
    if (_writesBrowseMemory) {
      _holdMemory();
      _memory.rememberBrowse(kind, sort);
    }
    return _reload(state.query.copyWith(sort: sort), holdForOrder: true);
  }

  /// The remembered sort before a held pick; a quiet failure puts it back.
  bool _memHeld = false;
  SortSpec? _memBefore;

  void _holdMemory() {
    if (_memHeld) return;
    _memHeld = true;
    _memBefore = ref.read(sortMemoryProvider).browse[kind];
  }

  void _restoreMemory() {
    if (!_memHeld) return;
    _memHeld = false;
    final SortSpec? before = _memBefore;
    _memBefore = null;
    if (before == null) {
      _memory.forgetBrowse(kind);
    } else {
      _memory.rememberBrowse(kind, before);
    }
  }

  /// "Reset to default" (D49): forgets this kind's sort and lists the sort
  /// it starts from without one (server default or preset list's own sort).
  Future<void> resetSort() async {
    if (_writesBrowseMemory) {
      _holdMemory();
      _memory.forgetBrowse(kind);
    }
    SortSpec sort = presetQuery?.sort ?? SortCatalog.defaults[kind.entity]!;
    final BrowseSource? src = _source;
    final int epoch = _epoch;
    if (presetQuery == null && src != null) {
      final SavedFilter? def = (await src.defaultFilter(kind)).valueOrNull;
      // A newer reload (another sort pick meanwhile) wins.
      if (!ref.mounted || epoch != _epoch) return;
      if (def != null && def.entity == kind.entity) {
        sort = BrowseQuery.fromSaved(kind, def).sort;
      }
    }
    await _reload(
      state.query.copyWith(sort: sort.freshForEntry()),
      holdForOrder: true,
    );
  }

  Future<void> toggleDirection() =>
      setDirection(state.query.sort.direction.flipped);

  /// Fresh entry order without remembering a sort the user did not pick.
  Future<void> reshuffleOnEntry() => _reload(
    state.query.copyWith(sort: state.query.sort.freshForEntry()),
    holdForOrder: true,
  );

  /// New random order (same listing otherwise).
  Future<void> reshuffle() {
    final SortSpec s = state.query.sort;
    return _sorted(
      s.isRandom
          ? SortSpec('random', s.direction)
          : SortCatalog.select(kind.entity, 'random'),
    );
  }

  /// Replaces the criteria (filter sheet Apply, sidebar edits, chips).
  Future<void> setFilter(ObjectFilter filter) =>
      _reload(state.query.copyWith(filter: filter));

  Future<void> removeCriterion(String id) =>
      setFilter(state.query.filter.without(id));

  /// Clears text, criteria and the saved filter; the sort stays.
  Future<void> clearAll() {
    _searchTimer?.cancel();
    return _reload(state.query.cleared());
  }

  /// Clears the criteria and the saved filter but keeps the search text and
  /// the fixed base (search's kind lists: the text is in the field).
  Future<void> clearCriteria() {
    _searchTimer?.cancel();
    return _reload(
      state.query.copyWith(
        filter: ObjectFilter(state.query.filter.entity),
        clearSaved: true,
      ),
    );
  }

  Future<void> applySaved(SavedFilter saved) {
    final BrowseQuery fromSaved = BrowseQuery.fromSaved(kind, saved);
    // A seed stored in the saved filter is never replayed (D154).
    final BrowseQuery q = fromSaved.copyWith(
      sort: fromSaved.sort.freshForEntry(),
    );
    final ObjectFilter? base = state.query.baseFilter;
    return _reload(
      base == null
          ? q
          : BrowseQuery(
              kind: kind,
              q: q.q,
              filter: q.filter,
              sort: q.sort,
              savedFilterId: q.savedFilterId,
              savedFilterName: q.savedFilterName,
              baseFilter: base,
            ),
    );
  }

  /// Removes the saved-filter chip: its criteria and text go with it.
  Future<void> clearSaved() => clearAll();

  /// Grid, list or (kinds with one) wall; a wall for another kind is
  /// ignored.
  void setView(BrowseViewMode mode) {
    if (mode == BrowseViewMode.wall && !kind.hasWall) return;
    state = state.copyWith(view: mode);
  }
}

/// One [BrowseController] per kind, alive for the session (the user's
/// lists).
final browseControllerProvider =
    NotifierProvider.family<BrowseController, BrowseListState, BrowseKind>(
      BrowseController.new,
    );

/// Controllers of preset lists ("See all"): one per page, disposed with it.
final browsePresetControllerProvider = NotifierProvider.autoDispose
    .family<BrowseController, BrowseListState, BrowseListId>(
      BrowseController.forList,
    );

/// The controller behind [list]: the user's list of its kind, or the
/// page's own preset list.
NotifierProvider<BrowseController, BrowseListState> browseListProvider(
  BrowseListId list,
) => list.isPreset
    ? browsePresetControllerProvider(list)
    : browseControllerProvider(list.kind);

/// Saved filters of one kind (or all kinds when null), re-read after a
/// save or delete.
final browseSavedFiltersProvider =
    FutureProvider.family<Result<List<SavedFilter>>, BrowseKind?>((
      Ref ref,
      BrowseKind? kind,
    ) async {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const Ok<List<SavedFilter>>(<SavedFilter>[]);
      return src.savedFilters(kind: kind);
    });

/// Unfiltered total per kind (hub tiles, "N of M" in the toolbar).
final browseTotalProvider = FutureProvider.family<Result<int>, BrowseKind>((
  Ref ref,
  BrowseKind kind,
) async {
  final BrowseSource? src = ref.watch(browseSourceProvider);
  // No source: no number (never a false 0 in the library book).
  if (src == null) return const Ok<int>(0);
  final Result<int> r = await src.count(kind);
  if (r case Ok<int>(:final int value) when ref.mounted) {
    ref.read(libraryCountsProvider.notifier).record(
      librarySourceServer(src),
      <String, num>{libraryKindKey(kind): value},
    );
  }
  return r;
});
