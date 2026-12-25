/// The Save button of Feed posts and Reels, and the Save data the watch
/// page's action row takes (D104 4 D). The icon is YouTube's Save
/// (`playlist_add`, turning into `playlist_add_check` when the video is in
/// any playlist); the bookmark icon already means markers in the app. A
/// tap saves to the last list used, a long press opens "Save to…".
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../state/playlist_state.dart';
import 'save_flow.dart';

/// What a Save control shows and does (the watch page row builds its own
/// button from it).
class SaveActions {
  const SaveActions({
    required this.saved,
    required this.onTap,
    required this.onLongPress,
  });

  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
}

/// The Save actions of [sceneId] for a screen ([context] is the screen's,
/// used at tap time). [cardGroups] are the group ids of the loaded card.
SaveActions saveActionsFor(
  WidgetRef ref,
  BuildContext context,
  String sceneId, {
  Iterable<String> cardGroups = const <String>[],
}) => SaveActions(
  saved: sceneIsSaved(ref, sceneId, cardGroups: cardGroups),
  onTap: () => saveVideoTap(context, sceneId, cardGroups: cardGroups),
  onLongPress: () => showSaveToSheet(context, sceneId, cardGroups: cardGroups),
);

/// Icon-only Save button, drawn like the like heart (a scrim pill over
/// media).
class SaveIconButton extends ConsumerWidget {
  const SaveIconButton({
    super.key,
    required this.sceneId,
    this.cardGroups = const <String>[],
    this.size = StashTokens.iconSm,
    this.onMedia = false,
  });

  final String sceneId;
  final Iterable<String> cardGroups;
  final double size;
  final bool onMedia;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SaveActions a = saveActionsFor(
      ref,
      context,
      sceneId,
      cardGroups: cardGroups,
    );
    final IconData icon = a.saved
        ? Icons.playlist_add_check_rounded
        : Icons.playlist_add_rounded;
    // Same glyph switch as the watch page's action row (D119/D162): fade and
    // grow from 75 %; instant under reduced motion.
    Widget glyph = AnimatedSwitcher(
      duration: StashMotion.of(context, StashTokens.durMicro),
      switchInCurve: StashTokens.easeSheet,
      switchOutCurve: StashTokens.easeOut,
      transitionBuilder: (Widget child, Animation<double> t) => FadeTransition(
        opacity: t,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.75, end: 1).animate(t),
          child: child,
        ),
      ),
      child: Icon(
        icon,
        key: ValueKey<IconData>(icon),
        size: size,
        color: a.saved
            ? p.action
            : onMedia
            ? p.textPrimary
            : p.textMuted,
      ),
    );
    if (onMedia) {
      glyph = DecoratedBox(
        decoration: BoxDecoration(
          color: p.mediaPill,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusLg),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(StashTokens.space1),
          child: glyph,
        ),
      );
    }
    return StashPressable(
      key: ValueKey<String>('save-$sceneId'),
      onTap: () {
        StashHaptics.light();
        a.onTap();
      },
      onLongPress: a.onLongPress,
      semanticLabel: a.saved ? l.playlistSaved : l.playlistSave,
      semanticHint: l.playlistSaveHint,
      toggled: a.saved,
      tooltip: a.saved ? l.playlistSaved : l.playlistSave,
      pressScale: StashTokens.pressScale,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusLg),
      ),
      excludeSemantics: true,
      child: glyph,
    );
  }
}
