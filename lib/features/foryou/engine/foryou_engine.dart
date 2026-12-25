/// The shared "For you" engine (D36.3), grown from the Feed ranking engine
/// (FEED-PORT-SPEC §8-§9). Home "For you", Reels "For you" and the Feed
/// all rank with the Feed's own [selectFeedPage]; this file only adds what
/// the other screens need on top of it, as plain data:
///
/// * per-screen score adjustments from the shared like set (D36.6) and the
///   server's play history (resume point, O-count) — never for the Feed,
///   whose learned profile already carries its likes, so the Feed's pages
///   stay exactly what its engine produced;
/// * session de-duplication: the top picks one screen shows are avoided
///   by the others' draws for the rest of the app session (a pool too
///   small to fill a page without them ranks them lowered);
/// * a base profile and coverage from the server's play history when the
///   Feed index has not been built yet.
///
/// Everything here is pure Dart, deterministic for a seed, and cheap:
/// adjustments are O(C) for C candidates (≤ 384 per page), the session
/// registry keeps at most [ForYouTuning.sessionCap] keys per screen.
library;

import 'dart:collection';
import 'dart:math' as math;

import '../../../data/repos/entities/entity_repositories.dart';
import '../../feed/engine/feed_engine.dart';

/// The screens ranked by the shared engine. [player] is the video
/// player's "Up next" list (D45.5): scenes only, nudged towards the
/// playing scene ([ForYouRelated]). [pager] is the Feed's full-screen
/// next-video pager (D194): scenes only, its own seed per pager session,
/// never the Feed's list. [homeRow] is a Home row chip sorted by For you
/// (owner 2026-12-01): one kind (scenes or galleries) of the row's own
/// filter, ranked with Home's saved settings and nudges, but no screen of
/// its own: it records no top picks, pushes no other screen's picks down
/// and is never a plain pick.
enum ForYouConsumer {
  home,
  homeRow,
  reels,
  feed,
  player,
  pager;

  /// A list inside the player (Up next, the Feed pager), not a screen of
  /// its own: a restart is a new order on the session's inputs (no new
  /// session start, no index refresh), and its picks are not recorded as
  /// a screen's top picks.
  bool get inPlayer => this == player || this == pager;
}

/// Tuning of the shared layer. Scores from the Feed engine are weighted
/// sums of signals in −1..1 sampled at temperature 0.15-0.3, so these
/// nudges move an item by roughly one softmax "step".
abstract final class ForYouTuning {
  /// Home's default scene / gallery mix (O-F31): an even blend, whatever
  /// the Feed's content choice. D76.1: Settings > For you changes it
  /// ([HomeForYouContent]).
  static const double homeSceneMix = 50;
  static const double homeGalleryMix = 50;

  /// A liked item (Home, Reels).
  static const double likedBoost = 0.12;

  /// A scene started and not finished (Home only: it replaces the removed
  /// "Continue watching" row, D36.2).
  static const double resumeBoost = 0.10;

  /// Scaled by `min(oCount, 5) / 5` (Home, Reels) and by the Popular
  /// slider's stop (D77, ×0 … ×2).
  static const double oCountBoost = 0.08;

  /// Lowered score of another screen's top pick (only ranked when the
  /// pool cannot fill the page without it).
  static const double dedupPenalty = 0.35;

  /// Items at the head of a screen's first page that count as its top
  /// picks.
  static const int topPicks = 8;

  /// Keys remembered per screen (oldest dropped first).
  static const int sessionCap = 200;

  /// Up next in the player (D45.5): a candidate sharing performers,
  /// the studio or tags with the playing scene. Performers count up to
  /// two, tags up to five.
  static const double relatedPerformerBoost = 0.15;
  static const double relatedStudioBoost = 0.08;
  static const double relatedTagBoost = 0.10;

  /// Played scenes read from the server per session start.
  static const int historySize = 100;

  /// Played scenes counted as interactions for Home and Reels: a long play
  /// history means the base profile already knows the user, so fewer
  /// picks need to be random (`computeRandomRate`).
  static const int historyInteractionCap = 100;

  /// A resume point this close to the end counts as finished.
  static const double finishedFraction = 0.9;

