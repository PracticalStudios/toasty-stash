import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show appRouterProvider;
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_play_list.dart';
import '../../browse/data/browse_source.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../browse/thumbs/card_thumb_scroll_follow.dart';
import '../../browse/thumbs/card_thumb_warmup.dart';
import '../../browse/ui/browse_card.dart' show galleryGridDelegate;
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/card_menu_kinds.dart' show cardHasMenu;
import '../../browse/ui/kind_sort_sheet.dart';
import '../../browse/ui/play_all.dart';
import '../../connection/auth_recovery.dart';
import '../../foryou/ui/foryou_card_feedback.dart';
import '../../home/state/home_lists.dart';
import '../../home/ui/home_chip_bar.dart' show HomeChipAction;
import '../../home/ui/home_shelf.dart';
import '../../home/ui/item_open.dart';
import '../../home/ui/recent_row_card.dart';
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_route.dart';
import '../domain/entity_related.dart';
import '../state/entity_channel.dart';
import 'entity_detail_layout.dart';
import 'entity_shelves.dart' show relatedSectionTitle;

/// The content chip's actions at the end of the chip row (D59.3; no row
/// of their own): the list's sort as a compact chip (D49.2, the kind's
/// remembered sort, same sheet as Browse; read out as "Sort: …") and the
/// icon-only filter chip that opens the same query as a Browse list with
/// its filters ("See all"). A group's scenes keep their scene order, so
/// they have no sort chip.
abstract final class EntityChannelActions {
  static const Key sortKey = ValueKey<String>('entity-channel-sort');
  static const Key seeAllKey = ValueKey<String>('entity-channel-see-all');
  static const Key reshuffleKey = ValueKey<String>('entity-reshuffle');
  static const Key playAllKey = ValueKey<String>('entity-channel-play-all');

  /// D260: the Videos list plays in the order shown, a Reshuffle's too.
  /// Nothing happens while it is loading or empty.
  static void _playAll(
    BuildContext context,
    RelatedSpec spec,
    String name,
    bool Function() stillShown,
  ) {
    final ProviderContainer c = ProviderScope.containerOf(
      context,
      listen: false,
    );
    final RelatedSpec shown = _withSeed(
      spec,
      c.read(entityReshuffleProvider)[EntityReshuffle.keyOf(spec)],
    );
    final HomeListState s = c.read(entityChannelListProvider(shown));
    final int? seed = c.read(
      entityReshuffleProvider,
    )[EntityReshuffle.keyOf(spec)];
    final BrowseSource? src = c.read(browseSourceProvider);
    final int total = s.total ?? s.length;
    if (s.phase != HomeListPhase.ready || total <= 0 || src == null) return;
    unawaited(
      playSceneList(
        context,
        list: BrowsePlayListSource.forQuery(
          source: src,
          query: s.query ?? shown.query,
          total: total,
        ),
        name: name,
        button: spec.key,
        // The same section and order, not reshuffled since.
        unchanged: () =>
            stillShown() &&
            c.read(entityReshuffleProvider)[EntityReshuffle.keyOf(spec)] ==
                seed,
        sceneId: s.itemAt(0)?.id,
      ),
    );
  }

  static const Key slideshowKey = ValueKey<String>('entity-channel-slideshow');

  /// D260: the photo viewer on the first of the Images shown, slideshow
  /// running. Nothing happens while it is loading or empty.
  static void _slideshow(BuildContext context, RelatedSpec spec) {
    final ProviderContainer c = ProviderScope.containerOf(
      context,
      listen: false,
    );
    final RelatedSpec shown = _withSeed(
      spec,
      c.read(entityReshuffleProvider)[EntityReshuffle.keyOf(spec)],
    );
    final HomeListState s = c.read(entityChannelListProvider(shown));
    if (s.phase != HomeListPhase.ready || s.length <= 0) return;
    final BrowseQuery query = s.query ?? shown.query;
    final Map<String, dynamic> filter =
        query.filterInput ?? const <String, dynamic>{};
    openImageViewer(
      context,
      ImageListRef(
        filter: filter.isEmpty ? null : filter,
        sort: query.sort,
        q: query.trimmedQ,
        imageId: s.itemAt(0)?.id,
      ),
      slideshow: true,
    );
  }

  /// Whether the list [spec] shows has videos or images to play: Play all
  /// and the slideshow are greyed out while it is loading, empty or failed.
  static bool watchPlayable(WidgetRef ref, RelatedSpec spec) {
    final int? seed = ref.watch(
      entityReshuffleProvider.select(
        (Map<String, int> seeds) => seeds[EntityReshuffle.keyOf(spec)],
      ),
    );
    return ref.watch(
      entityChannelListProvider(_withSeed(spec, seed)).select(
        (HomeListState s) => s.phase == HomeListPhase.ready && s.length > 0,
      ),
    );
  }

