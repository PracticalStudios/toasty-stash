import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/theme_colors.dart';
import '../../../app/theme/theme_ladder.dart';
import '../../../app/theme/theme_recipe.dart';
import '../../../app/theme/theme_setup.dart';
import '../../../core/logging.dart';
import 'app_preferences.dart';
import 'theme_setup_store.dart';

/// What [ThemeActions.delete] took out, so the Undo toast can put it back
/// (D101.2: Delete shows a 5-second toast with Undo).
@immutable
class DeletedTheme {
  const DeletedTheme({
    required this.theme,
    required this.index,
    required this.before,
  });

  final CustomTheme theme;

  /// Position in the custom list.
  final int index;

  /// The setup before the delete (its look picks and mode come back with
  /// the theme when it was in use).
  final ThemeSetup before;
}

/// Every change of the Appearance choices: updates the live theme at once
/// and writes it to this device. The Appearance screen only calls these.
class ThemeActions {
  ThemeActions(this._ref);
  final Ref _ref;

  ThemeSetup get setup => _ref.read(themeSetupProvider);

  /// Runs [change] once the stored values are read. The load replaces the
  /// setup with the stored one when it ends, so a change made before that
  /// waits for it and builds on the stored setup. Runs at once otherwise.
  Future<T> _afterLoad<T>(Future<T> Function() change) {
    if (!_ref.exists(appPreferencesProvider)) return change();
    if (_ref.read(appPreferencesProvider).loaded) return change();
    return _ref
        .read(appPreferencesProvider.notifier)
        .ready
        .then((_) => change());
  }

  Future<void> _apply(
    ThemeSetup next, {
    bool persist = true,
    String? legacyTheme,
  }) async {
    _ref.read(themeSetupProvider.notifier).set(next);
    if (!persist) return;
    try {
      final SharedPreferences prefs = await _ref.read(
        appPreferencesStorageProvider,
      )();
      await ThemeSetupStore.write(prefs, setup);
      if (legacyTheme != null) {
        await prefs.setString(ThemeSetupStore.legacyThemeKey, legacyTheme);
      }
    } catch (e) {
      logger.warn('Could not store the theme choices: $e');
    }
  }

  /// Picks a look: a [StashThemeId.name] or a custom theme id. Picking a
  /// dark look while the mode is Light (or a light look while it is Dark)
  /// switches the mode; under "Follow phone setting" the mode stays. A
  /// ladder look sets the depth (and warmth) to its own step.
  Future<void> chooseLook(String look) {
    final StashThemeId? id = StashThemeId.tryParse(look);
    if (id != null && _ref.exists(appPreferencesProvider)) {
      _ref.read(appPreferencesProvider.notifier).noteEarlyLook(id);
    }
    return _afterLoad(() => _chooseLook(look));
  }

  Future<void> _chooseLook(String look) async {
    final ThemeSetup s = setup;
    final CustomTheme? custom = s.customById(look);
    final StashThemeId? id = StashThemeId.tryParse(look);
    if (custom == null && id == null) return;
    final bool dark = custom != null ? custom.dark : !id!.isLight;
    ThemeMode mode = s.mode;
    if (mode != ThemeMode.system) {
      mode = dark ? ThemeMode.dark : ThemeMode.light;
    }
    ThemeSetup next = dark
        ? s.copyWith(mode: mode, darkLook: look)
        : s.copyWith(mode: mode, lightLook: look);
    if (id != null && id.onLadder) {
      next = dark
          ? next.copyWith(darkDepth: id.depthStep)
          : next.copyWith(lightDepth: id.depthStep, lightWarmth: id.warmthStep);
    }
    await _apply(next, legacyTheme: id?.name);
  }

  /// The mode: dark, light, or follow the phone (D96.3A).
  Future<void> setMode(ThemeMode mode) =>
      _afterLoad(() => _apply(setup.copyWith(mode: mode)));

