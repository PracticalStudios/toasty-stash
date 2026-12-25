/// "All" (D87.1/2/5/7): one ranked page — the top result with "Scenes
/// with X" read by id straight under it (2-A), the other matching names as
/// a compact band (beside the top result on wide windows, 7-A; first when
/// there is no top result, S3), then the media, each kind a grid of the Home/Browse card:
/// one full-width card per row on phones (5-A), Browse's grid rule on
/// tablets (7-A, D46: 3 × ~431 dp at 1366 dp). Each section's "All N"
/// opens that kind's chip.
///
/// The page is revealed once (D92 Q3 A; the screen shows [SearchWaiting]'s
/// skeleton until then). What arrives after the reveal fills its place
/// without moving what is shown: a top result still to come keeps its
/// skeleton slot, the names band of a late top result goes to the end of
/// the page, and the scenes section waits for the top decision (the Scenes
/// union read replaces the text read).
///
/// Waiting: placeholders, and after [searchStallAfter] with nothing back
/// one line "Couldn't search." + Retry above them (6-A). Kinds that failed
/// for another reason keep their own retry line; unreachable ones load
/// again, quietly, once the server answers (D57.7–8).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_play_list.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/thumbs/card_preview_scope.dart';
import '../../browse/ui/browse_card.dart' show galleryGridDelegate;
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/card_menu_kinds.dart' show cardHasMenu;
import '../../browse/ui/play_all.dart';
import '../../connection/auth_recovery.dart';
import '../../foryou/ui/foryou_card_feedback.dart';
import '../../home/ui/home_shelf.dart';
import '../../home/ui/item_open.dart';
import '../domain/search_rank.dart';
import '../search_routes.dart';
import '../state/search_controller.dart';
import 'search_states.dart';
import 'search_top_result.dart';

/// Media kinds shown as card sections in "All", in order.
const List<BrowseKind> searchMediaKinds = <BrowseKind>[
  BrowseKind.scene,
  BrowseKind.gallery,
  BrowseKind.image,
  BrowseKind.marker,
];

/// Cards of a section: [phone] in one column, else whole rows of the grid
/// (at least one row). O(1).
int searchSectionCap(int columns, int phone) =>
    columns <= 1 ? phone : math.max(columns, (phone ~/ columns) * columns);

/// Horizontal gutter of search's pages at [width] (Browse's rule).
double searchGutter(double width) => width >= WindowBreakpoints.medium
    ? StashTokens.gutterRoomy
    : StashTokens.gutterCompact;

class SearchResults extends ConsumerWidget {
  const SearchResults({
    super.key,
    required this.state,
    required this.origin,
    required this.onScope,
    required this.onFill,
    required this.onTopScenes,
  });

  final GlobalSearchState state;
  final SearchOrigin origin;
  final ValueChanged<BrowseKind> onScope;

  /// Puts a name in the field and searches it (a closest name's ↖).
  final ValueChanged<String> onFill;

  /// "Scenes with X · All N": the top result's scenes as a list inside
  /// search (review r2 P2-2).
  final VoidCallback onTopScenes;

  static const String _topPlayButton = 'search-top-play';

