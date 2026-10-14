import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme/theme_colors.dart';
import '../../../app/theme/theme_recipe.dart';
import '../../../app/theme/theme_setup.dart';

/// Storage of the Appearance choices (D96, D101) in shared_preferences,
/// under the same `champ.app.` prefix as the other app preferences. They
/// stay on this device (D101.5).
///
/// * `champ.app.themeMode`: `dark`, `light` or `system`.
/// * `champ.app.themeDark`, `champ.app.themeLight`: the chosen look of each
///   family, a [StashThemeId.name] or a custom theme id.
/// * `champ.app.themeDepthDark`, `champ.app.themeDepthLight`,
///   `champ.app.themeWarmthLight`: the depth and warmth steps of the
///   built-in ladder looks.
/// * `champ.app.customThemes`: a JSON list of
///   `{"id":"custom-1","n":"Name","r":<recipe>}` where the recipe is
///   [ThemeRecipe.toJson]. Only recipes are stored (D101.7): the palette is
///   rebuilt, and its contrast checks re-run, on every start.
/// * `champ.app.theme` (the D40 key): the last built-in look picked; it is
///   also what a device that never saved the keys above migrates from.
abstract final class ThemeSetupStore {
  static const String _p = 'champ.app.';
  static const String modeKey = '${_p}themeMode';
  static const String darkKey = '${_p}themeDark';
  static const String lightKey = '${_p}themeLight';
  static const String depthDarkKey = '${_p}themeDepthDark';
  static const String depthLightKey = '${_p}themeDepthLight';
  static const String warmthLightKey = '${_p}themeWarmthLight';
  static const String customsKey = '${_p}customThemes';
  static const String legacyThemeKey = '${_p}theme';

  static String? _string(SharedPreferences p, String key) {
    final Object? v = p.get(key);
    return v is String ? v : null;
  }

  static int? _int(SharedPreferences p, String key) {
    final Object? v = p.get(key);
    return v is int ? v : null;
  }

  static ThemeMode? _mode(String? name) => switch (name) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
    'system' => ThemeMode.system,
    _ => null,
  };

  static String modeName(ThemeMode m) => switch (m) {
    ThemeMode.dark => 'dark',
    ThemeMode.light => 'light',
    ThemeMode.system => 'system',
  };

  /// The stored custom themes; an entry that cannot be read is skipped.
  static List<CustomTheme> readCustoms(String? json) {
    if (json == null) return const <CustomTheme>[];
    try {
      final Object? list = jsonDecode(json);
      if (list is! List) return const <CustomTheme>[];
      final List<CustomTheme> out = <CustomTheme>[];
      for (final Object? e in list) {
        if (e is! Map) continue;
        final Object? id = e['id'];
        final Object? name = e['n'];
        final ThemeRecipe? recipe = ThemeRecipe.fromJson(e['r']);
        if (id is! String || recipe == null) continue;
        out.add(
          CustomTheme(id: id, name: name is String ? name : id, recipe: recipe),
        );
      }
      return out;
    } catch (_) {
      return const <CustomTheme>[];
    }
  }

  static String writeCustoms(List<CustomTheme> customs) =>
      jsonEncode(<Map<String, Object?>>[
        for (final CustomTheme t in customs)
          <String, Object?>{'id': t.id, 'n': t.name, 'r': t.recipe.toJson()},
      ]);

  /// Reads the setup; a device without the keys above migrates from the
  /// D40 `champ.app.theme` choice (a light look opens in Light mode, any
  /// other in Dark mode), so existing choices are kept (D152.3). A device
  /// with neither the keys nor a legacy choice is a fresh install and gets
  /// the D152 default: follow the phone (Toasty / Toasty Light). Damaged
  /// stored values fall back the same way. The result is repaired
  /// ([ThemeSetup.sanitized]).
  static ThemeSetup read(SharedPreferences p) {
    final StashThemeId? legacy = StashThemeId.tryParse(
      _string(p, legacyThemeKey),
    );
    final ThemeMode? storedMode = _mode(_string(p, modeKey));
    // Migrate missing keys from a valid legacy choice (D152.3), but do
    // not use a stale legacy choice to repair damaged newer keys.
    final ThemeMode mode =
        storedMode ??
        (p.containsKey(modeKey) || legacy == null
            ? ThemeMode.system
            : (legacy.isLight ? ThemeMode.light : ThemeMode.dark));
    final String darkLook =
        _string(p, darkKey) ??
        (!p.containsKey(darkKey) && legacy != null && !legacy.isLight
            ? legacy.name
            : StashThemeId.toasty.name);
    final String lightLook =
        _string(p, lightKey) ??
        (!p.containsKey(lightKey) && legacy != null && legacy.isLight
            ? legacy.name
            : StashThemeId.toastyLight.name);
    int presetDepth(String look, int fallback) {
      final StashThemeId? id = StashThemeId.tryParse(look);
      return id != null && id.onLadder ? id.depthStep : fallback;
    }

    final StashThemeId? lightId = StashThemeId.tryParse(lightLook);
    return ThemeSetup(
      mode: mode,
      darkLook: darkLook,
      lightLook: lightLook,
      darkDepth: _int(p, depthDarkKey) ?? presetDepth(darkLook, 2),
      lightDepth: _int(p, depthLightKey) ?? presetDepth(lightLook, 3),
      lightWarmth:
          _int(p, warmthLightKey) ??
          (lightId != null && lightId.onLadder ? lightId.warmthStep : 0),
      customs: readCustoms(_string(p, customsKey)),
    ).sanitized();
  }

  /// Writes every key of [setup].
  static Future<void> write(SharedPreferences p, ThemeSetup setup) async {
    await p.setString(modeKey, modeName(setup.mode));
    await p.setString(darkKey, setup.darkLook);
    await p.setString(lightKey, setup.lightLook);
    await p.setInt(depthDarkKey, setup.darkDepth);
    await p.setInt(depthLightKey, setup.lightDepth);
    await p.setInt(warmthLightKey, setup.lightWarmth);
    await p.setString(customsKey, writeCustoms(setup.customs));
  }
}
