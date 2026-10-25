import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../prefs/app_preferences.dart';

/// D159's device preference, beside the theme picker for every look.
class IconStylePanel extends ConsumerWidget {
  const IconStylePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool toast = ref.watch(
      appPreferencesProvider.select((p) => p.toastIcons),
    );
    final AppLocalizations l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashSegmented<int>(
              key: const ValueKey<String>('settings-icon-style'),
              segments: <StashSegment<int>>[
                StashSegment<int>(value: 0, label: l.setAppIconStyleToast),
                StashSegment<int>(value: 1, label: l.setAppIconStyleClassic),
              ],
              selected: toast ? 0 : 1,
              onChanged: (int value) => ref
                  .read(appPreferencesProvider.notifier)
                  .set('iconStyle', value),
            ),
          ),
        ],
      ),
    );
  }
}
