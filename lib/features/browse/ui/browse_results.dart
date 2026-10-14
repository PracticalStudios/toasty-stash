import '../../foryou/ui/foryou_card_feedback.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../settings/prefs/app_preferences.dart';
import '../domain/criterion.dart';
import '../domain/windowed_pages.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../state/browse_query.dart';
import '../state/criteria_catalog.dart';
import '../state/server_support.dart';
import '../thumbs/card_preview_scope.dart';
import '../wall/wall_layout.dart';
import '../wall/wall_previews.dart';
import '../wall/wall_tile.dart';
import 'browse_card.dart';
import 'browse_masonry.dart';
import 'browse_order_hold.dart';
import 'browse_sheets.dart';
import 'browse_strings.dart';
import 'browse_thumb_warmup.dart';
import '../../connection/auth_recovery.dart';
import '../../home/ui/item_open.dart' show openPerformer;

part 'browse_results_parts.dart';

/// Distance from the end at which the next page is requested.
const double browseLoadMoreTrigger = 800;

/// Offset after which the "back to top" button shows (prototype 600).
const double browseBackToTopAfter = 600;

/// The scrolling part of a Browse list: active-filter chips, quick chips
/// (phones), then the grid or list with skeleton / empty / error / offline
/// states, the paging footer and pull to refresh.
///
/// Owns the scroll controller for its kind. The offset is remembered per
/// kind ([BrowseScrollMemory]) so switching kinds or destinations comes
/// back to the same place; the screen keeps this widget under a
/// [GlobalKey] so a pane change on resize keeps the live scroll position.
class BrowseResults extends ConsumerStatefulWidget {
  const BrowseResults({
    super.key,
    required this.list,
    required this.onOpen,
    required this.showQuickChips,
    this.onDetails,
    this.onMenu,
    this.onWallMenu,
    this.selection,
    this.onToggle,
    this.topInset = 0,
    this.hideSearchText = false,
    this.holdReveal = true,
  });

  /// Search's kind lists (D92 Q5 A): the list's own search text is already
  /// in the search field, so its chip is not drawn, and the chip row shows
  /// only when the user added criteria (whose "Clear all" then leaves the
  /// search text alone).
  final bool hideSearchText;

  /// D172 Q2 B: the first cards wait (at most 0.5 s) for their visible
  /// pictures under the skeleton, then fade in as a unit. False (the
  /// Browse grid and See all): the skeleton gives way the frame the list
  /// lands (D154 / D186 B6) and each picture fades in alone (Q3 C).
  final bool holdReveal;

  final BrowseListId list;

  /// Room left at the top of the list for the header's controls row,
  /// which floats over it (D80.2); it scrolls away with the content.
  final double topInset;

  /// Chosen ids while selecting (C10); null when not selecting. A tap
  /// then calls [onToggle] instead of [onOpen].
  final Set<String>? selection;
  final void Function(BrowseItem item)? onToggle;
  BrowseKind get kind => list.kind;

  /// Called when an item is activated (the screen decides the route).
  final void Function(BrowseItem item) onOpen;

  /// Long-press on an item (a scene's or gallery's details, O-F7/O-F24);
  /// null: none.
  final void Function(BrowseItem item)? onDetails;

  /// The "⋮" menu of an item (scenes, O-F7; galleries, O-F24); null: no
  /// menu button.
  final void Function(BrowseItem item)? onMenu;

  /// The "⋮" menu of a wall tile (scenes and markers); null: none.
  final void Function(BrowseItem item)? onWallMenu;
  final bool showQuickChips;

  @override
  ConsumerState<BrowseResults> createState() => BrowseResultsState();
}

