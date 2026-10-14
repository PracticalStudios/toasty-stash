import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../app/shell/window_class.dart';

/// Columns and tile size of the wall view (C3): a dense, preview-first
/// grid of 16:9 thumbnails with no text under them (prototype `.wall`:
/// tight gaps, titles only over a previewing tile).
///
/// One layout per device (D22/D26.1/D28), no size option:
/// * portrait phone (shorter side under 600 dp): [phonePortraitColumns];
/// * portrait tablet: [tabletPortraitColumns];
/// * landscape: the column count whose tile width lands nearest
///   [landscapeTargetWidth], at least [phonePortraitColumns].
///
/// Tiles are a fixed 16:9 frame for every kind (D28.5); images and
/// galleries are best-fitted inside it.
@immutable
class WallLayout {
  const WallLayout({required this.columns, required this.tileWidth});

  final int columns;
  final double tileWidth;

  double get tileHeight => tileWidth / aspect;

  /// Space between tiles, both ways (prototype `.wall` gap 8, halved for
  /// a denser wall than the 12 dp card grid).
  static const double gap = 4;
  static const double aspect = 16 / 9;
  static const int phonePortraitColumns = 2;
  static const int tabletPortraitColumns = 3;

  /// Tile width landscape windows aim for.
  static const double landscapeTargetWidth = 200;

  /// Corner radius of a tile (the small radius of D18.1).
  static const double radius = 6;

  static WallLayout resolve({required Size window, required double width}) {
    final bool portrait = window.height >= window.width;
    final int columns = portrait
        ? (window.shortestSide < WindowBreakpoints.medium
              ? phonePortraitColumns
              : tabletPortraitColumns)
        : math.max(
            phonePortraitColumns,
            ((width + gap) / (landscapeTargetWidth + gap)).round(),
          );
    return WallLayout(
      columns: columns,
      tileWidth: math.max(0, (width - gap * (columns - 1)) / columns),
    );
  }

  static WallLayout of(BuildContext context, {required double width}) =>
      resolve(window: MediaQuery.sizeOf(context), width: width);

  SliverGridDelegate get delegate => SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    mainAxisExtent: tileHeight,
    crossAxisSpacing: gap,
    mainAxisSpacing: gap,
  );

  @override
  bool operator ==(Object other) =>
      other is WallLayout &&
      other.columns == columns &&
      other.tileWidth == tileWidth;

  @override
  int get hashCode => Object.hash(columns, tileWidth);

  @override
  String toString() => 'WallLayout($columns × $tileWidth)';
}
