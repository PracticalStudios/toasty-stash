/// Play-rate aggregate of the Feed index (spec §7.2), split out of
/// `feed_index_store.dart` (size rule).
library;

import '../engine/feed_engine.dart';

/// Play-rate numbers computed from the index (spec §7.2).
class FeedPrecomputedAggregate {
  const FeedPrecomputedAggregate({
    this.totalScenes = 0,
    this.scenesPlayed = 0,
    this.maxPlayCount = 1,
    this.totalPlayDuration = 0,
    this.basePlayRate = 0,
    this.tagPlayRates = const <String, double>{},
    this.performerPlayRates = const <String, double>{},
    this.studioPlayRates = const <String, double>{},
    this.shares = LibraryShares.none,
  });

  final int totalScenes;
  final int scenesPlayed;
  final int maxPlayCount;
  final double totalPlayDuration;
  final double basePlayRate;
  final Map<String, double> tagPlayRates;

  /// The same rate per performer and per studio on a played scene (D231: the
  /// blend reads them to tell a taste from an entity on most scenes).
  final Map<String, double> performerPlayRates;
  final Map<String, double> studioPlayRates;

  /// How common the common tags, performers and studios are (D231: the
  /// blend reads them to tell what the likes single out).
  final LibraryShares shares;

  Map<String, Object?> toJson() => <String, Object?>{
    'totalScenes': totalScenes,
    'scenesPlayed': scenesPlayed,
    'maxPlayCount': maxPlayCount,
    'totalPlayDuration': totalPlayDuration,
    'basePlayRate': basePlayRate,
    'tagPlayRates': tagPlayRates,
    'performerPlayRates': performerPlayRates,
    'studioPlayRates': studioPlayRates,
    'tagShares': shares.tags,
    'performerShares': shares.performers,
    'studioShares': shares.studios,
  };

  static FeedPrecomputedAggregate fromJson(Map<String, Object?> j) =>
      FeedPrecomputedAggregate(
        totalScenes: jsonInt(j['totalScenes']) ?? 0,
        scenesPlayed: jsonInt(j['scenesPlayed']) ?? 0,
        maxPlayCount: jsonInt(j['maxPlayCount']) ?? 1,
        totalPlayDuration: jsonDouble(j['totalPlayDuration']) ?? 0,
        basePlayRate: jsonDouble(j['basePlayRate']) ?? 0,
        tagPlayRates: <String, double>{
          if (j['tagPlayRates'] case final Map<String, Object?> m)
            for (final MapEntry<String, Object?> e in m.entries)
              if (e.value is num) e.key: (e.value! as num).toDouble(),
        },
        performerPlayRates: _rates(j['performerPlayRates']),
        studioPlayRates: _rates(j['studioPlayRates']),
        shares: LibraryShares(
          tags: _rates(j['tagShares']),
          performers: _rates(j['performerShares']),
          studios: _rates(j['studioShares']),
        ),
      );
}

Map<String, double> _rates(Object? v) => <String, double>{
  if (v case final Map<String, Object?> m)
    for (final MapEntry<String, Object?> e in m.entries)
      if (e.value is num) e.key: (e.value! as num).toDouble(),
};
