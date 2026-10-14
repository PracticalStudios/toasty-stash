/// Feed settings (spec §12, `AO:src/core/types.ts:71-97`, defaults
/// `AO:src/core/constants.ts:35-55`).
library;

import 'feed_constants.dart';
import 'feed_knobs.dart';
import 'feed_math.dart';

/// Which item types the feed shows.
enum FeedFilterMode {
  all,
  scenes,
  galleries;

  static FeedFilterMode parse(Object? v) => switch (v) {
        'scenes' => FeedFilterMode.scenes,
        'galleries' => FeedFilterMode.galleries,
        _ => FeedFilterMode.all,
      };
}

/// Optional per-signal slider overrides, 0–100 (50 = no change); null means
/// "auto". Freshness has no override (spec §9.6).
final class AdvancedWeights {
  const AdvancedWeights({
    this.performer,
    this.tag,
    this.studio,
    this.recency,
    this.extras = const {},
  });

  final double? performer;
  final double? tag;
  final double? studio;
  final double? recency;

  /// Keys this version does not know, kept so a save does not lose them
  /// (the add-on keeps every key it reads).
  final Map<String, Object?> extras;

  static const _known = {'performer', 'tag', 'studio', 'recency'};

  AdvancedWeights copyWith({
    Object? performer = _unset,
    Object? tag = _unset,
    Object? studio = _unset,
    Object? recency = _unset,
    Map<String, Object?>? extras,
  }) =>
      AdvancedWeights(
        performer: identical(performer, _unset) ? this.performer : performer as double?,
        tag: identical(tag, _unset) ? this.tag : tag as double?,
        studio: identical(studio, _unset) ? this.studio : studio as double?,
        recency: identical(recency, _unset) ? this.recency : recency as double?,
        extras: extras ?? this.extras,
      );

  Map<String, Object?> toJson() => {
        'performer': performer,
        'tag': tag,
        'studio': studio,
        'recency': recency,
        ...extras,
      };

  static AdvancedWeights fromJson(Object? v) {
    if (v is! Map) return const AdvancedWeights();
    return AdvancedWeights(
      performer: jsonDouble(v['performer']),
      tag: jsonDouble(v['tag']),
      studio: jsonDouble(v['studio']),
      recency: jsonDouble(v['recency']),
      extras: {
        for (final e in v.entries)
          if (!_known.contains(e.key)) e.key.toString(): e.value,
      },
    );
  }
}

const Object _unset = Object();

/// User settings. Missing keys in saved JSON take the defaults below.
final class FeedSettings {
  const FeedSettings({
    this.discoverVsFamiliar = 50,
    this.sceneMix = 50,
    this.galleryMix = 50,
    this.advancedWeights = const AdvancedWeights(),
    this.maxRecentlyShown = FeedConstants.maxRecentlyShownDefault,
    this.zoom = 600,
    this.filterMode = FeedFilterMode.all,
    this.sortValue = 'smart',
    this.galleryMinImages = FeedConstants.defaultGalleryMinImages,
    this.volume = 0.1,
    this.playbackSpeed = 1,
    this.theaterSlideshowDelay = 5,
    this.theaterFullRes = false,
    this.theaterSortBy = 'path',
    this.theaterSortDir = 'asc',
    // 0: "by device" (D99.6A, owner: 6 on phones, 9 on tablets; see
    // resolvedGridSize). A size the user picked is kept as picked.
    this.gridSize = 0,
    this.forYou = ForYouKnobs.defaults,
    this.homeForYou = HomeForYouContent.defaults,
    this.extras = const {},
  });

  static const FeedSettings defaults = FeedSettings();

  /// 0 = more of what I like, 100 = more surprises.
  final double discoverVsFamiliar;
  final double sceneMix;
  final double galleryMix;
  final AdvancedWeights advancedWeights;
  final int maxRecentlyShown;
  final double zoom;
  final FeedFilterMode filterMode;
  final String sortValue;
  final int galleryMinImages;
  final double volume;
  final double playbackSpeed;
  final double theaterSlideshowDelay;
  final bool theaterFullRes;
  final String theaterSortBy;
  final String theaterSortDir;
  final int gridSize;

  /// The shared "For you" knobs (D77): style, sliders, learning speed.
  final ForYouKnobs forYou;

  /// What Home's For you shows (D76.1).
  final HomeForYouContent homeForYou;

  /// Unknown keys, kept across load/save (the add-on keeps every key).
  final Map<String, Object?> extras;

  static const _known = {
    'discoverVsFamiliar', 'sceneMix', 'galleryMix', 'advancedWeights',
    'maxRecentlyShown', 'zoom', 'filterMode', 'sortValue', 'galleryMinImages',
    'volume', 'playbackSpeed', 'theaterSlideshowDelay',
    'theaterFullRes', 'theaterSortBy', 'theaterSortDir', 'gridSize',
    _gridSizeVersionKey,
    'forYou', 'homeForYou',
  };

  Map<String, Object?> toJson() => {
        'discoverVsFamiliar': discoverVsFamiliar,
        'sceneMix': sceneMix,
        'galleryMix': galleryMix,
        'advancedWeights': advancedWeights.toJson(),
        'maxRecentlyShown': maxRecentlyShown,
        'zoom': zoom,
        'filterMode': filterMode.name,
        'sortValue': sortValue,
        'galleryMinImages': galleryMinImages,
        'volume': volume,
        'playbackSpeed': playbackSpeed,
        'theaterSlideshowDelay': theaterSlideshowDelay,
        'theaterFullRes': theaterFullRes,
        'theaterSortBy': theaterSortBy,
        'theaterSortDir': theaterSortDir,
        'gridSize': gridSize,
        // D99 r1 P2-4: the one-time grid-size migration below has run.
        _gridSizeVersionKey: gridSizeVersion,
        'forYou': forYou.toJson(),
        'homeForYou': homeForYou.toJson(),
        ...extras,
      };

