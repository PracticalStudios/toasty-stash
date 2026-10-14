import 'package:flutter/material.dart';

import 'theme_colors.dart';
import 'theme_ladder.dart';
import 'theme_recipe.dart';

/// A custom theme (D101): a name and a recipe. The palette is rebuilt from
/// the recipe, never stored.
@immutable
class CustomTheme {
  const CustomTheme({
    required this.id,
    required this.name,
    required this.recipe,
  });

  /// Prefix of every custom theme id, so it never equals a built-in look's
  /// [StashThemeId.name].
  static const String idPrefix = 'custom-';

  /// Longest name kept.
  static const int maxNameLength = 40;

  final String id;
  final String name;
  final ThemeRecipe recipe;

  /// True for a theme made on a dark base look (it is listed under Dark
  /// look), false for one made on a light base (listed under Light look).
  bool get dark => recipe.dark;

  DerivedTheme derive() => recipe.derive();

  CustomTheme copyWith({String? name, ThemeRecipe? recipe}) => CustomTheme(
    id: id,
    name: name ?? this.name,
    recipe: recipe ?? this.recipe,
  );

  @override
  bool operator ==(Object other) =>
      other is CustomTheme &&
      other.id == id &&
      other.name == name &&
      other.recipe == recipe;

  @override
  int get hashCode => Object.hash(id, name, recipe);

  static bool isCustomId(String id) => id.startsWith(idPrefix);

  /// Name trimmed and cut to [maxNameLength]; empty when nothing is left.
  static String cleanName(String name) {
    final String t = name.trim();
    return t.length > maxNameLength ? t.substring(0, maxNameLength).trim() : t;
  }
}

/// What the person chose in Settings > Appearance (D96, D101): the mode
/// (dark, light, or follow the phone), one dark look and one light look, the
/// depth and warmth of the built-in ladder looks, and the custom themes.
///
/// A look is a [StashThemeId.name] or a [CustomTheme.id]. The depth and
/// warmth values apply to whichever ladder look (Natural Dark, Graphite,
/// Black; Natural Light, Soft, Paper) is selected in that family.
@immutable
class ThemeSetup {
  const ThemeSetup({
    this.mode = ThemeMode.system,
    this.darkLook = 'toasty',
    this.lightLook = 'toastyLight',
    this.darkDepth = 2,
    this.lightDepth = 3,
    this.lightWarmth = 0,
    this.customs = const <CustomTheme>[],
  });

  /// At most this many custom themes (dark and light together).
  static const int maxCustom = 12;

  /// The setup of an install without saved choices (D152): Toasty,
  /// following the phone setting (Toasty when it is dark, Toasty Light
  /// when it is light). Buttons stay Cream (D146, D152.2).
  static const ThemeSetup fallback = ThemeSetup();

  static const List<StashThemeId> darkLooks = <StashThemeId>[
    StashThemeId.naturalDark,
    StashThemeId.graphite,
    StashThemeId.black,
    StashThemeId.naturalDim,
    StashThemeId.classic,
    StashThemeId.toasty,
  ];
  static const List<StashThemeId> lightLooks = <StashThemeId>[
    StashThemeId.naturalLight,
    StashThemeId.soft,
    StashThemeId.paper,
    StashThemeId.toastyLight,
  ];

  final ThemeMode mode;
  final String darkLook;
  final String lightLook;
  final int darkDepth;
  final int lightDepth;
  final int lightWarmth;
  final List<CustomTheme> customs;

