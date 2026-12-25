import '../../browse/domain/browse_filter_domain.dart';
import 'reels_picks.dart';
import 'reels_quick_filters.dart';
import 'reels_sort.dart';

/// Reels settings kept on disk (REELS-PORT-SPEC §7, changed by D17).
///
/// Kotlin store: shared preferences file `reels_prefs`
/// (`ReelsViewModel.kt:76`), keys `:265-269`, read once at start
/// (`:94-112`), written in full on every sort, filter, loop or auto-advance
/// change (`:114-123`).
///
/// D17 fix 1: Kotlin stored only the filter NAME, so a restart queried all
/// scenes under the saved name. The saved-filter id and the filter's
/// criteria (saved `object_filter` JSON text) are now stored too, so the
/// restored query matches the name shown. Stores written before D17 still
/// read: [isLegacyNameOnly] tells the controller to look the name up among
/// the server's saved filters, or fall back to all scenes.
class ReelsPrefs {
  const ReelsPrefs({
    this.sort = ReelsSort.initial,
    this.loop = true,
    this.autoAdvance = true,
    this.fillScreen = false,
    this.hideControls = true,
    this.filterName,
    this.filterId,
    this.filterCriteriaJson,
    this.picks = ReelsPicks.none,
    this.migratedQuickFilters = false,
    this.volume = defaultVolume,
    this.muted = false,
  });

  static const String storeName = 'reels_prefs';
  static const String keySort = 'reels_sort';
  static const String keySortDir = 'reels_sort_dir';
  static const String keyLoop = 'reels_loop';
  static const String keyAutoAdvance = 'reels_auto_advance';

  /// D90 2a/2b: videos fill the screen edge to edge (on) or are fitted
  /// between the status bar and the bottom bar with even margins (off,
  /// the default).
  static const String keyFillScreen = 'reels_fill_screen';

  /// D263: the controls leave while a reel is watched (on, the default).
  static const String keyHideControls = 'reels_hide_controls';
  static const String keyFilterName = 'reels_filter_name';

  /// Saved-filter id of the current filter (D17; null when the filter did
  /// not come from a saved filter).
  static const String keyFilterId = 'reels_filter_id';

  /// Criteria of the current filter as saved `object_filter` JSON text
  /// (D17; `{}` for all scenes).
  static const String keyFilterCriteria = 'reels_filter_criteria';

  /// The D85.2 quick filters (gone since D253 Q2 A): read once to move
  /// the toggles that were on into their rows, then removed by the next
  /// write ([toStored] writes null). Nothing else reads them.
  static const String keyQuickFilters = 'reels_quick_filters';
  static const String keyQuickHidden = 'reels_quick_hidden';
  static const String keyQuickDefaults = 'reels_quick_defaults';
  static const String keyQuickShortSeconds = 'reels_quick_short_seconds';
  static const String keyQuickRecentDays = 'reels_quick_recent_days';

  /// What the Filter window narrows by (D197, D229, D253) as JSON text;
  /// absent when nothing is set.
  static const String keyPicks = 'reels_picks';

  /// Saved filters pinned to the quick-filter row (D229; gone with the
  /// quick filters, D253 Q2 A). Removed by the next write.
  static const String keyPins = 'reels_pinned_filters';

  /// Reels' own volume, [minVolume]..1: the last level that was not
  /// zero, kept while muted so unmuting returns to it (D51.2). Not the
  /// Feed's preview volume, which is muted by default (D50.10).
  static const String keyVolume = 'reels_volume';

  /// Reels muted (D51.2).
  static const String keyMuted = 'reels_muted';

  /// Level at first start: the player's full level, as before D51.2.
  static const double defaultVolume = 1;

  /// Lowest stored level; setting the level to 0 mutes instead.
  static const double minVolume = 0.05;

  /// Name of the default filter.
  static const String allScenesName = 'All Scenes';

  /// Sort as restored: never carries a seed from disk because only the
  /// option key is written.
  final SortSpec sort;
  final bool loop;
  final bool autoAdvance;

  /// D90 2a: true = edge to edge, false = fitted with even margins.
  final bool fillScreen;

  /// D263: the controls leave after a few seconds of watching.
  final bool hideControls;