  static List<HomeChipAction> of(
    BuildContext context,
    RelatedSpec spec,
    EntityDetailActions actions,
    String name, {
    required bool playable,
    required bool waiting,
    required bool Function() stillShown,
  }) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SortSpec sort = spec.query.sort;
    final String sortName = BrowseStrings.sortLabel(l, spec.kind, sort.key);
    return <HomeChipAction>[
      if (spec.query.followsSortMemory)
        HomeChipAction(
          key: sortKey,
          icon: sort.isRandom
              ? Icons.shuffle_rounded
              : sort.direction == SortDirection.asc
              ? Icons.arrow_upward_rounded
              : Icons.arrow_downward_rounded,
          label: sortName,
          semanticLabel: l.browseSortButton(sortName),
          onTap: () => showKindSortSheet(context, spec.kind, spec.query.sort),
        ),
      // D66.3: a Random sort offers a reshuffle (a new seed) beside Sort,
      // like Browse and Home.
      if (sort.isRandom)
        HomeChipAction(
          key: reshuffleKey,
          icon: Icons.shuffle_rounded,
          semanticLabel: l.browseReshuffle,
          onTap: () => ProviderScope.containerOf(
            context,
            listen: false,
          ).read(entityReshuffleProvider.notifier).reshuffle(spec),
        ),
      if (spec.kind == BrowseKind.scene)
        HomeChipAction(
          key: playAllKey,
          icon: Icons.play_arrow_rounded,
          semanticLabel: l.browsePlayAll,
          loading: waiting,
          onTap: playable
              ? () => _playAll(context, spec, name, stillShown)
              : null,
        ),
      if (spec.kind == BrowseKind.image)
        HomeChipAction(
          key: slideshowKey,
          icon: Icons.slideshow_rounded,
          semanticLabel: l.imageSlideshowStart,
          onTap: playable ? () => _slideshow(context, spec) : null,
        ),
      HomeChipAction(
        key: seeAllKey,
        icon: Icons.filter_list_rounded,
        semanticLabel: l.entitySeeAllSemantic(
          relatedSectionTitle(l, spec.section),
        ),
        onTap: () => actions.openList(spec.query),
      ),
    ];
  }
}

/// The random order an entity page's chip grid shows after a Reshuffle
/// (D66.3), per section. The page resolves one seed for a random sort;
/// a seed here replaces it for that list, so Reshuffle reads a fresh
/// order. Kept while the grid is shown.
class EntityReshuffle extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const <String, int>{};

  /// Identity of a list across seed changes (the section, not the sort).
  static String keyOf(RelatedSpec spec) =>
      '${spec.owner.kind.segment}/${spec.owner.id}/${spec.section.name}/'
      '${spec.depth ?? 0}';

  /// A fresh seed for [spec]'s list.
  void reshuffle(RelatedSpec spec) => state = <String, int>{
    ...state,
    keyOf(spec): math.Random().nextInt(SortSpec.randomSeedLimit),
  };
}

final NotifierProvider<EntityReshuffle, Map<String, int>>
entityReshuffleProvider =
    NotifierProvider.autoDispose<EntityReshuffle, Map<String, int>>(
      EntityReshuffle.new,
    );

/// [spec] with [seed] as its random seed (a non-random sort is unchanged).
RelatedSpec _withSeed(RelatedSpec spec, int? seed) {
  final SortSpec sort = spec.query.sort;
  if (seed == null || !sort.isRandom) return spec;
  return RelatedSpec(
    owner: spec.owner,
    section: spec.section,
    query: spec.query.copyWith(
      sort: SortSpec(sort.key, sort.direction, randomSeed: seed),
    ),
    groupId: spec.groupId,
    depth: spec.depth,
  );
}

/// A content chip's endless grid (slivers): Home's YouTube grid (D28
/// columns, D46 landscape rule, surface letterbox D51.4) or, for galleries
/// and images, the 1b card grid (D51.3); loading, error and empty states
/// of its own; the next page's spinner or retry at the end. [itemsKey]
/// names the items sliver for the position counter (D52.10).
class EntityChannelGrid extends ConsumerStatefulWidget {
  const EntityChannelGrid({
    super.key,
    required this.spec,
    required this.gutter,
    required this.itemsKey,
    this.listName,
  });

  /// The page's name, for "Play from here" on its Videos (D260).
  final String? listName;

  final RelatedSpec spec;
  final double gutter;
  final GlobalKey itemsKey;

  static const Key _loadingKey = ValueKey<String>('entity-channel-loading');

  /// Build a card this close to the end: read the next page (the grid's
  /// own load-ahead for a Reshuffle's list).
  static const int _loadAhead = 4;

