import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/edit_source.dart';
import '../state/edit_events.dart';
import 'edit_strings.dart';
import 'toast_anchor.dart';

/// Asks before deleting [kind] [id] and deletes it (D6, C12 single item,
/// SECURITY-PRIVACY §6). The confirmation names the item (read fresh from
/// the server) and, for scenes, galleries and images, offers the server's
/// file options: delete the file (moved to the trash folder when the
/// server has one, else removed for good; the files are listed) and
/// delete generated files, both starting from the server's defaults. The
/// dialog stays open until the server answers; nothing is removed from the
/// screen before it confirms. There is no undo (the server can't restore
/// a deleted item). Returns true when the item was deleted; the delete is
/// then reported to [editEventsProvider] and a toast names it.
Future<bool> confirmAndDelete(
  BuildContext context, {
  required EditEntity kind,
  required String id,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  // The page that asked may close when the delete is reported; the toast
  // goes where it outlives that page.
  final BuildContext toast = lastingToastContext(context) ?? context;
  final String? deleted = await showDialog<String>(
    context: context,
    builder: (BuildContext _) => DeleteConfirmDialog(kind: kind, id: id),
  );
  if (deleted == null) return false;
  if (toast.mounted) {
    showStashToast(toast, message: l.editDeleted(deleted));
  }
  return true;
}

/// The delete confirmation; pops with the deleted item's name.
class DeleteConfirmDialog extends ConsumerStatefulWidget {
  const DeleteConfirmDialog({super.key, required this.kind, required this.id});

  final EditEntity kind;
  final String id;

  @override
  ConsumerState<DeleteConfirmDialog> createState() =>
      _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends ConsumerState<DeleteConfirmDialog> {
  Result<EditSnapshot?>? _item;
  EditServerSettings? _settings;
  bool? _deleteFile;
  bool? _deleteGenerated;
  bool _deleting = false;
  Failure? _failure;

  late final ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    unawaited(_load());
  }

  Future<void> _load() async {
    final EditSource? source = ref.read(editSourceProvider);
    if (source == null) return;
    setState(() {
      _item = null;
      _failure = null;
    });
    // Started next to the item load. If the dialog closes first, this future
    // (and its 3 s timer) just runs out; the result is ignored.
    final Future<EditServerSettings> settings = readSettingsOrDefaults(
      _container,
    );
    final Result<EditSnapshot?> item = await source.load(
      widget.kind,
      widget.id,
    );
    final EditServerSettings s = await settings;
    if (!mounted) return;
    setState(() {
      _item = item;
      _settings = s;
      _deleteFile ??= s.deleteFileDefault;
      _deleteGenerated ??= s.deleteGeneratedDefault;
    });
  }

  Future<void> _delete(EditSnapshot item) async {
    final EditSource? source = ref.read(editSourceProvider);
    if (source == null || _deleting) return;
    setState(() {
      _deleting = true;
      _failure = null;
    });
    final bool files = widget.kind.hasFiles;
    final Result<bool> r = await source.delete(
      widget.kind,
      widget.id,
      DeleteOptions(
        deleteFile: files && (_deleteFile ?? false),
        deleteGenerated: files && (_deleteGenerated ?? false),
      ),
    );
    if (!mounted) return;
    switch (r) {
      case Ok<bool>():
        ref
            .read(editEventsProvider.notifier)
            .report(EditEventType.deleted, widget.kind, widget.id);
        Navigator.of(context).pop(item.name);
      case Err<bool>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _deleting = false;
          _failure = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String kind = EditStrings.kind(l, widget.kind);
    final Result<EditSnapshot?>? item = _item;
    final EditSnapshot? snap = item?.valueOrNull;

    final Widget content = switch (item) {
      null => Row(
        key: const ValueKey<String>('edit-delete-loading'),
        children: <Widget>[
          const StashSpinner(),
          const SizedBox(width: StashTokens.space3),
          Expanded(child: Text(l.editDeleteLoading)),
        ],
      ),
      Err<EditSnapshot?>() => Text(
        l.editLoadFailed,
        key: const ValueKey<String>('edit-delete-load-failed'),
        style: t.bodyMedium?.copyWith(color: p.dangerInk),
      ),
      Ok<EditSnapshot?>(value: null) => Text(
        l.editNotFoundBody,
        key: const ValueKey<String>('edit-delete-gone'),
      ),
      Ok<EditSnapshot?>(value: final EditSnapshot s) => _details(l, p, t, s),
    };

    return AlertDialog(
      key: const ValueKey<String>('edit-delete-dialog'),
      icon: Icon(Icons.delete_outline_rounded, color: p.dangerInk),
      title: Text(l.editDeleteTitle(kind)),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          content,
          if (_failure != null)
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space3),
              child: Text(
                isConnectivityFailure(_failure!)
                    ? l.editDeleteOffline
                    : l.editDeleteFailed(
                        EditStrings.failureReason(l, _failure!),
                      ),
                key: const ValueKey<String>('edit-delete-failed'),
                style: t.bodyMedium?.copyWith(color: p.dangerInk),
              ),
            ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('edit-delete-cancel'),
          onPressed: _deleting ? null : () => Navigator.of(context).pop(),
          child: Text(l.commonCancel),
        ),
        if (item is Err<EditSnapshot?>)
          TextButton(
            key: const ValueKey<String>('edit-delete-retry'),
            onPressed: _load,
            child: Text(l.browseRetry),
          ),
        if (snap != null)
          StashButton(
            key: const ValueKey<String>('edit-delete-confirm'),
            label: l.editDeleteConfirm,
            variant: StashButtonVariant.danger,
            loading: _deleting,
            loadingSemanticLabel: l.editDeleting,
            onPressed: () => _delete(snap),
          ),
      ],
    );
  }

  Widget _details(
    AppLocalizations l,
    StashPalette p,
    TextTheme t,
    EditSnapshot s,
  ) {
    final bool files = widget.kind.hasFiles;
    final bool trash = _settings?.trashConfigured ?? false;
    final bool deleteFile = _deleteFile ?? false;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l.editDeleteBody(s.name),
          key: const ValueKey<String>('edit-delete-body'),
          style: t.bodyMedium,
        ),
        if (files) ...<Widget>[
          const SizedBox(height: StashTokens.space2),
          SwitchListTile(
            key: const ValueKey<String>('edit-delete-file'),
            contentPadding: EdgeInsets.zero,
            title: Text(trash ? l.editDeleteFileTrash : l.editDeleteFile),
            value: deleteFile,
            onChanged: _deleting
                ? null
                : (bool v) => setState(() => _deleteFile = v),
          ),
          SwitchListTile(
            key: const ValueKey<String>('edit-delete-generated'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.editDeleteGenerated),
            value: _deleteGenerated ?? false,
            onChanged: _deleting
                ? null
                : (bool v) => setState(() => _deleteGenerated = v),
          ),
          if (deleteFile && s.filePaths.isNotEmpty)
            DecoratedBox(
              key: const ValueKey<String>('edit-delete-files'),
              decoration: BoxDecoration(
                color: p.danger.withValues(alpha: 0.16),
                borderRadius: const BorderRadius.all(
                  Radius.circular(StashTokens.radiusSm),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(StashTokens.space2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      trash
                          ? l.editDeleteFilesTrash
                          : l.editDeleteFilesPermanent,
                      style: t.bodyMedium,
                    ),
                    for (int i = 0; i < s.filePaths.length; i++)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: StashTokens.space2,
                          top: StashTokens.space1,
                        ),
                        child: Text(
                          '${i + 1}. ${s.filePaths[i]}',
                          style: t.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            )
          else if (!deleteFile)
            Text(
              l.editDeleteKeepsFiles,
              key: const ValueKey<String>('edit-delete-keeps'),
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
        ],
      ],
    );
  }
}
