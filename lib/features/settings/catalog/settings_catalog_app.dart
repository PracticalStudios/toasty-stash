/// App-local preferences (stored on this device), in their D50 sections.
/// Labels live in lib/l10n/app_en.arb; see settings_strings.dart.
library;

import 'setting_definitions.dart';

/// Every app-local preference (stored on this device).
const List<AppFieldDef> appFields = <AppFieldDef>[
  // D146: shown only inside the active Toasty look's picker, never as a
  // generic settings/search row. Shared by the two built-in Toasty looks.
  AppFieldDef('toastyAmberButtons', null, null, AppFieldKind.toggle, false),
  // D159: the Appearance panel draws this customization choice itself,
  // so it has no generated section row. 0 Toast, 1 Classic.
  AppFieldDef(
    'iconStyle',
    null,
    'customization',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 1],
  ),
  // General (D50).
  AppFieldDef(
    'startTab', // D50.9: 0 Home, 1 Reels, 2 Feed, 3 Browse (order D132.1)
    SettingsSectionId.general,
    'generalMain',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 1, 2, 3],
    unit: ValueUnit.startTab,
  ),
  AppFieldDef(
    'pullToRefresh',
    SettingsSectionId.general,
    'generalMain',
    AppFieldKind.toggle,
    true,
  ),
  AppFieldDef(
    'haptics',
    SettingsSectionId.general,
    'generalMain',
    AppFieldKind.toggle,
    true,
  ),
  // Appearance > Cards.
  AppFieldDef(
    'showOrganizedBadge',
    SettingsSectionId.appearance,
    'cards',
    AppFieldKind.toggle,
    false,
  ),
  // Playback.
  AppFieldDef(
    'autoplay',
    SettingsSectionId.playback,
    'playbackStart',
    AppFieldKind.toggle,
    true,
  ),
  AppFieldDef(
    'resumeBehavior', // O-F35: 0 ask, 1 always continue, 2 always start over
    SettingsSectionId.playback,
    'playbackStart',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 1, 2],
    unit: ValueUnit.resumeBehavior,
  ),
  AppFieldDef(
    'defaultSpeed',
    SettingsSectionId.playback,
    'playbackStart',
    AppFieldKind.choice,
    1.0,
    choices: <num>[0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0],
    unit: ValueUnit.speed,
  ),
  // The player's "Autoplay" switch, remembered (D50).
  AppFieldDef(
    'autoplayNext',
    SettingsSectionId.playback,
    'upNext',
    AppFieldKind.toggle,
    true,
  ),
  AppFieldDef(
    'skipForwardSeconds',
    SettingsSectionId.playback,
    'playbackSeek',
    AppFieldKind.slider,
    10,
    min: 10,
    max: 300,
    step: 5,
    unit: ValueUnit.seconds,
  ),
  AppFieldDef(
    'skipBackSeconds',
    SettingsSectionId.playback,
    'playbackSeek',
    AppFieldKind.slider,
    10,
    min: 5,
    max: 300,
    step: 5,
    unit: ValueUnit.seconds,
  ),
  // D67: the full-screen player's swipes (also in its settings window);
  // off by default (D190 Q1 B).
  AppFieldDef(
    'swipeBrightness',
    SettingsSectionId.playback,
    'playbackSeek',
    AppFieldKind.toggle,
    false,
  ),
  AppFieldDef(
    'swipeVolume',
    SettingsSectionId.playback,
    'playbackSeek',
    AppFieldKind.toggle,
    false,
  ),
  // Fork "Turn captions on by default" (device language).
  AppFieldDef(
    'captionsOn',
    SettingsSectionId.playback,
    'captions',
    AppFieldKind.toggle,
    false,
  ),
  // The player sheet's caption size and background, remembered; one
  // "Caption style" row edits both.
  AppFieldDef(
    'captionSize',
    SettingsSectionId.playback,
    'captions',
    AppFieldKind.choice,
    100,
    choices: <num>[50, 75, 100, 150, 200],
    unit: ValueUnit.captionSize,
    panel: 'captionStyle',
  ),
  AppFieldDef(
    'captionBackground',
    SettingsSectionId.playback,
    'captions',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 1, 2],
    unit: ValueUnit.captionBackground,
    panel: 'captionStyle',
  ),
  AppFieldDef(
    'savePlayHistory',
    SettingsSectionId.playback,
    'playbackHistory',
    AppFieldKind.toggle,
    true,
  ),
  // Data & storage (D44.2): image disk cache (default 250 MB, 50–500 MB).
  AppFieldDef(
    'imageCacheMb',
    SettingsSectionId.cache,
    'imageCache',
    AppFieldKind.slider,
    250,
    min: 50,
    max: 500,
    step: 10,
    unit: ValueUnit.mb,
  ),
  // Feed & Reels > Photo viewer (D106.2, moved by D109 M10 C): where the
  // image viewer's gallery line sits. Bottom is today's behaviour; Top
  // mirrors it under the safe area.
  AppFieldDef(
    'galleryLine', // 0 Bottom, 1 Top
    SettingsSectionId.feedReels,
    'photoViewer',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 1],
    unit: ValueUnit.galleryLine,
  ),
  // D44.3/D61: video start cache (0 = off). The app is local-only, so
  // there is no metered-network switch.
  AppFieldDef(
    'videoStartCacheMb',
    SettingsSectionId.cache,
    'videoStartCache',
    AppFieldKind.slider,
    250,
    min: 0,
    max: 500,
    step: 10,
    unit: ValueUnit.mb,
  ),
  // D61: the heavy prefetch control (Reels neighbour preload, the Feed's
  // preload depth). Normal (1) keeps today's behaviour; Off (0) keeps only
  // the current video; More (2) loads further ahead where the device's
  // player budget allows.
  AppFieldDef(
    'preloadNext',
    SettingsSectionId.cache,
    'videoStartCache',
    AppFieldKind.choice,
    1,
    choices: <num>[0, 1, 2],
    unit: ValueUnit.preloadNext,
  ),
  // D61 leftover (F11): the image viewer's neighbour preloading. Normal (1)
  // is today's behaviour (±1 full images and thumbnails, the file two pages
  // ahead); Off (0) keeps and decodes only the current image. The Off /
  // Normal value text reuses ValueUnit.preloadNext (0 Off, 1 Normal).
  AppFieldDef(
    'preloadImages',
    SettingsSectionId.cache,
    'videoStartCache',
    AppFieldKind.choice,
    1,
    choices: <num>[0, 1],
    unit: ValueUnit.preloadNext,
  ),
  // D54.2/D59.9: 0 On, 2 Off. Data Saver and metered networks no longer
  // apply (local app); a stored legacy 1 ("always") is no longer a choice
  // and reads as the default On (migrated in sanitize). D61 (dd-r1 F11):
  // shown under Data & storage, same key and values, in a small Previews
  // group of its own after the video start cache (dd-r2 N6).
  AppFieldDef(
    'homePreviews',
    SettingsSectionId.cache,
    'homePreviews',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 2],
    unit: ValueUnit.homePreviews,
  ),
  // Feed & Reels (D74, renamed by D99.5): how tapping a gallery post in
  // the Feed opens it, listed Grid / First image / Gallery page. The
  // stored numbers are kept (0 Grid, was Theater; 1 Gallery page; 2 First
  // image, was Images), so nobody's pick changes; Grid is the default.
  AppFieldDef(
    'feedGalleryOpen',
    SettingsSectionId.feedReels,
    'feed',
    AppFieldKind.choice,
    0,
    choices: <num>[0, 2, 1],
    unit: ValueUnit.feedGalleryOpen,
  ),
  // Privacy & security.
  AppFieldDef(
    'blurInAppSwitcher',
    SettingsSectionId.privacy,
    'screen',
    AppFieldKind.toggle,
    true,
  ),
  // SECURITY-PRIVACY §7 optional switch (FLAG_SECURE), off by default.
  AppFieldDef(
    'blockScreenshots',
    SettingsSectionId.privacy,
    'screen',
    AppFieldKind.toggle,
    false,
  ),
  AppFieldDef(
    'searchHistory',
    SettingsSectionId.privacy,
    'searchHistory',
    AppFieldKind.toggle,
    true,
  ),
  // Advanced (D50): the expert switch and rarely changed app options.
  AppFieldDef(
    'showAdvanced',
    SettingsSectionId.advanced,
    'advancedMain',
    AppFieldKind.toggle,
    false,
  ),
  AppFieldDef(
    'pageSize',
    SettingsSectionId.advanced,
    'advancedApp',
    AppFieldKind.choice,
    24,
    choices: <num>[24, 40, 60, 100],
    unit: ValueUnit.count,
  ),
  AppFieldDef(
    'searchMinChars',
    SettingsSectionId.advanced,
    'advancedApp',
    AppFieldKind.slider,
    2,
    min: 1,
    max: 8,
    step: 1,
    unit: ValueUnit.count,
  ),
];

