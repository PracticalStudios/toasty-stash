/// The search field on top of the Reels Filter window and its suggestions
/// (D253 Q1 A, Q6 A; mockup `mockups/decisions/reels-filter-prototype.html`).
///
/// * The field is Home's filled 40 dp pill with the search icon and the
///   hint "Search", and the clear cross while it has text.
/// * It finds titles, performers, studios, tags and groups at once:
///   "Title contains" first, then up to 4 names of each kind (12 in all),
///   in the window's kind order. Typing runs no list query: one small name
///   read per kind after the pause, ranked by name as Home ranks them
///   ([searchRanked]), each key tearing the older reads down (D88.8,
///   D92 Q1 A). No scene titles are scanned live (D92 Q2 C), so "Title
///   contains" shows no count.
/// * A tap on a suggestion adds it with its kind's current condition (or
///   takes it off again when it is already a filter); the text clears and
///   the keyboard stays.
/// * Enter adds the performer, studio, tag or group with exactly that
///   name, or else "Title contains"; Enter on an empty field closes the
///   keyboard (the window handles that one).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/criterion.dart' show IdLabel;
import '../../browse/model/browse_item.dart';
import '../../browse/state/browse_query.dart';
import '../../search/data/search_browse_source.dart';
import '../../search/domain/search_rank.dart';
import '../../search/state/search_state.dart'
    show
        SearchSuggestion,
        searchSuggestionDebounce,
        searchSuggestionLimit,
        searchSuggestionSize;
import '../../search/ui/search_screen.dart' show SearchScreen;
import '../../search/ui/search_suggestions.dart';
import '../domain/reels_picks.dart';
import 'reels_filter_labels.dart';

