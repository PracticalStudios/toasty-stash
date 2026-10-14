/// Gallery content edits (D9, Stash web gallery page): add and remove
/// images, set or reset the cover, and create, change and delete
/// chapters. Every write is confirmed by the server before it shows,
/// sent even while the last read failed (D57.7–8), and reported to [editEventsProvider] as an
/// update of the gallery (its page reloads the gallery and the images).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../connection/auth_recovery.dart';
import '../data/content_edit_source.dart';
import '../data/edit_source.dart' show EditPick;
import '../state/edit_events.dart';
import 'edit_strings.dart';
import 'link_picker.dart';
import 'toast_anchor.dart';

/// One entry of an action sheet.
class EditSheetAction {
  const EditSheetAction(
    this.value,
    this.icon,
    this.label, {
    this.danger = false,
    this.enabled = true,
  });

  final String value;
  final IconData icon;
  final String label;
  final bool danger;
  final bool enabled;
}

/// A bottom sheet of [actions]; returns the chosen value.
Future<String?> showEditActionSheet(
  BuildContext context, {
  required String title,
  required List<EditSheetAction> actions,
}) => showBrowseSheet<String>(
  context,
  title: title,
  body: (BuildContext sheet) {
    final StashPalette p = StashPalette.of(sheet);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final EditSheetAction a in actions)
          ListTile(
            key: ValueKey<String>('edit-action-${a.value}'),
            enabled: a.enabled,
            leading: Icon(a.icon, color: a.danger ? p.dangerInk : null),
            title: Text(
              a.label,
              style: a.danger ? TextStyle(color: p.dangerInk) : null,
            ),
            onTap: () => Navigator.of(sheet).pop(a.value),
          ),
        const SizedBox(height: StashTokens.space3),
      ],
    );
  },
);

ProviderContainer _container(BuildContext context) =>
    ProviderScope.containerOf(context, listen: false);

/// Toasts the outcome of a content write, reports a success as an update
/// of gallery [galleryId], and sends auth problems to recovery. True when
/// the write was saved.
bool _settle(
  BuildContext toast,
  ProviderContainer c,
  AppLocalizations l,
  Result<Object?> r, {
  required EditEntity kind,
  required String id,
  String? saved,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  switch (r) {
    case Ok<Object?>():
      c
          .read(editEventsProvider.notifier)
          .report(EditEventType.updated, kind, id);
      if (saved != null && toast.mounted) {
        showStashToast(
          toast,
          message: saved,
          actionLabel: actionLabel,
          onAction: onAction,
        );
      }
      return true;
    case Err<Object?>(:final Failure failure):
      c.read(authRecoveryProvider.notifier).report(failure);
      if (toast.mounted) {
        showStashToast(
          toast,
          message: isConnectivityFailure(failure)
              ? l.editSaveOffline
              : l.editSaveFailed(EditStrings.failureReason(l, failure)),
        );
      }
      return false;
  }
}

/// The picked [ids] that are not in gallery [galleryId] yet, from their
/// edit fields (one read of the picked images: O(picked)). Null when that
/// read fails (then the add has no undo).
Future<List<String>?> _notYetIn(
  ContentEditSource source,
  String galleryId,
  List<String> ids,
) async {
  final Result<List<EditSnapshot>> r = await source.loadMany(
    EditEntity.image,
    ids,
  );
  final List<EditSnapshot>? snaps = r.valueOrNull;
  if (snaps == null) return null;
  final Set<String> already = <String>{
    for (final EditSnapshot s in snaps)
      if (_galleryIds(s.values['gallery_ids']).contains(galleryId)) s.id,
  };
  return <String>[
    for (final String id in ids)
      if (!already.contains(id)) id,
  ];
}

Set<String> _galleryIds(Object? v) => <String>{
  if (v is List)
    for (final Object? g in v)
      if (g is Map && g['id'] != null) '${g['id']}',
};

/// Picks images and adds them to gallery [galleryId]. Undo removes the
/// images this add put in (images that were in the gallery already stay);
/// when which ones were new cannot be read first, there is no undo.
Future<void> addImagesToGallery(BuildContext context, String galleryId) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = _container(context);
  final ContentEditSource? source = c.read(contentEditSourceProvider);
  if (source == null) return;
  final BuildContext toast = lastingToastContext(context) ?? context;
  final List<EditPick>? picked = await showLinkPicker(
    context,
    kind: EditEntity.image,
    selected: const <EditPick>[],
    multiple: true,
  );
  if (picked == null || picked.isEmpty) return;
  final List<String> ids = <String>[for (final EditPick p in picked) p.id];
  final List<String>? added = await _notYetIn(source, galleryId, ids);
  final Result<bool> r = await source.addGalleryImages(galleryId, ids);
  if (!toast.mounted) return;
  final bool undoable = added != null && added.isNotEmpty;
  _settle(
    toast,
    c,
    l,
    r,
    kind: EditEntity.gallery,
    id: galleryId,
    saved: l.galleryImagesAdded(
      picked.length,
      EditStrings.number(l, picked.length),
    ),
    actionLabel: undoable ? l.sceneUndo : null,
    onAction: !undoable
        ? null
        : () => unawaited(() async {
            final Result<bool> back = await source.removeGalleryImages(
              galleryId,
              added,
            );
            if (!toast.mounted) return;
            _settle(
              toast,
              c,
              l,
              back,
              kind: EditEntity.gallery,
              id: galleryId,
              saved: l.galleryImagesAddUndone,
            );
          }()),
  );
}

