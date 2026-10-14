import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/content_edit_source.dart';
import '../state/edit_events.dart';
import 'edit_strings.dart';
import 'toast_anchor.dart';

/// Most scenes the order screen takes (a list of this many rows stays
/// smooth; writing a full reorder is ⌈N / 100⌉ requests).
const int groupOrderMaxScenes = 1000;

/// Scenes per `scenesUpdate` request.
const int groupOrderChunk = 100;

/// Opens the order screen of group [groupId]: its scenes (scene numbers,
/// D18) or, with [subGroups], its sub-groups (`reorderSubGroups`).
void openGroupOrder(
  BuildContext context, {
  required String groupId,
  bool subGroups = false,
}) {
  unawaited(
    Navigator.of(context, rootNavigator: true).push<void>(
      StashPushRoute<void>(
        context: context,
        fullscreenDialog: true,
        builder: (BuildContext _) =>
            GroupOrderScreen(groupId: groupId, subGroups: subGroups),
      ),
    ),
  );
}

/// One row being ordered.
class _Row {
  const _Row(this.id, this.title, this.detail);
  final String id;
  final String title;
  final String? detail;
}

/// Reorders a group's scenes or sub-groups: drag the handle, or use the
/// move up / down buttons (keyboard and screen readers). Save writes the
/// new order and offers one undo that writes the old order back.
///
/// Scenes: each scene whose number changes is written with its full group
/// list (so it keeps its other groups), numbered 1..N in the new order.
/// Sub-groups: one `reorderSubGroups` call puts every sub-group but the
/// last, in the new order, before the last one.
class GroupOrderScreen extends ConsumerStatefulWidget {
  const GroupOrderScreen({
    super.key,
    required this.groupId,
    this.subGroups = false,
  });

  final String groupId;
  final bool subGroups;

  @override
  ConsumerState<GroupOrderScreen> createState() => _GroupOrderScreenState();
}

