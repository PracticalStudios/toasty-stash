import 'dart:math' as math;

import 'package:flutter/rendering.dart' show SliverConstraints;
import 'package:flutter/widgets.dart';

import '../../app/shell/window_class.dart';
import '../../app/theme/tokens.dart';
import 'fitted_sliver_list.dart';
import 'media_card_metrics.dart';

/// Columns and card width of a media grid (D28.2 / D28.5: every card is
/// the same 16:9 card, so one rule serves every kind; no size or density
/// options).
///
/// * Portrait window, shorter side under 600 dp (portrait phones):
///   [StashTokens.gridColumnsPhonePortrait] column.
/// * Portrait window, shorter side 600 dp or more (portrait tablets):
///   [StashTokens.gridColumnsTabletPortrait] columns.
/// * Landscape window: as many cards of at least
///   [StashTokens.gridMinCardWidth] as fit the grid's own width (D46, as
///   YouTube), at most [StashTokens.gridColumnsPhoneLandscape] on phones
///   (shorter side under 600 dp); at least one. A pane beside the grid
///   takes columns away, never card size below the minimum.
///
/// Cards stretch to fill the row. Portrait or landscape and phone or
/// tablet come from the window.
@immutable
class MediaGridLayout {
  const MediaGridLayout({required this.columns, required this.cardWidth});

  final int columns;
  final double cardWidth;

  /// Layout for a grid [gridWidth] wide in a window of size [window].
  static MediaGridLayout resolve({
    required Size window,
    required double gridWidth,
    double gap = StashTokens.cardGap,
  }) {
    final bool portrait = window.height >= window.width;
    final int columns = portrait
        ? (window.shortestSide < WindowBreakpoints.medium
              ? StashTokens.gridColumnsPhonePortrait
              : StashTokens.gridColumnsTabletPortrait)
        : math.max(
            1,
            math.min(
              window.shortestSide < WindowBreakpoints.medium
                  ? StashTokens.gridColumnsPhoneLandscape
                  : 1 << 20,
              ((gridWidth + gap) / (StashTokens.gridMinCardWidth + gap))
                  .floor(),
            ),
          );
    final double cardWidth = math.max(
      0,
      (gridWidth - gap * (columns - 1)) / columns,
    );
    return MediaGridLayout(columns: columns, cardWidth: cardWidth);
  }

  /// [resolve] with the window size of [context].
  static MediaGridLayout of(
    BuildContext context, {
    required double gridWidth,
    double gap = StashTokens.cardGap,
  }) => resolve(
    window: MediaQuery.sizeOf(context),
    gridWidth: gridWidth,
    gap: gap,
  );

  /// Layout for the portrait 2:3 gallery covers (D83.10): two covers per
  /// row on phones (either orientation), and on tablets as many covers of
  /// at least [galleryMinCardWidth] as fit the grid's own width (5 on a
  /// 1366 dp landscape tablet; 4 on a 1024 dp portrait one).
  static MediaGridLayout gallery({
    required Size window,
    required double gridWidth,
    double gap = StashTokens.cardGap,
  }) {
    final int columns = window.shortestSide < WindowBreakpoints.medium
        ? 2
        : math.max(
            2,
            ((gridWidth + gap) / (galleryMinCardWidth + gap)).floor(),
          );
    final double cardWidth = math.max(
      0,
      (gridWidth - gap * (columns - 1)) / columns,
    );
    return MediaGridLayout(columns: columns, cardWidth: cardWidth);
  }

  /// [gallery] with the window size of [context].
  static MediaGridLayout galleryOf(
    BuildContext context, {
    required double gridWidth,
    double gap = StashTokens.cardGap,
  }) => gallery(
    window: MediaQuery.sizeOf(context),
    gridWidth: gridWidth,
    gap: gap,
  );

  /// Narrowest portrait gallery cover on a tablet. Chosen so a 1366 dp
  /// landscape tablet's grid width (1318) holds 5 covers and a 1024 dp
  /// portrait one (976) holds 4 (D83.10).
  static const double galleryMinCardWidth = 230;

  @override
  bool operator ==(Object other) =>
      other is MediaGridLayout &&
      other.columns == columns &&
      other.cardWidth == cardWidth;

