import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connection/stash_server.dart';
import '../../features/connection/server_chooser.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_providers.dart';
import '../theme/tokens.dart';

/// The active server's avatar; a tap opens the Google-account-style
/// server chooser (O-F6). It sits in the Settings header on every device
/// (D29: no side rail); a long-press on the Settings tab opens the same
/// chooser. Shows nothing while no server is active.
class ServerChooserButton extends ConsumerWidget {
  const ServerChooserButton({super.key});

  static const Key buttonKey = ValueKey<String>('server-chooser-button');

  /// Avatar size inside the 48 dp target.
  static const double avatarSize = 32;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StashServer? server = ref.watch(activeServerProvider);
    if (server == null) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.chooserSwitchTooltip,
      value: server.name,
      // TalkBack's double-tap opens the chooser (NAV-BUG-09).
      onTap: () => showServerChooser(context),
      excludeSemantics: true,
      child: Tooltip(
        message: '${l.chooserSwitchTooltip} · ${server.name}',
        child: InkResponse(
          key: buttonKey,
          onTap: () => showServerChooser(context),
          radius: StashTokens.minTouchTarget / 2,
          child: SizedBox.square(
            dimension: StashTokens.minTouchTarget,
            child: Center(
              child: ServerAvatar(server: server, size: avatarSize),
            ),
          ),
        ),
      ),
    );
  }
}
