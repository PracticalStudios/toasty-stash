/// Plain data types for the Feed engine (`AO:src/core/types.ts`).
///
/// All types are immutable plain data with no closures, so they can be sent
/// to another isolate unchanged.
library;

import 'feed_math.dart';

/// Kind of feed item. The item key is `"<name>-<id>"`, e.g. `scene-12`
/// (`AO:src/features/algorithm/selection.ts:187-189`).
enum FeedItemType {
  scene,
  gallery;

  static FeedItemType? tryParse(Object? v) => switch (v) {
        'scene' => FeedItemType.scene,
        'gallery' => FeedItemType.gallery,
        _ => null,
      };
}

/// Item key `"<type>-<id>"`.
String feedItemKey(FeedItemType type, String id) => '${type.name}-$id';

/// An id + display name pair (studio, performer, or tag).
final class NamedRef {
  const NamedRef(this.id, [this.name = '']);

  final String id;
  final String name;

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  static NamedRef? fromJson(Object? v) {
    if (v is! Map) return null;
    final id = v['id'];
    if (id == null) return null;
    final name = v['name'];
    return NamedRef(id.toString(), name is String ? name : '');
  }

  @override
  bool operator ==(Object other) =>
      other is NamedRef && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// A feed item (scene or gallery): the scoring fields plus the light display
/// fields kept by cached pages (`AO:src/core/types.ts:190-210`).
final class FeedPost {
  const FeedPost({
    required this.type,
    required this.id,
    this.title = '',
    this.studio,
    this.performers = const [],
    this.tags = const [],
    this.createdAt = '',
    this.playCount,
    this.lastPlayedAt,
    this.duration,
    this.rating100,
    this.aspectRatio,
    this.imageCount,
    this.streamUrl,
    this.screenshotUrl,
    this.coverUrl,
    this.previewUrl,
  });

  final FeedItemType type;
  final String id;
  final String title;
  final NamedRef? studio;
  final List<NamedRef> performers;
  final List<NamedRef> tags;
  final String createdAt;
  final int? playCount;
  final String? lastPlayedAt;
  final double? duration;
  final int? rating100;
  final double? aspectRatio;
  final int? imageCount;
  final String? streamUrl;
  final String? screenshotUrl;
  final String? coverUrl;
  final String? previewUrl;

  /// `"<type>-<id>"`.
  String get key => feedItemKey(type, id);

  /// The "light" copy stored in caches: every media URL removed
  /// (`AO:src/features/algorithm/instantCache.ts:32-52`).
  FeedPost light() => FeedPost(
        type: type,
        id: id,
        title: title,
        studio: studio,
        performers: performers,
        tags: tags,
        createdAt: createdAt,
        playCount: playCount,
        lastPlayedAt: lastPlayedAt,
        duration: duration,
        rating100: rating100,
        aspectRatio: aspectRatio,
        imageCount: imageCount,
      );

  Map<String, Object?> toJson() => {
        'type': type.name,
        'id': id,
        'title': title,
        'studio': studio?.toJson(),
        'performers': [for (final p in performers) p.toJson()],
        'tags': [for (final t in tags) t.toJson()],
        'createdAt': createdAt,
        if (playCount != null) 'playCount': playCount,
        if (lastPlayedAt != null) 'lastPlayedAt': lastPlayedAt,
        if (duration != null) 'duration': duration,
        if (rating100 != null) 'rating100': rating100,
        if (aspectRatio != null) 'aspectRatio': aspectRatio,
        if (imageCount != null) 'imageCount': imageCount,
        'streamUrl': streamUrl,
        'screenshotUrl': screenshotUrl,
        'coverUrl': coverUrl,
        'previewUrl': previewUrl,
      };

