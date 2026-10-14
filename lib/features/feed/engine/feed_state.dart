/// Persisted Feed state: JSON shape, version migration, and the pure state
/// updates (spec §9.8, §11.2, §12; `AO:src/core/types.ts:2-58`,
/// `AO:src/core/sync.ts:45-83`).
library;

import 'dart:convert';

import 'feed_constants.dart';
import 'feed_feedback.dart';
import 'feed_math.dart';
import 'feed_models.dart';
import 'feed_settings.dart';

const Object _unset = Object();

/// Saved first-paint pages for the ranked ("smart") sort (spec §11.2).
final class ColdCacheRecord {
  const ColdCacheRecord({
    required this.signature,
    required this.indexVersion,
    required this.profileVersion,
    required this.createdAt,
    required this.pages,
    this.recentlyShownSnapshot = const [],
  });

  final String signature;

  /// `dbState.lastDetected` when the pages were made.
  final String indexVersion;

  /// Deliberate interaction count when the pages were made.
  final int profileVersion;

  /// ISO time the pages were made.
  final String createdAt;

  /// Up to two pages of light posts.
  final List<List<FeedPost>> pages;
  final List<String> recentlyShownSnapshot;

  Map<String, Object?> toJson() => {
        'signature': signature,
        'indexVersion': indexVersion,
        'profileVersion': profileVersion,
        'createdAt': createdAt,
        'pages': [
          for (final pg in pages) [for (final p in pg) p.toJson()],
        ],
        'recentlyShownSnapshot': recentlyShownSnapshot,
      };

  /// Null when the value is not a usable record.
  static ColdCacheRecord? fromJson(Object? v) {
    if (v is! Map) return null;
    try {
      final pages = v['pages'];
      return ColdCacheRecord(
        signature: v['signature'] is String ? v['signature'] as String : '',
        indexVersion: v['indexVersion'] is String ? v['indexVersion'] as String : '',
        profileVersion: jsonInt(v['profileVersion']) ?? 0,
        createdAt: v['createdAt'] is String ? v['createdAt'] as String : '',
        pages: pages is List
            ? [
                for (final pg in pages)
                  if (pg is List) [for (final p in pg) FeedPost.fromJson(p)],
              ]
            : const [],
        recentlyShownSnapshot: _stringList(v['recentlyShownSnapshot']),
      );
    } on FormatException {
      return null;
    }
  }
}

/// Session profile snapshot saved with the state (spec §8 step 6).
final class CachedProfile {
  const CachedProfile({
    required this.baseProfile,
    required this.precomputed,
    this.lastPlayTimestamp,
  });

  final AffinityProfile baseProfile;
  final SessionPrecomputed precomputed;
  final String? lastPlayTimestamp;

  Map<String, Object?> toJson() => {
        'baseProfile': baseProfile.toJson(),
        'precomputed': precomputed.toJson(),
        'lastPlayTimestamp': lastPlayTimestamp,
      };

  static CachedProfile? fromJson(Object? v) {
    if (v is! Map) return null;
    return CachedProfile(
      baseProfile: AffinityProfile.fromJson(v['baseProfile']),
      precomputed: SessionPrecomputed.fromJson(v['precomputed']),
      lastPlayTimestamp:
          v['lastPlayTimestamp'] is String ? v['lastPlayTimestamp'] as String : null,
    );
  }
}

/// The persisted Feed state (spec §12).
final class FeedAlgorithmState {
  const FeedAlgorithmState({
    this.version = FeedConstants.stateVersion,
    this.overlay = AffinityProfile.empty,
    this.feedInteractions = 0,
    this.recentlyShown = const [],
    this.likedItems = const [],
    this.mehItems = const [],
    this.cachedProfile,
    this.coldCache,
    this.lastUpdated,
    this.dbState,
    this.settings = FeedSettings.defaults,
    this.extras = const {},
  });

  /// A fresh state with default settings.
  static const FeedAlgorithmState initial = FeedAlgorithmState();

  final int version;

  /// Learned affinities (−1..1) nudged by interactions.
  final AffinityProfile overlay;

  /// Deliberate interaction count; drives the blend and the random share.
  final int feedInteractions;

  /// Last H shown item keys, oldest first.
  final List<String> recentlyShown;
  final List<String> likedItems;
  final List<String> mehItems;
  final CachedProfile? cachedProfile;
  final ColdCacheRecord? coldCache;
  final String? lastUpdated;
  final DbState? dbState;
  final FeedSettings settings;

  /// Top-level keys this version does not know, kept across load/save.
  final Map<String, Object?> extras;

  static const _known = {
    'version', 'overlay', 'feedInteractions', 'recentlyShown', 'likedItems',
    'mehItems', 'cachedProfile', 'coldCache', 'lastUpdated', 'dbState',
    'settings', 'likeEvidence',
  };

