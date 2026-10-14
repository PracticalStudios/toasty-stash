/// Page selection: random vs ranked split, softmax sampling, scene/gallery
/// slots with top-up, final shuffle, and the diversity pass (spec §9.7,
/// `AO:src/features/algorithm/selection.ts`).
///
/// Randomness always comes from an injected [math.Random]; with a seeded
/// generator every result is reproducible.
library;

import 'dart:math' as math;

import 'feed_constants.dart';
import 'feed_math.dart';
import 'feed_models.dart';
import 'feed_settings.dart';
import 'feed_signals.dart';

/// Share of random picks: `max(0.10 + dvf/100 × 0.20,
/// 1 − 0.5 × ln(1 + interactions))`.
double computeRandomRate(num feedInteractions, double discoverVsFamiliar) {
  final floor = FeedConstants.randomFloorMin +
      (discoverVsFamiliar / 100) *
          (FeedConstants.randomFloorMax - FeedConstants.randomFloorMin);
  return math.max(
      floor, 1.0 - FeedConstants.convergenceRate * math.log(1 + feedInteractions));
}

/// Softmax temperature from the Discover slider: `0.15 + dvf/100 × 0.15`.
double selectionTemperature(double discoverVsFamiliar) =>
    0.15 + (discoverVsFamiliar / 100) * FeedConstants.temperatureSpan;

/// Pick one index with probability proportional to
/// `exp((score − max) / max(T, 0.01))`. Empty → −1; one item → 0.
/// Walks the list subtracting each weight from `random × total` and returns
/// the first index where the remainder is ≤ 0 (fallback: last index).
/// O(n).
int softmaxPick(List<double> scores, double temperature, math.Random rng) {
  if (scores.isEmpty) return -1;
  if (scores.length == 1) return 0;
  final maxScore = scores.reduce(math.max);
  final t = math.max(temperature, 0.01);
  final exps = [for (final s in scores) math.exp((s - maxScore) / t)];
  var sum = 0.0;
  for (final e in exps) {
    sum += e;
  }
  var r = rng.nextDouble() * sum;
  for (var i = 0; i < exps.length; i++) {
    r -= exps[i];
    if (r <= 0) return i;
  }
  return scores.length - 1;
}

/// Reorder [feed] so that, within any run of [windowSize] placed items, no
/// more than [maxSame]−1 share a performer or studio with the next item and no
/// more than [tagMaxSame]−1 share a tag.
///
/// An item that clashes with the window is deferred. After each placement the
/// deferred list is scanned from the start: a deferred item that no longer
/// clashes is placed and removed (the scan continues at the same index); a
/// clashing one is skipped. Remaining deferred items are appended in order,
/// so nothing is ever dropped. This follows the add-on
/// (`selection.ts:50-57`), not the Kotlin port's restart-from-start rescan
/// (DIVERGENCES D24).
///
/// Time: O(n × W) clash checks when nothing is deferred, O(n × D × W) worst
/// case with D deferred items, each check comparing the id lists of W = 5
/// window items. For a 40-item page this is at most a few thousand
/// comparisons. Memory O(n).
List<FeedPost> enforceDiversity(
  List<FeedPost> feed, {
  int windowSize = FeedConstants.diversityWindow,
  int maxSame = FeedConstants.diversityMaxSame,
  int tagMaxSame = FeedConstants.diversityTagMaxSame,
}) {
  final result = <FeedPost>[];
  final deferred = <FeedPost>[];
  bool clash(FeedPost item) =>
      _hasClash(result, item, windowSize, maxSame, tagMaxSame);

  for (final item in feed) {
    if (clash(item)) {
      deferred.add(item);
      continue;
    }
    result.add(item);
    var i = 0;
    while (i < deferred.length) {
      if (!clash(deferred[i])) {
        result.add(deferred.removeAt(i));
      } else {
        i++;
      }
    }
  }
  result.addAll(deferred);
  return result;
}

bool _hasClash(
  List<FeedPost> result,
  FeedPost item,
  int windowSize,
  int maxSame,
  int tagMaxSame,
) {
  final start = math.max(0, result.length - windowSize);
  var perf = 0, studio = 0, tag = 0;
  final itemStudio = item.studio;
  for (var i = start; i < result.length; i++) {
    final w = result[i];
    if (w.performers.any((p) => item.performers.any((ip) => ip.id == p.id))) {
      perf++;
    }
    if (itemStudio != null && w.studio?.id == itemStudio.id) studio++;
    if (w.tags.any((t) => item.tags.any((it) => it.id == t.id))) tag++;
  }
  return perf >= maxSame ||
      (itemStudio != null && studio >= maxSame) ||
      (item.tags.isNotEmpty && tag >= tagMaxSame);
}

