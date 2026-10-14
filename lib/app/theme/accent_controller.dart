import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'theme_roles.dart';
import 'theme_setup.dart';
import 'theme_math.dart';
import 'toasty_button_style.dart';

/// Live accent pair for the appearance customizer (DESIGN-SYSTEM: the
/// customizer rewrites `accent/action` and `accent/like` at runtime while
/// every consumer keeps reading the same semantic names).
///
/// A null color means "not customized": the current theme's own accent
/// applies (D40: the customizer applies on top of any theme). [baseline]
/// is the all-default pair.
///
/// [Accent.action] flows into the theme through [themeProvider].
/// [Accent.like] is a favorite-only state color: widgets read it from the
/// theme's `StashPalette`, because state colors are never promoted into
/// generic ColorScheme roles (DESIGN-SYSTEM §1 strict role map).
class Accent {
  const Accent({this.action, this.like});

  /// Primary action, focus, and playback accent; null: the theme's own.
  final Color? action;

  /// Favorite/like accent; null: the theme's own.
  final Color? like;

  /// No customization: the theme's own accents. The app boots with it and
  /// [AccentController.reset] restores it.
  static const Accent baseline = Accent();

  /// Effective action accent on theme [colors].
  Color actionOn(StashThemeColors colors) => action ?? colors.accent;

  /// Effective like accent on theme [colors].
  Color likeOn(StashThemeColors colors) => like ?? colors.like;

  @override
  bool operator ==(Object other) =>
      other is Accent && other.action == action && other.like == like;

  @override
  int get hashCode => Object.hash(action, like);
}

/// Holds the current [Accent]; the customizer calls [setAction], [setLike],
/// and [reset]. Riverpod skips notifications when the new state equals the
/// old one ([Accent.==]), so re-selecting an unchanged color does not
/// rebuild listeners.
class AccentController extends Notifier<Accent> {
  @override
  Accent build() => Accent.baseline;

  /// Rewrites the action accent (null: theme default) and leaves the like
  /// accent untouched.
  void setAction(Color? color) {
    state = Accent(action: color, like: state.like);
  }

  /// Rewrites the like accent (null: theme default) and leaves the action
  /// accent untouched.
  void setLike(Color? color) {
    state = Accent(action: state.action, like: color);
  }

  /// Restores the theme's own accents.
  void reset() {
    state = Accent.baseline;
  }
}

/// Current accent pair (Riverpod — ADR-02).
final NotifierProvider<AccentController, Accent> accentProvider =
    NotifierProvider<AccentController, Accent>(AccentController.new);

/// Holds what the person chose in Settings > Appearance (D96, D101): the
/// mode, the dark and light looks, depth and warmth, and the custom themes.
/// The app preferences load it at start-up and write every change; the
/// live theme below rebuilds from it (custom palettes are rebuilt from
/// their recipes, so this holds no colors).
class ThemeSetupController extends Notifier<ThemeSetup> {
  @override
  ThemeSetup build() => ThemeSetup.fallback;

  /// Replaces the setup (repaired first: see [ThemeSetup.sanitized]).
  void set(ThemeSetup setup) {
    state = setup.sanitized();
  }
}

/// Current theme setup.
final NotifierProvider<ThemeSetupController, ThemeSetup> themeSetupProvider =
    NotifierProvider<ThemeSetupController, ThemeSetup>(
      ThemeSetupController.new,
    );

/// The phone's own dark or light mode, for "Follow phone setting" (D96.3A).
/// Updates when the phone switches.
class PlatformBrightnessController extends Notifier<Brightness>
    with WidgetsBindingObserver {
  @override
  Brightness build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  @override
  void didChangePlatformBrightness() {
    state = WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }
}

final NotifierProvider<PlatformBrightnessController, Brightness>
platformBrightnessProvider =
    NotifierProvider<PlatformBrightnessController, Brightness>(
      PlatformBrightnessController.new,
    );

/// The phone's brightness when the mode follows it, else dark (unused).
Brightness _platformFor(Ref ref, ThemeSetup setup) =>
    setup.mode == ThemeMode.system
    ? ref.watch(platformBrightnessProvider)
    : Brightness.dark;

/// The built-in look behind the look in use (a custom theme gives the
/// default of its family).
final Provider<StashThemeId> themeIdProvider = Provider<StashThemeId>((ref) {
  final ThemeSetup setup = ref.watch(themeSetupProvider);
  return setup.effectiveId(_platformFor(ref, setup));
});

/// Color set of the look in use.
final Provider<StashThemeColors> themeColorsProvider =
    Provider<StashThemeColors>((ref) {
      final ThemeSetup setup = ref.watch(themeSetupProvider);
      return setup.effective(_platformFor(ref, setup));
    });

/// Whether [setup]'s look at [dark] is a custom theme (D101): the one
/// definition behind [customLookInUseProvider], [themeProvider] and
/// [playerThemeProvider]. A null [dark] asks for the look in use; true
/// forces the dark look (the watch page keeps it in a light theme,
/// D96.3C).
bool _customInUse(Ref ref, ThemeSetup setup, {bool? dark}) {
  final bool d = dark ?? setup.usesDark(_platformFor(ref, setup));
  return CustomTheme.isCustomId(setup.lookOf(dark: d));
}

/// True when the look in use is a custom theme (D101). Its own accent and
/// like win over Settings > Accent while it is active (OC194 F1); the
/// global pair applies to the built-in looks only.
final Provider<bool> customLookInUseProvider = Provider<bool>((ref) {
  final ThemeSetup setup = ref.watch(themeSetupProvider);
  return _customInUse(ref, setup);
});

