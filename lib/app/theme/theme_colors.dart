import 'package:flutter/material.dart';

import 'theme_ladder.dart';
import 'tokens.dart';

/// The built-in looks a user can pick in Settings > Appearance (D40, D96,
/// D132.6, D152).
///
/// [toasty] is the default for every install without a saved choice (D152):
/// fresh installs follow the phone setting ([toasty] when it is dark,
/// [toastyLight] when it is light).
/// The stored value is [name], so the order here may change freely.
///
/// Dark looks: [naturalDark], [graphite], [black] (steps 2, 5 and 0 of the
/// 9-step depth ladder), [naturalDim] (Navy), [classic] (Stash classic) and
/// [toasty]. Light looks: [naturalLight] (step 0), [soft] (step 3), [paper]
/// (step 2, warmth +3) of the 7-step light ladder, and [toastyLight].
enum StashThemeId {
  /// Natural Dark + X blue (the D40–D151 default; D152 made Toasty the
  /// default); depth step 2.
  naturalDark,

  /// Navy: X's tinted dim ground (stored as `naturalDim`).
  naturalDim,

  /// Natural Light: white ground with the light-mode accent steps.
  naturalLight,

  /// Stash classic: the pre-D40 palette, kept exactly.
  classic,

  /// Graphite (D96): a #1F1F1F ground, depth step 5.
  graphite,

  /// Black (D96): OLED #000000 ground, depth step 0.
  black,

  /// Soft (D96): a #F1F1EF grey-white ground with white sheets, step 3.
  soft,

  /// Paper (D96): the warm light look, depth step 2 at warmth +3.
  paper,

  /// Toasty (D132.6): the owner's Caramel & Charcoal, amber accent. A fixed
  /// palette, off the depth ladder.
  toasty,

  /// Toasty Light (D132.6): the cream light variant of [toasty], the same
  /// amber darkened to the step that clears 3:1 on its grounds. A fixed
  /// palette, off the light ladder.
  toastyLight;

  /// The theme new installs and users without a saved choice get (D152):
  /// Toasty (the phone-light side is [StashThemeId.toastyLight], picked by
  /// the follow-phone mode in [ThemeSetup]).
  static const StashThemeId fallback = StashThemeId.toasty;

  /// Parses a stored [name]; unknown or missing values give [fallback].
  static StashThemeId parse(String? name) {
    for (final StashThemeId id in values) {
      if (id.name == name) return id;
    }
    return fallback;
  }

  /// Like [parse] but null for an unknown or missing [name].
  static StashThemeId? tryParse(String? name) {
    for (final StashThemeId id in values) {
      if (id.name == name) return id;
    }
    return null;
  }

  /// Light looks follow the light ladder; the rest are dark looks.
  bool get isLight =>
      this == naturalLight ||
      this == soft ||
      this == paper ||
      this == toastyLight;

  /// True for the looks on the depth ladders (the depth slider moves
  /// them); Navy, Stash classic and the two Toasty looks (D132.6) are fixed
  /// palettes.
  bool get onLadder =>
      this != naturalDim &&
      this != classic &&
      this != toasty &&
      this != toastyLight;

  /// Depth step of this look on its ladder (dark 0..8, light 0..6); Navy,
  /// Stash classic and the Toasty looks (D132.6) have none and give the
  /// Natural Dark step.
  int get depthStep => switch (this) {
    StashThemeId.black => 0,
    StashThemeId.graphite => 5,
    StashThemeId.naturalLight => 0,
    StashThemeId.soft => 3,
    StashThemeId.paper => 2,
    _ => 2,
  };

  /// Warmth step of this look (light looks only): Paper is +3.
  int get warmthStep => this == paper ? 3 : 0;

  /// Color set of this theme.
  StashThemeColors get colors => switch (this) {
    StashThemeId.naturalDark => StashThemeColors.naturalDark,
    StashThemeId.naturalDim => StashThemeColors.naturalDim,
    StashThemeId.naturalLight => StashThemeColors.naturalLight,
    StashThemeId.classic => StashThemeColors.classic,
    StashThemeId.graphite => StashLadder.dark(5),
    StashThemeId.black => StashLadder.dark(0),
    StashThemeId.soft => StashLadder.light(3),
    StashThemeId.paper => StashLadder.light(2, 3),
    StashThemeId.toasty => StashThemeColors.toasty,
    StashThemeId.toastyLight => StashThemeColors.toastyLight,
  };
}

