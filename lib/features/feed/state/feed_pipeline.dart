/// Page production (FEED-PORT-SPEC §9.8-§9.10, §13): the ranked ("For
/// You") page from index candidates or a filtered server pool, the plain
/// sorted pages, the candidate pool fill, and the display fetch that
/// turns ranked posts into cards.
///
/// Per ranked page: candidates C ≤ 384 (pool ≤ 600 + fill), ranking
/// O(C × F + K × C) off the UI isolate (K = 40), one display request per
/// kind. Memory O(C + K) plus the card cache (≤ [cardCacheCap] cards).
library;

import 'dart:async';
import 'dart:collection';
import 'dart:isolate';
import 'dart:math' as math;

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../data/feed_source.dart';
import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import '../index/feed_index_store.dart';

/// Runs the ranking (another isolate in the app, inline in tests).
typedef FeedRanker = Future<List<FeedPost>> Function(FeedRankRequest request);

/// Ranking on a background isolate (matrix F2: off the UI isolate).
Future<List<FeedPost>> rankOffUiIsolate(FeedRankRequest request) =>
    Isolate.run(() => rankFeedPage(request));

/// Ranking on the calling isolate.
Future<List<FeedPost>> rankInline(FeedRankRequest request) async =>
    rankFeedPage(request);

/// Everything a ranked page needs from the session start.
class FeedRankInputs {
  const FeedRankInputs({
    required this.profile,
    required this.precomputed,
    required this.dbState,
  });

  final AffinityProfile profile;
  final SessionPrecomputed precomputed;
  final DbState dbState;
}

/// A produced page: its cards in order and the keys it showed.
class FeedProducedPage {
  const FeedProducedPage(this.items);

  final List<FeedItem> items;

  List<String> get shownIds => <String>[for (final FeedItem i in items) i.key];
}

/// Ids a display fetch no longer found.
class FeedMissing {
  const FeedMissing(this.scenes, this.galleries);

  final List<String> scenes;
  final List<String> galleries;

  bool get isEmpty => scenes.isEmpty && galleries.isEmpty;
}

class FeedPipeline {
  FeedPipeline({
    required this.store,
    required this.source,
    this.rank = rankOffUiIsolate,
    this.clock = const SystemFeedClock(),
    math.Random? random,
    this.onMissing,
  }) : _random = random ?? math.Random();

  final FeedIndexStore store;
  final FeedSource source;
  final FeedRanker rank;
  final FeedClock clock;
  final math.Random _random;

  /// The plain Random sort's seed and the Feed generation it was drawn for.
  int _randomSeed = 0;
  int? _randomGeneration;

  /// Ids the server no longer has (queued for the index prune).
  final void Function(FeedMissing missing)? onMissing;

  /// Unfiltered candidate buffer (spec §9.9).
  final CandidatePool pool = CandidatePool();

  /// Cards already read from the server (filtered pools, sorted pages):
  /// their display fetch is skipped. Least recently used dropped first.
  final LinkedHashMap<String, FeedItem> _cards =
      LinkedHashMap<String, FeedItem>();

  /// Cards kept in [_cards].
  static const int cardCacheCap = 1000;

  /// Filtered pool: next server page per kind for the current
  /// constraints, and whether a kind is exhausted.
  String _filteredKey = '';
  final List<FeedPost> _filtered = <FeedPost>[];
  int _filteredPage = 0;
  bool _scenesDone = false;
  bool _galleriesDone = false;

  /// Keyset cursors of the index's random window (P2a), one for the whole
  /// index's pages and one for a partial index's share: page 0 of a list
  /// (a new run) starts them over, the next page continues after the rows
  /// the last one read.
  final ShuffleCursor _indexCursor = ShuffleCursor();
  final ShuffleCursor _partialCursor = ShuffleCursor();

  void _remember(FeedItem item) {
    _cards.remove(item.key);
    _cards[item.key] = item;
    while (_cards.length > cardCacheCap) {
      _cards.remove(_cards.keys.first);
    }
  }

