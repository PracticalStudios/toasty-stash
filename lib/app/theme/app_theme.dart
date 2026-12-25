import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme_colors.dart';
import 'theme_math.dart';
import 'tokens.dart';

export 'theme_colors.dart';

/// Bottom navigation bar values (prototype `base.css` `.tabbar`, `.tab`,
/// `--tabbar-h`; owner finding O-F5). Shared by the theme's
/// [NavigationBarThemeData] and the shell's bar.
abstract final class StashTabBarTokens {
  /// Bar height above the system bottom inset (`--tabbar-h`).
  static const double height = 56;

  /// Top padding of each tab column.
  static const double topPadding = 6;

  /// Selection pill around the icon (`.tab-ico` 64×32, radius 16).
  static const Size indicatorSize = Size(64, 32);
  static const double indicatorRadius = 16;

  /// Icon size inside the pill.
  static const double iconSize = 22;

  /// Gap between the pill and the label.
  static const double labelGap = 2;

  /// Label 12/500, line height 1.1.
  static const double labelSize = 12;
  static const double labelLineHeight = 1.1;

  /// 1 px top separator.
  static const double separatorWidth = 1;

  /// Press scale (`.tab:active`).
  static const double pressScale = 0.94;

  /// Classic bar background (the wall tone at 96%). The theme sets each
  /// theme's own bar background ([StashThemeColors.tabBarBackground]).
  static const Color background = StashTokens.tabBarBackground;
}

