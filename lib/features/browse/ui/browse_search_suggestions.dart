/// Suggestions under the Browse search field (D102.5 A, the Tags/studios
/// decision page's Q5 A): typing runs no list query — only a light name
/// read of this list's kind (a small page, ranked by name), and each key
/// tears the older read down ([RequestAbortToken], as search does). Enter
/// or the first row filters the list with the typed words; tapping a name
/// row filters it with that name; the ↖ arrow puts the name in the field
/// without searching. The last row, "Search everything for …", opens the
/// whole library's search with the typed words (D140 Q3 B; it was the
/// header's "More" › Search everything). The list query runs once, on apply, keeping the
/// list's criteria and sort. The keyboard is never closed here (D88.2).
///
/// Once the field holds the list's own applied query there is nothing left
/// to suggest, and the panel shows that last row alone: "Search
/// everything" has to stay reachable once the words are applied, without
/// editing the text first (D140 review P3-1).
///
/// The names are those of the list's own kind, so a Scenes list suggests
/// titles, a Performers list performer names, a Tags list tag names; the
/// owner's "give priority to titles and performer names, tags last" holds
/// by construction (each list suggests only names that can match it).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../search/data/search_browse_source.dart';
import '../../search/domain/search_rank.dart';
import '../../search/state/search_state.dart'
    show SearchSuggestion, searchSuggestionDebounce, searchSuggestionSize;
import '../../search/ui/search_suggestions.dart';
import '../data/browse_source.dart';
import '../model/browse_item.dart';
import '../state/browse_controller.dart';
import '../state/browse_query.dart';
import 'browse_strings.dart';

/// Key of the panel, and of its rows: `browse-suggest-submit` (the
/// "Filter …" row), `browse-suggestion-<kind>-<id>` and
/// `browse-suggest-everything` (the last row, D140 Q3 B). The rows' ↖
/// arrows keep Home's `search-fill-<kind>-<id>` key (the shared row
/// widget owns it).
const Key browseSuggestionsKey = ValueKey<String>('browse-suggestions');

/// The panel under the field while it has focus and there is text to act
/// on: the name rows while the typed text is not the list's own query yet,
/// and "Search everything" alone once it is (D140 review P3-1). Renders
/// nothing otherwise.
class BrowseSearchSuggestions extends ConsumerStatefulWidget {
  const BrowseSearchSuggestions({
    super.key,
    required this.list,
    required this.controller,
    required this.focusNode,
    required this.onApply,
    this.onSearchEverything,
  });

  /// The list whose kind is suggested and whose query text decides
  /// whether the panel is still needed.
  final BrowseListId list;

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Filters the list with [text] (Enter, the first row, a name row).
  final ValueChanged<String> onApply;

  /// Opens the whole library's search for the typed words (the last row,
  /// D140 Q3 B); null shows no such row.
  final ValueChanged<String>? onSearchEverything;

  @override
  ConsumerState<BrowseSearchSuggestions> createState() =>
      _BrowseSearchSuggestionsState();
}

