import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/toast_tokens.dart';
import '../foundation/motion.dart';

/// The small face-slice badge at the start of the raised confirmation
/// toast (D162 Q1 A "Raised companion"; owner-fixed in D164.2 and
/// D165.2: the face slice stays).
///
/// * A rounded plate in the theme's surface tone with the brand slice
///   drawn on a 32-unit grid, exactly the mockup's `FACE` artwork
///   (`mockups/decisions/animated-toasts.html`): a browned crust, a toasted
///   centre, two eyes and a smile. Fixed brand ink in every theme, so it
///   reads the same whichever theme the user picked.
/// * One pop, then rest (mockup `@keyframes pop`, 1.2 s, `ease-out` per
///   keyframe stretch): it rises from rest to 7 px up, tilted −7°, by
///   288 ms; dips to 1 px down / +3° by 576 ms; is back at rest by 840 ms
///   and holds still. It turns about its bottom centre
///   (`transform-origin:center bottom`). Never repeated, and it plays
///   again only if the caller shows a new toast.
/// * Reduced motion: no pop at all — the slice is drawn at rest.
/// * Decorative: it carries no semantics, so TalkBack announces the
///   message alone, as today.
/// * The artwork fills the 40×40 badge box, as the mockup's 32-unit SVG
///   fills its 40 px `.art` box; the plate is the same box.
///
/// Cost: one 40×40 [CustomPaint]; one ticker for the length of the pop.
class StashToastSlice extends StatefulWidget {
  const StashToastSlice({
    super.key,
    this.size = StashToastTokens.sliceSize,
    this.animate = true,
  });

  /// Badge box; the plate and the slice both scale to it.
  final double size;

  /// Whether the single pop may play. False renders it at rest.
  final bool animate;

  @override
  State<StashToastSlice> createState() => _StashToastSliceState();
}

class _StashToastSliceState extends State<StashToastSlice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: StashToastTokens.durSlicePop,
  );

  /// Progress of the one pop, or null when it must not run.
  Animation<double>? _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t != null) return;
    if (!widget.animate || StashMotion.reduced(context)) {
      _t = const AlwaysStoppedAnimation<double>(1);
      return;
    }
    // Linear time; [_lift] and [_tilt] ease each keyframe stretch.
    _t = _pop..addStatusListener(_onStatus);
    _pop.forward();
  }

  void _onStatus(AnimationStatus status) {
    // One pop, then rest: stop the ticker as soon as it lands.
    if (status == AnimationStatus.completed) _pop.stop();
  }

  @override
  void didUpdateWidget(StashToastSlice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate && !StashMotion.reduced(context)) {
      _t = _pop;
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final double size = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.all(
              Radius.circular(StashToastTokens.slicePlateRadius),
            ),
          ),
          // The artwork fills the plate's box (mockup `.art svg` 40×40 on
          // a 32-unit grid); its own margins inside the grid frame it.
          child: AnimatedBuilder(
            animation: _t ?? kAlwaysCompleteAnimation,
            builder: (BuildContext context, Widget? child) {
              final double t = _t?.value ?? 1;
              // CSS `translateY(..) rotate(..)` about the bottom centre.
              return Transform.translate(
                offset: Offset(0, _lift(t)),
                child: Transform.rotate(
                  angle: _tilt(t),
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              );
            },
            child: CustomPaint(
              painter: const _SlicePainter(),
              size: Size.square(size),
            ),
          ),
        ),
      ),
    );
  }

  /// Vertical offset of the pop at [t] (0..1 of the pop's time), in
  /// logical pixels (mockup `pop`: 0 → −7 → +1 → 0, then still).
  static double _lift(double t) =>
      _keyframes(t, -StashToastTokens.popLift, StashToastTokens.popSettleLift);

  /// Rotation of the pop at [t], in radians (0 → −7° → +3° → 0).
  static double _tilt(double t) =>
      _keyframes(t, -StashToastTokens.popTilt, StashToastTokens.popSettleTilt);

  /// The mockup's keyframes: rest at 0, [peak] at 24%, [settle] at 48%,
  /// rest again from 70% to the end. Each stretch eases out on its own,
  /// as CSS does with `animation-timing-function` per keyframe.
  static double _keyframes(double t, double peak, double settle) {
    if (t <= 0 || t >= StashToastTokens.popRestAt) return 0;
    double seg(double from, double to) => StashToastTokens.popCurve.transform(
      ((t - from) / (to - from)).clamp(0.0, 1.0),
    );
    if (t < StashToastTokens.popPeakAt) {
      return peak * seg(0, StashToastTokens.popPeakAt);
    }
    if (t < StashToastTokens.popSettleAt) {
      final double k = seg(
        StashToastTokens.popPeakAt,
        StashToastTokens.popSettleAt,
      );
      return peak + (settle - peak) * k;
    }
    final double k = seg(
      StashToastTokens.popSettleAt,
      StashToastTokens.popRestAt,
    );
    return settle * (1 - k);
  }
}

/// The brand face slice on its own 32-unit grid (mockup `FACE`):
/// crust, toasted centre, two eyes, one smile.
class _SlicePainter extends CustomPainter {
  const _SlicePainter();

  /// The design grid the artwork is authored on.
  static const double grid = 32;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide / grid;
    canvas.save();
    canvas.scale(s);
    final Paint fill = Paint()..style = PaintingStyle.fill;
    fill.color = StashToastTokens.sliceCrust;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(7, 7, 18, 19),
        const Radius.circular(4.5),
      ),
      fill,
    );
    fill.color = StashToastTokens.sliceCrumb;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(9.5, 9.5, 13, 14),
        const Radius.circular(3),
      ),
      fill,
    );
    fill.color = StashToastTokens.sliceFace;
    for (final double cx in <double>[13.6, 18.6]) {
      canvas.drawCircle(Offset(cx, 15.5), 1.3, fill);
    }
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = StashToastTokens.sliceFace;
    canvas.drawPath(
      Path()
        ..moveTo(13.6, 19.4)
        ..quadraticBezierTo(16.2, 21.2, 18.8, 19.4),
      stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SlicePainter oldDelegate) => false;
}
