/// Home's web-UI front-page rows of images ("Recently added images", and
/// any other image row) drawn with the 1b card of
/// `mockups/home-galleries/recent-rows.html` (D51.3): a landscape 4:3
/// shelf-style tile, the cover dominant, the title and "⋮" under it, then
/// the first performer and the row's sort value. No like button (D45.1).
/// The whole cover is shown; where it does not fill the frame the empty
/// area is the page colour (D51.4).
///
/// Galleries do not use this card since D97.1: they are the portrait 2:3
/// Browse card everywhere, Home rows included ([usedFor]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/card_menu_kinds.dart';
import 'item_open.dart';
import 'shelf_tile.dart';

/// Columns and tile width of a 1b grid.
typedef RecentGridLayout = ({int columns, double cardWidth, double gap});

/// A Home row card in the 1b style. Tapping a gallery opens its first
/// image, tapping an image opens it (the viewer walks the row); long-press
/// opens the page; "⋮" opens the one card menu (D72.2): the gallery kind
/// (no Like) or the image kind.
class RecentRowCard extends ConsumerWidget {
  const RecentRowCard({
    super.key,
    required this.card,
    required this.width,
    this.stack = ItemStack.home,
  });

  final ItemInList card;
  final double width;
  final ItemStack stack;

  /// Frame shape (1b: 4:3 landscape).
  static const double aspect = 4 / 3;

  /// Narrowest tile in a grid (prototype phone `--lw` 200 px): 2 columns
  /// on phones, 3 on portrait tablets, more in landscape.
  static const double minWidth = 200;

  /// Fewest columns a 1b grid has.
  static const int minColumns = 2;

  /// Whether a row of [kind] uses the 1b card. Galleries do not: since
  /// D97.1 they use the portrait 2:3 Browse card everywhere, Home rows
  /// included.
  static bool usedFor(BrowseKind kind) => kind == BrowseKind.image;

  /// Key of the "⋮" button of the tile for [item].
  static Key menuKeyOf(BrowseItem item) =>
      ValueKey<String>('home-recent-menu-${item.kind.segment}-${item.id}');

  /// Grid layout for a grid [gridWidth] wide in the window of [context].
  static RecentGridLayout layout(BuildContext context, double gridWidth) {
    final bool tablet =
        MediaQuery.sizeOf(context).shortestSide >= WindowBreakpoints.medium;
    // Prototype `.hs` gap: 10 px on phones, 12 px on tablets.
    final double gap = tablet ? 12 : 10;
    final int columns = math.max(
      minColumns,
      ((gridWidth + gap) / (minWidth + gap)).floor(),
    );
    final double cardWidth = math.max(
      0,
      (gridWidth - gap * (columns - 1)) / columns,
    );
    return (columns: columns, cardWidth: cardWidth, gap: gap);
  }

  /// A lazy grid of [count] 1b slots, [gutter] from the sides.
  static Widget sliver({
    required double gutter,
    required int count,
    required Widget Function(BuildContext context, int index, double width)
    item,
  }) => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: gutter),
    sliver: SliverWidthBuilder(
      builder: (BuildContext c, double crossAxisExtent) {
        final RecentGridLayout g = layout(c, crossAxisExtent);
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: g.columns,
            mainAxisExtent: HomeShelfTile.height(c, g.cardWidth, aspect),
            crossAxisSpacing: g.gap,
            mainAxisSpacing: StashTokens.gridRowGap,
          ),
          delegate: SliverChildBuilderDelegate(
            (BuildContext c, int i) => item(c, i, g.cardWidth),
            childCount: count,
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final BrowseItem item = card.item;
    final bool gallery = item.kind == BrowseKind.gallery;
    final String? who = item.performers.isEmpty
        ? null
        : item.performers.first.name;
    final String? value =
        BrowseStrings.sortValue(l, item, card.query.sort.key) ?? item.date;
    final String line = <String>[?who, ?value].join(' · ');
    return HomeShelfTile(
      title: item.title,
      width: width,
      aspect: aspect,
      bestFit: true,
      image: images?.provider(item.imageUrl),
      placeholderSeed: '${item.kind.segment}-${item.id}',
      imageCount: gallery ? item.imageCount : null,
      line: line,
      semanticValue: gallery ? l.browseImagesCount(item.imageCount) : line,
      semanticHint: gallery ? l.galleryCardOpenHint : l.imageCardOpenHint,
      menuKey: menuKeyOf(item),
      onOpen: () => ItemOpen.tap(context, ref, card, stack),
      onDetails: () => ItemOpen.details(ref, card, stack),
      onMenu: gallery
          ? () => ItemOpen.galleryMenu(context, ref, card, stack, like: false)
          : () => unawaited(
              // D72.2: the image kind of the one card menu.
              showImageCardMenu(
                context,
                item: item,
                onOpen: () => ItemOpen.tap(context, ref, card, stack),
              ),
            ),
    );
  }
}

/// A still 1b slot while the row loads, or for a position whose card was
/// dropped from memory (B2-4).
class RecentRowSkeleton extends StatelessWidget {
  const RecentRowSkeleton({
    super.key,
    required this.width,
    this.breathing = true,
  });

  final double width;
  final bool breathing;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ClipRRect(
      borderRadius: const BorderRadius.all(
        Radius.circular(HomeShelfTile.radius),
      ),
      child: SizedBox(
        width: width,
        height: width / RecentRowCard.aspect,
        child: MediaPlaceholder(breathing: breathing),
      ),
    ),
  );
}