  static Key cardKey(BrowseItem item) =>
      ValueKey<String>('entity-card-${item.kind.segment}-${item.id}');

  @override
  ConsumerState<EntityChannelGrid> createState() => _EntityChannelGridState();
}

class _EntityChannelGridState extends ConsumerState<EntityChannelGrid> {
  /// Thumbnail read-ahead of this grid (D113.1).
  late final CardThumbWarmup _thumbs = CardThumbWarmup(
    loader: () => ref.read(sessionImageLoaderProvider),
  );

  /// The scroll's signed delta for [_thumbs]: scrolling back up turns the
  /// band upward (a list that only built cards never did after D113.1).
  late final CardThumbScrollFollow _scrollFollow = CardThumbScrollFollow(
    _thumbs,
  );

  /// List generation the warm-up bands belong to.
  int? _generation;

  /// The list (with its Reshuffle seed) the warm-up bands belong to: a
  /// Reshuffle's list is a new provider whose generation starts where the
  /// old one's did, so the generation alone missed it.
  RelatedSpec? _effective;

  @override
  void dispose() {
    _scrollFollow.dispose();
    _thumbs.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final RelatedSpec spec = widget.spec;
    final double gutter = widget.gutter;
    // D66.3: a Reshuffle gives this list a fresh random seed; the list
    // reads a new order and the view returns to the top.
    final int? reshuffleSeed = ref.watch(
      entityReshuffleProvider.select(
        (Map<String, int> seeds) => seeds[EntityReshuffle.keyOf(spec)],
      ),
    );
    ref.listen<int?>(
      entityReshuffleProvider.select(
        (Map<String, int> seeds) => seeds[EntityReshuffle.keyOf(spec)],
      ),
      (int? before, int? now) {
        if (now == null || now == before) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          final ScrollableState? scroll = Scrollable.maybeOf(context);
          if (scroll != null && scroll.position.hasContentDimensions) {
            scroll.position.jumpTo(0);
          }
        });
      },
    );
    final RelatedSpec effective = _withSeed(spec, reshuffleSeed);
    final HomeListState s = ref.watch(entityChannelListProvider(effective));
    if (_generation != null &&
        (s.generation != _generation || effective != _effective)) {
      _scrollFollow.reset();
    }
    _generation = s.generation;
    _effective = effective;
    _scrollFollow.follow(context, (int j) => s.itemAt(j)?.imageUrl);
    final EntityChannelList list = ref.read(
      entityChannelListProvider(effective).notifier,
    );
    final bool recent = RecentRowCard.usedFor(spec.kind);
    final bool menus = cardHasMenu(spec.kind);
    // D97.1 / D113.6: a gallery chip, and a studio's Performers chip
    // (D251 Q1 A), is the portrait 2:3 card grid of Browse (2 per row on
    // phones).
    final bool portrait = spec.kind.portraitCard;
    final ItemStack stack = ItemStack.active(ref.read(appRouterProvider));

    Widget grid(int count, IndexedWidgetBuilder item) => SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      sliver: SliverWidthBuilder(
        // D130 Q2 B: one column fits each card to its text.
        builder: (BuildContext c, double width) => mediaCardSliver(
          gridDelegate: portrait
              ? galleryGridDelegate(c, width: width, hasMenu: menus)
              : mediaGridDelegate(c, width: width, hasMenu: menus),
          itemCount: count,
          itemBuilder: item,
        ),
      ),
    );

    Widget card(BuildContext c, int i, {double? width}) {
      _thumbs.noteBuilt(i, (int j) => s.itemAt(j)?.imageUrl);
      // The grid reads on for the effective list itself: a Reshuffle's
      // list is a different provider than the page's own ([_onScroll]).
      // A failed next page is not asked for again from a rebuild (a failing
      // server would be hit every frame); a scroll near the end or the Retry
      // control asks again, and loadMore clears the failure.
      if (s.moreFailure == null &&
          i >= s.length - EntityChannelGrid._loadAhead) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(list.loadMore()),
        );
      }
      final BrowseItem? kept = s.itemAt(i);
      if (kept == null) {
        // Dropped from memory (B2-4): read again; a still slot meanwhile.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(list.reviveHead()),
        );
        return width != null
            ? RecentRowSkeleton(width: width, breathing: false)
            : SkeletonMediaCard(kind: spec.kind.mediaKind, portrait: portrait);
      }
      final ItemInList inList = ItemInList(
        item: kept,
        query: s.query ?? spec.query,
        index: i,
        total: s.total ?? s.length,
        listName: spec.kind == BrowseKind.scene ? widget.listName : null,
        playButton: spec.key,
        // Another section or sort is another grid (keyed by it).
        listStillShown: () => mounted && _effective == effective,
      );
      if (width != null) {
        return ForYouFoldable(
          key: ValueKey<String>('entity-fold-${kept.kind.segment}-${kept.id}'),
          itemKey: forYouFoldKeyOf(kept.kind.name, kept.id),
          child: RecentRowCard(
            key: EntityChannelGrid.cardKey(kept),
            card: inList,
            width: width,
            stack: stack,
          ),
        );
      }
      final int? n = spec.groupId == null ? null : list.groupIndexOf(kept.id);
      return ForYouFoldable(
        key: ValueKey<String>('entity-fold-${kept.kind.segment}-${kept.id}'),
        itemKey: forYouFoldKeyOf(kept.kind.name, kept.id),
        child: HomeRowCard(
          key: EntityChannelGrid.cardKey(kept),
          card: inList,
          stack: stack,
          value: n == null ? null : l.sceneGroupIndex(n),
          portrait: portrait,
        ),
      );
    }

    // D172: the skeleton grid stays until the visible cards' pictures are
    // in (at most 0.5 s after the data), then they appear as a unit.
    final Widget skeleton = recent
        ? RecentRowCard.sliver(
            gutter: gutter,
            count: 6,
            item: (BuildContext c, int i, double w) => RecentRowSkeleton(
              key: i == 0 ? EntityChannelGrid._loadingKey : null,
              width: w,
            ),
          )
        : grid(
            8,
            (BuildContext c, int i) => SkeletonMediaCard(
              key: i == 0 ? EntityChannelGrid._loadingKey : null,
              kind: spec.kind.mediaKind,
              portrait: portrait,
            ),
          );
    final Widget? items = switch (s.phase) {
      HomeListPhase.loading => null,
      HomeListPhase.error => SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(gutter),
          child: isAuthRecoveryFailure(s.failure ?? const UnknownFailure(''))
              ? KeyedSubtree(
                  key: const ValueKey<String>('entity-channel-error'),
                  child: AuthRecoveryBlock(failure: s.failure!, compact: true),
                )
              : StateBlock(
                  key: const ValueKey<String>('entity-channel-error'),
                  kind: StateBlockKind.error,
                  title: l.entitySectionFailed(
                    relatedSectionTitle(l, spec.section),
                  ),
                  actionLabel: l.browseRetry,
                  onAction: list.retry,
                  compact: true,
                ),
        ),
      ),
      HomeListPhase.empty => SliverToBoxAdapter(
        child: StateBlock(
          key: const ValueKey<String>('entity-channel-empty'),
          kind: StateBlockKind.empty,
          title: l.entityNoContent,
          compact: true,
        ),
      ),
      HomeListPhase.ready when recent => RecentRowCard.sliver(
        gutter: gutter,
        count: s.length,
        item: (BuildContext c, int i, double w) => card(c, i, width: w),
      ),
      HomeListPhase.ready => grid(
        s.length,
        (BuildContext c, int i) => card(c, i),
      ),
    };
    return SliverMainAxisGroup(
      slivers: <Widget>[
        KeyedSubtree(
          key: ValueKey<String>('entity-channel-grid-${spec.section.name}'),
          child: LoadReveal.sliver(
            // While the page itself is still appearing, its reveal also
            // waits for this list (within its 0.5 s cap).
            placeholder: RevealWait(
              waiting: s.phase == HomeListPhase.loading,
              child: skeleton,
            ),
            child: items == null
                ? null
                : KeyedSubtree(key: widget.itemsKey, child: items),
          ),
        ),
        if (s.phase == HomeListPhase.ready)
          SliverToBoxAdapter(
            child: _ListEnd(state: s, onRetry: list.retry),
          ),
      ],
    );
  }
}

/// The end of a chip's grid: the next page's spinner, its retry, or
/// nothing.
class _ListEnd extends StatelessWidget {
  const _ListEnd({required this.state, required this.onRetry});

  final HomeListState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    // D172 Q4 C: the next page's spinner waits 0.3 s. D217: the page's
    // cards replace it at once when it lands (no 0.5 s hold here).
    final Widget child = SpinnerGate(
      loading: state.loadingMore && state.moreFailure == null,
      holdMinimum: false,
      spinner: Semantics(label: l.homeLoadingMore, child: const StashSpinner()),
      builder: (BuildContext context) => state.moreFailure == null
          ? const SizedBox.shrink()
          : StateBlock(
              key: const ValueKey<String>('entity-channel-more-error'),
              kind: StateBlockKind.error,
              title: l.homeMoreFailed,
              actionLabel: l.browseRetry,
              onAction: onRetry,
              compact: true,
            ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: StashTokens.space4),
      child: Center(child: child),
    );
  }
}
