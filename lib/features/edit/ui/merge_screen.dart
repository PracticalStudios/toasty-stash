/// Merging tags, performers and scenes (P3.4, D5 / D14 / D17; prototype
/// `mergeDialog`, Stash web UI merge dialogs). Entry points: a detail
/// page's "⋮" (the item is the first choice) and a Browse selection.
///
/// The page lists the items, the one to merge into (radio), a preview of
/// which values win (the destination's by default; a source's value can
/// be picked where the server takes `values`), for scenes whether play
/// and O history carry over, and a note that it cannot be undone. Merge
/// asks once more, runs the one server transaction, then reads the
/// sources back: all gone is a success, some left is a partial result
/// that is said plainly, and a failed answer is checked the same way (a
/// lost answer may still have merged).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/router/nav_intents.dart';
import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/browse_routes.dart';
import '../../connection/auth_recovery.dart';
import '../data/edit_source.dart' show EditPick;
import '../data/merge_source.dart';
import '../domain/edit_fields.dart';
import '../domain/merge_plan.dart';
import '../state/edit_events.dart';
import 'edit_strings.dart';
import 'edit_value_text.dart';
import 'link_picker.dart';
import 'toast_anchor.dart';

/// What a merge did.
class MergeOutcome {
  const MergeOutcome({
    required this.kind,
    required this.destinationId,
    required this.destinationName,
    required this.merged,
    required this.remaining,
    this.failure,
  });

  final EditEntity kind;
  final String destinationId;
  final String destinationName;

  /// Sources the server merged away (deleted).
  final List<String> merged;

  /// Sources still there afterwards.
  final List<String> remaining;

  /// The server's error, when it answered with one.
  final Failure? failure;

  bool get complete => remaining.isEmpty && merged.isNotEmpty;
  bool get partial => merged.isNotEmpty && remaining.isNotEmpty;
}

/// Opens the merge page for [ids] of [kind] ([destinationId] preselected,
/// else the first). Returns the outcome when something was merged.
Future<MergeOutcome?> openMergeScreen(
  BuildContext context, {
  required EditEntity kind,
  required List<String> ids,
  String? destinationId,
}) => Navigator.of(context, rootNavigator: true).push<MergeOutcome>(
  StashPushRoute<MergeOutcome>(
    context: context,
    fullscreenDialog: true,
    builder: (BuildContext _) =>
        MergeScreen(kind: kind, ids: ids, destinationId: destinationId),
  ),
);

