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
import '../data/edit_source.dart';
import '../state/edit_events.dart';
import 'edit_strings.dart';
import 'picker_create.dart';
import 'picker_layout.dart';
import 'picker_paging.dart';

/// Picks linked items of [kind] (the Browse filter pickers' name search,
/// prototype `pickerSheet`): search by name, tick items (several when
/// [multiple]), or create a missing one by name when the server allows it
/// (Stash's "create new" in pickers; [allowCreate] false hides that, e.g.
/// for the merge picker, where an empty new item has no use). The create
/// asks first with the name editable and warns when a very similar name
/// is already loaded (D101 create-from-picker). Returns the full new
/// choice, or null when closed without a choice. [exclude] ids never show
/// (the edited item itself). A search reads 40 names at a time and loads
/// more as the list is scrolled.
Future<List<EditPick>?> showLinkPicker(
  BuildContext context, {
  required EditEntity kind,
  required List<EditPick> selected,
  required bool multiple,
  Set<String> exclude = const <String>{},
  bool allowCreate = true,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<List<EditPick>>(
    context,
    title: l.editPickerTitle(
      multiple ? EditStrings.kinds(l, kind) : EditStrings.kind(l, kind),
    ),
    tall: true,
    body: (BuildContext sheet) => LinkPickerBody(
      kind: kind,
      initial: selected,
      multiple: multiple,
      exclude: exclude,
      allowCreate: allowCreate,
    ),
  );
}

/// Body of [showLinkPicker]: chosen chips, search, create row, results
/// and (several at once) the Done bar.
class LinkPickerBody extends ConsumerStatefulWidget {
  const LinkPickerBody({
    super.key,
    required this.kind,
    required this.initial,
    required this.multiple,
    required this.exclude,
    this.allowCreate = true,
  });

  final EditEntity kind;
  final List<EditPick> initial;
  final bool multiple;
  final Set<String> exclude;
  final bool allowCreate;

  @override
  ConsumerState<LinkPickerBody> createState() => _LinkPickerBodyState();
}

class _LinkPickerBodyState extends ConsumerState<LinkPickerBody> {
  final TextEditingController _q = TextEditingController();
  Timer? _debounce;
  late final PickerPaging _paging = PickerPaging(
    reader: (String q, int page) async =>
        const Ok<PickPage>(PickPage(<EditPick>[], hasMore: false)),
    changed: () => setState(() {}),
    alive: () => mounted,
  );
  Result<List<EditPick>>? get _results => _paging.results;
  bool _creating = false;
  late final List<EditPick> _chosen = <EditPick>[...widget.initial];

  @override
  void initState() {
    super.initState();
    dropSettingsFailureOnOpen(
      ProviderScope.containerOf(context, listen: false),
    );
    final EditSource? src = ref.read(editSourceProvider);
    if (src != null) _paging.reader = pickPageReader(src, widget.kind);
    unawaited(_search(''));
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
    _paging.reader = pickPageReader(src, widget.kind);
    await _paging.search(q);
  }

  void _toggle(EditPick item) {
    if (!widget.multiple) {
      Navigator.of(context).pop(<EditPick>[item]);
      return;
    }
    setState(() {
      final int i = _chosen.indexWhere((EditPick s) => s.id == item.id);
      if (i >= 0) {
        _chosen.removeAt(i);
      } else {
        _chosen.add(item);
      }
    });
  }

  bool _canCreate(String q, List<EditPick> found) {
    if (q.isEmpty || !widget.allowCreate || !widget.kind.creatable) {
      return false;
    }
    if (widget.kind == EditEntity.marker) return false;
    final EditServerSettings? s = ref.watch(editServerSettingsProvider).value;
    if (s != null && s.createDisabled.contains(widget.kind)) return false;
    final String lower = q.toLowerCase();
    return !found.any((EditPick p) => p.name.toLowerCase() == lower);
  }

  Future<void> _create(String q, List<EditPick> found) async {
    final EditSource? src = ref.read(editSourceProvider);
    if (src == null || _creating) return;
    final AppLocalizations l = AppLocalizations.of(context);
    final PickerCreateChoice? choice = await showPickerCreateConfirm(
      context,
      kind: widget.kind,
      initial: q,
      loaded: found,
    );
    if (choice == null || !mounted) return;
    final PickerCreateNew creation;
    switch (choice) {
      case PickerCreateUse(:final EditPick pick):
        _toggle(pick);
        return;
      case PickerCreateNew():
        creation = choice;
    }
    setState(() => _creating = true);
    final Result<EditSnapshot> r = await src.create(
      widget.kind,
      <String, Object?>{
        widget.kind == EditEntity.gallery ? 'title' : 'name': creation.name,
        if (creation.disambiguation.isNotEmpty)
          'disambiguation': creation.disambiguation,
      },
    );
    if (!mounted) return;
    setState(() => _creating = false);
    switch (r) {
      case Ok<EditSnapshot>(:final EditSnapshot value):
        final EditPick pick = EditPick(value.id, value.name);
        ref.read(pickerCreationsProvider.notifier).record(widget.kind, pick);
        ref
            .read(editEventsProvider.notifier)
            .report(EditEventType.created, widget.kind, value.id);
        _toggle(pick);
        if (widget.multiple) {
          _q.clear();
          unawaited(_search(''));
        }
      case Err<EditSnapshot>(:final Failure failure):
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.editSaveOffline
              : l.editPickerCreateFailed(creation.name),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Result<List<EditPick>>? r = _results;
    final String q = _q.text.trim();
    final List<EditPick> found = <EditPick>[
      if (r case Ok<List<EditPick>>(:final List<EditPick> value))
        for (final EditPick e in value)
          if (!widget.exclude.contains(e.id)) e,
    ];
    return PickerLayout(
      header: <Widget>[
        if (widget.multiple && _chosen.isNotEmpty)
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
            onTap: _creating ? null : () => _create(q, found),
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
                      for (final EditPick item in found) _item(p, item),
                      if (_paging.hasFooter)
                        PickerMoreRow(paging: _paging, inline: true),
                    ],
                  )
                : NotificationListener<ScrollStartNotification>(
                    onNotification: (ScrollStartNotification n) {
                      if (n.depth == 0) _paging.scrollStarted();
                      return false;
                    },
                    child: ListView.builder(
                      itemCount: found.length + (_paging.hasFooter ? 1 : 0),
                      itemBuilder: (BuildContext c, int i) => i < found.length
                          ? _item(p, found[i])
                          : PickerMoreRow(paging: _paging, inline: false),
                    ),
                  ),
        },
      ),
      footer: !widget.multiple
          ? null
          : DecoratedBox(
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
                          l.editPickerSelected(_chosen.length),
                          key: const ValueKey<String>('edit-picker-count'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      StashButton(
                        key: const ValueKey<String>('edit-picker-done'),
                        label: l.editPickerDone,
                        onPressed: () =>
                            Navigator.of(context)
                                .pop(List<EditPick>.of(_chosen)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _item(StashPalette p, EditPick item) {
    final bool on = _chosen.any((EditPick s) => s.id == item.id);
    if (!widget.multiple) {
      return ListTile(
        key: ValueKey<String>('edit-pick-${item.id}'),
        leading: Icon(
          on
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded,
          color: on ? p.action : p.textMuted,
        ),
        title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: () => _toggle(item),
      );
    }
    return CheckboxListTile(
      key: ValueKey<String>('edit-pick-${item.id}'),
      value: on,
      title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: (_) => _toggle(item),
    );
  }
}
