import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/toasty_button_style.dart';
import '../../../core/logging.dart';
import '../catalog/setting_definitions.dart';
import '../catalog/settings_catalog.dart';
import 'early_pref_writes.dart';
import 'resume_behavior.dart';
import 'start_tab.dart';
import 'theme_setup_actions.dart';
import 'theme_setup_store.dart';

export 'resume_behavior.dart';
export 'start_tab.dart';

/// App-local preferences (ADR-05 light prefs, shared_preferences). They
/// belong to this device, not to a server, and apply the moment they
/// change. Keys: `champ.app.<field id>`; accent colors as ARGB ints; the
/// theme (D40) as its [StashThemeId.name].
///
/// Values are validated on read: a stored value of the wrong type or out of
/// range falls back to the catalog default, so a corrupt entry never
/// crashes a reader.
class AppPreferences {
  const AppPreferences({
    this.values = const <String, Object>{},
    this.accent = Accent.baseline,
    this.theme = StashThemeId.fallback,
    this.loaded = false,
    this.resumeHintShown = false,
  });

  /// Stored values by field id (only ids that were set).
  final Map<String, Object> values;
  final Accent accent;

  /// Chosen app theme (D40; D152 made Toasty the default for installs
  /// without a saved choice); [StashThemeId.fallback] until one is saved.
  final StashThemeId theme;

  /// False until the stored values were read once.
  final bool loaded;

  /// The one-time "Change this in Settings > Playback" hint after a
  /// "Don't ask again" resume choice was shown (D41.1b; never again).
  final bool resumeHintShown;

  static AppFieldDef def(String id) =>
      appFields.firstWhere((AppFieldDef d) => d.id == id);

  /// Current value of [id] (stored value, else default).
  Object valueOf(String id) => sanitize(def(id), values[id]);

  bool _bool(String id) => valueOf(id) as bool;
  num _num(String id) => valueOf(id) as num;

  /// D159: toast artwork by default; Classic is the revised custom set (D159 follow-up).
  bool get toastIcons => _num('iconStyle') == 0;

  // General (D50)
  /// Tab the app opens on (D50.9).
  StartTab get startTab => StartTab.fromValue(_num('startTab'));
  bool get pullToRefresh => _bool('pullToRefresh');

  /// The app's own haptic feedback (likes, long presses, chips, pull to
  /// refresh); Android's touch feedback setting still applies.
  bool get haptics => _bool('haptics');

  // Playback
  bool get autoplay => _bool('autoplay');
  double get defaultSpeed => _num('defaultSpeed').toDouble();

  /// "Preview videos on Home" (D54.2): Wi-Fi only (default), always, off.
  HomePreviews get homePreviews => HomePreviews.fromValue(_num('homePreviews'));

  /// What opening a partly watched video does (O-F35, D41.1).
  ResumeBehavior get resumeBehavior =>
      ResumeBehavior.fromValue(_num('resumeBehavior'));

  /// The player's "Autoplay" (next video after the countdown), kept
  /// across restarts (D50).
  bool get autoplayNext => _bool('autoplayNext');
  int get skipForwardSeconds => _num('skipForwardSeconds').toInt();
  int get skipBackSeconds => _num('skipBackSeconds').toInt();

  /// Full-screen player swipes (D67): left half brightness, right half
  /// volume.
  bool get swipeBrightness => _bool('swipeBrightness');
  bool get swipeVolume => _bool('swipeVolume');

  /// Turn on captions in the device's language when a video has them.
  bool get captionsOn => _bool('captionsOn');

  /// Caption text size in percent and background (0 box, 1 solid, 2
  /// outline), as the player sheet sets them.
  int get captionSize => _num('captionSize').toInt();
  int get captionBackground => _num('captionBackground').toInt();
  bool get savePlayHistory => _bool('savePlayHistory');

  // Cards and lists (no card size or column preference: one layout per
  // device type, D22)
  bool get showOrganizedBadge => _bool('showOrganizedBadge');
  int get pageSize => _num('pageSize').toInt();