  /// Whether these results for [query] are still the ones shown.
  static bool Function() _sameSearch(
    BuildContext context,
    WidgetRef ref,
    String query,
  ) =>
      () =>
          context.mounted && ref.read(searchControllerProvider).query == query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final GlobalSearchController ctl = ref.read(
      searchControllerProvider.notifier,
    );
    final GlobalSearchState s = state;
    bool unreachable(BrowseKind k) =>
        isConnectivityFailure(s.groups[k]!.failureOrNull!);
    ref.listen<int>(serverBackCountProvider, (_, _) {
      for (final BrowseKind k in state.failed.where(unreachable)) {
        ctl.retry(k);
      }
    });
    final List<BrowseKind> failed = <BrowseKind>[
      for (final BrowseKind k in s.failed)
        if (!unreachable(k)) k,
    ];
    if (!s.anyFound) {
      if (s.loading || s.failed.length > failed.length) {
        return SearchWaiting(stalled: s.stalled, onRetry: ctl.retryAll);
      }
      if (failed.isNotEmpty) {
        final Failure first = s.groups[failed.first]!.failureOrNull!;
        if (isAuthRecoveryFailure(first)) {
          return Center(child: AuthRecoveryBlock(failure: first));
        }
        return Center(
          child: SingleChildScrollView(
            child: StateBlock(
              key: const ValueKey<String>('search-error'),
              kind: StateBlockKind.error,
              title: l.searchFailed,
              actionLabel: l.browseRetry,
              onAction: ctl.retryAll,
            ),
          ),
        );
      }
      return SearchNoResults(state: s, stack: origin.stack, onFill: onFill);
    }
    // Search stays open under the page a result opens (a page of the
    // same stack), so back returns to these results (NAV-BUG-10).
    final ItemOpenHooks hooks = ItemOpenHooks(opening: ctl.remember);
    final ItemStack stack = origin.stack;
    void open(BrowseItem item) => ItemOpen.details(
      ref,
      ItemInList(item: item, query: s.queryFor(item.kind), index: 0, total: 1),
      stack,
      hooks: hooks,
    );
    final SearchTop? top = s.top;
    final bool topWaiting = ref.watch(playAllWaitingProvider) == _topPlayButton;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double gutter = searchGutter(box.maxWidth);
        final double innerW = math.max(0, box.maxWidth - gutter * 2);
        final int columns = MediaGridLayout.of(
          context,
          gridWidth: innerW,
        ).columns;
        final List<BrowseItem> topScenes = top?.page == null
            ? const <BrowseItem>[]
            : top!.page!.items.take(searchSectionCap(columns, 4)).toList();
        final Set<String> shown = <String>{
          for (final BrowseItem i in topScenes) i.id,
        };
        List<BrowseItem> names(BrowseKind k) => <BrowseItem>[
          for (final BrowseItem i in searchRanked(
            s.pageOf(k)?.items ?? const <BrowseItem>[],
            s.query,
          ))
            if (!(top != null && top.item.kind == k && top.item.id == i.id)) i,
        ];
        final List<BrowseItem> people = names(BrowseKind.performer);
        final List<BrowseItem> others = <BrowseItem>[
          ...names(BrowseKind.studio),
          ...names(BrowseKind.group),
          ...names(BrowseKind.tag),
        ];
        SectionHeader header(
          String id,
          String title,
          int? count,
          Widget? trailing,
        ) => SectionHeader(
          key: ValueKey<String>(id),
          title: title,
          countLabel: count == null ? null : BrowseStrings.number(l, count),
          trailing: trailing,
          padding: EdgeInsetsDirectional.fromSTEB(
            gutter,
            StashTokens.space4,
            gutter,
            StashTokens.space2,
          ),
        );
        // D97.1: a gallery section is the portrait 2:3 card grid, like
        // every other gallery grid.
        Widget grid(List<Widget> cards, BrowseKind kind) => SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          // D130 Q2 B: one column fits each card to its text.
          sliver: mediaCardSliver(
            gridDelegate: kind == BrowseKind.gallery
                ? galleryGridDelegate(
                    context,
                    width: innerW,
                    hasMenu: cardHasMenu(kind),
                  )
                : mediaGridDelegate(
                    context,
                    width: innerW,
                    hasMenu: cardHasMenu(kind),
                  ),
            itemCount: cards.length,
            itemBuilder: (BuildContext _, int i) => cards[i],
          ),
        );
        Widget card(
          String keyPrefix,
          BrowseItem item,
          BrowseQuery query,
          BrowsePage page,
        ) => ForYouFoldable(
          key: ValueKey<String>('$keyPrefix-fold-${item.id}'),
          itemKey: forYouFoldKeyOf(item.kind.name, item.id),
          child: HomeRowCard(
            key: ValueKey<String>('$keyPrefix-${item.id}'),
            card: ItemInList(
              item: item,
              query: query,
              index: math.max(0, page.items.indexOf(item)),
              total: page.count,
              listName: item.kind != BrowseKind.scene
                  ? null
                  : keyPrefix == 'search-top-scene'
                  ? searchScenesOfTitle(l, top!.item)
                  : BrowseStrings.kindPlural(l, item.kind),
              playButton: keyPrefix == 'search-top-scene'
                  ? _topPlayButton
                  : keyPrefix,
              listStillShown: _sameSearch(context, ref, s.query),
            ),
            stack: stack,
            hooks: hooks,
          ),
        );
        final bool hasBand = people.isNotEmpty || others.isNotEmpty;
        // A late top result (the reveal came first): its slot is held as a
        // skeleton, the band waits at the end.
        final bool topPending = s.topLate && !s.topDecided;
        final bool bandAtEnd = s.topLate;
        // 7-A: on wide windows the other names sit beside the top result,
        // so the scenes start higher (review r2 P2-4).
        final bool beside =
            top != null &&
            hasBand &&
            !bandAtEnd &&
            box.maxWidth >= WindowBreakpoints.expanded;
        Widget band(double edge) => SearchEntityBand(
          gutter: edge,
          people: people,
          others: others,
          peopleCount: s.countOf(BrowseKind.performer) ?? people.length,
          onOpen: open,
          onAllPeople: () => onScope(BrowseKind.performer),
        );
        final Widget? topRow = top == null
            ? null
            : SearchTopResult(
                top: top,
                gutter: gutter,
                onOpen: () => open(top.item),
                waiting: topWaiting,
                onPlayAll: topScenes.isEmpty
                    ? null
                    : () {
                        final BrowseSource? src = ref.read(
                          browseSourceProvider,
                        );
                        if (src == null) return;
                        hooks.opening?.call();
                        unawaited(
                          playSceneList(
                            context,
                            list: BrowsePlayListSource.forQuery(
                              source: src,
                              query: top.scenesQuery,
                              total: top.page!.count,
                            ),
                            name: searchScenesOfTitle(l, top.item),
                            button: _topPlayButton,
                            unchanged: _sameSearch(context, ref, s.query),
                            sceneId: top.page!.items.first.id,
                          ),
                        );
                      },
              );
        final String? topTitle = top == null
            ? null
            : searchScenesOfTitle(l, top.item);
        final List<Widget> slivers = <Widget>[
          if (beside)
            SliverToBoxAdapter(
              child: Row(
                key: const ValueKey<String>('search-top-row'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(width: searchTopResultWidth, child: topRow),
                  Expanded(child: band(gutter)),
                ],
              ),
            )
          else if (topRow != null)
            SliverToBoxAdapter(child: topRow)
          else if (topPending) ...<Widget>[
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              sliver: SliverToBoxAdapter(
                child: SkeletonRegion(
                  semanticLabel: l.searchLoading,
                  child: const SearchTopSkeleton(),
                ),
              ),
            ),
            grid(<Widget>[
              for (int i = 0; i < columns; i++)
                const SkeletonMediaCard(kind: MediaKind.scene),
            ], BrowseKind.scene),
          ],
          // 2-A: the top result's own scenes come straight under it; the
          // other names follow (review r2 P2-3).
          if (top != null) ...<Widget>[
            if (top.scenes == null || topScenes.isNotEmpty)
              SliverToBoxAdapter(
                child: header(
                  'search-top-scenes',
                  topTitle!,
                  null,
                  (top.page?.count ?? 0) > topScenes.length
                      ? searchAllLink(
                          l,
                          key: const ValueKey<String>('search-top-scenes-all'),
                          count: top.page!.count,
                          kind: topTitle,
                          onTap: onTopScenes,
                        )
                      : null,
                ),
              ),
            if (top.scenes == null)
              grid(<Widget>[
                for (int i = 0; i < columns; i++)
                  const SkeletonMediaCard(kind: MediaKind.scene),
              ], BrowseKind.scene)
            else if (topScenes.isNotEmpty)
              grid(<Widget>[
                for (final BrowseItem i in topScenes)
                  card('search-top-scene', i, top.scenesQuery, top.page!),
              ], BrowseKind.scene),
          ],
          if (hasBand && !beside && !bandAtEnd)
            SliverToBoxAdapter(child: band(gutter)),
          for (final BrowseKind k in searchMediaKinds)
            ..._sectionOrSlot(
              l,
              s,
              k,
              columns,
              shown,
              header,
              grid,
              card,
              waiting:
                  s.latePending.contains(k) &&
                  (s.groups[k] == null ||
                      (k == BrowseKind.scene && topPending)),
              placeholder: () => SkeletonRegion(
                semanticLabel: l.searchLoading,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: StashTokens.space4),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SkeletonBox(width: 150, height: 14),
                      ),
                      const SizedBox(height: StashTokens.space3),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        // D97.1: a gallery slot is portrait, like its grid.
                        gridDelegate: k == BrowseKind.gallery
                            ? galleryGridDelegate(
                                context,
                                width: innerW,
                                hasMenu: true,
                              )
                            : mediaGridDelegate(
                                context,
                                width: innerW,
                                hasMenu: true,
                              ),
                        itemCount: columns,
                        itemBuilder: (_, _) => SkeletonMediaCard(
                          kind: k == BrowseKind.gallery
                              ? MediaKind.gallery
                              : MediaKind.scene,
                          portrait: k == BrowseKind.gallery,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (hasBand && bandAtEnd) SliverToBoxAdapter(child: band(gutter)),
          for (final BrowseKind k in failed)
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: gutter,
                vertical: StashTokens.space2,
              ),
              sliver: SliverToBoxAdapter(
                child: StateBlock(
                  key: ValueKey<String>('search-failed-${k.segment}'),
                  kind: StateBlockKind.error,
                  title: l.searchGroupFailed(BrowseStrings.kindPlural(l, k)),
                  actionLabel: l.browseRetry,
                  onAction: () => ctl.retry(k),
                  compact: true,
                ),
              ),
            ),
          // D172 Q4 C: the spinner waits 0.3 s. D217: the late kind's answer
          // replaces it at once when it lands (no 0.5 s hold here). Keyed so
          // the gate keeps its state when a section above it changes length.
          SliverToBoxAdapter(
            key: const ValueKey<String>('search-footer'),
            child: SpinnerGate(
              loading: s.loading,
              holdMinimum: false,
              spinner: Padding(
                padding: const EdgeInsets.all(StashTokens.space4),
                child: Center(
                  child: Semantics(
                    label: l.searchLoading,
                    child: const StashSpinner(
                      key: ValueKey<String>('search-more'),
                    ),
                  ),
                ),
              ),
              builder: (BuildContext context) => const SizedBox.shrink(),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: StashTokens.space5)),
        ];
        // D84.7: the scene cards of "All" preview on a long press, like the
        // Browse grid (grids never autoplay; a one-column layout does).
        return CardPreviewScope(child: _AnchoredResults(slivers: slivers));
      },
    );
  }

  /// [_section], or, for a kind that was still loading at the reveal, its
  /// reserved slot: a skeleton while [waiting], then the real section in
  /// the same place, or, when the answer is empty, blank room that stays
  /// where content is on screen ([_LateSlot]).
  List<Widget> _sectionOrSlot(
    AppLocalizations l,
    GlobalSearchState s,
    BrowseKind k,
    int columns,
    Set<String> shown,
    SectionHeader Function(String, String, int?, Widget?) header,
    Widget Function(List<Widget>, BrowseKind) grid,
    Widget Function(String, BrowseItem, BrowseQuery, BrowsePage) card, {
    required bool waiting,
    required Widget Function() placeholder,
  }) {
    if (waiting) {
      return <Widget>[
        SliverToBoxAdapter(
          child: _LateSlot(
            key: ValueKey<String>('search-slot-${k.segment}'),
            waiting: true,
            placeholder: placeholder(),
          ),
        ),
      ];
    }
    final List<Widget> section = _section(
      l,
      s,
      k,
      columns,
      shown,
      header,
      grid,
      card,
    );
    if (section.isEmpty &&
        s.latePending.contains(k) &&
        s.groups[k] != null &&
        (s.pageOf(k)?.items.isEmpty ?? true)) {
      return <Widget>[
        SliverToBoxAdapter(
          child: _LateSlot(
            key: ValueKey<String>('search-slot-${k.segment}'),
            waiting: false,
            placeholder: const SizedBox.shrink(),
          ),
        ),
      ];
    }
    return section;
  }

  /// Kind [k]'s section: header with its total and "All N", then its
  /// cards (scenes already shown under "Scenes with X" left out).
  List<Widget> _section(
    AppLocalizations l,
    GlobalSearchState s,
    BrowseKind k,
    int columns,
    Set<String> shown,
    SectionHeader Function(String, String, int?, Widget?) header,
    Widget Function(List<Widget>, BrowseKind) grid,
    Widget Function(String, BrowseItem, BrowseQuery, BrowsePage) card,
  ) {
    final BrowsePage? page = s.pageOf(k);
    if (page == null) return const <Widget>[];
    final List<BrowseItem> items = <BrowseItem>[
      for (final BrowseItem i in page.items)
        if (!(k == BrowseKind.scene && shown.contains(i.id))) i,
    ].take(searchSectionCap(columns, k == BrowseKind.scene ? 8 : 3)).toList();
    if (items.isEmpty) return const <Widget>[];
    final String title = BrowseStrings.kindPlural(l, k);
    return <Widget>[
      SliverToBoxAdapter(
        child: header(
          'search-group-${k.segment}',
          title,
          page.count,
          page.count > items.length
              ? searchAllLink(
                  l,
                  key: ValueKey<String>('search-${k.segment}-see-all'),
                  count: page.count,
                  kind: title,
                  onTap: () => onScope(k),
                )
              : null,
        ),
      ),
      grid(<Widget>[
        for (final BrowseItem i in items)
          card('search-${k.segment}', i, s.queryFor(k), page),
      ], k),
    ];
  }
}