/// The merge page (see the library comment).
class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({
    super.key,
    required this.kind,
    required this.ids,
    this.destinationId,
  });

  final EditEntity kind;
  final List<String> ids;
  final String? destinationId;

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  late List<String> _ids = <String>[...widget.ids.toSet().take(mergeMaxItems)];
  final Map<String, EditSnapshot> _items = <String, EditSnapshot>{};
  String? _destination;
  bool _loading = true;
  Failure? _loadFailure;
  bool _running = false;
  bool _playHistory = true;
  bool _oHistory = true;

  /// Field key → id of the item whose value wins (default: destination).
  final Map<String, String> _picked = <String, String>{};
  int _request = 0;

  EditEntity get _kind => widget.kind;

  @override
  void initState() {
    super.initState();
    _destination = widget.destinationId ?? _ids.firstOrNull;
    unawaited(_load(_ids));
  }

  Future<void> _load(List<String> ids) async {
    final MergeSource? src = ref.read(mergeSourceProvider);
    if (src == null) return;
    final List<String> missing = <String>[
      for (final String id in ids)
        if (!_items.containsKey(id)) id,
    ];
    if (missing.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    final int id = ++_request;
    setState(() {
      _loading = true;
      _loadFailure = null;
    });
    final Result<List<EditSnapshot>> r = await src.load(_kind, missing);
    if (!mounted || id != _request) return;
    switch (r) {
      case Ok<List<EditSnapshot>>(:final List<EditSnapshot> value):
        setState(() {
          _loading = false;
          for (final EditSnapshot s in value) {
            _items[s.id] = s;
          }
          // Items that are gone leave the list.
          _ids = <String>[
            for (final String i in _ids)
              if (_items.containsKey(i)) i,
          ];
          if (!_ids.contains(_destination)) _destination = _ids.firstOrNull;
        });
      case Err<List<EditSnapshot>>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _loading = false;
          _loadFailure = failure;
        });
    }
  }

  ServerCapabilities? get _caps =>
      ref.watch(capabilitiesProvider).value?.valueOrNull;

  List<EditFieldSpec> _fields() {
    final ServerCapabilities? caps = _caps;
    return editFieldsFor(
      _kind,
      customFields: caps == null || caps.customFields.isNotEmpty,
      serverKeys: caps?.inputKeys(editUpdateInputType(_kind)),
    );
  }

  MergeItem _item(String id) {
    final EditSnapshot s = _items[id]!;
    return MergeItem(id: s.id, name: s.name, values: s.values);
  }

  List<MergeFieldChoice> _choices() {
    final String? dest = _destination;
    if (dest == null || !_items.containsKey(dest)) {
      return const <MergeFieldChoice>[];
    }
    if (!mergeValuesAvailable(_caps, _kind)) return const <MergeFieldChoice>[];
    return mergeFieldChoices(_fields(), _item(dest), <MergeItem>[
      for (final String id in _ids)
        if (id != dest) _item(id),
    ]);
  }

  String _name(AppLocalizations l, String id) {
    final String n = _items[id]?.name ?? '';
    return n.trim().isEmpty ? l.mergeUntitled(id) : n;
  }

  Future<void> _add() async {
    final List<EditPick>? picked = await showLinkPicker(
      context,
      kind: _kind,
      selected: <EditPick>[
        for (final String id in _ids)
          EditPick(id, _name(AppLocalizations.of(context), id)),
      ],
      multiple: true,
      allowCreate: false, // No Create row (D101 4).
    );
    if (picked == null || !mounted) return;
    final List<String> next = <String>{for (final EditPick p in picked) p.id}
        .take(mergeMaxItems)
        .toList();
    if (picked.length > mergeMaxItems) {
      showStashToast(
        context,
        message: AppLocalizations.of(context).mergeTooMany(mergeMaxItems),
      );
    }
    setState(() {
      _ids = next;
      if (!_ids.contains(_destination)) _destination = _ids.firstOrNull;
    });
    await _load(next);
  }

  void _remove(String id) => setState(() {
    _ids = <String>[
      for (final String i in _ids)
        if (i != id) i,
    ];
    if (_destination == id) _destination = _ids.firstOrNull;
  });

  Future<void> _merge() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final MergeSource? src = ref.read(mergeSourceProvider);
    final String? dest = _destination;
    if (src == null || dest == null || _ids.length < 2 || _running) return;
    final List<String> sources = <String>[
      for (final String id in _ids)
        if (id != dest) id,
    ];
    final String kinds = EditStrings.kinds(l, _kind);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext d) => AlertDialog(
        key: const ValueKey<String>('merge-confirm-dialog'),
        title: Text(l.mergeConfirmTitle(sources.length, _name(l, dest))),
        content: Text(l.mergeCannotUndo(kinds)),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('merge-confirm-cancel'),
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(l.commonCancel),
          ),
          StashButton(
            key: const ValueKey<String>('merge-confirm-go'),
            label: l.mergeRun,
            variant: StashButtonVariant.danger,
            onPressed: () => Navigator.of(d).pop(true),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _running = true);
    final Map<String, Object?> values = mergeValuesOf(
      _choices(),
      _picked,
      dest,
    );
    final Result<String> r = await src.merge(
      MergeRequest(
        kind: _kind,
        sources: sources,
        destination: dest,
        values: values.isEmpty ? null : values,
        playHistory: _playHistory,
        oHistory: _oHistory,
      ),
    );
    // Read the sources back: the one way to know what the server did,
    // also when the answer was an error or never arrived.
    final Result<List<EditSnapshot>> check = await src.load(_kind, sources);
    if (!mounted) return;
    final Failure? failure = r.failureOrNull;
    if (failure != null) {
      ref.read(authRecoveryProvider.notifier).report(failure);
    }
    final List<EditSnapshot>? left = check.valueOrNull;
    if (left == null) {
      // Unknown: nothing to report as done; the lists refresh anyway.
      setState(() => _running = false);
      _reportUpdated(dest);
      await _say(
        l.mergeUnknownTitle,
        failure == null
            ? l.mergeUnknownBody(kinds)
            : l.mergeFailedBody(EditStrings.failureReason(l, failure)),
      );
      return;
    }
    final Set<String> leftIds = <String>{
      for (final EditSnapshot s in left) s.id,
    };
    final MergeOutcome outcome = MergeOutcome(
      kind: _kind,
      destinationId: dest,
      destinationName: _name(l, dest),
      merged: <String>[
        for (final String id in sources)
          if (!leftIds.contains(id)) id,
      ],
      remaining: <String>[
        for (final String id in sources)
          if (leftIds.contains(id)) id,
      ],
      failure: failure,
    );
    final EditEvents events = ref.read(editEventsProvider.notifier);
    for (final String id in outcome.merged) {
      events.report(EditEventType.deleted, _kind, id);
    }
    if (outcome.merged.isEmpty) {
      setState(() => _running = false);
      await _say(
        l.mergeFailedTitle,
        failure == null
            ? l.mergeNothingBody
            : l.mergeFailedBody(EditStrings.failureReason(l, failure)),
      );
      return;
    }
    _reportUpdated(dest);
    if (outcome.partial) {
      setState(() {
        _running = false;
        for (final String id in outcome.merged) {
          _items.remove(id);
        }
        _ids = <String>[
          for (final String id in _ids)
            if (!outcome.merged.contains(id)) id,
        ];
      });
      await _say(
        l.mergePartialTitle,
        l.mergePartialBody(
          outcome.merged.length,
          outcome.remaining.length,
          <String>[for (final String id in outcome.remaining) _name(l, id)]
              .join(', '),
        ),
      );
      if (mounted) Navigator.of(context).pop(outcome);
      return;
    }
    Navigator.of(context).pop(outcome);
  }

  void _reportUpdated(String dest) => ref
      .read(editEventsProvider.notifier)
      .report(EditEventType.updated, _kind, dest);

  Future<void> _say(String title, String body) => showDialog<void>(
    context: context,
    builder: (BuildContext d) => AlertDialog(
      key: const ValueKey<String>('merge-result-dialog'),
      title: Text(title),
      content: Text(body),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('merge-result-ok'),
          onPressed: () => Navigator.of(d).pop(),
          child: Text(MaterialLocalizations.of(d).okButtonLabel),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String kinds = EditStrings.kinds(l, _kind);
    final bool ready = !_loading && _loadFailure == null;
    final bool canMerge =
        ready && !_running && _ids.length >= 2 && _destination != null;
    return PopScope<Object?>(
      canPop: !_running,
      child: Scaffold(
        key: const ValueKey<String>('merge-screen'),
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey<String>('merge-close'),
            tooltip: l.editClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: _running ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(
            l.mergeTitle(kinds),
            key: const ValueKey<String>('merge-title'),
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
                    // D182 Q2 A: the states crossfade (each carries its own key).
                    child: StashStateSwap(child: _body(l, kinds)),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: ready
            ? _MergeBar(
                note: _ids.length < 2
                    ? l.mergeNeedTwo(kinds)
                    : l.mergeCannotUndo(kinds),
                label: l.mergeRun,
                running: _running,
                runningLabel: l.mergeRunning,
                onMerge: canMerge ? () => unawaited(_merge()) : null,
              )
            : null,
      ),
    );
  }

  Widget _header(String text, {Key? key}) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          key: key,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _note(String text, {Key? key, IconData? icon, bool warn = false}) {
    final StashPalette p = StashPalette.of(context);
    final Color color = warn ? p.dangerInk : p.textMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: StashTokens.iconSm, color: color),
            const SizedBox(width: StashTokens.space2),
          ],
          Expanded(
            child: Text(
              text,
              key: key,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l, String kinds) {
    if (_loading) {
      return Center(
        key: const ValueKey<String>('merge-loading'),
        child: StashSpinner(semanticLabel: l.mergeLoading),
      );
    }
    final Failure? f = _loadFailure;
    if (f != null) {
      return StateBlock(
        key: const ValueKey<String>('merge-load-error'),
        kind: isConnectivityFailure(f)
            ? StateBlockKind.offline
            : StateBlockKind.error,
        title: l.mergeLoadFailed,
        message: EditStrings.failureMessage(l, f),
        actionLabel: l.browseRetry,
        onAction: () => unawaited(_load(_ids)),
      );
    }
    final List<MergeFieldChoice> choices = _choices();
    final bool valuesOk = mergeValuesAvailable(_caps, _kind);
    final bool enabled = !_running;
    return ListView(
      key: const ValueKey<String>('merge-list'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        _header(l.mergeInto, key: const ValueKey<String>('merge-section-into')),
        _note(l.mergeIntoNote(kinds)),
        RadioGroup<String>(
          groupValue: _destination,
          onChanged: (String? v) {
            if (!enabled || v == null) return;
            setState(() {
              _destination = v;
              _picked.clear();
            });
          },
          child: Column(
            children: <Widget>[
              for (final String id in _ids)
                RadioListTile<String>(
                  key: ValueKey<String>('merge-item-$id'),
                  value: id,
                  enabled: enabled,
                  title: Text(_name(l, id)),
                  subtitle: Text(
                    id == _destination ? l.mergeKept : l.mergeMergedAway,
                  ),
                  secondary: IconButton(
                    key: ValueKey<String>('merge-remove-$id'),
                    tooltip: l.editRemove(_name(l, id)),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: enabled ? () => _remove(id) : null,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashButton(
              key: const ValueKey<String>('merge-add'),
              label: l.mergeAdd(kinds),
              icon: Icons.add_rounded,
              variant: StashButtonVariant.outline,
              onPressed: enabled && _ids.length < mergeMaxItems
                  ? () => unawaited(_add())
                  : null,
            ),
          ),
        ),
        if (_ids.length >= 2) ...<Widget>[
          _header(
            l.mergeValuesSection,
            key: const ValueKey<String>('merge-section-values'),
          ),
          if (!valuesOk)
            _note(
              l.mergeValuesLocked,
              key: const ValueKey<String>('merge-values-locked'),
              icon: Icons.info_outline_rounded,
            )
          else if (choices.isEmpty)
            _note(
              l.mergeValuesSame,
              key: const ValueKey<String>('merge-values-same'),
            )
          else
            for (final MergeFieldChoice c in choices) _choice(l, c, enabled),
          if (_kind == EditEntity.scene) ...<Widget>[
            _header(l.mergeHistorySection),
            SwitchListTile(
              key: const ValueKey<String>('merge-play-history'),
              value: _playHistory,
              title: Text(l.mergePlayHistory),
              onChanged: enabled
                  ? (bool v) => setState(() => _playHistory = v)
                  : null,
            ),
            SwitchListTile(
              key: const ValueKey<String>('merge-o-history'),
              value: _oHistory,
              title: Text(l.mergeOHistory),
              onChanged: enabled
                  ? (bool v) => setState(() => _oHistory = v)
                  : null,
            ),
          ],
          const SizedBox(height: StashTokens.space2),
          _note(l.mergeRelationsNote(kinds), icon: Icons.merge_type_rounded),
          _note(
            l.mergeCannotUndo(kinds),
            key: const ValueKey<String>('merge-cannot-undo'),
            icon: Icons.warning_amber_rounded,
            warn: true,
          ),
        ],
      ],
    );
  }

  Widget _choice(AppLocalizations l, MergeFieldChoice c, bool enabled) {
    final String key = c.spec.key;
    final String dest = _destination!;
    final String chosen = _picked[key] ?? dest;
    return Column(
      key: ValueKey<String>('merge-field-$key'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            0,
          ),
          child: Text(
            EditStrings.field(l, key),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        RadioGroup<String>(
          groupValue: chosen,
          onChanged: (String? v) {
            if (!enabled || v == null) return;
            setState(() => _picked[key] = v);
          },
          child: Column(
            children: <Widget>[
              for (final MergeOption o in c.options)
                RadioListTile<String>(
                  key: ValueKey<String>('merge-option-$key-${o.itemId}'),
                  value: o.itemId,
                  enabled: enabled,
                  dense: true,
                  title: Text(
                    describeEditValue(
                      l,
                      c.spec,
                      o.value,
                      empty: l.scrapeEmptyValue,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    o.itemId == dest
                        ? l.mergeFromKept(o.itemName)
                        : l.mergeFrom(o.itemName),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bottom bar: what merging means, and Merge.
class _MergeBar extends StatelessWidget {
  const _MergeBar({
    required this.note,
    required this.label,
    required this.running,
    required this.runningLabel,
    required this.onMerge,
  });

  final String note;
  final String label;
  final bool running;
  final String runningLabel;
  final VoidCallback? onMerge;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        border: Border(top: BorderSide(color: p.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: StashTokens.space3,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              Text(
                note,
                key: const ValueKey<String>('merge-bar-note'),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: p.textMuted),
              ),
              StashButton(
                key: const ValueKey<String>('merge-run'),
                label: label,
                icon: Icons.merge_type_rounded,
                variant: StashButtonVariant.filled,
                loading: running,
                loadingSemanticLabel: runningLabel,
                onPressed: onMerge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the merge page for [ids] and, after a merge, says so with an
/// "Open" action for the destination (left out when it is [pageId], the
/// page the merge was started from). Partial results were already
/// explained on the page.
Future<MergeOutcome?> mergeItems(
  BuildContext context, {
  required EditEntity kind,
  required List<String> ids,
  String? destinationId,
  String? pageId,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer c = ProviderScope.containerOf(context, listen: false);
  final NavIntents nav = c.read(navIntentsProvider);
  final NavigatorState root = Navigator.of(context, rootNavigator: true);
  final MergeOutcome? o = await openMergeScreen(
    context,
    kind: kind,
    ids: ids,
    destinationId: destinationId,
  );
  if (o == null || !o.complete) return o;
  // The page that started it may be gone (its item was merged away): the
  // toast goes where it outlives pages, found after the merge page closed.
  final BuildContext? toast = context.mounted
      ? lastingToastContext(context) ?? context
      : _overlayToast(root);
  if (toast == null || !toast.mounted) return o;
  final bool openDestination = o.destinationId != pageId;
  showStashToast(
    toast,
    message: l.mergeDone(o.merged.length, o.destinationName),
    actionLabel: openDestination ? l.mergeOpen : null,
    onAction: openDestination
        ? () => nav.push(
            BrowseRoutes.detail(
              browseKindOf(kind),
              o.destinationId,
              title: o.destinationName,
            ),
          )
        : null,
  );
  return o;
}

BuildContext? _overlayToast(NavigatorState root) {
  final BuildContext? overlay = root.mounted ? root.overlay?.context : null;
  return overlay == null ? null : lastingToastContext(overlay);
}