  // Search
  bool get searchHistory => _bool('searchHistory');
  int get searchMinChars => _num('searchMinChars').toInt();

  // Data & storage
  int get imageCacheMb => _num('imageCacheMb').toInt();

  /// Video start cache size (D44.3); 0 turns the cache off.
  int get videoStartCacheMb => _num('videoStartCacheMb').toInt();

  /// Preload next videos (D61): how far Reels and the Feed look ahead.
  PreloadVideos get preloadNext => PreloadVideos.fromValue(_num('preloadNext'));

  /// Preload nearby images (D61 leftover F11): whether the image viewer
  /// decodes its neighbours and downloads two pages ahead.
  PreloadImages get preloadImages =>
      PreloadImages.fromValue(_num('preloadImages'));

  /// How tapping a gallery post in the Feed opens it (D74).
  FeedGalleryOpen get feedGalleryOpen =>
      FeedGalleryOpen.fromValue(_num('feedGalleryOpen'));

  /// Where the image viewer's gallery line sits (D106.2).
  GalleryLine get galleryLine => GalleryLine.fromValue(_num('galleryLine'));

  // Privacy & security
  bool get blurInAppSwitcher => _bool('blurInAppSwitcher');

  /// FLAG_SECURE: no screenshots or screen recording (default off).
  bool get blockScreenshots => _bool('blockScreenshots');

  // Settings screen
  bool get showAdvanced => _bool('showAdvanced');

  /// D146: one remembered Cream (false) / Amber (true) choice for Toasty.
  bool get toastyAmberButtons => _bool('toastyAmberButtons');

  AppPreferences copyWith({
    Map<String, Object>? values,
    Accent? accent,
    StashThemeId? theme,
    bool? loaded,
    bool? resumeHintShown,
  }) => AppPreferences(
    values: values ?? this.values,
    accent: accent ?? this.accent,
    theme: theme ?? this.theme,
    loaded: loaded ?? this.loaded,
    resumeHintShown: resumeHintShown ?? this.resumeHintShown,
  );

  /// [value] when it is valid for [d], else the default.
  static Object sanitize(AppFieldDef d, Object? value) {
    switch (d.kind) {
      case AppFieldKind.toggle:
        return value is bool ? value : d.defaultValue;
      case AppFieldKind.choice:
        if (value is num && d.choices.any((num c) => c == value)) {
          return d.defaultValue is int ? value.toInt() : value.toDouble();
        }
        return d.defaultValue;
      case AppFieldKind.slider:
        if (value is num &&
            (d.min == null || value >= d.min!) &&
            (d.max == null || value <= d.max!)) {
          return d.defaultValue is int ? value.toInt() : value.toDouble();
        }
        return d.defaultValue;
    }
  }
}

/// Where preferences are stored; override in tests.
final Provider<Future<SharedPreferences> Function()>
appPreferencesStorageProvider = Provider<Future<SharedPreferences> Function()>(
  (Ref ref) => SharedPreferences.getInstance,
);

/// Owns [AppPreferences]: loads them once, writes each change through, and
/// keeps the live accent ([accentProvider]) in step with the stored accent.
class AppPreferencesController extends Notifier<AppPreferences> {
  static const String keyPrefix = 'champ.app.';
  static const String accentActionKey = '${keyPrefix}accentAction';
  static const String accentLikeKey = '${keyPrefix}accentLike';
  static const String themeKey = '${keyPrefix}theme';

  /// The one-time resume hint was shown (D41.1b).
  static const String resumeHintKey = '${keyPrefix}resumeHintShown';

  /// The "Resume playback" switch replaced by "Resume behavior" (O-F35):
  /// a stored "off" becomes "Always start over" on load, then the old key
  /// is removed.
  static const String legacyResumePlaybackKey = '${keyPrefix}resumePlayback';

