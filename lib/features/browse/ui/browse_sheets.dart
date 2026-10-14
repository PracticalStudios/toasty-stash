import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/browse_source.dart';
import '../domain/saved_filter.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import 'browse_sheet.dart';
import 'browse_strings.dart';
import '../../connection/auth_recovery.dart';

// The Sort, View and "View & sort" sheets moved out (D140); callers that
// import them from here keep working.
export 'browse_view_sort_sheets.dart';

/// "Jump to page" dialog; returns the chosen page or null.
Future<int?> showJumpToPageDialog(
  BuildContext context,
  int pages,
  int current,
) {
  return showDialog<int>(
    context: context,
    builder: (BuildContext c) =>
        _JumpToPageDialog(pages: pages, current: current),
  );
}

/// The dialog body owns its text controller, so it is disposed only when
/// the route's exit transition has finished with the field.
class _JumpToPageDialog extends StatefulWidget {
  const _JumpToPageDialog({required this.pages, required this.current});

  final int pages;
  final int current;

  @override
  State<_JumpToPageDialog> createState() => _JumpToPageDialogState();
}

class _JumpToPageDialogState extends State<_JumpToPageDialog> {
  late final TextEditingController _text = TextEditingController(
    text: '${widget.current}',
  );
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l) {
    final int? n = int.tryParse(_text.text.trim());
    if (n == null || n < 1 || n > widget.pages) {
      setState(() => _error = l.browseJumpInvalid('${widget.pages}'));
      return;
    }
    Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.browseJumpTitle),
      content: TextField(
        key: const ValueKey<String>('jump-field'),
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          labelText: l.browseJumpField('${widget.pages}'),
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(l),
      ),
      actions: <Widget>[
        StashButton(
          label: l.browseCancel,
          variant: StashButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        StashButton(
          key: const ValueKey<String>('jump-go'),
          label: l.browseJumpGo,
          variant: StashButtonVariant.filled,
          onPressed: () => _submit(l),
        ),
      ],
    );
  }
}

/// Saved filters sheet for one kind (prototype `App.savedFilters.open`):
/// "Save current filter…", then each saved filter — tap applies it (or
/// clears it when it is the active one), the pin makes it the default for
/// this kind (shared with the web UI, D41.4), the pencil renames it and
/// the trash button deletes it.
Future<void> showSavedFiltersSheet(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseSavedTitle,
    // Room for the name beside its pin, rename and delete buttons.
    maxWidth: 400,
    body: (BuildContext c) => _SavedFiltersBody(list: list),
  );
}

