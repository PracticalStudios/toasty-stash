import 'package:flutter/widgets.dart';

import 'toast_icons.dart';

/// The five Classic bottom-bar glyphs: the cleaned-up Stash Champ set
/// (D159 follow-up, D164.6, D165.3), replacing the original play-gem
/// artwork (D72.1).
///
/// Each glyph is drawn on one 24-unit grid with a 1.75 stroke and round
/// caps/joins; the selected glyph is the filled variant. Every path below
/// is a direct translation of the approved SVGs in
/// `branding/classic-icons/` (`<name>-outline.svg` / `<name>-filled.svg`),
/// same coordinates. Home is a plain house with an open doorway (no play
/// triangle); Settings is a gear around a round hub (no play triangle);
/// Reels keeps its play cutout. Saved and Search stay Material glyphs.
enum ChampNavGlyph { home, browse, reels, feed, settings }

/// Bottom-bar icon. Draws [glyph] as outline (unselected) or the filled
/// variant (selected) from the 24-unit grid, scaled to [size]. With [toast]
/// set it draws the D159 toast artwork instead.
///
/// The colour follows the surrounding [IconTheme] unless [color] is given,
/// so the bar's selected/unselected colours keep working.
class ChampNavIcon extends StatelessWidget {
  const ChampNavIcon({
    super.key,
    required this.glyph,
    required this.selected,
    this.size = 24,
    this.color,
    this.toast = false,
  });

  /// The design grid the paths are authored on.
  static const double grid = 24;

  /// The SVG stroke width at 1× (the SVGs' `stroke-width`).
  static const double strokeWidth = 1.75;

  final ChampNavGlyph glyph;
  final bool selected;
  final double size;
  final Color? color;

  /// D159: opt into toast artwork instead of the Classic painter.
  final bool toast;

  @override
  Widget build(BuildContext context) {
    if (toast) {
      return ToastIcon(
        glyph: ToastGlyph.values.byName(glyph.name),
        selected: selected,
        size: size,
        color: color,
      );
    }
    final IconThemeData iconTheme = IconTheme.of(context);
    final Color base =
        color ?? iconTheme.color ?? IconThemeData.fallback().color!;
    // Same as ToastIcon: the surrounding IconTheme opacity is part of the ink.
    final Color resolved = base.withValues(
      alpha: base.a * (iconTheme.opacity ?? 1),
    );
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ChampNavPainter(
          glyph: glyph,
          selected: selected,
          color: resolved,
        ),
      ),
    );
  }
}

class _ChampNavPainter extends CustomPainter {
  const _ChampNavPainter({
    required this.glyph,
    required this.selected,
    required this.color,
  });

  final ChampNavGlyph glyph;
  final bool selected;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / ChampNavIcon.grid);
    final _Glyph art = _art[glyph]!;
    final Paint fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    if (selected) {
      canvas.drawPath(art.filled, fill);
    } else {
      final Paint stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = ChampNavIcon.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      canvas.drawPath(art.outline, stroke);
      final Path? solid = art.outlineSolid;
      if (solid != null) canvas.drawPath(solid, fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChampNavPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.selected != selected ||
      oldDelegate.color != color;

  // Built once; painting never constructs paths.
  static final Map<ChampNavGlyph, _Glyph> _art = <ChampNavGlyph, _Glyph>{
    ChampNavGlyph.home: _home(),
    ChampNavGlyph.browse: _browse(),
    ChampNavGlyph.reels: _reels(),
    ChampNavGlyph.feed: _feed(),
    ChampNavGlyph.settings: _settings(),
  };
}

/// One glyph's artwork: the stroked [outline], an optional solid part of
/// the outline state ([outlineSolid], the Reels play), and the [filled]
/// selected state (even-odd, so cutouts stay transparent).
class _Glyph {
  const _Glyph({
    required this.outline,
    required this.filled,
    this.outlineSolid,
  });
  final Path outline;
  final Path filled;
  final Path? outlineSolid;
}

/// The (x, y) pairs in [xy] as points.
List<Offset> _points(List<double> xy) => <Offset>[
  for (int i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1]),
];

/// A closed polygon through [xy] (x, y pairs).
Path _polygon(List<double> xy) => Path()..addPolygon(_points(xy), true);