  /// The accent pair every install had before D40. Builds before D40
  /// stored the whole pair as soon as either color changed, so a stored
  /// color equal to its old default was never a choice: it reads as "not
  /// customized" and follows the theme (existing users move to the new
  /// default accent unless they customized it; O-F34).
  static const int legacyDefaultAction = 0xFF48AFF0;
  static const int legacyDefaultLike = 0xFFE0245E;

  /// D44.2: the image cache default moved from 200 MB to 250 MB. A stored
  /// 200 (the old default, stored by any touch of the slider) moves to
  /// 250 once; the marker keeps a later deliberate 200.
  static const String imageCacheMigratedKey =
      '${keyPrefix}imageCacheD44Migrated';
  static const int legacyImageCacheMb = 200;

  /// Stored preferences that no longer exist, removed from storage on
  /// load: the card-size and grid-column choices (one layout per device
  /// type, D22); Continuous playback (D50.1: the player has no queue,
  /// D45.5); Quick play, Long press delay and Hardware decoding (D50.2:
  /// nothing read them); "Download ahead on mobile data" (D61: the app is
  /// local-only, the cache always pre-fetches); the Playback > Quality
  /// limits and, per server ([retiredServerKey]), the stream picks (D193).
  static final RegExp retiredServerKey = RegExp(
    r'^servers/[^/]+/stream_quality_(feed|reels|player)(_height)?$',
  );
  static const List<String> retiredKeys = <String>[
    '${keyPrefix}gridColumns',
    '${keyPrefix}cardScale',
    '${keyPrefix}continuousPlayback',
    '${keyPrefix}quickPlay',
    '${keyPrefix}longPressDelayMs',
    '${keyPrefix}hardwareDecode',
    '${keyPrefix}videoStartPrefetchMetered',
    '${keyPrefix}qualityWifi',
    '${keyPrefix}qualityMobile',
  ];

  Future<void>? _loading;

  final EarlyPrefWrites _early = EarlyPrefWrites();

  // Accent and theme chosen before the load ended. The load keeps them over
  // the stored values, and the load never writes these keys.
  Accent? _earlyAccent;
  StashThemeId? _earlyTheme;

  @override
  AppPreferences build() {
    _loading = _load();
    return const AppPreferences();
  }

  /// Completes when the stored values have been read.
  Future<void> get ready => _loading ?? Future<void>.value();

  Future<SharedPreferences> _prefs() =>
      ref.read(appPreferencesStorageProvider)();

