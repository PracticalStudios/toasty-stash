/// Saving a video to a playlist (D104 3 A): a tap on Save puts it at the end
/// of the last list used (Watch later at first) and says so at the top with
/// "Change"; a long press, "Change" and every card menu's "Save to…" open
/// the "Save to…" sheet (checkboxes, Watch later first, New playlist).
///
/// Nothing is written to the server before a save; the first one creates
/// the Playlist tag, the Playlists group and Watch later (the sheet shows
/// Watch later before it exists).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../connection/auth_recovery.dart';
import '../../edit/ui/toast_anchor.dart';
import '../data/playlist_source.dart';
import '../state/playlist_state.dart';

/// Keys of the Save flow.
abstract final class SaveFlowKeys {
  static const Key sheetList = ValueKey<String>('playlist-save-list');
  static const Key newRow = ValueKey<String>('playlist-save-new');
  static const Key nameField = ValueKey<String>('playlist-name-field');
  static const Key nameCreate = ValueKey<String>('playlist-name-create');

  /// The checkbox row of playlist [id] (empty: the Watch later that does
  /// not exist yet).
  static Key row(String id) => ValueKey<String>(
    id.isEmpty ? 'playlist-save-row-watch-later' : 'playlist-save-row-$id',
  );
}

/// Scenes with a tap-save running (a second tap on one is ignored).
final Set<String> _saving = <String>{};

/// A tap on a Save button ([sceneId]): saves to the last list used and
/// shows "Saved to (list) · Change". A video already in a list opens the
/// sheet instead (so it can be taken out again). [cardGroups] are the
/// group ids of the card the button sits on (its saved state before the
/// server was asked).
Future<void> saveVideoTap(
  BuildContext context,
  String sceneId, {
  Iterable<String> cardGroups = const <String>[],
}) async {
  if (sceneId.isEmpty || !_saving.add(sceneId)) return;
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = ProviderScope.containerOf(context, listen: false);
  final BuildContext toast = lastingToastContext(context) ?? context;
  try {
    // The playlists must be known before a check mark can be trusted.
    await c.read(playlistLayoutProvider.future);
    if (!context.mounted) return;
    final Set<String> known = c.read(
      sceneListsProvider((sceneId: sceneId, cardGroups: cardGroups.join(','))),
    );
    if (known.isNotEmpty) {
      _saving.remove(sceneId);
      await showSaveToSheet(context, sceneId, cardGroups: cardGroups);
      return;
    }
    final PlaylistActions actions = c.read(playlistActionsProvider);
    final PlaylistInfo target = await actions.tapTarget();
    final Result<SaveResult> r = await actions.saveTo(sceneId, target);
    if (!toast.mounted) return;
    switch (r) {
      case Ok<SaveResult>(:final SaveResult value) when value.already:
        // The server already had it: nothing was written; offer the sheet.
        _saving.remove(sceneId);
        await showSaveToSheet(toast, sceneId, cardGroups: cardGroups);
      case Ok<SaveResult>(:final SaveResult value):
        showStashToast(
          toast,
          message: l.playlistToastSaved(_nameOf(l, value.list)),
          actionLabel: l.playlistToastChange,
          onAction: () {
            if (toast.mounted) {
              unawaited(
                showSaveToSheet(toast, sceneId, cardGroups: cardGroups),
              );
            }
          },
        );
      case Err<SaveResult>(:final Failure failure):
        c.read(authRecoveryProvider.notifier).report(failure);
        showStashToast(toast, message: l.playlistSaveFailed);
    }
  } finally {
    _saving.remove(sceneId);
  }
}

/// The name shown for [p]: Watch later is localized, the rest is the
/// owner's own text.
String _nameOf(AppLocalizations l, PlaylistInfo p) =>
    p.isWatchLater ? l.playlistWatchLater : p.name;

/// Public form of [_nameOf] for the other playlist screens.
String playlistDisplayName(AppLocalizations l, PlaylistInfo p) => _nameOf(l, p);

/// Opens the "Save to…" sheet of [sceneId]. [cardGroups] (the group ids
/// of the card it was opened from) stand in when the server can't be asked.
Future<void> showSaveToSheet(
  BuildContext context,
  String sceneId, {
  Iterable<String> cardGroups = const <String>[],
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.playlistSaveTo,
    body: (BuildContext _) =>
        _SaveToBody(sceneId: sceneId, cardGroups: cardGroups.join(',')),
  );
}

class _SaveToBody extends ConsumerStatefulWidget {
  const _SaveToBody({required this.sceneId, required this.cardGroups});

  final String sceneId;
  final String cardGroups;

  @override
  ConsumerState<_SaveToBody> createState() => _SaveToBodyState();
}

