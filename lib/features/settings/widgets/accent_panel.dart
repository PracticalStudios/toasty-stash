import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../prefs/app_preferences.dart';
import 'color_picker.dart';

/// Accent presets from the prototype color sheet (action accent; the like
/// accent keeps the theme's own unless changed). "default" is the current
/// theme's own pair (D40).
class AccentPreset {
  const AccentPreset(this.id, this.accent);
  final String id;
  final Accent accent;
}

const List<AccentPreset> accentPresets = <AccentPreset>[
  AccentPreset('default', Accent.baseline),
  AccentPreset('midnight', Accent(action: StashTokens.accentMidnight)),
  AccentPreset('warm', Accent(action: StashTokens.accentWarm)),
  AccentPreset(
    'lavender',
    Accent(action: StashTokens.accentLavender, like: StashTokens.likeLavender),
  ),
];

String _presetLabel(AppLocalizations l, String id) => switch (id) {
  'midnight' => l.settingsAccentPresetMidnight,
  'warm' => l.settingsAccentPresetWarm,
  'lavender' => l.settingsAccentPresetLavender,
  _ => l.settingsAccentPresetDefault,
};

/// WCAG contrast ratio of [a] against [b].
double contrastRatio(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Parses `#RRGGBB` (or `RRGGBB`); null when invalid.
Color? parseHexColor(String text) {
  final String t = text.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(t)) return null;
  return Color(0xFF000000 | int.parse(t, radix: 16));
}

String hexOf(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Live accent customizer (D8): action and like accents (each opens the
/// D96 color picker: swatches, hue and hex), presets, reset.
/// Changes apply to the whole app at once and are stored on this device.
class AccentPanel extends ConsumerWidget {
  const AccentPanel({super.key});

  static const double _minContrast = 4.5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Accent accent = ref.watch(
      appPreferencesProvider.select((AppPreferences p) => p.accent),
    );
    final StashThemeColors theme = ref.watch(themeColorsProvider);
    final bool custom = ref.watch(customLookInUseProvider);
    final Accent applied = appliedAccent(theme, accent, custom: custom);
    final StashPalette palette = StashPalette.of(context);
    final AppPreferencesController prefs = ref.read(
      appPreferencesProvider.notifier,
    );

    Widget colorRow(
      String key,
      String label,
      String desc,
      Color color,
      Future<void> Function(Color) apply,
    ) {
      final double ratio = contrastRatio(color, palette.wall);
      return ListTile(
        key: ValueKey<String>(key),
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: palette.outline),
          ),
        ),
        title: Text(label),
        subtitle: Text(
          ratio < _minContrast
              ? '$desc\n${l.settingsAccentLowContrast(ratio.toStringAsFixed(1))}'
              : desc,
        ),
        trailing: Text(hexOf(color)),
        onTap: () async {
          final Color? picked = await showColorPickerDialog(
            context,
            title: label,
            initial: color,
          );
          if (picked != null) await apply(picked);
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (custom)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space3,
              StashTokens.space4,
              0,
            ),
            child: Text(
              l.settingsAccentCustomThemeNote,
              key: const ValueKey<String>('accent-custom-note'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.textMuted),
            ),
          ),
        colorRow(
          'accent-action',
          l.settingsAccentAction,
          l.settingsAccentActionDesc,
          applied.action!,
          prefs.setAccentAction,
        ),
        colorRow(
          'accent-like',
          l.settingsAccentLike,
          l.settingsAccentLikeDesc,
          applied.like!,
          prefs.setAccentLike,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            StashTokens.space1,
          ),
          child: Text(
            l.settingsAccentPresets,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
          child: Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              for (final AccentPreset p in accentPresets)
                ChoiceChip(
                  key: ValueKey<String>('accent-preset-${p.id}'),
                  avatar: CircleAvatar(
                    backgroundColor: p.accent.actionOn(theme),
                  ),
                  label: Text(_presetLabel(l, p.id)),
                  selected: accent == p.accent,
                  onSelected: (_) => prefs.setAccent(p.accent),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(StashTokens.space4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const ValueKey<String>('accent-reset'),
              onPressed: accent == Accent.baseline ? null : prefs.resetAccent,
              icon: const Icon(Icons.restart_alt),
              label: Text(l.settingsAccentReset),
            ),
          ),
        ),
      ],
    );
  }
}
