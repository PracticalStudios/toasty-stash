/// The shared tag picker (D93 2 A / 2b B / 3 B / 4 A / 6 C): the editor's
/// tag field, the card "⋮" Add tag row and the Browse selection bar all
/// open it. Full page on a phone, side panel on a tablet ([showBrowseSheet]
/// with [tall]); search as you type (250 ms pause, 40 names at a time, more
/// as the list is scrolled, by name and alias); the item's current tags as
/// chips with ✕; a "Recent" section (tags this device added lately, stored
/// per server) and a "Most used" section (the server's own scene-count sort,
/// one page) on top; no parent path; ticks several and Done saves once.
///
/// Creating a missing tag asks first with the name editable (3 B) and then
/// creates it on the server through the existing `EditCreateTag` operation
/// (`EditSource.create`), ticked.
///
/// The bulk form ([showBulkTagPicker], 6 C) shows a tri-state box per tag:
/// ✓ all selected items have it, – some do, ☐ none; a tap cycles add →
/// remove → leave. "–" and "will be removed" use the theme's removal
/// colour ([StashPalette.dangerInk] / [StashPalette.danger]).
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
import '../data/content_edit_source.dart';
import '../data/edit_source.dart';
import '../data/recent_tags.dart';
import '../state/bulk_runner.dart';
import '../state/edit_events.dart';
import '../state/editor_controller.dart' show EditUndo;
import 'bulk_edit.dart' show BulkEditResult;
import 'picker_create.dart';
import 'picker_layout.dart';
import 'picker_paging.dart';
import 'toast_anchor.dart';

part 'tag_picker_parts.dart';