/// Builds the Stash Champ Material 3 [ThemeData] from a semantic [scheme],
/// the token [texts] type scale and a theme color set [colors] (D40 added
/// Natural Dark, D96 the Dim/Light/Classic variants, D132 Toasty — the
/// install default since D152).
///
/// Component overrides stay deliberately small: navigation shell
/// placeholders (rail + bar) and bottom sheets, plus — on the Natural
/// themes only — neutral primary buttons and selected chips (D40: the
/// accent is used sparingly). Everything else flows from [scheme], so a
/// live accent change re-colors the app without per-widget rewrites. No
/// override invents a Material default for radius or depth: sheets sit on
/// the raised tone with the [StashTokens.radiusLg] top radius and a styled
/// drag handle; navigation sits on the steel panel tone (DESIGN-SYSTEM §4
/// rejects random elevation/radii).
///
/// The [StashPalette] extension carries the semantic roles that are not
/// ColorScheme roles (like, star, state colors, media scrims, ribbon and
/// marker colors) so `lib/ui` components never reach for raw values. [like]
/// is the live `accent/like` from the customizer (null: the theme's own);
/// the action accent comes from [scheme].
ThemeData buildStashChampTheme(
  ColorScheme scheme,
  TextTheme texts, {
  Color? like,
  StashThemeColors colors = StashThemeColors.naturalDark,
}) {
  final bool accentFills = colors.accentFills;
  final Color indicatorFill = accentFills
      ? scheme.primary.withValues(alpha: StashTokens.accentSoftOpacity)
      : colors.fill;
  final Color navSelected = accentFills ? scheme.primary : colors.textPrimary;
  final Color accentText = StashPalette.fromScheme(
    scheme,
    colors: colors,
  ).accentText;
  // APPU-3: accent-colored words. Only where the plain accent is under
  // 4.5:1 on a ground do they take the accent text tone.
  final Color? accentWords =
      accentText != scheme.primary &&
          <Color>[colors.wall, colors.card, colors.raised]
              .any((Color g) => contrast(scheme.primary, g) < 4.5)
      ? accentText
      : null;
  return ThemeData(
    colorScheme: scheme,
    textTheme: texts.apply(
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    ),
    scaffoldBackgroundColor: colors.wall,
    // D40: dark status / navigation bar icons on Natural Light, light
    // ones on the dark themes (the app root applies the same style, see
    // [StashSystemBars]).
    // dd-r1 F7: a header keeps the page colour when content scrolls under
    // it (YouTube); no accent tint or elevation overlay in any theme.
    appBarTheme: AppBarTheme(
      systemOverlayStyle: stashSystemOverlayStyle(colors),
      backgroundColor: colors.wall,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    cardColor: colors.card,
    dividerColor: colors.outlineVariant,
    extensions: <ThemeExtension<dynamic>>[
      StashPalette.fromScheme(scheme, like: like, colors: colors),
    ],
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.steel,
      indicatorColor: indicatorFill,
      selectedIconTheme: accentFills ? null : IconThemeData(color: navSelected),
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(StashTokens.radiusLg)),
      ),
    ),
    // Compact bottom bar (prototype `.tabbar` / `.tab`, owner finding
    // O-F5): 56 dp plus the system bottom inset, no extra label padding.
    navigationBarTheme: NavigationBarThemeData(
      height: StashTabBarTokens.height,
      backgroundColor: colors.tabBarBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: indicatorFill,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(StashTabBarTokens.indicatorRadius),
        ),
      ),
      labelPadding: const EdgeInsets.only(top: StashTabBarTokens.labelGap),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => IconThemeData(
          size: StashTabBarTokens.iconSize,
          color: states.contains(WidgetState.selected)
              ? navSelected
              : colors.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => TextStyle(
          fontSize: StashTabBarTokens.labelSize,
          fontWeight: FontWeight.w500,
          height: StashTabBarTokens.labelLineHeight,
          color: states.contains(WidgetState.selected)
              ? navSelected
              : colors.textMuted,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.raised,
      modalBackgroundColor: colors.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: colors.textMuted,
      dragHandleSize: StashTokens.sheetDragHandle,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(StashTokens.radiusLg),
        ),
      ),
    ),
    // OC194 F2: text buttons are text, so they take the link role, which
    // the guard-rails keep at 4.5:1 on every ground; the 3:1 accent stays
    // for graphics and fills. Classic's link is a lighter step of its accent.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: colors.link),
    ),
    outlinedButtonTheme: accentWords == null
        ? null
        : OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(foregroundColor: accentWords),
          ),
    listTileTheme: accentWords == null
        ? null
        : ListTileThemeData(selectedColor: accentWords),
    datePickerTheme: accentWords == null
        ? null
        : DatePickerThemeData(
            todayForegroundColor: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) =>
                  states.contains(WidgetState.selected) ? null : accentWords,
            ),
          ),
    // APPU-3: a focused field's floating label is accent-colored text too.
    // Null where the accent already reads, so nothing changes there.
    inputDecorationTheme: accentText == scheme.primary
        ? null
        : InputDecorationThemeData(
            floatingLabelStyle: WidgetStateTextStyle.resolveWith(
              (Set<WidgetState> states) =>
                  states.contains(WidgetState.focused) &&
                      !states.contains(WidgetState.error)
                  ? TextStyle(color: accentText)
                  : const TextStyle(),
            ),
          ),
    // APPU-1: the Material default draws an off switch in the outline tone on
    // the raised tone (1.0-1.7:1). Knob and ring take the muted text tone;
    // on and disabled switches keep the default (null).
    switchTheme: SwitchThemeData(
      thumbColor: _offSwitch(colors),
      trackOutlineColor: _offSwitch(colors),
    ),
    // APPU-2: the default unfilled track is the raised tone, the tone of
    // sheets and windows themselves. It takes the quiet 3:1 edge value the
    // plugin's slider rail uses, so the filled part stays the strong one.
    sliderTheme: SliderThemeData(
      inactiveTrackColor: colors.starEmpty,
      inactiveTickMarkColor: colors.raised,
    ),
    // D40: primary buttons and selected chips are neutral on the Natural
    // themes. Classic keeps the Material defaults (accent fills).
    filledButtonTheme: accentFills
        ? null
        : FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: colors.neutralFill,
              foregroundColor: colors.onNeutralFill,
            ),
          ),
    chipTheme: accentFills
        ? null
        : ChipThemeData(
            selectedColor: colors.neutralFill,
            checkmarkColor: colors.onNeutralFill,
            labelStyle: TextStyle(
              color: WidgetStateColor.resolveWith(
                (Set<WidgetState> states) =>
                    states.contains(WidgetState.selected)
                    ? colors.onNeutralFill
                    : colors.textPrimary,
              ),
            ),
          ),
  );
}

