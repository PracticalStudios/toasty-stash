import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/content_edit_source.dart';
import '../data/edit_source.dart';
import '../domain/bulk_fields.dart';
import '../domain/edit_forms.dart';
import '../domain/edit_validation.dart';
import '../state/bulk_runner.dart';
import '../state/edit_events.dart';
import 'edit_field_widgets.dart';
import 'edit_strings.dart';
import 'link_picker.dart';
import 'toast_anchor.dart';

/// Most items a bulk delete takes with one tap; more need the count typed
/// (SECURITY-PRIVACY §6 "second gesture for large sets").
const int bulkDeleteTypedAbove = 20;

/// What a bulk edit did, and its undo (null: none).
class BulkEditResult {
  const BulkEditResult(this.outcome, {this.undo, this.undoRead = true});

  final BulkOutcome outcome;
  final BulkUndo? undo;

  /// False when the items could not be read first, so no undo exists.
  final bool undoRead;
}

/// Opens the bulk editor for [ids] of [kind] (C11). Returns what was
/// written (null when closed without applying). The caller's list reloads
/// with the [editEventsProvider] report and its own refresh; a toast
/// states the result and offers the undo when one exists, or says there
/// is none.
Future<BulkEditResult?> openBulkEditor(
  BuildContext context, {
  required EditEntity kind,
  required List<String> ids,
}) async {
  final BulkEditResult? r = await Navigator.of(context, rootNavigator: true)
      .push<BulkEditResult>(
        StashPushRoute<BulkEditResult>(
          context: context,
          fullscreenDialog: true,
          builder: (BuildContext _) => BulkEditorScreen(kind: kind, ids: ids),
        ),
      );
  // Resolved now: a context taken before the full-screen route opened may
  // be gone after it closes.
  if (r == null || r.outcome.done.isEmpty || !context.mounted) return r;
  showBulkEditToast(context, kind: kind, result: r);
  return r;
}

/// Shows a finished bulk write's top toast (D93 5 A): what was updated
/// with Undo when one exists, or why there is none. The toast goes to the
/// lasting overlay context so it outlives the screen that wrote.
void showBulkEditToast(
  BuildContext context, {
  required EditEntity kind,
  required BulkEditResult result,
}) {
  if (result.outcome.done.isEmpty) return;
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final BuildContext toast = lastingToastContext(context) ?? context;
  final String items = EditStrings.count(l, kind, result.outcome.done.length);
  final BulkUndo? undo = result.undo;
  if (undo == null) {
    showStashToast(
      toast,
      message: result.undoRead
          ? l.editBulkUpdatedNoUndo(items, EditStrings.number(l, bulkUndoLimit))
          : l.editBulkUpdatedUndoUnread(items),
    );
    return;
  }
  showStashToast(
    toast,
    message: l.editBulkUpdated(items),
    actionLabel: l.sceneUndo,
    onAction: () =>
        unawaited(runBulkUndoToast(toast, container, l, kind, undo)),
  );
}

/// Full-screen bulk editor (prototype `openBulkEditor`): one row per
/// field with its change (leave / set / clear, or leave / add / remove /
/// set for lists) and, when the change takes one, the value control of
/// the single-item editor. The footer sums up the change, says whether it
/// can be undone, and applies it to every chosen item.
class BulkEditorScreen extends ConsumerStatefulWidget {
  const BulkEditorScreen({super.key, required this.kind, required this.ids});

  final EditEntity kind;
  final List<String> ids;

  @override
  ConsumerState<BulkEditorScreen> createState() => _BulkEditorScreenState();
}

class _BulkEditorScreenState extends ConsumerState<BulkEditorScreen> {
  /// The fields the server takes (D31). Worked out again whenever the
  /// capabilities change ([build] watches them), so a late answer
  /// corrects the list instead of it staying as first shown. O(F).
  List<BulkFieldSpec> get _fields {
    final ServerCapabilities? caps = ref
        .read(capabilitiesProvider)
        .value
        ?.valueOrNull;
    return bulkFieldsFor(
      widget.kind,
      serverKeys: caps?.inputKeys(bulkUpdateInputType(widget.kind)),
      customFields: caps == null || caps.customFields.isNotEmpty,
    );
  }

  BulkChoices _choices = const BulkChoices();
  List<EditIssue> _issues = const <EditIssue>[];
  bool _showIssues = false;
  bool _running = false;

