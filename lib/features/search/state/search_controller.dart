/// Global search (P4.2, D82.11, D87): one text across every kind, each kind
/// read with the server's own `q`, plus the top result and its scenes read
/// by id (S1: a name search finds that person's scenes).
///
/// While typing, only a light lookup runs ([searchSuggestionDebounce], a
/// few names per suggestion kind: performers, tags, studios). The full
/// read runs only on [submit] (the keyboard's Search key, the "Search ..."
/// row, a recent search or a suggestion, D92 Q1 A); typing never starts
/// one. Each new key aborts the suggestion requests still in flight. A
/// query shorter than Settings > Search > minimum characters runs nothing.
///
/// After [submit] the results page is revealed once (D92 Q3 A): when the
/// reads that decide its shape have answered ([GlobalSearchState.settled])
/// or after [searchRevealAfter], whichever comes first.
///
/// Each full query reads a small first page ([searchGroupSize] items) per
/// kind in [searchFirstKinds] in parallel; Images and Markers load only
/// when their chip is opened ([searchDeferredKinds]; D88.8, review r1 #1).
/// When a performer, studio, tag or group name matches (exact, the name's
/// start, or the start of a later word — review r1 #4), two more reads
/// follow: that entity's scenes by id (≤ 8) and the Scenes chip's union
/// read, which replaces the text read and blanks it first, so the chip
/// never shows the text count next to the union's (≤ 8; [searchUnionFilter]
/// for the shape and its one-word/multi-word rules). Memory O(10 × 8)
/// items.
///
/// A newer query makes older answers stale (dropped by a generation
/// counter) and aborts their HTTP requests ([RequestAbortToken], D88.8).
/// Suggestions keep their own counter and their own abort token, so typing
/// tears down only suggestion reads, never a full search on its way.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../settings/prefs/app_preferences.dart';
import '../data/search_browse_source.dart';
import '../data/search_history.dart';
import '../domain/search_rank.dart';
import 'search_state.dart';

export '../domain/search_rank.dart' show searchQueryFor, searchSortFor;
export 'search_state.dart';

class GlobalSearchController extends Notifier<GlobalSearchState> {
  Timer? _suggestDebounce;
  Timer? _stall;
  Timer? _revealTimer;
  int _generation = 0;
  int _suggestGeneration = 0;

  /// The full search's in-flight reads; aborted when a newer search starts
  /// (D88.8).
  RequestAbortToken? _abort;

  /// One token per kind's read of the current search: a replacing read
  /// (the Scenes union over the text scan) tears down the read it
  /// supersedes instead of leaving a second full-table scan running.
  final Map<BrowseKind, RequestAbortToken> _kindAbort =
      <BrowseKind, RequestAbortToken>{};

  /// The suggestion reads in flight; aborted on every key (D92 Q1 A).
  RequestAbortToken? _suggestAbort;

  /// A submitted search is remembered once it found something (S8).
  bool _rememberPending = false;

  /// Per kind: which read may still apply. A replacing read (the Scenes
  /// union over the text read) bumps it, so the text read can never land
  /// under it (review r1 #4: one Scenes count, the union).
  final Map<BrowseKind, int> _readSeq = <BrowseKind, int>{};

  @override
  GlobalSearchState build() {
    ref.onDispose(() {
      _suggestDebounce?.cancel();
      _stall?.cancel();
      _revealTimer?.cancel();
      _abort?.abort();
      _suggestAbort?.abort();
    });
    return const GlobalSearchState();
  }

  int get _minChars => ref.read(searchPreferencesProvider).minChars;

  /// Aborts the full search's in-flight reads: their HTTP requests are torn
  /// down, so the server stops scanning for an answer nobody waits for
  /// (D88.8). Answers already on their way are dropped by the generation
  /// counters as well.
  void _abortInFlight() {
    _abort?.abort();
    _abort = RequestAbortToken();
    for (final RequestAbortToken t in _kindAbort.values) {
      t.abort();
    }
    _kindAbort.clear();
  }

  /// Aborts the suggestion reads in flight and returns the token for the
  /// next round.
  RequestAbortToken _newSuggestAbort() {
    _suggestAbort?.abort();
    return _suggestAbort = RequestAbortToken();
  }