// --- home: M12 3.5L3.5 10.5H5V18.5L6.5 20H9.5V13H14.5V20H17.5L19 18.5
//     V10.5H20.5Z. Short eaves, clipped base corners, and an open doorway
//     (outside the shape), so the same path is the outline and the fill.
const List<double> _homePts = <double>[
  12, 3.5, 3.5, 10.5, 5, 10.5, 5, 18.5, 6.5, 20, 9.5, 20, 9.5, 13, //
  14.5, 13, 14.5, 20, 17.5, 20, 19, 18.5, 19, 10.5, 20.5, 10.5,
];

_Glyph _home() =>
    _Glyph(outline: _polygon(_homePts), filled: _polygon(_homePts));

// --- browse: four clipped tiles, 6 × 6 with 1-unit bevels, at
//     (4.75, 4.5), (13.25, 4.5), (4.75, 13.5), (13.25, 13.5).
Path _browseTiles() {
  final Path p = Path();
  for (final (double x, double y) in const <(double, double)>[
    (4.75, 4.5),
    (13.25, 4.5),
    (4.75, 13.5),
    (13.25, 13.5),
  ]) {
    p.addPolygon(
      _points(<double>[
        x + 1, y, x + 5, y, x + 6, y + 1, x + 6, y + 5, //
        x + 5, y + 6, x + 1, y + 6, x, y + 5, x, y + 1,
      ]),
      true,
    );
  }
  return p;
}

_Glyph _browse() => _Glyph(outline: _browseTiles(), filled: _browseTiles());

// --- reels: M6 4.5H18L19.5 6V18L18 19.5H6L4.5 18V6Z with the play
//     M10.25 9.25V14.75L15 12Z: solid in the outline state, a cutout in
//     the filled state.
const List<double> _reelsBody = <double>[
  6,
  4.5,
  18,
  4.5,
  19.5,
  6,
  19.5,
  18,
  18,
  19.5,
  6,
  19.5,
  4.5,
  18,
  4.5,
  6,
];
const List<double> _reelsPlay = <double>[10.25, 9.25, 10.25, 14.75, 15, 12];

_Glyph _reels() => _Glyph(
  outline: _polygon(_reelsBody),
  outlineSolid: _polygon(_reelsPlay),
  filled: Path()
    ..fillType = PathFillType.evenOdd
    ..addPolygon(_points(_reelsBody), true)
    ..addPolygon(_points(_reelsPlay), true),
);

// --- feed: the bolt M13.5 3.5L6.5 12H11L10.5 20.5L17.5 12H13Z.
const List<double> _feedPts = <double>[
  13.5,
  3.5,
  6.5,
  12,
  11,
  12,
  10.5,
  20.5,
  17.5,
  12,
  13,
  12,
];

_Glyph _feed() =>
    _Glyph(outline: _polygon(_feedPts), filled: _polygon(_feedPts));

// --- settings: an eight-tooth gear (M10.5 3H13.5L14 5.4 ... L10 5.4Z)
//     around a round hub (circle 12,12 r3): stroked rim + hub ring when
//     outlined, a solid gear with the hub punched out when selected.
const List<double> _gearPts = <double>[
  10.5, 3, 13.5, 3, 14, 5.4, 15.6, 6.1, 17.7, 4.7, 19.3, 6.3, 17.9, 8.4, //
  18.6, 10, 21, 10.5, 21, 13.5, 18.6, 14, 17.9, 15.6, 19.3, 17.7, //
  17.7, 19.3, 15.6, 17.9, 14, 18.6, 13.5, 21, 10.5, 21, 10, 18.6, //
  8.4, 17.9, 6.3, 19.3, 4.7, 17.7, 6.1, 15.6, 5.4, 14, 3, 13.5, //
  3, 10.5, 5.4, 10, 6.1, 8.4, 4.7, 6.3, 6.3, 4.7, 8.4, 6.1, 10, 5.4,
];

Path _gearWithHub() => Path()
  ..fillType = PathFillType.evenOdd
  ..addPolygon(_points(_gearPts), true)
  ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3));

_Glyph _settings() => _Glyph(outline: _gearWithHub(), filled: _gearWithHub());