  /// This screen's picker-creation form (D101 5 B): the creations its
  /// pickers make belong to it, and closing the screen drops them.
  late final PickerCreations _creations;
  late final Object _form;

  @override
  void initState() {
    super.initState();
    _creations = ref.read(pickerCreationsProvider.notifier);
    _form = _creations.beginForm();
  }

  @override
  void dispose() {
    _creations.endForm(_form);
    super.dispose();
  }

  bool get _canUndo => widget.ids.length <= bulkUndoLimit;

  bool get _partialDates =>
      ref.read(capabilitiesProvider).value?.valueOrNull?.partialDates ?? true;

  void _setMode(BulkFieldSpec f, BulkMode m) {
    setState(() {
      _choices = _choices.withMode(f.key, m);
      if (BulkFieldSpec.takesValue(m) && !_choices.draft.containsKey(f.key)) {
        _choices = _choices.withValue(f.key, toDraft(f.field, null));
      }
      _recheck();
    });
  }

  void _setValue(BulkFieldSpec f, Object? v) => setState(() {
    _choices = _choices.withValue(f.key, v);
    _recheck();
  });

  void _recheck() {
    _issues = validateBulk(_fields, _choices, partialDates: _partialDates);
  }

  Future<List<EditPick>?> _pick(
    EditEntity kind,
    List<EditPick> selected, {
    required bool multiple,
    Set<String> exclude = const <String>{},
  }) => showLinkPicker(
    context,
    kind: kind,
    selected: selected,
    multiple: multiple,
    exclude: exclude,
  );

