import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/graphql/request_abort.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/browse_source.dart';
import '../domain/criterion.dart';
import '../domain/filter_entity.dart';

part 'criterion_id_picker_picked.dart';

/// Reads page [page] (from 1) of the names matching [q] for an [IdPicker]
/// that does not list a server entity (the Reels saved-filter list).
typedef IdPickerLoader = Future<Result<LookupPage>> Function(
  String q, {
  required int page,
  RequestAbortToken? cancel,
});

/// Name search + multi-select over the server (tags, performers, studios,
/// groups, galleries, scenes). Selected items show as removable chips.
///
/// The names come page by page ([lookupPageOf]): the list builds only
/// the rows near the screen and reads the next page as its end comes
/// near, so it reaches every name of a library of any size. A search is
/// answered by the server. Kept per loaded row: its id and its name (two
/// short strings, about 0.15 KB; 10,000 rows about 1.5 MB, 50,000 about
/// 7 MB), nothing else.
class IdPicker extends ConsumerStatefulWidget {
  const IdPicker({
    super.key,
    required this.target,
    required this.selected,
    required this.onChanged,
    this.maxListHeight,
    this.sliver = false,
    this.loader,
    this.rowBuilder,
    this.pickRowBuilder,
    this.showPicked = true,
    this.showSearch = true,
    this.sceneCounts = false,
    this.pickedBelowSearch = false,
    this.loadingPlaceholder,
    this.emptyText,
    this.countLabel,
    this.tapAllowed,
  }) : assert(!sliver || maxListHeight == null);

  final FilterEntity target;
  final List<IdLabel> selected;
  final VoidCallback onChanged;

  /// Inline mode: the result list scrolls inside this height instead of
  /// growing with the page.
  final double? maxListHeight;

  /// Builds a sliver (the picked chips, the search box, then the lazy
  /// result rows) for a page that scrolls the picker with its own
  /// content in one `CustomScrollView`, instead of a box with its own
  /// scrolling list.
  final bool sliver;

  /// Reads the pages instead of the server's name search of [target]
  /// (which is then not used). The paging, the search box, the loading,
  /// error and no-results looks are the same.
  final IdPickerLoader? loader;

  /// Builds a result row instead of the tick row; the row handles its
  /// own taps and [selected] is left alone.
  final Widget Function(BuildContext context, IdLabel item)? rowBuilder;

  /// Builds the look of a tick row instead of the checkbox row (the
  /// Reels picker's round initial and tick). The picker still does the
  /// picking: `onToggle` ticks or unticks the item as a tap on the
  /// checkbox row does.
  final Widget Function(
    BuildContext context,
    IdLabel item,
    bool picked,
    VoidCallback onToggle,
  )?
  pickRowBuilder;

  /// Show the picked names as removable chips above the search box.
  final bool showPicked;

  /// Show the search box. Off for a short list that is read whole (the
  /// Reels Filter window's saved filters, D253 prototype); the rows and
  /// their states are the same.
  final bool showSearch;

  /// Ask the server for each row's scene count in the same answer
  /// ([PickerIdLabel.sceneCount]), for a row that shows it (the Reels
  /// Filter window, D253). Browse's pickers leave it off: the server
  /// counts scenes for every row.
  final bool sceneCounts;

  /// Put the picked chips under the search box and the count line (the
  /// Reels picker: the search box stays at the top of the page and the
  /// rows stay on it however many are picked). They show at most
  /// [pickedBelowLines] lines, then "+N more" for the rest, which shows
  /// them all in place. The chips have no scroll view of their own, so a
  /// drag on them scrolls the page. Otherwise the chips sit above the
  /// search box, all shown.
  final bool pickedBelowSearch;

  /// Lines of chips shown at once with [pickedBelowSearch], before
  /// "+N more".
  static const int pickedBelowLines = 2;

  /// Shown instead of the spinner while the first page is on the way
  /// (rows shaped like the real ones, so nothing jumps when they come).
  final Widget? loadingPlaceholder;

  /// Shown instead of the no-results text when nothing is typed and the
  /// list is empty.
  final String? emptyText;