/// Opens the shared tag picker over the current tags of one item. Done
/// returns the full new list (null when closed without Done). With [save]
/// the picker keeps its spinner while the write runs and stays open when
/// it fails, so a failed save never looks like a success (D93 5 A).
Future<List<EditPick>?> showTagPicker(
  BuildContext context, {
  required List<EditPick> selected,
  String? title,
  bool allowCreate = true,
  Future<bool> Function(List<EditPick> chosen)? save,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<List<EditPick>>(
    context,
    title: title ?? l.tagPickerAddTitle,
    tall: true,
    body: (BuildContext _) => _TagPickerBody(
      selected: selected,
      allowCreate: allowCreate,
      save: save,
    ),
  );
}

/// What a bulk picker chose: tags to add to every selected item and tags
/// to remove from every selected item.
class TagBulkChange {
  const TagBulkChange({
    this.added = const <EditPick>[],
    this.removed = const <EditPick>[],
  });

  final List<EditPick> added;
  final List<EditPick> removed;

  bool get isEmpty => added.isEmpty && removed.isEmpty;
}

/// Opens the tag picker in tri-state mode (D93 6 C) over a selection.
/// [heldTags] is what the app already knows about the selected items (item
/// id → tag ids): the ✓ / – / ☐ states are counted over those items only.
Future<TagBulkChange?> showBulkTagPicker(
  BuildContext context, {
  required String title,
  required Map<String, Set<String>> heldTags,
}) => showBrowseSheet<TagBulkChange>(
  context,
  title: title,
  tall: true,
  body: (BuildContext _) => _TagPickerBody.bulk(heldTags: heldTags),
);

/// One item's tag edit from a card menu (D93 1 A / 4 A / 5 A): reads the
/// item's current tags, opens the picker, writes the new list in one
/// update, records the added tags as recent and shows the top toast with
/// Undo (which writes the old list back).
Future<void> editItemTags(
  BuildContext context, {
  required EditEntity kind,
  required String id,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final EditSource? source = container.read(editSourceProvider);
  if (source == null || id.isEmpty) return;
  // Taken now, before any await: it outlives the page (see below).
  final BuildContext? lasting = lastingToastContext(context);
  final PickerCreations creations = container.read(
    pickerCreationsProvider.notifier,
  );
  final Object form = creations.beginForm();
  final Result<EditSnapshot?> r = await source.load(kind, id);
  if (!context.mounted) {
    creations.endForm(form);
    return;
  }
  final EditSnapshot? snap = r.valueOrNull;
  if (snap == null) {
    showStashToast(
      context,
      message: r.isOk ? l.editNotFound : l.editLoadFailed,
    );
    creations.endForm(form);
    return;
  }
  final List<EditPick> before = EditPick.fromStored(snap.values['tag_ids']);
  bool changed = false;
  final List<EditPick>? after = await showTagPicker(
    context,
    title: l.tagPickerAddTitle,
    selected: before,
    save: (List<EditPick> chosen) async {
      if (_sameIds(before, chosen)) return true; // Nothing to write.
      final Result<EditSnapshot> w = await source.update(
        kind,
        id,
        <String, Object?>{
          'tag_ids': <Object?>[for (final EditPick p in chosen) p.id],
        },
      );
      switch (w) {
        case Ok<EditSnapshot>():
          changed = true;
          container
              .read(editEventsProvider.notifier)
              .report(EditEventType.updated, kind, id);
          return true;
        case Err<EditSnapshot>(:final Failure failure):
          if (context.mounted) {
            showStashToast(
              context,
              message: isConnectivityFailure(failure)
                  ? l.editSaveOffline
                  : l.tagPickerSaveFailed,
            );
          }
          return false;
      }
    },
  );
  if (after == null || !changed) {
    creations.endForm(form);
    return;
  }
  final List<EditPick> added = <EditPick>[
    for (final EditPick p in after)
      if (!before.any((EditPick b) => b.id == p.id)) p,
  ];
  final List<EditPick> removed = <EditPick>[
    for (final EditPick b in before)
      if (!after.any((EditPick p) => p.id == b.id)) b,
  ];
  unawaited(
    container.read(recentTagStoreProvider).record(source.serverId, added),
  );
  // The tags this save created from the picker; its undo deletes them
  // (D101 5 B). Records of this save are consumed by it.
  final List<PickerCreation> createdPicks = <PickerCreation>[
    for (final PickerCreation c in container.read(pickerCreationsProvider))
      if (pickerCreationOf(c, source.serverId, form) &&
          c.kind == EditEntity.tag &&
          added.any((EditPick p) => p.id == c.pick.id))
        c,
  ];
  creations.consume(source.serverId, form);
  creations.endForm(form);
  final EditUndo undo = EditUndo(
    source: source,
    events: container.read(editEventsProvider.notifier),
    kind: kind,
    id: id,
    input: <String, Object?>{
      'tag_ids': <Object?>[for (final EditPick b in before) b.id],
    },
    created: createdPicks,
  );
  // The page may have reloaded under the picker (its chip is gone): the
  // toast then rides the navigator's own overlay.
  final BuildContext? toast = lasting ?? (context.mounted ? context : null);
  if (toast == null || !toast.mounted) return;
  showStashToast(
    toast,
    message: _tagChangeMessage(l, added, removed),
    actionLabel: l.sceneUndo,
    onAction: () => unawaited(runUndoToast(toast, l, undo)),
  );
}

/// Runs the tri-state change as bulk updates (D93 6 C): one request per
/// mode (add, then remove), up to [bulkUndoLimit] items read first for the
/// undo, exactly like the bulk editor. Null when there is nothing to do.
Future<BulkEditResult?> runBulkTagChange(
  ContentEditSource? source, {
  required EditEntity kind,
  required List<String> ids,
  required TagBulkChange change,
  List<PickerCreation> records = const <PickerCreation>[],
  String serverId = '',
  Object? form,
  EditEvents? events,
}) async {
  if (source == null || ids.isEmpty || change.isEmpty) return null;
  final bool canUndo = ids.length <= bulkUndoLimit;
  List<EditSnapshot>? before;
  if (canUndo) {
    final Result<List<EditSnapshot>> r = await source.loadMany(kind, ids);
    before = r.valueOrNull;
    if (before != null && before.isEmpty) before = null;
  }
  final List<String> done = <String>[];
  final List<BulkFailure> failures = <BulkFailure>[];
  Map<String, Object?>? input;
  final List<(List<EditPick>, BulkListMode)> writes =
      <(List<EditPick>, BulkListMode)>[
        (change.added, BulkListMode.add),
        (change.removed, BulkListMode.remove),
      ];
  for (final (List<EditPick> picks, BulkListMode mode) in writes) {
    if (picks.isEmpty) continue;
    final Map<String, Object?> part = <String, Object?>{
      'tag_ids': <String, Object?>{
        'ids': <String>[for (final EditPick p in picks) p.id],
        'mode': mode.wire,
      },
    };
    final BulkOutcome o = await runBulkUpdate(source, kind, ids, part);
    done.addAll(o.done);
    failures.addAll(o.failures);
    input ??= part;
    if (o.stoppedOffline) break;
  }
  final List<String> uniqueDone = <String>[
    for (final String id in ids)
      if (done.contains(id)) id,
  ];
  final BulkUndo? undo = before == null || input == null
      ? null
      : BulkUndo.of(
          source: source,
          kind: kind,
          before: before,
          keys: const <String>['tag_ids'],
          done: uniqueDone,
          input: input,
          records: records,
          serverId: serverId,
          form: form,
          events: events,
        );
  return BulkEditResult(
    BulkOutcome(requested: ids.length, done: uniqueDone, failures: failures),
    undo: undo,
    undoRead: !canUndo || undo != null,
  );
}

bool _sameIds(List<EditPick> a, List<EditPick> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i].id != b[i].id) return false;
  }
  return true;
}