  Future<void> _load() async {
    try {
      final SharedPreferences prefs = await _prefs();
      final Map<String, Object> values = <String, Object>{};
      for (final AppFieldDef d in appFields) {
        final Object? stored = prefs.get('$keyPrefix${d.id}');
        if (stored != null) values[d.id] = stored;
      }
      final int? action = prefs.getInt(accentActionKey);
      final int? like = prefs.getInt(accentLikeKey);
      final Accent accent =
          _earlyAccent ??
          Accent(
            action: action != null && action != legacyDefaultAction
                ? Color(action)
                : null,
            like: like != null && like != legacyDefaultLike
                ? Color(like)
                : null,
          );
      final Object? storedTheme = prefs.get(themeKey);
      final StashThemeId storedLook = StashThemeId.parse(
        storedTheme is String ? storedTheme : null,
      );
      for (final String k in retiredKeys) {
        if (prefs.containsKey(k)) await prefs.remove(k);
      }
      for (final String k in prefs.getKeys().toList()) {
        if (retiredServerKey.hasMatch(k)) await prefs.remove(k);
      }
      await loadStartTabInto(prefs, '${keyPrefix}startTab', values);
      final Object? legacyResume = prefs.get(legacyResumePlaybackKey);
      if (legacyResume != null) {
        if (legacyResume == false && !values.containsKey('resumeBehavior')) {
          values['resumeBehavior'] = ResumeBehavior.alwaysStartOver.value;
          await prefs.setInt(
            '${keyPrefix}resumeBehavior',
            ResumeBehavior.alwaysStartOver.value,
          );
        }
        await prefs.remove(legacyResumePlaybackKey);
      }
      if (!(prefs.getBool(imageCacheMigratedKey) ?? false)) {
        if (values['imageCacheMb'] == legacyImageCacheMb) {
          values.remove('imageCacheMb');
          await prefs.remove('${keyPrefix}imageCacheMb');
        }
        await prefs.setBool(imageCacheMigratedKey, true);
      }
      final bool hintShown = prefs.getBool(resumeHintKey) ?? false;
      if (!ref.mounted) return;
      // Snapshot now; a persisted write after this supersedes its replay.
      final List<MapEntry<String, Object>> replay = _early.takeStored();
      state = state.copyWith(
        values: _early.takeInto(values),
        accent: accent,
        theme: _earlyTheme ?? storedLook,
        loaded: true,
        resumeHintShown: hintShown,
      );
      _pushAccent(accent);
      // Cream is already the live default. Avoid creating Toasty's state
      // during startup unless a saved Amber choice needs restoring.
      if (state.toastyAmberButtons) {
        ref.read(toastyAmberButtonsProvider.notifier).setAmber(true);
      }
      // D96 / D101: the mode, looks, depth, warmth and custom themes (the
      // palettes are rebuilt from their recipes on every start).
      ref.read(themeSetupProvider.notifier).set(ThemeSetupStore.read(prefs));
      // A migration above may have rewritten a key that was set early. Disk
      // only: memory keeps the newest value, and a superseded key is skipped.
      for (final e in replay) {
        await _storeOnDisk(e.key, e.value, () => _early.isSuperseded(e.key));
      }
    } catch (e) {
      logger.warn('App preferences could not be read; using defaults: $e');
      if (ref.mounted) state = state.copyWith(loaded: true);
    }
  }

  /// Sets preference [id]. Invalid values are ignored. With [persist]
  /// false only the in-memory value changes (slider drags); the final value
  /// is stored by a later call with [persist] true.
  Future<void> set(String id, Object value, {bool persist = true}) async {
    final AppFieldDef d = AppPreferences.def(id);
    final Object clean = AppPreferences.sanitize(d, value);
    if (clean != value && !(clean is num && value is num && clean == value)) {
      return;
    }
    state = state.copyWith(
      values: <String, Object>{...state.values, id: clean},
    );
    if (!state.loaded) _early.record(id, clean, persist: persist);
    if (persist) _early.supersede(id);
    if (id == 'toastyAmberButtons') {
      ref.read(toastyAmberButtonsProvider.notifier).setAmber(clean as bool);
    }
    if (!persist) return;
    await _storeOnDisk(id, clean, null);
  }

  /// Stores [v] as preference [id]; [stale] returning true drops the write.
  Future<void> _storeOnDisk(String id, Object v, bool Function()? stale) async {
    try {
      final SharedPreferences prefs = await _prefs();
      if (stale != null && stale()) return;
      if (id == 'startTab' && v is num) {
        await prefs.setString('$keyPrefix$id', StartTab.fromValue(v).name);
        return;
      }
      switch (v) {
        case bool b:
          await prefs.setBool('$keyPrefix$id', b);
        case int i:
          await prefs.setInt('$keyPrefix$id', i);
        case double d:
          await prefs.setDouble('$keyPrefix$id', d);
      }
    } catch (e) {
      logger.warn('Could not store preference $id: $e');
    }
  }

  Future<void> setAccentAction(Color color) =>
      _setAccent(Accent(action: color, like: state.accent.like));

  Future<void> setAccentLike(Color color) =>
      _setAccent(Accent(action: state.accent.action, like: color));

  Future<void> setAccent(Accent accent) => _setAccent(accent);

  Future<void> resetAccent() => _setAccent(Accent.baseline);

