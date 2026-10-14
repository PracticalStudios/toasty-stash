/// Home "For you" as drawn (D45.2): rows of 16:9 scene cards (the D28
/// columns) with the engine's gallery picks gathered into "Photo sets"
/// shelves between them ([layoutForYou]). One lazy `SliverList` whose
/// entries are card rows and shelves: only what is on screen is built.
/// No like button on any Home card or shelf (D45.1).
library;

import '../../foryou/ui/foryou_card_feedback.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderSliverList;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_play_list.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/thumbs/card_thumb_scroll_follow.dart';
import '../../browse/thumbs/card_thumb_warmup.dart';
import '../../browse/ui/browse_card.dart';
import '../../browse/ui/gallery_card_actions.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../domain/foryou_shelves.dart';
import '../home_routes.dart';
import '../state/home_lists.dart';
import 'item_open.dart' show openPerformer;
import 'photo_set_shelf.dart';

/// Key of For you's card for [item] (a scene card or a shelf cover).
Key forYouCardKey(BrowseItem item) =>
    ValueKey<String>('home-card-foryou-${item.kind.segment}-${item.id}');

void _details(WidgetRef ref, BrowseItem item) => ref
    .read(navIntentsProvider)
    .push(HomeRoutes.detail(item.kind, item.id, title: item.title));

/// For you's list below the chip bar.
class ForYouSliver extends ConsumerStatefulWidget {
  const ForYouSliver({super.key, required this.state, required this.gutter});

  final HomeListState state;
  final double gutter;

  /// Key of the shelf whose first set sits at [position].
  static Key shelfKey(int position) =>
      ValueKey<String>('home-shelf-foryou-$position');

  @override
  ConsumerState<ForYouSliver> createState() => _ForYouSliverState();
}

class _ForYouSliverState extends ConsumerState<ForYouSliver> {
  /// Thumbnail read-ahead of this list (D113.1).
  late final CardThumbWarmup _thumbs = CardThumbWarmup(
    loader: () => ref.read(sessionImageLoaderProvider),
  );

  /// The scroll's signed delta for [_thumbs]: scrolling back up turns the
  /// band upward (a list that only built cards never did after D113.1).
  late final CardThumbScrollFollow _scrollFollow = CardThumbScrollFollow(
    _thumbs,
  );

  @override
  void didUpdateWidget(ForYouSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A replaced list (a style switch, a new order) starts warming again.
    if (oldWidget.state.generation != widget.state.generation) {
      _scrollFollow.reset();
    }
  }

  @override
  void dispose() {
    _scrollFollow.dispose();
    _thumbs.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeListState s = widget.state;
    _scrollFollow.follow(context, (int j) => s.itemAt(j)?.imageUrl);
    // Home's list spans the window (no side panes).
    final double width = MediaQuery.sizeOf(context).width - 2 * widget.gutter;
    final MediaGridLayout grid = MediaGridLayout.of(context, gridWidth: width);
    final double extent = MediaCardMetrics.cardSize(
      context,
      grid.cardWidth,
      hasMenu: true,
    ).height;
    final List<BrowseKind> kinds = s.kinds.length > s.length
        ? s.kinds.sublist(0, s.length)
        : s.kinds;
    final List<ForYouRow> rows = _layout(
      kinds: kinds,
      columns: grid.columns,
      band: ForYouShelfBand.of(MediaQuery.sizeOf(context)),
      state: s,
    );
    return _GrowingSliverList(
      delegate: SliverChildBuilderDelegate(
        (BuildContext c, int r) => switch (rows[r]) {
          final ForYouShelfRow shelf => _shelf(c, ref, s, shelf),
          final ForYouCardRow row => _cards(s, row, grid, extent),
        },
        childCount: rows.length,
      ),
    );
  }

  /// D145: appending must not withdraw or regroup the saved page's tail.
  List<ForYouRow> _layout({
    required List<BrowseKind> kinds,
    required int columns,
    required ForYouShelfBand band,
    required HomeListState state,
  }) {
    List<ForYouRow> layout(
      List<BrowseKind> part,
      bool complete, {
      int firstPage = homePageSize,
    }) => layoutForYou(
      kinds: part,
      columns: columns,
      firstPage: firstPage,
      complete: complete,
      band: band,
    );
    final int saved = state.savedPrefix;
    if (saved == 0 || saved > kinds.length) {
      return layout(kinds, state.exhausted);
    }
    final List<ForYouRow> rows = layout(kinds.sublist(0, saved), true);
    bool hasShelf = rows.any((ForYouRow row) => row is ForYouShelfRow);
    for (final ForYouRow row in layout(
      kinds.sublist(saved),
      state.exhausted,
      firstPage: state.savedAppendPageSize,
    )) {
      final List<int> positions = <int>[
        for (final int p in row.positions) p + saved,
      ];
      if (row is ForYouShelfRow) {
        rows.add(ForYouShelfRow(positions, first: !hasShelf));
        hasShelf = true;
      } else {
        rows.add(ForYouCardRow(positions));
      }
    }
    return rows;
  }