String _tagChangeMessage(
  AppLocalizations l,
  List<EditPick> added,
  List<EditPick> removed,
) {
  if (added.isNotEmpty && removed.isEmpty) {
    return l.tagPickerAdded(_tagNames(added));
  }
  if (removed.isNotEmpty && added.isEmpty) {
    return l.tagPickerRemoved(_tagNames(removed));
  }
  return l.tagPickerUpdated;
}

String _tagNames(List<EditPick> picks) {
  final List<String> names = <String>[for (final EditPick p in picks) p.name];
  if (names.length <= 1) return names.isEmpty ? '' : names.first;
  if (names.length == 2) return '${names[0]} and ${names[1]}';
  return names.join(', ');
}

enum _PickMode { select, tri }

/// What a row's box shows in tri mode.
enum _TagBox { check, dash, remove, empty }

enum _TagIntent { leave, add, remove }

enum _TagHold { all, some, none }

class _TagPickerBody extends ConsumerStatefulWidget {
  const _TagPickerBody({
    required this.selected,
    required this.allowCreate,
    required this.save,
  }) : mode = _PickMode.select,
       heldTags = const <String, Set<String>>{};

  const _TagPickerBody.bulk({required this.heldTags})
    : mode = _PickMode.tri,
      selected = const <EditPick>[],
      allowCreate = true,
      save = null;

  final _PickMode mode;
  final List<EditPick> selected;
  final bool allowCreate;
  final Future<bool> Function(List<EditPick> chosen)? save;
  final Map<String, Set<String>> heldTags;

  @override
  ConsumerState<_TagPickerBody> createState() => _TagPickerBodyState();
}

class _TagPickerBodyState extends ConsumerState<_TagPickerBody> {
  static const int _shownTop = 5;