/// Puts gallery [galleryId]'s cover back to [previousCoverId] (the image
/// that was the cover), or to the server's default when it had none.
Future<void> _restoreCover(
  BuildContext toast,
  ProviderContainer c,
  AppLocalizations l,
  ContentEditSource source,
  String galleryId,
  String? previousCoverId,
) async {
  final Result<bool> back = previousCoverId == null
      ? await source.resetGalleryCover(galleryId)
      : await source.setGalleryCover(galleryId, previousCoverId);
  if (!toast.mounted) return;
  _settle(
    toast,
    c,
    l,
    back,
    kind: EditEntity.gallery,
    id: galleryId,
    saved: l.galleryCoverRestored,
  );
}

/// The menu of one image of gallery [galleryId]: set as cover (undo puts
/// [previousCoverId] back, or the default cover without one), add a
/// chapter starting at it (when its gallery position [position] is known,
/// 1-based) and remove it from the gallery (undo adds it back).
Future<void> showGalleryImageActions(
  BuildContext context, {
  required String galleryId,
  required String imageId,
  required String imageTitle,
  required int imageCount,
  int? position,
  String? previousCoverId,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = _container(context);
  final String? v = await showEditActionSheet(
    context,
    title: imageTitle,
    actions: <EditSheetAction>[
      EditSheetAction(
        'cover',
        Icons.image_outlined,
        l.gallerySetCover,
      ),
      if (position != null)
        EditSheetAction(
          'chapter',
          Icons.bookmark_add_outlined,
          l.galleryAddChapterHere,
        ),
      EditSheetAction(
        'remove',
        Icons.remove_circle_outline_rounded,
        l.galleryRemoveImage,
        danger: true,
      ),
    ],
  );
  if (v == null || !context.mounted) return;
  final ContentEditSource? source = c.read(contentEditSourceProvider);
  if (source == null) return;
  final BuildContext toast = lastingToastContext(context) ?? context;
  switch (v) {
    case 'cover':
      final Result<bool> r = await source.setGalleryCover(galleryId, imageId);
      if (!toast.mounted) return;
      final bool changed = previousCoverId != imageId;
      _settle(
        toast,
        c,
        l,
        r,
        kind: EditEntity.gallery,
        id: galleryId,
        saved: l.galleryCoverSet,
        actionLabel: changed ? l.sceneUndo : null,
        onAction: !changed
            ? null
            : () => unawaited(
                _restoreCover(toast, c, l, source, galleryId, previousCoverId),
              ),
      );
    case 'chapter':
      await editGalleryChapter(
        context,
        galleryId: galleryId,
        imageCount: imageCount,
        startAt: position,
      );
    case 'remove':
      final Result<bool> r = await source.removeGalleryImages(
        galleryId,
        <String>[imageId],
      );
      if (!toast.mounted) return;
      _settle(
        toast,
        c,
        l,
        r,
        kind: EditEntity.gallery,
        id: galleryId,
        saved: l.galleryImageRemoved,
        actionLabel: l.sceneUndo,
        onAction: () => unawaited(() async {
          final Result<bool> back = await source.addGalleryImages(
            galleryId,
            <String>[imageId],
          );
          if (!toast.mounted) return;
          _settle(
            toast,
            c,
            l,
            back,
            kind: EditEntity.gallery,
            id: galleryId,
            saved: l.galleryImageRestored,
          );
        }()),
      );
  }
}

/// Goes back to the server's default cover of gallery [galleryId]; undo
/// sets [previousCoverId] (the cover it had) again.
Future<void> resetGalleryCover(
  BuildContext context,
  String galleryId, {
  String? previousCoverId,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = _container(context);
  final ContentEditSource? source = c.read(contentEditSourceProvider);
  if (source == null) return;
  final BuildContext toast = lastingToastContext(context) ?? context;
  final Result<bool> r = await source.resetGalleryCover(galleryId);
  if (!toast.mounted) return;
  _settle(
    toast,
    c,
    l,
    r,
    kind: EditEntity.gallery,
    id: galleryId,
    saved: l.galleryCoverReset,
    actionLabel: previousCoverId != null ? l.sceneUndo : null,
    onAction: previousCoverId == null
        ? null
        : () => unawaited(
            _restoreCover(toast, c, l, source, galleryId, previousCoverId),
          ),
  );
}

/// A chapter row's menu: edit or delete.
Future<void> showGalleryChapterActions(
  BuildContext context, {
  required String galleryId,
  required ChapterRecord chapter,
  required int imageCount,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final String? v = await showEditActionSheet(
    context,
    title: chapter.title,
    actions: <EditSheetAction>[
      EditSheetAction(
        'edit',
        Icons.edit_outlined,
        l.galleryEditChapter,
      ),
      EditSheetAction(
        'delete',
        Icons.delete_outline_rounded,
        l.galleryDeleteChapter,
        danger: true,
      ),
    ],
  );
  if (v == null || !context.mounted) return;
  if (v == 'edit') {
    await editGalleryChapter(
      context,
      galleryId: galleryId,
      imageCount: imageCount,
      chapter: chapter,
    );
  } else {
    await deleteGalleryChapter(context, galleryId: galleryId, chapter: chapter);
  }
}

/// Creates a chapter of gallery [galleryId] (starting at [startAt]) or
/// changes [chapter]: a dialog asks for the title and the first image's
/// number (1 to [imageCount]).
Future<void> editGalleryChapter(
  BuildContext context, {
  required String galleryId,
  required int imageCount,
  ChapterRecord? chapter,
  int? startAt,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = _container(context);
  final BuildContext toast = lastingToastContext(context) ?? context;
  final ChapterRecord? saved = await showDialog<ChapterRecord>(
    context: context,
    builder: (BuildContext _) => ChapterDialog(
      galleryId: galleryId,
      imageCount: imageCount,
      chapter: chapter,
      startAt: startAt,
    ),
  );
  if (saved == null) return;
  c
      .read(editEventsProvider.notifier)
      .report(EditEventType.updated, EditEntity.gallery, galleryId);
  if (toast.mounted) showStashToast(toast, message: l.galleryChapterSaved);
}

/// Asks, then deletes [chapter]; undo creates it again.
Future<void> deleteGalleryChapter(
  BuildContext context, {
  required String galleryId,
  required ChapterRecord chapter,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = _container(context);
  final ContentEditSource? source = c.read(contentEditSourceProvider);
  if (source == null) return;
  final BuildContext toast = lastingToastContext(context) ?? context;
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext d) => AlertDialog(
      key: const ValueKey<String>('chapter-delete-dialog'),
      title: Text(l.galleryChapterDeleteTitle),
      content: Text(l.galleryChapterDeleteBody(chapter.title)),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('chapter-delete-cancel'),
          onPressed: () => Navigator.of(d).pop(false),
          child: Text(l.commonCancel),
        ),
        StashButton(
          key: const ValueKey<String>('chapter-delete-confirm'),
          label: l.editDeleteConfirm,
          variant: StashButtonVariant.danger,
          onPressed: () => Navigator.of(d).pop(true),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final Result<bool> r = await source.deleteChapter(chapter.id);
  if (!toast.mounted) return;
  _settle(
    toast,
    c,
    l,
    r,
    kind: EditEntity.gallery,
    id: galleryId,
    saved: l.galleryChapterDeleted,
    actionLabel: l.sceneUndo,
    onAction: () => unawaited(() async {
      final Result<ChapterRecord> back = await source.createChapter(
        galleryId,
        title: chapter.title,
        imageIndex: chapter.imageIndex,
      );
      if (!toast.mounted) return;
      _settle(
        toast,
        c,
        l,
        back,
        kind: EditEntity.gallery,
        id: galleryId,
        saved: l.galleryChapterRestored,
      );
    }()),
  );
}

/// Chapter title and first image; saves on the server and pops with what
/// it stored.
class ChapterDialog extends ConsumerStatefulWidget {
  const ChapterDialog({
    super.key,
    required this.galleryId,
    required this.imageCount,
    this.chapter,
    this.startAt,
  });

  final String galleryId;
  final int imageCount;
  final ChapterRecord? chapter;
  final int? startAt;

  @override
  ConsumerState<ChapterDialog> createState() => _ChapterDialogState();
}

class _ChapterDialogState extends ConsumerState<ChapterDialog> {
  late final TextEditingController _title = TextEditingController(
    text: widget.chapter?.title ?? '',
  );
  late final TextEditingController _index = TextEditingController(
    text: '${widget.chapter?.imageIndex ?? widget.startAt ?? 1}',
  );
  bool _tried = false;
  bool _saving = false;
  Failure? _failure;

  @override
  void dispose() {
    _title.dispose();
    _index.dispose();
    super.dispose();
  }

  int? get _indexValue {
    final int? v = int.tryParse(_index.text.trim());
    if (v == null || v < 1) return null;
    if (widget.imageCount > 0 && v > widget.imageCount) return null;
    return v;
  }

  bool get _titleOk => _title.text.trim().isNotEmpty;

  Future<void> _save() async {
    setState(() => _tried = true);
    final int? index = _indexValue;
    if (!_titleOk || index == null || _saving) return;
    final ContentEditSource? source = ref.read(contentEditSourceProvider);
    if (source == null) return;
    setState(() {
      _saving = true;
      _failure = null;
    });
    final ChapterRecord? old = widget.chapter;
    final Result<ChapterRecord> r = old == null
        ? await source.createChapter(
            widget.galleryId,
            title: _title.text.trim(),
            imageIndex: index,
          )
        : await source.updateChapter(
            old.id,
            title: _title.text.trim(),
            imageIndex: index,
          );
    if (!mounted) return;
    switch (r) {
      case Ok<ChapterRecord>(:final ChapterRecord value):
        Navigator.of(context).pop(value);
      case Err<ChapterRecord>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _saving = false;
          _failure = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Failure? f = _failure;
    return AlertDialog(
      key: const ValueKey<String>('chapter-dialog'),
      title: Text(
        widget.chapter == null ? l.galleryAddChapter : l.galleryEditChapter,
      ),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            key: const ValueKey<String>('chapter-title'),
            controller: _title,
            enabled: !_saving,
            autofocus: widget.chapter == null,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.galleryChapterTitleLabel,
              errorText: _tried && !_titleOk ? l.editIssueRequired : null,
            ),
          ),
          const SizedBox(height: StashTokens.space3),
          TextField(
            key: const ValueKey<String>('chapter-index'),
            controller: _index,
            enabled: !_saving,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l.galleryChapterImageLabel,
              helperText: widget.imageCount > 0
                  ? l.galleryChapterImageRange(
                      EditStrings.number(l, widget.imageCount),
                    )
                  : null,
              errorText: _tried && _indexValue == null
                  ? l.galleryChapterImageRange(
                      EditStrings.number(l, widget.imageCount),
                    )
                  : null,
            ),
          ),
          if (f != null)
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space3),
              child: Text(
                isConnectivityFailure(f)
                    ? l.editSaveOffline
                    : l.editSaveFailed(EditStrings.failureReason(l, f)),
                key: const ValueKey<String>('chapter-failed'),
                style: TextStyle(color: p.dangerInk),
              ),
            ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('chapter-cancel'),
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l.commonCancel),
        ),
        StashButton(
          key: const ValueKey<String>('chapter-save'),
          label: l.editSave,
          variant: StashButtonVariant.filled,
          loading: _saving,
          loadingSemanticLabel: l.editSaving,
          onPressed: _save,
        ),
      ],
    );
  }
}