  /// The field changed: light name suggestions after
  /// [searchSuggestionDebounce] of quiet, the older round's requests torn
  /// down at once. No full search (D92 Q1 A).
  void setText(String text) {
    if (text == state.text) return;
    final String q = text.trim();
    state = state.copyWith(text: text);
    _suggestDebounce?.cancel();
    _newSuggestAbort();
    if (q.length < _minChars) {
      _abortInFlight();
      _clearResults();
      return;
    }
    _suggestDebounce = Timer(searchSuggestionDebounce, () => _suggest(text));
  }

  /// Search now (keyboard search action, "Search …" row, a recent search);
  /// the text is remembered once it finds something (S8). [remember] is
  /// false when a restored page runs its search again.
  void submit(String text, {bool force = false, bool remember = true}) {
    _suggestDebounce?.cancel();
    _suggestGeneration++;
    _newSuggestAbort();
    if (state.text != text) {
      state = state.copyWith(
        text: text,
        suggestions: const <SearchSuggestion>[],
        suggestionsFor: '',
      );
    }
    _rememberPending = remember;
    _run(text, force: force);
    _settle();
  }

  /// Search the same words again (the stalled line's Retry, D87.6).
  void retryAll() => submit(state.text, force: true);

  /// Records the current results' text as a recent search (a result or a
  /// list opened from them).
  void remember() {
    if (state.active) {
      ref.read(searchHistoryProvider.notifier).add(state.query);
    }
  }

  /// A suggestion opened: [text] becomes a recent search (the user left
  /// for the item; back shows the suggestions again).
  void openedSuggestion(String text) {
    ref.read(searchHistoryProvider.notifier).add(text);
  }

  /// Picks a kind chip; null is "All". [topScenes] narrows to the top
  /// result's own scenes ("Scenes with X · All N", review r2 P2-2), still
  /// inside search. Narrowing results counts as using them: the search is
  /// remembered (S8).
  void setScope(BrowseKind? kind, {bool topScenes = false}) {
    if (kind == null) {
      state = state.copyWith(clearScope: true, scopeTop: false);
      return;
    }
    if (state.resultsForText && state.anyFound) remember();
    state = state.copyWith(
      scope: kind,
      scopeTop: topScenes && kind == BrowseKind.scene && state.top != null,
    );
    // D88.8: Images and Markers are not part of the full search; opening
    // their chip is what reads them (the chip shows no count before that).
    if (state.active && !state.groups.containsKey(kind)) {
      _read(kind, state.query, _generation);
    }
  }

  /// Reads [kind] again for the current query.
  void retry(BrowseKind kind) {
    if (!state.active) return;
    _read(kind, state.query, _generation);
  }

  void _clearResults() {
    _generation++;
    _suggestGeneration++;
    _stall?.cancel();
    _revealTimer?.cancel();
    _rememberPending = false;
    state = state.copyWith(
      query: '',
      groups: const <BrowseKind, Result<BrowsePage>?>{},
      suggestions: const <SearchSuggestion>[],
      suggestionsFor: '',
      clearTop: true,
      scopeTop: false,
      topDecided: false,
      stalled: false,
      closest: const <SearchSuggestion>[],
      revealed: false,
      topLate: false,
      latePending: const <BrowseKind>{},
    );
  }

  /// The light lookup: one small read per suggestion kind, ranked by name
  /// inside each kind; only the newest one's answer is kept.
  Future<void> _suggest(String text) async {
    final String q = text.trim();
    if (q != state.text.trim()) return;
    final int gen = ++_suggestGeneration;
    final RequestAbortToken cancel = _suggestAbort ?? _newSuggestAbort();
    final List<SearchSuggestion> list = await _lookup(q, cancel);
    if (!ref.mounted || gen != _suggestGeneration) return;
    if (state.text.trim() != q) return;
    state = state.copyWith(suggestions: list, suggestionsFor: q);
  }

  Future<List<SearchSuggestion>> _lookup(
    String q,
    RequestAbortToken? cancel,
  ) async {
    final BrowseSource? src = ref.read(searchBrowseSourceProvider);
    if (src == null) return const <SearchSuggestion>[];
    final List<List<SearchSuggestion>> lists = await Future.wait(
      <Future<List<SearchSuggestion>>>[
        for (final BrowseKind k in searchSuggestionKinds)
          _lookupKind(src, k, q, cancel),
      ],
    );
    return <SearchSuggestion>[
      for (final List<SearchSuggestion> l in lists) ...l,
    ].take(searchSuggestionLimit).toList(growable: false);
  }

