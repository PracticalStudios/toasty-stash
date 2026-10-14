import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../edit/data/content_edit_source.dart';
import '../../edit/data/edit_source.dart';
import '../../edit/data/recent_tags.dart';
import '../../edit/domain/bulk_fields.dart' show bulkEditable, bulkKeysByKind;
import '../../edit/state/bulk_runner.dart' show BulkOutcome;
import '../../edit/state/edit_events.dart';
import '../../edit/ui/bulk_edit.dart';
import '../../edit/ui/edit_strings.dart';
import '../../edit/ui/merge_screen.dart' show MergeOutcome, mergeItems;
import '../../edit/ui/tag_picker.dart'
    show TagBulkChange, runBulkTagChange, showBulkTagPicker;
import '../model/browse_item.dart';
import '../state/browse_controller.dart';
import '../state/browse_selection.dart';
import 'browse_selection_more.dart';
import 'browse_toolbar.dart';

/// The Browse header while selecting (C10, prototype `.selbar`): leave
/// selection, the count, the selection options (all loaded, all matching
/// the filter, invert, none), Edit (bulk edit, C11), "⋮" (merge, export,
/// C13; stash-box tagger, D8 / D17) and Delete (bulk delete, C12). Same height as [BrowseHeaderBar], so the results do not
/// move when selection starts.
class BrowseSelectionBar extends ConsumerWidget {
  const BrowseSelectionBar({super.key, required this.list});

  final BrowseListId list;