  /// Controls changed: drop the filtered pool (and the index pool when its
  /// key changed, spec §13 reset).
  void reset(FeedConstraints constraints) {
    if (pool.key.isNotEmpty && pool.key != computePoolKey(constraints)) {
      pool.invalidate();
    }
    _filteredKey = '';
    _filtered.clear();
    _filteredPage = 0;
    _scenesDone = false;
    _galleriesDone = false;
  }

  String _type(FeedFilterMode m) => switch (m) {
    FeedFilterMode.scenes => 'scenes',
    FeedFilterMode.galleries => 'galleries',
    FeedFilterMode.all => 'all',
  };

  // -------------------------------------------------------------- ranked

  /// One ranked page (`AO:src/features/algorithm/engine.ts:169-251`):
  /// candidates (pool, index or filtered server pool) minus the shown
  /// history and [extraExclusions], ranked to 40, then display data in
  /// ranked order (items the server no longer returns dropped). Does not
  /// change the saved state. [scoreAdjustments] and [avoidKeys] are the
  /// shared "For you" engine's session de-duplication (D36.3; empty =
  /// the Feed's own ranking).
  ///
  /// [indexShare] (D58.3) is how much of the index is built: below 1 the
  /// unfiltered candidates come from the server's own random order
  /// (the filtered-pool path) with that share of index rows mixed in, so
  /// the Feed ranks from whatever is ready and improves as it fills.
  ///
  /// D76-D77: the saved Never show list drops candidates and [favorites]
  /// feed the Favorites slider.
  Future<Result<FeedProducedPage>> produceRanked({
    required FeedAlgorithmState state,
    required FeedRankInputs inputs,
    required FeedFilters filters,
    required int page,
    Set<String> extraExclusions = const <String>{},
    Map<String, double> scoreAdjustments = const <String, double>{},
    Set<String> avoidKeys = const <String>{},
    double indexShare = 1,
    ForYouFavorites favorites = ForYouFavorites.none,
  }) async {
    final FeedSettings settings = state.settings;
    final FeedConstraints constraints = _constraints(settings, filters);
    final List<String> exclusions = <String>[
      ...state.recentlyShown,
      ...extraExclusions,
    ];
    final bool whole = indexShare >= 1;
    List<FeedPost>? candidates = whole
        ? pool.getPoolCandidates(constraints, exclusions)
        : null;
    if (candidates == null) {
      final Result<List<FeedPost>> c = constraints.active || !whole
          ? await _filteredCandidates(state, filters, page, exclusions.toSet())
          : Ok<List<FeedPost>>(await _indexCandidates(state, page, exclusions));
      if (c case Err<List<FeedPost>>(:final Failure failure)) {
        return Err<FeedProducedPage>(failure);
      }
      candidates = c.valueOrNull!;
      if (!whole && !constraints.active && indexShare > 0) {
        candidates = _mix(
          candidates,
          await _partialCandidates(state, page, exclusions, indexShare),
        );
      }
    }
    final Set<String> excluded = extraExclusions;
    if (excluded.isNotEmpty) {
      candidates = <FeedPost>[
        for (final FeedPost p in candidates)
          if (!excluded.contains(p.key)) p,
      ];
    }
    // Never show (D76.3): a listed performer, studio or tag never ranks.
    candidates = NeverShowList.savedIn(state).filter(candidates);
    if (candidates.isEmpty) {
      return const Ok<FeedProducedPage>(FeedProducedPage(<FeedItem>[]));
    }
    final List<FeedPost> winners = await rank(
      FeedRankRequest(
        candidates: candidates,
        profile: inputs.profile,
        weights: computeWeights(
          inputs.dbState,
          settings,
          auto: forYouAutoOf(
            inputs.dbState,
            favorites: favorites.count,
            known: state.likedItems.length + state.feedInteractions,
          ),
        ),
        favorites: favorites,
        precomputed: inputs.precomputed,
        settings: settings,
        seed: _random.nextInt(1 << 31),
        nowMs: clock.nowMs(),
        feedInteractions: state.feedInteractions,
        mehItems: state.mehItems,
        scoreAdjustments: scoreAdjustments,
        avoidKeys: avoidKeys,
      ),
    );
    final Result<List<FeedItem>> shown = await displayFor(winners);
    return shown.map(FeedProducedPage.new);
  }