  /// Background depth of the built-in ladder look in the dark or light
  /// family. With [persist] false only the live value changes (slider
  /// drags); the final value is stored by a later call with [persist] true.
  Future<void> setDepth({
    required bool dark,
    required int step,
    bool persist = true,
  }) => _afterLoad(() => _setDepth(dark: dark, step: step, persist: persist));

  Future<void> _setDepth({
    required bool dark,
    required int step,
    required bool persist,
  }) {
    final int max = dark
        ? StashLadder.darkSteps - 1
        : StashLadder.lightSteps - 1;
    final int v = step.clamp(0, max).toInt();
    return _apply(
      dark ? setup.copyWith(darkDepth: v) : setup.copyWith(lightDepth: v),
      persist: persist,
    );
  }

  /// Warmth of the built-in light ladder look (-3 cool .. +3 Paper).
  Future<void> setWarmth(int step, {bool persist = true}) =>
      _afterLoad(() => _setWarmth(step, persist: persist));

  Future<void> _setWarmth(int step, {required bool persist}) => _apply(
    setup.copyWith(
      lightWarmth: step
          .clamp(StashLadder.warmthMin, StashLadder.warmthMax)
          .toInt(),
    ),
    persist: persist,
  );

  String _nextId(List<CustomTheme> customs) {
    int n = 0;
    for (final CustomTheme t in customs) {
      final int? k = int.tryParse(t.id.substring(CustomTheme.idPrefix.length));
      if (k != null && k > n) n = k;
    }
    return '${CustomTheme.idPrefix}${n + 1}';
  }

  /// The recipe "New theme" starts from in the [dark] or light family: the
  /// look in use there (its depth and warmth), else Natural Dark or Soft.
  ThemeRecipe recipeToStartFrom({required bool dark}) {
    final ThemeSetup s = setup;
    final CustomTheme? custom = s.customById(s.lookOf(dark: dark));
    if (custom != null) return custom.recipe;
    final StashThemeId? id = StashThemeId.tryParse(s.lookOf(dark: dark));
    if (id != null && id.onLadder) {
      return dark
          ? ThemeRecipe(dark: true, depth: s.darkDepth)
          : ThemeRecipe(
              dark: false,
              depth: s.lightDepth,
              warmth: s.lightWarmth,
            );
    }
    return dark
        ? const ThemeRecipe()
        : const ThemeRecipe(dark: false, depth: 3);
  }

  /// Makes "New theme" from the look in use in the [dark] or light family,
  /// selects it and returns it; null at [ThemeSetup.maxCustom] themes.
  Future<CustomTheme?> createCustom({
    required String name,
    required bool dark,
  }) => _afterLoad(() => _createCustom(name: name, dark: dark));

  Future<CustomTheme?> _createCustom({
    required String name,
    required bool dark,
  }) async {
    final ThemeSetup s = setup;
    if (!s.canAddCustom) return null;
    final CustomTheme made = CustomTheme(
      id: _nextId(s.customs),
      name: _name(name, s),
      recipe: recipeToStartFrom(dark: dark),
    );
    await _apply(s.copyWith(customs: <CustomTheme>[...s.customs, made]));
    await chooseLook(made.id);
    return made;
  }

  String _name(String name, ThemeSetup s) {
    final String clean = CustomTheme.cleanName(name);
    return clean.isEmpty ? 'Theme ${s.customs.length + 1}' : clean;
  }

  /// Saves an edited custom theme (recipe and name).
  Future<void> saveCustom(CustomTheme edited) =>
      _afterLoad(() => _saveCustom(edited));

  Future<void> _saveCustom(CustomTheme edited) async {
    final ThemeSetup s = setup;
    if (s.customById(edited.id) == null) return;
    final String clean = CustomTheme.cleanName(edited.name);
    final CustomTheme next = edited.copyWith(
      name: clean.isEmpty ? s.customById(edited.id)!.name : clean,
      recipe: edited.recipe.normalized(),
    );
    await _apply(
      s.copyWith(
        customs: <CustomTheme>[
          for (final CustomTheme t in s.customs)
            if (t.id == next.id) next else t,
        ],
      ),
    );
  }