class _SavedFiltersBody extends ConsumerWidget {
  const _SavedFiltersBody({required this.list});
  final BrowseListId list;
  BrowseKind get kind => list.kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseController ctl = ref.read(browseListProvider(list).notifier);
    final String? activeId = ref.watch(
      browseListProvider(list)
          .select((BrowseListState s) => s.query.savedFilterId),
    );
    final AsyncValue<Result<List<SavedFilter>>> saved = ref.watch(
      browseSavedFiltersProvider(kind),
    );
    final List<Widget> rows = <Widget>[
      BrowseOptionRow(
        key: const ValueKey<String>('saved-save-current'),
        label: l.browseSavedSaveCurrent,
        icon: Icons.save_outlined,
        selected: false,
        onTap: () => promptSaveCurrent(context, ref, list),
      ),
    ];
    switch (saved) {
      case AsyncData<Result<List<SavedFilter>>>(
        value: Ok<List<SavedFilter>>(:final List<SavedFilter> value),
      ):
        if (value.isEmpty) {
          rows.add(
            Padding(
              padding: const EdgeInsets.all(StashTokens.space4),
              child: Text(l.browseSavedEmpty),
            ),
          );
        }
        for (final SavedFilter f in value) {
          final bool active = f.id == activeId;
          rows.add(
            BrowseOptionRow(
              key: ValueKey<String>('saved-${f.id}'),
              label: f.name,
              icon: Icons.bookmark_outline_rounded,
              savedIcon: true,
              selected: active,
              onTap: () {
                Navigator.of(context).pop();
                if (active) {
                  ctl.clearSaved();
                } else {
                  ctl.applySaved(f);
                }
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  StashIconButton(
                    key: ValueKey<String>('saved-default-${f.id}'),
                    icon: Icons.push_pin_outlined,
                    semanticLabel: l.browseSavedSetDefault(f.name),
                    small: true,
                    onPressed: () => setSavedAsDefault(context, ref, list, f),
                  ),
                  StashIconButton(
                    key: ValueKey<String>('saved-rename-${f.id}'),
                    icon: Icons.drive_file_rename_outline_rounded,
                    semanticLabel: l.browseSavedRename(f.name),
                    small: true,
                    onPressed: () =>
                        promptRenameSaved(context, ref, list, f, value),
                  ),
                  StashIconButton(
                    key: ValueKey<String>('saved-delete-${f.id}'),
                    icon: Icons.delete_outline_rounded,
                    semanticLabel: l.browseSavedDelete(f.name),
                    small: true,
                    onPressed: () => confirmDeleteSaved(context, ref, list, f),
                  ),
                ],
              ),
            ),
          );
        }
      case AsyncData<Result<List<SavedFilter>>>(
            value: Err<List<SavedFilter>>(:final Failure failure),
          )
          when isAuthRecoveryFailure(failure):
        rows.add(AuthRecoveryBlock(failure: failure, compact: true));
      case AsyncData<Result<List<SavedFilter>>>(
        value: Err<List<SavedFilter>>(),
      ):
      case AsyncError<Result<List<SavedFilter>>>():
        rows.add(
          StateBlock(
            kind: StateBlockKind.error,
            title: l.browseSavedLoadError,
            compact: true,
            actionLabel: l.browseRetry,
            onAction: () => ref.invalidate(browseSavedFiltersProvider(kind)),
          ),
        );
      default:
        rows.add(
          const Padding(
            padding: EdgeInsets.all(StashTokens.space4),
            child: Center(child: StashSpinner()),
          ),
        );
    }
    rows.add(const SizedBox(height: StashTokens.space4));
    // The anchored window frame owns scrolling. A shrink-wrapped ListView
    // here grows to the full content height and can consume content drags
    // without moving, preventing the enclosing window from scrolling.
    // D182 Q2 A: loading, error and the filters crossfade.
    return StashStateSwap(
      phase: switch (saved) {
        AsyncData<Result<List<SavedFilter>>>(value: Ok<List<SavedFilter>>()) =>
          'content',
        AsyncData<Result<List<SavedFilter>>>() ||
        AsyncError<Result<List<SavedFilter>>>() => 'error',
        _ => 'loading',
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

/// Asks for a name and saves the current query. A name that already
/// exists for this kind asks before replacing it.
Future<void> promptSaveCurrent(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final BrowseKind kind = list.kind;
  final BrowseListState s = ref.read(browseListProvider(list));
  final String? name = await showDialog<String>(
    context: context,
    builder: (BuildContext c) =>
        _SaveNameDialog(kind: kind, initial: s.query.savedFilterName ?? ''),
  );
  if (name == null || !context.mounted) return;
  final Result<List<SavedFilter>> existing = await ref.read(
    browseSavedFiltersProvider(kind).future,
  );
  if (!context.mounted) return;
  String? overwriteId;
  for (final SavedFilter f in existing.valueOrNull ?? const <SavedFilter>[]) {
    if (f.name.toLowerCase() == name.toLowerCase()) overwriteId = f.id;
  }
  if (overwriteId != null) {
    final bool? replace = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(l.browseSavedReplaceTitle),
        content: Text(l.browseSavedReplaceBody(name)),
        actions: <Widget>[
          StashButton(
            label: l.browseCancel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(c).pop(false),
          ),
          StashButton(
            key: const ValueKey<String>('saved-replace'),
            label: l.browseSavedReplace,
            variant: StashButtonVariant.danger,
            onPressed: () => Navigator.of(c).pop(true),
          ),
        ],
      ),
    );
    if (replace != true || !context.mounted) return;
  }
  final Result<SavedFilter> r = await ref
      .read(browseListProvider(list).notifier)
      .saveCurrent(name, overwriteId: overwriteId);
  if (!context.mounted) return;
  showStashToast(
    context,
    message: switch (r) {
      Ok<SavedFilter>(:final SavedFilter value) => l.browseSavedSaved(
        value.name,
      ),
      Err<SavedFilter>(failure: OfflineFailure()) => l.browseWriteOffline,
      Err<SavedFilter>() => l.browseSavedSaveFailed,
    },
  );
}