  /// Marks saved settings whose grid size went through the D99 r1 P2-4
  /// migration (written with every save from then on).
  static const String _gridSizeVersionKey = 'gridSizeVersion';
  static const int gridSizeVersion = 1;

  /// D99 r1 P2-4 (owner: "a grid of 6 by default on phones and 9 on
  /// tablets"): the settings were always saved whole, so a 9 saved before
  /// the migration is the old default, not a pick: it becomes "by device"
  /// (0), once. A 9 saved after it (the marker is there) is kept. Other
  /// sizes (4, 6, 12) always stay as picked.
  static int _gridSizeOf(Map<dynamic, dynamic> v) {
    final int? stored = jsonInt(v['gridSize']);
    if (stored == null) return defaults.gridSize;
    final bool migrated = jsonInt(v[_gridSizeVersionKey]) == gridSizeVersion;
    return !migrated && stored == 9 ? 0 : stored;
  }

  static FeedSettings fromJson(Object? v) {
    if (v is! Map) return defaults;
    const d = defaults;
    String str(String k, String fallback) =>
        v[k] is String ? v[k] as String : fallback;
    final double discover =
        jsonDouble(v['discoverVsFamiliar']) ?? d.discoverVsFamiliar;
    final AdvancedWeights advanced = v.containsKey('advancedWeights')
        ? AdvancedWeights.fromJson(v['advancedWeights'])
        : d.advancedWeights;
    return FeedSettings(
      discoverVsFamiliar: discover,
      sceneMix: jsonDouble(v['sceneMix']) ?? d.sceneMix,
      galleryMix: jsonDouble(v['galleryMix']) ?? d.galleryMix,
      advancedWeights: advanced,
      maxRecentlyShown: jsonInt(v['maxRecentlyShown']) ?? d.maxRecentlyShown,
      zoom: jsonDouble(v['zoom']) ?? d.zoom,
      filterMode: v.containsKey('filterMode')
          ? FeedFilterMode.parse(v['filterMode'])
          : d.filterMode,
      sortValue: str('sortValue', d.sortValue),
      galleryMinImages: jsonInt(v['galleryMinImages']) ?? d.galleryMinImages,
      volume: jsonDouble(v['volume']) ?? d.volume,
      playbackSpeed: jsonDouble(v['playbackSpeed']) ?? d.playbackSpeed,
      theaterSlideshowDelay:
          jsonDouble(v['theaterSlideshowDelay']) ?? d.theaterSlideshowDelay,
      theaterFullRes:
          v['theaterFullRes'] is bool ? v['theaterFullRes'] as bool : d.theaterFullRes,
      theaterSortBy: str('theaterSortBy', d.theaterSortBy),
      theaterSortDir: str('theaterSortDir', d.theaterSortDir),
      gridSize: _gridSizeOf(v),
      // Saved before D77: the old advanced weights become the closest
      // slider stops (or Auto); the old values stay saved, unused.
      forYou: v.containsKey('forYou')
          ? ForYouKnobs.fromJson(v['forYou'], discover: discover)
          : ForYouKnobs.fromAdvanced(
              performer: advanced.performer,
              tag: advanced.tag,
              studio: advanced.studio,
              recency: advanced.recency,
              discover: discover,
            ),
      homeForYou: HomeForYouContent.fromJson(v['homeForYou']),
      extras: {
        for (final e in v.entries)
          if (!_known.contains(e.key)) e.key.toString(): e.value,
      },
    );
  }

  /// `{...settings, ...partial}`: the keys in [partial] replace these
  /// settings' values (`AO:src/core/settings.ts:7-15`).
  FeedSettings merge(Map<String, Object?> partial) =>
      fromJson({...toJson(), ...partial});

  FeedSettings copyWith({
    double? discoverVsFamiliar,
    double? sceneMix,
    double? galleryMix,
    AdvancedWeights? advancedWeights,
    int? maxRecentlyShown,
    FeedFilterMode? filterMode,
    String? sortValue,
    int? galleryMinImages,
    ForYouKnobs? forYou,
    HomeForYouContent? homeForYou,
  }) =>
      FeedSettings(
        discoverVsFamiliar: discoverVsFamiliar ?? this.discoverVsFamiliar,
        sceneMix: sceneMix ?? this.sceneMix,
        galleryMix: galleryMix ?? this.galleryMix,
        advancedWeights: advancedWeights ?? this.advancedWeights,
        maxRecentlyShown: maxRecentlyShown ?? this.maxRecentlyShown,
        zoom: zoom,
        filterMode: filterMode ?? this.filterMode,
        sortValue: sortValue ?? this.sortValue,
        galleryMinImages: galleryMinImages ?? this.galleryMinImages,
        volume: volume,
        playbackSpeed: playbackSpeed,
        theaterSlideshowDelay: theaterSlideshowDelay,
        theaterFullRes: theaterFullRes,
        theaterSortBy: theaterSortBy,
        theaterSortDir: theaterSortDir,
        gridSize: gridSize,
        forYou: forYou ?? this.forYou,
        homeForYou: homeForYou ?? this.homeForYou,
        extras: extras,
      );

  /// History cap used when committing pages: `maxRecentlyShown || 500`
  /// (`AO:src/features/algorithm/engine.ts:257-273`).
  int get historyCap =>
      maxRecentlyShown != 0 ? maxRecentlyShown : FeedConstants.maxRecentlyShownDefault;
}
