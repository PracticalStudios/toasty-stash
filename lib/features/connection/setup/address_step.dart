import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/address_in_use.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/connection/address_ranking.dart';
import '../../../data/connection/stash_server.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../recent_servers.dart';
import 'add_address_panel.dart';

export 'add_address_panel.dart' show AddAddressPanel;

/// Suggestions for the address field: every entry while the field is
/// empty or holds a remembered address, else entries whose address or
/// name contains the typed text.
List<RecentServer> recentSuggestions(List<RecentServer> all, String typed) {
  final String t = typed.trim().toLowerCase();
  if (t.isEmpty || all.any((RecentServer r) => r.address == typed)) {
    return all;
  }
  return <RecentServer>[
    for (final RecentServer r in all)
      if (r.address.toLowerCase().contains(t) ||
          r.name.toLowerCase().contains(t))
        r,
  ];
}

/// Remembered addresses under the connect screen's address field (O-F4).
/// A tap fills the address (and the name for the connected screen); the
/// trailing button forgets one entry. Inside the field's tap region so a tap here keeps the
/// keyboard open.
class RecentSuggestionsCard extends StatelessWidget {
  const RecentSuggestionsCard({
    super.key,
    required this.entries,
    required this.onPick,
    required this.onRemove,
  });

  final List<RecentServer> entries;
  final ValueChanged<RecentServer> onPick;
  final ValueChanged<RecentServer> onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return TextFieldTapRegion(
      child: Card(
        key: const ValueKey<String>('connection-recent'),
        margin: const EdgeInsets.only(top: StashTokens.space2),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                StashTokens.space4,
                StashTokens.space2,
                StashTokens.space4,
                0,
              ),
              child: Text(
                l.connectionRecentTitle,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            for (final RecentServer r in entries)
              ListTile(
                key: ValueKey<String>('connection-recent-${r.address}'),
                dense: true,
                leading: const Icon(Icons.history_rounded),
                title: Text(
                  r.name.isEmpty ? r.address : r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: r.name.isEmpty
                    ? null
                    : Text(
                        r.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                onTap: () => onPick(r),
                trailing: IconButton(
                  key: ValueKey<String>(
                    'connection-recent-remove-${r.address}',
                  ),
                  tooltip: l.connectionRecentRemove,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => onRemove(r),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The tag of an address: Home network, Tailscale or Internet (decided from
/// the address alone, [addressKindOf]).
String addressKindLabel(AppLocalizations l, String baseUrl) =>
    switch (addressKindOf(baseUrl)) {
      AddressKind.lan => l.addrKindHome,
      AddressKind.tailscale => l.addrKindTailscale,
      _ => l.addrKindInternet,
    };

/// Edit server: the server's addresses (multi-address, A6). One row per
/// address with its tag, a quiet "In use" mark on the one the app reaches
/// the server at now, "Remove" on the extra ones, and "Add address". The
/// primary address is the field above and is changed there.
class ServerAddressesSection extends ConsumerWidget {
  const ServerAddressesSection({super.key, required this.serverId});

  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashServer? server = ref.watch(
      serversProvider.select(
        (AsyncValue<ServersState> s) => s.value?.registry.byId(serverId),
      ),
    );
    if (server == null) return const SizedBox.shrink();
    final String? inUse = server.more.isEmpty
        ? null
        : ref.watch(addressInUseProvider)[server.id];
    final TextTheme text = Theme.of(context).textTheme;
    final StashPalette p = StashPalette.of(context);
    final List<ServerAddressEntry> all = server.allAddresses;
    // An address a check marked "not this server" says
    // so; adding it again checks it again.
    final Set<String> marked = server.more.isEmpty
        ? const <String>{}
        : ref.watch(addressMarksProvider(server.id)).value ??
              const <String>{};
    return Column(
      key: const ValueKey<String>('server-addresses'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(l.addrSectionTitle, style: text.labelMedium),
        ),
        const SizedBox(height: StashTokens.space2),
        for (int i = 0; i < all.length; i++)
          Padding(
            key: ValueKey<String>('server-address-${all[i].baseUrl}'),
            padding: const EdgeInsets.only(bottom: StashTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  all[i].address.display,
                  style: text.bodyLarge,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: StashTokens.space3,
                  children: <Widget>[
                    Text(
                      addressKindLabel(l, all[i].baseUrl),
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                    if (inUse == all[i].baseUrl)
                      Text(
                        l.addrInUse,
                        key: const ValueKey<String>('address-in-use'),
                        style: text.labelSmall?.copyWith(color: p.accentText),
                      ),
                    if (i > 0 && marked.contains(all[i].baseUrl))
                      Text(
                        l.addrMarked,
                        key: ValueKey<String>(
                          'address-marked-${all[i].baseUrl}',
                        ),
                        style: text.bodySmall?.copyWith(color: p.dangerInk),
                      ),
                    if (i > 0)
                      StashButton(
                        key: ValueKey<String>(
                          'address-remove-${all[i].baseUrl}',
                        ),
                        label: l.addrRemove,
                        onPressed: () => unawaited(
                          ref
                              .read(serversProvider.notifier)
                              .removeAddress(server.id, all[i].baseUrl),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StashButton(
            key: const ValueKey<String>('address-add'),
            label: l.addrAdd,
            icon: Icons.add_rounded,
            onPressed: () => unawaited(
              showBrowseSheet<void>(
                context,
                title: l.addrAddTitle,
                kind: StashWindowKind.dialog,
                body: (BuildContext _) => AddAddressPanel(serverId: serverId),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
