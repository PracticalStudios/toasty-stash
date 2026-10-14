part of 'foryou_service.dart';

// Session inputs: what a session start reads (index, saved state, history,
// favorites, aggregates) and the R81 re-state.

/// Everything a session start reads.
class _Inputs {
  const _Inputs({
    required this.state,
    required this.store,
    required this.profile,
    required this.precomputed,
    required this.dbState,
    required this.history,
    required this.hidden,
    this.partial,
    this.never,
    this.favorites = ForYouFavorites.none,
    this.rows = const <ProfileRow>[],
    this.aggregate = const FeedPrecomputedAggregate(),
    this.aggregatesPending = false,
    this.saved,
  });

  final FeedAlgorithmState state;

  /// Non-null when the Feed index is built.
  final FeedIndexStore? store;

  /// A partial index (a build is filling it, D58.3); mixed in by share.
  final FeedIndexStore? partial;
  final AffinityProfile profile;
  final SessionPrecomputed precomputed;

  /// Null without the index (estimated from each page's candidates).
  final DbState? dbState;
  final Map<String, ForYouPlay> history;
  final Set<String> hidden;

  /// Never show (D76.3): candidates with a listed performer, studio or
  /// tag are dropped before ranking.
  final NeverShowList? never;

  /// Favorite performers / studios / tags (the Favorites slider).
  final ForYouFavorites favorites;

  /// The profile rows and play-rate aggregate the session started from
  /// (R81: a settings or state re-rank starts again from them).
  final List<ProfileRow> rows;
  final FeedPrecomputedAggregate aggregate;

  /// A large finished index with no stored aggregates yet (R81): ranked
  /// with neutral numbers; the next page checks whether the background
  /// writer has stored them and swaps them in.
  final bool aggregatesPending;

  /// The index the saved state was read from (built or not; null without
  /// one): a re-rank reads the state again from it.
  final FeedIndexStore? saved;
}

extension _ForYouServiceInputs on EngineForYouService {
  Future<_Inputs> _load() async {
    // R81 (F5): the server reads start at once, alongside the index reads.
    final Future<Map<String, ForYouPlay>> historyRead = _history()..ignore();
    final Future<ForYouFavorites> favoritesRead = _favorites()..ignore();
    FeedIndexStore? s;
    try {
      s = await store();
    } catch (_) {
      s = null;
    }
    FeedAlgorithmState state = FeedAlgorithmState.initial;
    bool indexed = false;
    bool hasRows = false;
    if (s != null) {
      try {
        state = decodeState(await s.loadState());
        hasRows = !(await s.counts()).isEmpty;
        // D58.3: finished (cursor written); rows alone are a partial one.
        indexed = hasRows && await s.isComplete();
      } catch (_) {
        indexed = false;
        hasRows = false;
      }
    }
    final Map<String, ForYouPlay> history = await historyRead;
    final int now = clock.nowMs();
    List<ProfileRow> rows = <ProfileRow>[
      for (final ForYouPlay h in history.values) h.profileRow,
    ];
    FeedPrecomputedAggregate pre = const FeedPrecomputedAggregate();
    DbState? db;
    bool pending = false;
    if (indexed) {
      try {
        final List<ProfileRow> r = await s!.profileRows();
        // R81 (F2): the last stored aggregates (two meta reads at any
        // library size); the background writer keeps them current.
        pre = await s.precomputed();
        db = await s.coverage(
          DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
        );
        pending = !await s.aggregatesStored();
        rows = r;
      } catch (_) {
        // Unreadable now (busy): rank like before the index.
        indexed = false;
        pre = const FeedPrecomputedAggregate();
        db = null;
        pending = false;
      }
    }
    _inputsIndexed = indexed;
    return _inputsOf(
      saved: s,
      state: state,
      store: indexed ? s : null,
      partial: !indexed && hasRows ? s : null,
      rows: rows,
      aggregate: pre,
      dbState: db,
      history: history,
      favorites: await favoritesRead,
      aggregatesPending: pending,
      nowMs: now,
    );
  }