  /// Decode a post; throws [FormatException] when the type or id is missing.
  static FeedPost fromJson(Object? v) {
    if (v is! Map) throw const FormatException('post is not an object');
    final type = FeedItemType.tryParse(v['type']);
    final id = v['id'];
    if (type == null || id == null) {
      throw const FormatException('post needs a type and an id');
    }
    List<NamedRef> refs(Object? list) => list is List
        ? [for (final e in list) ?NamedRef.fromJson(e)]
        : const [];
    String? str(Object? s) => s is String ? s : null;
    return FeedPost(
      type: type,
      id: id.toString(),
      title: str(v['title']) ?? '',
      studio: NamedRef.fromJson(v['studio']),
      performers: refs(v['performers']),
      tags: refs(v['tags']),
      createdAt: str(v['createdAt']) ?? '',
      playCount: jsonInt(v['playCount']),
      lastPlayedAt: str(v['lastPlayedAt']),
      duration: jsonDouble(v['duration']),
      rating100: jsonInt(v['rating100']),
      aspectRatio: jsonDouble(v['aspectRatio']),
      imageCount: jsonInt(v['imageCount']),
      streamUrl: str(v['streamUrl']),
      screenshotUrl: str(v['screenshotUrl']),
      coverUrl: str(v['coverUrl']),
      previewUrl: str(v['previewUrl']),
    );
  }
}

/// Tag / performer / studio affinity maps (id → value). Used for the base
/// profile (0..1), the learned overlay (−1..1), and the blended profile (−1..1).
final class AffinityProfile {
  const AffinityProfile({
    this.tagAffinities = const {},
    this.performerAffinities = const {},
    this.studioAffinities = const {},
  });

  static const AffinityProfile empty = AffinityProfile();

  final Map<String, double> tagAffinities;
  final Map<String, double> performerAffinities;
  final Map<String, double> studioAffinities;

  bool get isEmpty =>
      tagAffinities.isEmpty &&
      performerAffinities.isEmpty &&
      studioAffinities.isEmpty;

  Map<String, Object?> toJson() => {
        'tagAffinities': tagAffinities,
        'performerAffinities': performerAffinities,
        'studioAffinities': studioAffinities,
      };

  /// Missing or malformed maps read as empty; non-numeric values are skipped.
  static AffinityProfile fromJson(Object? v) {
    if (v is! Map) return empty;
    return AffinityProfile(
      tagAffinities: _numMap(v['tagAffinities']),
      performerAffinities: _numMap(v['performerAffinities']),
      studioAffinities: _numMap(v['studioAffinities']),
    );
  }
}

Map<String, double> _numMap(Object? v) {
  if (v is! Map) return {};
  return {
    for (final e in v.entries)
      if (e.value is num) e.key.toString(): (e.value as num).toDouble(),
  };
}

/// Session-only numbers computed at session start (`types.ts:152-158`).
final class SessionPrecomputed {
  const SessionPrecomputed({
    this.tagLifts = const {},
    this.maxTagLift = 1,
    this.basePlayRate = 0,
    this.sessionSeed = 0,
  });

  /// Tag id → play-rate lift (how much more often scenes with the tag are
  /// played than scenes overall).
  final Map<String, double> tagLifts;
  final double maxTagLift;
  final double basePlayRate;
  final int sessionSeed;

  Map<String, Object?> toJson() => {
        'tagLifts': tagLifts,
        'maxTagLift': maxTagLift,
        'basePlayRate': basePlayRate,
        'sessionSeed': sessionSeed,
      };

  static SessionPrecomputed fromJson(Object? v) {
    if (v is! Map) return const SessionPrecomputed();
    return SessionPrecomputed(
      tagLifts: _numMap(v['tagLifts']),
      maxTagLift: jsonDouble(v['maxTagLift']) ?? 1,
      basePlayRate: jsonDouble(v['basePlayRate']) ?? 0,
      sessionSeed: jsonInt(v['sessionSeed']) ?? 0,
    );
  }
}

/// Library metadata coverage, each 0..1 (`types.ts:61-68`, spec §7.1).
final class DbState {
  const DbState({
    this.tagCoverage = 0,
    this.ratingCoverage = 0,
    this.performerCoverage = 0,
    this.studioCoverage = 0,
    this.playDataCoverage = 0,
    this.lastDetected = '',
  });

  final double tagCoverage;
  final double ratingCoverage;
  final double performerCoverage;
  final double studioCoverage;
  final double playDataCoverage;

  /// When coverage was measured; doubles as the cache "index version".
  final String lastDetected;

  Map<String, Object?> toJson() => {
        'tagCoverage': tagCoverage,
        'ratingCoverage': ratingCoverage,
        'performerCoverage': performerCoverage,
        'studioCoverage': studioCoverage,
        'playDataCoverage': playDataCoverage,
        'lastDetected': lastDetected,
      };

