import 'package:flutter/material.dart';

import '../../app/shell/window_class.dart';
import '../../app/theme/tokens.dart';

/// Stash entity kinds that have a media card.
enum MediaKind { scene, image, gallery, performer, studio, tag, group }

/// Layout facts shared by [StashMediaCard], skeleton cards, shelves and
/// grids, so a slot's height always matches the card inside it at any
/// text scale (no overflow at 200%, no clipped title).
///
/// Every card has the same shape (D28.1, D28.5): a 16:9 thumbnail, then
/// [StashTokens.cardMetaGap], then the title (2 lines) and one line under
/// it, beside the optional performer picture and "⋮" button. Gallery
/// cards are portrait 2:3 covers (D83.10, [portraitAspect]), with the
/// same block under the cover.
abstract final class MediaCardMetrics {
  /// Thumbnail aspect, the same for every kind (D28.5).
  static const double aspect = StashTokens.aspectLandscape;

  /// Portrait cover aspect of a gallery card (D83.10): 2:3, most gallery
  /// covers being portrait photos.
  static const double portraitAspect = 2 / 3;

  /// Thumbnail aspect: 2:3 when [portrait] (D83.10), else 16:9 (D28.5).
  static double aspectFor({bool portrait = false}) =>
      portrait ? portraitAspect : aspect;

  /// Title lines under the thumbnail.
  static const int titleLines = 2;

  /// Title style inside a card.
  static TextStyle titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall ?? const TextStyle();

  /// Style of the line under the title (names, "+N", sorted-by value).
  static TextStyle lineStyle(BuildContext context) =>
      (Theme.of(context).textTheme.bodySmall ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w400,
      );

  /// Height of [lines] real lines of [style] at the current text scale,
  /// measured the way a [Text] lays them out (font metrics and the style's
  /// own line height, not the font size alone). Skeleton text rows use it
  /// so a placeholder line is exactly as tall as the line it stands in for
  /// at any text scale (D172). Cost: one small [TextPainter] layout.
  static double lineHeight(
    BuildContext context,
    TextStyle style, {
    int lines = 1,
  }) => _lines(context, style, lines);

  static double _lines(BuildContext context, TextStyle style, int lines) {
    if (lines <= 0) return 0;
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: List<String>.filled(lines, 'Ag').join('\n'),
        style: style,
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: lines,
    )..layout();
    final double h = tp.height;
    tp.dispose();
    return h;
  }

  /// Height of the title and line block at the current text scale.
  static double textHeight(BuildContext context) =>
      _lines(context, titleStyle(context), titleLines) +
      StashTokens.cardLineGap +
      _lines(context, lineStyle(context), 1);

  /// Height of the block under the thumbnail. [hasMenu]: a "⋮" (or heart
  /// toggle) keeps its 48 dp target inside the block; the target starts
  /// at the block's top, so its glyph sits beside the title's first line.
  static double metaHeight(BuildContext context, {bool hasMenu = false}) {
    double h =
        StashTokens.cardMetaGap +
        _max(textHeight(context), StashTokens.cardAvatar);
    if (hasMenu) h = _max(h, StashTokens.minTouchTarget);
    return h.ceilToDouble() + 1;
  }

  static double _max(double a, double b) => a > b ? a : b;

  /// Full card size for a given [width]. [portrait] sizes a 2:3 cover
  /// card (D83.10); otherwise the card is the 16:9 shape (D28.5).
  static Size cardSize(
    BuildContext context,
    double width, {
    bool hasMenu = false,
    bool portrait = false,
  }) => Size(
    width,
    width / aspectFor(portrait: portrait) +
        metaHeight(context, hasMenu: hasMenu),
  );

  /// Whether cards in a list of [columns] columns fit their text (D130
  /// Q2 B): a one-column list sizes each card to its title and line, so a
  /// short card leaves no blank band; grids and shelves keep the fixed
  /// [cardSize] so their rows line up.
  static bool fitsText(int columns) => columns == 1;

  /// Shelf card width in a shelf [rowWidth] wide (D28.2): about 75% of a
  /// phone-wide shelf, so the next card peeks; about 40% of a wider one.
  /// Decided from the shelf's own width, never the device.
  static double shelfCardWidth(double rowWidth) =>
      rowWidth *
      (rowWidth < WindowBreakpoints.medium
          ? StashTokens.shelfCardFractionCompact
          : StashTokens.shelfCardFractionWide);
}