  Future<void> _apply() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final ContentEditSource? source = ref.read(contentEditSourceProvider);
    if (source == null || _running) return;
    _recheck();
    if (_issues.isNotEmpty) {
      setState(() => _showIssues = true);
      showStashToast(context, message: l.editFixFields);
      return;
    }
    final Map<String, Object?> input = bulkInput(_fields, _choices);
    if (input.isEmpty) return;
    setState(() => _running = true);
    List<EditSnapshot>? before;
    if (_canUndo) {
      final Result<List<EditSnapshot>> r = await source.loadMany(
        widget.kind,
        widget.ids,
      );
      before = r.valueOrNull;
      if (!mounted) return;
    }
    await _write(source, widget.ids, input, before);
  }

  Future<void> _write(
    ContentEditSource source,
    List<String> ids,
    Map<String, Object?> input,
    List<EditSnapshot>? before, {
    List<String> earlier = const <String>[],
  }) async {
    final BulkOutcome o = await runBulkUpdate(source, widget.kind, ids, input);
    if (!mounted) return;
    final List<String> done = <String>[...earlier, ...o.done];
    if (o.done.isNotEmpty) {
      ref
          .read(editEventsProvider.notifier)
          .reportMany(EditEventType.updated, widget.kind, o.done);
    }
    for (final BulkFailure f in o.failures) {
      ref.read(authRecoveryProvider.notifier).report(f.failure);
    }
    final List<PickerCreation> creations = ref.read(pickerCreationsProvider);
    final String serverId = ref.read(editSourceProvider)?.serverId ?? '';
    final BulkUndo? undo = before == null
        ? null
        : BulkUndo.of(
            source: source,
            kind: widget.kind,
            before: before,
            keys: bulkRestoreKeys(_fields, _choices),
            done: done,
            input: input,
            records: creations,
            serverId: serverId,
            form: _form,
            events: ref.read(editEventsProvider.notifier),
          );
    _creations.consume(serverId, _form);
    final BulkOutcome total = BulkOutcome(
      requested: widget.ids.length,
      done: done,
      failures: o.failures,
    );
    final BulkEditResult result = BulkEditResult(
      total,
      undo: undo,
      // Within the undo limit, no undo means the earlier values were not
      // read (or no item was found when reading them).
      undoRead: !_canUndo || undo != null,
    );
    if (o.failures.isEmpty) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() => _running = false);
    final bool retry = await showBulkOutcomeDialog(
      context,
      kind: widget.kind,
      outcome: total,
    );
    if (!mounted) return;
    if (retry) {
      setState(() => _running = true);
      await _write(source, o.failedIds, input, before, earlier: done);
      return;
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    ref.watch(capabilitiesProvider);
    final List<BulkFieldSpec> fields = _fields;
    final String items = EditStrings.count(l, widget.kind, widget.ids.length);
    final int changes = _choices.active(fields).length;
    final bool canApply = !_running && changes > 0;
    return PopScope<Object?>(
      canPop: !_running,
      child: Scaffold(
        key: ValueKey<String>('bulk-edit-${widget.kind.name}'),
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey<String>('bulk-close'),
            tooltip: l.editClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: _running ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(
            l.editBulkTitle(items),
            key: const ValueKey<String>('bulk-title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.separated(
                      key: const ValueKey<String>('bulk-scroll'),
                      padding: const EdgeInsets.fromLTRB(
                        StashTokens.gutterCompact,
                        StashTokens.space3,
                        StashTokens.gutterCompact,
                        StashTokens.space6,
                      ),
                      itemCount: fields.length,
                      separatorBuilder: (BuildContext c, int i) => Divider(
                        height: StashTokens.space5,
                        color: p.outlineVariant,
                      ),
                      itemBuilder: (BuildContext c, int i) =>
                          _row(l, fields[i]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: p.raised,
            border: Border(top: BorderSide(color: p.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space3,
                vertical: StashTokens.space2,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: StashTokens.space3,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        changes == 0
                            ? l.editBulkNoChanges
                            : l.editBulkChanges(changes),
                        key: const ValueKey<String>('bulk-summary'),
                        style: t.bodyMedium,
                      ),
                      Text(
                        _canUndo
                            ? l.editBulkUndoAvailable
                            : l.editBulkNoUndo(
                                EditStrings.number(l, bulkUndoLimit),
                              ),
                        key: const ValueKey<String>('bulk-undo-note'),
                        style: t.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                  StashButton(
                    key: const ValueKey<String>('bulk-apply'),
                    label: l.editBulkApply(items),
                    variant: StashButtonVariant.filled,
                    loading: _running,
                    loadingSemanticLabel: l.editBulkApplying,
                    onPressed: canApply ? _apply : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l, BulkFieldSpec f) {
    final TextTheme t = Theme.of(context).textTheme;
    final StashPalette p = StashPalette.of(context);
    final BulkMode mode = _choices.modeOf(f.key);
    final List<EditIssue> issues = _showIssues
        ? <EditIssue>[
            for (final EditIssue i in _issues)
              if (i.key == f.key) i,
          ]
        : const <EditIssue>[];
    final bool pickRequired = issues.any(
      (EditIssue i) => i.code == EditIssueCode.required,
    );
    return Column(
      key: ValueKey<String>('bulk-field-${f.key}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(EditStrings.field(l, f.key), style: t.titleSmall),
        const SizedBox(height: StashTokens.space2),
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space2,
          children: <Widget>[
            for (final BulkMode m in f.modes)
              ChoiceChip(
                key: ValueKey<String>('bulk-mode-${f.key}-${m.name}'),
                label: Text(EditStrings.bulkMode(l, m)),
                selected: mode == m,
                onSelected: _running ? null : (_) => _setMode(f, m),
              ),
          ],
        ),
        if (BulkFieldSpec.takesValue(mode)) ...<Widget>[
          const SizedBox(height: StashTokens.space2),
          EditFieldRow(
            key: ValueKey<String>('bulk-value-${f.key}'),
            spec: f.field,
            value: _choices.draft[f.key],
            onChanged: (Object? v) => _setValue(f, v),
            issues: <EditIssue>[
              for (final EditIssue i in issues)
                if (i.code != EditIssueCode.required) i,
            ],
            pickLinks: _pick,
            enabled: !_running,
            partialDates: _partialDates,
          ),
          if (pickRequired)
            Text(
              l.editBulkPickOne,
              key: ValueKey<String>('bulk-issue-${f.key}'),
              style: t.bodySmall?.copyWith(color: p.dangerInk),
            ),
        ],
      ],
    );
  }
}

/// Shows what a bulk write did when part of it failed: how many were
/// done, and each reason with its item count. Returns true for "Retry
/// failed".
Future<bool> showBulkOutcomeDialog(
  BuildContext context, {
  required EditEntity kind,
  required BulkOutcome outcome,
  bool delete = false,
}) async {
  final bool? retry = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) =>
        BulkOutcomeDialog(kind: kind, outcome: outcome, delete: delete),
  );
  return retry ?? false;
}

/// Body of [showBulkOutcomeDialog].
class BulkOutcomeDialog extends StatelessWidget {
  const BulkOutcomeDialog({
    super.key,
    required this.kind,
    required this.outcome,
    this.delete = false,
  });

  final EditEntity kind;
  final BulkOutcome outcome;
  final bool delete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    // Reasons with their item counts (one line per distinct reason).
    final Map<String, int> reasons = <String, int>{};
    for (final BulkFailure f in outcome.failures) {
      final String why = identical(f.failure, bulkItemMissing)
          ? l.editBulkReasonMissing
          : EditStrings.failureReason(l, f.failure);
      reasons[why] = (reasons[why] ?? 0) + f.ids.length;
    }
    return AlertDialog(
      key: const ValueKey<String>('bulk-outcome'),
      icon: Icon(Icons.error_outline_rounded, color: p.dangerInk),
      title: Text(l.editBulkPartialTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            (delete ? l.editBulkPartialDeleted : l.editBulkPartialUpdated)(
              EditStrings.number(l, outcome.done.length),
              EditStrings.number(l, outcome.requested),
            ),
            key: const ValueKey<String>('bulk-outcome-summary'),
            style: t.bodyMedium,
          ),
          const SizedBox(height: StashTokens.space2),
          for (final MapEntry<String, int> e in reasons.entries)
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space1),
              child: Text(
                l.editBulkReasonLine(
                  EditStrings.count(l, kind, e.value),
                  e.key,
                ),
                style: t.bodySmall?.copyWith(color: p.dangerInk),
              ),
            ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('bulk-outcome-close'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.editClose),
        ),
        StashButton(
          key: const ValueKey<String>('bulk-outcome-retry'),
          label: l.editBulkRetryFailed,
          icon: Icons.refresh_rounded,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

/// Asks once before deleting [ids] of [kind] and deletes them (C12,
/// SECURITY-PRIVACY §6): the dialog names the count and kind, offers the
/// server's file options for scenes, galleries and images (trash folder
/// or permanent, from the server's defaults), states that there is no
/// undo, and above [bulkDeleteTypedAbove] items asks for the count to be
/// typed. The dialog stays open until the server answers; part failures
/// are listed with "Retry failed". Returns the outcome (null when
/// cancelled); deletes are reported to [editEventsProvider] once.
Future<BulkOutcome?> confirmBulkDelete(
  BuildContext context, {
  required EditEntity kind,
  required List<String> ids,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final BulkOutcome? o = await showDialog<BulkOutcome>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext _) => BulkDeleteDialog(kind: kind, ids: ids),
  );
  if (o != null && o.done.isNotEmpty && context.mounted) {
    showStashToast(
      lastingToastContext(context) ?? context,
      message: l.editBulkDeleted(EditStrings.count(l, kind, o.done.length)),
    );
  }
  return o;
}

/// The bulk delete confirmation; pops with the outcome.
class BulkDeleteDialog extends ConsumerStatefulWidget {
  const BulkDeleteDialog({super.key, required this.kind, required this.ids});

  final EditEntity kind;
  final List<String> ids;

  @override
  ConsumerState<BulkDeleteDialog> createState() => _BulkDeleteDialogState();
}

class _BulkDeleteDialogState extends ConsumerState<BulkDeleteDialog> {
  final TextEditingController _typed = TextEditingController();
  EditServerSettings? _settings;
  bool? _deleteFile;
  bool? _deleteGenerated;
  bool _deleting = false;
  BulkOutcome? _outcome;
  List<String> _done = const <String>[];

  late final ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    unawaited(_loadSettings());
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final EditServerSettings s = await readSettingsOrDefaults(_container);
    if (!mounted) return;
    setState(() {
      _settings = s;
      _deleteFile ??= s.deleteFileDefault;
      _deleteGenerated ??= s.deleteGeneratedDefault;
    });
  }

  bool get _typedOk =>
      widget.ids.length <= bulkDeleteTypedAbove ||
      _typed.text.trim() == '${widget.ids.length}';

  List<String> get _todo => _outcome?.failedIds ?? widget.ids;

  Future<void> _delete() async {
    final ContentEditSource? source = ref.read(contentEditSourceProvider);
    if (source == null || _deleting) return;
    setState(() => _deleting = true);
    final bool files = widget.kind.hasFiles;
    final BulkOutcome o = await runBulkDelete(
      source,
      widget.kind,
      _todo,
      DeleteOptions(
        deleteFile: files && (_deleteFile ?? false),
        deleteGenerated: files && (_deleteGenerated ?? false),
      ),
    );
    if (!mounted) return;
    if (o.done.isNotEmpty) {
      ref
          .read(editEventsProvider.notifier)
          .reportMany(EditEventType.deleted, widget.kind, o.done);
    }
    for (final BulkFailure f in o.failures) {
      ref.read(authRecoveryProvider.notifier).report(f.failure);
    }
    final List<String> done = <String>[..._done, ...o.done];
    final BulkOutcome total = BulkOutcome(
      requested: widget.ids.length,
      done: done,
      failures: o.failures,
    );
    if (o.failures.isEmpty) {
      Navigator.of(context).pop(total);
      return;
    }
    setState(() {
      _deleting = false;
      _done = done;
      _outcome = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final int n = widget.ids.length;
    final String items = EditStrings.count(l, widget.kind, n);
    final bool files = widget.kind.hasFiles;
    final bool trash = _settings?.trashConfigured ?? false;
    final bool deleteFile = _deleteFile ?? false;
    final BulkOutcome? outcome = _outcome;
    final bool retrying = outcome != null;
    return AlertDialog(
      key: const ValueKey<String>('bulk-delete-dialog'),
      icon: Icon(Icons.delete_outline_rounded, color: p.dangerInk),
      title: Text(l.editBulkDeleteTitle(items)),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l.editBulkDeleteBody(items),
            key: const ValueKey<String>('bulk-delete-body'),
            style: t.bodyMedium,
          ),
          if (files) ...<Widget>[
            const SizedBox(height: StashTokens.space2),
            SwitchListTile(
              key: const ValueKey<String>('bulk-delete-file'),
              contentPadding: EdgeInsets.zero,
              title: Text(trash ? l.editDeleteFileTrash : l.editDeleteFile),
              value: deleteFile,
              onChanged: _deleting || retrying
                  ? null
                  : (bool v) => setState(() => _deleteFile = v),
            ),
            SwitchListTile(
              key: const ValueKey<String>('bulk-delete-generated'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.editDeleteGenerated),
              value: _deleteGenerated ?? false,
              onChanged: _deleting || retrying
                  ? null
                  : (bool v) => setState(() => _deleteGenerated = v),
            ),
            Text(
              deleteFile
                  ? (trash
                        ? l.editDeleteFilesTrash
                        : l.editDeleteFilesPermanent)
                  : l.editDeleteKeepsFiles,
              key: const ValueKey<String>('bulk-delete-file-note'),
              style: t.bodySmall?.copyWith(
                color: deleteFile ? p.dangerInk : p.textMuted,
              ),
            ),
          ],
          if (n > bulkDeleteTypedAbove && !retrying) ...<Widget>[
            const SizedBox(height: StashTokens.space3),
            TextField(
              key: const ValueKey<String>('bulk-delete-typed'),
              controller: _typed,
              enabled: !_deleting,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l.editBulkDeleteTypeLabel,
                helperText: l.editBulkDeleteTypeHint('$n'),
                helperMaxLines: 3,
              ),
            ),
          ],
          if (outcome != null) ...<Widget>[
            const SizedBox(height: StashTokens.space3),
            Text(
              l.editBulkPartialDeleted(
                EditStrings.number(l, outcome.done.length),
                EditStrings.number(l, outcome.requested),
              ),
              key: const ValueKey<String>('bulk-delete-partial'),
              style: t.bodyMedium?.copyWith(color: p.dangerInk),
            ),
            for (final BulkFailure f in outcome.failures)
              Text(
                l.editBulkReasonLine(
                  EditStrings.count(l, widget.kind, f.ids.length),
                  EditStrings.failureReason(l, f.failure),
                ),
                style: t.bodySmall?.copyWith(color: p.dangerInk),
              ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('bulk-delete-cancel'),
          onPressed: _deleting
              ? null
              : () => Navigator.of(context).pop(outcome),
          child: Text(retrying ? l.editClose : l.commonCancel),
        ),
        StashButton(
          key: const ValueKey<String>('bulk-delete-confirm'),
          label: retrying ? l.editBulkRetryFailed : l.editDeleteConfirm,
          variant: StashButtonVariant.danger,
          loading: _deleting,
          loadingSemanticLabel: l.editDeleting,
          onPressed: _typedOk && _settings != null ? _delete : null,
        ),
      ],
    );
  }
}
