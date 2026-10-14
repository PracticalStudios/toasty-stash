import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'theme_roles.dart';

/// Live copy of the stored D146 choice, loaded and set by app preferences,
/// like the existing accent controller. False keeps today's Cream fills.
class ToastyButtonStyleController extends Notifier<bool> {
  @override
  bool build() => false;

  void setAmber(bool amber) => state = amber;
}

final NotifierProvider<ToastyButtonStyleController, bool>
toastyAmberButtonsProvider =
    NotifierProvider<ToastyButtonStyleController, bool>(
      ToastyButtonStyleController.new,
    );

/// D146 changes only the filled-button / selected-chip pair. Retaining
/// accentFills keeps navigation and all other roles exactly as before.
/// The built-in amber wins for this pair even with a customized accent.
StashThemeColors withToastyButtonStyle(
  StashThemeColors colors, {
  required StashThemeId? look,
  required bool amber,
}) {
  if (!amber ||
      (look != StashThemeId.toasty && look != StashThemeId.toastyLight)) {
    return colors;
  }
  final StashThemeColors preset = look!.colors;
  final Map<String, Color> roles = colors.toRoles()
    ..['neutralFill'] = preset.accent
    ..['onNeutralFill'] = preset.onAccent;
  return stashColorsFromRoles(
    roles,
    brightness: colors.brightness,
    accentFills: colors.accentFills,
  );
}

/// Builds the existing theme with D146's pair. Toasty Light's old 12%
/// tint over both fill and text would drop amber text to 4.35:1; scaling
/// it to 8% keeps 4.60:1 and preserves distinct hover/focus/press feedback.
ThemeData buildThemeWithToastyButtonStyle(
  StashThemeColors colors, {
  required StashThemeId? look,
  required bool amber,
}) {
  final ThemeData theme = buildStashTheme(
    withToastyButtonStyle(colors, look: look, amber: amber),
  );
  if (!amber || look != StashThemeId.toastyLight) return theme;
  const double scale = 2 / 3;
  return theme.copyWith(
    extensions: theme.extensions.values.map((extension) {
      if (extension is StashPalette) {
        return extension.copyWith(filledStateLayerScale: scale);
      }
      return extension;
    }),
    filledButtonTheme: FilledButtonThemeData(
      style: theme.filledButtonTheme.style!.copyWith(
        overlayColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          final double opacity =
              states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.focused)
              ? 0.1
              : states.contains(WidgetState.hovered)
              ? 0.08
              : 0;
          return StashThemeColors.toastyLight.onAccent.withValues(
            alpha: opacity * scale,
          );
        }),
      ),
    ),
  );
}
