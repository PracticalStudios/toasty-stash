import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../recent_servers.dart';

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