  /// Null when nothing (or a null name) was stored.
  final String? filterName;
  final String? filterId;

  /// Null only in stores written before D17.
  final String? filterCriteriaJson;

  /// What the Filter window narrows by (D197, D229, D253).
  final ReelsPicks picks;

  /// [read] moved quick toggles that were on into [picks] (D253): the
  /// prefs should be written once, so the old keys go.
  final bool migratedQuickFilters;

  /// Last non-zero level, [minVolume]..1.
  final double volume;
  final bool muted;

  /// A store written before D17 holding a real filter name but no criteria.
  bool get isLegacyNameOnly =>
      filterCriteriaJson == null &&
      filterName != null &&
      filterName != allScenesName;

  /// Reads stored values (`ReelsViewModel.kt:94-112`).
  ///
  /// - No `reels_sort` → Random ASC is kept (the start default).
  /// - `reels_sort` present → `SortAndDirection.create(key, dir)`: an unknown
  ///   or missing direction becomes ASC; `random_<n>` keeps its seed (never
  ///   written by Reels, which stores only the option key).
  /// - loop / auto-advance default true; a non-bool value reads as default.
  factory ReelsPrefs.read(Map<String, Object?> stored) {
    final sortKey = stored[keySort];
    final dirRaw = stored[keySortDir];
    final sort = sortKey is String
        ? SortSpec.parse(
            sortKey,
            dirRaw is String ? SortDirection.fromWire(dirRaw) : null,
          )
        : ReelsSort.initial;
    final loop = stored[keyLoop];
    final auto = stored[keyAutoAdvance];
    final fill = stored[keyFillScreen];
    final hide = stored[keyHideControls];
    final name = stored[keyFilterName];
    final id = stored[keyFilterId];
    final criteria = stored[keyFilterCriteria];
    final volume = stored[keyVolume];
    final muted = stored[keyMuted];
    // D253 migration: the quick toggles that were on become row values.
    final Set<ReelsQuickFilter> quickOn = reelsStoredQuickFilters(
      active: stored[keyQuickFilters],
      defaults: stored[keyQuickDefaults],
    );
    final ReelsPicks picks = reelsMigrateQuickFilters(
      ReelsPicks.fromStored(stored[keyPicks]),
      quickOn,
      shortSeconds: stored[keyQuickShortSeconds],
      recentDays: stored[keyQuickRecentDays],
    );
    return ReelsPrefs(
      sort: sort,
      loop: loop is bool ? loop : true,
      autoAdvance: auto is bool ? auto : true,
      fillScreen: fill is bool && fill,
      hideControls: hide is bool ? hide : true,
      filterName: name is String ? name : null,
      filterId: id is String ? id : null,
      filterCriteriaJson: criteria is String ? criteria : null,
      picks: picks,
      migratedQuickFilters: quickOn.isNotEmpty || _hasOldKeys(stored),
      volume: volume is num && volume.isFinite
          ? volume.toDouble().clamp(minVolume, 1.0)
          : defaultVolume,
      muted: muted is bool && muted,
    );
  }

  /// Whether [stored] still holds a key of the quick filters or pins that
  /// nothing reads any more.
  static bool _hasOldKeys(Map<String, Object?> stored) => <String>[
    keyQuickFilters,
    keyQuickHidden,
    keyQuickDefaults,
    keyQuickShortSeconds,
    keyQuickRecentDays,
    keyPins,
  ].any(stored.containsKey);

  /// Copy with the given values (the Settings panel edits one value at a
  /// time).
  ReelsPrefs copyWith({
    SortSpec? sort,
    bool? loop,
    bool? autoAdvance,
    bool? fillScreen,
    bool? hideControls,
    Object? filterName = _unset,
    Object? filterId = _unset,
    Object? filterCriteriaJson = _unset,
    ReelsPicks? picks,
    double? volume,
    bool? muted,
  }) => ReelsPrefs(
    sort: sort ?? this.sort,
    loop: loop ?? this.loop,
    autoAdvance: autoAdvance ?? this.autoAdvance,
    fillScreen: fillScreen ?? this.fillScreen,
    hideControls: hideControls ?? this.hideControls,
    filterName: identical(filterName, _unset)
        ? this.filterName
        : filterName as String?,
    filterId: identical(filterId, _unset) ? this.filterId : filterId as String?,
    filterCriteriaJson: identical(filterCriteriaJson, _unset)
        ? this.filterCriteriaJson
        : filterCriteriaJson as String?,
    picks: picks ?? this.picks,
    migratedQuickFilters: migratedQuickFilters,
    volume: volume ?? this.volume,
    muted: muted ?? this.muted,
  );