/// Home's search pill (`search_screen.dart` `_SearchPill`) with the search
/// icon in front (D253 Q6 A).
class ReelsFilterSearchPill extends StatelessWidget {
  const ReelsFilterSearchPill({
    super.key,
    required this.controller,
    required this.focus,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextStyle text =
        Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: Container(
        key: const ValueKey<String>('reels-filter-search-pill'),
        constraints: const BoxConstraints(minHeight: SearchScreen.pillHeight),
        decoration: BoxDecoration(
          // On the raised window Home's fill would not show.
          color: p.fill == p.raised ? p.fillStrong : p.fill,
          borderRadius: BorderRadius.circular(SearchScreen.pillHeight / 2),
        ),
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Row(
          children: <Widget>[
            Icon(Icons.search_rounded, size: 20, color: p.textMuted),
            const SizedBox(width: StashTokens.space2),
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (BuildContext context, _) => TextField(
                  key: const ValueKey<String>('reels-filter-search'),
                  controller: controller,
                  focusNode: focus,
                  textInputAction: TextInputAction.search,
                  style: text,
                  decoration: InputDecoration(
                    hintText: l.reelsFilterSearchHint,
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: StashTokens.space2,
                    ),
                    hintStyle: text.copyWith(color: p.textMuted),
                  ),
                  onSubmitted: onSubmitted,
                  // Enter adds and keeps the keyboard up.
                  onEditingComplete: () {},
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, _) => controller.text.isEmpty
                  ? const SizedBox(width: StashTokens.space2)
                  : StashIconButton(
                      key: const ValueKey<String>('reels-filter-search-clear'),
                      icon: Icons.close_rounded,
                      semanticLabel: l.searchClear,
                      variant: StashIconButtonVariant.muted,
                      onPressed: onClear,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One suggested name with its kind.
class ReelsSuggestion {
  const ReelsSuggestion(this.kind, this.item, this.row);

  final ReelsPickKind kind;
  final BrowseItem item;
  final SearchSuggestion row;

  IdLabel get pick => IdLabel(item.id, item.title);
}

/// The suggestions for the field's text: "Title contains" and the names.
class ReelsFilterSuggestions extends ConsumerStatefulWidget {
  const ReelsFilterSuggestions({
    super.key,
    required this.controller,
    required this.picks,
    required this.onTitle,
    required this.onPick,
  });

  final TextEditingController controller;
  final ReelsPicks picks;

  /// "Title contains" was tapped (or Enter found no name).
  final ValueChanged<String> onTitle;

  /// A name was tapped (or Enter matched it exactly).
  final void Function(ReelsPickKind kind, IdLabel item) onPick;

  @override
  ConsumerState<ReelsFilterSuggestions> createState() =>
      ReelsFilterSuggestionsState();
}

class ReelsFilterSuggestionsState
    extends ConsumerState<ReelsFilterSuggestions> {
  Timer? _debounce;

  /// The reads in flight; aborted on every key (D88.8).
  RequestAbortToken? _abort;

  /// Bumped on every key: answers of older texts are dropped.
  int _generation = 0;
  String _last = '';

  List<ReelsSuggestion> _rows = const <ReelsSuggestion>[];
  String _rowsFor = '';

  /// The read of [_pendingFor] that Enter waits for.
  Future<void>? _pending;
  String _pendingFor = '';

  @override
  void initState() {
    super.initState();
    _last = widget.controller.text.trim();
    widget.controller.addListener(_typed);
    if (_last.isNotEmpty) _schedule(_last);
  }

  @override
  void didUpdateWidget(ReelsFilterSuggestions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_typed);
      widget.controller.addListener(_typed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_typed);
    _debounce?.cancel();
    _abort?.abort();
    super.dispose();
  }

  void _typed() {
    final String q = widget.controller.text.trim();
    if (q == _last) return;
    _last = q;
    _debounce?.cancel();
    _abort?.abort();
    _generation++;
    _pending = null;
    if (q.isEmpty) {
      if (mounted) {
        setState(() {
          _rows = const <ReelsSuggestion>[];
          _rowsFor = '';
        });
      }
      return;
    }
    _schedule(q);
    // "Title contains" follows the text at once, and rows for the older
    // text that no longer match drop now (Home, review r1 #2), before
    // the read for the new text answers (or when there is no session).
    if (mounted) setState(() {});
  }

  void _schedule(String q) {
    final int gen = _generation;
    _debounce = Timer(searchSuggestionDebounce, () => _start(q, gen));
  }

  Future<void> _start(String q, int gen) {
    _pendingFor = q;
    return _pending = _lookup(q, gen);
  }

  /// One small page of each kind's names for [q].
  Future<void> _lookup(String q, int gen) async {
    final BrowseSource? src = ref.read(searchBrowseSourceProvider);
    if (src == null) return;
    final RequestAbortToken cancel = _abort = RequestAbortToken();
    final List<List<ReelsSuggestion>> lists = await Future.wait(
      <Future<List<ReelsSuggestion>>>[
        for (final ReelsPickKind k in ReelsPickKind.values)
          _lookupKind(src, k, q, cancel),
      ],
    );
    if (!mounted || gen != _generation || cancel.isAborted) return;
    if (widget.controller.text.trim() != q) return;
    setState(() {
      _rows = <ReelsSuggestion>[
        for (final List<ReelsSuggestion> l in lists) ...l,
      ].take(searchSuggestionLimit).toList(growable: false);
      _rowsFor = q;
    });
  }

  Future<List<ReelsSuggestion>> _lookupKind(
    BrowseSource src,
    ReelsPickKind kind,
    String q,
    RequestAbortToken cancel,
  ) async {
    final BrowseQuery bq = searchQueryFor(reelsPickBrowseKind(kind), q);
    final Result<BrowsePage> r = src is AbortableBrowseSource
        ? await src.listAbortable(
            bq.kind,
            page: 1,
            perPage: searchSuggestionSize,
            sort: bq.sort.sortKey,
            direction: bq.sort.direction.wire,
            q: q,
            cancel: cancel,
          )
        : await src.list(
            bq.kind,
            page: 1,
            perPage: searchSuggestionSize,
            sort: bq.sort.sortKey,
            direction: bq.sort.direction.wire,
            q: q,
          );
    final BrowsePage? page = r.valueOrNull;
    if (page == null) return const <ReelsSuggestion>[];
    final List<BrowseItem> ranked = searchRanked(page.items, q);
    return <ReelsSuggestion>[
      for (int i = 0; i < ranked.length; i++)
        ReelsSuggestion(
          kind,
          ranked[i],
          SearchSuggestion(
            item: ranked[i],
            query: bq,
            index: i,
            total: page.count,
          ),
        ),
    ];
  }

  /// Enter with [text]: the name that is exactly [text] (any case), once
  /// the names for it are known, else "Title contains". The field is left
  /// for the window to clear.
  Future<void> submit(String text) async {
    final String q = text.trim();
    if (q.isEmpty) return;
    if (_rowsFor != q) {
      _debounce?.cancel();
      if (_pendingFor != q || _pending == null) {
        _abort?.abort();
        _generation++;
        await _start(q, _generation);
      } else {
        await _pending;
      }
    }
    if (!mounted) return;
    final String key = q.toLowerCase();
    for (final ReelsSuggestion s
        in _rowsFor == q ? _rows : const <ReelsSuggestion>[]) {
      if (s.item.title.trim().toLowerCase() == key) {
        if (!widget.picks.has(s.kind, s.item.id)) {
          widget.onPick(s.kind, s.pick);
        }
        return;
      }
    }
    if (!widget.picks.hasTitle(q)) widget.onTitle(q);
  }

  /// " · excludes" after a kind's line while its condition is not
  /// "includes" (a tap joins that condition).
  String _condition(AppLocalizations l, ReelsMatch m) =>
      m == ReelsMatch.includes ? '' : ' · ${reelsMatchLabel(l, m)}';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String q = widget.controller.text.trim();
    if (q.isEmpty) return const SizedBox.shrink();
    final ReelsPicks picks = widget.picks;
    // Rows for older text stay up while the new ones are read, minus any
    // that no longer match (Home, review r1 #2).
    final List<ReelsSuggestion> rows = <ReelsSuggestion>[
      for (final ReelsSuggestion s in _rows)
        if (_rowsFor == q || searchSuggestionStillMatches(s.item.title, q)) s,
    ];
    final bool titleOn = picks.hasTitle(q);
    final String titleLine =
        l.browseCritTitle + _condition(l, picks.titleMatch);
    final String titleLabel = l.reelsFilterTitleContains(q);
    return Column(
      key: const ValueKey<String>('reels-filter-suggestions'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SearchPlainRow(
          key: const ValueKey<String>('reels-suggest-title'),
          icon: ReelsFilterIcons.title,
          label: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                titleLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                titleLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: p.textMuted),
              ),
            ],
          ),
          semanticLabel: titleOn
              ? l.reelsFilterPickedA11y('$titleLabel, $titleLine')
              : '$titleLabel, $titleLine',
          trailing: titleOn ? const _Tick() : const _NoTick(),
          onTap: () => widget.onTitle(q),
        ),
        for (final ReelsSuggestion s in rows)
          _row(context, l, s, q, picks.has(s.kind, s.item.id)),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l,
    ReelsSuggestion s,
    String q,
    bool on,
  ) {
    final String line =
        searchKindLine(l, s.item) + _condition(l, widget.picks.matchOf(s.kind));
    return SearchSuggestionRow(
      key: ValueKey<String>('reels-suggest-${s.kind.name}-${s.item.id}'),
      suggestion: s.row,
      query: q,
      line: line,
      semanticLabel: on
          ? l.reelsFilterPickedA11y('${s.item.title}, $line')
          : '${s.item.title}, $line',
      trailing: on ? const _Tick() : const _NoTick(),
      onTap: () => widget.onPick(s.kind, s.pick),
    );
  }
}

/// The accent tick of a suggestion that is already a filter.
class _Tick extends StatelessWidget {
  const _Tick();

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 14),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 18, color: c.onPrimary),
      ),
    );
  }
}

class _NoTick extends StatelessWidget {
  const _NoTick();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: StashTokens.gutterCompact);
}