class _SaveToBodyState extends ConsumerState<_SaveToBody> {
  /// Playlists the video is in, read from the server when the sheet opened
  /// (null while that read runs).
  Set<String>? _in;
  final Set<String> _busy = <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final PlaylistActions a = ref.read(playlistActionsProvider);
    await a.freshLayout();
    final Result<Set<String>> r = await a.listsOf(widget.sceneId);
    if (!mounted) return;
    // A failed read shows what the app already knows, not "in no list".
    setState(
      () => _in =
          r.valueOrNull ??
          ref.read(
            sceneListsProvider((
              sceneId: widget.sceneId,
              cardGroups: widget.cardGroups,
            )),
          ),
    );
  }

  Future<void> _toggle(PlaylistInfo p) async {
    final Set<String>? now = _in;
    if (now == null || _busy.contains(p.id)) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final PlaylistActions a = ref.read(playlistActionsProvider);
    setState(() => _busy.add(p.id));
    final bool has = !p.isVirtual && now.contains(p.id);
    Failure? failure;
    PlaylistInfo? saved;
    if (has) {
      failure = (await a.removeFrom(widget.sceneId, p.id)).failureOrNull;
    } else {
      final Result<SaveResult> r = await a.saveTo(widget.sceneId, p);
      failure = r.failureOrNull;
      saved = r.valueOrNull?.list;
    }
    if (!mounted) return;
    setState(() {
      _busy.remove(p.id);
      if (failure == null) {
        final Set<String> next = <String>{...now};
        if (has) {
          next.remove(p.id);
        } else if (saved != null) {
          next.add(saved.id);
        }
        _in = next;
      }
    });
    if (failure != null) {
      ref.read(authRecoveryProvider.notifier).report(failure);
      showStashToast(
        context,
        message: has ? l.playlistChangeFailed : l.playlistSaveFailed,
      );
    }
  }

  Future<void> _create() async {
    final String? name = await showPlaylistNameDialog(context);
    if (name == null || !mounted) return;
    final AppLocalizations l = AppLocalizations.of(context);
    setState(() => _busy.add('new'));
    final Result<PlaylistInfo> r = await ref
        .read(playlistActionsProvider)
        .createPlaylist(name, sceneId: widget.sceneId);
    if (!mounted) return;
    setState(() {
      _busy.remove('new');
      if (r case Ok<PlaylistInfo>(:final PlaylistInfo value)) {
        _in = <String>{...?_in, value.id};
      }
    });
    if (r case Err<PlaylistInfo>(:final Failure failure)) {
      ref.read(authRecoveryProvider.notifier).report(failure);
      showStashToast(context, message: l.playlistSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final PlaylistLayout layout = ref.watch(playlistsNowProvider);
    final Set<String>? inLists = _in;
    // Watch later first, before it exists too (created by the first save).
    final List<PlaylistInfo> rows = <PlaylistInfo>[
      if (layout.watchLater == null) const PlaylistInfo.virtualWatchLater(),
      ...layout.playlists,
    ];
    return ListView(
      key: SaveFlowKeys.sheetList,
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: StashTokens.space3),
      children: <Widget>[
        if (inLists == null)
          const Padding(
            padding: EdgeInsets.all(StashTokens.space5),
            child: Center(child: StashSpinner()),
          )
        else
          for (final PlaylistInfo pl in rows)
            BrowseOptionRow(
              key: SaveFlowKeys.row(pl.id),
              label: _nameOf(l, pl),
              icon: pl.isWatchLater
                  ? Icons.watch_later_outlined
                  : Icons.playlist_play_rounded,
              selected: false,
              onTap: _busy.contains(pl.id)
                  ? null
                  : () => unawaited(_toggle(pl)),
              trailing: _busy.contains(pl.id)
                  ? const SizedBox.square(dimension: 20, child: StashSpinner())
                  : IgnorePointer(
                      child: Checkbox(
                        value: !pl.isVirtual && inLists.contains(pl.id),
                        onChanged: (_) {},
                        activeColor: p.action,
                      ),
                    ),
            ),
        BrowseOptionRow(
          key: SaveFlowKeys.newRow,
          label: l.playlistNewPlaylist,
          icon: Icons.add_rounded,
          selected: false,
          onTap: inLists == null || _busy.contains('new')
              ? null
              : () => unawaited(_create()),
        ),
      ],
    );
  }
}

/// Asks for a playlist name; the trimmed name, or null when cancelled.
Future<String?> showPlaylistNameDialog(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (BuildContext c) => const _NameDialog(),
    );

/// Owns the text controller, so it lives as long as the dialog's exit
/// animation.
class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _text.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.playlistNewPlaylist),
      content: TextField(
        key: SaveFlowKeys.nameField,
        controller: _text,
        autofocus: true,
        maxLength: 100,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l.playlistNameLabel),
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        StashButton(
          label: l.browseCancel,
          variant: StashButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        StashButton(
          key: SaveFlowKeys.nameCreate,
          label: l.playlistCreate,
          variant: StashButtonVariant.filled,
          onPressed: _submit,
        ),
      ],
    );
  }
}
