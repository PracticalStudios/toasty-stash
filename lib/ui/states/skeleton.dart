import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../media/media_card_metrics.dart';

/// The one breathing phase every loading placeholder follows (owner
/// finding O-F9): 0 is the skeleton tone, 1 its lighter step. The value
/// eases in and out over [StashTokens.durBreath] and repeats.
///
/// One ticker serves every placeholder on screen, so they all breathe in
/// the same phase whenever each of them appeared. It runs only while at
/// least one placeholder is attached (counted) and stops when the last
/// one goes. Cost per frame: one ticker callback plus one repaint per
/// attached placeholder; no widget rebuilds.
///
/// D172 Q1 C: each placeholder starts still and joins the breath only
/// when it has waited [StashTokens.durBreathDelay] (~1 s), growing into
/// the shared phase over [StashTokens.durBreathRamp] ([amplitudeAt]), so
/// a fast load never shows a pulse cut short.
abstract final class SkeletonBreath {
  static final ValueNotifier<double> _phase = ValueNotifier<double>(0);
  static Ticker? _ticker;
  static int _users = 0;
  static Duration _now = Duration.zero;

  /// Current phase, 0..1.
  static ValueListenable<double> get phase => _phase;

  /// Time on the shared breathing clock (the ticker's elapsed time; zero
  /// while no placeholder is attached).
  static Duration get now => _now;

  /// How much of the breath a placeholder that appeared at [born] (on
  /// the shared clock) shows at [now]: 0 for its first
  /// [StashTokens.durBreathDelay], then a smooth ease up to 1 over
  /// [StashTokens.durBreathRamp] (D172 Q1 C).
  static double amplitudeAt(Duration born, Duration now) {
    final int waited = (now - born - StashTokens.durBreathDelay).inMicroseconds;
    if (waited <= 0) return 0;
    final int ramp = StashTokens.durBreathRamp.inMicroseconds;
    if (waited >= ramp) return 1;
    final double t = waited / ramp;
    return t * t * (3 - 2 * t);
  }

  /// Placeholders attached right now.
  @visibleForTesting
  static int get users => _users;

  /// Holds every placeholder still. For widget tests whose images never
  /// arrive, so `pumpAndSettle` can settle; the breathing tests leave it
  /// off.
  @visibleForTesting
  static bool debugFrozen = false;

  /// Phase at [elapsed] since the breathing started: a cosine ease from 0
  /// up to 1 and back over one [StashTokens.durBreath].
  static double phaseAt(Duration elapsed) {
    final int period = StashTokens.durBreath.inMicroseconds;
    final double t = (elapsed.inMicroseconds % period) / period;
    return 0.5 - 0.5 * math.cos(2 * math.pi * t);
  }

  /// A placeholder starts following the phase.
  static void attach() {
    if (_users++ == 0) {
      _now = Duration.zero;
      _ticker = Ticker((Duration elapsed) {
        _now = elapsed;
        _phase.value = phaseAt(elapsed);
      }, debugLabel: 'SkeletonBreath')..start();
    }
  }

  /// A placeholder stops following the phase.
  static void detach() {
    if (_users == 0) return;
    if (--_users == 0) {
      _ticker?.dispose();
      _ticker = null;
      _now = Duration.zero;
      _phase.value = 0;
    }
  }
}

/// A solid placeholder fill that breathes between the skeleton tone and
/// its lighter step, in phase with every other one ([SkeletonBreath]).
/// It is still for its first ~1 s and breathes only if the wait goes on
/// (D172 Q1 C).
/// The plain skeleton tone under reduced motion and while tickers are
/// muted (a route covered by another). Fills its box; [shape] circle for
/// the performer picture placeholder.
class BreathingFill extends StatefulWidget {
  const BreathingFill({
    super.key,
    this.radius = 0,
    this.shape = BoxShape.rectangle,
    this.child,
  });

  final double radius;
  final BoxShape shape;

  /// Drawn over the fill (a broken-image glyph, a placeholder name).
  final Widget? child;

  @override
  State<BreathingFill> createState() => _BreathingFillState();
}

class _BreathingFillState extends State<BreathingFill> {
  bool _attached = false;

  /// When this fill appeared on the shared clock (D172 Q1 C: its own
  /// still second counts from here). Kept across reduced-motion and
  /// ticker-mode flips: the wait is the same wait.
  Duration? _born;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool want =
        !SkeletonBreath.debugFrozen &&
        !StashMotion.reduced(context) &&
        TickerMode.valuesOf(context).enabled;
    if (want && !_attached) {
      SkeletonBreath.attach();
      // The shared clock restarts when the last fill goes; a born time
      // from an older clock counts as now.
      final Duration now = SkeletonBreath.now;
      if (_born == null || _born! > now) _born = now;
    } else if (!want && _attached) {
      SkeletonBreath.detach();
    }
    _attached = want;
  }

  @override
  void dispose() {
    if (_attached) SkeletonBreath.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return CustomPaint(
      painter: BreathingPainter(
        base: p.skeleton,
        lighter: Color.alphaBlend(p.skeletonHighlight, p.skeleton),
        phase: _attached ? SkeletonBreath.phase : null,
        born: _born ?? Duration.zero,
        radius: widget.radius,
        shape: widget.shape,
      ),
      child: widget.child ?? const SizedBox.expand(),
    );
  }
}