/// App theme derived from the chosen theme and the live accent: watching
/// both here means any theme switch or customizer change rebuilds
/// [ThemeData] — the "live color customizer rewrites the same semantic
/// tokens" flow from DESIGN-SYSTEM, on top of the D40 theme choice.
///
/// A custom theme keeps its own accent and like (the editor preview shows
/// the same); the global accent applies to built-in looks, run through the
/// same guard-rails a custom theme gets (OC194 F1).
final Provider<ThemeData> themeProvider = Provider<ThemeData>((ref) {
  final StashThemeColors colors = ref.watch(themeColorsProvider);
  final ThemeSetup setup = ref.watch(themeSetupProvider);
  if (_customInUse(ref, setup)) {
    return buildStashTheme(colors);
  }
  final Accent accent = ref.watch(accentProvider);
  final StashThemeId look = setup.effectiveId(_platformFor(ref, setup));
  return buildThemeWithToastyButtonStyle(
    withReadableAccents(colors, accent),
    look: look,
    amber:
        (look == StashThemeId.toasty || look == StashThemeId.toastyLight) &&
        ref.watch(toastyAmberButtonsProvider),
  );
});

/// D96.3C: in a light look the watch page (player, title, actions, Up
/// next) stays in the chosen dark look, like a cinema. Null when the look
/// in use is dark already. The dark look's own accent and like win when it
/// is a custom theme, like [themeProvider] (OC194 F1).
final Provider<ThemeData?> playerThemeProvider = Provider<ThemeData?>((ref) {
  final StashThemeColors colors = ref.watch(themeColorsProvider);
  if (colors.brightness == Brightness.dark) return null;
  final ThemeSetup setup = ref.watch(themeSetupProvider);
  final StashThemeColors dark = setup.colorsOf(dark: true);
  if (_customInUse(ref, setup, dark: true)) {
    return buildStashTheme(dark);
  }
  final Accent accent = ref.watch(accentProvider);
  final StashThemeId? look = StashThemeId.tryParse(setup.darkLook);
  return buildThemeWithToastyButtonStyle(
    withReadableAccents(dark, accent),
    look: look,
    amber: look == StashThemeId.toasty && ref.watch(toastyAmberButtonsProvider),
  );
});

/// The accent pair the app actually shows on [colors]: a custom theme's
/// own pair, else the guarded global pair (OC194 F1).
Accent appliedAccent(
  StashThemeColors colors,
  Accent accent, {
  required bool custom,
}) {
  if (custom) return Accent(action: colors.accent, like: colors.like);
  final StashThemeColors applied = withReadableAccents(colors, accent);
  return Accent(action: applied.accent, like: applied.like);
}

/// [colors] with the global [accent] applied the way [ThemeRecipe.derive]
/// applies a custom theme's own colors: the accent and the like clear 3:1
/// on the wall, card and raised grounds (graphics), the pressed accent
/// clears 3:1 on the wall, links follow the accent only when it clears the
/// 4.5:1 text floor on every text ground, and the ink on the accent stays
/// readable. A null field keeps the theme's own color.
StashThemeColors withReadableAccents(StashThemeColors colors, Accent accent) {
  if (accent.action == null && accent.like == null) return colors;
  final bool dk = colors.brightness == Brightness.dark;
  final List<Color> g3 = <Color>[colors.wall, colors.card, colors.raised];
  final Map<String, Color> roles = colors.toRoles();
  if (accent.action != null) {
    final Color action = nudgeLightness(accent.action!, g3, 3, lighter: dk);
    roles['accent'] = action;
    roles['accentPressed'] = nudgeLightness(
      StashPalette.pressedStep(action),
      <Color>[colors.wall],
      3,
      lighter: dk,
    );
    final List<Color> texts = <Color>[
      colors.wall,
      colors.surface,
      colors.card,
      colors.raised,
      colors.fill,
    ];
    roles['link'] = minContrast(action, texts) >= 4.5 ? action : colors.link;
    const Color ink = Color(0xFF0F0F0F);
    const Color white = Color(0xFFFFFFFF);
    roles['onAccent'] = contrast(colors.onAccent, action) >= 4.5
        ? colors.onAccent
        : (contrast(ink, action) >= contrast(white, action) ? ink : white);
  }
  if (accent.like != null) {
    roles['like'] = nudgeLightness(accent.like!, g3, 3, lighter: dk);
  }
  return stashColorsFromRoles(
    roles,
    brightness: colors.brightness,
    accentFills: colors.accentFills,
  );
}

/// [colors] with the ink on the accent switched to near-black or white when
/// a picked accent [action] would make the theme's own ink unreadable
/// (below 4.5:1). Without a picked accent, or when the ink still reads,
/// [colors] itself comes back.
StashThemeColors withReadableAccentInk(StashThemeColors colors, Color? action) {
  if (action == null || contrast(colors.onAccent, action) >= 4.5) return colors;
  final Color dark = colorFromHex('#0F0F0F')!;
  final Color light = colorFromHex('#FFFFFF')!;
  final Color ink = contrast(dark, action) >= contrast(light, action)
      ? dark
      : light;
  final Map<String, Color> roles = colors.toRoles()..['onAccent'] = ink;
  return stashColorsFromRoles(
    roles,
    brightness: colors.brightness,
    accentFills: colors.accentFills,
  );
}