  static DbState? fromJson(Object? v) {
    if (v is! Map) return null;
    return DbState(
      tagCoverage: jsonDouble(v['tagCoverage']) ?? 0,
      ratingCoverage: jsonDouble(v['ratingCoverage']) ?? 0,
      performerCoverage: jsonDouble(v['performerCoverage']) ?? 0,
      studioCoverage: jsonDouble(v['studioCoverage']) ?? 0,
      playDataCoverage: jsonDouble(v['playDataCoverage']) ?? 0,
      lastDetected: v['lastDetected'] is String ? v['lastDetected'] as String : '',
    );
  }
}

/// The five signal weights; they sum to 1 (`types.ts:127-134`). The
/// D77 sliders add three more on top of them ([favorite], [unwatched],
/// [rating]; 0 unless a slider or Auto turns them on), outside that sum.
final class SignalWeights {
  const SignalWeights({
    required this.performer,
    required this.tag,
    required this.studio,
    required this.recency,
    required this.freshness,
    this.favorite = 0,
    this.unwatched = 0,
    this.rating = 0,
  });

  final double performer;
  final double tag;
  final double studio;
  final double recency;
  final double freshness;
  final double favorite;
  final double unwatched;
  final double rating;

  /// Sum of the five normalized signals (the add-on's weights).
  double get sum => performer + tag + studio + recency + freshness;

  SignalWeights withExtras({
    double favorite = 0,
    double unwatched = 0,
    double rating = 0,
  }) => SignalWeights(
    performer: performer,
    tag: tag,
    studio: studio,
    recency: recency,
    freshness: freshness,
    favorite: favorite,
    unwatched: unwatched,
    rating: rating,
  );
}

/// The user's favorite performers, studios and tags (ids), read once per
/// session: the Favorites slider's signal. Plain data (sendable).
final class ForYouFavorites {
  const ForYouFavorites({
    this.performers = const {},
    this.studios = const {},
    this.tags = const {},
  });

  static const ForYouFavorites none = ForYouFavorites();

  final Set<String> performers;
  final Set<String> studios;
  final Set<String> tags;

  int get count => performers.length + studios.length + tags.length;
  bool get isEmpty => count == 0;
}

/// One played scene from the index, used to build the base profile
/// (`AO:feed-backend.py:2163-2207`).
final class ProfileRow {
  const ProfileRow({
    this.tagIds = const [],
    this.performerIds = const [],
    this.studioId,
    this.lastPlayedAt,
  });

  final List<int> tagIds;
  final List<int> performerIds;
  final int? studioId;
  final String? lastPlayedAt;
}

/// A raw candidate row from the index (`types.ts:242-263`).
final class IndexCandidate {
  const IndexCandidate({
    required this.type,
    required this.id,
    this.title = '',
    this.studioId,
    this.studioName,
    this.rating,
    this.playCount = 0,
    this.lastPlayedAt,
    this.createdAt = '',
    this.duration = 0,
    this.performerIds = const [],
    this.performerNames = const [],
    this.tagIds = const [],
    this.tagNames = const [],
    this.imageCount,
  });

  final FeedItemType type;
  final int id;
  final String title;
  final int? studioId;
  final String? studioName;
  final int? rating;
  final int playCount;
  final String? lastPlayedAt;
  final String createdAt;
  final double duration;
  final List<int> performerIds;
  final List<String> performerNames;
  final List<int> tagIds;
  final List<String> tagNames;
  final int? imageCount;

  /// Scoring post: ids as strings, studio only when its id is non-zero,
  /// names zipped with ids (missing name → ""), all URLs null
  /// (`AO:src/features/algorithm/candidates.ts:76-94`).
  FeedPost toScoringPost() {
    final sid = studioId;
    return FeedPost(
      type: type,
      id: id.toString(),
      title: title,
      studio: sid != null && sid != 0 ? NamedRef('$sid', studioName ?? '') : null,
      performers: [
        for (var i = 0; i < performerIds.length; i++)
          NamedRef('${performerIds[i]}',
              i < performerNames.length ? performerNames[i] : ''),
      ],
      tags: [
        for (var i = 0; i < tagIds.length; i++)
          NamedRef('${tagIds[i]}', i < tagNames.length ? tagNames[i] : ''),
      ],
      createdAt: createdAt,
      playCount: playCount,
      lastPlayedAt: lastPlayedAt,
      duration: duration,
      rating100: rating,
      imageCount: imageCount,
    );
  }
}
