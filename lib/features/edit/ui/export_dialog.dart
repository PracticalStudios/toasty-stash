/// Export (C13; Stash web UI list "⋮" > "Export…" / "Export all…",
/// `ExportDialog`): the chosen items, or every item of the kind, with
/// or without the items they refer to ("Include related objects",
/// on by default), exported by the server to a zip that the app
/// downloads and hands to the system "save to" picker.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/export_saver.dart';
import '../data/tools_source.dart';
import 'edit_strings.dart';
import 'toast_anchor.dart';

enum _Phase { ask, exporting, downloading }

/// What an export ended with.
sealed class ExportResult {
  const ExportResult();
}

class ExportDone extends ExportResult {
  const ExportDone(this.saved);
  final ExportSaved saved;
}

class ExportNotSaved extends ExportResult {
  const ExportNotSaved();
}

class ExportFailed extends ExportResult {
  const ExportFailed(this.failure);
  final Failure failure;
}

/// Asks, exports [ids] of [kind] (or every [kind] with [all]) and says
/// how it went.
Future<ExportResult?> exportItems(
  BuildContext context, {
  required EditEntity kind,
  List<String> ids = const <String>[],
  bool all = false,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ExportResult? r = await showDialog<ExportResult>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext _) => ExportDialog(kind: kind, ids: ids, all: all),
  );
  if (r == null || !context.mounted) return r;
  showStashToast(
    lastingToastContext(context) ?? context,
    message: switch (r) {
      ExportDone(:final ExportSaved saved) => l.exportSaved(saved.name),
      ExportNotSaved() => l.exportNotSaved,
      ExportFailed(:final Failure failure) =>
        failure is OfflineFailure ? l.browseWriteOffline : l.exportFailed,
    },
  );
  return r;
}

/// The export question and progress; pops with the [ExportResult].
class ExportDialog extends ConsumerStatefulWidget {
  const ExportDialog({
    super.key,
    required this.kind,
    this.ids = const <String>[],
    this.all = false,
  });

  final EditEntity kind;
  final List<String> ids;
  final bool all;

  @override
  ConsumerState<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends ConsumerState<ExportDialog> {
  bool _related = true;
  _Phase _phase = _Phase.ask;

  Future<void> _run() async {
    final ToolsSource? tools = ref.read(toolsSourceProvider);
    final ExportSaver? saver = ref.read(exportSaverProvider);
    if (tools == null || saver == null) return;
    setState(() => _phase = _Phase.exporting);
    final Result<Uri?> r = await tools.export(
      ExportRequest(
        kind: widget.kind,
        ids: widget.ids,
        all: widget.all,
        includeRelated: _related,
      ),
    );
    if (!mounted) return;
    final Uri? url = r.valueOrNull;
    if (url == null) {
      final Failure f =
          r.failureOrNull ?? const UnknownFailure('No download link');
      ref.read(authRecoveryProvider.notifier).report(f);
      Navigator.of(context).pop(ExportFailed(f));
      return;
    }
    setState(() => _phase = _Phase.downloading);
    final Result<ExportSaved?> saved = await saver.save(url);
    if (!mounted) return;
    Navigator.of(context).pop(switch (saved) {
      Ok<ExportSaved?>(:final ExportSaved? value) =>
        value == null ? const ExportNotSaved() : ExportDone(value),
      Err<ExportSaved?>(:final Failure failure) => ExportFailed(failure),
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String title = widget.all
        ? l.exportAllTitle(EditStrings.kinds(l, widget.kind))
        : l.exportTitle(EditStrings.count(l, widget.kind, widget.ids.length));
    final bool asking = _phase == _Phase.ask;
    return PopScope<Object?>(
      canPop: asking,
      child: AlertDialog(
        key: const ValueKey<String>('export-dialog'),
        title: Text(title),
        scrollable: true,
        content: asking
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l.exportBody),
                  CheckboxListTile(
                    key: const ValueKey<String>('export-related'),
                    contentPadding: EdgeInsets.zero,
                    value: _related,
                    title: Text(l.exportRelated),
                    onChanged: (bool? v) =>
                        setState(() => _related = v ?? true),
                  ),
                ],
              )
            : Row(
                children: <Widget>[
                  const StashSpinner(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _phase == _Phase.exporting
                            ? l.exportPreparing
                            : l.exportDownloading,
                        key: const ValueKey<String>('export-progress'),
                      ),
                    ),
                  ),
                ],
              ),
        actions: asking
            ? <Widget>[
                TextButton(
                  key: const ValueKey<String>('export-cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.commonCancel),
                ),
                StashButton(
                  key: const ValueKey<String>('export-go'),
                  label: l.exportRun,
                  icon: Icons.file_download_outlined,
                  variant: StashButtonVariant.filled,
                  onPressed: () => unawaited(_run()),
                ),
              ]
            : null,
      ),
    );
  }
}