  FeedConstraints _constraints(FeedSettings s, FeedFilters f) =>
      FeedConstraints.fromSettings(
        s,
        sceneFilter: f.sceneInput,
        galleryFilter: f.galleryInput,
        search: f.searchKey,
      );

  /// Index rows of a partial index ([share] of a candidate page); a read
  /// that fails (the index busy) adds nothing.
  Future<List<FeedPost>> _partialCandidates(
    FeedAlgorithmState state,
    int page,
    List<String> exclusions,
    double share,
  ) async {
    final int n = (FeedConstants.candidatePoolSize * share).round();
    if (n <= 0) return const <FeedPost>[];
    try {
      return await _indexCandidates(
        state,
        page,
        exclusions,
        perPage: n,
        cursor: _partialCursor,
      );
    } catch (_) {
      return const <FeedPost>[];
    }
  }

  static List<FeedPost> _mix(List<FeedPost> a, List<FeedPost> b) {
    final Set<String> have = <String>{for (final FeedPost p in a) p.key};
    return <FeedPost>[
      ...a,
      for (final FeedPost p in b)
        if (have.add(p.key)) p,
    ];
  }

  Future<List<FeedPost>> _indexCandidates(
    FeedAlgorithmState state,
    int page,
    List<String> exclusions, {
    int perPage = FeedConstants.candidatePoolSize,
    ShuffleCursor? cursor,
  }) async {
    final List<IndexCandidate> rows = await store.candidates(
      sort: 'random_${state.cachedProfile?.precomputed.sessionSeed ?? 0}',
      page: page,
      perPage: perPage,
      type: _type(state.settings.filterMode),
      excluded: exclusions,
      cursor: cursor ?? _indexCursor,
    );
    final int min = state.settings.galleryMinImages;
    return <FeedPost>[
      for (final IndexCandidate r in rows)
        if (r.type == FeedItemType.scene || (r.imageCount ?? 0) >= min)
          r.toScoringPost(),
    ];
  }

  /// Filtered pool (`AO:src/features/algorithm/candidates.ts:184-275`):
  /// server pages of 384 per kind in the session's random order until the
  /// pool holds 384 or two top-ups were made; shown and pooled items
  /// skipped, small galleries dropped. The server page starts at the feed
  /// page.
  Future<Result<List<FeedPost>>> _filteredCandidates(
    FeedAlgorithmState state,
    FeedFilters filters,
    int page,
    Set<String> exclusions,
  ) async {
    final FeedSettings s = state.settings;
    final String key = '${computePoolKey(_constraints(s, filters))}|$page';
    if (_filteredKey != key) {
      _filteredKey = key;
      _filtered.clear();
      _filteredPage = page;
      _scenesDone = s.filterMode == FeedFilterMode.galleries;
      _galleriesDone = s.filterMode == FeedFilterMode.scenes;
    } else {
      _filtered.removeWhere((FeedPost p) => exclusions.contains(p.key));
    }
    const int size = FeedConstants.candidatePoolSize;
    final String sort =
        'random_${state.cachedProfile?.precomputed.sessionSeed ?? 0}';
    int topups = 0;
    while (_filtered.length < size &&
        topups <= FeedConstants.maxPoolTopups &&
        !(_scenesDone && _galleriesDone)) {
      final Set<String> have = <String>{
        for (final FeedPost p in _filtered) p.key,
      };
      final int gqlPage = _filteredPage + 1;
      if (!_scenesDone) {
        final Result<EntityPage<SceneCard>> r = await source.scenes(
          page: gqlPage,
          perPage: size,
          sort: sort,
          direction: 'DESC',
          q: filters.sceneQuery,
          filter: filters.sceneInput,
        );
        if (r case Err<EntityPage<SceneCard>>(:final Failure failure)) {
          return Err<List<FeedPost>>(failure);
        }
        final EntityPage<SceneCard> p = r.valueOrNull!;
        for (final SceneCard c in p.items) {
          final FeedItem item = FeedItem.scene(c);
          _remember(item);
          if (exclusions.contains(item.key) || !have.add(item.key)) continue;
          _filtered.add(item.post);
        }
        if (gqlPage * size >= p.count || p.items.isEmpty) _scenesDone = true;
      }
      if (!_galleriesDone) {
        final Result<EntityPage<GalleryCard>> r = await source.galleries(
          page: gqlPage,
          perPage: size,
          sort: sort,
          direction: 'DESC',
          q: filters.galleryQuery,
          filter: filters.galleryInput,
        );
        if (r case Err<EntityPage<GalleryCard>>(:final Failure failure)) {
          return Err<List<FeedPost>>(failure);
        }
        final EntityPage<GalleryCard> p = r.valueOrNull!;
        for (final GalleryCard c in p.items) {
          if (c.imageCount < s.galleryMinImages) continue;
          final FeedItem item = FeedItem.gallery(c);
          _remember(item);
          if (exclusions.contains(item.key) || !have.add(item.key)) continue;
          _filtered.add(item.post);
        }
        if (gqlPage * size >= p.count || p.items.isEmpty) _galleriesDone = true;
      }
      _filteredPage++;
      topups++;
    }
    return Ok<List<FeedPost>>(List<FeedPost>.of(_filtered));
  }