/// Select one page of up to [pageSize] items from [candidates].
///
/// 1. Slots: filter mode scenes → all scenes; galleries → all galleries; else
///    `sceneSlots = round(pageSize × sceneMix / max(sceneMix + galleryMix, 1))`
///    (negative or NaN mixes read as 0) and galleries get the rest.
/// 2. Each type's slots split into random (`round(slots × randomRate)`) and
///    ranked.
/// 3. Order: random scenes, random galleries, ranked scenes, ranked
///    galleries. Random picks skip used and meh'd items; ranked picks score
///    every unused item once and softmax-sample `count` times.
/// 4. Short page → ranked top-up from the allowed types (meh'd items allowed).
/// 5. Shuffle all picks, then [enforceDiversity].
///
/// Shared "For you" engine hooks (D36.3), both empty by default so the
/// Feed's own pages are unchanged: [scoreAdjustments] (item key → value
/// added to its score in ranked picks) and [avoidKeys] (skipped by random
/// picks like meh'd items, and by ranked picks and the top-up while enough
/// other candidates are left to fill them; only a pool too small for that
/// ranks them, lowered by their adjustment).
///
/// Complexity with C candidates, F tags + performers per item, K = pageSize,
/// W = 5: scoring O(C × F); ranked sampling O(K × C) (each pick is an O(C)
/// softmax over the unused items, as in the add-on); random picks and shuffles
/// O(C); diversity O(K × D × W). For C = 384, K = 40 that is roughly
/// 384 × F + 15 000 steps. Memory O(C).
List<FeedPost> selectFeedPage({
  required List<FeedPost> candidates,
  required AffinityProfile profile,
  required SignalWeights weights,
  required SessionPrecomputed precomputed,
  required FeedSettings settings,
  required math.Random rng,
  required int nowMs,
  int pageSize = FeedConstants.candidatePageSize,
  num feedInteractions = 0,
  List<String> mehItems = const [],
  Map<String, double> scoreAdjustments = const {},
  Set<String> avoidKeys = const {},
  ForYouFavorites favorites = ForYouFavorites.none,
}) {
  if (candidates.isEmpty) return [];
  final mehSet = avoidKeys.isEmpty
      ? mehItems.toSet()
      : <String>{...mehItems, ...avoidKeys};
  final scenes = [for (final c in candidates) if (c.type == FeedItemType.scene) c];
  final galleries = [
    for (final c in candidates) if (c.type == FeedItemType.gallery) c,
  ];

  final int sceneSlots;
  final int gallerySlots;
  switch (settings.filterMode) {
    case FeedFilterMode.scenes:
      sceneSlots = pageSize;
      gallerySlots = 0;
    case FeedFilterMode.galleries:
      sceneSlots = 0;
      gallerySlots = pageSize;
    case FeedFilterMode.all:
      final sceneMix = math.max(0.0, _orZero(settings.sceneMix));
      final galleryMix = math.max(0.0, _orZero(settings.galleryMix));
      final totalMix = math.max(sceneMix + galleryMix, 1.0);
      sceneSlots = jsRoundInt(pageSize * (sceneMix / totalMix));
      gallerySlots = pageSize - sceneSlots;
  }

  final rate = computeRandomRate(feedInteractions, settings.discoverVsFamiliar);
  final randomScene = jsRoundInt(sceneSlots * rate);
  final scoredScene = sceneSlots - randomScene;
  final randomGallery = jsRoundInt(gallerySlots * rate);
  final scoredGallery = gallerySlots - randomGallery;
  final temperature = selectionTemperature(settings.discoverVsFamiliar);

  final used = <String>{};
  List<FeedPost> ranked(List<FeedPost> pool, int count) {
    var from = pool;
    if (avoidKeys.isNotEmpty && count > 0) {
      final free = [
        for (final p in pool)
          if (!avoidKeys.contains(p.key)) p,
      ];
      var open = 0;
      for (final p in free) {
        if (!used.contains(p.key)) open++;
      }
      if (open >= count) from = free;
    }
    return _pickScored(from, count, temperature, profile, weights,
        precomputed, nowMs, used, rng, scoreAdjustments, favorites);
  }

  final picks = <FeedPost>[
    ..._pickRandom(scenes, randomScene, used, mehSet, rng),
    ..._pickRandom(galleries, randomGallery, used, mehSet, rng),
    ...ranked(scenes, scoredScene),
    ...ranked(galleries, scoredGallery),
  ];

  if (picks.length < pageSize) {
    final deficit = pageSize - picks.length;
    final topUp = <FeedPost>[
      if (settings.filterMode != FeedFilterMode.galleries) ...scenes,
      if (settings.filterMode != FeedFilterMode.scenes) ...galleries,
    ];
    picks.addAll(ranked(topUp, deficit));
  }

  shuffleInPlace(picks, rng);
  return enforceDiversity(picks);
}