  FeedAlgorithmState copyWith({
    int? version,
    AffinityProfile? overlay,
    int? feedInteractions,
    List<String>? recentlyShown,
    List<String>? likedItems,
    List<String>? mehItems,
    Object? cachedProfile = _unset,
    Object? coldCache = _unset,
    Object? lastUpdated = _unset,
    Object? dbState = _unset,
    FeedSettings? settings,
    Map<String, Object?>? extras,
  }) =>
      FeedAlgorithmState(
        version: version ?? this.version,
        overlay: overlay ?? this.overlay,
        feedInteractions: feedInteractions ?? this.feedInteractions,
        recentlyShown: recentlyShown ?? this.recentlyShown,
        likedItems: likedItems ?? this.likedItems,
        mehItems: mehItems ?? this.mehItems,
        cachedProfile: identical(cachedProfile, _unset)
            ? this.cachedProfile
            : cachedProfile as CachedProfile?,
        coldCache:
            identical(coldCache, _unset) ? this.coldCache : coldCache as ColdCacheRecord?,
        lastUpdated:
            identical(lastUpdated, _unset) ? this.lastUpdated : lastUpdated as String?,
        dbState: identical(dbState, _unset) ? this.dbState : dbState as DbState?,
        settings: settings ?? this.settings,
        extras: extras ?? this.extras,
      );

  Map<String, Object?> toJson() => {
        'version': version,
        'overlay': overlay.toJson(),
        'feedInteractions': feedInteractions,
        'recentlyShown': recentlyShown,
        'likedItems': likedItems,
        'mehItems': mehItems,
        if (cachedProfile != null) 'cachedProfile': cachedProfile!.toJson(),
        if (coldCache != null) 'coldCache': coldCache!.toJson(),
        'lastUpdated': lastUpdated,
        'dbState': dbState?.toJson(),
        'settings': settings.toJson(),
        // D231: a top-level key (the add-on keeps those), absent while empty.
        if (!overlay.evidence.isEmpty)
          'likeEvidence': overlay.evidence.toJson(),
        ...extras,
      };
}

List<String> _stringList(Object? v) =>
    v is List ? [for (final e in v) if (e != null) e.toString()] : <String>[];

bool _jsTruthy(Object? v) =>
    v != null && v != false && v != 0 && v != '' && !(v is double && v.isNaN);

/// Bring any saved state up to version 3 (`AO:src/core/sync.ts:45-83`).
///
/// - Not an object, or a falsy `version` → defaults.
/// - Missing overlay maps → {}; missing `feedInteractions` → 0; non-list
///   `recentlyShown`/`likedItems`/`mehItems` → [].
/// - `likeEvidence` (D231) is read onto the overlay; missing (a state saved
///   before it existed) → none. The blend leaves every value that no
///   recorded action carried as it is, so older likes keep counting as
///   before.
/// - Missing `settings` → defaults. Missing individual settings take their
///   defaults (the typed model needs a value for each; the add-on would leave
///   them undefined).
/// - Version < 2: drop `settings.freshnessBoost`, `durationPreference`,
///   `newVsClassic` and `advancedWeights.unplayed/play/duration`.
/// - Version ≠ 3: drop `coldCache`.
/// - Unknown keys are kept, as in the add-on (the Kotlin port drops them).
FeedAlgorithmState migrateState(Object? raw) {
  if (raw is! Map || !_jsTruthy(raw['version'])) {
    return FeedAlgorithmState.initial;
  }
  final rawVersion = raw['version'];
  final double version = rawVersion is num
      ? rawVersion.toDouble()
      : (rawVersion is String ? double.tryParse(rawVersion) ?? double.nan : double.nan);

  final rawSettings = raw['settings'];
  var settings =
      _jsTruthy(rawSettings) ? FeedSettings.fromJson(rawSettings) : FeedSettings.defaults;
  if (version < 2) {
    final json = settings.toJson()
      ..remove('freshnessBoost')
      ..remove('durationPreference')
      ..remove('newVsClassic');
    json['advancedWeights'] = settings.advancedWeights.toJson()
      ..remove('unplayed')
      ..remove('play')
      ..remove('duration');
    settings = FeedSettings.fromJson(json);
  }

  final dropCold = version != FeedConstants.stateVersion;
  return FeedAlgorithmState(
    version: FeedConstants.stateVersion,
    overlay: AffinityProfile.fromJson(raw['overlay'])
        .withEvidence(LikeEvidence.fromJson(raw['likeEvidence'])),
    feedInteractions: jsonInt(raw['feedInteractions']) ?? 0,
    recentlyShown: _stringList(raw['recentlyShown']),
    likedItems: _stringList(raw['likedItems']),
    mehItems: _stringList(raw['mehItems']),
    cachedProfile: CachedProfile.fromJson(raw['cachedProfile']),
    coldCache: dropCold ? null : ColdCacheRecord.fromJson(raw['coldCache']),
    lastUpdated: raw['lastUpdated'] is String ? raw['lastUpdated'] as String : null,
    dbState: DbState.fromJson(raw['dbState']),
    settings: settings,
    extras: {
      for (final e in raw.entries)
        if (!FeedAlgorithmState._known.contains(e.key)) e.key.toString(): e.value,
    },
  );
}