  Future<void> _setAccent(Accent accent) async {
    if (!state.loaded) _earlyAccent = accent;
    state = state.copyWith(accent: accent);
    _pushAccent(accent);
    try {
      final SharedPreferences prefs = await _prefs();
      final Color? action = accent.action;
      final Color? like = accent.like;
      if (action == null) {
        await prefs.remove(accentActionKey);
      } else {
        await prefs.setInt(accentActionKey, action.toARGB32());
      }
      if (like == null) {
        await prefs.remove(accentLikeKey);
      } else {
        await prefs.setInt(accentLikeKey, like.toARGB32());
      }
    } catch (e) {
      logger.warn('Could not store accent: $e');
    }
  }

  /// Records that the one-time resume hint was shown (D41.1b).
  Future<void> markResumeHintShown() async {
    await ready; // the load must not overwrite it
    state = state.copyWith(resumeHintShown: true);
    try {
      final SharedPreferences prefs = await _prefs();
      await prefs.setBool(resumeHintKey, true);
    } catch (e) {
      logger.warn('Could not store the resume hint flag: $e');
    }
  }

  /// A look picked before the load ends (ThemeActions.chooseLook) is kept as
  /// the theme too, as setTheme keeps it.
  void noteEarlyLook(StashThemeId look) {
    if (!state.loaded) _earlyTheme = look;
  }

  /// Switches the app theme at once and stores the choice (D40).
  Future<void> setTheme(StashThemeId theme) async {
    if (!state.loaded) _earlyTheme = theme;
    state = state.copyWith(theme: theme);
    await ref.read(themeActionsProvider).chooseLook(theme.name);
    try {
      final SharedPreferences prefs = await _prefs();
      await prefs.setString(themeKey, theme.name);
    } catch (e) {
      logger.warn('Could not store theme: $e');
    }
  }

  void _pushAccent(Accent accent) {
    final AccentController live = ref.read(accentProvider.notifier);
    live.setAction(accent.action);
    live.setLike(accent.like);
  }
}

/// App-local preferences. Watch this once near the app root so the stored
/// accent is applied at start-up.
final NotifierProvider<AppPreferencesController, AppPreferences>
appPreferencesProvider =
    NotifierProvider<AppPreferencesController, AppPreferences>(
      AppPreferencesController.new,
    );

// ---------------------------------------------------------------------------
// Typed views other features read.
// ---------------------------------------------------------------------------

class PlaybackPreferences {
  const PlaybackPreferences({
    required this.autoplay,
    required this.defaultSpeed,
    this.resumeBehavior = ResumeBehavior.ask,
    required this.skipForwardSeconds,
    required this.skipBackSeconds,
    required this.savePlayHistory,
  });

  final bool autoplay;
  final double defaultSpeed;

  /// Opening a partly watched video: ask, always continue or always
  /// start over (O-F35, D41.1). The single source of truth: the resume
  /// prompt's "Don't ask again" writes this setting.
  final ResumeBehavior resumeBehavior;

  /// Double-tap seek amounts (Reels and the player; Kotlin defaults 30/10).
  final int skipForwardSeconds;
  final int skipBackSeconds;

  /// Whether resume position, play count and play duration are sent to
  /// the server.
  final bool savePlayHistory;

  @override
  bool operator ==(Object other) =>
      other is PlaybackPreferences &&
      other.autoplay == autoplay &&
      other.defaultSpeed == defaultSpeed &&
      other.resumeBehavior == resumeBehavior &&
      other.skipForwardSeconds == skipForwardSeconds &&
      other.skipBackSeconds == skipBackSeconds &&
      other.savePlayHistory == savePlayHistory;

  @override
  int get hashCode => Object.hash(
    autoplay,
    defaultSpeed,
    resumeBehavior,
    skipForwardSeconds,
    skipBackSeconds,
    savePlayHistory,
  );
}

final Provider<PlaybackPreferences> playbackPreferencesProvider =
    Provider<PlaybackPreferences>((Ref ref) {
      final AppPreferences p = ref.watch(appPreferencesProvider);
      return PlaybackPreferences(
        autoplay: p.autoplay,
        defaultSpeed: p.defaultSpeed,
        resumeBehavior: p.resumeBehavior,
        skipForwardSeconds: p.skipForwardSeconds,
        skipBackSeconds: p.skipBackSeconds,
        savePlayHistory: p.savePlayHistory,
      );
    });