/// Every theme-dependent color role (D40). One instance per [StashThemeId];
/// [buildStashColorScheme] and [buildStashChampTheme] turn a set into the
/// app's [ThemeData] and its `StashPalette` extension, so feature code reads
/// roles, never these values.
///
/// Values for the three Natural themes come from the approved theme mockup
/// (`mockups/theme/index.html`, "Natural Dark + X blue"; Dim and Light
/// columns). Roles the mockup does not name are derived and say how;
/// `test/app/theme/theme_colors_test.dart` pins the WCAG floors (text
/// 4.5:1, large text and graphics 3:1) for every theme.
///
/// The two Toasty looks (D132.6) come from the approved logo and theme page
/// (`mockups/decisions/logo-theme.html` §3a) with the same floors, as that
/// page shows them after its own nudges.
///
/// Colors that sit on media (scrims, seek rail, text shadows, the player's
/// black) are not theme roles: media looks the same under every theme.
@immutable
class StashThemeColors {
  const StashThemeColors({
    required this.brightness,
    required this.wall,
    required this.surface,
    required this.steel,
    required this.card,
    required this.raised,
    required this.outline,
    required this.outlineVariant,
    required this.textPrimary,
    required this.textMuted,
    required this.textTertiary,
    required this.accent,
    required this.accentPressed,
    required this.link,
    required this.onAccent,
    required this.like,
    required this.star,
    required this.starEmpty,
    required this.danger,
    required this.dangerInk,
    required this.onDanger,
    required this.success,
    required this.queued,
    required this.fill,
    required this.fillStrong,
    required this.cardHover,
    required this.skeleton,
    required this.skeletonHighlight,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inverseAction,
    required this.tabBarBackground,
    required this.accentFills,
    required this.neutralFill,
    required this.onNeutralFill,
  });

  final Brightness brightness;

  /// Ground ladder, darkest to lightest on the dark themes: page ground,
  /// grouped lists, navigation panels, cards, sheets and menus.
  final Color wall;
  final Color surface;
  final Color steel;
  final Color card;
  final Color raised;

  /// Borders, and hairline dividers.
  final Color outline;
  final Color outlineVariant;

  /// Titles, meta text, and tertiary text (counts, hints, chevrons).
  final Color textPrimary;
  final Color textMuted;
  final Color textTertiary;

  /// Default action accent (progress, toggles, focus). The accent
  /// customizer may replace it at runtime.
  final Color accent;

  /// Pressed or dragging step of [accent].
  final Color accentPressed;

  /// Links and accent-colored text (AA 4.5:1 on [wall] and [surface]).
  final Color link;

  /// Ink on solid [accent] fills.
  final Color onAccent;

  /// Default like accent (favorites only). The customizer may replace it.
  final Color like;

  /// Lit and unlit rating stars.
  final Color star;
  final Color starEmpty;

  /// Destructive fills and borders, danger text, and ink on [danger].
  final Color danger;
  final Color dangerInk;
  final Color onDanger;

  /// Completed jobs; queued work and warnings.
  final Color success;
  final Color queued;

  /// Tonal fills (chips, tonal buttons, inputs) and their pressed step.
  final Color fill;
  final Color fillStrong;

  /// Hovered card tone.
  final Color cardHover;

  /// Loading placeholder and its lighter breathing step.
  final Color skeleton;
  final Color skeletonHighlight;

  /// Top toast surface, its text, and its action ink.
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color inverseAction;

  /// Bottom navigation bar background (the wall tone at 96%).
  final Color tabBarBackground;

  /// True for Classic Stash: the accent fills primary buttons, selected
  /// chips and the selected navigation item. False for the Natural themes
  /// (D40): those use [neutralFill] / [onNeutralFill] and keep the accent
  /// for progress, links, toggles and focus only.
  final bool accentFills;

  /// Neutral fill of primary buttons and selected chips on Natural themes
  /// (mockup `btn` / `chipSel`), and the ink on it (`btnText` /
  /// `chipSelText`).
  final Color neutralFill;
  final Color onNeutralFill;

