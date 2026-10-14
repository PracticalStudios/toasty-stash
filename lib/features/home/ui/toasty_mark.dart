import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The Toasty Stash mark drawn as a vector (D177), from
/// `branding/toaster/cardboard-toaster-caramel-charcoal.svg` without its
/// charcoal background square. Sharp at any pixel density, no image
/// decoding. Full colour on every theme (D149).
///
/// The widget is exactly as tall as the drawn art ([height]) and as wide
/// as the art's aspect ratio gives, with no transparent margin, so
/// the box's edges are the art's edges.
class ToastyMark extends StatelessWidget {
  const ToastyMark({super.key, this.height = 20});

  /// Drawn height of the art in dp.
  final double height;

  /// Drawn width of the art in dp for a given [height].
  static double widthFor(double height) =>
      height * ToastyMarkPainter.artWidth / ToastyMarkPainter.artHeight;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(widthFor(height), height),
        painter: const ToastyMarkPainter(),
      ),
    );
  }
}

/// Paints the mark scaled so its art bounds fill the canvas.
class ToastyMarkPainter extends CustomPainter {
  const ToastyMarkPainter();

  // Art bounds in the SVG's own coordinates (viewBox 0 44 512 512),
  // measured from the rendered art.
  static const double artLeft = 56;
  static const double artTop = 142;
  static const double artWidth = 402;
  static const double artHeight = 310;

  static const Color _caramel = Color(0xFFB48455);
  static const Color _toast = Color(0xFFFFE1A3);

  // The Stash box in the path's own coordinates; [_box] maps it into the
  // SVG's space (translate(56 180) scale(2) translate(-180.90625
  // -335.34375)).
  static final Path _boxRaw = Path()
    ..moveTo(281.375, 335.34375)
    ..lineTo(197.0625, 359.875)
    ..lineTo(180.90625, 380.3125)
    ..lineTo(254.28125, 405.90625)
    ..lineTo(275.5625, 380.09375)
    ..lineTo(281.15625, 382.46875)
    ..lineTo(286.75, 380.09375)
    ..lineTo(308.90625, 406.5625)
    ..lineTo(381.625, 380.75)
    ..lineTo(364.625, 358.59375)
    ..lineTo(281.375, 335.34375)
    ..close()
    ..moveTo(281.375, 342.03125)
    ..lineTo(340.34375, 359.4375)
    ..lineTo(281.375, 376.0)
    ..lineTo(221.78125, 358.78125)
    ..lineTo(281.375, 342.03125)
    ..close()
    ..moveTo(286.0, 393.21875)
    ..lineTo(285.78125, 471.09375)
    ..lineTo(364.09375, 439.03125)
    ..lineTo(364.3125, 395.375)
    ..lineTo(305.59375, 414.71875)
    ..lineTo(288.375, 393.21875)
    ..lineTo(286.0, 393.21875)
    ..close()
    ..moveTo(274.71875, 393.4375)
    ..lineTo(257.5, 414.9375)
    ..lineTo(198.78125, 395.59375)
    ..lineTo(199.0, 439.25)
    ..lineTo(277.3125, 471.3125)
    ..lineTo(277.09375, 393.4375)
    ..lineTo(274.71875, 393.4375)
    ..close();

  static final Path _box = _boxRaw.transform(
    (Matrix4.identity()
          ..translateByDouble(56, 180, 0, 1)
          ..scaleByDouble(2, 2, 1, 1)
          ..translateByDouble(-180.90625, -335.34375, 0, 1))
        .storage,
  );

  static final Path _toastTop = Path()
    ..moveTo(0, 0)
    ..lineTo(512, 0)
    ..lineTo(512, 230.625)
    ..lineTo(374.875, 230.625)
    ..lineTo(256.9375, 264.3125)
    ..lineTo(136.5625, 229.875)
    ..lineTo(0, 229.875)
    ..close();

  static final Path _boxFront = Path()
    ..moveTo(0, 226.875)
    ..lineTo(136.5625, 226.875)
    ..lineTo(256.9375, 261.3125)
    ..lineTo(374.875, 227.625)
    ..lineTo(512, 227.625)
    ..lineTo(512, 512)
    ..lineTo(0, 512)
    ..close();

  static final Path _slice = Path()
    ..moveTo(6, 60)
    ..lineTo(6, -84)
    ..cubicTo(-2, -91, -3, -104, 5, -112)
    ..cubicTo(14, -121, 27, -121, 37, -112)
    ..cubicTo(49, -122, 62, -121, 72, -112)
    ..cubicTo(81, -102, 82, -89, 73, -84)
    ..lineTo(73, 60)
    ..close();

  static final Path _lever = Path()
    ..moveTo(373, 351)
    ..lineTo(400, 341)
    ..lineTo(400, 354)
    ..lineTo(373, 364)
    ..close();

  static final double _skew = math.tan(16.4 * math.pi / 180);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / artWidth, size.height / artHeight);
    canvas.translate(-artLeft, -artTop);
    const Rect layer = Rect.fromLTWH(0, 0, 512, 600);

    // The box, with the lever slot cut out of it (the SVG's mask).
    void box() {
      canvas.saveLayer(layer, Paint());
      canvas.drawPath(_box, Paint()..color = _caramel);
      canvas.drawLine(
        const Offset(382, 332),
        const Offset(382, 375),
        Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    box();

    // The two slices, only above the box's front edge.
    canvas.save();
    canvas.clipPath(_toastTop);
    for (final (double x, double y) in <(double, double)>[
      (242, 240),
      (182, 257),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.skew(0, _skew);
      canvas.scale(1.15, 0.82);
      canvas.drawPath(_slice, Paint()..color = _toast);
      canvas.drawPath(
        _slice,
        Paint()
          ..color = _caramel
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
    canvas.restore();

    // The box's front, drawn again over the slices.
    canvas.save();
    canvas.clipPath(_boxFront);
    box();
    canvas.restore();

    canvas.drawPath(_lever, Paint()..color = _toast);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ToastyMarkPainter oldDelegate) => false;
}