class BrowsingPreferences {
  const BrowsingPreferences({
    required this.showOrganizedBadge,
    required this.pageSize,
  });

  final bool showOrganizedBadge;

  /// `per_page` for paged lists.
  final int pageSize;

  @override
  bool operator ==(Object other) =>
      other is BrowsingPreferences &&
      other.showOrganizedBadge == showOrganizedBadge &&
      other.pageSize == pageSize;

  @override
  int get hashCode => Object.hash(showOrganizedBadge, pageSize);
}

final Provider<BrowsingPreferences> browsingPreferencesProvider =
    Provider<BrowsingPreferences>((Ref ref) {
      final AppPreferences p = ref.watch(appPreferencesProvider);
      return BrowsingPreferences(
        showOrganizedBadge: p.showOrganizedBadge,
        pageSize: p.pageSize,
      );
    });

class GesturePreferences {
  const GesturePreferences({
    required this.haptics,
    required this.pullToRefresh,
  });

  final bool haptics;
  final bool pullToRefresh;

  @override
  bool operator ==(Object other) =>
      other is GesturePreferences &&
      other.haptics == haptics &&
      other.pullToRefresh == pullToRefresh;

  @override
  int get hashCode => Object.hash(haptics, pullToRefresh);
}

final Provider<GesturePreferences> gesturePreferencesProvider =
    Provider<GesturePreferences>((Ref ref) {
      final AppPreferences p = ref.watch(appPreferencesProvider);
      return GesturePreferences(
        haptics: p.haptics,
        pullToRefresh: p.pullToRefresh,
      );
    });

class SearchPreferences {
  const SearchPreferences({required this.keepHistory, required this.minChars});
  final bool keepHistory;
  final int minChars;

  @override
  bool operator ==(Object other) =>
      other is SearchPreferences &&
      other.keepHistory == keepHistory &&
      other.minChars == minChars;

  @override
  int get hashCode => Object.hash(keepHistory, minChars);
}

final Provider<SearchPreferences> searchPreferencesProvider =
    Provider<SearchPreferences>((Ref ref) {
      final AppPreferences p = ref.watch(appPreferencesProvider);
      return SearchPreferences(
        keepHistory: p.searchHistory,
        minChars: p.searchMinChars,
      );
    });

/// Video start cache limit in bytes (D44.3, default 250 MB; 0 = off).
final Provider<int> videoStartCacheLimitBytesProvider = Provider<int>(
  (Ref ref) =>
      ref.watch(
        appPreferencesProvider.select(
          (AppPreferences p) => p.videoStartCacheMb,
        ),
      ) *
      1024 *
      1024,
);

/// Image disk-cache limit in bytes (PERFORMANCE-BUDGETS default 250 MB,
/// D44.2).
final Provider<int> imageCacheLimitBytesProvider = Provider<int>(
  (Ref ref) =>
      ref.watch(
        appPreferencesProvider.select((AppPreferences p) => p.imageCacheMb),
      ) *
      1024 *
      1024,
);

/// Whether the app covers its content while in the app switcher
/// (SECURITY-PRIVACY §7, default on).
final Provider<bool> blurInAppSwitcherProvider = Provider<bool>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.blurInAppSwitcher),
  ),
);

/// Whether advanced settings are visible.
final Provider<bool> showAdvancedSettingsProvider = Provider<bool>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.showAdvanced),
  ),
);

/// Settings > Privacy & security > Block screenshots (FLAG_SECURE).
final Provider<bool> blockScreenshotsProvider = Provider<bool>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.blockScreenshots),
  ),
);

/// Settings > General > Haptics.
final Provider<bool> hapticsProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(appPreferencesProvider.select((AppPreferences p) => p.haptics)),
);

