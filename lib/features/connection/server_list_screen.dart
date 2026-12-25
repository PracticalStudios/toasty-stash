import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/session/address_in_use.dart' show addressInUseProvider;
import '../../app/session/session_providers.dart';
import '../../app/theme/tokens.dart';
import '../../core/result.dart';
import '../../data/connection/stash_server.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import '../edit/ui/toast_anchor.dart' show lastingToastContext;
import 'connection_routes.dart';
import 'find_server_sheet.dart';
import 'server_chooser.dart';
import 'setup/setup_step_page.dart' show kSetupMaxWidth;

enum _ServerAction { switchTo, edit, signOut, revokeTrust, delete }

/// What the delete prompt returned.
enum DeleteChoice { cancel, keepData, wipeData }

/// Server chooser, Google-account style (owner finding O-F6): each server
/// with its initial avatar, name and address; tap to switch; "Add another
/// server". Each row's menu keeps edit, remove saved credentials (A12,
/// optionally resetting the key on the server), stop trusting a
/// self-signed certificate (A5) and delete with the wipe-local-data
/// prompt (A1/A10). Reached from Settings and from the shell.
class ServerListScreen extends ConsumerWidget {
  const ServerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<ServersState> servers = ref.watch(serversProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.chooserTitle)),
      body: switch (servers) {
        AsyncData<ServersState>(:final value) => ListView(
          padding: const EdgeInsets.symmetric(vertical: StashTokens.space2),
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kSetupMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Rows open and close as servers are added and removed.
                    StashAnimatedRows<StashServer>(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      items: value.servers,
                      keyOf: (StashServer s) => s.id,
                      rowBuilder: (BuildContext _, StashServer server) =>
                          _ServerTile(
                            server: server,
                            active: server.id == value.active?.id,
                          ),
                    ),
                    const Divider(height: StashTokens.space4),
                    // D59.14: the saved-key LAN scan, for the active server.
                    if (value.active case final StashServer active)
                      ChooserActionRow(
                        key: const ValueKey<String>('servers-find'),
                        icon: Icons.radar_rounded,
                        label: l.serversFind,
                        onTap: () => showFindMyServer(context, server: active),
                      ),
                    ChooserActionRow(
                      key: const ValueKey<String>('servers-add'),
                      icon: Icons.person_add_alt_1_outlined,
                      label: l.chooserAddAnother,
                      onTap: () => context.push(ConnectionRoutes.addServer),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _ServerTile extends ConsumerWidget {
  const _ServerTile({required this.server, required this.active});

  final StashServer server;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    return ServerRow(
      server: server,
      active: active,
      showCertificateNotice: true,
      addressInUse: ref.watch(addressInUseProvider)[server.id],
      onTap: () => _run(context, ref, _ServerAction.switchTo),
      trailing: PopupMenuButton<_ServerAction>(
        key: ValueKey<String>('server-menu-${server.id}'),
        tooltip: l.chooserMore(server.name),
        onSelected: (_ServerAction a) => _run(context, ref, a),
        itemBuilder: (BuildContext _) => <PopupMenuEntry<_ServerAction>>[
          if (!active)
            PopupMenuItem<_ServerAction>(
              value: _ServerAction.switchTo,
              child: Text(l.serversSwitch),
            ),
          PopupMenuItem<_ServerAction>(
            value: _ServerAction.edit,
            child: Text(l.serversEdit),
          ),
          PopupMenuItem<_ServerAction>(
            value: _ServerAction.signOut,
            child: Text(l.serversSignOut),
          ),
          if (server.hasTrustedSelfSignedCert)
            PopupMenuItem<_ServerAction>(
              value: _ServerAction.revokeTrust,
              child: Text(l.serversRevokeTrust),
            ),
          PopupMenuItem<_ServerAction>(
            key: ValueKey<String>('server-delete-${server.id}'),
            value: _ServerAction.delete,
            child: Text(l.serversDelete),
          ),
        ],
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    _ServerAction action,
  ) async {
    final ServersController servers = ref.read(serversProvider.notifier);
    final AppLocalizations l = AppLocalizations.of(context);
    final BuildContext toast = lastingToastContext(context) ?? context;
    final GoRouter router = GoRouter.of(context);
    Result<void>? outcome;
    switch (action) {
      case _ServerAction.switchTo:
        if (!await chooseServer(ref, router, server)) {
          outcome = const Err<void>(UnknownFailure('Switch failed'));
        }
      case _ServerAction.edit:
        router.push(ConnectionRoutes.editServer(server.id));
      case _ServerAction.signOut:
        final bool? revoke = await showDialog<bool>(
          context: context,
          builder: (BuildContext _) => const _SignOutDialog(),
        );
        if (revoke == null) return;
        outcome = await servers.signOut(server.id, revokeOnServer: revoke);
      case _ServerAction.revokeTrust:
        outcome = await servers.revokeCertificateTrust(server.id);
      case _ServerAction.delete:
        final DeleteChoice? choice = await showDialog<DeleteChoice>(
          context: context,
          builder: (BuildContext _) => DeleteServerDialog(name: server.name),
        );
        if (choice == null || choice == DeleteChoice.cancel) return;
        outcome = await servers.delete(
          server.id,
          wipeLocalData: choice == DeleteChoice.wipeData,
        );
        if (outcome.isOk) {
          final ServersState? left = ref.read(serversProvider).value;
          if (left == null || left.servers.isEmpty) {
            router.go(ConnectionRoutes.addServer);
          }
        }
    }
    if (outcome case Err<void>()) {
      if (toast.mounted) showStashToast(toast, message: l.serversActionFailed);
    }
  }
}

/// Delete prompt with the wipe-local-data choice (A1/A10).
class DeleteServerDialog extends StatelessWidget {
  const DeleteServerDialog({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l.serversDeleteTitle(name)),
      content: Text(l.serversDeleteBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(DeleteChoice.cancel),
          child: Text(l.commonCancel),
        ),
        TextButton(
          key: const ValueKey<String>('delete-keep'),
          onPressed: () => Navigator.of(context).pop(DeleteChoice.keepData),
          child: Text(l.serversDeleteKeepData),
        ),
        FilledButton(
          key: const ValueKey<String>('delete-wipe'),
          onPressed: () => Navigator.of(context).pop(DeleteChoice.wipeData),
          child: Text(l.serversDeleteWipeData),
        ),
      ],
    );
  }
}

/// Sign-out confirmation; pops whether to also reset the key server-side.
class _SignOutDialog extends StatefulWidget {
  const _SignOutDialog();

  @override
  State<_SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends State<_SignOutDialog> {
  bool _revoke = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.serversSignOutTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l.serversSignOutBody),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _revoke,
            onChanged: (bool? v) => setState(() => _revoke = v ?? false),
            title: Text(l.serversSignOutRevoke),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_revoke),
          child: Text(l.serversSignOutConfirm),
        ),
      ],
    );
  }
}