  final TextEditingController _q = TextEditingController();
  Timer? _debounce;
  late final PickerPaging _paging = PickerPaging(
    reader: (String q, int page) async =>
        const Ok<PickPage>(PickPage(<EditPick>[], hasMore: false)),
    changed: () => setState(() {}),
    alive: () => mounted,
  );
  Result<List<EditPick>>? get _results => _paging.results;
  List<EditPick> _recent = const <EditPick>[];
  late final List<EditPick> _chosen = <EditPick>[...widget.selected];
  final Map<String, _TagIntent> _intent = <String, _TagIntent>{};
  final Map<String, EditPick> _known = <String, EditPick>{};
  bool _creating = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    dropSettingsFailureOnOpen(
      ProviderScope.containerOf(context, listen: false),
    );
    for (final EditPick p in widget.selected) {
      _known[p.id] = p;
    }
    unawaited(_search(''));
    unawaited(_loadRecent());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final EditSource? src = ref.read(editSourceProvider);
    if (src == null) return;
    _paging.reader = pickPageReader(src, EditEntity.tag);
    await _paging.search(q);
  }

  Future<void> _loadRecent() async {
    final EditSource? src = ref.read(editSourceProvider);
    if (src == null) return;
    final List<EditPick> recent = await ref
        .read(recentTagStoreProvider)
        .read(src.serverId);
    if (!mounted || recent.isEmpty) return;
    for (final EditPick p in recent) {
      _known[p.id] = p;
    }
    setState(() => _recent = recent);
  }

  bool get _tri => widget.mode == _PickMode.tri;

  void _toggle(EditPick item) {
    for (final EditPick p in <EditPick>[item]) {
      _known[p.id] = p;
    }
    setState(() {
      final int i = _chosen.indexWhere((EditPick p) => p.id == item.id);
      if (i >= 0) {
        _chosen.removeAt(i);
      } else {
        _chosen.add(item);
      }
    });
  }

  _TagHold _actual(String id) {
    final int known = widget.heldTags.length;
    if (known == 0) return _TagHold.none;
    int withTag = 0;
    for (final Set<String> tags in widget.heldTags.values) {
      if (tags.contains(id)) withTag++;
    }
    if (withTag == 0) return _TagHold.none;
    return withTag == known ? _TagHold.all : _TagHold.some;
  }

  /// A tap cycles add → remove → leave (D93 6 C). The first tap from
  /// "leave" adds unless every known item already has the tag, in which
  /// case it removes.
  void _cycle(EditPick item) {
    _known[item.id] = item;
    setState(() {
      final _TagIntent now = _intent[item.id] ?? _TagIntent.leave;
      final _TagIntent next = switch (now) {
        _TagIntent.leave =>
          _actual(item.id) == _TagHold.all ? _TagIntent.remove : _TagIntent.add,
        _TagIntent.add => _TagIntent.remove,
        _TagIntent.remove => _TagIntent.leave,
      };
      if (next == _TagIntent.leave) {
        _intent.remove(item.id);
      } else {
        _intent[item.id] = next;
      }
    });
  }

  _TagBox _box(EditPick item) {
    if (!_tri) {
      final bool on = _chosen.any((EditPick p) => p.id == item.id);
      return on ? _TagBox.check : _TagBox.empty;
    }
    return switch (_intent[item.id]) {
      _TagIntent.add => _TagBox.check,
      _TagIntent.remove => _TagBox.remove,
      _ => switch (_actual(item.id)) {
        _TagHold.all => _TagBox.check,
        _TagHold.some => _TagBox.dash,
        _TagHold.none => _TagBox.empty,
      },
    };
  }

  bool _canCreate(String q, List<EditPick> found) {
    if (q.isEmpty || !widget.allowCreate) return false;
    final EditServerSettings? s = ref.watch(editServerSettingsProvider).value;
    if (s != null && s.createDisabled.contains(EditEntity.tag)) return false;
    final String lower = q.toLowerCase();
    return !found.any((EditPick p) => p.name.toLowerCase() == lower);
  }

  /// Ticks an item — the created tag, or the "Use it" pick of the create
  /// confirm. In tri mode it is marked to add.
  void _use(EditPick item) {
    _known[item.id] = item;
    setState(() {
      if (_tri) {
        _intent[item.id] = _TagIntent.add;
      } else if (!_chosen.any((EditPick p) => p.id == item.id)) {
        _chosen.add(item);
      }
    });
  }

  Future<void> _create(String q, List<EditPick> found) async {
    final EditSource? src = ref.read(editSourceProvider);
    if (src == null || _creating) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final PickerCreateChoice? choice = await showPickerCreateConfirm(
      context,
      kind: EditEntity.tag,
      initial: q,
      loaded: found,
      keyPrefix: 'tag-picker-create',
    );
    if (choice == null || !mounted) return;
    if (choice case PickerCreateUse(:final EditPick pick)) {
      _use(pick);
      return;
    }
    final PickerCreateNew creation = choice as PickerCreateNew;
    setState(() => _creating = true);
    final Result<EditSnapshot> r = await src.create(
      EditEntity.tag,
      <String, Object?>{'name': creation.name},
    );
    if (!mounted) return;
    setState(() => _creating = false);
    switch (r) {
      case Ok<EditSnapshot>(:final EditSnapshot value):
        final EditPick pick = EditPick(value.id, value.name);
        ref.read(pickerCreationsProvider.notifier).record(EditEntity.tag, pick);
        ref
            .read(editEventsProvider.notifier)
            .report(EditEventType.created, EditEntity.tag, value.id);
        _use(pick);
        setState(() => _q.clear());
        unawaited(_search(''));
      case Err<EditSnapshot>(:final Failure failure):
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.editSaveOffline
              : l.editPickerCreateFailed(creation.name),
        );
    }
  }

  Future<void> _done() async {
    if (_tri) {
      final List<EditPick> added = <EditPick>[];
      final List<EditPick> removed = <EditPick>[];
      for (final MapEntry<String, _TagIntent> e in _intent.entries) {
        final EditPick p = _known[e.key] ?? EditPick(e.key, e.key);
        (e.value == _TagIntent.add ? added : removed).add(p);
      }
      Navigator.of(context).pop(TagBulkChange(added: added, removed: removed));
      return;
    }
    final Future<bool> Function(List<EditPick>)? save = widget.save;
    if (save == null) {
      Navigator.of(context).pop(List<EditPick>.of(_chosen));
      return;
    }
    setState(() => _saving = true);
    final bool ok = await save(List<EditPick>.of(_chosen));
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop(List<EditPick>.of(_chosen));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Result<List<EditPick>>? r = _results;
    final String q = _q.text.trim();
    final List<EditPick> found = <EditPick>[
      if (r case Ok<List<EditPick>>(:final List<EditPick> value)) ...value,
    ];
    final List<EditPick> top =
        ref.watch(tagMostUsedProvider).value ?? const <EditPick>[];
    return PickerLayout(
      header: <Widget>[
        if (!_tri && _chosen.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: Wrap(
              spacing: StashTokens.space2,
              runSpacing: StashTokens.space2,
              children: <Widget>[
                for (final EditPick s in _chosen)
                  StashChip(
                    key: ValueKey<String>('edit-picked-${s.id}'),
                    label: s.name,
                    small: true,
                    onRemove: () => _toggle(s),
                    removeSemanticLabel: l.editRemove(s.name),
                  ),
              ],
            ),
          ),
        if (_tri)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space2,
            ),
            child: Text(
              l.tagPickerTriLegend,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: StashPalette.of(context).textMuted,
              ),
            ),
          ),
      ],
      search: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4,
          vertical: StashTokens.space2,
        ),
        child: TextField(
          key: const ValueKey<String>('edit-picker-search'),
          controller: _q,
          autofocus: false,
          decoration: InputDecoration(
            hintText: l.editPickerSearch,
            prefixIcon: const Icon(Icons.search_rounded),
          ),
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(200),
          ],
          onChanged: (String v) {
            setState(() {});
            _debounce?.cancel();
            _debounce = Timer(
              const Duration(milliseconds: 250),
              () => _search(v),
            );
          },
        ),
      ),
      middle: <Widget>[
        if (r != null && _canCreate(q, found))
          BrowseOptionRow(
            key: const ValueKey<String>('edit-picker-create'),
            label: l.editPickerCreate(q),
            icon: Icons.add_circle_outline_rounded,
            selected: false,
            trailing: _creating ? const StashSpinner(size: 20) : null,
            onTap: _creating ? null : () => unawaited(_create(q, found)),
          ),
      ],
      // D182 Q2 A: loading, error, no results and the list crossfade.
      results: (bool inline) => StashStateSwap(
        phase: switch (r) {
          null => 'loading',
          Err<List<EditPick>>() => 'error',
          Ok<List<EditPick>>() when found.isEmpty && !_paging.hasMore =>
            'empty',
          Ok<List<EditPick>>() => 'content',
        },
        child: switch (r) {
          null => const Padding(
            padding: EdgeInsets.all(StashTokens.space4),
            child: Center(child: StashSpinner()),
          ),
          Err<List<EditPick>>() => StateBlock(
            key: const ValueKey<String>('edit-picker-error'),
            kind: StateBlockKind.error,
            title: l.editPickerFailed,
            compact: true,
            actionLabel: l.browseRetry,
            onAction: () => _search(_q.text),
          ),
          Ok<List<EditPick>>() when found.isEmpty && !_paging.hasMore =>
            Padding(
              padding: const EdgeInsets.all(StashTokens.space4),
              child: Text(
                l.editPickerNoResults,
                key: const ValueKey<String>('edit-picker-empty'),
                style: TextStyle(color: p.textMuted),
              ),
            ),
          Ok<List<EditPick>>() =>
            inline
                ? Column(
                    children: <Widget>[
                      ..._rows(l, q, found, top),
                      if (_paging.hasFooter)
                        PickerMoreRow(paging: _paging, inline: true),
                    ],
                  )
                : _rowList(_rows(l, q, found, top)),
        },
      ),
      footer: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space3),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    _tri
                        ? (_intent.isEmpty
                              ? l.tagPickerNoChanges
                              : l.tagPickerChanges(_intent.length))
                        : l.editPickerSelected(_chosen.length),
                    key: const ValueKey<String>('edit-picker-count'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                StashButton(
                  key: const ValueKey<String>('edit-picker-done'),
                  label: l.editPickerDone,
                  loading: _saving,
                  loadingSemanticLabel: l.editSaving,
                  onPressed: _saving || (_tri && _intent.isEmpty)
                      ? null
                      : () => unawaited(_done()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowList(List<Widget> rows) {
    final bool footer = _paging.hasFooter;
    return NotificationListener<ScrollStartNotification>(
      onNotification: (ScrollStartNotification n) {
        if (n.depth == 0) _paging.scrollStarted();
        return false;
      },
      child: ListView.builder(
        itemCount: rows.length + (footer ? 1 : 0),
        itemBuilder: (BuildContext c, int i) => i < rows.length
            ? rows[i]
            : PickerMoreRow(paging: _paging, inline: false),
      ),
    );
  }

  List<Widget> _rows(
    AppLocalizations l,
    String q,
    List<EditPick> found,
    List<EditPick> top,
  ) {
    if (q.isNotEmpty) {
      return <Widget>[for (final EditPick p in found) _row(l, p)];
    }
    final List<Widget> out = <Widget>[];
    final Set<String> shown = <String>{};
    if (!_tri && _recent.isNotEmpty) {
      out.add(BrowseSectionLabel(l.tagPickerRecent));
      for (final EditPick p in _recent.take(_shownTop)) {
        shown.add(p.id);
        out.add(_row(l, p));
      }
    }
    final List<EditPick> more = <EditPick>[
      for (final EditPick p in top)
        if (!shown.contains(p.id)) p,
    ];
    if (more.isNotEmpty) {
      out.add(BrowseSectionLabel(l.tagPickerMostUsed));
      for (final EditPick p in more) {
        shown.add(p.id);
        out.add(_row(l, p));
      }
    }
    final List<EditPick> rest = <EditPick>[
      for (final EditPick p in found)
        if (!shown.contains(p.id)) p,
    ];
    if (rest.isNotEmpty) {
      if (out.isNotEmpty) out.add(BrowseSectionLabel(l.tagPickerAllTags));
      out.addAll(<Widget>[for (final EditPick p in rest) _row(l, p)]);
    }
    return out;
  }

  Widget _row(AppLocalizations l, EditPick item) {
    final bool removing = _tri && _intent[item.id] == _TagIntent.remove;
    return _TagPickerRow(
      key: ValueKey<String>('edit-pick-${item.id}'),
      label: item.name,
      box: _box(item),
      removalInk: removing,
      onTap: () => _tri ? _cycle(item) : _toggle(item),
    );
  }
}
