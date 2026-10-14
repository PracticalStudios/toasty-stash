import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';

/// What the landing page's "More options" window picked (D157 Q1 A).
enum LandingMoreAction { find, where, advanced }

/// "More options" on the landing page (D157 Q1 A): the less-used doors —
/// Find Stash on my network, Where do I find the address? and, when the
/// reverse-proxy section is built in ([advanced]), Advanced. It opens as
/// an anchored window hanging from the More options row ([anchor]), not a
/// bottom sheet (D58.10 / D60.5: no drawers). A tap on a row closes the
/// window and completes with that row's action; the page then opens the
/// scan window, the help or the Advanced section.
Future<LandingMoreAction?> showLandingMoreOptions(
  BuildContext context, {
  BuildContext? anchor,
  bool advanced = false,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<LandingMoreAction>(
    context,
    title: l.landingMoreOptions,
    anchor: anchor,
    body: (BuildContext window) => SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: StashTokens.space2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _MoreRow(
            action: LandingMoreAction.find,
            icon: Icons.radar_rounded,
            title: l.landingFindOnNetwork,
            help: l.landingMoreScanHelp,
          ),
          _MoreRow(
            action: LandingMoreAction.where,
            icon: Icons.help_outline_rounded,
            title: l.landingWhereToFind,
            help: l.landingMoreWhereHelp,
          ),
          if (advanced)
            _MoreRow(
              action: LandingMoreAction.advanced,
              icon: Icons.shield_outlined,
              title: l.landingAdvanced,
              help: l.landingAdvancedHelp,
            ),
        ],
      ),
    ),
  );
}

/// One door: icon, name and a one-line description (the page's sheet
/// rows), 48 dp or taller, no chevron (it opens something, it doesn't
/// expand).
class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.action,
    required this.icon,
    required this.title,
    required this.help,
  });

  final LandingMoreAction action;
  final IconData icon;
  final String title;
  final String help;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return AnchoredWindowRow(
      key: ValueKey<String>('landing-more-${action.name}'),
      semanticLabel: '$title. $help',
      onTap: () => Navigator.of(context).pop(action),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: StashTokens.space1),
        child: Row(
          children: <Widget>[
            Icon(icon, size: StashTokens.iconMd, color: p.textMuted),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(title, style: text.bodyMedium),
                  Text(
                    help,
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