  Widget _cards(
    HomeListState s,
    ForYouCardRow row,
    MediaGridLayout grid,
    double extent,
  ) {
    Widget slot(int p) {
      _thumbs.noteBuilt(p, (int j) => s.itemAt(j)?.imageUrl);
      final BrowseItem? item = s.itemAt(p);
      // A position whose card was dropped (B2-4): a still placeholder
      // keeps its place (For you pages are not read again).
      final Widget card = item == null
          ? SkeletonMediaCard(
              key: ValueKey<String>('home-dropped-foryou-$p'),
              kind: BrowseKind.scene.mediaKind,
            )
          : ForYouFoldable(
              itemKey: forYouFoldKeyOf(item.kind.name, item.id),
              neverKeys: forYouNeverFoldKeysOf(item),
              child: ForYouCard(
                key: forYouCardKey(item),
                items: s.items,
                index: p - s.head,
              ),
            );
      return card;
    }

    // dd-r1 F15: a row whose every card is folded (Less like this, Never
    // show) shrinks to the fold's one compact row; a row with a card still
    // shown keeps the card height, so the columns stay aligned.
    final List<(String?, List<String>)> keys = <(String?, List<String>)>[
      for (final int p in row.positions)
        switch (s.itemAt(p)) {
          final BrowseItem item => (
            forYouFoldKeyOf(item.kind.name, item.id),
            forYouNeverFoldKeysOf(item),
          ),
          null => (null, const <String>[]),
        },
    ];
    return Consumer(
      builder: (BuildContext c, WidgetRef ref, Widget? _) {
        final bool folded = ref.watch(
          forYouFoldsProvider.select(
            (Map<String, ForYouFold> m) =>
                keys.isNotEmpty &&
                keys.every(
                  ((String?, List<String>) k) =>
                      forYouFoldOf(m, k.$1, k.$2) != null,
                ),
          ),
        );
        return Padding(
          padding: EdgeInsets.fromLTRB(
            widget.gutter,
            0,
            widget.gutter,
            StashTokens.gridRowGap,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int k = 0; k < row.positions.length; k++) ...<Widget>[
                if (k > 0) const SizedBox(width: StashTokens.cardGap),
                SizedBox(
                  width: grid.cardWidth,
                  // D130 Q2 B: one column fits each card to its text.
                  height: folded || MediaCardMetrics.fitsText(grid.columns)
                      ? null
                      : extent,
                  child: slot(row.positions[k]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _shelf(
    BuildContext context,
    WidgetRef ref,
    HomeListState s,
    ForYouShelfRow shelf,
  ) => PhotoSetShelf(
    key: ForYouSliver.shelfKey(shelf.positions.first),
    items: <BrowseItem?>[for (final int p in shelf.positions) s.itemAt(p)],
    gutter: widget.gutter,
    coverKey: forYouCardKey,
    onOpen: (BrowseItem item) => GalleryCardActions.open(context, item.id),
    onDetails: (BrowseItem item) => _details(ref, item),
    onMenu: (BrowseItem item) => unawaited(
      GalleryCardActions.showMenu(
        context,
        title: item.title,
        onDetails: () => _details(ref, item),
        post: GalleryCardActions.likePostOf(item),
        home: true,
      ),
    ),
  );
}

/// A `SliverList` that lays out again whenever its parent rebuilds it
/// (a page arrived). A plain one keeps the scroll extent it estimated for
/// its old row count while the new rows lie beyond the built ones, so the
/// list would look short and read page after page without a scroll.
/// Rebuilds happen per state change (pages, loading flags), never per
/// scroll frame.
class _GrowingSliverList extends SliverList {
  const _GrowingSliverList({required super.delegate});

  @override
  void updateRenderObject(BuildContext context, RenderSliverList renderObject) {
    super.updateRenderObject(context, renderObject);
    renderObject.markNeedsLayout();
  }
}

/// A "For you" card: a scene plays at once with the For you scenes shown
/// as its queue; a gallery opens its images in the viewer (O-F24), its
/// page in the Home stack on long-press or "⋮" → Details. The menus hold
/// no Like on Home (D45.1).
class ForYouCard extends ConsumerWidget {
  const ForYouCard({super.key, required this.items, required this.index});

  final List<BrowseItem> items;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseItem item = items[index];
    final bool scene = item.kind == BrowseKind.scene;
    void play() {
      final List<String> ids = <String>[
        for (final BrowseItem i in items)
          if (i.kind == BrowseKind.scene) i.id,
      ];
      SceneCardActions.play(
        context,
        ref,
        item.id,
        inList: SceneInList(FixedPlayListSource(ids), ids.indexOf(item.id)),
      );
    }

    final bool gallery = item.kind == BrowseKind.gallery;
    final Widget cardWidget = BrowseItemCard(
      item: item,
      // D97.1: the portrait 2:3 gallery card is the gallery card everywhere.
      portrait: gallery,
      onTap: scene
          ? play
          : gallery
          ? () => GalleryCardActions.open(context, item.id)
          : () => _details(ref, item),
      onLongPress: scene || gallery ? () => _details(ref, item) : null,
      onMenu: gallery
          ? () => unawaited(
              GalleryCardActions.showMenu(
                context,
                title: item.title,
                onDetails: () => _details(ref, item),
                post: GalleryCardActions.likePostOf(item),
                home: true,
              ),
            )
          : scene
          ? () => unawaited(
              SceneCardActions.showMenu(
                context,
                ref,
                sceneId: item.id,
                title: item.title,
                onDetails: () => _details(ref, item),
                likePost: SceneCardActions.likePostOf(item),
                like: false,
                rating100: item.rating100,
              ),
            )
          : null,
      semanticHint: scene
          ? l.sceneCardPlayHint
          : gallery
          ? l.galleryCardOpenHint
          : l.sceneOpenHint,
    );
    // D66.1: the small performer circle opens that performer's page; the
    // rest of the card keeps its own tap.
    if (item.performers.isEmpty) return cardWidget;
    return CardPerformerTap(
      onTap: () => openPerformer(
        ref,
        item.performers.first.id,
        item.performers.first.name,
        fromCard: item.kind,
      ),
      semanticLabel: l.openPerformerSemantic(item.performers.first.name),
      child: cardWidget,
    );
  }
}