WidgetStateProperty<Color?> _offSwitch(StashThemeColors colors) =>
    WidgetStateProperty.resolveWith(
      (Set<WidgetState> states) =>
          states.contains(WidgetState.selected) ||
              states.contains(WidgetState.disabled)
          ? null
          : colors.textMuted,
    );

/// Maps a theme color set [colors] — plus the live accent [action] (null:
/// the theme's own accent) — onto a complete [ColorScheme].
///
/// The ground ladder is exposed as the M3 container ramp: wall
/// (surface/lowest), surface (low), steel (container), card (high),
/// raised (highest, where sheets land). [action] drives the whole
/// single-accent scheme: primary, secondary, and tertiary all mirror the
/// accent family because Stash Champ has exactly one accent. State colors
/// (like, queued, success) never become scheme roles (DESIGN-SYSTEM §1
/// strict role map); the scheme's error role maps to danger because that
/// IS its semantic. Secondary containers use the neutral steel tone (audit
/// tonal fill); error containers stay solid danger with on-danger ink
/// (audit filled-danger pattern). M3 fixed tones intentionally keep their
/// accent fallbacks.
ColorScheme buildStashColorScheme({
  Color? action,
  StashThemeColors colors = StashThemeColors.naturalDark,
}) {
  final Color accent = action ?? colors.accent;
  final Color softAction = accent.withValues(
    alpha: StashTokens.accentSoftOpacity,
  );
  return ColorScheme(
    brightness: colors.brightness,
    primary: accent,
    onPrimary: colors.onAccent,
    primaryContainer: softAction,
    onPrimaryContainer: colors.textPrimary,
    secondary: accent,
    onSecondary: colors.onAccent,
    secondaryContainer: colors.steel,
    onSecondaryContainer: colors.textPrimary,
    tertiary: accent,
    onTertiary: colors.onAccent,
    tertiaryContainer: softAction,
    onTertiaryContainer: colors.textPrimary,
    error: colors.danger,
    onError: colors.onDanger,
    errorContainer: colors.danger,
    onErrorContainer: colors.onDanger,
    surface: colors.wall,
    onSurface: colors.textPrimary,
    surfaceContainerLowest: colors.wall,
    surfaceContainerLow: colors.surface,
    surfaceContainer: colors.steel,
    surfaceContainerHigh: colors.card,
    surfaceContainerHighest: colors.raised,
    onSurfaceVariant: colors.textMuted,
    outline: colors.outline,
    outlineVariant: colors.outlineVariant,
    inverseSurface: colors.inverseSurface,
    onInverseSurface: colors.onInverseSurface,
    inversePrimary: accent,
    shadow: Colors.black,
    scrim: Colors.black45,
    surfaceTint: accent,
  );
}

/// Complete [ThemeData] for theme [colors] with the live accents (null:
/// the theme's own). The app's `themeProvider` and tests build themes
/// through this.
ThemeData buildStashTheme(
  StashThemeColors colors, {
  Color? action,
  Color? like,
}) => buildStashChampTheme(
  buildStashColorScheme(action: action, colors: colors),
  StashTokens.textTheme,
  like: like,
  colors: colors,
);

/// Semantic color roles that sit outside [ColorScheme] (DESIGN-SYSTEM §1
/// strict role map). Components read it through [StashPalette.of]; a live
/// accent or theme change rebuilds it with the theme, so ribbon fills,
/// focus rings and marker color 1 follow the customizer.
@immutable
class StashPalette extends ThemeExtension<StashPalette> {
  const StashPalette({
    required this.action,
    required this.onAction,
    required this.like,
    required this.star,
    required this.starEmpty,
    required this.queued,
    required this.danger,
    required this.dangerInk,
    required this.onDanger,
    required this.success,
    required this.link,
    required this.textPrimary,
    required this.textMuted,
    required this.wall,
    required this.card,
    required this.cardHover,
    required this.raised,
    required this.fill,
    required this.fillStrong,
    required this.outline,
    required this.outlineVariant,
    required this.skeleton,
    required this.skeletonHighlight,
    required this.mediaPill,
    required this.mediaShadow,
    required this.mediaScrim,
    required this.mediaInk,
    required this.ribbonTrack,
    required this.ribbonTrackLinked,
    required this.seekRail,
    required this.seekBuffered,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inverseAction,
    required this.textTertiary,
    required this.surface,
    required this.actionPressed,
    required this.accentFills,
    required this.neutralFill,
    required this.onNeutralFill,
    required this.placeholderFill,
    required this.placeholderInk,
    required this.logoPlate,
    this.filledStateLayerScale = 1,
  });