double _orZero(double v) => v.isNaN ? 0 : v;

List<FeedPost> _pickRandom(
  List<FeedPost> pool,
  int count,
  Set<String> used,
  Set<String> meh,
  math.Random rng,
) {
  final available = [
    for (final p in pool)
      if (!used.contains(p.key) && !meh.contains(p.key)) p,
  ];
  shuffleInPlace(available, rng);
  final picked = available.take(math.max(0, count)).toList();
  for (final p in picked) {
    used.add(p.key);
  }
  return picked;
}

List<FeedPost> _pickScored(
  List<FeedPost> pool,
  int count,
  double temperature,
  AffinityProfile profile,
  SignalWeights weights,
  SessionPrecomputed precomputed,
  int nowMs,
  Set<String> used,
  math.Random rng,
  Map<String, double> adjustments,
  ForYouFavorites favorites,
) {
  final items = <FeedPost>[];
  final scores = <double>[];
  for (final p in pool) {
    if (used.contains(p.key)) continue;
    items.add(p);
    final score =
        scoreItem(p, profile, weights, precomputed, nowMs, favorites);
    final adjust = adjustments[p.key];
    scores.add(adjust == null ? score : score + adjust);
  }
  final selected = <FeedPost>[];
  for (var i = 0; i < count && items.isNotEmpty; i++) {
    final availItems = <FeedPost>[];
    final availScores = <double>[];
    for (var j = 0; j < items.length; j++) {
      if (used.contains(items[j].key)) continue;
      availItems.add(items[j]);
      availScores.add(scores[j]);
    }
    if (availItems.isEmpty) break;
    final idx = softmaxPick(availScores, temperature, rng);
    if (idx >= 0) {
      final pick = availItems[idx];
      selected.add(pick);
      used.add(pick.key);
    }
  }
  return selected;
}

/// Everything [rankFeedPage] needs, as plain data, so the call can run in
/// another isolate. [seed] drives all randomness.
final class FeedRankRequest {
  const FeedRankRequest({
    required this.candidates,
    required this.profile,
    required this.weights,
    required this.precomputed,
    required this.settings,
    required this.seed,
    required this.nowMs,
    this.pageSize = FeedConstants.candidatePageSize,
    this.feedInteractions = 0,
    this.mehItems = const [],
    this.scoreAdjustments = const {},
    this.avoidKeys = const {},
    this.favorites = ForYouFavorites.none,
  });

  final List<FeedPost> candidates;
  final AffinityProfile profile;
  final SignalWeights weights;
  final SessionPrecomputed precomputed;
  final FeedSettings settings;
  final int seed;
  final int nowMs;
  final int pageSize;
  final int feedInteractions;
  final List<String> mehItems;

  /// Shared-engine hooks (see [selectFeedPage]); empty for the Feed.
  final Map<String, double> scoreAdjustments;
  final Set<String> avoidKeys;

  /// Favorite performers / studios / tags (the Favorites slider, D77).
  final ForYouFavorites favorites;
}

/// Isolate-friendly scoring entry point: plain data in, plain data out, no
/// shared mutable state. Same result for the same request.
/// Complexity: see [selectFeedPage].
List<FeedPost> rankFeedPage(FeedRankRequest request) => selectFeedPage(
      candidates: request.candidates,
      profile: request.profile,
      weights: request.weights,
      precomputed: request.precomputed,
      settings: request.settings,
      rng: math.Random(request.seed),
      nowMs: request.nowMs,
      pageSize: request.pageSize,
      feedInteractions: request.feedInteractions,
      mehItems: request.mehItems,
      scoreAdjustments: request.scoreAdjustments,
      avoidKeys: request.avoidKeys,
      favorites: request.favorites,
    );
