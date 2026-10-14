/// A portrait gallery shelf (D97.1/D28.2): a horizontal row of 2:3
/// [BrowseItemCard]s, the shape every gallery card has since D97.1.
///
/// The generic `ShelfRow` sizes its slots for the 16:9 D28 card, so a
/// portrait card inside it would overflow; the two callers that draw
/// gallery shelves (an entity page's related galleries, the Browse hub)
/// use this one instead. The card width rule is ShelfRow's (about 75% of
/// a phone-wide row, about 40% of a wider one; the D28 grid columns with
/// [gridCards] on tablets), only the slot height is the portrait card's.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../ui/media/media_card.dart';
import '../../../ui/media/media_grid.dart';
import '../../../ui/states/load_reveal.dart';
import '../../../ui/states/skeleton.dart';

/// Horizontal shelf of portrait gallery cards. States: content · loading
/// (skeletons announced with [loadingSemanticLabel]) · error (shown under
/// the header) · empty (nothing is drawn unless [empty] is given).
class GalleryShelf extends StatelessWidget {
  const GalleryShelf({
    super.key,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    this.hasMenu = false,
    this.seeMore,
    this.loading = false,
    this.loadingSemanticLabel,
    this.error,
    this.empty,
    this.skeletonCount = 4,
    this.controller,
    this.gridCards = false,
  });

  final Widget header;
  final int itemCount;

  /// Builds card [index]; it is placed in a portrait card's slot.
  final IndexedWidgetBuilder itemBuilder;

  /// Whether the cards carry a "⋮" or heart button (its 48 dp target
  /// counts toward the slot height).
  final bool hasMenu;

  /// Trailing tile (usually [SeeMoreTile], sized as a portrait thumb).
  final Widget? seeMore;
  final bool loading;
  final String? loadingSemanticLabel;
  final Widget? error;
  final Widget? empty;
  final int skeletonCount;
  final ScrollController? controller;

  /// On a tablet, size the covers like the gallery grid (the hub's look)
  /// instead of 40% of the row, a little narrower so the next cover peeks
  /// and the row still reads as scrollable.
  final bool gridCards;

  /// How much of the next cover a [gridCards] row shows.
  static const double gridPeek = 56;

  /// Cover width of a [gridCards] row [rowW] wide with [gutter] sides in
  /// a window of size [window]; null where the 75% / 40% rule applies.
  static double? gridCardWidth(Size window, double rowW, double gutter) {
    if (window.shortestSide < WindowBreakpoints.medium ||
        rowW < WindowBreakpoints.medium) {
      return null;
    }
    final int n = MediaGridLayout.gallery(
      window: window,
      gridWidth: rowW - 2 * gutter,
    ).columns;
    return math.max(
      0,
      (rowW - gutter - n * StashTokens.cardGap - gridPeek) / n,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!loading && error == null && itemCount == 0 && empty == null) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double rowW = c.maxWidth;
        final double gutter = rowW < StashTokens.roomyContentWidth
            ? StashTokens.gutterCompact
            : StashTokens.gutterRoomy;
        final double cardW =
            (gridCards
                ? gridCardWidth(MediaQuery.sizeOf(context), rowW, gutter)
                : null) ??
            MediaCardMetrics.shelfCardWidth(rowW);
        final double slotH = MediaCardMetrics.cardSize(
          context,
          cardW,
          hasMenu: hasMenu,
          portrait: true,
        ).height;

        // D172: the skeleton row stays until the visible cards' pictures
        // are in (at most 0.5 s after the data), then the row appears as
        // a unit (Q2 B, Q5 C).
        final Widget skeleton = SkeletonRegion(
          semanticLabel: loadingSemanticLabel ?? '',
          child: SizedBox(
            height: slotH,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: gutter),
              itemExtent: cardW + StashTokens.cardGap,
              itemCount: skeletonCount,
              itemBuilder: (BuildContext context, int i) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: StashTokens.cardGap,
                ),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: const SkeletonMediaCard(
                    kind: MediaKind.gallery,
                    portrait: true,
                  ),
                ),
              ),
            ),
          ),
        );
        final Widget? body;
        if (loading) {
          body = null;
        } else if (error != null) {
          body = error!;
        } else if (itemCount == 0) {
          body = empty!;
        } else {
          final int total = itemCount + (seeMore == null ? 0 : 1);
          body = SizedBox(
            height: slotH,
            child: ListView.builder(
              controller: controller,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: gutter),
              itemExtent: cardW + StashTokens.cardGap,
              itemCount: total,
              itemBuilder: (BuildContext context, int i) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: StashTokens.cardGap,
                ),
                child: i < itemCount
                    ? itemBuilder(context, i)
                    : Align(
                        alignment: AlignmentDirectional.topStart,
                        child: AspectRatio(
                          aspectRatio: MediaCardMetrics.portraitAspect,
                          child: seeMore,
                        ),
                      ),
              ),
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            header,
            LoadReveal(placeholder: skeleton, child: body),
          ],
        );
      },
    );
  }
}