  /// Palette derived from a scheme and theme [colors];
  /// [ColorScheme.primary] is the live action accent and [like] the live
  /// like accent (null: the theme's own).
  factory StashPalette.fromScheme(
    ColorScheme scheme, {
    Color? like,
    StashThemeColors colors = StashThemeColors.naturalDark,
  }) => StashPalette(
    action: scheme.primary,
    onAction: scheme.onPrimary,
    like: like ?? colors.like,
    star: colors.star,
    starEmpty: colors.starEmpty,
    queued: colors.queued,
    danger: colors.danger,
    dangerInk: colors.dangerInk,
    onDanger: colors.onDanger,
    success: colors.success,
    link: colors.link,
    textPrimary: colors.textPrimary,
    textMuted: colors.textMuted,
    textTertiary: colors.textTertiary,
    wall: colors.wall,
    surface: colors.surface,
    card: colors.card,
    cardHover: colors.cardHover,
    raised: colors.raised,
    fill: colors.fill,
    fillStrong: colors.fillStrong,
    outline: colors.outline,
    outlineVariant: colors.outlineVariant,
    skeleton: colors.skeleton,
    skeletonHighlight: colors.skeletonHighlight,
    mediaPill: StashTokens.mediaPill,
    mediaShadow: StashTokens.mediaShadow,
    mediaScrim: StashTokens.mediaScrim,
    mediaInk: StashTokens.mediaInk,
    ribbonTrack: StashTokens.ribbonTrack,
    ribbonTrackLinked: StashTokens.ribbonTrackLinked,
    seekRail: StashTokens.seekRail,
    seekBuffered: StashTokens.seekBuffered,
    inverseSurface: colors.inverseSurface,
    onInverseSurface: colors.onInverseSurface,
    inverseAction: colors.inverseAction,
    actionPressed: scheme.primary == colors.accent
        ? colors.accentPressed
        : pressedStep(scheme.primary),
    accentFills: colors.accentFills,
    neutralFill: colors.neutralFill,
    onNeutralFill: colors.onNeutralFill,
    placeholderFill: StashTokens.placeholderFill,
    placeholderInk: StashTokens.placeholderInk,
    logoPlate: StashTokens.logoPlate,
  );

  /// Fallback palette (Natural Dark values, D40), used when no theme carries
  /// the extension.
  static final StashPalette baseline = StashPalette.fromScheme(
    buildStashColorScheme(),
  );

  /// Classic Stash palette (the pre-D40 look).
  static final StashPalette classic = StashPalette.fromScheme(
    buildStashColorScheme(colors: StashThemeColors.classic),
    colors: StashThemeColors.classic,
  );

  /// Nearest palette, or [baseline].
  static StashPalette of(BuildContext context) =>
      Theme.of(context).extension<StashPalette>() ?? baseline;

  final Color action;
  final Color onAction;
  final Color like;
  final Color star;
  final Color starEmpty;
  final Color queued;
  final Color danger;
  final Color dangerInk;
  final Color onDanger;
  final Color success;
  final Color link;
  final Color textPrimary;
  final Color textMuted;
  final Color wall;
  final Color card;
  final Color cardHover;
  final Color raised;
  final Color fill;
  final Color fillStrong;
  final Color outline;
  final Color outlineVariant;
  final Color skeleton;
  final Color skeletonHighlight;
  final Color mediaPill;
  final Color mediaShadow;
  final Color mediaScrim;

  /// Ink for text and icons drawn straight on video or images; fixed white
  /// in every theme (media looks the same under every theme).
  final Color mediaInk;
  final Color ribbonTrack;
  final Color ribbonTrackLinked;
  final Color seekRail;
  final Color seekBuffered;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color inverseAction;

  /// Tertiary text: counts, hints, chevrons.
  final Color textTertiary;

  /// Grouped-list ground one step above [wall].
  final Color surface;

  /// Pressed or dragging step of the action accent.
  final Color actionPressed;

