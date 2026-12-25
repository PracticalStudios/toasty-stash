/// Home row editor (matrix B2 "row editor incl. reorder"; web UI
/// `FrontPageConfig`): add a built-in row or a saved filter, remove rows,
/// drag to reorder, then Save writes the rows back to the server's UI
/// configuration. A failed save says so in one short line; a saved change can be
/// undone from the toast.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../connection/auth_recovery.dart';
import '../domain/home_rows.dart';
import '../state/home_chip_prefetcher.dart' show holdHomePrefetch;
import '../state/home_controller.dart';
import 'home_strings.dart';

/// Opens the editor over the current rows.
Future<void> showFrontPageEditor(BuildContext context, WidgetRef ref) async {
  final HomeState s = ref.read(homeControllerProvider);
  final List<Map<String, dynamic>> start = editableContent(
    s.content,
    s.savedFilters,
  );
  final ValueNotifier<List<Map<String, dynamic>>> rows =
      ValueNotifier<List<Map<String, dynamic>>>(start);
  final AppLocalizations l = AppLocalizations.of(context);
  try {
    await holdHomePrefetch<void>(
      ref,
      showBrowseSheet<void>(
        context,
        title: l.homeEditorTitle,
        tall: true,
        body: (BuildContext sheet) => _EditorBody(rows: rows),
        footer: (BuildContext sheet) =>
            _EditorFooter(rows: rows, start: start, homeContext: context),
      ),
    );
  } finally {
    rows.dispose();
  }
}

class _EditorBody extends ConsumerWidget {
  const _EditorBody({required this.rows});

