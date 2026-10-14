/// Which card plays and how long each card was seen (FEED-PORT-SPEC §10.1,
/// §16; `AO:src/features/feed/FeedStream.tsx:56-105`,
/// `AO:src/features/tracking/tracker.ts:14-87`,
/// `AO:src/features/feed/FeedPage.tsx:359-398`). Pure: the screen feeds
/// in visibility ratios and times.
library;

import '../engine/feed_engine.dart';

/// A card counts as seen at half visible (`AO:src/core/constants.ts:9`).
const double feedIntersectionThreshold = 0.5;

/// The playing card: the highest visible ratio ≥ 0.5, ties to the lower
/// index; none → null. O(visible cards).
int? pickCurrentCard(Map<int, double> visibleRatios) {
  int? best;
  double bestRatio = -1;
  for (final MapEntry<int, double> e in visibleRatios.entries) {
    if (e.value < feedIntersectionThreshold) continue;
    if (e.value > bestRatio || (e.value == bestRatio && e.key < best!)) {
      best = e.key;
      bestRatio = e.value;
    }
  }
  return best;
}

/// Which previews hold a prepared player (spec §16 `setCurrent`): the
/// current scene card plays now, the next scene card is prepared now, and
/// the one after it is prepared [laterDelay] later if the current card
/// has not changed. [liveCap] is the device's native player limit
/// (ADR-08: 2 / 3 / 5); the Feed uses at most three.
class FeedPreviewPlan {
  const FeedPreviewPlan({
    this.current,
    this.now = const <String>[],
    this.later,
    this.farther = const <String>[],
  });

  /// Item key of the card that plays, or null (nothing visible enough).
  final String? current;

  /// Keys to prepare at once, [current] first.
  final List<String> now;

  /// Key to prepare after the delay, or null.
  final String? later;

  /// Keys past [later] whose start is also fetched after the delay
  /// ("Preload next videos" More, D61); never a native player.
  final List<String> farther;

  /// Every key that may hold a player under this plan.
  Set<String> get keep => <String>{...now, ?later, ...farther};

  static const Duration laterDelay = Duration(milliseconds: 500);

  /// Most preview players the Feed keeps (N, N+1, N+2).
  static const int maxPlayers = 3;
}

/// Plan for [currentKey] among [sceneKeys] (scene cards in feed order).
///
/// [ahead] is Settings > Data & storage > "Preload next videos" (D61,
/// `PreloadVideos.value`): 0 (Off) prepares only the current card, 1
/// (Normal) the next card too and the start of the one after, 2 (More)
/// also the start of the card after that ([FeedPreviewPlan.farther]). On
/// a 2-player device Normal warms nothing past the next card, and More
/// warms the start of the card after next (start cache only, no player;
/// review r2 N3).
FeedPreviewPlan planFeedPreviews({
  required List<String> sceneKeys,
  required String? currentKey,
  required int liveCap,
  int ahead = 1,
}) {
  final int players = liveCap.clamp(1, FeedPreviewPlan.maxPlayers);
  final int i = currentKey == null ? -1 : sceneKeys.indexOf(currentKey);
  if (i < 0) return const FeedPreviewPlan();
  if (ahead <= 0) {
    return FeedPreviewPlan(current: currentKey, now: <String>[currentKey!]);
  }
  final List<String> now = <String>[
    for (int k = i; k < sceneKeys.length && k < i + players && k < i + 2; k++)
      sceneKeys[k],
  ];
  final String? later = players >= 3 && i + 2 < sceneKeys.length
      ? sceneKeys[i + 2]
      : null;
  final int far = later != null ? i + 3 : i + 2;
  return FeedPreviewPlan(
    current: currentKey,
    now: now,
    later: later,
    farther: <String>[
      if (ahead >= 2 && players >= 2 && far < sceneKeys.length) sceneKeys[far],
    ],
  );
}

/// One card leaving the screen: the total time it was seen and, when it
/// was played, the largest watched fraction (then consumed).
class FeedCardExit {
  const FeedCardExit(this.key, this.dwellMs, this.maxWatchFraction);

  final String key;
  final int dwellMs;
  final double? maxWatchFraction;

  /// The overlay nudge for this exit, or null (spec §10.1).
  InteractionSignal? get signal => InteractionSignals.cardExit(
    dwellMs: dwellMs,
    maxWatchFraction: maxWatchFraction,
  );
}

/// Most cards whose dwell total the tracker remembers (R09): five times
/// the Feed's 200-card window. The least recently exited card's total is
/// forgotten first; it only matters if that card is shown again.
const int feedTrackerMaxTotals = 1000;

/// Dwell and watch progress per card for one feed session. A card starts
/// its dwell timer when ≥ 50% visible and reports when it leaves the
/// screen entirely (or is removed); dwell accumulates across visits.
/// Watch progress keeps the largest fraction and is reported with the
/// next exit only. Memory O(min(cards seen, [feedTrackerMaxTotals]))
/// totals plus the cards on screen (R09: was O(cards seen this session)).
class FeedEngagementTracker {
  final Map<String, int> _since = <String, int>{};
  final Map<String, int> _total = <String, int>{};
  final Map<String, double> _watch = <String, double>{};

  /// Cards whose dwell timer runs now.
  Set<String> get timing => _since.keys.toSet();

  /// Cards whose dwell total is remembered (tests, diagnostics).
  int get remembered => _total.length;

  /// [key] is [ratio] visible at [nowMs]; returns an exit when it just
  /// left the screen.
  FeedCardExit? visibility(String key, double ratio, int nowMs) {
    if (ratio >= feedIntersectionThreshold) {
      _since.putIfAbsent(key, () => nowMs);
      return null;
    }
    if (ratio <= 0) return _exit(key, nowMs);
    return null;
  }

  /// [key] was removed from the list (or the feed closed).
  FeedCardExit? removed(String key, int nowMs) => _exit(key, nowMs);

  FeedCardExit? _exit(String key, int nowMs) {
    final int? start = _since.remove(key);
    if (start == null) return null;
    final int total = (_total.remove(key) ?? 0) + (nowMs - start);
    // Re-inserted last: the map's order is least recently exited first.
    _total[key] = total;
    if (_total.length > feedTrackerMaxTotals) _total.remove(_total.keys.first);
    return FeedCardExit(key, total, _watch.remove(key));
  }

  /// The card was played (first unmute): an exit now reports a watch,
  /// even at 0%.
  void played(String key) => _watch.putIfAbsent(key, () => 0);

  /// Watch progress 0..1 (keeps the largest).
  void progress(String key, double fraction) {
    final double f = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0;
    final double? had = _watch[key];
    if (had == null || f > had) _watch[key] = f;
  }

  /// Largest watched fraction of [key] not yet reported (like engagement).
  double? watched(String key) => _watch[key];

  /// Every running timer as an exit (feed closing).
  List<FeedCardExit> flushAll(int nowMs) => <FeedCardExit>[
    for (final String k in _since.keys.toList()) ?_exit(k, nowMs),
  ];

  /// Watch progress of cards not on screen, reported and cleared (page
  /// unmount, `FeedPage.tsx:420`).
  List<FeedCardExit> flushWatch() {
    final List<FeedCardExit> out = <FeedCardExit>[
      for (final MapEntry<String, double> e in _watch.entries)
        if (e.value > 0) FeedCardExit(e.key, _total[e.key] ?? 0, e.value),
    ];
    _watch.clear();
    return out;
  }
}