class BrowseResultsState extends ConsumerState<BrowseResults>
    with BrowseThumbWarmup {
  late AnchoredScrollController _scroll;
  final ValueNotifier<bool> _showTop = ValueNotifier<bool>(false);
  final GlobalKey _itemsSliverKey = GlobalKey();
  int _generation = -1;
  final BrowseOrderHold _hold = BrowseOrderHold();

  /// Scroll memory of the current session (kept in a field so dispose can
  /// write to it without touching providers).
  late BrowseScrollMemory _memory;

  /// This list's fold surface (D85.5); a refresh clears its folds.
  final Object _foldOwner = ForYouFoldSurface.newOwner();

  BrowseController get _ctl =>
      ref.read(browseListProvider(widget.list).notifier);

  @override
  void initState() {
    super.initState();
    _memory = ref.read(browseScrollMemoryProvider);
    _scroll = _newController();
    _generation = ref.read(browseListProvider(widget.list)).generation;
  }

  /// The item at the top stays there when the column count or row height
  /// changes (resize, rotation, text size), from the first frame of the
  /// new layout (ADAPTIVE-LAYOUT-SPEC §3, D84.15).
  AnchoredScrollController _newController() => AnchoredScrollController(
    initialScrollOffset: _memory.offsetOf(widget.list),
  )..addListener(_onScroll);

  @override
  void didUpdateWidget(BrowseResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.list != widget.list) {
      _memory.remember(oldWidget.list, _offset);
      _scroll.dispose();
      _scroll = _newController();
      warmReset(fromTop: true);
      _generation = ref.read(browseListProvider(widget.list)).generation;
    }
  }

  double get _offset => _scroll.hasClients ? _scroll.offset : 0;

  @override
  void dispose() {
    // The scroll view below is already gone here; the offset was kept by
    // [_onScroll] while scrolling.
    warmCancel();
    _hold.dispose();
    _scroll.dispose();
    _showTop.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final ScrollPosition p = _scroll.position;
    _memory.remember(widget.list, p.pixels);
    _showTop.value = p.pixels > browseBackToTopAfter;
    warmScrolled(p.pixels);
    if (p.extentAfter < browseLoadMoreTrigger) _ctl.loadMore();
  }

  /// Scrolls so item [index] is [inset] below the top (jump to page).
  void revealIndex(
    int index, {
    required int columns,
    required double rowExtent,
    double inset = 0,
  }) {
    if (!_scroll.hasClients) return;
    final RenderObject? ro = _itemsSliverKey.currentContext?.findRenderObject();
    double before = 0;
    if (ro is RenderSliver) before = ro.constraints.precedingScrollExtent;
    final int row = index ~/ math.max(1, columns);
    final MasonryPlan? plan = _plan;
    final double at = plan != null && index < plan.count
        // Images: the plan knows the photo's exact top (review r1 P2-2).
        ? plan.tops[index]
        // Fitted cards: where the list itself starts item [index], so the
        // jump builds only that page's cards (review r1 P1-1).
        : ro is RenderFittedSliverList
        ? ro.scrollOffsetOf(index)
        : row * rowExtent;
    final double target = (before + at - inset).clamp(
      0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.jumpTo(target);
    if (_fitted) _settleOn(index, inset: inset);
  }

  /// Grid metrics of the last layout (for [revealIndex]). [_fitted]: one
  /// column of cards fitted to their text (D130 Q2 B), so [_rowExtent] is
  /// only an estimate and [_settleOn] finishes the jump.
  int _columns = 1;
  double _rowExtent = 0;
  bool _fitted = false;

  /// The Images masonry plan of the last build; null for other layouts.
  MasonryPlan? _plan;

  @override
  int get columns => _columns;
  double get rowExtent => _rowExtent;

  /// Columns the Images masonry laid out; 0 in every other layout, where
  /// [warmColumns] is just [columns] (review r9 P2-A).
  int _masonryColumns = 0;

  /// The masonry's own column count, so the read-ahead band covers half a
  /// screen of photos; [_columns] stays 1 there for [revealIndex].
  @override
  int get warmColumns => _masonryColumns > 0 ? _masonryColumns : _columns;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseListState s = ref.watch(browseListProvider(widget.list));
    _memory = ref.watch(browseScrollMemoryProvider);
    _hold.note(s);
    if (s.phase == BrowsePhase.ready && !s.isEmpty) {
      final double? restoreTo = _memory.takePending(widget.list);
      if (restoreTo != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scroll.hasClients) return;
          _scroll.jumpTo(restoreTo.clamp(0, _scroll.position.maxScrollExtent));
        });
      }
    }
    final BrowsingPreferences prefs = ref.watch(browsingPreferencesProvider);
    final bool pullToRefresh = ref.watch(
      gesturePreferencesProvider.select(
        (GesturePreferences g) => g.pullToRefresh,
      ),
    );

    ref.listen<int>(
      browseListProvider(widget.list)
          .select((BrowseListState s) => s.generation),
      (int? prev, int next) {
        if (next != _generation) {
          _generation = next;
          warmReset();
          // D85.5: a refreshed list starts without the old placeholders.
          ref.read(forYouFoldsProvider.notifier).clearSurface(_foldOwner);
          _memory.forget(widget.list);
          _hold.leaving(atTop: _offset < 1);
          if (_scroll.hasClients) _scroll.jumpTo(0);
        }
      },
    );
    // D57.7–8: what failed while the server was unreachable loads again,
    // quietly, once it answers.
    ref.listen<ConnectivityState>(connectivityProvider, (
      ConnectivityState? before,
      ConnectivityState now,
    ) {
      final BrowseListState cur = ref.read(browseListProvider(widget.list));
      final Failure? f = cur.failure ?? cur.moreFailure;
      if (serverCameBack(before, now) &&
          cur.started &&
          f != null &&
          isConnectivityFailure(f)) {
        _ctl.retry();
      }
    });

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        // A pane changing the grid's width reflows it like a rotation.
        _scroll.noteLayout(c.maxWidth);
        final double gutter = c.maxWidth >= WindowBreakpoints.medium
            ? StashTokens.gutterRoomy
            : StashTokens.gutterCompact;
        final double innerW = math.max(0, c.maxWidth - gutter * 2);
        final bool waiting =
            s.phase == BrowsePhase.idle || s.phase == BrowsePhase.loading;
        final List<Widget> content = waiting
            ? const <Widget>[]
            : _content(context, l, s, prefs, innerW, gutter);
        final List<Widget> slivers = <Widget>[
          // Pinned and empty: the list starts under the controls row, and
          // the viewport counts that strip as covered, so revealing an
          // item (focus, ensureVisible) never parks it under the row.
          // Taps go through it (nothing in it hits).
          if (widget.topInset > 0)
            SliverPersistentHeader(
              pinned: true,
              delegate: _TopInset(widget.topInset),
            ),
          SliverToBoxAdapter(
            child: _ActiveChips(
              list: widget.list,
              gutter: gutter,
              hideText: widget.hideSearchText,
            ),
          ),
          if (widget.showQuickChips && quickChips(widget.kind).isNotEmpty)
            SliverToBoxAdapter(
              child: _QuickRail(list: widget.list, gutter: gutter),
            ),
          // D57.7–8: no note when the refresh only failed to reach the
          // server; the list stays and reloads when it answers.
          if (s.failure != null &&
              !s.isEmpty &&
              !isConnectivityFailure(s.failure!))
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  StashTokens.space2,
                  gutter,
                  0,
                ),
                child: _InlineRetry(
                  message: l.browseRefreshFailed,
                  onRetry: _ctl.refresh,
                ),
              ),
            ),
          // D172 Q2 B / Q5 C: the visible cards appear as a unit (text with
          // pictures, at most 0.5 s after the data) and fade in over the
          // skeleton (Q3 C, 260 ms); the paging footer follows the list.
          // Without [holdReveal] the skeleton is swapped for the list in
          // the frame it lands (D154 / D186 B6).
          if (widget.holdReveal)
            LoadReveal.sliver(
              placeholder: _skeleton(context, l, innerW, gutter),
              child: waiting ? null : content.first,
            )
          else if (waiting)
            _skeleton(context, l, innerW, gutter)
          else
            content.first,
          ...content.skip(1),
        ];

        final Widget scroll = WallPreviewScope(
          // Preview players exist only while the wall shows (C3).
          enabled: s.view == BrowseViewMode.wall && widget.kind.hasWall,
          // D68: hold to preview; one-column grids autoplay the centre card.
          child: CardPreviewScope(
            enabled:
                s.view == BrowseViewMode.grid &&
                widget.kind == BrowseKind.scene &&
                widget.selection == null,
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification n) {
                if (n is ScrollEndNotification) warmSettled();
                return false;
              },
              child: CustomScrollView(
                key: ValueKey<String>('browse-results-${widget.kind.segment}'),
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: slivers,
              ),
            ),
          ),
        );
        final Widget refreshable = pullToRefresh
            ? RefreshIndicator(
                key: const ValueKey<String>('browse-refresh'),
                // The spinner comes down from under the controls row.
                edgeOffset: widget.topInset,
                onRefresh: () {
                  StashHaptics.light();
                  return _ctl.refresh();
                },
                child: scroll,
              )
            : scroll;
        return ForYouFoldSurface(
          owner: _foldOwner,
          child: Stack(
            children: <Widget>[
              // D52.10: "40 / 10,000" while scrolling, from the query's
              // own count.
              Positioned.fill(
                child: PositionCounter(
                  total: s.count,
                  sliverKey: _itemsSliverKey,
                  // Tags: up to three items per row (B4), so the counter
                  // reads the row's last item, not the row index.
                  lastIndexOf: widget.kind == BrowseKind.tag
                      ? (int child) => child * _columns + _columns - 1
                      : null,
                  child: refreshable,
                ),
              ),
              PositionedDirectional(
                end: StashTokens.space4,
                bottom: StashTokens.space4,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _showTop,
                  builder: (BuildContext c, bool show, _) => show
                      ? StashIconButton(
                          key: const ValueKey<String>('browse-back-to-top'),
                          icon: Icons.arrow_upward_rounded,
                          semanticLabel: l.browseBackToTop,
                          variant: StashIconButtonVariant.tonal,
                          onPressed: () => _scroll.animateTo(
                            0,
                            duration: StashMotion.of(c, StashTokens.durPop),
                            curve: StashTokens.easeSheet,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l,
    BrowseListState s,
    BrowsingPreferences prefs,
    double width,
    double gutter,
  ) {
    final String kindLabel = BrowseStrings.kindPlural(l, widget.kind);
    if (s.phase == BrowsePhase.error) {
      final Failure f = s.failure ?? const UnknownFailure('');
      if (isAuthRecoveryFailure(f)) {
        return <Widget>[
          SliverFillRemaining(
            hasScrollBody: true,
            child: AuthRecoveryBlock(
              key: const ValueKey<String>('browse-error'),
              failure: f,
            ),
          ),
        ];
      }
      if (isConnectivityFailure(f)) {
        // D57.7–8: nothing saved and the server unreachable: the quiet
        // placeholder; a pull (or the server answering) loads again.
        return <Widget>[
          SliverFillRemaining(
            hasScrollBody: true,
            child: QuietPlaceholder(
              key: const ValueKey<String>('browse-quiet'),
              onRefresh: _ctl.retry,
            ),
          ),
        ];
      }
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: true,
          child: StateBlock(
            key: const ValueKey<String>('browse-error'),
            kind: StateBlockKind.error,
            title: l.browseErrorTitle(kindLabel.toLowerCase()),
            message: l.browseErrorBody,
            actionLabel: l.browseRetry,
            onAction: _ctl.retry,
          ),
        ),
      ];
    }
    if (s.isEmpty) {
      final bool filtered = s.query.hasActive;
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: true,
          child: StateBlock(
            key: const ValueKey<String>('browse-empty'),
            kind: StateBlockKind.empty,
            title: filtered
                ? l.browseNoMatchTitle
                : l.browseEmptyTitle(kindLabel.toLowerCase()),
            message: filtered ? l.browseNoMatchBody : l.browseEmptyBody,
            actionLabel: filtered ? l.browseClearFilters : null,
            onAction: filtered ? _ctl.clearAll : null,
          ),
        ),
      ];
    }

    final Set<String>? chosen = widget.selection;
    final Widget items;
    _fitted = false;
    _plan = null;
    _masonryColumns = 0;
    if (widget.kind == BrowseKind.tag) {
      // Tags are a dense list, never cards (D102.1 A, D98.3): name, scene
      // count, parent, and a picture only when the tag has one. One
      // column on phones, up to three on a tablet (B4), with tag-row
      // skeletons for pages not in memory (B8).
      items = tagListSliver(context, s, width, chosen);
    } else if (s.view == BrowseViewMode.wall && widget.kind.hasWall) {
      items = _wall(context, s, width, gutter, chosen);
    } else if (widget.kind == BrowseKind.image &&
        s.view == BrowseViewMode.grid) {
      items = _masonrySliver(context, s, width, gutter, chosen);
    } else if (s.view == BrowseViewMode.list) {
      _columns = 1;
      _rowExtent = 0;
      items = SliverList.builder(
        key: _itemsSliverKey,
        itemCount: s.length,
        itemBuilder: (BuildContext c, int i) {
          _ctl.noteVisible(i);
          warmBuilt(s, i);
          final BrowseItem? it = s.itemAt(i);
          if (it == null) {
            // Page not in memory (E5 window): fetched by noteVisible.
            return ExcludeSemantics(
              child: MediaListRow(
                key: ValueKey<String>('row-slot-$i'),
                title: '',
                placeholderSeed: 'slot',
                enabled: false,
              ),
            );
          }
          if (chosen != null) {
            return BrowseItemRow(
              key: ValueKey<String>('row-${it.id}'),
              item: it,
              selectionMode: true,
              selected: chosen.contains(it.id),
              onTap: () => widget.onToggle?.call(it),
            );
          }
          return ForYouFoldable(
            key: ValueKey<String>('row-fold-${it.id}'),
            itemKey: forYouFoldKeyOf(it.kind.name, it.id),
            child: BrowseItemRow(
              key: ValueKey<String>('row-${it.id}'),
              item: it,
              onTap: () => widget.onOpen(it),
              onLongPress: _details(it),
              onMenu: _menu(it),
              standUrl: _hold.urlAt(i),
            ),
          );
        },
      );
    } else {
      final SliverGridDelegate d = _delegate(context, width);
      items = SliverPadding(
        padding: EdgeInsets.fromLTRB(gutter, StashTokens.space3, gutter, 0),
        // D130 Q2 B: one column fits each card to its text.
        sliver: mediaCardSliver(
          key: _itemsSliverKey,
          gridDelegate: d,
          anchor: _memory.anchorOf(widget.list),
          itemCount: s.length,
          itemBuilder: (BuildContext c, int i) {
            _ctl.noteVisible(i);
            warmBuilt(s, i);
            final BrowseItem? it = s.itemAt(i);
            if (it == null) {
              // Page not in memory (E5 window): fetched by noteVisible.
              return SkeletonMediaCard(
                key: ValueKey<String>('card-slot-$i'),
                kind: widget.kind.mediaKind,
                portrait: widget.kind.portraitCard,
              );
            }
            if (chosen != null) {
              return _performerCircle(
                c,
                it,
                BrowseItemCard(
                  key: ValueKey<String>('card-${it.id}'),
                  item: it,
                  portrait: widget.kind.portraitCard,
                  showOrganized: prefs.showOrganizedBadge,
                  sortKey: s.query.sort.key,
                  selectionMode: true,
                  selected: chosen.contains(it.id),
                  onTap: () => widget.onToggle?.call(it),
                ),
              );
            }
            return ForYouFoldable(
              key: ValueKey<String>('card-fold-${it.id}'),
              itemKey: forYouFoldKeyOf(it.kind.name, it.id),
              child: _performerCircle(
                c,
                it,
                BrowseItemCard(
                  key: ValueKey<String>('card-${it.id}'),
                  item: it,
                  portrait: widget.kind.portraitCard,
                  showOrganized: prefs.showOrganizedBadge,
                  sortKey: s.query.sort.key,
                  standItem: _hold.itemAt(i),
                  semanticHint: widget.onDetails != null
                      ? (it.kind == BrowseKind.gallery
                            ? l.galleryCardOpenHint
                            : l.sceneCardPlayHint)
                      : null,
                  onTap: () => widget.onOpen(it),
                  onLongPress: _details(it),
                  onMenu: _menu(it),
                ),
              ),
            );
          },
        ),
      );
    }
    return <Widget>[
      items,
      SliverToBoxAdapter(
        child: _Footer(
          kind: widget.kind,
          state: s,
          gutter: gutter,
          onRetryMore: _ctl.loadMore,
          onJump: () => _jump(context, s),
        ),
      ),
    ];
  }

  /// The wall (C3): dense 16:9 tiles, previews on hover or long-press.
  Widget _wall(
    BuildContext context,
    BrowseListState s,
    double width,
    double gutter,
    Set<String>? chosen,
  ) {
    final WallLayout layout = WallLayout.of(context, width: width);
    final double rowExtent = layout.tileHeight + WallLayout.gap;
    _columns = layout.columns;
    _rowExtent = rowExtent;
    final void Function(BrowseItem)? menu = widget.onWallMenu;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(gutter, StashTokens.space3, gutter, 0),
      sliver: SliverGrid.builder(
        key: _itemsSliverKey,
        gridDelegate: layout.delegate,
        itemCount: s.length,
        itemBuilder: (BuildContext c, int i) {
          _ctl.noteVisible(i);
          warmBuilt(s, i);
          final BrowseItem? it = s.itemAt(i);
          if (it == null) {
            // Page not in memory (E5 window): fetched by noteVisible.
            return ExcludeSemantics(
              child: ClipRRect(
                key: ValueKey<String>('wall-slot-$i'),
                borderRadius: const BorderRadius.all(
                  Radius.circular(WallLayout.radius),
                ),
                child: const MediaPlaceholder(),
              ),
            );
          }
          if (chosen != null) {
            return BrowseWallTile(
              key: ValueKey<String>('wall-${it.id}'),
              item: it,
              selectionMode: true,
              selected: chosen.contains(it.id),
              onTap: () => widget.onToggle?.call(it),
            );
          }
          return BrowseWallTile(
            key: ValueKey<String>('wall-${it.id}'),
            item: it,
            onTap: () => widget.onOpen(it),
            onLongPress: _details(it),
            onMenu: menu == null ? null : () => menu(it),
            standUrl: _hold.urlAt(i),
          );
        },
      ),
    );
  }

  VoidCallback? _details(BrowseItem it) {
    final void Function(BrowseItem)? f = widget.onDetails;
    return f == null ? null : () => f(it);
  }

  VoidCallback? _menu(BrowseItem it) {
    final void Function(BrowseItem)? f = widget.onMenu;
    return f == null ? null : () => f(it);
  }

  /// D66.1: the card's small performer circle opens that performer's page,
  /// like Home (the card keeps its own tap everywhere else).
  Widget _performerCircle(BuildContext context, BrowseItem it, Widget card) {
    if (it.performers.isEmpty) return card;
    final who = it.performers.first;
    return CardPerformerTap(
      onTap: () => openPerformer(ref, who.id, who.name, fromCard: it.kind),
      semanticLabel: AppLocalizations.of(context)
          .openPerformerSemantic(who.name),
      child: card,
    );
  }

  Future<void> _jump(BuildContext context, BrowseListState s) async {
    final int pages = s.count == null || s.perPage <= 0
        ? 1
        : (s.count! + s.perPage - 1) ~/ s.perPage;
    final int current = math.max(
      1,
      ((_offset / math.max(1, _scroll.position.maxScrollExtent)) *
              s.pagesLoaded)
          .ceil(),
    );
    final int? page = await showJumpToPageDialog(context, pages, current);
    if (page == null || !mounted) return;
    final int? index = await _ctl.loadThroughPage(page);
    if (index == null || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) revealIndex(index, columns: _columns, rowExtent: _rowExtent);
    });
  }

  /// The card grid's delegate; [record] keeps its metrics for
  /// [revealIndex] (the skeleton's does not).
  SliverGridDelegate _delegate(
    BuildContext context,
    double width, {
    bool record = true,
  }) {
    const double gap = StashTokens.cardGap;
    const double rowGap = StashTokens.gridRowGap;
    // D28.2 / D28.5: one 16:9 card and one grid rule for every kind; no
    // density or size options. Galleries, performers and studios are the
    // exception (D83.10, D113.6, D114): portrait 2:3 covers, 2 per row on phones and 4-5 on tablets.
    final bool gallery = widget.kind.portraitCard;
    final MediaGridLayout layout = gallery
        ? MediaGridLayout.galleryOf(context, gridWidth: width)
        : MediaGridLayout.of(context, gridWidth: width);
    final int columns = layout.columns;
    final double extent = MediaCardMetrics.cardSize(
      context,
      layout.cardWidth,
      hasMenu: widget.onMenu != null,
      portrait: gallery,
    ).height;
    if (record) {
      _columns = columns;
      _rowExtent = extent + rowGap;
      _fitted = MediaCardMetrics.fitsText(columns);
    }
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      mainAxisExtent: extent,
      crossAxisSpacing: gap,
      mainAxisSpacing: rowGap,
    );
  }
}

/// The empty pinned strip at the top of the list, under the header's
/// floating controls row (D80.2).
class _TopInset extends SliverPersistentHeaderDelegate {
  const _TopInset(this.extent);

  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) =>
      SizedBox(key: const ValueKey<String>('browse-top-inset'), height: extent);

  @override
  bool shouldRebuild(_TopInset old) => old.extent != extent;
}
