import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/shell/window_class.dart';
import '../../app/session/address_in_use.dart' show addressInUseProvider;
import '../../app/session/session_providers.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/result.dart';
import '../../data/connection/server_address.dart' show ServerAddress;
import '../../data/connection/stash_server.dart';
import '../../l10n/app_localizations.dart';
import '../browse/ui/browse_sheet.dart';
import 'connection_routes.dart';

/// Round avatar with the server name's first letter (Google-account style,
/// owner finding O-F6), drawn flat per D51.1. [colorOf] is kept for callers
/// that still want a stable per-server colour.
class ServerAvatar extends StatelessWidget {
  const ServerAvatar({
    super.key,
    required this.server,
    this.size = 40,
    this.active = false,
  });

  final StashServer server;
  final double size;

  /// Marks the active server (accent fill).
  final bool active;

  static String initialOf(String name) {
    final String t = name.trim();
    if (t.isEmpty) return '?';
    return String.fromCharCode(t.runes.first).toUpperCase();
  }

  static Color colorOf(String id) {
    const List<Color> palette = StashTokens.placeholderPalette;
    int h = 0;
    for (final int c in id.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return palette[h % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    // D51.1: a flat circle (no palette colour, no icon); the active server
    // takes the accent, and its row also says "Active" in words.
    final StashPalette p = StashPalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? p.action : p.raised,
          shape: BoxShape.circle,
        ),
        child: Text(
          initialOf(server.name),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: active ? p.onAction : p.textPrimary,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// One server row: avatar, name, address, an optional quiet self-signed
/// line (Settings > Servers only, D59.13), and an optional trailing menu.
class ServerRow extends StatelessWidget {
  const ServerRow({
    super.key,
    required this.server,
    required this.active,
    required this.onTap,
    this.trailing,
    this.showCertificateNotice = false,
    this.addressInUse,
  });

  final StashServer server;
  final bool active;
  final VoidCallback onTap;
  final Widget? trailing;

  /// Adds the single quiet "trusted self-signed certificate" line. Only
  /// Settings > Servers shows it (D59.13); the shell chooser does not.
  final bool showCertificateNotice;

  /// The address the app reaches a multi-address server at now (second
  /// line); null shows the server's own address.
  final String? addressInUse;

  /// The address shown on the second line: the one in use when it is one of
  /// the server's own, else its primary.
  String _shownAddress() {
    final String? url = addressInUse;
    if (url != null &&
        server.allAddresses.any((ServerAddressEntry e) => e.baseUrl == url)) {
      return ServerAddress.tryParse(url)?.display ?? server.address.display;
    }
    return server.address.display;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return ListTile(
      key: ValueKey<String>('server-${server.id}'),
      contentPadding: const EdgeInsetsDirectional.only(
        start: StashTokens.space4,
        end: StashTokens.space2,
      ),
      minVerticalPadding: StashTokens.space3,
      selected: active,
      leading: ServerAvatar(server: server, active: active),
      title: Text(
        server.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.titleMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _shownAddress(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(
              color: StashPalette.of(context).textMuted,
            ),
          ),
          if (active)
            Text(
              l.serversActive,
              style: text.labelSmall?.copyWith(
                color: StashPalette.of(context).accentText,
              ),
            ),
          if (showCertificateNotice && server.hasTrustedSelfSignedCert)
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space1),
              child: Text(
                l.serversSelfSignedWarning,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  color: StashPalette.of(context).textMuted,
                ),
              ),
            ),
        ],
      ),
      onTap: onTap,
      trailing: trailing,
    );
  }
}

/// "Add another server" (or any other action) row, aligned with the
/// server rows: a round icon in the avatar slot.
class ChooserActionRow extends StatelessWidget {
  const ChooserActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsetsDirectional.only(
      start: StashTokens.space4,
      end: StashTokens.space2,
    ),
    minVerticalPadding: StashTokens.space3,
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: StashPalette.of(context).outline),
      ),
      child: Icon(icon, color: StashPalette.of(context).textMuted),
    ),
    title: Text(label),
    onTap: onTap,
  );
}

/// Switches to [server] (when it isn't active yet) and opens the library.
/// Returns whether it worked.
Future<bool> chooseServer(
  WidgetRef ref,
  GoRouter router,
  StashServer server,
) async {
  final StashServer? active = ref.read(activeServerProvider);
  if (active?.id != server.id) {
    final Result<void> r = await ref
        .read(serversProvider.notifier)
        .switchTo(server.id);
    if (!r.isOk) return false;
  }
  router.go(AppRoutes.home);
  return true;
}

/// The Google-account-style server chooser as a bottom sheet, from the
/// shell: every server (tap to switch), "Add another server", and "Manage
/// servers" for edit / sign out / delete.
Future<void> showServerChooser(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  final GoRouter router = GoRouter.of(context);
  Widget actions(BuildContext sheet) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ChooserActionRow(
        key: const ValueKey<String>('chooser-add'),
        icon: Icons.person_add_alt_1_outlined,
        label: l.chooserAddAnother,
        onTap: () {
          Navigator.of(sheet).pop();
          router.push(ConnectionRoutes.addServer);
        },
      ),
      ChooserActionRow(
        key: const ValueKey<String>('chooser-manage'),
        icon: Icons.manage_accounts_outlined,
        label: l.chooserManage,
        onTap: () {
          Navigator.of(sheet).pop();
          router.push(ConnectionRoutes.servers);
        },
      ),
    ],
  );
  // CAP-4: in a short window (landscape phone, large text) a pinned
  // footer of two rows left the server list no room at all; there the
  // actions scroll with the rows instead.
  final bool short =
      MediaQuery.sizeOf(context).height < WindowBreakpoints.shortHeight;
  return showBrowseSheet<void>(
    context,
    title: l.chooserTitle,
    body: (BuildContext sheet) => SingleChildScrollView(
      key: const ValueKey<String>('chooser-scroll'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _ChooserSheetBody(),
          if (short) actions(sheet),
        ],
      ),
    ),
    footer: short ? null : actions,
  );
}

class _ChooserSheetBody extends ConsumerWidget {
  const _ChooserSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ServersState? servers = ref.watch(serversProvider).value;
    if (servers == null) {
      return const Padding(
        padding: EdgeInsets.all(StashTokens.space5),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final GoRouter router = GoRouter.of(context);
    final StashServer? active = servers.active;
    // The active server first, like an account switcher.
    final List<StashServer> ordered = <StashServer>[
      ?active,
      for (final StashServer s in servers.servers)
        if (s.id != active?.id) s,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final StashServer s in ordered)
          ServerRow(
            server: s,
            active: s.id == active?.id,
            addressInUse: ref.watch(addressInUseProvider)[s.id],
            onTap: () {
              Navigator.of(context).pop();
              chooseServer(ref, router, s);
            },
          ),
      ],
    );
  }
}