  /// A session start from what was read (spec §8).
  _Inputs _inputsOf({
    required FeedIndexStore? saved,
    required FeedAlgorithmState state,
    required FeedIndexStore? store,
    required FeedIndexStore? partial,
    required List<ProfileRow> rows,
    required FeedPrecomputedAggregate aggregate,
    required DbState? dbState,
    required Map<String, ForYouPlay> history,
    required ForYouFavorites favorites,
    required bool aggregatesPending,
    required int nowMs,
  }) {
    final FeedSessionStart start = startSession(
      savedState: state.toJson(),
      profileRows: rows,
      tagPlayRates: aggregate.tagPlayRates,
      performerPlayRates: aggregate.performerPlayRates,
      studioPlayRates: aggregate.studioPlayRates,
      shares: aggregate.shares,
      basePlayRate: aggregate.basePlayRate,
      dbState: dbState ?? const DbState(),
      sessionSeed: generateSessionSeed(_random),
      nowMs: nowMs,
    );
    final Object? rawHidden = state.extras[feedHiddenKey];
    return _Inputs(
      never: NeverShowList.savedIn(state),
      favorites: favorites,
      state: state,
      store: store,
      partial: partial,
      profile: start.blendedProfile,
      precomputed: start.precomputed,
      dbState: dbState,
      history: history,
      rows: rows,
      aggregate: aggregate,
      aggregatesPending: aggregatesPending,
      saved: saved,
      hidden: rawHidden is List
          ? <String>{for (final Object? e in rawHidden) ?e?.toString()}
          : const <String>{},
    );
  }

  /// The favorites (none when unset or failed).
  Future<ForYouFavorites> _favorites() async {
    try {
      return await (favorites?.call() ??
          Future<ForYouFavorites>.value(ForYouFavorites.none));
    } catch (_) {
      return ForYouFavorites.none;
    }
  }

  /// R81: the session inputs started again from the saved state (read
  /// again) and the stored aggregates (read again: two meta reads), with
  /// the session's history, profile rows and favorites kept. For a
  /// settings edit, a More / Less / Never show edit, or aggregates the
  /// background writer stored after the session started. Without inputs
  /// yet the next page loads them in full.
  void _restate() {
    final Future<_Inputs>? before = _inputs;
    if (before == null) return;
    _inputs = () async {
      final _Inputs p;
      try {
        p = await before;
      } catch (_) {
        return _load();
      }
      final FeedIndexStore? s = p.saved;
      FeedAlgorithmState state = p.state;
      FeedPrecomputedAggregate pre = p.aggregate;
      DbState? db = p.dbState;
      bool pending = p.aggregatesPending;
      final int now = clock.nowMs();
      if (s != null) {
        try {
          state = decodeState(await s.loadState());
          if (p.store != null) {
            pre = await s.precomputed();
            db = await s.coverage(
              DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
            );
            pending = !await s.aggregatesStored();
          }
        } catch (_) {
          // Unreadable now: keep what the session had.
        }
      }
      return _inputsOf(
        saved: p.saved,
        state: state,
        store: p.store,
        partial: p.partial,
        rows: p.rows,
        aggregate: pre,
        dbState: db,
        history: p.history,
        favorites: p.favorites,
        aggregatesPending: pending,
        nowMs: now,
      );
    }();
  }

  /// Whether the writer has stored the aggregates [inputs] ranked
  /// without (one meta read per page while they are missing).
  Future<bool> _aggregatesLanded(_Inputs inputs) async {
    try {
      return await inputs.store?.aggregatesStored() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The server's play history: played scenes, last played first. A failed
  /// read ranks without it. No count is asked for (it runs alongside the
  /// list anyway).
  Future<Map<String, ForYouPlay>> _history() async {
    final Result<EntityPage<SceneCard>> r = await source.scenes(
      page: 1,
      perPage: ForYouTuning.historySize,
      sort: 'last_played_at',
      direction: 'DESC',
      filter: const <String, dynamic>{
        'play_count': <String, dynamic>{'modifier': 'GREATER_THAN', 'value': 0},
      },
      withCount: false,
    );
    final List<SceneCard> played = r.valueOrNull?.items ?? const <SceneCard>[];
    return <String, ForYouPlay>{
      for (final SceneCard s in played)
        feedItemKey(FeedItemType.scene, s.id): ForYouPlay.ofScene(s),
    };
  }
}