  /// A resume point older than this is not "in progress" any more.
  static const int resumeMaxAgeDays = 30;
}

/// One played scene of the server's play history (pinned schema `Scene`
/// fields `play_count`, `last_played_at`, `resume_time`, `o_counter`,
/// all present from v0.30.0 on, no capability gate).
final class ForYouPlay {
  const ForYouPlay({
    required this.key,
    this.playCount = 0,
    this.lastPlayedAt,
    this.resumeSeconds,
    this.durationSeconds,
    this.oCount = 0,
    this.tagIds = const <int>[],
    this.performerIds = const <int>[],
    this.studioId,
  });

  /// From a scene card of the history read.
  factory ForYouPlay.ofScene(SceneCard s) => ForYouPlay(
    key: feedItemKey(FeedItemType.scene, s.id),
    playCount: s.playCount,
    lastPlayedAt: s.lastPlayedAt?.toUtc().toIso8601String(),
    resumeSeconds: s.resumeTimeSeconds,
    durationSeconds: s.durationSeconds,
    oCount: s.oCounter,
    tagIds: <int>[for (final EntityRef t in s.tags) ?int.tryParse(t.id)],
    performerIds: <int>[
      for (final PerformerRef p in s.performers) ?int.tryParse(p.id),
    ],
    studioId: s.studio == null ? null : int.tryParse(s.studio!.id),
  );

  final String key;
  final int playCount;
  final String? lastPlayedAt;
  final double? resumeSeconds;
  final double? durationSeconds;
  final int oCount;
  final List<int> tagIds;
  final List<int> performerIds;
  final int? studioId;

  /// Started, not finished, and played within
  /// [ForYouTuning.resumeMaxAgeDays].
  bool inProgress(int nowMs) {
    final double? at = resumeSeconds;
    if (at == null || at <= 0) return false;
    final double? d = durationSeconds;
    if (d != null && d > 0 && at >= d * ForYouTuning.finishedFraction) {
      return false;
    }
    final String? last = lastPlayedAt;
    if (last == null) return true;
    final double? days = daysSince(last, nowMs);
    return days == null || days <= ForYouTuning.resumeMaxAgeDays;
  }

  /// The history row as a base-profile row (index not built yet).
  ProfileRow get profileRow => ProfileRow(
    tagIds: tagIds,
    performerIds: performerIds,
    studioId: studioId,
    lastPlayedAt: lastPlayedAt,
  );
}

/// What the player's "Up next" list is about (D45.5): the playing
/// scene's performers, studio and tags. A candidate sharing them ranks a
/// little higher, so Up next leans towards "more like this" while staying
/// the user's For you order. O(performers + tags) per candidate.
final class ForYouRelated {
  const ForYouRelated({
    this.performers = const <String>{},
    this.studio,
    this.tags = const <String>{},
  });

  /// The scene [s] as context.
  factory ForYouRelated.ofScene(SceneCard s) => ForYouRelated(
    performers: <String>{for (final PerformerRef p in s.performers) p.id},
    studio: s.studio?.id,
    tags: <String>{for (final EntityRef t in s.tags) t.id},
  );

  final Set<String> performers;
  final String? studio;
  final Set<String> tags;

  /// Score nudge for [p] (0 when it shares nothing).
  double boostOf(FeedPost p) {
    int perf = 0;
    for (final NamedRef r in p.performers) {
      if (performers.contains(r.id)) perf++;
    }
    int tag = 0;
    for (final NamedRef r in p.tags) {
      if (tags.contains(r.id)) tag++;
    }
    double v = 0;
    if (perf > 0) {
      v += ForYouTuning.relatedPerformerBoost * math.min(perf, 2) / 2;
    }
    if (studio != null && p.studio?.id == studio) {
      v += ForYouTuning.relatedStudioBoost;
    }
    if (tag > 0) v += ForYouTuning.relatedTagBoost * math.min(tag, 5) / 5;
    return v;
  }
}