class _BrowseSearchSuggestionsState
    extends ConsumerState<BrowseSearchSuggestions> {
  Timer? _debounce;

  /// The suggestion read in flight; aborted on every key (D88.8).
  RequestAbortToken? _abort;

  /// Bumped on every key and apply: answers of older texts are dropped.
  int _generation = 0;

  /// The trimmed text the last listener pass saw, so selection changes
  /// and our own rewrites of the field are no-ops.
  String _last = '';

  List<SearchSuggestion> _rows = const <SearchSuggestion>[];
  String _rowsFor = '';

  @override
  void initState() {
    super.initState();
    _last = widget.controller.text.trim();
    widget.controller.addListener(_typed);
    widget.focusNode.addListener(_focusChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_typed);
    widget.focusNode.removeListener(_focusChanged);
    _debounce?.cancel();
    _abort?.abort();
    super.dispose();
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  /// A key: nothing runs yet. The round for the older text is torn down
  /// and one small name read follows after the pause (D92 Q1 A).
  void _typed() {
    final String q = widget.controller.text.trim();
    if (q == _last) return;
    _last = q;
    _debounce?.cancel();
    _abort?.abort();
    _generation++;
    if (mounted && q.isEmpty) {
      setState(() {
        _rows = const <SearchSuggestion>[];
        _rowsFor = '';
      });
    }
    if (q.isEmpty) return;
    // Text that changed while the field has no focus was not typed: a
    // saved filter or a chip set it. The list already answers for it, so
    // no name read runs (it would be one more list call with no criteria).
    if (!widget.focusNode.hasFocus) {
      if (mounted && _rows.isNotEmpty) {
        setState(() {
          _rows = const <SearchSuggestion>[];
          _rowsFor = '';
        });
      }
      return;
    }
    _debounce = Timer(searchSuggestionDebounce, () => _lookup(q, _generation));
  }

  /// One small page of the kind's own names for [q] (no filter: the
  /// list's criteria are ignored so a hidden name can still be found).
  Future<void> _lookup(String q, int gen) async {
    final BrowseSource? src = ref.read(searchBrowseSourceProvider);
    if (src == null) return;
    final RequestAbortToken cancel = _abort = RequestAbortToken();
    final BrowseQuery bq = searchQueryFor(widget.list.kind, q);
    final Result<BrowsePage> r = src is AbortableBrowseSource
        ? await src.listAbortable(
            widget.list.kind,
            page: 1,
            perPage: searchSuggestionSize,
            sort: bq.sort.sortKey,
            direction: bq.sort.direction.wire,
            q: q,
            cancel: cancel,
          )
        : await src.list(
            widget.list.kind,
            page: 1,
            perPage: searchSuggestionSize,
            sort: bq.sort.sortKey,
            direction: bq.sort.direction.wire,
            q: q,
          );
    if (!mounted || gen != _generation || cancel.isAborted) return;
    if (widget.controller.text.trim() != q) return;
    final BrowsePage? page = r.valueOrNull;
    final List<BrowseItem> ranked = searchRanked(
      page?.items ?? const <BrowseItem>[],
      q,
    );
    setState(() {
      _rows = <SearchSuggestion>[
        for (int i = 0; i < ranked.length; i++)
          SearchSuggestion(
            item: ranked[i],
            query: bq,
            index: i,
            total: page?.count ?? ranked.length,
          ),
      ];
      _rowsFor = q;
    });
  }

  /// Filters the list with [text] now (the first row, a name row): one
  /// list query, the list's criteria and sort kept; the field and the
  /// keyboard are left as they are (D88.2).
  void _apply(String text) {
    final String q = text.trim();
    _debounce?.cancel();
    _abort?.abort();
    _generation++;
    _last = q;
    if (widget.controller.text != q) {
      widget.controller.value = TextEditingValue(
        text: q,
        selection: TextSelection.collapsed(offset: q.length),
      );
    }
    setState(() {
      _rows = const <SearchSuggestion>[];
      _rowsFor = '';
    });
    widget.onApply(q);
  }

  /// The ↖ arrow: the name goes in the field, no search yet.
  void _fill(String text) {
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String q = widget.controller.text.trim();
    // The list's own query already holds this text (an applied search):
    // nothing left to suggest.
    final String applied = ref.watch(
      browseListProvider(widget.list)
          .select((BrowseListState s) => s.query.trimmedQ ?? ''),
    );
    if (q.isEmpty || !widget.focusNode.hasFocus) return const SizedBox.shrink();
    // The list's own query already holds this text, so there is nothing
    // left to suggest — the name rows would only repeat what the list
    // already shows. "Search everything" still shows, alone: the applied
    // text is exactly when the whole library is the useful next step, and
    // before D140 ⋮ › Search everything was one tap away from here.
    final bool appliedNow = q == applied;
    final ValueChanged<String>? go = widget.onSearchEverything;
    if (appliedNow && go == null) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final List<SearchSuggestion> rows = appliedNow || _rowsFor != q
        ? const <SearchSuggestion>[]
        : _rows;
    final String label = l.browseSearchFilterRow(
      BrowseStrings.kindPlural(l, widget.list.kind).toLowerCase(),
      q,
    );
    final String everything = l.browseSearchEverythingRow(q);
    return Material(
      key: browseSuggestionsKey,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.outlineVariant)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!appliedNow)
              SearchPlainRow(
                key: const ValueKey<String>('browse-suggest-submit'),
                icon: Icons.search_rounded,
                label: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                semanticLabel: label,
                onTap: () => _apply(q),
              ),
            for (final SearchSuggestion s in rows)
              SearchSuggestionRow(
                key: ValueKey<String>(
                  'browse-suggestion-${s.kind.segment}-${s.id}',
                ),
                suggestion: s,
                query: q,
                onTap: () => _apply(s.title),
                onFill: () => _fill(s.title),
              ),
            if (go != null)
              SearchPlainRow(
                key: const ValueKey<String>('browse-suggest-everything'),
                icon: Icons.manage_search_rounded,
                label: Text(
                  everything,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                semanticLabel: everything,
                onTap: () => go(q),
              ),
          ],
        ),
      ),
    );
  }
}