  /// Background pool fill (spec §9.9 `fillPool`): 600 index rows in the
  /// session's random order, excluding the history and the pool.
  Future<void> fillPool(FeedAlgorithmState state, FeedFilters filters) async {
    final PoolFillRequest? req = pool.beginFill(
      constraints: _constraints(state.settings, filters),
      recentlyShown: state.recentlyShown,
      sessionSeed: state.cachedProfile?.precomputed.sessionSeed ?? 0,
    );
    if (req == null) return;
    final List<IndexCandidate> rows = await store.candidates(
      sort: req.sort,
      perPage: req.perPage,
      type: req.type,
      excluded: req.excludedIds,
    );
    pool.completeFill(rows, galleryMinImages: state.settings.galleryMinImages);
  }

  // -------------------------------------------------------------- sorted

  /// One page of a plain sort (`AO:src/features/algorithm/candidates.ts:
  /// 372-429`): 40 per kind from the server with the filters and search,
  /// both kinds in parallel, a failed kind contributing nothing, then
  /// shuffled. `random` draws one seed per [generation] (every page of it
  /// shares the seed), or a new one per call when none is given. No gallery
  /// minimum.
  Future<Result<FeedProducedPage>> sortedPage({
    required FeedSort sort,
    required FeedFilterMode mode,
    required FeedFilters filters,
    required int page,
    Set<String> hidden = const <String>{},
    int? generation,
  }) async {
    if (sort == FeedSort.random &&
        (generation == null || generation != _randomGeneration)) {
      _randomSeed = _random.nextInt(FeedConstants.sessionSeedRange);
      _randomGeneration = generation;
    }
    final String key = sort == FeedSort.random
        ? 'random_$_randomSeed'
        : sort.value;
    final String dir = sort == FeedSort.title ? 'ASC' : 'DESC';
    const int per = FeedConstants.queryPageSize;
    final Future<Result<EntityPage<SceneCard>>>? scenes =
        mode == FeedFilterMode.galleries
        ? null
        : source.scenes(
            page: page + 1,
            perPage: per,
            sort: key,
            direction: dir,
            q: filters.sceneQuery,
            filter: filters.sceneInput,
          );
    final Future<Result<EntityPage<GalleryCard>>>? galleries =
        mode == FeedFilterMode.scenes
        ? null
        : source.galleries(
            page: page + 1,
            perPage: per,
            sort: key,
            direction: dir,
            q: filters.galleryQuery,
            filter: filters.galleryInput,
          );
    final Result<EntityPage<SceneCard>>? sr = await scenes;
    final Result<EntityPage<GalleryCard>>? gr = await galleries;
    // A failed kind contributes nothing; only when every kind asked for
    // failed is the page a failure (so offline shows as offline, not as
    // the end of the feed).
    final bool anyOk = (sr != null && sr.isOk) || (gr != null && gr.isOk);
    if (!anyOk) {
      return Err<FeedProducedPage>(
        sr?.failureOrNull ??
            gr?.failureOrNull ??
            const UnknownFailure('Nothing to read'),
      );
    }
    final List<FeedItem> items = <FeedItem>[
      for (final SceneCard c in sr?.valueOrNull?.items ?? const <SceneCard>[])
        FeedItem.scene(c),
      for (final GalleryCard c
          in gr?.valueOrNull?.items ?? const <GalleryCard>[])
        FeedItem.gallery(c),
    ]..removeWhere((FeedItem i) => hidden.contains(i.key) || !feedShowsItem(i));
    shuffleInPlace(items, _random);
    return Ok<FeedProducedPage>(FeedProducedPage(items));
  }

