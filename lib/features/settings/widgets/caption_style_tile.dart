import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../catalog/setting_definitions.dart';
import '../catalog/settings_strings.dart';
import '../prefs/app_preferences.dart';
import '../state/settings_providers.dart';
import 'settings_text.dart';

/// Settings > Playback > "Caption style": the player sheet's caption
/// size and background in one row (D50), kept across restarts. The same
/// two values the player's caption options change.
class CaptionStyleTile extends ConsumerWidget {
  const CaptionStyleTile({super.key});

  static const Key tileKey = ValueKey<String>('settings-app-captionStyle');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final (int size, int background) = ref.watch(
      appPreferencesProvider.select(
        (AppPreferences p) => (p.captionSize, p.captionBackground),
      ),
    );
    return ListTile(
      key: tileKey,
      title: Text(SettingsStrings.fieldLabel(l, 'captionStyle')),
      // The value can be long ("150% · None (outlined text)"): it wraps
      // under the label instead of squeezing it (200% text).
      subtitle: Text(
        '${SettingsText.appValue(l, ValueUnit.captionSize, size)} · '
        '${SettingsText.appValue(l, ValueUnit.captionBackground, background)}',
        style: TextStyle(color: StashPalette.of(context).accentText),
      ),
      onTap: () {
        ref.read(focusedSettingProvider.notifier).set('captionStyle');
        showDialog<void>(
          context: context,
          builder: (BuildContext c) => const _CaptionStyleDialog(),
        );
      },
    );
  }
}

class _CaptionStyleDialog extends ConsumerWidget {
  const _CaptionStyleDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AppPreferences p = ref.watch(appPreferencesProvider);
    final AppPreferencesController ctl = ref.read(
      appPreferencesProvider.notifier,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space5,
        StashTokens.space3,
        StashTokens.space5,
        StashTokens.space1,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
    Widget options(String id, int selected, ValueUnit unit) {
      final AppFieldDef d = AppPreferences.def(id);
      return RadioGroup<int>(
        groupValue: selected,
        onChanged: (int? v) {
          if (v != null) ctl.set(id, v);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final num c in d.choices)
              RadioListTile<int>(
                key: ValueKey<String>('caption-style-$id-$c'),
                value: c.toInt(),
                title: Text(SettingsText.appValue(l, unit, c)),
              ),
          ],
        ),
      );
    }

    return AlertDialog(
      title: Text(SettingsStrings.fieldLabel(l, 'captionStyle')),
      contentPadding: const EdgeInsets.symmetric(vertical: StashTokens.space3),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            heading(l.playerCaptionSize),
            options('captionSize', p.captionSize, ValueUnit.captionSize),
            heading(l.playerCaptionBackground),
            options(
              'captionBackground',
              p.captionBackground,
              ValueUnit.captionBackground,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('caption-style-done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.settingsDone),
        ),
      ],
    );
  }
}