  /// Values to write (`ReelsViewModel.kt:114-123` plus the D17 keys). The
  /// sort is stored as its option key (`random`, never `random_<seed>`). A
  /// null value is written as null, which removes the key (Android
  /// `putString(k, null)`).
  Map<String, Object?> toStored() => {
    keySort: sort.key,
    keySortDir: sort.direction.wire,
    keyLoop: loop,
    keyAutoAdvance: autoAdvance,
    keyFillScreen: fillScreen,
    keyHideControls: hideControls,
    keyFilterName: filterName,
    keyFilterId: filterId,
    keyFilterCriteria: filterCriteriaJson,
    // D253: the quick filters and pins are gone; null removes their keys.
    keyQuickFilters: null,
    keyQuickHidden: null,
    keyQuickDefaults: null,
    keyQuickShortSeconds: null,
    keyQuickRecentDays: null,
    keyPicks: picks.toStored(),
    keyPins: null,
    keyVolume: volume,
    keyMuted: muted,
  };

  @override
  bool operator ==(Object other) =>
      other is ReelsPrefs &&
      other.sort == sort &&
      other.loop == loop &&
      other.autoAdvance == autoAdvance &&
      other.fillScreen == fillScreen &&
      other.hideControls == hideControls &&
      other.filterName == filterName &&
      other.filterId == filterId &&
      other.filterCriteriaJson == filterCriteriaJson &&
      other.picks == picks &&
      other.volume == volume &&
      other.muted == muted;

  @override
  int get hashCode => Object.hash(
    sort,
    loop,
    autoAdvance,
    fillScreen,
    hideControls,
    filterName,
    filterId,
    filterCriteriaJson,
    picks,
    volume,
    muted,
  );

  @override
  String toString() =>
      'ReelsPrefs($sort, loop=$loop, auto=$autoAdvance, fill=$fillScreen, '
      'hide=$hideControls, '
      'filter=$filterName, '
      'id=$filterId, criteria=$filterCriteriaJson, picks=$picks, '
      'volume=$volume, '
      'muted=$muted)';
}

const Object _unset = Object();

/// Double-tap / arrow-key seek amounts from the app's playback settings
/// (REELS-PORT-SPEC §8; `ReelsPage.kt:131-132`; `StashPreference.kt:221-256`;
/// defaults `StashPreferencesSerializer.kt:74-77`).
class ReelsSkipAmounts {
  const ReelsSkipAmounts({
    this.forwardMs = defaultForwardSeconds * 1000,
    this.backMs = defaultBackSeconds * 1000,
  });

  /// Builds from the settings sliders' second values.
  factory ReelsSkipAmounts.fromSeconds({int? forward, int? back}) =>
      ReelsSkipAmounts(
        forwardMs: (forward ?? defaultForwardSeconds) * 1000,
        backMs: (back ?? defaultBackSeconds) * 1000,
      );

  static const int defaultForwardSeconds = 30;
  static const int forwardMinSeconds = 10;
  static const int forwardMaxSeconds = 300;
  static const int defaultBackSeconds = 10;
  static const int backMinSeconds = 5;
  static const int backMaxSeconds = 300;

  /// Slider step for both settings.
  static const int stepSeconds = 5;

  final int forwardMs;
  final int backMs;

  /// Forward seek: `min(position + forward, max(duration, 0))`
  /// (`ReelsPage.kt:458-460,520-522`).
  int forwardFrom(int positionMs, int durationMs) {
    final cap = durationMs < 0 ? 0 : durationMs;
    final p = positionMs + forwardMs;
    return p > cap ? cap : p;
  }

  /// Back seek: `max(position − back, 0)` (`ReelsPage.kt:451,524-525`).
  int backFrom(int positionMs) {
    final p = positionMs - backMs;
    return p < 0 ? 0 : p;
  }
}