  // ------------------------------------------------------------- display

  /// Cards for [posts] in the same order; cached cards are reused, the
  /// rest read in one request per kind; posts the server no longer has
  /// are dropped and reported ([onMissing]).
  Future<Result<List<FeedItem>>> displayFor(List<FeedPost> posts) async {
    final List<String> sceneIds = <String>[];
    final List<String> galleryIds = <String>[];
    for (final FeedPost p in posts) {
      if (_cards.containsKey(p.key)) continue;
      (p.type == FeedItemType.scene ? sceneIds : galleryIds).add(p.id);
    }
    if (sceneIds.isNotEmpty || galleryIds.isNotEmpty) {
      final Result<FeedDisplay> r = await source.display(
        sceneIds: sceneIds,
        galleryIds: galleryIds,
      );
      if (r case Err<FeedDisplay>(:final Failure failure)) {
        return Err<List<FeedItem>>(failure);
      }
      final FeedDisplay d = r.valueOrNull!;
      d.scenes.values.map(FeedItem.scene).forEach(_remember);
      d.galleries.values.map(FeedItem.gallery).forEach(_remember);
      final FeedMissing missing = FeedMissing(
        d.missingScenes,
        d.missingGalleries,
      );
      if (!missing.isEmpty) onMissing?.call(missing);
    }
    return Ok<List<FeedItem>>(<FeedItem>[
      for (final FeedPost p in posts)
        if (_cards[p.key] case final FeedItem item)
          if (feedShowsItem(item)) item,
    ]);
  }

  /// Fresh cards for painted (light) pages: network only, cache
  /// bypassed; items not returned are dropped, empty pages removed
  /// (spec §11.4, [reconcilePages]).
  Future<Result<List<List<FeedItem>>>> hydrate(
    List<List<FeedItem>> pages,
  ) async {
    final List<String> sceneIds = <String>[];
    final List<String> galleryIds = <String>[];
    for (final List<FeedItem> pg in pages) {
      for (final FeedItem i in pg) {
        (i.isScene ? sceneIds : galleryIds).add(i.id);
      }
    }
    final Result<FeedDisplay> r = await source.display(
      sceneIds: sceneIds,
      galleryIds: galleryIds,
    );
    if (r case Err<FeedDisplay>(:final Failure failure)) {
      return Err<List<List<FeedItem>>>(failure);
    }
    final FeedDisplay d = r.valueOrNull!;
    final Map<String, FeedPost> fresh = <String, FeedPost>{};
    final Map<String, FeedItem> byKey = <String, FeedItem>{};
    for (final SceneCard s in d.scenes.values) {
      final FeedItem i = FeedItem.scene(s);
      fresh[i.key] = i.post;
      byKey[i.key] = i;
      _remember(i);
    }
    for (final GalleryCard g in d.galleries.values) {
      final FeedItem i = FeedItem.gallery(g);
      fresh[i.key] = i.post;
      byKey[i.key] = i;
      _remember(i);
    }
    final List<List<FeedPost>> kept = reconcilePages(<List<FeedPost>>[
      for (final List<FeedItem> pg in pages)
        <FeedPost>[for (final FeedItem i in pg) i.post],
    ], fresh);
    final FeedMissing missing = FeedMissing(
      d.missingScenes,
      d.missingGalleries,
    );
    if (!missing.isEmpty) onMissing?.call(missing);
    return Ok<List<List<FeedItem>>>(<List<FeedItem>>[
      for (final List<FeedPost> pg in kept)
        <FeedItem>[
          for (final FeedPost p in pg)
            if (feedShowsItem(byKey[p.key]!)) byKey[p.key]!,
        ],
    ]);
  }
}