class _GroupOrderScreenState extends ConsumerState<GroupOrderScreen> {
  Result<GroupOrderRecord?>? _loaded;
  List<_Row> _order = const <_Row>[];
  List<_Row> _original = const <_Row>[];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    final ContentEditSource? source = ref.read(contentEditSourceProvider);
    if (source == null) return;
    setState(() => _loaded = null);
    final Result<GroupOrderRecord?> r = await source.groupOrder(widget.groupId);
    if (!mounted) return;
    final GroupOrderRecord? g = r.valueOrNull;
    final List<_Row> rows = g == null
        ? const <_Row>[]
        : widget.subGroups
        ? <_Row>[
            for (final SubGroupRecord s in g.subGroups)
              _Row(s.id, s.name, s.description),
          ]
        : <_Row>[
            for (final GroupSceneRecord s in g.scenes)
              _Row(s.id, s.title, s.date),
          ];
    setState(() {
      _loaded = r;
      _order = List<_Row>.of(rows);
      _original = rows;
    });
  }

  bool get _changed {
    if (_order.length != _original.length) return false;
    for (int i = 0; i < _order.length; i++) {
      if (_order[i].id != _original[i].id) return true;
    }
    return false;
  }

  void _move(int from, int to) {
    if (from == to || to < 0 || to >= _order.length) return;
    setState(() {
      final List<_Row> next = List<_Row>.of(_order);
      final _Row r = next.removeAt(from);
      next.insert(to, r);
      _order = next;
    });
  }

  Future<void> _save() async {
    final ContentEditSource? source = ref.read(contentEditSourceProvider);
    final GroupOrderRecord? g = _loaded?.valueOrNull;
    if (source == null || g == null || _saving || !_changed) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final BuildContext toast = lastingToastContext(context) ?? context;
    final ProviderContainer c = ProviderScope.containerOf(
      context,
      listen: false,
    );
    setState(() => _saving = true);
    final List<String> ids = <String>[for (final _Row r in _order) r.id];
    final List<String> before = <String>[for (final _Row r in _original) r.id];
    final Future<Failure?> Function() undo;
    final Failure? failure;
    if (widget.subGroups) {
      failure = await _writeSubGroups(source, ids);
      undo = () => _writeSubGroups(source, before);
    } else {
      final Map<String, GroupSceneRecord> scenes = <String, GroupSceneRecord>{
        for (final GroupSceneRecord s in g.scenes) s.id: s,
      };
      final Map<String, Map<String, int?>> now = _sceneWrites(scenes, ids);
      final Map<String, Map<String, int?>> back = <String, Map<String, int?>>{
        for (final String id in now.keys) id: scenes[id]!.groups,
      };
      failure = await _writeScenes(source, now);
      undo = () => _writeScenes(source, back);
    }
    if (!mounted) return;
    if (failure != null) {
      ref.read(authRecoveryProvider.notifier).report(failure);
      setState(() => _saving = false);
      showStashToast(
        context,
        message: isConnectivityFailure(failure)
            ? l.editSaveOffline
            : l.editSaveFailed(EditStrings.failureReason(l, failure)),
      );
      return;
    }
    _reportSaved(c);
    Navigator.of(context).pop();
    if (!toast.mounted) return;
    showStashToast(
      toast,
      message: l.groupOrderSaved,
      actionLabel: l.sceneUndo,
      onAction: () => unawaited(() async {
        final Failure? f = await undo();
        if (f == null) _reportSaved(c);
        if (!toast.mounted) return;
        showStashToast(
          toast,
          message: f == null ? l.groupOrderRestored : l.editUndoFailed,
        );
      }()),
    );
  }

  void _reportSaved(ProviderContainer c) => c
      .read(editEventsProvider.notifier)
      .report(EditEventType.updated, EditEntity.group, widget.groupId);

  /// Scenes whose number in this group changes, with their full group
  /// lists numbered 1..N in [ids] order.
  Map<String, Map<String, int?>> _sceneWrites(
    Map<String, GroupSceneRecord> scenes,
    List<String> ids,
  ) => <String, Map<String, int?>>{
    for (int i = 0; i < ids.length; i++)
      if (scenes[ids[i]]!.sceneIndex != i + 1)
        ids[i]: <String, int?>{
          ...scenes[ids[i]]!.groups,
          widget.groupId: i + 1,
        },
  };

  static Future<Failure?> _writeScenes(
    ContentEditSource source,
    Map<String, Map<String, int?>> writes,
  ) async {
    final List<MapEntry<String, Map<String, int?>>> all = writes.entries
        .toList();
    for (int at = 0; at < all.length; at += groupOrderChunk) {
      final Result<List<String>> r = await source.setSceneGroups(
        Map<String, Map<String, int?>>.fromEntries(
          all.sublist(at, math.min(all.length, at + groupOrderChunk)),
        ),
      );
      if (r case Err<List<String>>(:final Failure failure)) return failure;
    }
    return null;
  }

  Future<Failure?> _writeSubGroups(
    ContentEditSource source,
    List<String> ids,
  ) async {
    if (ids.length < 2) return null;
    // The server keeps the given order when inserting before a sub-group
    // (inserting after reverses it; checked against v0.31.1), so every
    // sub-group but the last goes before the last.
    final Result<bool> r = await source.reorderSubGroups(
      widget.groupId,
      subGroupIds: ids.sublist(0, ids.length - 1),
      insertAtId: ids.last,
      after: false,
    );
    return r.failureOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String title = widget.subGroups
        ? l.groupReorderSubGroups
        : l.groupReorderScenes;
    return PopScope<Object?>(
      canPop: !_saving,
      child: Scaffold(
        key: const ValueKey<String>('group-order'),
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey<String>('group-order-close'),
            tooltip: l.editClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: StashTokens.space2,
              ),
              child: Center(
                child: StashButton(
                  key: const ValueKey<String>('group-order-save'),
                  label: l.editSave,
                  size: StashButtonSize.small,
                  variant: StashButtonVariant.filled,
                  loading: _saving,
                  loadingSemanticLabel: l.editSaving,
                  onPressed: _changed && !_saving ? _save : null,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          // D182 Q2 A: the states crossfade (each carries its own key).
          child: StashStateSwap(child: _body(l)),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l) {
    final Result<GroupOrderRecord?>? r = _loaded;
    if (r == null) {
      return const Center(
        key: ValueKey<String>('group-order-loading'),
        child: StashSpinner(),
      );
    }
    if (r case Err<GroupOrderRecord?>(:final Failure failure)) {
      return StateBlock(
        key: const ValueKey<String>('group-order-error'),
        kind: isConnectivityFailure(failure)
            ? StateBlockKind.offline
            : StateBlockKind.error,
        title: l.editLoadFailed,
        message: l.editLoadFailedBody,
        actionLabel: l.browseRetry,
        onAction: () => unawaited(_load()),
      );
    }
    if (r.valueOrNull == null) {
      return StateBlock(
        key: const ValueKey<String>('group-order-gone'),
        kind: StateBlockKind.empty,
        title: l.editNotFound,
        message: l.editNotFoundBody,
      );
    }
    if (_order.length < 2) {
      return StateBlock(
        key: const ValueKey<String>('group-order-empty'),
        kind: StateBlockKind.empty,
        icon: Icons.low_priority_rounded,
        title: l.groupOrderNothing,
      );
    }
    if (_order.length > groupOrderMaxScenes) {
      return StateBlock(
        key: const ValueKey<String>('group-order-too-many'),
        kind: StateBlockKind.empty,
        title: l.groupOrderTooMany('$groupOrderMaxScenes'),
      );
    }
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ReorderableListView.builder(
                key: const ValueKey<String>('group-order-list'),
                buildDefaultDragHandles: false,
                padding: const EdgeInsets.symmetric(
                  vertical: StashTokens.space2,
                ),
                itemCount: _order.length,
                onReorderItem: (int from, int to) {
                  if (!_saving) _move(from, to);
                },
                itemBuilder: (BuildContext c, int i) => _tile(l, i),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(AppLocalizations l, int i) {
    final _Row r = _order[i];
    final StashPalette p = StashPalette.of(context);
    final String? detail = r.detail;
    return Material(
      key: ValueKey<String>('group-order-row-${r.id}'),
      color: Colors.transparent,
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: i,
          enabled: !_saving,
          child: Semantics(
            label: l.groupOrderDrag,
            child: Padding(
              padding: const EdgeInsets.all(StashTokens.space2),
              child: Icon(Icons.drag_handle_rounded, color: p.textMuted),
            ),
          ),
        ),
        title: Text(
          '${i + 1}. ${r.title}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: detail == null || detail.trim().isEmpty
            ? null
            : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            StashIconButton(
              key: ValueKey<String>('group-order-up-${r.id}'),
              icon: Icons.arrow_upward_rounded,
              semanticLabel: l.groupOrderMoveUp(r.title),
              small: true,
              onPressed: i == 0 || _saving ? null : () => _move(i, i - 1),
            ),
            StashIconButton(
              key: ValueKey<String>('group-order-down-${r.id}'),
              icon: Icons.arrow_downward_rounded,
              semanticLabel: l.groupOrderMoveDown(r.title),
              small: true,
              onPressed: i == _order.length - 1 || _saving
                  ? null
                  : () => _move(i, i + 1),
            ),
          ],
        ),
      ),
    );
  }
}