  /// Natural Dark + X blue (the D40–D151 default; D152 made Toasty the
  /// default). Mockup `dark` theme with the `blue` accent.
  static const StashThemeColors naturalDark = StashThemeColors(
    brightness: Brightness.dark,
    wall: Color(0xFF0F0F0F),
    surface: Color(0xFF1C1C1C),
    // The mockup has no separate panel or card tone: cards are plain
    // (`card` falls back to `surface`), so steel and card use surface.
    steel: Color(0xFF1C1C1C),
    card: Color(0xFF1C1C1C),
    raised: Color(0xFF282828),
    outline: Color(0xFF3F3F3F),
    outlineVariant: Color(0xFF303030),
    textPrimary: Color(0xFFF1F1F1),
    textMuted: Color(0xFFAAAAAA),
    textTertiary: Color(0xFF909090),
    accent: Color(0xFF1D9BF0),
    accentPressed: Color(0xFF1A8CD8),
    link: Color(0xFF1D9BF0),
    onAccent: Color(0xFF0F0F0F),
    like: Color(0xFFF91880),
    star: Color(0xFFF1F1F1),
    // Derived: neutral gray that clears 3:1 on card and raised.
    starEmpty: Color(0xFF7A7A7A),
    // Mockup `error` #FF6B6B serves text, fills and borders alike; ink on
    // it is the ground (the Classic white would only reach ~2.6:1).
    danger: Color(0xFFFF6B6B),
    dangerInk: Color(0xFFFF6B6B),
    onDanger: Color(0xFF0F0F0F),
    // State hues kept from Classic (they clear 4.5:1 on this ground).
    success: StashTokens.success,
    queued: StashTokens.queued,
    fill: Color(0xFF272727), // mockup `chip`
    // Derived: one neutral step above fill.
    fillStrong: Color(0xFF333333),
    cardHover: Color(0xFF232323),
    skeleton: Color(0xFF272727),
    skeletonHighlight: Color(0x0FFFFFFF),
    inverseSurface: Color(0xFFF1F1F1),
    onInverseSurface: Color(0xFF0F0F0F),
    // Mockup light-mode link step: AA on the light toast.
    inverseAction: Color(0xFF0B6BB5),
    tabBarBackground: Color(0xF50F0F0F),
    accentFills: false,
    neutralFill: Color(0xFFF1F1F1),
    onNeutralFill: Color(0xFF0F0F0F),
  );

  /// Natural Dim (mockup `dim`).
  static const StashThemeColors naturalDim = StashThemeColors(
    brightness: Brightness.dark,
    wall: Color(0xFF15202B),
    surface: Color(0xFF1E2732),
    steel: Color(0xFF1E2732),
    card: Color(0xFF1E2732),
    raised: Color(0xFF273340),
    outline: Color(0xFF425364),
    outlineVariant: Color(0xFF38444D),
    textPrimary: Color(0xFFF7F9F9),
    textMuted: Color(0xFF9AA6B2),
    textTertiary: Color(0xFF8B98A5),
    accent: Color(0xFF1D9BF0),
    accentPressed: Color(0xFF1A8CD8),
    link: Color(0xFF1D9BF0),
    onAccent: Color(0xFF0F1419),
    like: Color(0xFFF91880),
    star: Color(0xFFF7F9F9),
    starEmpty: Color(0xFF75828F),
    danger: Color(0xFFFF6B73),
    dangerInk: Color(0xFFFF6B73),
    onDanger: Color(0xFF0F1419),
    success: StashTokens.success,
    queued: StashTokens.queued,
    fill: Color(0xFF273340), // mockup `chip`
    fillStrong: Color(0xFF30404F),
    cardHover: Color(0xFF232E3A),
    skeleton: Color(0xFF273340),
    skeletonHighlight: Color(0x0FFFFFFF),
    inverseSurface: Color(0xFFF7F9F9),
    onInverseSurface: Color(0xFF0F1419),
    inverseAction: Color(0xFF0B6BB5),
    tabBarBackground: Color(0xF515202B),
    accentFills: false,
    neutralFill: Color(0xFFF7F9F9),
    onNeutralFill: Color(0xFF0F1419),
  );