/// State JSON text for the `algorithmState` key.
String encodeState(FeedAlgorithmState state) => jsJsonEncode(state.toJson());

/// Parse saved JSON text and migrate it; null or unparseable → defaults.
FeedAlgorithmState decodeState(String? json) {
  if (json == null || json.isEmpty) return FeedAlgorithmState.initial;
  try {
    return migrateState(jsonDecode(json));
  } on FormatException {
    return FeedAlgorithmState.initial;
  }
}

/// Append a committed page's item keys to the shown history, keeping the last
/// `maxRecentlyShown || 500` (`AO:src/features/algorithm/engine.ts:257-273`).
/// This is the only writer of the history during normal paging. An empty page
/// changes nothing. O(H + page) time.
FeedAlgorithmState commitPage(FeedAlgorithmState state, List<String> shownIds) {
  if (shownIds.isEmpty) return state;
  return state.copyWith(
    recentlyShown: jsSliceFromEnd(
        [...state.recentlyShown, ...shownIds], state.settings.historyCap),
  );
}

/// Add keys painted from a cache to the shown history: duplicates removed
/// keeping the first occurrence, then the last `maxRecentlyShown || 500` kept
/// (`AO:src/features/feed/FeedPage.tsx:29-35`; follows the add-on cap, not the
/// Kotlin port's fixed 500, DIVERGENCES D19).
FeedAlgorithmState seedRecentlyShown(FeedAlgorithmState state, List<String> ids) {
  if (ids.isEmpty) return state;
  final merged = <String>{...state.recentlyShown, ...ids}.toList();
  return state.copyWith(
      recentlyShown: jsSliceFromEnd(merged, state.settings.historyCap));
}

/// Reset All: overlay cleared, interactions 0, history cleared, settings
/// defaults; likes, mehs and every other field kept
/// (`AO:src/features/settings/SettingsPanel.tsx:50-66`; the Kotlin port's
/// "keep only likes/mehs" is not followed, DIVERGENCES D31).
FeedAlgorithmState resetAll(FeedAlgorithmState state) => state.copyWith(
      overlay: AffinityProfile.empty,
      feedInteractions: 0,
      recentlyShown: const [],
      settings: FeedSettings.defaults,
    );

/// Result of [persistSettings]: the saved state and the live settings copy.
final class SettingsUpdate {
  const SettingsUpdate(this.state, this.liveSettings);
  final FeedAlgorithmState state;
  final FeedSettings liveSettings;
}

/// Merge [partial] into the saved state's settings and return the same
/// settings as the live copy. No state yet → null (nothing changes)
/// (`AO:src/core/settings.ts:7-15`).
SettingsUpdate? persistSettings(
    FeedAlgorithmState? state, Map<String, Object?> partial) {
  if (state == null) return null;
  final merged = state.settings.merge(partial);
  var next = state.copyWith(settings: merged);
  // D77: learning resumed — what was saved while paused counts now.
  if (state.settings.forYou.paused && !merged.forYou.paused) {
    next = drainPausedSignals(next);
  }
  return SettingsUpdate(next, merged);
}

/// Build the cold-cache record from produced pages: only for the ranked sort;
/// empty pages dropped; posts made light; null when nothing is left
/// (`AO:src/features/algorithm/coldCache.ts:62-91`).
ColdCacheRecord? buildColdCacheRecord({
  required FeedAlgorithmState state,
  required List<List<FeedPost>> pages,
  required List<String> shownIds,
  required String signature,
  required int nowMs,
}) {
  final sort = state.settings.sortValue.isEmpty ? 'smart' : state.settings.sortValue;
  if (sort != 'smart') return null;
  final full = [for (final pg in pages) if (pg.isNotEmpty) pg];
  if (full.isEmpty) return null;
  return ColdCacheRecord(
    signature: signature,
    indexVersion: state.dbState?.lastDetected ?? '',
    profileVersion: state.feedInteractions,
    createdAt: isoFromMs(nowMs),
    pages: [
      for (final pg in full) [for (final p in pg) p.light()],
    ],
    recentlyShownSnapshot: shownIds,
  );
}
