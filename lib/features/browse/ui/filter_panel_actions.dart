import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/browse_source.dart';
import '../domain/object_filter.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../state/browse_query.dart';
import 'browse_sheet.dart';
import 'browse_sheets.dart';
import 'browse_strings.dart';
import 'filter_panel.dart';

/// Opens the saved filters from a filter window. They save and apply the
/// list's own query, so pending edits in [draft] are applied first (the
/// old phone "Save filter…" did the same); when a saved filter was picked
/// meanwhile, [draft] follows the list.
Future<void> openSavedFromFilter(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
  ValueNotifier<ObjectFilter> draft,
) async {
  final BrowseController ctl = ref.read(browseListProvider(list).notifier);
  if (!sameFilter(
    draft.value,
    ref.read(browseListProvider(list)).query.filter,
  )) {
    await ctl.setFilter(draft.value);
  }
  if (!context.mounted) return;
  await showSavedFiltersSheet(context, ref, list);
  if (!context.mounted) return;
  final ObjectFilter now = ref.read(browseListProvider(list)).query.filter;
  if (!sameFilter(draft.value, now)) draft.value = now;
}

/// Applies [draft] to the list (one list query, only when it changed).
Future<void> applyFilterDraft(
  WidgetRef ref,
  BrowseListId list,
  ObjectFilter draft,
) async {
  final BrowseController ctl = ref.read(browseListProvider(list).notifier);
  if (sameFilter(draft, ref.read(browseListProvider(list)).query.filter)) {
    return;
  }
  await ctl.setFilter(draft);
}

/// Phone filter page: edits a draft of the criteria, and "Show N scenes"
/// applies it and closes (D90 1a B + 1b A). Back discards the draft.
Future<void> showFilterSheet(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  final BrowseKind kind = list.kind;
  final ValueNotifier<ObjectFilter> draft = ValueNotifier<ObjectFilter>(
    ref.read(browseListProvider(list)).query.filter,
  );
  return showBrowseSheet<void>(
    context,
    title: l.browseFilterTitle(BrowseStrings.kindPlural(l, kind).toLowerCase()),
    tall: true,
    bodyFlows: true,
    body: (BuildContext c) => SingleChildScrollView(
      child: ValueListenableBuilder<ObjectFilter>(
        valueListenable: draft,
        builder: (BuildContext c, ObjectFilter f, _) => Consumer(
          builder: (BuildContext c, WidgetRef ref, _) => BrowseFilterPanel(
            kind: kind,
            filter: f,
            savedName: ref.watch(
              browseListProvider(list)
                  .select((BrowseListState s) => s.query.savedFilterName),
            ),
            onChanged: (ObjectFilter next) => draft.value = next,
            onSaved: () => openSavedFromFilter(c, ref, list, draft),
          ),
        ),
      ),
    ),
    footer: (BuildContext c) => Wrap(
      alignment: WrapAlignment.end,
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      children: <Widget>[
        StashButton(
          key: const ValueKey<String>('filter-clear'),
          label: l.browseClearAll,
          variant: StashButtonVariant.text,
          onPressed: () => draft.value = ObjectFilter(kind.entity),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 160),
          child: FilterShowButton(
            buttonKey: const ValueKey<String>('filter-apply'),
            list: list,
            draft: draft,
            onPressed: () {
              Navigator.of(c).pop();
              applyFilterDraft(ref, list, draft.value);
            },
          ),
        ),
      ],
    ),
  ).whenComplete(draft.dispose);
}

/// The filter window's main button (D90 1b A): "Show N scenes" with N the
/// live count of the pending filter, "Counting…" while it is worked out.
///
/// Nothing but count queries runs while editing: each change aborts the
/// count still in flight ([RequestAbortToken]), waits
/// [browseSearchDebounce] for the next change and then asks the server for
/// one count (`perPage` 1; the repository memoizes it per query shape).
/// The list itself is only queried when the button is pressed. While the
/// pending filter equals the list's own, the list's count is shown without
/// a query.
class FilterShowButton extends ConsumerStatefulWidget {
  const FilterShowButton({
    super.key,
    required this.list,
    required this.draft,
    required this.onPressed,
    this.buttonKey,
  });

  final BrowseListId list;
  final ValueNotifier<ObjectFilter> draft;
  final VoidCallback onPressed;
  final Key? buttonKey;

  @override
  ConsumerState<FilterShowButton> createState() => _FilterShowButtonState();
}

class _FilterShowButtonState extends ConsumerState<FilterShowButton> {
  Timer? _timer;
  RequestAbortToken? _abort;
  int? _count;
  bool _busy = false;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    widget.draft.addListener(_changed);
    _sync(immediately: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _abort?.abort();
    widget.draft.removeListener(_changed);
    super.dispose();
  }

  void _changed() => _sync(immediately: false);

  /// Shows the list's own count when the draft is what the list shows,
  /// else counts the draft (debounced).
  void _sync({required bool immediately}) {
    _timer?.cancel();
    _abort?.abort();
    _abort = null;
    _request++;
    final BrowseListState s = ref.read(browseListProvider(widget.list));
    final int? own = s.count;
    if (own != null && sameFilter(widget.draft.value, s.query.filter)) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = false;
        _count = own;
      });
      return;
    }
    if (mounted) setState(() => _busy = true);
    if (immediately) {
      unawaited(_run());
    } else {
      _timer = Timer(browseSearchDebounce, () => unawaited(_run()));
    }
  }

  Future<void> _run() async {
    final BrowseSource? src = ref.read(browseSourceProvider);
    if (src == null) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
      return;
    }
    final int id = ++_request;
    final BrowseQuery q = ref.read(browseListProvider(widget.list)).query;
    final ObjectFilter f = widget.draft.value;
    // The draft AND the list's fixed base criteria (search's union read).
    final Map<String, dynamic>? input = q.combinedFilterInput(f);
    final RequestAbortToken token = RequestAbortToken();
    _abort = token;
    final Result<int> r = src is AbortableCountSource
        ? await src.countAbortable(
            widget.list.kind,
            q: q.trimmedQ,
            filter: input,
            cancel: token,
          )
        : await src.count(widget.list.kind, q: q.trimmedQ, filter: input);
    if (!mounted || id != _request) return;
    setState(() {
      _busy = false;
      _failed = r.valueOrNull == null;
      _count = r.valueOrNull;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseKind kind = widget.list.kind;
    final int? n = _count;
    // D212: while counting, the button keeps its last label and shows a
    // spinner (loading: taps are ignored); "Counting…" is the spinner's
    // screen-reader label.
    final String label = (n == null || _failed)
        ? l.browseFilterShowUnknown(
            BrowseStrings.kindPlural(l, kind).toLowerCase(),
          )
        : l.browseFilterShow(
            n,
            (n == 1
                    ? BrowseStrings.kindOne(l, kind)
                    : BrowseStrings.kindPlural(l, kind))
                .toLowerCase(),
          );
    return Semantics(
      liveRegion: true,
      child: StashButton(
        key: widget.buttonKey,
        label: label,
        variant: StashButtonVariant.filled,
        loading: _busy,
        loadingSemanticLabel: l.browseFilterCounting,
        onPressed: widget.onPressed,
      ),
    );
  }
}