/// Score adjustments for [consumer] over [candidates]. The Feed gets only
/// the session de-duplication ([others]), so with no other screen's picks
/// its ranking is untouched. O(C).
Map<String, double> forYouAdjustments({
  required ForYouConsumer consumer,
  required Iterable<FeedPost> candidates,
  required Set<String> likes,
  required Map<String, ForYouPlay> history,
  required Set<String> others,
  required int nowMs,
  ForYouRelated? related,
  double popularFactor = 1,
}) {
  final Map<String, double> out = <String, double>{};
  for (final FeedPost p in candidates) {
    final String key = p.key;
    double v = related?.boostOf(p) ?? 0;
    if (consumer != ForYouConsumer.feed) {
      if (likes.contains(key)) v += ForYouTuning.likedBoost;
      final ForYouPlay? h = history[key];
      if (h != null) {
        if (h.oCount > 0) {
          v +=
              ForYouTuning.oCountBoost *
              popularFactor *
              math.min(h.oCount, 5) /
              5;
        }
        if ((consumer == ForYouConsumer.home ||
                consumer == ForYouConsumer.homeRow) &&
            h.inProgress(nowMs)) {
          v += ForYouTuning.resumeBoost;
        }
      }
    }
    if (others.contains(key)) v -= ForYouTuning.dedupPenalty;
    if (v != 0) out[key] = v;
  }
  return out;
}

/// Interactions the random rate is computed from: the Feed's own count,
/// plus (Home, Reels) the played scenes up to
/// [ForYouTuning.historyInteractionCap].
int forYouInteractions(
  ForYouConsumer consumer,
  int feedInteractions,
  int historyCount,
) => consumer == ForYouConsumer.feed
    ? feedInteractions
    : feedInteractions +
          math.min(historyCount, ForYouTuning.historyInteractionCap);

/// The settings a screen ranks with (O-F31, D77 S1). Only the global
/// ranking knobs ([forYouGlobalSettingKeys]: discover / familiar, the
/// style and sliders) are shared. What each screen shows is its own: the
/// Feed's content type and mix, Home's videos / galleries and mix
/// (D76.1, [HomeForYouContent]), Reels scenes only.
FeedSettings forYouSettings(ForYouConsumer consumer, FeedSettings feed) =>
    switch (consumer) {
      ForYouConsumer.feed => feed,
      // The list is one kind, so the service has already forced the mode
      // and mix ([forYouHomeRowSettings]); the rest are Home's saved ones.
      ForYouConsumer.homeRow => feed,
      ForYouConsumer.home => feed.copyWith(
        filterMode: _homeMode(feed.homeForYou),
        sceneMix: feed.homeForYou.mix,
        galleryMix: 100 - feed.homeForYou.mix,
      ),
      ForYouConsumer.reels ||
      ForYouConsumer.player ||
      ForYouConsumer.pager => feed.copyWith(
        filterMode: FeedFilterMode.scenes,
        sceneMix: FeedSettings.defaults.sceneMix,
        galleryMix: FeedSettings.defaults.galleryMix,
      ),
    };

/// The settings a Home row sorted by For you ranks with: [feed] with the
/// mode and the scene / gallery mix forced to the row's one [kind] (the
/// list holds nothing else, so the mix must not starve it).
FeedSettings forYouHomeRowSettings(FeedSettings feed, FeedItemType kind) =>
    feed.copyWith(
      filterMode: kind == FeedItemType.scene
          ? FeedFilterMode.scenes
          : FeedFilterMode.galleries,
      sceneMix: kind == FeedItemType.scene ? 100 : 0,
      galleryMix: kind == FeedItemType.scene ? 0 : 100,
    );

FeedFilterMode _homeMode(HomeForYouContent c) => c.videos && c.galleries
    ? FeedFilterMode.all
    : c.videos
    ? FeedFilterMode.scenes
    : FeedFilterMode.galleries;

/// Keys of the saved settings that every "For you" screen shares (O-F22,
/// O-F31, D77 S1). Every other key (content type, mix, sort, playback) is
/// the Feed's own; `homeForYou` is Home's own.
const Set<String> forYouGlobalSettingKeys = <String>{
  'discoverVsFamiliar',
  'advancedWeights',
  'forYou',
};