/// Settings > General > Open app on (D50.9). Stored as its [value].
/// Settings > Playback > Preview videos on Home (D54.2, D68): whether a
/// one-column list autoplays its centre card's muted preview and whether
/// holding a thumbnail previews it (Off disables both). Stored as its
/// [value].
enum HomePreviews {
  wifiOnly(0),
  always(1),
  off(2);

  const HomePreviews(this.value);

  final int value;

  static HomePreviews fromValue(num v) => switch (v.toInt()) {
    1 => always,
    2 => off,
    _ => wifiOnly,
  };
}

/// The "Preview videos on Home" choice (D54.2).
final Provider<HomePreviews> homePreviewsProvider = Provider<HomePreviews>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.homePreviews),
  ),
);

/// Settings > Data & storage > Preload next videos (D61): how much video
/// the Reels and Feed preload ahead. Stored as its [value].
enum PreloadVideos {
  off(0),
  normal(1),
  more(2);

  const PreloadVideos(this.value);

  /// Stored preference value (`preloadNext` choice).
  final int value;

  static PreloadVideos fromValue(num v) => switch (v.toInt()) {
    0 => off,
    2 => more,
    _ => normal,
  };
}

/// The "Preload next videos" choice (D61). Read where a player pool is
/// made; a change takes effect the next time one is created.
final Provider<PreloadVideos> preloadNextProvider = Provider<PreloadVideos>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.preloadNext),
  ),
);

/// Settings > Data & storage > Preload nearby images (D61 leftover F11):
/// whether the image viewer preloads its neighbours. Normal (the default)
/// is today's behaviour. Stored as its [value].
enum PreloadImages {
  off(0),
  normal(1);

  const PreloadImages(this.value);

  /// Stored preference value (`preloadImages` choice).
  final int value;

  static PreloadImages fromValue(num v) => switch (v.toInt()) {
    0 => off,
    _ => normal,
  };
}

/// The "Preload nearby images" choice (D61 leftover F11). Read when the
/// viewer settles its preloader; a change takes effect on the next settle.
final Provider<PreloadImages> preloadImagesProvider = Provider<PreloadImages>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.preloadImages),
  ),
);

/// Settings > Feed & Reels > Gallery posts open in (D74): how tapping a
/// gallery post in the Feed opens it. Stored as its [value]. D99.5 renamed
/// the choices Grid / First image / Gallery page and kept the numbers.
enum FeedGalleryOpen {
  /// "Grid" (was "Theater"): the viewer in grid mode, the default.
  theater(0),

  /// "Gallery page": the gallery's own page.
  galleryPage(1),

  /// "First image" (was "Images"): the viewer at the first photo.
  images(2);

  const FeedGalleryOpen(this.value);

  /// Stored preference value (`feedGalleryOpen` choice).
  final int value;

  static FeedGalleryOpen fromValue(num v) => switch (v.toInt()) {
    1 => galleryPage,
    2 => images,
    _ => theater,
  };
}

/// The "Gallery posts open in" choice (D74).
final Provider<FeedGalleryOpen> feedGalleryOpenProvider =
    Provider<FeedGalleryOpen>(
      (Ref ref) => ref.watch(
        appPreferencesProvider.select((AppPreferences p) => p.feedGalleryOpen),
      ),
    );

/// Settings > Data & storage > Images > Gallery line (D106.2): where the
/// image viewer's gallery line sits. Bottom is today's behaviour. Stored as
/// its [value].
enum GalleryLine {
  bottom(0),
  top(1);

  const GalleryLine(this.value);

  /// Stored preference value (`galleryLine` choice).
  final int value;

  static GalleryLine fromValue(num v) => switch (v.toInt()) {
    1 => top,
    _ => bottom,
  };
}

/// Whether the image viewer's gallery line sits at the top (D106.2). Read
/// where the viewer places the counter.
final Provider<bool> galleryLineTopProvider = Provider<bool>(
  (Ref ref) => ref.watch(
    appPreferencesProvider.select(
      (AppPreferences p) => p.galleryLine == GalleryLine.top,
    ),
  ),
);
