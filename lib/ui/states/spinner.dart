import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';

/// Loading spinner — a muted ring with an accent arc turning linearly
/// (prototype `.spinner`; linear/infinite is the allowed exception,
/// MOTION-SPEC §5 rule 2). Under reduced motion the arc stands still; the
/// [semanticLabel] still announces loading.
class StashSpinner extends StatefulWidget {
  const StashSpinner({
    super.key,
    this.size = StashTokens.iconSm,
    this.strokeWidth = StashTokens.focusRingWidth,
    this.color,
    this.semanticLabel,
  });

  final double size;
  final double strokeWidth;

  /// Arc color; defaults to the action accent.
  final Color? color;

  /// Announced text (for example "Loading"); null keeps it silent when a
  /// parent already announces the state.
  final String? semanticLabel;

  @override
  State<StashSpinner> createState() => _StashSpinnerState();
}

class _StashSpinnerState extends State<StashSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: StashTokens.durSpinner,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (StashMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette palette = StashPalette.of(context);
    final Widget ring = SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _SpinnerPainter(
          track: palette.fillStrong,
          arc: widget.color ?? palette.action,
          stroke: widget.strokeWidth,
        ),
      ),
    );
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: widget.semanticLabel != null,
      child: RotationTransition(turns: _controller, child: ring),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({
    required this.track,
    required this.arc,
    required this.stroke,
  });

  final Color track;
  final Color arc;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(stroke / 2);
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    canvas.drawArc(rect, -math.pi / 2, math.pi / 2, false, p..color = arc);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.track != track || old.arc != arc || old.stroke != stroke;
}