/// Library coverage estimated from [posts] (index not built yet): the
/// share with tags, performers, a studio, a rating and play data.
DbState forYouCoverage(Iterable<FeedPost> posts, String stamp) {
  int n = 0, tags = 0, performers = 0, studios = 0, rated = 0, played = 0;
  for (final FeedPost p in posts) {
    n++;
    if (p.tags.isNotEmpty) tags++;
    if (p.performers.isNotEmpty) performers++;
    if (p.studio != null) studios++;
    if (p.rating100 != null) rated++;
    if ((p.playCount ?? 0) > 0) played++;
  }
  double share(int k) => n == 0 ? 0 : k / n;
  return DbState(
    tagCoverage: share(tags),
    performerCoverage: share(performers),
    studioCoverage: share(studios),
    ratingCoverage: share(rated),
    playDataCoverage: share(played),
    lastDetected: stamp,
  );
}

/// One ranking call of the shared engine, as the Feed engine's isolate
/// request. [others] are the other screens' top picks this session.
FeedRankRequest forYouRankRequest({
  required ForYouConsumer consumer,
  required List<FeedPost> candidates,
  required AffinityProfile profile,
  required DbState dbState,
  required SessionPrecomputed precomputed,
  required FeedSettings feedSettings,
  required int feedInteractions,
  required List<String> mehItems,
  required int seed,
  required int nowMs,
  required int pageSize,
  Set<String> likes = const <String>{},
  Map<String, ForYouPlay> history = const <String, ForYouPlay>{},
  Set<String> others = const <String>{},
  ForYouRelated? related,
  ForYouFavorites favorites = ForYouFavorites.none,
}) {
  final FeedSettings settings = forYouSettings(consumer, feedSettings);
  final ForYouAutoInputs auto = forYouAutoOf(
    dbState,
    favorites: favorites.count,
    oCountShare: forYouOCountShare(history.values),
    known: likes.length + history.length,
  );
  return FeedRankRequest(
    candidates: candidates,
    profile: profile,
    favorites: favorites,
    weights: computeWeights(dbState, settings, auto: auto),
    precomputed: precomputed,
    settings: settings,
    seed: seed,
    nowMs: nowMs,
    pageSize: pageSize,
    feedInteractions: forYouInteractions(
      consumer,
      feedInteractions,
      history.length,
    ),
    mehItems: mehItems,
    scoreAdjustments: forYouAdjustments(
      consumer: consumer,
      candidates: candidates,
      likes: likes,
      history: history,
      others: others,
      nowMs: nowMs,
      related: related,
      popularFactor: forYouSliderFactor(
        settings.forYou,
        ForYouSlider.popular,
        auto,
      ),
    ),
    avoidKeys: others,
  );
}

/// Share of [history] (played scenes) with an O-count: Popular's Auto.
double forYouOCountShare(Iterable<ForYouPlay> history) {
  int n = 0, o = 0;
  for (final ForYouPlay h in history) {
    n++;
    if (h.oCount > 0) o++;
  }
  return n == 0 ? 0 : o / n;
}

/// The app session's top picks per screen (session de-duplication).
/// Memory O(screens × [ForYouTuning.sessionCap]); every call O(keys).
class ForYouSession {
  final Map<ForYouConsumer, LinkedHashSet<String>> _picks =
      <ForYouConsumer, LinkedHashSet<String>>{};

  /// [consumer] shows [keys] at the top of a first page: the first
  /// [ForYouTuning.topPicks] of them become its top picks.
  void record(ForYouConsumer consumer, Iterable<String> keys) {
    final LinkedHashSet<String> set = _picks.putIfAbsent(
      consumer,
      LinkedHashSet<String>.new,
    );
    for (final String k in keys.take(ForYouTuning.topPicks)) {
      set.remove(k);
      set.add(k);
    }
    while (set.length > ForYouTuning.sessionCap) {
      set.remove(set.first);
    }
  }

  /// Top picks of [consumer] (oldest first).
  Set<String> picksOf(ForYouConsumer consumer) =>
      Set<String>.unmodifiable(_picks[consumer] ?? const <String>{});

  /// Top picks of every screen other than [consumer].
  Set<String> othersOf(ForYouConsumer consumer) => <String>{
    for (final MapEntry<ForYouConsumer, LinkedHashSet<String>> e
        in _picks.entries)
      if (e.key != consumer) ...e.value,
  };

  /// Forget everything (server switch).
  void clear() => _picks.clear();
}