  /// The edited rows, shared with the footer.
  final ValueNotifier<List<Map<String, dynamic>>> rows;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final List<SavedFilter> filters = ref
        .read(homeControllerProvider)
        .savedFilters;
    final Map<String, dynamic>? row = await _showAddRowSheet(
      context,
      filters,
      rows.value,
    );
    if (row == null) return;
    rows.value = <Map<String, dynamic>>[...rows.value, row];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final List<SavedFilter> filters = ref.watch(
      homeControllerProvider.select((HomeState s) => s.savedFilters),
    );
    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: rows,
      builder: (BuildContext context, List<Map<String, dynamic>> list, _) =>
          CustomScrollView(
            shrinkWrap: true,
            slivers: <Widget>[
              if (list.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(StashTokens.space4),
                    child: Text(
                      l.homeEditorEmpty,
                      key: const ValueKey<String>('home-editor-empty'),
                      style:
                          (Theme.of(context).textTheme.bodyMedium ??
                                  const TextStyle())
                              .copyWith(color: p.textMuted),
                    ),
                  ),
                ),
              SliverReorderableList(
                itemCount: list.length,
                onReorderItem: (int from, int to) =>
                    rows.value = moveRow(rows.value, from, to),
                itemBuilder: (BuildContext c, int i) => _EditorRow(
                  key: ObjectKey(list[i]),
                  index: i,
                  title: HomeStrings.contentTitle(l, list[i], filters),
                  onRemove: () => rows.value = <Map<String, dynamic>>[
                    for (int j = 0; j < rows.value.length; j++)
                      if (j != i) rows.value[j],
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(StashTokens.space4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StashButton(
                      key: const ValueKey<String>('home-editor-add'),
                      label: l.homeEditorAdd,
                      icon: Icons.add_rounded,
                      onPressed: () => _add(context, ref),
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}

/// One row of the editor: drag handle, title, remove button. Rows can
/// also be moved with the screen reader's move actions
/// (`SliverReorderableList`).
class _EditorRow extends StatelessWidget {
  const _EditorRow({
    super.key,
    required this.index,
    required this.title,
    required this.onRemove,
  });

  final int index;
  final String title;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Material(
      key: ValueKey<String>('home-editor-row-$index'),
      color: p.raised,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Row(
          children: <Widget>[
            ReorderableDragStartListener(
              index: index,
              child: Semantics(
                label: l.homeEditorDrag(title),
                child: SizedBox.square(
                  dimension: StashTokens.minTouchTarget,
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    color: p.textMuted,
                    size: StashTokens.iconSm,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: StashTokens.space2,
                ),
                child: Text(
                  title,
                  key: ValueKey<String>('home-editor-title-$index'),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            StashIconButton(
              key: ValueKey<String>('home-editor-remove-$index'),
              icon: Icons.close_rounded,
              semanticLabel: l.homeEditorRemove(title),
              variant: StashIconButtonVariant.muted,
              onPressed: onRemove,
            ),
            const SizedBox(width: StashTokens.space2),
          ],
        ),
      ),
    );
  }
}

class _EditorFooter extends ConsumerWidget {
  const _EditorFooter({
    required this.rows,
    required this.start,
    required this.homeContext,
  });

  final ValueNotifier<List<Map<String, dynamic>>> rows;
  final List<Map<String, dynamic>> start;

  /// The Home screen's context: the toast and Undo outlive the sheet.
  final BuildContext homeContext;

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final NavigatorState nav = Navigator.of(context);
    if (sameContent(rows.value, start)) {
      nav.pop();
      return;
    }
    await saveHomeRows(homeContext, ref, rows.value, onSaved: nav.pop);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool saving = ref.watch(
      homeControllerProvider.select((HomeState s) => s.saving),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        StashButton(
          key: const ValueKey<String>('home-editor-cancel'),
          label: l.homeEditorCancel,
          variant: StashButtonVariant.text,
          onPressed: saving ? null : () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: StashTokens.space2),
        StashButton(
          key: const ValueKey<String>('home-editor-save'),
          label: l.homeEditorSave,
          variant: StashButtonVariant.filled,
          loading: saving,
          loadingSemanticLabel: l.homeEditorSaving,
          onPressed: saving ? null : () => _save(context, ref),
        ),
      ],
    );
  }
}

/// Saves [rows] and shows the outcome on [context] (the Home screen). On
/// success [onSaved] runs (the editor closes) and the toast offers Undo,
/// which saves the rows from before. A failure keeps the editor open.
Future<void> saveHomeRows(
  BuildContext context,
  WidgetRef ref,
  List<Map<String, dynamic>> rows, {
  VoidCallback? onSaved,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final HomeController ctl = ref.read(homeControllerProvider.notifier);
  final Result<List<Map<String, dynamic>>> r = await ctl.save(rows);
  if (!context.mounted) return;
  switch (r) {
    case Ok<List<Map<String, dynamic>>>(value: final before):
      onSaved?.call();
      showStashToast(
        context,
        message: l.homeEditorSaved,
        actionLabel: l.sceneUndo,
        onAction: () => unawaited(_undo(context, ctl, before)),
      );
    case Err<List<Map<String, dynamic>>>(:final Failure failure):
      _reportFailure(context, ref, failure);
  }
}

Future<void> _undo(
  BuildContext context,
  HomeController ctl,
  List<Map<String, dynamic>> before,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final Result<List<Map<String, dynamic>>> r = await ctl.save(before, restorePicks: true);
  if (!context.mounted) return;
  showStashToast(
    context,
    message: switch (r) {
      Ok<List<Map<String, dynamic>>>() => l.homeEditorRestored,
      Err<List<Map<String, dynamic>>>() => l.homeEditorSaveFailed,
    },
  );
}

void _reportFailure(BuildContext context, WidgetRef ref, Failure failure) {
  final AppLocalizations l = AppLocalizations.of(context);
  if (isAuthRecoveryFailure(failure)) {
    ref.read(authRecoveryProvider.notifier).report(failure);
  }
  showStashToast(context, message: l.homeEditorSaveFailed);
}

/// "Add a row": the web UI's built-in rows, then the saved filters that
/// are not on Home yet (sorted by title). Returns the row to add.
Future<Map<String, dynamic>?> _showAddRowSheet(
  BuildContext context,
  List<SavedFilter> filters,
  List<Map<String, dynamic>> current,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  final Set<String> present = <String>{
    for (final Map<String, dynamic> r in current) ?savedFilterIdOfRow(r),
  };
  final List<SavedFilter> candidates =
      <SavedFilter>[
        for (final SavedFilter f in filters)
          if (f.id != null && !present.contains(f.id)) f,
      ]..sort(
        (SavedFilter a, SavedFilter b) => HomeStrings.savedFilterTitle(l, a)
            .toLowerCase()
            .compareTo(HomeStrings.savedFilterTitle(l, b).toLowerCase()),
      );
  return showBrowseSheet<Map<String, dynamic>>(
    context,
    title: l.homeEditorAddTitle,
    tall: true,
    body: (BuildContext sheet) => ListView(
      shrinkWrap: true,
      children: <Widget>[
        BrowseSectionLabel(l.homeEditorBuiltIn),
        for (int i = 0; i < premadeRows.length; i++)
          BrowseOptionRow(
            key: ValueKey<String>('home-add-premade-$i'),
            label: HomeStrings.premadeTitle(l, premadeRows[i]),
            icon: Icons.auto_awesome_motion_outlined,
            selected: false,
            onTap: () => Navigator.of(
              sheet,
            ).pop(premadeRowJson(premadeRows[i].kind, premadeRows[i].message)),
          ),
        BrowseSectionLabel(l.homeEditorSavedFilters),
        if (candidates.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              0,
              StashTokens.space4,
              StashTokens.space4,
            ),
            child: Text(
              l.homeEditorNoSavedFilters,
              key: const ValueKey<String>('home-add-no-saved'),
            ),
          ),
        for (final SavedFilter f in candidates)
          BrowseOptionRow(
            key: ValueKey<String>('home-add-saved-${f.id}'),
            label: HomeStrings.savedFilterTitle(l, f),
            icon: Icons.bookmark_outline_rounded,
            savedIcon: true,
            selected: false,
            onTap: () => Navigator.of(sheet).pop(savedFilterRowJson(f.id!)),
          ),
        const SizedBox(height: StashTokens.space2),
      ],
    ),
  );
}
