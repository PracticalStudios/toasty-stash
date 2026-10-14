import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/chips/stash_chip.dart';
import '../prefs/app_preferences.dart';

/// D146's small, shared choice under the active Toasty look picker.
/// Wrap keeps both 48-pixel tap targets usable at large text sizes.
class ToastyButtonsPanel extends ConsumerWidget {
  const ToastyButtonsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool amber = ref.watch(
      appPreferencesProvider.select((AppPreferences p) => p.toastyAmberButtons),
    );
    final bool loaded = ref.watch(
      appPreferencesProvider.select((AppPreferences p) => p.loaded),
    );
    void choose(bool value) {
      ref
          .read(appPreferencesProvider.notifier)
          .set('toastyAmberButtons', value);
    }

    return Padding(
      key: const ValueKey<String>('toasty-buttons'),
      padding: const EdgeInsets.all(StashTokens.space4),
      child: Wrap(
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text('Buttons:', style: Theme.of(context).textTheme.bodyMedium),
          StashChip(
            key: const ValueKey<String>('toasty-buttons-cream'),
            label: 'Cream',
            semanticLabel: 'Buttons: Cream',
            selected: !amber,
            onSelected: loaded ? (_) => choose(false) : null,
          ),
          StashChip(
            key: const ValueKey<String>('toasty-buttons-amber'),
            label: 'Amber',
            semanticLabel: 'Buttons: Amber',
            selected: amber,
            onSelected: loaded ? (_) => choose(true) : null,
          ),
        ],
      ),
    );
  }
}
