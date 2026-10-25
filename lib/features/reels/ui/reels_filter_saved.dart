/// The saved filters inside the Reels Filter window (D229, D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`, Saved list): "Save
/// current filter", "One saved filter at a time", then the server's saved
/// scene filters with round marks, each with rename and delete.
///
/// The writes are Browse's (the browse source's `saveFilter` and
/// `deleteFilter`, Browse's words and checks: an empty name, a name in
/// use, Replace for an existing name, delete only after a yes). They are
/// asked inside the window, as the prototype draws them, because a
/// dialog route would draw under the window (it sits in the root
/// overlay).
///
/// Save keeps what the window applies: the active saved filter narrowed
/// by the picks, or the picks alone, in the shape the Reels query sends
/// (`ReelsPicksQuery.narrow`), with the Reels sort.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/saved_filter.dart';
import '../../browse/model/browse_kind.dart';
import '../../../app/session/session_providers.dart' show activeServerProvider;
import '../../browse/state/saved_filter_changes.dart';
import '../../browse/state/browse_controller.dart'
    show browseSavedFiltersProvider;
import '../../browse/ui/criterion_id_picker.dart';
import 'reels_filter_editors.dart';
import 'reels_picks_saved.dart';

/// What is being asked inside the list.
enum _Ask { none, save, replace, rename, delete }

class ReelsSavedView extends ConsumerStatefulWidget {
  const ReelsSavedView({
    super.key,
    required this.saved,
    required this.isActive,
    required this.activeName,
    required this.onSelected,
    required this.onReload,
    required this.tapAllowed,
    required this.draft,
    required this.onSavedNew,
    required this.onDeleted,
  });

  final ReelsSavedList saved;
  final bool Function(SavedFilter filter) isActive;

  /// The active saved filter's name (the name Save offers first).
  final String? activeName;
  final ValueChanged<SavedFilter> onSelected;
  final VoidCallback onReload;
  final bool Function() tapAllowed;

  /// The saved filter to write for [name] (over [id] when given).
  final SavedFilter Function(String name, String? id) draft;

  /// Saved: it becomes the active saved filter.
  final ValueChanged<SavedFilter> onSavedNew;

  /// Deleted on the server.
  final ValueChanged<String> onDeleted;

  @override
  ConsumerState<ReelsSavedView> createState() => ReelsSavedViewState();
}

class ReelsSavedViewState extends ConsumerState<ReelsSavedView> {
  late final ReelsSavedPages _pages = ReelsSavedPages(
    widget.saved,
    onReload: () => widget.onReload(),
  );
  final GlobalKey<IdPickerState> _picker = GlobalKey<IdPickerState>();
  final TextEditingController _name = TextEditingController();
  final FocusNode _nameFocus = FocusNode();

  /// The question in place, brought into view when it opens.
  final GlobalKey _formKey = GlobalKey();

  _Ask _ask = _Ask.none;

  /// The saved filter renamed, deleted or replaced.
  SavedFilter? _target;
  String? _error;
  bool _busy = false;