  /// A line under the search box for a page that knows its
  /// [LookupPage.total]: the text for that total and the search it
  /// answers. The line keeps its height while the first page loads.
  final String Function(int total, String query)? countLabel;

  /// Asked at each tap on a tick row, a picked chip's cross or Retry: a
  /// tap is dropped while it answers false (the Reels picker drops the
  /// taps of a multi-finger gesture). Null lets every tap through.
  final bool Function()? tapAllowed;

  /// The next page is asked for when a row this close to the end of the
  /// loaded rows is built: one page ahead, so a fast fling does not run
  /// into the end of the loaded rows while the page is read.
  static const int loadAheadRows = LookupPage.pageSize;

  @override
  ConsumerState<IdPicker> createState() => IdPickerState();
}

class IdPickerState extends ConsumerState<IdPicker> {
  final TextEditingController _q = TextEditingController();
  Timer? _debounce;

  /// Null until the first page of the current search answers.
  Result<void>? _first;

  /// The loaded rows of the current search, in server order.
  List<IdLabel> _rows = <IdLabel>[];

  /// Ids of [_rows]: a name the server moved onto a later page while the
  /// pages were being read is shown once.
  Set<String> _rowIds = <String>{};

  /// The search [_rows] answer, and the pages of it loaded so far.
  String _rowsQuery = '';
  int _pages = 0;

  /// [LookupPage.total] of the first page of [_rows].
  int? _total;
  bool _hasMore = false;
  bool _loadingMore = false;
  Failure? _moreFailure;
  bool _moreScheduled = false;

  /// The newest search asked for.
  String _pendingQuery = '';

  /// The first page of the newest search is on the way: the shown rows
  /// stay up and read no further page, whatever the two search texts are
  /// (a search typed and deleted again asks for the text the shown rows
  /// answer, and so does the same search on another server session).
  bool _firstInFlight = false;

  /// Bumped by every new search: an answer of an older search (first or
  /// later page) is dropped.
  int _request = 0;
  RequestAbortToken? _cancel;

  /// The source the current search was sent to. A later page is read
  /// from the same one only (the session can change under an open
  /// picker).
  BrowseSource? _source;

  /// Sliver mode: rows were shown at least once (the state that replaces
  /// them fades in; the page's first spinner does not).
  bool _hadContent = false;

  /// Sliver mode: the page's scroll position, watched for the start of a
  /// scroll (the quiet retry of a page the server did not answer).
  ScrollPosition? _hostPosition;

  /// Box mode: the scrolling list that draws [_rows] (set by its rows).
  ScrollableState? _list;

  /// Sliver mode: finds the search box in the page.
  final GlobalKey _searchField = GlobalKey();