/// Makes saved filter [f] the server's default for its kind, shared with
/// the web UI (D41.4; Browse opens this kind with it from then on; the
/// list on screen stays as it is), and says whether that worked.
Future<void> setSavedAsDefault(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
  SavedFilter f,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final BrowseSource? src = ref.read(browseSourceProvider);
  final Result<void> r = src == null
      ? const Err<void>(CancelledFailure())
      : await src.setDefaultFilter(f);
  if (!context.mounted) return;
  showStashToast(
    context,
    message: switch (r) {
      Ok<void>() => l.browseSavedDefaultSet(f.name),
      Err<void>(failure: OfflineFailure()) => l.browseWriteOffline,
      Err<void>() => l.browseSavedDefaultFailed,
    },
  );
}

/// Asks for a new name for saved filter [f] and renames it (C9). A name
/// another saved filter of this kind has is refused in the dialog.
Future<void> promptRenameSaved(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
  SavedFilter f,
  List<SavedFilter> all,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final Set<String> taken = <String>{
    for (final SavedFilter o in all)
      if (o.id != f.id) o.name.toLowerCase(),
  };
  final String? name = await showDialog<String>(
    context: context,
    builder: (BuildContext c) => _SaveNameDialog(
      kind: list.kind,
      initial: f.name,
      rename: true,
      taken: taken,
    ),
  );
  if (name == null || name == f.name || !context.mounted) return;
  final Result<SavedFilter> r = await ref
      .read(browseListProvider(list).notifier)
      .renameSaved(f, name);
  if (!context.mounted) return;
  showStashToast(
    context,
    message: switch (r) {
      Ok<SavedFilter>(:final SavedFilter value) => l.browseSavedRenamed(
        value.name,
      ),
      Err<SavedFilter>(failure: OfflineFailure()) => l.browseWriteOffline,
      Err<SavedFilter>() => l.browseSavedRenameFailed,
    },
  );
}

class _SaveNameDialog extends StatefulWidget {
  const _SaveNameDialog({
    required this.kind,
    required this.initial,
    this.rename = false,
    this.taken = const <String>{},
  });
  final BrowseKind kind;
  final String initial;

  /// Renaming a saved filter (title and button say so).
  final bool rename;

  /// Lower-case names that may not be used (other saved filters).
  final Set<String> taken;

  @override
  State<_SaveNameDialog> createState() => _SaveNameDialogState();
}

class _SaveNameDialogState extends State<_SaveNameDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final AppLocalizations l = AppLocalizations.of(context);
    final String name = _text.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l.browseSavedNameEmpty);
      return;
    }
    if (widget.taken.contains(name.toLowerCase())) {
      setState(() => _error = l.browseSavedNameTaken);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.rename ? l.browseSavedRenameTitle : l.browseSavedSaveTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l.browseSavedFor(BrowseStrings.kindPlural(l, widget.kind))),
          const SizedBox(height: StashTokens.space3),
          TextField(
            key: const ValueKey<String>('saved-name-field'),
            controller: _text,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l.browseSavedNameLabel,
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: <Widget>[
        StashButton(
          label: l.browseCancel,
          variant: StashButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        StashButton(
          key: const ValueKey<String>('saved-name-save'),
          label: widget.rename
              ? l.browseSavedRenameAction
              : l.browseSavedSaveAction,
          variant: StashButtonVariant.filled,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Confirms, then deletes saved filter [f] on the server.
Future<void> confirmDeleteSaved(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
  SavedFilter f,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final String? id = f.id;
  if (id == null) return;
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext c) => AlertDialog(
      title: Text(l.browseSavedDeleteTitle),
      content: Text(l.browseSavedDeleteBody(f.name)),
      actions: <Widget>[
        StashButton(
          label: l.browseCancel,
          variant: StashButtonVariant.text,
          onPressed: () => Navigator.of(c).pop(false),
        ),
        StashButton(
          key: const ValueKey<String>('saved-delete-confirm'),
          label: l.browseSavedDeleteConfirm,
          variant: StashButtonVariant.danger,
          onPressed: () => Navigator.of(c).pop(true),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final Result<bool> r = await ref
      .read(browseListProvider(list).notifier)
      .deleteSaved(id);
  if (!context.mounted) return;
  showStashToast(
    context,
    message: switch (r) {
      Ok<bool>(value: true) => l.browseSavedDeleted(f.name),
      Err<bool>(failure: OfflineFailure()) => l.browseWriteOffline,
      _ => l.browseSavedDeleteFailed,
    },
  );
}