  /// Natural Light (mockup `light`, X blue in light-mode steps).
  static const StashThemeColors naturalLight = StashThemeColors(
    brightness: Brightness.light,
    wall: Color(0xFFFFFFFF),
    surface: Color(0xFFF2F2F2),
    steel: Color(0xFFF2F2F2),
    card: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    outline: Color(0xFFD3D3D3),
    outlineVariant: Color(0xFFE5E5E5),
    textPrimary: Color(0xFF0F0F0F),
    textMuted: Color(0xFF606060),
    textTertiary: Color(0xFF666666),
    accent: Color(0xFF1A8CD8),
    accentPressed: Color(0xFF1877C9),
    link: Color(0xFF0B6BB5),
    onAccent: Color(0xFF0F0F0F),
    like: Color(0xFFE0245E),
    star: Color(0xFF0F0F0F),
    starEmpty: Color(0xFF858585),
    danger: Color(0xFFCC0000),
    dangerInk: Color(0xFFCC0000),
    onDanger: Color(0xFFFFFFFF),
    // Derived: darker steps of the Classic state hues so they read as
    // text on white (4.5:1).
    success: Color(0xFF1A7F37),
    queued: Color(0xFFA85A00),
    fill: Color(0xFFF2F2F2), // mockup `chip`
    fillStrong: Color(0xFFE5E5E5),
    cardHover: Color(0xFFF7F7F7),
    skeleton: Color(0xFFE5E5E5),
    skeletonHighlight: Color(0x66FFFFFF),
    inverseSurface: Color(0xFF0F0F0F),
    onInverseSurface: Color(0xFFFFFFFF),
    inverseAction: Color(0xFF1D9BF0),
    tabBarBackground: Color(0xF5FFFFFF),
    accentFills: false,
    neutralFill: Color(0xFF0F0F0F),
    onNeutralFill: Color(0xFFFFFFFF),
  );

  /// Classic Stash: exactly the pre-D40 token values.
  static const StashThemeColors classic = StashThemeColors(
    brightness: Brightness.dark,
    wall: StashTokens.wall,
    surface: StashTokens.surface,
    steel: StashTokens.steel,
    card: StashTokens.card,
    raised: StashTokens.raised,
    outline: StashTokens.outline,
    outlineVariant: StashTokens.outlineVariant,
    textPrimary: StashTokens.textPrimary,
    textMuted: StashTokens.textMuted,
    textTertiary: StashTokens.textMuted,
    accent: StashTokens.accentAction,
    accentPressed: StashTokens.accentActionPressed,
    // APPU-4: a step lighter than the web UI's #48AFF0 and #FF7B7B, which
    // were 4.0 and 3.9 on the Classic sheet; 4.59 and 4.62 now (D118.6).
    link: Color(0xFF64BBF2),
    onAccent: StashTokens.onAccent,
    like: StashTokens.like,
    star: StashTokens.star,
    starEmpty: StashTokens.starEmpty,
    danger: StashTokens.danger,
    dangerInk: Color(0xFFFF9595),
    onDanger: StashTokens.onDanger,
    success: StashTokens.success,
    queued: StashTokens.queued,
    fill: StashTokens.fill,
    fillStrong: StashTokens.fillStrong,
    cardHover: StashTokens.cardHover,
    skeleton: StashTokens.skeleton,
    skeletonHighlight: StashTokens.skeletonHighlight,
    inverseSurface: StashTokens.textPrimary,
    onInverseSurface: StashTokens.wall,
    inverseAction: StashTokens.inverseAction,
    tabBarBackground: StashTokens.tabBarBackground,
    accentFills: true,
    neutralFill: StashTokens.textPrimary,
    onNeutralFill: StashTokens.wall,
  );