/// Paints a [BreathingFill]: the skeleton tone mixed toward [lighter] by
/// the shared phase, scaled by how long this fill has waited
/// ([SkeletonBreath.amplitudeAt], D172 Q1 C; no phase: the plain
/// skeleton tone).
class BreathingPainter extends CustomPainter {
  BreathingPainter({
    required this.base,
    required this.lighter,
    required this.phase,
    required this.radius,
    required this.shape,
    this.born = Duration.zero,
  }) : super(repaint: phase);

  /// When the fill appeared on the shared clock ([SkeletonBreath.now]).
  final Duration born;

  final Color base;
  final Color lighter;
  final ValueListenable<double>? phase;
  final double radius;
  final BoxShape shape;

  /// Whether this fill follows the shared phase (false: static).
  bool get breathing => phase != null;

  /// Whether the fill has waited long enough to move at all (D172 Q1 C:
  /// still for its first ~1 s).
  bool get moving =>
      breathing && SkeletonBreath.amplitudeAt(born, SkeletonBreath.now) > 0;

  /// The color painted right now.
  Color get color {
    final ValueListenable<double>? ph = phase;
    if (ph == null) return base;
    final double amp = SkeletonBreath.amplitudeAt(born, SkeletonBreath.now);
    return Color.lerp(base, lighter, ph.value * amp)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final Rect r = Offset.zero & size;
    if (shape == BoxShape.circle) {
      canvas.drawOval(r, paint);
    } else if (radius > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(radius)),
        paint,
      );
    } else {
      canvas.drawRect(r, paint);
    }
  }

  @override
  bool shouldRepaint(BreathingPainter oldDelegate) =>
      oldDelegate.base != base ||
      oldDelegate.lighter != lighter ||
      oldDelegate.phase != phase ||
      oldDelegate.born != born ||
      oldDelegate.radius != radius ||
      oldDelegate.shape != shape;
}

/// One skeleton block: a single solid color that breathes (owner finding
/// O-F9; no shimmer sweep) once the wait passes ~1 s (D172 Q1 C). Static
/// under reduced motion. Skeletons are
/// decorative: the surrounding region announces loading (see
/// [SkeletonRegion]).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.radius = StashTokens.radiusSm,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;

  /// When set, the block keeps this width/height ratio.
  final double? aspectRatio;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    Widget box = BreathingFill(radius: radius, shape: shape);
    if (aspectRatio != null) {
      box = AspectRatio(aspectRatio: aspectRatio!, child: box);
    }
    return ExcludeSemantics(
      child: SizedBox(width: width, height: height, child: box),
    );
  }
}

/// One skeleton text row exactly as tall as one real line of [style] at
/// the current text scale ([MediaCardMetrics.lineHeight]: measured, not
/// guessed from the font size), so a placeholder's text rows match the
/// real text at text 1.0 to 2.0 (D172: nothing jumps when the content
/// lands). The bar inside is the scaled font size, centered in the line,
/// [widthFactor] of the row wide from the start edge.
class SkeletonTextLine extends StatelessWidget {
  const SkeletonTextLine({super.key, this.style, this.widthFactor = 1});

  /// The style of the real text (null: 14 dp, the app's body size).
  final TextStyle? style;

  /// Width of the bar relative to the row.
  final double widthFactor;

  static const TextStyle _fallback = TextStyle(fontSize: 14);

  @override
  Widget build(BuildContext context) {
    final TextStyle s = style ?? _fallback;
    return SizedBox(
      height: MediaCardMetrics.lineHeight(context, s),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: widthFactor,
          child: SkeletonBox(
            height: MediaQuery.textScalerOf(context)
                .scale(s.fontSize ?? _fallback.fontSize!),
          ),
        ),
      ),
    );
  }
}

/// Skeleton text lines sized from the ambient text scale so the
/// placeholder matches the real content height at 100–200% text.
class SkeletonLines extends StatelessWidget {
  const SkeletonLines({
    super.key,
    this.lines = 2,
    this.lastLineFraction = 0.6,
    this.style,
  });

  final int lines;

  /// Width of the last line relative to the others.
  final double lastLineFraction;

  /// Text style the lines stand in for (defaults to body small).
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final TextStyle base =
        style ?? Theme.of(context).textTheme.bodySmall ?? const TextStyle();
    final double lineHeight = MediaQuery.textScalerOf(context)
        .scale(base.fontSize ?? StashTokens.space3);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < lines; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: StashTokens.space2),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? lastLineFraction : 1,
            child: SkeletonBox(height: lineHeight),
          ),
        ],
      ],
    );
  }
}

/// Wraps skeleton content so screen readers hear one "loading" message
/// instead of nothing (DESIGN-SYSTEM §5 loading state).
///
/// [active] false lets the child's own semantics through and says
/// nothing, without changing the widget tree: a list that wraps its whole
/// scroll view keeps its elements (and a [LoadReveal] inside keeps its
/// hold) when loading ends (D172).
class SkeletonRegion extends StatelessWidget {
  const SkeletonRegion({
    super.key,
    required this.semanticLabel,
    required this.child,
    this.active = true,
  });

  /// Caller-supplied loading text.
  final String semanticLabel;
  final Widget child;

  /// The region is loading (announces [semanticLabel], hides the child).
  final bool active;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: active,
    label: active ? semanticLabel : null,
    child: ExcludeSemantics(excluding: active, child: child),
  );
}
