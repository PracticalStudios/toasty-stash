/// Tag actions on an item's own page (D93 1 C / 4 D): the "+ Add tag" chip
/// after the Tags chips, and the long-press menu on a tag chip (Go to tag ·
/// Remove). Both use the shared tag picker and its top toast with Undo
/// ([editItemTags]); nothing here is a second picker.
///
/// The chip and the menu only exist when the app has an edit source (a
/// server is set). Offline they are greyed: the app has no write queue.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart' show connectivityProvider;
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../data/edit_source.dart';
import '../state/edit_events.dart';
import '../state/editor_controller.dart' show EditUndo;
import 'tag_picker.dart' show editItemTags;
import 'toast_anchor.dart';

/// True while the app can offer tag edits at all (a server is set).
bool canEditTags(WidgetRef ref) => ref.watch(editSourceProvider) != null;

/// The "+ Add tag" chip (D93 1 C). Opens the shared picker for [kind]
/// [id]; greyed offline; nothing without an edit source.
class AddTagChip extends ConsumerWidget {
  const AddTagChip({super.key, required this.kind, required this.id});

  final EditEntity kind;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!canEditTags(ref) || id.isEmpty) return const SizedBox.shrink();
    final bool online =
        ref.watch(connectivityProvider) == ConnectivityState.online;
    return StashChip(
      label: AppLocalizations.of(context).cardMenuAddTag,
      icon: Icons.add_rounded,
      onSelected: online
          ? (bool _) =>
                unawaited(editItemTags(context, kind: kind, id: id))
          : null,
    );
  }
}

/// Long press on a tag chip opens "Go to tag" / "Remove" (D93 4 D, as in
/// the image viewer); Remove writes the item's tags without it and shows
/// the top toast with Undo. Without an edit source the chip is unchanged.
class TagChipHold extends ConsumerWidget {
  const TagChipHold({
    super.key,
    required this.kind,
    required this.id,
    required this.tag,
    required this.onOpen,
    required this.child,
  });

  final EditEntity kind;

  /// The item that has the tag.
  final String id;
  final EditPick tag;
  final VoidCallback onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!canEditTags(ref)) return child;
    void open() => unawaited(
      showTagChipMenu(
        context,
        kind: kind,
        id: id,
        tag: tag,
        onOpen: onOpen,
        online: ref.read(connectivityProvider) == ConnectivityState.online,
      ),
    );
    // A4: the long press is the chip's only menu, so its screen-reader
    // node says so. MergeSemantics keeps it one node (the chip's own
    // label and tap stay on it) instead of adding a second, unlabeled
    // one above the chip.
    return MergeSemantics(
      child: Semantics(
        hint: AppLocalizations.of(context).tagChipHoldHint,
        onLongPress: open,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onLongPress: open,
          child: child,
        ),
      ),
    );
  }
}

/// The menu itself: "Go to tag" and "Remove" (greyed offline).
Future<void> showTagChipMenu(
  BuildContext context, {
  required EditEntity kind,
  required String id,
  required EditPick tag,
  required VoidCallback onOpen,
  required bool online,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final bool? remove = await showBrowseSheet<bool>(
    context,
    title: tag.name,
    body: (BuildContext sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrowseOptionRow(
          key: const ValueKey<String>('tag-chip-open'),
          label: l.cardMenuGoTag,
          icon: Icons.open_in_new_rounded,
          selected: false,
          onTap: () => Navigator.of(sheet).pop(false),
        ),
        BrowseOptionRow(
          key: const ValueKey<String>('tag-chip-remove'),
          label: l.imageRemove,
          icon: Icons.remove_circle_outline_rounded,
          selected: false,
          // Inert offline and while an earlier Remove is still saving
          // (review r1 A1): a second full-list write could put the first
          // tag back.
          onTap: online && !_removeInFlight
              ? () => Navigator.of(sheet).pop(true)
              : null,
        ),
        const SizedBox(height: StashTokens.space4),
      ],
    ),
  );
  if (remove == null) return;
  if (!remove) {
    onOpen();
    return;
  }
  if (!context.mounted) return;
  await removeItemTag(context, kind: kind, id: id, tag: tag);
}

/// A Remove is saving right now (review r1 A1). Each remove is a
/// read-modify-write of the item's whole tag list; a second one started
/// while the first is in flight would read the list as it was before that
/// write, and its full-list write would silently resurrect the tag the
/// first one removed. The sheet's Remove row is inert while this holds,
/// and a tap that still races it is ignored; long-press again once the
/// toast appears.
bool _removeInFlight = false;

/// Removes one tag from an item: reads the item's current tags, writes the
/// list without [tag] in one update, reports the change so open pages
/// reload, and shows the top toast "Removed X" with Undo (which writes the
/// old list back). A failure shows "Couldn't save" (or the offline line)
/// and changes nothing.
///
/// One remove at a time ([_removeInFlight]): a second Remove started while
/// the first is still saving is ignored (review r1 A1).
Future<void> removeItemTag(
  BuildContext context, {
  required EditEntity kind,
  required String id,
  required EditPick tag,
}) async {
  if (_removeInFlight) return;
  _removeInFlight = true;
  try {
    await _removeItemTag(context, kind: kind, id: id, tag: tag);
  } finally {
    _removeInFlight = false;
  }
}

Future<void> _removeItemTag(
  BuildContext context, {
  required EditEntity kind,
  required String id,
  required EditPick tag,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final EditSource? source = container.read(editSourceProvider);
  if (source == null || id.isEmpty) return;
  final BuildContext toast = lastingToastContext(context) ?? context;
  final Result<EditSnapshot?> r = await source.load(kind, id);
  final EditSnapshot? snap = r.valueOrNull;
  if (!toast.mounted) return;
  if (snap == null) {
    showStashToast(
      toast,
      message: r.isOk ? l.editNotFound : l.editLoadFailed,
    );
    return;
  }
  final List<EditPick> before = EditPick.fromStored(snap.values['tag_ids']);
  if (!before.any((EditPick p) => p.id == tag.id)) return;
  final Result<EditSnapshot> w = await source.update(
    kind,
    id,
    <String, Object?>{
      'tag_ids': <Object?>[
        for (final EditPick p in before)
          if (p.id != tag.id) p.id,
      ],
    },
  );
  if (!toast.mounted) return;
  switch (w) {
    case Err<EditSnapshot>(:final Failure failure):
      showStashToast(
        toast,
        message: isConnectivityFailure(failure)
            ? l.editSaveOffline
            : l.tagPickerSaveFailed,
      );
    case Ok<EditSnapshot>():
      final EditEvents events = container.read(editEventsProvider.notifier)
        ..report(EditEventType.updated, kind, id);
      final EditUndo undo = EditUndo(
        source: source,
        events: events,
        kind: kind,
        id: id,
        input: <String, Object?>{
          'tag_ids': <Object?>[for (final EditPick p in before) p.id],
        },
      );
      showStashToast(
        toast,
        message: l.tagPickerRemoved(tag.name),
        actionLabel: l.sceneUndo,
        onAction: () => unawaited(runUndoToast(toast, l, undo)),
      );
  }
}