  /// Toasty (D132.6, Q3/Q6): the owner's "Caramel & Charcoal" demo mapped
  /// onto the app's roles, exactly as the approved page
  /// (`mockups/decisions/logo-theme.html` §3a, "Caramel & Charcoal (your
  /// demo, mapped)") shows it after the floors moved what they had to.
  ///
  /// From the demo: `--toast-bg` #171614 is the ground, `--toast-panel`
  /// #25211D the card, `--toast-border` #38322B borders and pressed chips,
  /// `--toast-text` #F4EEE5 primary text, `--toast-muted` #B5AB9F secondary
  /// and `--toast-amber` #E8B56A the accent, links, liked hearts and stars
  /// (the demo's hearts are amber). Sheets and chips #302A24, the pressed
  /// card #1E1B18, hint text #A79C87 and empty stars #766047 are the demo's
  /// other tones. The demo has no error, success, queued or toast colors, so
  /// those take Natural Dark's and go through the same floors.
  ///
  /// One role moved: empty stars #766047 -> #897052, which is the 3:1 the
  /// page's star floor needs on the card. `test/app/theme/theme_colors_test`
  /// pins every floor.
  static const StashThemeColors toasty = StashThemeColors(
    brightness: Brightness.dark,
    wall: Color(0xFF171614), // demo --toast-bg
    surface: Color(0xFF25211D), // demo --toast-panel
    // The demo has no panel or card tone of its own: cards are the panel.
    steel: Color(0xFF25211D),
    card: Color(0xFF25211D),
    raised: Color(0xFF302A24), // demo tone #302a24 (sheets)
    outline: Color(0xFF38322B), // demo --toast-border
    outlineVariant: Color(0xFF302A24),
    textPrimary: Color(0xFFF4EEE5), // demo --toast-text
    textMuted: Color(0xFFB5AB9F), // demo --toast-muted
    textTertiary: Color(0xFFA79C87), // demo tone #a79c87
    accent: Color(0xFFE8B56A), // demo --toast-amber
    accentPressed: Color(0xFFD1A05A),
    link: Color(0xFFE8B56A), // demo: links are amber
    onAccent: Color(0xFF171614), // demo: dark ink on the amber button
    like: Color(0xFFE8B56A), // demo: the hearts are amber
    star: Color(0xFFE8B56A),
    // Floor-nudged from the demo's #766047 to clear 3:1 on the card.
    starEmpty: Color(0xFF897052),
    // Natural Dark's state hues, on the same floors.
    danger: Color(0xFFFF6B6B),
    dangerInk: Color(0xFFFF6B6B),
    onDanger: Color(0xFF171614),
    success: StashTokens.success,
    queued: StashTokens.queued,
    fill: Color(0xFF302A24), // chips
    fillStrong: Color(0xFF38322B),
    cardHover: Color(0xFF1E1B18), // demo tone #1e1b18 (pressed card)
    skeleton: Color(0xFF302A24),
    skeletonHighlight: Color(0x0FFFFFFF),
    inverseSurface: Color(0xFFF4EEE5),
    onInverseSurface: Color(0xFF171614),
    inverseAction: Color(0xFF8A5A2B),
    tabBarBackground: Color(0xF5171614),
    accentFills: false,
    neutralFill: Color(0xFFF4EEE5),
    onNeutralFill: Color(0xFF171614),
  );

  /// Toasty Light (D132.6, Q6): the cream light variant of [toasty], the
  /// page's "Toasty Light" column (`logo-theme.html` §3a) with the amber
  /// accent darkened to the step the page gives for this ground
  /// (#E8B56A -> #B6781C, 3:1 on wall, card and sheet).
  ///
  /// The cream ground is CIELAB L 97, a 1.2, b 7.5 with the charcoal
  /// #25211D as primary text, the same treatment the Paper look gets.
  static const StashThemeColors toastyLight = StashThemeColors(
    brightness: Brightness.light,
    wall: Color(0xFFFFF5E8),
    surface: Color(0xFFF2E8DB),
    steel: Color(0xFFF2E8DB),
    card: Color(0xFFFFF5E8), // light looks: cards are the ground
    raised: Color(0xFFFFFDF7), // white sheets
    outline: Color(0xFFD3C9BD),
    outlineVariant: Color(0xFFE4DBCE),
    textPrimary: Color(0xFF25211D), // the logo's charcoal
    textMuted: Color(0xFF6E6458),
    textTertiary: Color(0xFF72675B),
    accent: Color(0xFFB6781C), // the amber, darkened for this ground
    accentPressed: Color(0xFF8F5E16),
    link: Color(0xFF8F5E16),
    onAccent: Color(0xFF0F0F0F),
    like: Color(0xFFE0245E),
    star: Color(0xFFB48455),
    starEmpty: Color(0xFF918478),
    danger: Color(0xFFCC0000),
    dangerInk: Color(0xFFCC0000),
    onDanger: Color(0xFFFFFFFF),
    success: Color(0xFF1A7F37),
    queued: Color(0xFFA85A00),
    fill: Color(0xFFF2E8DB), // chips
    fillStrong: Color(0xFFE4DBCE),
    cardHover: Color(0xFFF8EEE1),
    skeleton: Color(0xFFE4DBCE),
    skeletonHighlight: Color(0x66FFFFFF),
    inverseSurface: Color(0xFF25211D),
    onInverseSurface: Color(0xFFFBF4E8),
    inverseAction: Color(0xFFE8B56A),
    tabBarBackground: Color(0xF5FFF5E8),
    accentFills: false,
    neutralFill: Color(0xFF25211D),
    onNeutralFill: Color(0xFFFFFFFF),
  );
}