/// Rows a section's own panel draws (their values live elsewhere: the
/// Feed's saved state and the Reels store, per server), listed so search
/// finds them: row id -> section. Labels come from
/// `SettingsStrings.fieldLabel`.
const Map<String, SettingsSectionId> panelRows = <String, SettingsSectionId>{
  // D159: the Appearance panel's Toast / Classic icons choice.
  'iconStyle': SettingsSectionId.appearance,
  'feedContent': SettingsSectionId.feedReels,
  'feedGridSize': SettingsSectionId.feedReels,
  'reelsLoop': SettingsSectionId.feedReels,
  'reelsAutoAdvance': SettingsSectionId.feedReels,
  // D90 2b: the Settings row of the "Fill the screen" toggle.
  'reelsFillScreen': SettingsSectionId.feedReels,
  // D85.2: the quick-filter rows in the same Reels part of the section.
  'reelsQuickFilters': SettingsSectionId.feedReels,
  'reelsShowPortrait': SettingsSectionId.feedReels,
  'reelsShowShort': SettingsSectionId.feedReels,
  'reelsShowUnwatched': SettingsSectionId.feedReels,
  'reelsShowFavorites': SettingsSectionId.feedReels,
  'reelsShowRecent': SettingsSectionId.feedReels,
  'reelsDefaultPortrait': SettingsSectionId.feedReels,
  'reelsDefaultShort': SettingsSectionId.feedReels,
  'reelsDefaultUnwatched': SettingsSectionId.feedReels,
  'reelsDefaultFavorites': SettingsSectionId.feedReels,
  'reelsDefaultRecent': SettingsSectionId.feedReels,
  'reelsShortSeconds': SettingsSectionId.feedReels,
  'reelsRecentDays': SettingsSectionId.feedReels,
};
