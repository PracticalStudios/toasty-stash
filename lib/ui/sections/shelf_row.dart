import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/pressable.dart';
import '../../app/shell/window_class.dart';
import '../media/media_card.dart';
import '../media/media_grid.dart';
import '../states/load_reveal.dart';
import '../states/skeleton.dart';

/// "See more" end tile of a collapsed shelf (prototype `.see-more-tile`):
/// opens the entity grid, never expands in place (owner rule, MOTION-SPEC
/// §4 Home). Fills the box it is given; a [ShelfRow] gives it a
/// thumbnail-sized 16:9 box with the thumbnail's corners.
class SeeMoreTile extends StatelessWidget {
  const SeeMoreTile({
    super.key,
    required this.label,
    required this.onTap,
    this.sublabel,
  });

  final String label;

  /// For example "1,240 more" (caller-formatted).
  final String? sublabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusThumb),
    );
    return StashPressable(
      onTap: onTap,
      semanticLabel: label,
      semanticValue: sublabel,
      pressScale: StashTokens.pressScaleCard,
      borderRadius: radius,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: p.fill, borderRadius: radius),
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (texts.labelLarge ?? const TextStyle()).copyWith(
                    color: p.link,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (sublabel != null) ...<Widget>[
                  const SizedBox(height: StashTokens.space1),
                  Text(
                    sublabel!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (texts.labelSmall ?? const TextStyle()).copyWith(
                      color: p.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal shelf (Home row, detail "more like this" shelves —
/// prototype `.frow` / `.carousel-track`, tablet `.shelf-track`).
///
/// * Every card is the same 16:9 card (D28.5) at one width per shelf
///   width (D28.2): about 75% of a shelf under 600 dp, so the next card
///   peeks, and about 40% of a wider one — never from the device type.
/// * Slot height comes from [MediaCardMetrics] at the current text scale,
///   so cards never overflow at 200% text.
/// * Built lazily (`ListView.builder`); a bounded window of [itemCount]
///   cards plus an optional [seeMore] tile (PERFORMANCE-BUDGETS: Home row
///   V=20 window is the caller's job).
///
/// States: content · loading ([loading] → skeleton cards announced with
/// [loadingSemanticLabel]) · error ([error] shown under the header, for
/// example a compact `StateBlock` with Retry) · empty (no items → the whole
/// row is hidden, unless [empty] is given).
class ShelfRow extends StatelessWidget {
  const ShelfRow({
    super.key,
    required this.header,
    required this.kind,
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
  final MediaKind kind;
  final int itemCount;

  /// Builds card [index]; it is placed in a slot of the card size.
  final IndexedWidgetBuilder itemBuilder;

  /// Whether the cards carry a "⋮" or heart button (its 48 dp target
  /// counts toward the slot height).
  final bool hasMenu;

  /// Trailing tile (usually [SeeMoreTile]).
  final Widget? seeMore;
  final bool loading;
  final String? loadingSemanticLabel;
  final Widget? error;
  final Widget? empty;
  final int skeletonCount;
  final ScrollController? controller;

  /// On a tablet, rows size their cards close to the D28 grid (Home's For
  /// you: three on a landscape tablet) instead of 40 % of the row (the
  /// Browse hub, dd-r1 F6), a little narrower so [gridPeek] of the next
  /// card shows and the row still reads as scrollable (dd-r2 N4). Phones,
  /// landscape too, keep the 75 % / 40 % rule.
  final bool gridCards;

  /// How much of the next card a [gridCards] row shows.
  static const double gridPeek = 56;

  /// Card width of a [gridCards] row [rowW] wide with [gutter] sides in a
  /// window of size [window]; null where the 75 % / 40 % rule applies.
  static double? gridCardWidth(Size window, double rowW, double gutter) {
    if (window.shortestSide < WindowBreakpoints.medium ||
        rowW < WindowBreakpoints.medium) {
      return null;
    }
    final int n = MediaGridLayout.resolve(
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
                  child: SkeletonMediaCard(kind: kind),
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
                // The "See more" tile takes a thumbnail's place: no card
                // box under it (D28.1).
                child: i < itemCount
                    ? itemBuilder(context, i)
                    : Align(
                        alignment: AlignmentDirectional.topStart,
                        child: AspectRatio(
                          aspectRatio: MediaCardMetrics.aspect,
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
