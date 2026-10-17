import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../catalog/setting_definitions.dart';
import '../catalog/settings_strings.dart';
import '../prefs/app_preferences.dart';
import '../state/settings_providers.dart';
import 'server_field_tile.dart';
import 'settings_text.dart';

/// One app-local preference row; changes apply and persist at once.
class AppFieldTile extends ConsumerWidget {
  const AppFieldTile({super.key, required this.def});

  final AppFieldDef def;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Object value = ref.watch(
      appPreferencesProvider.select((AppPreferences p) => p.valueOf(def.id)),
    );
    final AppPreferencesController prefs = ref.read(
      appPreferencesProvider.notifier,
    );
    final String label = SettingsStrings.fieldLabel(l, def.id);
    final String? desc = SettingsStrings.fieldDesc(l, def.id);
    final Key key = ValueKey<String>('settings-app-${def.id}');

    void set(Object v, {bool persist = true}) {
      ref.read(focusedSettingProvider.notifier).set(def.id);
      prefs.set(def.id, v, persist: persist);
    }

    switch (def.kind) {
      case AppFieldKind.toggle:
        return SwitchListTile(
          key: key,
          title: Text(label),
          subtitle: desc == null ? null : Text(desc),
          value: value == true,
          onChanged: set,
        );
      case AppFieldKind.choice:
        final num current = value as num;
        return ListTile(
          key: key,
          title: Text(label),
          subtitle: desc == null ? null : Text(desc),
          trailing: _valueText(
            context,
            SettingsText.appValue(l, def.unit, current),
            SettingsText.appValueSpoken(l, def.unit, current),
          ),
          onTap: () async {
            ref.read(focusedSettingProvider.notifier).set(def.id);
            final num? picked = await showDialog<num>(
              context: context,
              builder: (BuildContext c) => ChoiceDialog<num>(
                title: label,
                options: <(num, String)>[
                  for (final num c in def.choices)
                    (c, SettingsText.appValue(l, def.unit, c)),
                ],
                selected: def.choices.firstWhere(
                  (num c) => c == current,
                  orElse: () => current,
                ),
              ),
            );
            if (picked != null) set(picked);
          },
        );
      case AppFieldKind.slider:
        final num current = value as num;
        final num min = def.min ?? 0;
        final num max = def.max ?? 100;
        final num step = def.step ?? 1;
        final String shown = SettingsText.appValue(l, def.unit, current);
        return Padding(
          key: key,
          padding: const EdgeInsets.fromLTRB(
            0,
            StashTokens.space2,
            0,
            StashTokens.space2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ListTile(
                title: Text(label),
                subtitle: desc == null ? null : Text(desc),
                trailing: _valueText(
                  context,
                  shown,
                  SettingsText.appValueSpoken(l, def.unit, current),
                ),
              ),
              Slider(
                value: current.toDouble().clamp(min.toDouble(), max.toDouble()),
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: ((max - min) / step).round(),
                label: shown,
                semanticFormatterCallback: (double v) =>
                    SettingsText.appValueSpoken(l, def.unit, v.round()),
                onChanged: (double v) => set(
                  def.defaultValue is int ? v.round() : v,
                  persist: false,
                ),
                onChangeEnd: (double v) =>
                    set(def.defaultValue is int ? v.round() : v),
              ),
            ],
          ),
        );
    }
  }

  /// The shown value; a plain [Text] unless speech differs (D240: "1.5×"
  /// is spoken "1.5 times").
  static Widget _valueText(BuildContext context, String shown, String spoken) {
    final Text text = Text(
      shown,
      style: TextStyle(color: Theme.of(context).colorScheme.primary),
    );
    return spoken == shown ? text : Spoken(label: spoken, child: text);
  }
}