  CustomTheme? customById(String id) {
    for (final CustomTheme t in customs) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Custom themes listed under the Dark look ([dark]) or Light look list.
  List<CustomTheme> customsFor({required bool dark}) => <CustomTheme>[
    for (final CustomTheme t in customs)
      if (t.dark == dark) t,
  ];

  bool get canAddCustom => customs.length < maxCustom;

  /// The selected look id of the dark or light family.
  String lookOf({required bool dark}) => dark ? darkLook : lightLook;

  /// True when the dark family is used: mode dark, or follow-phone while
  /// the phone is dark ([platform]).
  bool usesDark(Brightness platform) => switch (mode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system => platform == Brightness.dark,
  };

  /// Colors of the [dark] or light family's selected look. A damaged or
  /// unknown stored look falls back to the D152 default (Toasty /
  /// Toasty Light).
  StashThemeColors colorsOf({required bool dark}) {
    final String look = lookOf(dark: dark);
    final CustomTheme? custom = customById(look);
    if (custom != null) return custom.derive().colors;
    final StashThemeId id =
        StashThemeId.tryParse(look) ??
        (dark ? StashThemeId.toasty : StashThemeId.toastyLight);
    if (!id.onLadder) return id.colors;
    final int depth = dark ? darkDepth : lightDepth;
    final int warmth = dark ? 0 : lightWarmth;
    if (depth == id.depthStep && warmth == (dark ? 0 : id.warmthStep)) {
      return id.colors;
    }
    return ThemeRecipe(
      dark: dark,
      depth: depth,
      warmth: warmth,
    ).derive().colors;
  }

  /// Colors in use, for a phone that is in [platform] brightness.
  StashThemeColors effective(Brightness platform) =>
      colorsOf(dark: usesDark(platform));

  /// The built-in look behind the look in use (a custom theme gives the
  /// default of its family), for callers that only know [StashThemeId].
  /// A damaged or unknown stored look falls back to the D152 default.
  StashThemeId effectiveId(Brightness platform) {
    final bool dark = usesDark(platform);
    return StashThemeId.tryParse(lookOf(dark: dark)) ??
        (dark ? StashThemeId.toasty : StashThemeId.toastyLight);
  }

  ThemeSetup copyWith({
    ThemeMode? mode,
    String? darkLook,
    String? lightLook,
    int? darkDepth,
    int? lightDepth,
    int? lightWarmth,
    List<CustomTheme>? customs,
  }) => ThemeSetup(
    mode: mode ?? this.mode,
    darkLook: darkLook ?? this.darkLook,
    lightLook: lightLook ?? this.lightLook,
    darkDepth: darkDepth ?? this.darkDepth,
    lightDepth: lightDepth ?? this.lightDepth,
    lightWarmth: lightWarmth ?? this.lightWarmth,
    customs: customs ?? this.customs,
  );

  /// Repairs a stored setup: at most [maxCustom] custom themes with unique
  /// ids and names, looks that exist and sit in their own family, depth and
  /// warmth inside their ranges.
  ThemeSetup sanitized() {
    final Set<String> seen = <String>{};
    final List<CustomTheme> kept = <CustomTheme>[];
    for (final CustomTheme t in customs) {
      if (kept.length >= maxCustom) break;
      final String name = CustomTheme.cleanName(t.name);
      if (!CustomTheme.isCustomId(t.id) || !seen.add(t.id)) continue;
      kept.add(
        CustomTheme(
          id: t.id,
          name: name.isEmpty ? t.id : name,
          recipe: t.recipe.normalized(),
        ),
      );
    }
    String fix(String look, {required bool dark}) {
      final CustomTheme? custom = kept
          .where((CustomTheme t) => t.id == look)
          .firstOrNull;
      if (custom != null) {
        return custom.dark == dark ? look : _fallbackLook(dark);
      }
      final StashThemeId? id = StashThemeId.tryParse(look);
      if (id != null && id.isLight != dark) return id.name;
      return _fallbackLook(dark);
    }

    return ThemeSetup(
      mode: mode,
      darkLook: fix(darkLook, dark: true),
      lightLook: fix(lightLook, dark: false),
      darkDepth: darkDepth.clamp(0, StashLadder.darkSteps - 1).toInt(),
      lightDepth: lightDepth.clamp(0, StashLadder.lightSteps - 1).toInt(),
      lightWarmth: lightWarmth
          .clamp(StashLadder.warmthMin, StashLadder.warmthMax)
          .toInt(),
      customs: List<CustomTheme>.unmodifiable(kept),
    );
  }

  /// The look a family falls back to when its stored look is damaged or
  /// unknown (D152 default: Toasty, Toasty Light).
  static String _fallbackLook(bool dark) =>
      (dark ? StashThemeId.toasty : StashThemeId.toastyLight).name;

  @override
  bool operator ==(Object other) =>
      other is ThemeSetup &&
      other.mode == mode &&
      other.darkLook == darkLook &&
      other.lightLook == lightLook &&
      other.darkDepth == darkDepth &&
      other.lightDepth == lightDepth &&
      other.lightWarmth == lightWarmth &&
      _sameCustoms(other.customs, customs);

  static bool _sameCustoms(List<CustomTheme> a, List<CustomTheme> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    mode,
    darkLook,
    lightLook,
    darkDepth,
    lightDepth,
    lightWarmth,
    Object.hashAll(customs),
  );
}
