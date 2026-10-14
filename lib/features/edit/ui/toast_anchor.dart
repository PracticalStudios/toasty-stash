import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/edit_source.dart' show EditEntity, EditSnapshot;
import '../state/bulk_runner.dart';
import '../state/edit_events.dart';
import '../state/editor_controller.dart' show EditUndo;
import 'edit_strings.dart';

/// A context inside the root navigator's overlay that outlives the screen
/// asking for it, so a toast (and an undo's follow-up toast) can still be
/// shown after that screen has closed. It is the first element of the
/// overlay's bottom entry (the app's first page), which lives as long as
/// the navigator. Null when there is no overlay. A few levels are walked
/// at most (O(depth), first child only).
BuildContext? lastingToastContext(BuildContext context) {
  final OverlayState? overlay = Navigator.maybeOf(
    context,
    rootNavigator: true,
  )?.overlay;
  if (overlay == null || !overlay.mounted) return null;
  Element? found;
  void visit(Element e) {
    if (found != null) return;
    if (Overlay.maybeOf(e) != null) {
      found = e;
      return;
    }
    e.visitChildElements(visit);
  }

  overlay.context.visitChildElements(visit);
  return found;
}

/// Runs a save's [undo] and shows what happened: undone, or the created
/// items Undo kept because something else still uses them (D101 5 B).
Future<void> runUndoToast(
  BuildContext toast,
  AppLocalizations l,
  EditUndo undo,
) async {
  final List<String> kept = <String>[];
  final Result<EditSnapshot> r = await undo.run(onKept: kept.add);
  if (!toast.mounted) return;
  showStashToast(
    toast,
    message: r.isOk
        ? (kept.isEmpty ? l.editUndone : l.editUndoKeptInUse(kept.join(', ')))
        : l.editUndoFailed,
  );
}

/// Runs a bulk save's [undo] and shows the restored items — or the created
/// items Undo kept because something else still uses them (D101 5 B).
Future<void> runBulkUndoToast(
  BuildContext toast,
  ProviderContainer container,
  AppLocalizations l,
  EditEntity kind,
  BulkUndo undo,
) async {
  final List<String> kept = <String>[];
  final BulkOutcome o = await undo.run(onKept: kept.add);
  if (o.done.isNotEmpty) {
    container
        .read(editEventsProvider.notifier)
        .reportMany(EditEventType.updated, kind, o.done);
  }
  if (!toast.mounted) return;
  if (kept.isNotEmpty) {
    showStashToast(toast, message: l.editUndoKeptInUse(kept.join(', ')));
    return;
  }
  showStashToast(
    toast,
    message: o.allDone
        ? l.editBulkUndone(EditStrings.count(l, kind, o.done.length))
        : l.editBulkUndoPartial(
            EditStrings.number(l, o.done.length),
            EditStrings.number(l, o.requested),
          ),
  );
}