  @override
  void didUpdateWidget(ReelsSavedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ReelsSavedList was = oldWidget.saved;
    final ReelsSavedList now = widget.saved;
    if (identical(was.filters, now.filters) &&
        was.loading == now.loading &&
        was.failure == now.failure &&
        was.reads == now.reads) {
      return;
    }
    _pages.update(now);
    if (!identical(was.filters, now.filters)) {
      // The list on screen is read again after this build (the rows stay
      // up meanwhile): a renamed or deleted saved filter shows as it is.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _picker.currentState?.reload();
      });
    }
  }

  @override
  void dispose() {
    _pages.close();
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _start(_Ask ask, {SavedFilter? target, String text = ''}) {
    if (!widget.tapAllowed()) return;
    setState(() {
      _ask = ask;
      _target = target;
      _error = null;
      _name.text = text;
      _name.selection = TextSelection.collapsed(offset: text.length);
    });
    // The question scrolls into view, and the field comes up with the
    // keyboard (autofocus alone missed it once the window held the
    // search field's focus).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reveal(animate: true);
      if (ask == _Ask.save || ask == _Ask.rename) _nameFocus.requestFocus();
    });
  }

  /// Brings the whole question (its field and both buttons) into view.
  void _reveal({required bool animate}) {
    final BuildContext? form = _formKey.currentContext;
    if (form == null) return;
    Scrollable.ensureVisible(
      form,
      duration: animate
          ? StashMotion.of(context, StashTokens.durState)
          : Duration.zero,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  /// The keyboard's height at the last build.
  double _keyboard = 0;

  /// While a question is open, the window changes size with the keyboard
  /// (it stops above it): each new size brings the question back into
  /// view after that frame, so Cancel and the action stay above the
  /// window's edge once the keyboard is up.
  void _followKeyboard(BuildContext context) {
    final double now = MediaQuery.viewInsetsOf(context).bottom;
    if (now == _keyboard) return;
    _keyboard = now;
    if (_ask == _Ask.none) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reveal(animate: false);
    });
  }

  /// System back (D47): an open question (save, rename, replace,
  /// delete) closes first; true when there was one.
  bool cancelAsk() {
    if (_ask == _Ask.none) return false;
    _nameFocus.unfocus();
    _cancel();
    return true;
  }

  void _cancel() => setState(() {
    _ask = _Ask.none;
    _target = null;
    _error = null;
  });

  SavedFilter? _named(String name, {String? except}) {
    final String key = name.trim().toLowerCase();
    for (final SavedFilter f in widget.saved.filters) {
      if (f.id != except && f.name.trim().toLowerCase() == key) return f;
    }
    return null;
  }

  /// Save: an empty name is refused; a name in use asks before replacing
  /// (Browse's `promptSaveCurrent`).
  Future<void> _save({bool replace = false}) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l.browseSavedNameEmpty);
      return;
    }
    final SavedFilter? same = _named(name);
    if (same != null && !replace) {
      setState(() {
        _ask = _Ask.replace;
        _target = same;
      });
      return;
    }
    await _write(
      () => _source()?.saveFilter(widget.draft(name, same?.id)),
      ok: (SavedFilter f) {
        widget.onSavedNew(f);
        return l.browseSavedSaved(f.name);
      },
      failed: l.browseSavedSaveFailed,
      publish: same?.id == null
          ? null
          : (SavedFilterChanges c, String? server, SavedFilter f) =>
                c.renamed(server, same!.id!, f.name),
    );
  }

  Future<void> _rename() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final SavedFilter? f = _target;
    if (f == null) return;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l.browseSavedNameEmpty);
      return;
    }
    if (_named(name, except: f.id) != null) {
      setState(() => _error = l.browseSavedNameTaken);
      return;
    }
    if (name == f.name) {
      _cancel();
      return;
    }
    await _write(
      () => _source()?.saveFilter(f.withName(name)),
      ok: (SavedFilter v) {
        widget.onReload();
        return l.browseSavedRenamed(v.name);
      },
      failed: l.browseSavedRenameFailed,
      publish: f.id == null
          ? null
          : (SavedFilterChanges c, String? server, SavedFilter v) =>
                c.renamed(server, f.id!, v.name),
    );
  }

  Future<void> _delete() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final SavedFilter? f = _target;
    final String? id = f?.id;
    if (f == null || id == null) return;
    await _write<bool>(
      () => _source()?.deleteFilter(id),
      ok: (bool done) {
        if (!done) return null;
        widget.onDeleted(id);
        return l.browseSavedDeleted(f.name);
      },
      failed: l.browseSavedDeleteFailed,
      publish: (SavedFilterChanges c, String? server, bool done) {
        if (done) c.deleted(server, id);
      },
    );
  }

  BrowseSource? _source() => ref.read(browseSourceProvider);

  /// Runs one write; on success the form closes, Browse's saved lists
  /// are read again and [ok] names the result; a failure stays in the
  /// form with Browse's words.
  Future<void> _write<T>(
    Future<Result<T>>? Function() run, {
    required String? Function(T value) ok,
    required String failed,
    void Function(SavedFilterChanges changes, String? server, T value)? publish,
  }) async {
    if (_busy) return;
    final AppLocalizations l = AppLocalizations.of(context);
    // Read before the write: the event belongs to the server it was made
    // on, and goes out even if the window is closed meanwhile.
    final String? server = ref.read(activeServerProvider)?.id;
    final SavedFilterChanges changes = ref.read(
      savedFilterChangesProvider.notifier,
    );
    setState(() => _busy = true);
    final Future<Result<T>>? pending = run();
    final Result<T> r = pending == null
        ? Err<T>(const CancelledFailure())
        : await pending;
    if (r case Ok<T>(:final T value)) publish?.call(changes, server, value);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (r) {
      case Ok<T>(:final T value):
        ref.invalidate(browseSavedFiltersProvider(BrowseKind.scene));
        final String? message = ok(value);
        _cancel();
        if (message != null && mounted) {
          showStashToast(context, message: message);
        }
      case Err<T>(:final Failure failure):
        setState(
          () => _error = failure is OfflineFailure
              ? l.browseWriteOffline
              : failed,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    _followKeyboard(context);
    return CustomScrollView(
      key: const ValueKey<String>('reels-filter-scroll-saved'),
      shrinkWrap: true,
      primary: false,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: _ask == _Ask.save || _ask == _Ask.replace
              ? _form(context, l)
              : ReelsFilterNavRow(
                  key: const ValueKey<String>('reels-saved-save-current'),
                  icon: Icons.save_outlined,
                  label: l.browseSavedSaveCurrent,
                  // It opens a form in place, not a view: no chevron.
                  chevron: false,
                  onTap: () => _start(_Ask.save, text: widget.activeName ?? ''),
                ),
        ),
        SliverToBoxAdapter(
          child: ReelsFilterNote(
            l.reelsSavedNote,
            key: const ValueKey<String>('reels-saved-note'),
          ),
        ),
        IdPicker(
          key: _picker,
          target: FilterEntity.scene,
          selected: const <IdLabel>[],
          sliver: true,
          showPicked: false,
          // As drawn: no search box and no count line over the list.
          showSearch: false,
          tapAllowed: widget.tapAllowed,
          loader: _pages.page,
          loadingPlaceholder: const ReelsSavedPlaceholder(),
          emptyText: l.reelsSavedNone,
          onChanged: () {},
          rowBuilder: (BuildContext context, IdLabel item) {
            final SavedFilter? filter = _pages.filter(item.id);
            if (filter != null &&
                _target?.id == filter.id &&
                (_ask == _Ask.rename || _ask == _Ask.delete)) {
              return _form(context, l);
            }
            final bool active = filter != null && widget.isActive(filter);
            return ReelsSavedRow(
              id: item.id,
              name: filter?.name ?? item.label ?? item.id,
              active: active,
              // One choice of a group: the active one stays on when tapped
              // again, with no reload (D230 r2; its chip or Clear all turn
              // it off).
              onSelect: () {
                if (!widget.tapAllowed()) return;
                if (filter != null && !active) widget.onSelected(filter);
              },
              onRename: filter == null
                  ? null
                  : () =>
                        _start(_Ask.rename, target: filter, text: filter.name),
              onDelete: filter == null
                  ? null
                  : () => _start(_Ask.delete, target: filter),
            );
          },
        ),
      ],
    );
  }

  /// The question being asked, in place: a name field (save, rename), or
  /// a line (replace, delete), with Cancel and the action.
  Widget _form(BuildContext context, AppLocalizations l) {
    final ThemeData theme = Theme.of(context);
    final bool field = _ask == _Ask.save || _ask == _Ask.rename;
    final String? question = switch (_ask) {
      _Ask.replace => l.browseSavedReplaceBody(_target?.name ?? ''),
      _Ask.delete => l.browseSavedDeleteBody(_target?.name ?? ''),
      _ => null,
    };
    final (String action, VoidCallback onAction, bool danger) = switch (_ask) {
      _Ask.save => (l.browseSavedSaveAction, () => _save(), false),
      _Ask.replace => (l.browseSavedReplace, () => _save(replace: true), true),
      _Ask.rename => (l.browseSavedRenameAction, () => _rename(), false),
      _ => (l.browseSavedDeleteConfirm, () => _delete(), true),
    };
    return Padding(
      key: _formKey,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_ask == _Ask.delete)
            Text(l.browseSavedDeleteTitle, style: theme.textTheme.titleSmall),
          if (field)
            TextField(
              key: const ValueKey<String>('reels-saved-name'),
              controller: _name,
              focusNode: _nameFocus,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l.browseSavedNameLabel,
                errorText: _error,
              ),
              onSubmitted: (_) => onAction(),
            )
          else ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(question ?? '', style: theme.textTheme.bodyMedium),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: StashPalette.of(context).dangerInk,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              StashButton(
                key: const ValueKey<String>('reels-saved-cancel'),
                label: l.browseCancel,
                variant: StashButtonVariant.text,
                onPressed: _busy ? null : _cancel,
              ),
              StashButton(
                key: ValueKey<String>('reels-saved-${_ask.name}-do'),
                label: action,
                variant: danger
                    ? StashButtonVariant.danger
                    : StashButtonVariant.filled,
                onPressed: _busy ? null : onAction,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
