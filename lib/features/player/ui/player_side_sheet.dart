/// Player panels for Up next, chapters and details (player mockup
/// "Proposed blend" `.sheet.sidep`): long content, so (D60.5, no drawers)
/// on a tablet or a wide fullscreen window they slide in from the end
/// edge as a side panel next to the video, and on a phone they are a full
/// page with a back button.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../upnext/up_next_scope.dart';
import 'player_tokens.dart';

/// Wide enough for a side panel beside the video.
bool playerSidePanelFits(BuildContext context) {
  final Size s = MediaQuery.sizeOf(context);
  return s.width > s.height &&
      s.width >= PlayerTokens.sideSheetWidth + PlayerTokens.sidePanelWidth;
}

/// Opens [body] titled [title] as a side panel (tablet or wide) or a full
/// page (phone); the future completes with what the panel popped. With
/// [showTitle] false (Up next, D52.1: no Up next title anywhere) the
/// title is not drawn; it stays the panel's TalkBack label, and the side
/// panel keeps its close button.
Future<T?> showPlayerPanel<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder body,
  bool showTitle = true,
}) {
  // The panel opens on the app's navigator, outside the player's subtree:
  // it keeps the player's Up next key.
  final UpNextKey upNext = UpNextScope.of(context);
  Widget scoped(BuildContext c) => UpNextScope(
    upNextKey: upNext,
    child: Builder(builder: body),
  );
  if (!playerSidePanelFits(context) &&
      !StashWindowLook.isTablet(MediaQuery.sizeOf(context))) {
    return showBrowseSheet<T>(
      context,
      title: title,
      kind: StashWindowKind.page,
      showTitle: showTitle,
      body: (BuildContext page) => Semantics(
        key: const ValueKey<String>('player-panel-label'),
        container: true,
        explicitChildNodes: true,
        label: showTitle ? null : title,
        child: Builder(builder: scoped),
      ),
    );
  }
  final bool still = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).scenePlayerClose,
    barrierColor: StashTokens.overlayScrim,
    transitionDuration: still ? Duration.zero : StashTokens.durState,
    pageBuilder: (BuildContext ctx, Animation<double> a, Animation<double> b) =>
        _SidePanel(title: title, showTitle: showTitle, body: scoped),
    transitionBuilder:
        (
          BuildContext ctx,
          Animation<double> a,
          Animation<double> b,
          Widget child,
        ) {
          final bool rtl = Directionality.of(ctx) == TextDirection.rtl;
          final Animation<double> curved = CurvedAnimation(
            parent: a,
            curve: StashTokens.easeSheet,
            reverseCurve: StashTokens.easeOut.flipped,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: Offset(rtl ? -1 : 1, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
  );
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.title,
    required this.showTitle,
    required this.body,
  });

  final String title;

  /// False: [title] is only the panel's TalkBack label (Up next, D52.1).
  final bool showTitle;
  final WidgetBuilder body;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Semantics(
        key: const ValueKey<String>('player-panel-label'),
        container: true,
        explicitChildNodes: true,
        label: showTitle ? null : title,
        child: SizedBox(
          key: const ValueKey<String>('player-side-panel'),
          width: PlayerTokens.sideSheetWidth,
          height: double.infinity,
          child: Material(
            color: p.raised,
            borderRadius: const BorderRadiusDirectional.horizontal(
              start: Radius.circular(StashTokens.radiusLg),
            ).resolve(Directionality.of(context)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              left: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: StashTokens.space4,
                      end: StashTokens.space1,
                      top: StashTokens.space1,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: showTitle
                              ? Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    style: t.titleMedium?.copyWith(
                                      color: p.textPrimary,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        StashIconButton(
                          key: const ValueKey<String>(
                            'player-side-panel-close',
                          ),
                          icon: Icons.close_rounded,
                          semanticLabel: l.playerPanelClose,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: Builder(builder: body)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