  static const Key rowKey = ValueKey<String>('browse-selection-bar');

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final BrowseSelection s = ref.read(browseSelectionProvider(list));
    if (s.count == 0) return;
    final BulkEditResult? r = await openBulkEditor(
      context,
      kind: editKindOf(list.kind),
      ids: s.ids.toList(),
    );
    if (r == null || r.outcome.done.isEmpty) return;
    ref.read(browseListProvider(list).notifier).refresh();
    if (r.outcome.allDone) {
      ref.read(browseSelectionProvider(list).notifier).exit();
    }
  }

  /// The selection bar's Tag action (D93 6 C): opens the shared picker in
  /// tri-state mode over the chosen items — the states are counted over
  /// the loaded cards, so items selected from a filter but not read carry
  /// no known tags — then runs one bulk add and/or one bulk remove, with
  /// the bulk editor's toast / Undo (up to [bulkUndoLimit] items).
  Future<void> _tag(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseSelection s = ref.read(browseSelectionProvider(list));
    if (s.count == 0) return;
    final EditEntity kind = editKindOf(list.kind);
    final List<String> ids = s.ids.toList();
    final List<BrowseItem> loaded = ref.read(browseListProvider(list)).items;
    final Map<String, Set<String>> held = <String, Set<String>>{
      for (final BrowseItem i in loaded)
        if (s.contains(i.id)) i.id: <String>{for (final t in i.tags) t.id},
    };
    final PickerCreations creations = ref.read(
      pickerCreationsProvider.notifier,
    );
    final Object form = creations.beginForm();
    final TagBulkChange? change = await showBulkTagPicker(
      context,
      title: l.tagPickerBulkTitle(EditStrings.count(l, kind, ids.length)),
      heldTags: held,
    );
    if (change == null || change.isEmpty || !context.mounted) {
      creations.endForm(form);
      return;
    }
    final EditSource? single = ref.read(editSourceProvider);
    final BulkEditResult? r = await runBulkTagChange(
      ref.read(contentEditSourceProvider),
      kind: kind,
      ids: ids,
      change: change,
      records: ref.read(pickerCreationsProvider),
      serverId: single?.serverId ?? '',
      form: form,
      events: ref.read(editEventsProvider.notifier),
    );
    // The save consumed this form's picker creations (its undo deletes
    // them); closing the form drops any it did not take.
    creations.consume(single?.serverId ?? '', form);
    creations.endForm(form);
    if (r == null || !context.mounted) return;
    if (r.outcome.done.isNotEmpty) {
      if (change.added.isNotEmpty && single != null) {
        unawaited(
          ref
              .read(recentTagStoreProvider)
              .record(single.serverId, change.added),
        );
      }
      ref.read(browseListProvider(list).notifier).refresh();
      if (r.outcome.allDone) {
        ref.read(browseSelectionProvider(list).notifier).exit();
      }
    }
    showBulkEditToast(context, kind: kind, result: r);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final BrowseSelection s = ref.read(browseSelectionProvider(list));
    if (s.count == 0) return;
    final BulkOutcome? o = await confirmBulkDelete(
      context,
      kind: editKindOf(list.kind),
      ids: s.ids.toList(),
    );
    if (o == null || o.done.isEmpty) return;
    final BrowseSelectionController sel = ref.read(
      browseSelectionProvider(list).notifier,
    );
    if (o.allDone) {
      sel.exit();
    } else {
      sel.removeIds(o.done);
    }
    ref.read(browseListProvider(list).notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final BrowseSelection s = ref.watch(browseSelectionProvider(list));
    final BrowseListState ls = ref.watch(browseListProvider(list));
    final BrowseSelectionController sel = ref.read(
      browseSelectionProvider(list).notifier,
    );
    final bool editable = bulkEditable(editKindOf(list.kind));
    final bool taggable =
        (bulkKeysByKind[editKindOf(list.kind)] ?? const <String>[])
            .contains('tag_ids');
    final bool any = s.count > 0;

    ref.listen<BrowseSelection>(browseSelectionProvider(list), (
      BrowseSelection? prev,
      BrowseSelection next,
    ) {
      final BrowseSelectAllIssue? issue = next.issue;
      if (issue == null || issue == prev?.issue) return;
      showStashToast(
        context,
        message: switch (issue) {
          BrowseSelectAllIssue.tooMany => l.browseSelectTooMany(
            EditStrings.number(l, next.matchCount ?? 0),
            EditStrings.number(l, browseSelectAllMax),
          ),
          BrowseSelectAllIssue.failed => l.browseSelectFailed,
        },
      );
      sel.clearIssue();
    });

    final List<BrowseItem> loaded = ls.pages?.residentItems ?? <BrowseItem>[];
    final int? total = ls.count;
    return Material(
      key: rowKey,
      color: p.raised,
      shape: Border(bottom: BorderSide(color: p.outlineVariant)),
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget + 4,
          ),
          child: Padding(
            padding: BrowseHeaderBar.rowPadding,
            child: Row(
              children: <Widget>[
                StashIconButton(
                  key: const ValueKey<String>('browse-selection-close'),
                  icon: Icons.close_rounded,
                  semanticLabel: l.browseSelectionClose,
                  onPressed: sel.exit,
                ),
                const SizedBox(width: StashTokens.space2),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l.browseSelectionCount(
                        s.count,
                        EditStrings.number(l, s.count),
                      ),
                      key: const ValueKey<String>('browse-selection-count'),
                      style: t.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (s.loadingAll)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: StashTokens.space2,
                    ),
                    child: Semantics(
                      label: l.browseSelectingAll,
                      child: const StashSpinner(),
                    ),
                  ),
                PopupMenuButton<String>(
                  key: const ValueKey<String>('browse-selection-menu'),
                  tooltip: l.browseSelectionMore,
                  iconSize: StashTokens.iconSm,
                  icon: const Icon(Icons.checklist_rounded),
                  onSelected: (String v) {
                    switch (v) {
                      case 'loaded':
                        sel.selectLoaded(loaded);
                      case 'matching':
                        unawaited(sel.selectAllMatching());
                      case 'invert':
                        sel.invertLoaded(loaded);
                      case 'none':
                        sel.clear();
                    }
                  },
                  itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('browse-select-loaded'),
                      value: 'loaded',
                      enabled: loaded.isNotEmpty,
                      child: ListTile(
                        leading: const Icon(Icons.select_all_rounded),
                        title: Text(
                          l.browseSelectLoaded(
                            EditStrings.number(l, loaded.length),
                          ),
                        ),
                      ),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('browse-select-matching'),
                      value: 'matching',
                      enabled: !s.loadingAll && (total ?? 1) > 0,
                      child: ListTile(
                        leading: const Icon(Icons.library_add_check_outlined),
                        title: Text(
                          total == null
                              ? l.browseSelectMatchingUnknown
                              : l.browseSelectMatching(
                                  total,
                                  EditStrings.number(l, total),
                                ),
                        ),
                      ),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('browse-select-invert'),
                      value: 'invert',
                      enabled: loaded.isNotEmpty,
                      child: ListTile(
                        leading: const Icon(Icons.flip_rounded),
                        title: Text(l.browseSelectInvert),
                      ),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('browse-select-none'),
                      value: 'none',
                      enabled: any,
                      child: ListTile(
                        leading: const Icon(Icons.deselect_rounded),
                        title: Text(l.browseSelectNone),
                      ),
                    ),
                  ],
                ),
                if (taggable)
                  StashIconButton(
                    key: const ValueKey<String>('browse-selection-tag'),
                    icon: Icons.sell_outlined,
                    semanticLabel: l.browseSelectionTag,
                    onPressed: any && !s.loadingAll
                        ? () => unawaited(_tag(context, ref))
                        : null,
                  ),
                if (editable)
                  StashIconButton(
                    key: const ValueKey<String>('browse-selection-edit'),
                    icon: Icons.edit_note_rounded,
                    semanticLabel: l.browseSelectionEdit,
                    onPressed: any && !s.loadingAll
                        ? () => unawaited(_edit(context, ref))
                        : null,
                  ),
                BrowseSelectionMore(list: list, enabled: !s.loadingAll),
                StashIconButton(
                  key: const ValueKey<String>('browse-selection-delete'),
                  icon: Icons.delete_outline_rounded,
                  semanticLabel: l.browseSelectionDelete,
                  variant: StashIconButtonVariant.danger,
                  onPressed: any && !s.loadingAll
                      ? () => unawaited(_delete(context, ref))
                      : null,
                ),
                const SizedBox(width: StashTokens.space1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The selection bar's Merge action: opens the merge page for the chosen
/// items (the first chosen is kept by default), then leaves selection or
/// drops the merged-away items. Deleted items refresh the list through
/// the edit events. (UI flow, so it lives here, not in the selection
/// state: B2-9.)
Future<MergeOutcome?> mergeBrowseSelection(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) async {
  final BrowseSelection s = ref.read(browseSelectionProvider(list));
  if (s.count < 2) return null;
  final MergeOutcome? o = await mergeItems(
    context,
    kind: editKindOf(list.kind),
    ids: s.ids.toList(),
  );
  if (o == null || o.merged.isEmpty) return o;
  ref
      .read(browseSelectionProvider(list).notifier)
      .afterMerge(complete: o.complete, merged: o.merged);
  ref.read(browseListProvider(list).notifier).refresh();
  return o;
}
