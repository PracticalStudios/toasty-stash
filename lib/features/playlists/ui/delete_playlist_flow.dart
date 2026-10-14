import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../data/playlist_source.dart';
import '../state/playlist_state.dart';

/// D147 copy is kept here to keep the existing localization files out of
/// this change (they exceed the 800-line file limit). The app supports English.
abstract final class PlaylistDeleteCopy {
  static const String action = 'Delete playlist';
  static const String confirm = 'Delete';
  static const String body = 'The videos stay in your library.';
  static const String failed = 'Playlist deletion was not confirmed.';
  static String title(String name) => "Delete playlist '$name'?";
  static String done(String name) => "Deleted '$name'";
}

abstract final class PlaylistDeleteKeys {
  static const Key action = ValueKey<String>('playlist-delete');
  static const Key dialog = ValueKey<String>('playlist-delete-dialog');
  static const Key cancel = ValueKey<String>('playlist-delete-cancel');
  static const Key confirm = ValueKey<String>('playlist-delete-confirm');
}

/// Both entry points (page menu and Saved long-press) use the app's anchored
/// menu, never a drawer (D58.10, D60.5). Watch later: only Remove watched.
Future<bool> showPlaylistActionSheet(
  BuildContext context, {
  required String title,
  required String label,
  required IconData icon,
  required Key actionKey,
  BuildContext? anchor,
}) async {
  bool chosen = false;
  return await showBrowseSheet<bool>(
        context,
        title: title,
        anchor: anchor,
        body: (BuildContext window) => BrowseOptionRow(
          key: actionKey,
          label: label,
          icon: icon,
          selected: false,
          onTap: () {
            if (chosen) return;
            chosen = true;
            Navigator.of(window).pop(true);
          },
        ),
      ) ==
      true;
}

/// Both entry points confirm before writing, keep the dialog up while the
/// write runs, and announce success only for a confirmed server deletion.
Future<void> showDeletePlaylistFlow(
  BuildContext context,
  WidgetRef ref,
  PlaylistInfo info, {
  required VoidCallback onDeleted,
  BuildContext? anchor,
}) async {
  if (info.isVirtual || info.isWatchLater || !info.hasTag) return;
  final PlaylistSource? source = ref.read(playlistSourceProvider);
  if (source == null) return;
  final AppLocalizations l = AppLocalizations.of(context);
  final bool chosen = await showPlaylistActionSheet(
    context,
    title: info.name,
    label: PlaylistDeleteCopy.action,
    icon: Icons.delete_outline_rounded,
    actionKey: PlaylistDeleteKeys.action,
    anchor: anchor,
  );
  if (!context.mounted || !chosen) return;
  bool deleting = false;
  final Result<void>? result = await showDialog<Result<void>>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialog) => StatefulBuilder(
      builder: (BuildContext dialog, StateSetter update) => PopScope(
        canPop: !deleting,
        child: AlertDialog(
          key: PlaylistDeleteKeys.dialog,
          scrollable: true,
          title: Text(PlaylistDeleteCopy.title(info.name)),
          content: const Text(PlaylistDeleteCopy.body),
          actions: <Widget>[
            StashButton(
              key: PlaylistDeleteKeys.cancel,
              label: l.browseCancel,
              variant: StashButtonVariant.text,
              onPressed: deleting ? null : () => Navigator.of(dialog).pop(),
            ),
            StashButton(
              key: PlaylistDeleteKeys.confirm,
              label: PlaylistDeleteCopy.confirm,
              variant: StashButtonVariant.filled,
              loading: deleting,
              onPressed: deleting
                  ? null
                  : () async {
                      if (deleting) return;
                      update(() => deleting = true);
                      final Result<void> r = await ref
                          .read(playlistActionsProvider)
                          .deletePlaylist(info, expectedSource: source);
                      if (dialog.mounted) Navigator.of(dialog).pop(r);
                    },
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || result == null) return;
  if (!identical(source, ref.read(playlistSourceProvider))) return;
  switch (result) {
    case Ok<void>():
      // The toast uses the root overlay, so it survives leaving this page.
      showStashToast(context, message: PlaylistDeleteCopy.done(info.name));
      onDeleted();
    case Err<void>():
      showStashToast(context, message: PlaylistDeleteCopy.failed);
  }
}
