import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/auto_hide_bars.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../foryou/ui/foryou_card_feedback.dart';
import '../../home/ui/item_open.dart';
import '../../settings/prefs/app_preferences.dart';
import '../search_routes.dart';
import '../state/search_controller.dart';
import 'search_chips.dart';
import 'search_discover_view.dart';
import 'search_kind_list.dart';
import 'search_results.dart';
import 'search_states.dart' show SearchWaiting;
import 'search_suggestions.dart';
import 'search_top_result.dart' show searchScenesOfTitle;

/// Global search (P4.2, D87; `mockups/decisions/search-redesign.html`): a
/// filled 40 dp search pill (S15), then
/// * before typing: recent searches, "Search in", your performers, top
///   tags ([SearchDiscoverView]);
/// * while typing (D92 Q1 A): suggestions only — names and the scene titles
///   opened lately on this device — that open the item ([SearchSuggestions]);
///   no full search runs while typing;
/// * after Search (the keyboard's Search key, the "Search …" row, a recent
///   search or a suggestion): one reveal (D92 Q3 A), a skeleton in the
///   final shape and then the whole page at once, at most 1.2 s;
/// * results: the sticky kind chips (only kinds with results, D92 Q4 A;
///   they hide on scroll down and return on scroll up) over "All"
///   ([SearchResults]) or a kind's own list ([SearchKindList]), whose Sort
///   and Filter sit at the end of the chip row (D92 Q5 A).
///
/// Back unwinds a kind chip to "All" before leaving (D47). The keyboard is
/// never dismissed by search itself: it closes only on its own Search/Enter
/// key, the system Back gesture, or tapping a result that opens a page.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, required this.origin, this.initialQuery});

  final SearchOrigin origin;

  /// Words to search at once on opening (Browse's "Search everything for
  /// …", D140 Q3 B); null opens the page empty.
  final String? initialQuery;

  static const Key fieldKey = ValueKey<String>('search-field');

  /// The pill's height (S15).
  static const double pillHeight = StashTokens.buttonHeight;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with RestorationMixin {
  /// The words, whether they were searched and the kind chip, for a process
  /// restart (JSON; null until the page holds anything).
  final RestorableStringN _saved = RestorableStringN(null);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// The kind chips show (hidden while scrolling down).
  bool _chips = true;

  /// The kind picked when the body was last built (a switch between kinds
  /// is a cut, not a fade).
  BrowseKind? _prevScope;

  @override
  void initState() {
    super.initState();
    final String? q = widget.initialQuery;
    if (q != null && q.isNotEmpty) {
      _setField(q);
      // After the first frame: the search controller is a provider and
      // may not change while the tree builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _saved.value == null &&
            ref.read(searchControllerProvider).text != q) {
          _search(q);
        }
      });
    }
  }

  @override
  String? get restorationId => 'search';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_saved, 'search-state');
    final String? saved = _saved.value;
    if (saved == null || !initialRestore) return;
    final Map<String, Object?> v;
    try {
      v = jsonDecode(saved) as Map<String, Object?>;
    } on FormatException {
      return;
    }
    final String text = v['text'] as String? ?? '';
    _setField(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (v['searched'] == true) {
        _ctl.submit(text, remember: false);
      } else {
        _ctl.setText(text);
      }
      final BrowseKind? kind = BrowseKind.values.asNameMap()[v['kind']];
      if (kind != null) _ctl.setScope(kind);
    });
  }

  void _save(GlobalSearchState s) =>
      _saved.value = jsonEncode(<String, Object?>{
        'text': s.text,
        'searched': s.resultsForText,
        'kind': s.scope?.name,
      });

  @override
  void dispose() {
    _saved.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  GlobalSearchController get _ctl =>
      ref.read(searchControllerProvider.notifier);

  void _setField(String q) => _text.value = TextEditingValue(
    text: q,
    selection: TextSelection.collapsed(offset: q.length),
  );

  /// Runs the full search for [q] (the "Search …" row, a recent search).
  /// The keyboard is left alone; the field keeps focus.
  void _search(String q) {
    _setField(q);
    _ctl.submit(q);
  }

  /// The ↖ arrow: [q] goes in the field, typing continues (D87.3).
  void _fill(String q) {
    _setField(q);
    _ctl.setText(q);
    _focus.requestFocus();
  }

  /// A closest name's ↖ on the no-results page searches it.
  void _fillAndSearch(String q) => _search(q);

  void _clear() {
    _text.clear();
    _ctl.setText('');
    _focus.requestFocus();
  }

  void _scope(BrowseKind? kind) {
    setState(() => _chips = true);
    _ctl.setScope(kind);
  }

  /// "Scenes with X · All N": her scenes as a list inside search.
  void _topScenes() {
    setState(() => _chips = true);
    _ctl.setScope(BrowseKind.scene, topScenes: true);
  }

  /// A suggestion opens the item itself (D87.3 A): a page, a playing
  /// scene, a gallery's images.
  void _openSuggestion(SearchSuggestion s) {
    _focus.unfocus();
    _ctl.openedSuggestion(s.title);
    ItemOpen.tap(
      context,
      ref,
      ItemInList(item: s.item, query: s.query, index: s.index, total: s.total),
      widget.origin.stack,
    );
  }

  /// A picture or chip before typing opens its page.
  void _openItem(BrowseItem item) {
    _focus.unfocus();
    ItemOpen.details(
      ref,
      ItemInList(
        item: item,
        query: searchQueryFor(item.kind, ''),
        index: 0,
        total: 1,
      ),
      widget.origin.stack,
    );
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    // The chips hide once the list moved down past their height and come
    // back on any move up (D80.2; review r2 P3-1: on the first drag).
    if (n is ScrollUpdateNotification) {
      final double d = n.scrollDelta ?? 0;
      bool show = _chips;
      if (d > 0 && n.metrics.pixels > StashTokens.minTouchTarget) show = false;
      if (d < 0) show = true;
      if (show != _chips) setState(() => _chips = show);
    }
    return false;
  }

  // D39: the bottom bar auto-hides on this screen too.
  @override
  Widget build(BuildContext context) =>
      AutoHideBarsRegion(reserveBar: true, child: _page(context));

  Widget _page(BuildContext context) {
    final GlobalSearchState s = ref.watch(searchControllerProvider);
    ref.listen(
      searchControllerProvider,
      (_, GlobalSearchState next) => _save(next),
    );
    final int minChars = ref.watch(
      searchPreferencesProvider.select((SearchPreferences p) => p.minChars),
    );
    final bool short = s.text.trim().length < minChars;
    final bool showingResults = !short && s.resultsForText;
    final Widget body;
    if (short && s.scope == null) {
      body = SearchDiscoverView(
        text: s.text,
        onSearch: _search,
        onFill: _fill,
        onScope: _scope,
        onOpen: _openItem,
      );
    } else if (!short && !showingResults) {
      body = SearchSuggestions(
        state: s,
        onSearch: _search,
        onFill: _fill,
        onOpen: _openSuggestion,
      );
    } else {
      final BrowseKind? scope = s.scope;
      // D92 Q3 A: until the reveal the page is a skeleton in its final
      // shape; it also stays while nothing is found and reads are still on
      // their way, so the swap happens once.
      final bool skeleton =
          scope == null &&
          !short &&
          (!s.revealed || (!s.anyFound && s.loading));
      final bool scopeChanged = scope != _prevScope;
      _prevScope = scope;
      final BrowseQuery? kindQuery = scope == null
          ? null
          : (short ? searchQueryFor(scope, '') : s.scopeQuery);
      // D92 Q5 A: Sort and Filter join the chip row of a kind's list.
      final Widget? barEnd = kindQuery == null
          ? null
          : SearchKindBarEnd(
              list: searchKindListId(kindQuery, widget.origin),
              onOpened: _ctl.remember,
            );
      // D85.5: the placeholders of a result set stay for that search only
      // (a new query, a new surface) and for the visit (popping the screen).
      // The key sits here, below the search field, so a query change resets
      // the folds without remounting the field and its IME connection (D88.2).
      body = ForYouFoldSurface(
        key: ValueKey<String>('search-folds-${s.text}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ClipRect(
              child: AnimatedAlign(
                duration: StashMotion.of(context, StashTokens.durFade),
                curve: StashTokens.easeEmphasized,
                alignment: Alignment.topCenter,
                heightFactor: _chips ? 1 : 0,
                child: SearchKindChips(
                  state: s,
                  onPick: _scope,
                  gutter: searchGutter(MediaQuery.sizeOf(context).width),
                  trailing: barEnd,
                ),
              ),
            ),
            Expanded(
              // D172: the skeleton stays until the revealed page's visible
              // pictures are in (at most 0.5 s more), then the page fades
              // in over it as a unit (D92's 200 ms); a kind chip switch between
              // shown pages stays a cut (D91.5, review F6).
              child: LoadReveal(
                key: const ValueKey<String>('search-page-reveal'),
                animate: !scopeChanged,
                // The D92 reveal already waited up to 1.2 s; the picture
                // hold must not stack on it (total <= 1.2 s + the fade).
                totalCap: searchRevealAfter,
                fadeDuration: searchRevealFade,
                placeholder: SearchWaiting(
                  key: const ValueKey<String>('search-page-skeleton'),
                  stalled: s.stalled,
                  onRetry: _ctl.retryAll,
                ),
                child: skeleton
                    ? null
                    : scope == null
                    ? SearchResults(
                        key: const ValueKey<String>('search-page-results'),
                        state: s,
                        origin: widget.origin,
                        onScope: _scope,
                        onFill: _fillAndSearch,
                        onTopScenes: _topScenes,
                      )
                    : SearchKindList(
                        key: ValueKey<String>('search-page-kind-${scope.name}'),
                        query: kindQuery!,
                        title: !short && s.scopeTop && s.top != null
                            ? searchScenesOfTitle(
                                AppLocalizations.of(context),
                                s.top!.item,
                              )
                            : null,
                        origin: widget.origin,
                        onOpened: _ctl.remember,
                      ),
              ),
            ),
          ],
        ),
      );
    }
    return PopScope<Object?>(
      canPop: s.scope == null,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _scope(null);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            key: const ValueKey<String>('search-close'),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          titleSpacing: 0,
          // Tablet: the field is at most as wide as the suggestion list
          // (720 dp) and sits on the window's centre line (review r1 #7).
          // The empty end is the leading's own width, so the title area is
          // symmetric and the capped pill lands centred.
          title: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: StashTokens.roomyContentWidth,
              ),
              child: _SearchPill(
                controller: _text,
                focus: _focus,
                showClear: s.text.isNotEmpty,
                onChanged: _ctl.setText,
                onSubmitted: _search,
                onClear: _clear,
              ),
            ),
          ),
          actions: const <Widget>[SizedBox(width: kToolbarHeight)],
        ),
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: body,
        ),
      ),
    );
  }
}

/// The filled 40 dp search pill (S15): the field, and ✕ while it has text.
class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.controller,
    required this.focus,
    required this.showClear,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool showClear;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextStyle text =
        Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
    return Container(
      key: const ValueKey<String>('search-pill'),
      constraints: const BoxConstraints(minHeight: SearchScreen.pillHeight),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(SearchScreen.pillHeight / 2),
      ),
      padding: const EdgeInsetsDirectional.only(start: StashTokens.space4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              key: SearchScreen.fieldKey,
              controller: controller,
              focusNode: focus,
              autofocus: true,
              textInputAction: TextInputAction.search,
              style: text,
              decoration: InputDecoration(
                hintText: l.searchHintLibrary,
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
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
          ),
          if (showClear)
            StashIconButton(
              key: const ValueKey<String>('search-clear'),
              icon: Icons.close_rounded,
              semanticLabel: l.searchClear,
              variant: StashIconButtonVariant.muted,
              small: true,
              onPressed: onClear,
            )
          else
            const SizedBox(width: StashTokens.space2),
        ],
      ),
    );
  }
}