  @override
  int get hashCode => Object.hash(columns, cardWidth);

  @override
  String toString() => 'MediaGridLayout($columns × $cardWidth)';
}

/// Grid delegate for [MediaGridLayout]: its columns, and a row height from
/// [MediaCardMetrics] at the current text scale (cards never overflow at
/// 200%). Rows are [StashTokens.gridRowGap] apart.
SliverGridDelegate mediaGridDelegate(
  BuildContext context, {
  required double width,
  double spacing = StashTokens.cardGap,
  double rowSpacing = StashTokens.gridRowGap,
  bool hasMenu = false,
}) {
  final MediaGridLayout layout = MediaGridLayout.of(
    context,
    gridWidth: width,
    gap: spacing,
  );
  final double extent = MediaCardMetrics.cardSize(
    context,
    layout.cardWidth,
    hasMenu: hasMenu,
  ).height;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: layout.columns,
    mainAxisExtent: extent,
    crossAxisSpacing: spacing,
    mainAxisSpacing: rowSpacing,
  );
}

/// Media cards laid out by [gridDelegate] (D130 Q2 B). Several columns:
/// a [SliverGrid] of fixed-height rows, so cards line up. One column
/// ([MediaCardMetrics.fitsText]): a [FittedSliverList] whose cards fit
/// their text, rows the delegate's `mainAxisSpacing` apart; a far jump
/// starts at the target (the grid's row height is the estimate), never
/// building every card in between. [anchor] keeps the list's place when
/// the scroll view is built again. Child indices are item indices either
/// way.
Widget mediaCardSliver({
  Key? key,
  required SliverGridDelegate gridDelegate,
  required int itemCount,
  required NullableIndexedWidgetBuilder itemBuilder,
  FittedListAnchor? anchor,
}) {
  final SliverGridDelegate d = gridDelegate;
  if (d is! SliverGridDelegateWithFixedCrossAxisCount ||
      !MediaCardMetrics.fitsText(d.crossAxisCount)) {
    return SliverGrid.builder(
      key: key,
      gridDelegate: d,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
  final double gap = d.mainAxisSpacing;
  final double rowExtent = d.mainAxisExtent ?? 0;
  return FittedSliverList(
    key: key,
    estimatedExtent: rowExtent <= 0 ? 0 : rowExtent + math.max(0, gap),
    anchor: anchor,
    delegate: SliverChildBuilderDelegate((BuildContext context, int i) {
      final Widget? card = itemBuilder(context, i);
      if (card == null || gap <= 0) return card;
      // Every card is wrapped the same way (the last one with no gap), so
      // the last card keeps its element when the next page arrives.
      // Keyed by the card's own key (as the list's KeyedSubtree would),
      // so a card keeps its state when items move.
      final Key? k = card.key;
      return Padding(
        key: k == null ? null : ValueKey<Key>(k),
        padding: EdgeInsets.only(bottom: i == itemCount - 1 ? 0 : gap),
        child: card,
      );
    }, childCount: itemCount),
  );
}

/// A sliver built for its cross-axis extent (a grid's width), built again
/// only when that width changes or this widget rebuilds, not on every
/// scrolled frame.
///
/// A plain `SliverLayoutBuilder` calls its builder on every layout whose
/// constraints changed, and the scroll offset is part of a sliver's
/// constraints: every frame of a scroll made a new grid, which rebuilt
/// every built card (O-F16/O-F17). [builder] gets this widget's own
/// context, so whatever it reads there (the window size, the text scale)
/// rebuilds this widget and so builds the sliver again.
class SliverWidthBuilder extends StatefulWidget {
  const SliverWidthBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, double crossAxisExtent) builder;

  @override
  State<SliverWidthBuilder> createState() => _SliverWidthBuilderState();
}

class _SliverWidthBuilderState extends State<SliverWidthBuilder> {
  Widget? _kept;
  double? _width;

  @override
  Widget build(BuildContext context) {
    _kept = null;
    return SliverLayoutBuilder(
      builder: (BuildContext _, SliverConstraints box) {
        final double width = box.crossAxisExtent;
        final Widget? kept = _kept;
        if (kept != null && width == _width) return kept;
        _width = width;
        return _kept = widget.builder(context, width);
      },
    );
  }
}
