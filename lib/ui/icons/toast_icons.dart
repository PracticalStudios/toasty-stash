import 'package:flutter/widgets.dart';

/// D159 artwork translated directly from branding/toaster/nav-icons SVGs.
/// A 24-unit grid, round strokes, and transparent selected-state cutouts.
enum ToastGlyph { home, reels, feed, browse, saved, settings }

class ToastIcon extends StatelessWidget {
  const ToastIcon({
    super.key,
    required this.glyph,
    this.selected = false,
    this.size = 24,
    this.color,
  });
  final ToastGlyph glyph;
  final bool selected;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final IconThemeData theme = IconTheme.of(context);
    final Color ink = color ?? theme.color ?? IconThemeData.fallback().color!;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: ToastIconPainter(
          glyph: glyph,
          selected: selected,
          color: ink.withValues(alpha: ink.a * (theme.opacity ?? 1)),
        ),
      ),
    );
  }
}

class ToastIconPainter extends CustomPainter {
  const ToastIconPainter({
    required this.glyph,
    required this.selected,
    required this.color,
  });
  final ToastGlyph glyph;
  final bool selected;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    if (glyph == ToastGlyph.settings) {
      canvas.translate(2, 0);
      canvas.scale(.82);
    }
    final Paint ink = Paint()
      ..color = color
      ..style = selected ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = glyph == ToastGlyph.settings ? 2.13 : 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (final Path path in _paths[(glyph, selected)]!) {
      canvas.drawPath(path, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ToastIconPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.selected != selected ||
      oldDelegate.color != color;

  // Built once; painting never parses SVG or constructs paths.
  static final Map<(ToastGlyph, bool), List<Path>> _paths = {
    (ToastGlyph.home, false): <Path>[
      Path()
        ..moveTo(5.6, 10.5)
        ..lineTo(5.6, 7.4)
        ..cubicTo(4.5, 6.9, 4.6, 3.9, 6.6, 3.9)
        ..quadraticBezierTo(7.7, 3.9, 8.2, 4.6)
        ..quadraticBezierTo(8.7, 3.9, 9.8, 3.9)
        ..cubicTo(11.8, 3.9, 11.9, 6.9, 10.8, 7.4)
        ..lineTo(10.8, 10.5),
      Path()
        ..moveTo(13.6, 10.5)
        ..lineTo(13.6, 7.4)
        ..cubicTo(12.5, 6.9, 12.6, 3.9, 14.6, 3.9)
        ..quadraticBezierTo(15.7, 3.9, 16.2, 4.6)
        ..quadraticBezierTo(16.7, 3.9, 17.8, 3.9)
        ..cubicTo(19.8, 3.9, 19.9, 6.9, 18.8, 7.4)
        ..lineTo(18.8, 10.5),
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(3, 10.5, 18, 9.5),
          const Radius.circular(2.5),
        ),
      ),
      Path()
        ..moveTo(16, 15.2)
        ..lineTo(18.5, 15.2),
    ],
    (ToastGlyph.home, true): <Path>[
      Path()
        ..moveTo(5.6, 9.3)
        ..lineTo(5.6, 7.4)
        ..cubicTo(4.5, 6.9, 4.6, 3.9, 6.6, 3.9)
        ..quadraticBezierTo(7.7, 3.9, 8.2, 4.6)
        ..quadraticBezierTo(8.7, 3.9, 9.8, 3.9)
        ..cubicTo(11.8, 3.9, 11.9, 6.9, 10.8, 7.4)
        ..lineTo(10.8, 9.3)
        ..close()
        ..moveTo(13.6, 9.3)
        ..lineTo(13.6, 7.4)
        ..cubicTo(12.5, 6.9, 12.6, 3.9, 14.6, 3.9)
        ..quadraticBezierTo(15.7, 3.9, 16.2, 4.6)
        ..quadraticBezierTo(16.7, 3.9, 17.8, 3.9)
        ..cubicTo(19.8, 3.9, 19.9, 6.9, 18.8, 7.4)
        ..lineTo(18.8, 9.3)
        ..close(),
      Path()
        ..moveTo(5.5, 10.5)
        ..lineTo(18.5, 10.5)
        ..quadraticBezierTo(21.5, 10.5, 21.5, 13.5)
        ..lineTo(21.5, 17)
        ..quadraticBezierTo(21.5, 20.5, 18.5, 20.5)
        ..lineTo(5.5, 20.5)
        ..quadraticBezierTo(2.5, 20.5, 2.5, 17)
        ..lineTo(2.5, 13.5)
        ..quadraticBezierTo(2.5, 10.5, 5.5, 10.5)
        ..close()
        ..moveTo(15.6, 14.4)
        ..lineTo(18.9, 14.4)
        ..lineTo(18.9, 16)
        ..lineTo(15.6, 16)
        ..close()
        ..fillType = PathFillType.evenOdd,
    ],
    (ToastGlyph.reels, false): <Path>[
      Path()
        ..moveTo(5, 9)
        ..cubicTo(2.5, 7.7, 3, 4, 6.5, 3.5)
        ..cubicTo(8.7, 3.1, 10.5, 3.9, 12, 5)
        ..cubicTo(13.5, 3.9, 15.3, 3.1, 17.5, 3.5)
        ..cubicTo(21, 4, 21.5, 7.7, 19, 9)
        ..lineTo(19, 19.5)
        ..quadraticBezierTo(19, 21, 17.5, 21)
        ..lineTo(6.5, 21)
        ..quadraticBezierTo(5, 21, 5, 19.5)
        ..close(),
      Path()
        ..moveTo(10, 10)
        ..lineTo(10, 16)
        ..lineTo(15.5, 13)
        ..close(),
    ],
    (ToastGlyph.reels, true): <Path>[
      Path()
        ..moveTo(5, 9)
        ..cubicTo(2.5, 7.7, 3, 4, 6.5, 3.5)
        ..cubicTo(8.7, 3.1, 10.5, 3.9, 12, 5)
        ..cubicTo(13.5, 3.9, 15.3, 3.1, 17.5, 3.5)
        ..cubicTo(21, 4, 21.5, 7.7, 19, 9)
        ..lineTo(19, 19.5)
        ..quadraticBezierTo(19, 21, 17.5, 21)
        ..lineTo(6.5, 21)
        ..quadraticBezierTo(5, 21, 5, 19.5)
        ..close()
        ..moveTo(10, 10)
        ..lineTo(10, 16)
        ..lineTo(15.5, 13)
        ..close()
        ..fillType = PathFillType.evenOdd,
    ],
    (ToastGlyph.feed, false): <Path>[
      Path()
        ..moveTo(5, 9)
        ..cubicTo(2.5, 7.7, 3, 4, 6.5, 3.5)
        ..cubicTo(8.7, 3.1, 10.5, 3.9, 12, 5)
        ..cubicTo(13.5, 3.9, 15.3, 3.1, 17.5, 3.5)
        ..cubicTo(21, 4, 21.5, 7.7, 19, 9)
        ..lineTo(19, 19.5)
        ..quadraticBezierTo(19, 21, 17.5, 21)
        ..lineTo(6.5, 21)
        ..quadraticBezierTo(5, 21, 5, 19.5)
        ..close(),
      Path()
        ..moveTo(8.5, 10)
        ..lineTo(15.5, 10)
        ..moveTo(8.5, 14)
        ..lineTo(15.5, 14)
        ..moveTo(8.5, 18)
        ..lineTo(13, 18),
    ],
    (ToastGlyph.feed, true): <Path>[
      Path()
        ..moveTo(5, 9)
        ..cubicTo(2.5, 7.7, 3, 4, 6.5, 3.5)
        ..cubicTo(8.7, 3.1, 10.5, 3.9, 12, 5)
        ..cubicTo(13.5, 3.9, 15.3, 3.1, 17.5, 3.5)
        ..cubicTo(21, 4, 21.5, 7.7, 19, 9)
        ..lineTo(19, 19.5)
        ..quadraticBezierTo(19, 21, 17.5, 21)
        ..lineTo(6.5, 21)
        ..quadraticBezierTo(5, 21, 5, 19.5)
        ..close()
        ..moveTo(8, 9)
        ..lineTo(16, 9)
        ..lineTo(16, 11)
        ..lineTo(8, 11)
        ..close()
        ..moveTo(8, 13)
        ..lineTo(16, 13)
        ..lineTo(16, 15)
        ..lineTo(8, 15)
        ..close()
        ..moveTo(8, 17)
        ..lineTo(13.5, 17)
        ..lineTo(13.5, 19)
        ..lineTo(8, 19)
        ..close()
        ..fillType = PathFillType.evenOdd,
    ],
    (ToastGlyph.browse, false): <Path>[
      Path()
        ..moveTo(4, 7)
        ..cubicTo(3, 6, 3.5, 4, 5, 4)
        ..quadraticBezierTo(6, 4, 7, 5)
        ..quadraticBezierTo(8, 4, 9, 4)
        ..cubicTo(10.5, 4, 11, 6, 10, 7)
        ..lineTo(10, 10)
        ..lineTo(4, 10)
        ..close()
        ..moveTo(14, 7)
        ..cubicTo(13, 6, 13.5, 4, 15, 4)
        ..quadraticBezierTo(16, 4, 17, 5)
        ..quadraticBezierTo(18, 4, 19, 4)
        ..cubicTo(20.5, 4, 21, 6, 20, 7)
        ..lineTo(20, 10)
        ..lineTo(14, 10)
        ..close()
        ..moveTo(4, 17)
        ..cubicTo(3, 16, 3.5, 14, 5, 14)
        ..quadraticBezierTo(6, 14, 7, 15)
        ..quadraticBezierTo(8, 14, 9, 14)
        ..cubicTo(10.5, 14, 11, 16, 10, 17)
        ..lineTo(10, 20)
        ..lineTo(4, 20)
        ..close()
        ..moveTo(14, 17)
        ..cubicTo(13, 16, 13.5, 14, 15, 14)
        ..quadraticBezierTo(16, 14, 17, 15)
        ..quadraticBezierTo(18, 14, 19, 14)
        ..cubicTo(20.5, 14, 21, 16, 20, 17)
        ..lineTo(20, 20)
        ..lineTo(14, 20)
        ..close(),
    ],
    (ToastGlyph.browse, true): <Path>[
      Path()
        ..moveTo(4, 7)
        ..cubicTo(3, 6, 3.5, 4, 5, 4)
        ..quadraticBezierTo(6, 4, 7, 5)
        ..quadraticBezierTo(8, 4, 9, 4)
        ..cubicTo(10.5, 4, 11, 6, 10, 7)
        ..lineTo(10, 10)
        ..lineTo(4, 10)
        ..close()
        ..moveTo(14, 7)
        ..cubicTo(13, 6, 13.5, 4, 15, 4)
        ..quadraticBezierTo(16, 4, 17, 5)
        ..quadraticBezierTo(18, 4, 19, 4)
        ..cubicTo(20.5, 4, 21, 6, 20, 7)
        ..lineTo(20, 10)
        ..lineTo(14, 10)
        ..close()
        ..moveTo(4, 17)
        ..cubicTo(3, 16, 3.5, 14, 5, 14)
        ..quadraticBezierTo(6, 14, 7, 15)
        ..quadraticBezierTo(8, 14, 9, 14)
        ..cubicTo(10.5, 14, 11, 16, 10, 17)
        ..lineTo(10, 20)
        ..lineTo(4, 20)
        ..close()
        ..moveTo(14, 17)
        ..cubicTo(13, 16, 13.5, 14, 15, 14)
        ..quadraticBezierTo(16, 14, 17, 15)
        ..quadraticBezierTo(18, 14, 19, 14)
        ..cubicTo(20.5, 14, 21, 16, 20, 17)
        ..lineTo(20, 20)
        ..lineTo(14, 20)
        ..close(),
    ],
    (ToastGlyph.saved, false): <Path>[
      Path()
        ..moveTo(6, 8)
        ..cubicTo(3.5, 6.7, 4, 3, 7.5, 3)
        ..quadraticBezierTo(10, 3, 12, 4.5)
        ..quadraticBezierTo(14, 3, 16.5, 3)
        ..cubicTo(20, 3, 20.5, 6.7, 18, 8)
        ..lineTo(18, 21)
        ..lineTo(12, 17.5)
        ..lineTo(6, 21)
        ..close(),
    ],
    (ToastGlyph.saved, true): <Path>[
      Path()
        ..moveTo(6, 8)
        ..cubicTo(3.5, 6.7, 4, 3, 7.5, 3)
        ..quadraticBezierTo(10, 3, 12, 4.5)
        ..quadraticBezierTo(14, 3, 16.5, 3)
        ..cubicTo(20, 3, 20.5, 6.7, 18, 8)
        ..lineTo(18, 21)
        ..lineTo(12, 17.5)
        ..lineTo(6, 21)
        ..close(),
    ],
    (ToastGlyph.settings, false): <Path>[
      Path()
        ..moveTo(10, 2.5)
        ..lineTo(14, 2.5)
        ..lineTo(14.6, 5.1)
        ..lineTo(16.2, 5.8)
        ..lineTo(18.5, 4.4)
        ..lineTo(21.3, 7.2)
        ..lineTo(19.9, 9.5)
        ..lineTo(20.6, 11.1)
        ..lineTo(23, 11.7)
        ..lineTo(23, 15.7)
        ..lineTo(20.4, 16.3)
        ..lineTo(19.7, 17.9)
        ..lineTo(21.1, 20.2)
        ..lineTo(18.3, 23)
        ..lineTo(16, 21.6)
        ..lineTo(14.4, 22.3)
        ..lineTo(13.8, 24.7)
        ..lineTo(9.8, 24.7)
        ..lineTo(9.2, 22.1)
        ..lineTo(7.6, 21.4)
        ..lineTo(5.3, 22.8)
        ..lineTo(2.5, 20)
        ..lineTo(3.9, 17.7)
        ..lineTo(3.2, 16.1)
        ..lineTo(0.8, 15.5)
        ..lineTo(0.8, 11.5)
        ..lineTo(3.4, 10.9)
        ..lineTo(4.1, 9.3)
        ..lineTo(2.7, 7)
        ..lineTo(5.5, 4.2)
        ..lineTo(7.8, 5.6)
        ..lineTo(9.4, 4.9)
        ..close(),
      Path()
        ..moveTo(8, 12)
        ..cubicTo(6.7, 11.2, 7.2, 9.3, 9, 9.3)
        ..quadraticBezierTo(10.5, 9.3, 11.8, 10.3)
        ..quadraticBezierTo(13.2, 9.3, 14.6, 9.3)
        ..cubicTo(16.4, 9.3, 16.9, 11.2, 15.6, 12)
        ..lineTo(15.6, 17.5)
        ..lineTo(8, 17.5)
        ..close(),
    ],
    (ToastGlyph.settings, true): <Path>[
      Path()
        ..moveTo(10, 2.5)
        ..lineTo(14, 2.5)
        ..lineTo(14.6, 5.1)
        ..lineTo(16.2, 5.8)
        ..lineTo(18.5, 4.4)
        ..lineTo(21.3, 7.2)
        ..lineTo(19.9, 9.5)
        ..lineTo(20.6, 11.1)
        ..lineTo(23, 11.7)
        ..lineTo(23, 15.7)
        ..lineTo(20.4, 16.3)
        ..lineTo(19.7, 17.9)
        ..lineTo(21.1, 20.2)
        ..lineTo(18.3, 23)
        ..lineTo(16, 21.6)
        ..lineTo(14.4, 22.3)
        ..lineTo(13.8, 24.7)
        ..lineTo(9.8, 24.7)
        ..lineTo(9.2, 22.1)
        ..lineTo(7.6, 21.4)
        ..lineTo(5.3, 22.8)
        ..lineTo(2.5, 20)
        ..lineTo(3.9, 17.7)
        ..lineTo(3.2, 16.1)
        ..lineTo(0.8, 15.5)
        ..lineTo(0.8, 11.5)
        ..lineTo(3.4, 10.9)
        ..lineTo(4.1, 9.3)
        ..lineTo(2.7, 7)
        ..lineTo(5.5, 4.2)
        ..lineTo(7.8, 5.6)
        ..lineTo(9.4, 4.9)
        ..close()
        ..moveTo(8, 12)
        ..cubicTo(6.7, 11.2, 7.2, 9.3, 9, 9.3)
        ..quadraticBezierTo(10.5, 9.3, 11.8, 10.3)
        ..quadraticBezierTo(13.2, 9.3, 14.6, 9.3)
        ..cubicTo(16.4, 9.3, 16.9, 11.2, 15.6, 12)
        ..lineTo(15.6, 17.5)
        ..lineTo(8, 17.5)
        ..close()
        ..fillType = PathFillType.evenOdd,
    ],
  };
}