  /// Whether the accent fills primary buttons and selected chips (Classic
  /// Stash) or they are neutral (Natural themes, D40).
  final bool accentFills;

  /// Neutral fill of primary buttons and selected chips on the Natural
  /// themes, and the ink on it.
  final Color neutralFill;
  final Color onNeutralFill;

  /// D146: reduce only Toasty Light amber controls' interaction tint so
  /// dark ink stays at 4.5:1. Other fills retain their existing feedback.
  final double filledStateLayerScale;

  /// Missing-image placeholder fill and ink (D102.3): fixed neutral grays
  /// in every theme ([StashTokens.placeholderFill] /
  /// [StashTokens.placeholderInk]).
  final Color placeholderFill;
  final Color placeholderInk;

  /// Dark plate under a studio logo ([StashTokens.logoPlate], D114).
  final Color logoPlate;

  /// Pressed step for a customized accent that has no mockup pressed
  /// value: the accent darkened by 12%.
  static Color pressedStep(Color accent) =>
      Color.lerp(accent, StashTokens.mediaShadow, 0.12)!;

  /// Accent-colored words (APPU-3): the accent itself where it reads on a
  /// card. Else the link role when that is a step of the same color, else
  /// (a picked accent) the accent nudged until it reads, so it keeps
  /// tinting the words. Classic Stash takes [link] under the same test on
  /// its sheets (APPU-4). Fills, icons and progress keep [action].
  Color get accentText {
    if (!accentFills &&
        contrast(action, card) >= 4.5 &&
        contrast(action, raised) >= 4.5) {
      return action;
    }
    final double gap =
        (HSLColor.fromColor(action).hue - HSLColor.fromColor(link).hue).abs();
    if (math.min(gap, 360 - gap) <= 15) return link;
    return nudgeLightness(
      action,
      <Color>[wall, surface, card, raised, fill],
      4.5,
      lighter: luminance(wall) < 0.25,
    );
  }

  /// Soft accent container fill (audit `accent-soft`).
  Color get actionSoft =>
      action.withValues(alpha: StashTokens.accentSoftOpacity);

  /// Fill and ink of primary (filled) buttons.
  Color get primaryFill => accentFills ? action : neutralFill;
  Color get onPrimaryFill => accentFills ? onAction : onNeutralFill;

  /// Selected filter chip: fill, border, label and check icon.
  Color get selectedFill => accentFills ? actionSoft : neutralFill;
  Color get selectedBorder => accentFills ? action : neutralFill;
  Color get onSelected => accentFills ? textPrimary : onNeutralFill;
  Color get selectedIcon => accentFills ? action : onNeutralFill;

  /// Marker color set 0–5 (prototype `--marker-0..5`: star, accent, like,
  /// success, warning, link).
  List<Color> get markers => <Color>[star, action, like, success, queued, link];

  /// Marker color for [index]; indexes wrap around the six-color set.
  Color marker(int index) {
    final List<Color> set = markers;
    return set[index.abs() % set.length];
  }

  @override
  StashPalette copyWith({
    Color? action,
    Color? onAction,
    Color? like,
    double? filledStateLayerScale,
  }) => StashPalette(
    action: action ?? this.action,
    onAction: onAction ?? this.onAction,
    like: like ?? this.like,
    star: star,
    starEmpty: starEmpty,
    queued: queued,
    danger: danger,
    dangerInk: dangerInk,
    onDanger: onDanger,
    success: success,
    link: link,
    textPrimary: textPrimary,
    textMuted: textMuted,
    textTertiary: textTertiary,
    wall: wall,
    surface: surface,
    card: card,
    cardHover: cardHover,
    raised: raised,
    fill: fill,
    fillStrong: fillStrong,
    outline: outline,
    outlineVariant: outlineVariant,
    skeleton: skeleton,
    skeletonHighlight: skeletonHighlight,
    mediaPill: mediaPill,
    mediaShadow: mediaShadow,
    mediaScrim: mediaScrim,
    mediaInk: mediaInk,
    ribbonTrack: ribbonTrack,
    ribbonTrackLinked: ribbonTrackLinked,
    seekRail: seekRail,
    seekBuffered: seekBuffered,
    inverseSurface: inverseSurface,
    onInverseSurface: onInverseSurface,
    inverseAction: inverseAction,
    actionPressed: action == null ? actionPressed : pressedStep(action),
    accentFills: accentFills,
    neutralFill: neutralFill,
    onNeutralFill: onNeutralFill,
    placeholderFill: placeholderFill,
    placeholderInk: placeholderInk,
    logoPlate: logoPlate,
    filledStateLayerScale: filledStateLayerScale ?? this.filledStateLayerScale,
  );

