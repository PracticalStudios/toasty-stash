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
import 'saved_filters_host.dart';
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
) => showSavedFiltersSheetFor(context, BrowseListSavedHost(list));

/// The same sheet for any [host] (D161: the Feed's Filter window).
Future<void> showSavedFiltersSheetFor(
  BuildContext context,
  SavedFiltersHost host,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseSavedTitle,
    // Room for the name beside its pin, rename and delete buttons.
    maxWidth: 400,
    body: (BuildContext c) => _SavedFiltersBody(host: host),
  );
}

class _SavedFiltersBody extends ConsumerStatefulWidget {
  const _SavedFiltersBody({required this.host});
  final SavedFiltersHost host;

  /// D255 Q2 C: a list longer than this gets the name search field.
  static const int searchAbove = 10;

  @override
  ConsumerState<_SavedFiltersBody> createState() => _SavedFiltersBodyState();
}

class _SavedFiltersBodyState extends ConsumerState<_SavedFiltersBody> {
  /// The name search (D255 Q2 C); it narrows the rows only while shown.
  final TextEditingController _name = TextEditingController();

  SavedFiltersHost get host => widget.host;
  BrowseKind get kind => host.kind;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? activeId = host.watchActiveId(ref);
    final AsyncValue<Result<List<SavedFilter>>> saved = ref.watch(
      browseSavedFiltersProvider(kind),
    );
    final List<Widget> rows = <Widget>[
      BrowseOptionRow(
        key: const ValueKey<String>('saved-save-current'),
        label: l.browseSavedSaveCurrent,
        icon: Icons.save_outlined,
        selected: false,
        onTap: () => promptSaveCurrent(context, ref, host),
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
        // D255 Q2 C: over 10 filters, a name search under the Save row
        // narrows the rows live, in any case.
        final bool searchable = value.length > _SavedFiltersBody.searchAbove;
        final String needle = searchable ? _name.text.trim().toLowerCase() : '';
        if (searchable) {
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: StashTokens.space2,
              ),
              child: TextField(
                key: const ValueKey<String>('saved-name-search'),
                controller: _name,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l.browseSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                ),
                onChanged: (String _) => setState(() {}),
              ),
            ),
          );
        }
        for (final SavedFilter f in value) {
          if (needle.isNotEmpty && !f.name.toLowerCase().contains(needle)) {
            continue;
          }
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
                  host.clearActive(ref);
                } else {
                  host.apply(ref, f);
                }
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (host.canSetDefault)
                    StashIconButton(
                      key: ValueKey<String>('saved-default-${f.id}'),
                      icon: Icons.push_pin_outlined,
                      semanticLabel: l.browseSavedSetDefault(f.name),
                      small: true,
                      onPressed: () => setSavedAsDefault(context, ref, f),
                    ),
                  StashIconButton(
                    key: ValueKey<String>('saved-rename-${f.id}'),
                    icon: Icons.drive_file_rename_outline_rounded,
                    semanticLabel: l.browseSavedRename(f.name),
                    small: true,
                    onPressed: () =>
                        promptRenameSaved(context, ref, host, f, value),
                  ),
                  StashIconButton(
                    key: ValueKey<String>('saved-delete-${f.id}'),
                    icon: Icons.delete_outline_rounded,
                    semanticLabel: l.browseSavedDelete(f.name),
                    small: true,
                    onPressed: () => confirmDeleteSaved(context, ref, host, f),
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
  SavedFiltersHost host,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final BrowseKind kind = host.kind;
  final String initial = host.activeName(ref) ?? '';
  final String? name = await showDialog<String>(
    context: context,
    builder: (BuildContext c) => _SaveNameDialog(kind: kind, initial: initial),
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
  final Result<SavedFilter> r = await host.saveCurrent(
    ref,
    name,
    overwriteId: overwriteId,
  );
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
  SavedFiltersHost host,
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
      kind: host.kind,
      initial: f.name,
      rename: true,
      taken: taken,
    ),
  );
  if (name == null || name == f.name || !context.mounted) return;
  final Result<SavedFilter> r = await host.renameSaved(ref, f, name);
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
  final GlobalKey _fieldKey = GlobalKey();
  String? _error;

  /// The keyboard height at the last build; a change brings the field
  /// back into view.
  double _keyboard = 0;
  bool _wasCompact = false;

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Brings the name field into view (it can start below the visible part
  /// of the scrolling dialog at large text, or under the keyboard).
  void _reveal() {
    _stable = 0;
    if (_settling) return;
    _settling = true;
    _settle();
  }

  bool _settling = false;
  int _stable = 0;
  int _ticks = 0;
  Rect? _lastRect;

  /// Brings the field into view, then looks again each frame until its
  /// place on screen has not moved for a few frames in a row (the
  /// keyboard, the dialog's inset padding and the window behind settle
  /// at their own pace after a rotation), instead of trusting timers.
  void _settle() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = _fieldKey.currentContext;
      final RenderObject? box = c?.findRenderObject();
      if (!mounted || c == null || box is! RenderBox || !box.attached) {
        _settling = false;
        return;
      }
      Scrollable.ensureVisible(
        c,
        alignment: 0.5,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      final Rect rect = box.localToGlobal(Offset.zero) & box.size;
      _stable = rect == _lastRect ? _stable + 1 : 0;
      _lastRect = rect;
      if (_stable >= 4 || ++_ticks > 90) {
        _settling = false;
        _ticks = 0;
        return;
      }
      WidgetsBinding.instance.scheduleFrame();
      _settle();
    });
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
    final MediaQueryData mq = MediaQuery.of(context);
    if (mq.viewInsets.bottom != _keyboard) {
      _keyboard = mq.viewInsets.bottom;
      _reveal();
    }
    // A short window (a landscape phone, a keyboard up, large text): the
    // title, the field and the buttons scroll together, so the field is
    // never pushed out by the buttons that stay in view.
    final double room = mq.size.height - mq.viewInsets.bottom;
    final bool compact = room < 340 * mq.textScaler.scale(1).clamp(1.0, 2.0);
    if (compact != _wasCompact) {
      _wasCompact = compact;
      _reveal();
    }
    final String title = widget.rename
        ? l.browseSavedRenameTitle
        : l.browseSavedSaveTitle;
    final Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l.browseSavedFor(BrowseStrings.kindPlural(l, widget.kind))),
        const SizedBox(height: StashTokens.space3),
        KeyedSubtree(
          key: _fieldKey,
          child: TextField(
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
        ),
      ],
    );
    final List<Widget> actions = <Widget>[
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
    ];
    if (!compact) {
      return AlertDialog(
        // Scrolls when the keyboard or a large text scale leaves too little
        // height (the app's other dialogs do the same).
        scrollable: true,
        title: Text(title),
        content: body,
        actions: actions,
      );
    }
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 40,
        vertical: StashTokens.space2,
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: StashTokens.space3),
          body,
          const SizedBox(height: StashTokens.space2),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: StashTokens.space2,
            children: actions,
          ),
        ],
      ),
    );
  }
}

/// Confirms, then deletes saved filter [f] on the server.
Future<void> confirmDeleteSaved(
  BuildContext context,
  WidgetRef ref,
  SavedFiltersHost host,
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
  final Result<bool> r = await host.deleteSaved(ref, id);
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