  Future<List<SearchSuggestion>> _lookupKind(
    BrowseSource src,
    BrowseKind kind,
    String q,
    RequestAbortToken? cancel,
  ) async {
    final BrowseQuery bq = searchQueryFor(kind, q);
    final Result<BrowsePage> r = await _listPage(
      src,
      cancel,
      kind: kind,
      perPage: searchSuggestionSize,
      sort: bq.sort.sortKey,
      direction: bq.sort.direction.wire,
      q: q,
      withCount: false,
    );
    final BrowsePage? page = r.valueOrNull;
    if (page == null) return const <SearchSuggestion>[];
    final List<BrowseItem> ranked = searchRanked(page.items, q);
    return <SearchSuggestion>[
      for (final BrowseItem i in ranked)
        SearchSuggestion(
          item: i,
          query: bq,
          index: page.items.indexOf(i),
          total: page.count,
        ),
    ];
  }

  void _run(String text, {bool force = false}) {
    _suggestDebounce?.cancel();
    final String q = text.trim();
    if (q.length < _minChars) {
      _clearResults();
      return;
    }
    // The same text again (search pressed after the pause) keeps the
    // results that are there or on their way.
    if (!force && q == state.query && state.failed.isEmpty) return;
    final int gen = ++_generation;
    // A new search replaces the reads of the old one.
    _abortInFlight();
    state = state.copyWith(
      query: q,
      groups: <BrowseKind, Result<BrowsePage>?>{
        for (final BrowseKind k in searchFirstKinds) k: null,
      },
      suggestions: const <SearchSuggestion>[],
      suggestionsFor: '',
      clearTop: true,
      scopeTop: false,
      topDecided: false,
      stalled: false,
      closest: const <SearchSuggestion>[],
      revealed: false,
      topLate: false,
      latePending: const <BrowseKind>{},
    );
    _revealTimer?.cancel();
    _revealTimer = Timer(searchRevealAfter, () => _reveal(gen));
    _stall?.cancel();
    _stall = Timer(searchStallAfter, () {
      if (!ref.mounted || gen != _generation || state.anyFound) return;
      state = state.copyWith(stalled: true);
    });
    for (final BrowseKind k in searchFirstKinds) {
      _read(k, q, gen);
    }
  }

  /// Reads [kind]'s first page for [q]. [keep] leaves the current answer
  /// on screen until the new one arrives, and keeps it when that fails
  /// (the Scenes union read replacing the text read).
  Future<void> _read(
    BrowseKind kind,
    String q,
    int gen, {
    bool keep = false,
  }) async {
    final BrowseSource? src = ref.read(searchBrowseSourceProvider);
    if (src == null) return;
    final int seq = (_readSeq[kind] ?? 0) + 1;
    _readSeq[kind] = seq;
    final Result<BrowsePage>? previous = state.groups[kind];
    // Mark it loading even on a first read (a deferred kind opened from
    // its chip), so a second tap does not start another read; a replacing
    // read blanks the old answer too, so a chip never shows the count (or
    // "no results") of an answer that is on its way out (review r1 #4).
    if (!keep || previous != null) {
      state = state.copyWith(
        groups: <BrowseKind, Result<BrowsePage>?>{...state.groups, kind: null},
      );
    }
    final BrowseQuery bq = searchQueryFor(kind, q, top: state.top?.item);
    // The read this one replaces is torn down (F4).
    _kindAbort[kind]?.abort();
    final RequestAbortToken token = _kindAbort[kind] = RequestAbortToken();
    final Result<BrowsePage> r = await _list(src, bq, cancel: token);
    if (!ref.mounted || gen != _generation || _readSeq[kind] != seq) return;
    if (keep && r is Err<BrowsePage> && previous != null) {
      state = state.copyWith(
        groups: <BrowseKind, Result<BrowsePage>?>{
          ...state.groups,
          kind: previous,
        },
      );
      _settle();
      return;
    }
    state = state.copyWith(
      groups: <BrowseKind, Result<BrowsePage>?>{...state.groups, kind: r},
    );
    _settle();
  }