  @override
  StashPalette lerp(StashPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return StashPalette(
      action: l(action, other.action),
      onAction: l(onAction, other.onAction),
      like: l(like, other.like),
      star: l(star, other.star),
      starEmpty: l(starEmpty, other.starEmpty),
      queued: l(queued, other.queued),
      danger: l(danger, other.danger),
      dangerInk: l(dangerInk, other.dangerInk),
      onDanger: l(onDanger, other.onDanger),
      success: l(success, other.success),
      link: l(link, other.link),
      textPrimary: l(textPrimary, other.textPrimary),
      textMuted: l(textMuted, other.textMuted),
      textTertiary: l(textTertiary, other.textTertiary),
      wall: l(wall, other.wall),
      surface: l(surface, other.surface),
      card: l(card, other.card),
      cardHover: l(cardHover, other.cardHover),
      raised: l(raised, other.raised),
      fill: l(fill, other.fill),
      fillStrong: l(fillStrong, other.fillStrong),
      outline: l(outline, other.outline),
      outlineVariant: l(outlineVariant, other.outlineVariant),
      skeleton: l(skeleton, other.skeleton),
      skeletonHighlight: l(skeletonHighlight, other.skeletonHighlight),
      mediaPill: l(mediaPill, other.mediaPill),
      mediaShadow: l(mediaShadow, other.mediaShadow),
      mediaScrim: l(mediaScrim, other.mediaScrim),
      mediaInk: l(mediaInk, other.mediaInk),
      ribbonTrack: l(ribbonTrack, other.ribbonTrack),
      ribbonTrackLinked: l(ribbonTrackLinked, other.ribbonTrackLinked),
      seekRail: l(seekRail, other.seekRail),
      seekBuffered: l(seekBuffered, other.seekBuffered),
      inverseSurface: l(inverseSurface, other.inverseSurface),
      onInverseSurface: l(onInverseSurface, other.onInverseSurface),
      inverseAction: l(inverseAction, other.inverseAction),
      actionPressed: l(actionPressed, other.actionPressed),
      accentFills: t < 0.5 ? accentFills : other.accentFills,
      neutralFill: l(neutralFill, other.neutralFill),
      onNeutralFill: l(onNeutralFill, other.onNeutralFill),
      placeholderFill: l(placeholderFill, other.placeholderFill),
      placeholderInk: l(placeholderInk, other.placeholderInk),
      logoPlate: l(logoPlate, other.logoPlate),
      filledStateLayerScale:
          filledStateLayerScale +
          (other.filledStateLayerScale - filledStateLayerScale) * t,
    );
  }
}

/// System status and navigation bar style for theme [colors] (D40): dark
/// icons on a light theme (Natural Light), light icons on the dark ones.
/// The status bar stays transparent (the app draws under it); the
/// navigation bar takes the theme's opaque tab-bar tone so its icons are
/// readable where the system does not draw the app behind it.
SystemUiOverlayStyle stashSystemOverlayStyle(StashThemeColors colors) {
  final bool light = colors.brightness == Brightness.light;
  final Brightness icons = light ? Brightness.dark : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    // iOS: the brightness of the bar's background, not of its icons.
    statusBarBrightness: colors.brightness,
    systemNavigationBarColor: colors.tabBarBackground.withValues(alpha: 1),
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
  );
}

/// Applies the current theme's [stashSystemOverlayStyle] to the whole app
/// (placed around the router output). Screens with their own look (the
/// player, Reels, the image viewer) set a style of their own below it.
class StashSystemBars extends StatelessWidget {
  const StashSystemBars({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SystemUiOverlayStyle style =
        theme.appBarTheme.systemOverlayStyle ??
        (theme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light);
    return AnnotatedRegion<SystemUiOverlayStyle>(value: style, child: child);
  }
}