/// The place of a section whose kind was still loading at the reveal
/// (D92 Q3 A: nothing shown moves). While it waits it draws the skeleton
/// and remembers its height. When the answer is empty the room stays blank
/// at that height, unless the slot lies below the visible list, where its
/// removal moves nothing shown.
class _LateSlot extends StatefulWidget {
  const _LateSlot({
    super.key,
    required this.waiting,
    required this.placeholder,
  });

  final bool waiting;
  final Widget placeholder;

  @override
  State<_LateSlot> createState() => _LateSlotState();
}

class _LateSlotState extends State<_LateSlot> {
  final GlobalKey _box = GlobalKey();
  double _height = 0;
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void didUpdateWidget(_LateSlot old) {
    super.didUpdateWidget(old);
    if (widget.waiting) {
      _measure();
    } else if (old.waiting) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeCollapse());
    }
  }

  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final Size? size =
          (_box.currentContext?.findRenderObject() as RenderBox?)?.size;
      if (mounted && size != null) _height = size.height;
    });
  }

  void _maybeCollapse() {
    if (!mounted) return;
    final RenderObject? me = context.findRenderObject();
    final RenderObject? list = Scrollable.maybeOf(context)?.context
        .findRenderObject();
    if (me is! RenderBox || list is! RenderBox || !me.attached) return;
    final double top = me.localToGlobal(Offset.zero).dy;
    final double bottom = list.localToGlobal(Offset(0, list.size.height)).dy;
    if (top >= bottom) setState(() => _collapsed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.waiting) {
      return KeyedSubtree(key: _box, child: widget.placeholder);
    }
    return SizedBox(height: _collapsed ? 0 : _height);
  }
}

/// The results list with its own scroll position: on a reflow (rotation)
/// the card at the top stays there, across the page's headers and section
/// grids (D84.15).
class _AnchoredResults extends StatefulWidget {
  const _AnchoredResults({required this.slivers});

  final List<Widget> slivers;

  @override
  State<_AnchoredResults> createState() => _AnchoredResultsState();
}

class _AnchoredResultsState extends State<_AnchoredResults> {
  /// A result card (not a section header or a fold wrapper). The top
  /// result's own scenes are not anchors: the names beside it on wide
  /// windows are what the page leads with.
  static final RegExp _resultCard = RegExp(
    r'^search-(?!group-)(?:scene|performer|studio|tag|gallery|image|group)-'
    r'(?!fold-)',
  );

  // The sections' content changes with the columns (caps) and the top
  // result's names move beside it on wide windows, so the card is followed
  // by key.
  final AnchoredScrollController _scroll = AnchoredScrollController(
    isItemKey: (Key key) =>
        key is ValueKey<String> && _resultCard.hasMatch(key.value),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const ValueKey<String>('search-results'),
    controller: _scroll,
    slivers: widget.slivers,
  );
}