  /// One page of [bq]; through [AbortableBrowseSource] the read (and its
  /// count) carries the current [RequestAbortToken] and dies with it.
  Future<Result<BrowsePage>> _listPage(
    BrowseSource src,
    RequestAbortToken? cancel, {
    required BrowseKind kind,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    bool withCount = true,
  }) {
    // Suggestions show no total: no count request (at a million scenes a
    // count is a scan of up to seconds).
    if (!withCount && src is CountlessBrowseSource) {
      return src.listPage(
        kind,
        page: 1,
        perPage: perPage,
        sort: sort,
        direction: direction,
        q: q,
        filter: filter,
        cancel: cancel,
      );
    }
    if (cancel != null && src is AbortableBrowseSource) {
      return src.listAbortable(
        kind,
        page: 1,
        perPage: perPage,
        sort: sort,
        direction: direction,
        q: q,
        filter: filter,
        cancel: cancel,
      );
    }
    return src.list(
      kind,
      page: 1,
      perPage: perPage,
      sort: sort,
      direction: direction,
      q: q,
      filter: filter,
    );
  }

  Future<Result<BrowsePage>> _list(
    BrowseSource src,
    BrowseQuery bq, {
    RequestAbortToken? cancel,
  }) => _listPage(
    src,
    cancel ?? _abort,
    kind: bq.kind,
    perPage: searchGroupSize,
    sort: bq.sort.sortKey,
    direction: bq.sort.direction.wire,
    q: bq.trimmedQ,
    filter: bq.filterInput,
  );

  /// After each answer: decide the top result once every name kind
  /// answered, remember a submitted search that found something (S8), look
  /// up the closest names when nothing matched (S9).
  void _settle() {
    final GlobalSearchState s = state;
    if (!s.active) return;
    final int gen = _generation;
    if (!s.topDecided &&
        searchTopKinds.every((BrowseKind k) => s.groups[k] != null)) {
      final BrowseItem? pick = searchTopPick(<BrowseKind, List<BrowseItem>>{
        for (final BrowseKind k in searchTopKinds)
          k: s.pageOf(k)?.items ?? const <BrowseItem>[],
      }, s.query);
      state = s.copyWith(
        topDecided: true,
        top: pick == null ? null : SearchTop(item: pick),
      );
      if (pick != null) {
        unawaited(_readTop(pick, gen));
        unawaited(_read(BrowseKind.scene, s.query, gen, keep: true));
      }
    }
    if (!state.revealed && state.settled) _reveal(gen);
    if (state.anyFound) {
      if (state.stalled) state = state.copyWith(stalled: false);
      if (_rememberPending) {
        _rememberPending = false;
        remember();
      }
    } else if (!state.loading && state.topDecided) {
      _rememberPending = false;
      if (state.failed.isEmpty) unawaited(_findClosest(state.query, gen));
    }
  }

  /// The one reveal (D92 Q3 A). Called when the page is settled or when
  /// [searchRevealAfter] ran out; whatever has not answered by then fills
  /// its reserved place afterwards.
  void _reveal(int gen) {
    if (!ref.mounted || gen != _generation || state.revealed || !state.active) {
      return;
    }
    _revealTimer?.cancel();
    state = state.copyWith(
      revealed: true,
      topLate: !state.topDecided,
      latePending: <BrowseKind>{
        for (final BrowseKind k in searchFirstKinds)
          if (state.groups[k] == null) k,
        // A top result still to be decided replaces the text read.
        if (!state.topDecided) BrowseKind.scene,
      },
    );
  }

  Future<void> _readTop(BrowseItem item, int gen) async {
    final BrowseSource? src = ref.read(searchBrowseSourceProvider);
    if (src == null) return;
    final Result<BrowsePage> r = await _list(src, searchScenesWith(item));
    if (!ref.mounted || gen != _generation) return;
    if (state.top?.item.id != item.id) return;
    state = state.copyWith(
      top: SearchTop(item: item, scenes: r),
    );
  }

  /// S9: nothing matched; the names that match the first 3 letters.
  Future<void> _findClosest(String q, int gen) async {
    if (q.length <= 3) return;
    final List<SearchSuggestion> list = await _lookup(
      q.substring(0, 3),
      _abort,
    );
    if (!ref.mounted || gen != _generation) return;
    state = state.copyWith(closest: list);
  }
}

/// The search screen's state; reset when the screen closes.
final NotifierProvider<GlobalSearchController, GlobalSearchState>
searchControllerProvider =
    NotifierProvider.autoDispose<GlobalSearchController, GlobalSearchState>(
      GlobalSearchController.new,
    );