  /// [IdPicker.pickedBelowSearch]: every pick is shown ("+N more" pressed)
  /// rather than [IdPicker.pickedBelowLines] lines. Starts folded: a kind
  /// switch makes a new picker (its key is the kind) and a closed page
  /// disposes this one.
  bool _pickedAll = false;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollPosition? now = widget.sliver
        ? Scrollable.maybeOf(context)?.position
        : null;
    if (identical(now, _hostPosition)) return;
    _hostPosition?.isScrollingNotifier.removeListener(_hostScrollChanged);
    _hostPosition = now;
    now?.isScrollingNotifier.addListener(_hostScrollChanged);
  }

  @override
  void dispose() {
    _hostPosition?.isScrollingNotifier.removeListener(_hostScrollChanged);
    _debounce?.cancel();
    _cancel?.abort();
    _q.dispose();
    super.dispose();
  }

  void _hostScrollChanged() {
    if (_hostPosition?.isScrollingNotifier.value ?? false) _scrollStarted();
  }

  /// A later page that failed because the server could not be reached, or
  /// because the request was cancelled (the session went away): no note
  /// (D57.7-8), the page is asked for again by the next scroll.
  bool get _quietFailure {
    final Failure? f = _moreFailure;
    return f != null && (isConnectivityFailure(f) || f is CancelledFailure);
  }

  /// A scroll began: one more try for a quietly failed page, at most one
  /// per scroll. After the current call: a scroll can begin during
  /// layout, where no state may change.
  void _scrollStarted() {
    if (!_quietFailure) return;
    scheduleMicrotask(() {
      if (mounted && _quietFailure && !_loadingMore) _loadMore();
    });
  }

  bool get _superseded => _first != null && _firstInFlight;

  /// The shown rows are about to be replaced by the first page of another
  /// search or another server: the new ones are read from their first
  /// name. Moved before the frame that draws them, so nothing jumps on
  /// screen; a fling of the old rows ends here.
  ///
  /// Box mode: the list goes to its top. Sliver mode: the page is not the
  /// picker's to send to its top (that would take the search box away
  /// from where the user is typing). Only when the whole search box is
  /// scrolled off above the screen does the page move, and only as far as
  /// puts the box at the top edge, where the first rows follow it (after
  /// the count line and, with [IdPicker.pickedBelowSearch], the chips,
  /// folded or expanded). A box on screen, or partly on it, already has
  /// the first rows below it and stays where it is.
  void _toFirstRow() {
    if (!widget.sliver) {
      final ScrollableState? list = _list;
      if (list != null && list.mounted && list.position.pixels > 0) {
        list.position.jumpTo(0);
      }
      return;
    }
    final ScrollPosition? host = _hostPosition;
    final RenderPadding? box = _searchField.currentContext
        ?.findAncestorRenderObjectOfType<RenderPadding>();
    if (host == null ||
        !host.hasPixels ||
        !host.hasContentDimensions ||
        box == null ||
        !box.attached ||
        !box.hasSize) {
      return;
    }
    final RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(
      box,
    );
    if (viewport == null) return;
    final double boxAtTop = viewport
        .getOffsetToReveal(box, 0)
        .offset
        .clamp(host.minScrollExtent, host.maxScrollExtent);
    if (host.pixels >= boxAtTop + box.size.height) host.jumpTo(boxAtTop);
  }

  /// Reads the first page again with the text in the search box (the
  /// list behind [IdPicker.loader] changed). The rows stay up meanwhile.
  void reload() => _search(_q.text);

  /// The server the names come from now; null with [IdPicker.loader]
  /// (its pages do not come from a server) and when there is none.
  BrowseSource? get _sourceNow =>
      widget.loader == null ? ref.read(browseSourceProvider) : null;

  /// Page [page] of [q]: from [IdPicker.loader] when there is one, else
  /// the server's name search; null when there is no server to ask.
  Future<Result<LookupPage>>? _read(
    String q,
    int page,
    RequestAbortToken? cancel,
  ) {
    final IdPickerLoader? loader = widget.loader;
    if (loader != null) return loader(q, page: page, cancel: cancel);
    final BrowseSource? src = _sourceNow;
    if (src == null) return null;
    if (widget.sceneCounts && src is SceneCountLookupSource) {
      return src.lookupPageWithSceneCounts(
        widget.target,
        q,
        page: page,
        cancel: cancel,
      );
    }
    return lookupPageOf(src, widget.target, q, page: page, cancel: cancel);
  }

  Future<void> _search(String q) async {
    final BrowseSource? src = _sourceNow;
    if (widget.loader == null && src == null) return;
    final int id = ++_request;
    _source = src;
    _cancel?.abort();
    final RequestAbortToken cancel = _cancel = RequestAbortToken();
    // The rows of the search before this one read no further page.
    void supersede() {
      _pendingQuery = q;
      _firstInFlight = true;
      _loadingMore = false;
      _moreFailure = null;
    }

    // Nothing is shown yet on the first search (from initState).
    _first == null ? supersede() : setState(supersede);
    final Future<Result<LookupPage>>? read = _read(q, 1, cancel);
    if (read == null) return;
    final Result<LookupPage> r = await read;
    if (!mounted || id != _request) return;
    // Box mode: only a list that stays (rows replace rows); one that
    // fades out for an error or "no results" keeps its place meanwhile.
    final bool rowsNext = r.valueOrNull?.items.isNotEmpty ?? false;
    if (_phase == 'content' && (widget.sliver || rowsNext)) _toFirstRow();
    setState(() {
      _firstInFlight = false;
      _rowsQuery = q;
      switch (r) {
        case Ok<LookupPage>(:final LookupPage value):
          _first = const Ok<void>(null);
          _rows = List<IdLabel>.of(value.items);
          _rowIds = <String>{for (final IdLabel i in _rows) i.id};
          _pages = 1;
          _hasMore = value.hasMore;
          _total = value.total;
        case Err<LookupPage>(:final Failure failure):
          _first = Err<void>(failure);
          _rows = <IdLabel>[];
          _rowIds = <String>{};
          _pages = 0;
          _hasMore = false;
          _total = null;
      }
    });
  }

  /// Reads the next page of the current search (also the retry of a
  /// failed page).
  Future<void> _loadMore() async {
    if (!mounted) return;
    if (!identical(_sourceNow, _source)) {
      // Another server session since the search: its page 1, never its
      // next page under these rows.
      unawaited(_search(_pendingQuery));
      return;
    }
    if (!_hasMore || _loadingMore || _superseded || _first is! Ok<void>) {
      return;
    }
    final Future<Result<LookupPage>>? read = _read(
      _rowsQuery,
      _pages + 1,
      _cancel,
    );
    if (read == null) return;
    final int id = _request;
    // The page is for these rows only (a new search replaces the list).
    final List<IdLabel> rows = _rows;
    setState(() {
      _loadingMore = true;
      _moreFailure = null;
    });
    final Result<LookupPage> r = await read;
    if (!mounted || id != _request || !identical(rows, _rows)) return;
    setState(() {
      _loadingMore = false;
      switch (r) {
        case Ok<LookupPage>(:final LookupPage value):
          for (final IdLabel i in value.items) {
            if (_rowIds.add(i.id)) _rows.add(i);
          }
          _pages++;
          _hasMore = value.hasMore;
        case Err<LookupPage>(:final Failure failure):
          _moreFailure = failure;
      }
    });
  }

  /// A row near the end of the loaded rows was built: read the next page
  /// after this frame (a build may not change state).
  void _nearEnd() {
    if (_moreScheduled || !_hasMore || _loadingMore || _moreFailure != null) {
      return;
    }
    _moreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _moreScheduled = false;
      if (mounted && _moreFailure == null) _loadMore();
    });
  }

  bool get _tapAllowed => widget.tapAllowed?.call() ?? true;

  /// Retry of a failed first page.
  void _retry() {
    if (_tapAllowed) _search(_q.text);
  }

  /// Retry of a failed later page.
  void _retryMore() {
    if (_tapAllowed) _loadMore();
  }

  void _toggle(IdLabel item) {
    if (!_tapAllowed) return;
    final int i = widget.selected.indexWhere((IdLabel s) => s.id == item.id);
    setState(() {
      if (i >= 0) {
        widget.selected.removeAt(i);
      } else {
        widget.selected.add(item);
      }
    });
    widget.onChanged();
  }

  /// Folds or unfolds the picked chips (setState lives here: the chips'
  /// part file is an extension, which may not call it).
  void _showAllPicked(bool all) => setState(() => _pickedAll = all);

  /// The search box.
  Widget _searchBox(AppLocalizations l) => Padding(
    key: const ValueKey<String>('picker-search-box'),
    padding: const EdgeInsets.symmetric(
      horizontal: StashTokens.space4,
      vertical: StashTokens.space2,
    ),
    child: KeyedSubtree(
      key: _searchField,
      child: TextField(
        key: const ValueKey<String>('picker-search'),
        controller: _q,
        decoration: InputDecoration(
          hintText: l.browseSearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
        ),
        inputFormatters: <TextInputFormatter>[
          LengthLimitingTextInputFormatter(200),
        ],
        onChanged: (String v) {
          _debounce?.cancel();
          _debounce = Timer(
            const Duration(milliseconds: 250),
            () => _search(v),
          );
        },
      ),
    ),
  );

  /// The count line of a page that knows its total.
  List<Widget> _count() => <Widget>[
    if (widget.countLabel case final String Function(int, String) count)
      Padding(
        key: const ValueKey<String>('picker-count'),
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4 + StashTokens.space1,
        ),
        child: Text(
          // Empty until the total is known: the line keeps its height.
          _total == null ? '' : count(_total!, _rowsQuery),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: StashPalette.of(context).textTertiary),
        ),
      ),
  ];

  /// What sits over the search box, and what sits between it and the
  /// rows.
  List<Widget> _aboveSearch(AppLocalizations l) =>
      widget.pickedBelowSearch ? const <Widget>[] : _picked(l);

  List<Widget> _belowSearch(AppLocalizations l) => <Widget>[
    ..._count(),
    if (widget.pickedBelowSearch) ..._picked(l),
  ];

  String get _phase => switch (_first) {
    null => 'loading',
    Err<void>() => 'error',
    Ok<void>() when _rows.isEmpty => 'empty',
    Ok<void>() => 'content',
  };

  /// The loading, error or no-results look (never the rows).
  Widget _state(AppLocalizations l, StashPalette p) => switch (_first) {
    null =>
      widget.loadingPlaceholder ??
          const Padding(
            padding: EdgeInsets.all(StashTokens.space4),
            child: Center(child: StashSpinner()),
          ),
    Err<void>(:final Failure failure) when isAuthRecoveryFailure(failure) =>
      AuthRecoveryBlock(failure: failure, compact: true),
    Err<void>() => StateBlock(
      kind: StateBlockKind.error,
      title: l.browseEditorLookupFailed,
      compact: true,
      actionLabel: l.browseRetry,
      onAction: _retry,
    ),
    Ok<void>() => Padding(
      padding: const EdgeInsets.all(StashTokens.space4),
      child: Text(
        _rowsQuery.trim().isEmpty
            ? widget.emptyText ?? l.browseEditorNoResults
            : l.browseEditorNoResults,
        style: TextStyle(color: p.textMuted),
      ),
    ),
  };

  /// A row after the last loaded one while the server holds more: the
  /// next page loading, or its failure (Retry, or a blank row for a quiet
  /// failure). Absent at the real end of the names, where the list
  /// simply ends.
  bool get _hasFooter =>
      !_superseded && (_hasMore || _loadingMore || _moreFailure != null);

  int get _rowCount => _rows.length + (_hasFooter ? 1 : 0);

  /// Builds the rows of the list as it is now. The builder keeps these
  /// rows: a list that is fading out (D182, box mode) after a newer
  /// answer replaced [_rows] still draws the rows it had.
  NullableIndexedWidgetBuilder _rowBuilder() {
    final List<IdLabel> rows = _rows;
    return (BuildContext context, int i) {
      final bool current = identical(rows, _rows);
      if (current && !widget.sliver) {
        _list = context.findAncestorStateOfType<ScrollableState>();
      }
      // Also while a first page is on the way: no page is read then, but
      // a server session that changed since is noticed ([_loadMore]).
      if (current && i >= rows.length - IdPicker.loadAheadRows) _nearEnd();
      if (i >= rows.length) {
        return current ? _footer(context) : const SizedBox.shrink();
      }
      final IdLabel item = rows[i];
      if (widget.rowBuilder
          case final Widget Function(BuildContext, IdLabel) build) {
        return KeyedSubtree(
          key: ValueKey<String>('pick-${item.id}'),
          child: build(context, item),
        );
      }
      final bool on = widget.selected.any((IdLabel s) => s.id == item.id);
      if (widget.pickRowBuilder case final build?) {
        return KeyedSubtree(
          key: ValueKey<String>('pick-${item.id}'),
          child: build(context, item, on, () => _toggle(item)),
        );
      }
      return CheckboxListTile(
        key: ValueKey<String>('pick-${item.id}'),
        value: on,
        title: Text(
          item.label ?? item.id,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: (_) => _toggle(item),
      );
    };
  }

  Widget _footer(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Failure? failure = _moreFailure;
    if (_quietFailure) {
      // D57.7-8: no note while the server can't be reached; one row tall
      // like the loading row. The next scroll asks for the page again.
      return const SizedBox(
        key: ValueKey<String>('picker-more-quiet'),
        height: StashTokens.minTouchTarget,
      );
    }
    if (failure != null) {
      return KeyedSubtree(
        key: const ValueKey<String>('picker-more-failed'),
        child: isAuthRecoveryFailure(failure)
            ? AuthRecoveryBlock(failure: failure, compact: true)
            : StateBlock(
                kind: StateBlockKind.error,
                title: l.browseLoadMoreFailed,
                compact: true,
                actionLabel: l.browseRetry,
                onAction: _retryMore,
              ),
      );
    }
    // One row tall, so the rows of the next page take its place without
    // a jump. D172 Q4 C: the spinner shows after 0.3 s; D217: the page
    // replaces it at once; D212: no words, TalkBack keeps the label.
    return ConstrainedBox(
      key: const ValueKey<String>('picker-more'),
      constraints: const BoxConstraints(minHeight: StashTokens.minTouchTarget),
      child: SpinnerGate(
        loading: true,
        holdMinimum: false,
        waiting: const SizedBox(height: StashTokens.minTouchTarget),
        spinner: Center(
          child: StashSpinner(semanticLabel: l.browseLoadingMore),
        ),
        builder: (BuildContext context) => const SizedBox.shrink(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final bool content = _phase == 'content';
    if (widget.sliver) {
      if (content) _hadContent = true;
      final Widget stateSliver = SliverToBoxAdapter(
        key: const ValueKey<String>('picker-state'),
        child: StashStateSwap(phase: _phase, child: _state(l, p)),
      );
      return SliverMainAxisGroup(
        slivers: <Widget>[
          // A list, not a box. The search box is this list's last child,
          // and a sliver list always keeps its last child when it is
          // scrolled fully past (it needs it to know its own extent), so
          // the box stays in the tree, off screen, with its focus and its
          // text, whether or not it has the focus; a key typed while it
          // is focused scrolls the page back to it. The picked chips
          // above it do leave the tree and are rebuilt from
          // [widget.selected]. The keys keep the box's place when the
          // chips appear.
          SliverList.list(
            children: <Widget>[
              ..._aboveSearch(l),
              if (widget.showSearch) _searchBox(l),
            ],
          ),
          // The count line and, in the Reels picker, the picked chips:
          // in a sliver of their own, so the search box stays the last
          // child of the list above.
          if (_belowSearch(l) case final List<Widget> below
              when below.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: below,
              ),
            ),
          // D182 Q2 A. A sliver cannot hold the old state over the new
          // one, so the arriving side alone fades (150 ms, the app's
          // sliver fade): the rows when they replace the spinner, an
          // error or "no results", and those when they replace the rows.
          // Loading, error and no results crossfade among themselves.
          if (content)
            StashSliverStateFade(
              key: const ValueKey<String>('picker-rows-fade'),
              sliver: SliverList.builder(
                itemCount: _rowCount,
                itemBuilder: _rowBuilder(),
              ),
            )
          else if (_hadContent)
            StashSliverStateFade(
              key: const ValueKey<String>('picker-state-fade'),
              sliver: stateSliver,
            )
          else
            // The first look of the page (the spinner) is there at once.
            stateSliver,
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ..._aboveSearch(l),
        if (widget.showSearch) _searchBox(l),
        ..._belowSearch(l),
        // D182 Q2 A: loading, error, no results and the list crossfade.
        _listSlot(
          StashStateSwap(
            phase: _phase,
            child: content
                // The start of a drag on the list is the quiet retry of
                // a page the server did not answer.
                ? NotificationListener<ScrollStartNotification>(
                    onNotification: (ScrollStartNotification n) {
                      if (n.depth == 0) _scrollStarted();
                      return false;
                    },
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _rowCount,
                      itemBuilder: _rowBuilder(),
                    ),
                  )
                : _state(l, p),
          ),
        ),
      ],
    );
  }

  Widget _listSlot(Widget child) {
    final double? max = widget.maxListHeight;
    return max == null
        ? Flexible(child: child)
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: max),
            child: child,
          );
  }
}
