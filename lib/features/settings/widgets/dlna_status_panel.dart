import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../state/settings_providers.dart';
import 'settings_text.dart';

/// DLNA runtime status, view only (GRAPHQL-OPERATIONS-MATRIX: DLNA runtime
/// is H1 view-only in v1 — no enable/disable or temporary addresses).
class DlnaStatusPanel extends ConsumerWidget {
  const DlnaStatusPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<DlnaRuntimeStatus>?> status = ref.watch(
      dlnaStatusProvider,
    );
    final Result<DlnaRuntimeStatus>? result = status.value;
    final Widget header;
    List<Widget> extra = const <Widget>[];
    if (status.isLoading && result == null) {
      header = const ListTile(title: LinearProgressIndicator());
    } else if (result == null) {
      header = const SizedBox.shrink();
    } else {
      switch (result) {
        case Err<DlnaRuntimeStatus>(:final failure):
          header = ListTile(
            key: const ValueKey<String>('dlna-status'),
            leading: const Icon(Icons.error_outline),
            title: Text(
              l.settingsDlnaStatusFailed(SettingsText.failure(l, failure)),
            ),
            trailing: IconButton(
              tooltip: l.settingsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(dlnaStatusProvider),
            ),
          );
        case Ok<DlnaRuntimeStatus>(value: final DlnaRuntimeStatus s):
          final DateFormat fmt = DateFormat.yMMMd(l.localeName).add_jm();
          final String? until = s.until == null
              ? null
              : fmt.format(s.until!.toLocal());
          header = ListTile(
            key: const ValueKey<String>('dlna-status'),
            leading: Icon(
              s.running
                  ? Icons.play_circle_outline
                  : Icons.pause_circle_outline,
            ),
            title: Text(
              s.running
                  ? (until == null
                        ? l.settingsDlnaRunning
                        : l.settingsDlnaRunningUntil(until))
                  : (until == null
                        ? l.settingsDlnaStopped
                        : l.settingsDlnaStartsAt(until)),
            ),
            trailing: IconButton(
              tooltip: l.settingsReload,
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(dlnaStatusProvider),
            ),
          );
          extra = <Widget>[
            ListTile(
              title: Text(l.settingsDlnaRecentIps),
              subtitle: Text(
                s.recentIps.isEmpty
                    ? l.settingsDlnaNoIps
                    : s.recentIps.join('\n'),
              ),
            ),
            ListTile(
              title: Text(l.settingsDlnaAllowedIps),
              subtitle: Text(
                s.allowedIps.isEmpty
                    ? l.settingsDlnaNoIps
                    : s.allowedIps
                          .map(
                            (DlnaAllowedIp ip) => ip.until == null
                                ? ip.address
                                : '${ip.address} · ${fmt.format(ip.until!.toLocal())}',
                          )
                          .join('\n'),
              ),
            ),
          ];
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        header,
        ...extra,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            0,
            StashTokens.space4,
            StashTokens.space3,
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.visibility_outlined, size: 16),
              const SizedBox(width: StashTokens.space2),
              Expanded(
                child: Text(
                  l.settingsDlnaViewOnlyNote,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