  /// Copies a custom theme as [name] and returns the copy; null at the
  /// limit or for an unknown id. The copy is not selected.
  Future<CustomTheme?> duplicate(String id, {required String name}) =>
      _afterLoad(() => _duplicate(id, name: name));

  Future<CustomTheme?> _duplicate(String id, {required String name}) async {
    final ThemeSetup s = setup;
    final CustomTheme? from = s.customById(id);
    if (from == null || !s.canAddCustom) return null;
    final CustomTheme copy = CustomTheme(
      id: _nextId(s.customs),
      name: _name(name, s),
      recipe: from.recipe,
    );
    final List<CustomTheme> list = <CustomTheme>[...s.customs];
    list.insert(list.indexOf(from) + 1, copy);
    await _apply(s.copyWith(customs: list));
    return copy;
  }

  /// Renames a custom theme (an empty name changes nothing).
  Future<void> rename(String id, String name) =>
      _afterLoad(() => _rename(id, name));

  Future<void> _rename(String id, String name) async {
    final CustomTheme? t = setup.customById(id);
    if (t == null || CustomTheme.cleanName(name).isEmpty) return;
    await saveCustom(t.copyWith(name: name));
  }

  /// Deletes a custom theme. When it was in use its family falls back to
  /// the D152 default look (Toasty / Toasty Light; the mode is kept). The result lets [restore] undo it.
  Future<DeletedTheme?> delete(String id) => _afterLoad(() => _delete(id));

  Future<DeletedTheme?> _delete(String id) async {
    final ThemeSetup s = setup;
    final CustomTheme? t = s.customById(id);
    if (t == null) return null;
    ThemeSetup next = s.copyWith(
      customs: <CustomTheme>[
        for (final CustomTheme c in s.customs)
          if (c.id != id) c,
      ],
    );
    if (s.darkLook == id) {
      next = next.copyWith(
        darkLook: ThemeSetup.fallback.darkLook,
        darkDepth: ThemeSetup.fallback.darkDepth,
      );
    }
    if (s.lightLook == id) {
      next = next.copyWith(
        lightLook: ThemeSetup.fallback.lightLook,
        lightDepth: ThemeSetup.fallback.lightDepth,
        lightWarmth: ThemeSetup.fallback.lightWarmth,
      );
    }
    await _apply(next);
    return DeletedTheme(theme: t, index: s.customs.indexOf(t), before: s);
  }

  /// Puts a deleted theme back where it was, and re-selects it when it was
  /// in use. Nothing happens when the list has filled up meanwhile.
  Future<void> restore(DeletedTheme deleted) =>
      _afterLoad(() => _restore(deleted));

  Future<void> _restore(DeletedTheme deleted) async {
    final ThemeSetup s = setup;
    if (!s.canAddCustom || s.customById(deleted.theme.id) != null) return;
    final List<CustomTheme> list = <CustomTheme>[...s.customs];
    list.insert(deleted.index.clamp(0, list.length).toInt(), deleted.theme);
    ThemeSetup next = s.copyWith(customs: list);
    final ThemeSetup b = deleted.before;
    if (b.darkLook == deleted.theme.id) {
      next = next.copyWith(darkLook: b.darkLook, darkDepth: b.darkDepth);
    }
    if (b.lightLook == deleted.theme.id) {
      next = next.copyWith(
        lightLook: b.lightLook,
        lightDepth: b.lightDepth,
        lightWarmth: b.lightWarmth,
      );
    }
    await _apply(next);
  }
}

/// The Appearance actions.
final Provider<ThemeActions> themeActionsProvider = Provider<ThemeActions>(
  ThemeActions.new,
);
