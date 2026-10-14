import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';

/// The one loading / buffering indicator of every video surface (owner
/// finding O-F25; D38 media reviewer): the Feed's inline previews, the
/// player, Reels and the image viewer's clips.
///
/// * YouTube-style: a thin ring in the on-media ink ([StashPalette.mediaInk]
///   in every theme, D88: it always sits over video, never on a page
///   background) whose arc grows and shrinks while it turns, with a soft shadow so it reads on any frame. No big play glyph
///   and no filled disc behind it: the poster or the video stays visible.
/// * It appears only when [active] stays true for
///   [StashTokens.durBufferingDelay] (300 ms), so a fast start shows
///   nothing; then it fades in over [StashTokens.durBufferingIn] and fades
///   out over [StashTokens.durBufferingOut] as playback takes over.
/// * Reduced motion: no turning (a still arc), and no fades. The setting
///   is followed live (R12): turned on mid-buffering the ring stops, turned
///   off again it turns again, with one ticker at most.
///
/// Cost: a timer while waiting, one ticker and one repaint per frame only
/// while the ring is on screen; nothing once it has faded out.
class BufferingIndicator extends StatefulWidget {
  const BufferingIndicator({
    super.key,
    required this.active,
    this.size = StashTokens.bufferingSize,
    this.strokeWidth = StashTokens.bufferingStroke,
    this.delay = StashTokens.durBufferingDelay,
    this.semanticLabel,
  });

  /// The video is loading or buffering now.
  final bool active;
  final double size;
  final double strokeWidth;

  /// How long [active] must hold before the ring shows.
  final Duration delay;

  /// Announced while shown (for example "Buffering").
  final String? semanticLabel;

  @override
  State<BufferingIndicator> createState() => _BufferingIndicatorState();
}

class _BufferingIndicatorState extends State<BufferingIndicator>
    with SingleTickerProviderStateMixin {
  Timer? _wait;
  bool _shown = false;
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<Duration> _elapsed = ValueNotifier<Duration>(
    Duration.zero,
  );

  /// Whether the ring shows now (tests).
  @visibleForTesting
  bool get shown => _shown;

  /// Inherited lookups are allowed (after the first
  /// [didChangeDependencies]).
  bool _depsReady = false;

  /// Whether the ring turns now (tests).
  @visibleForTesting
  bool get turning => _ticker.isActive;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _depsReady = true;
    // Also runs when the reduced-motion setting (MediaQuery) changes.
    _syncTicker();
  }

  @override
  void didUpdateWidget(BufferingIndicator old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  void _sync() {
    if (widget.active) {
      if (_shown || _wait != null) return;
      if (widget.delay <= Duration.zero) {
        _show();
        return;
      }
      _wait = Timer(widget.delay, () {
        _wait = null;
        if (mounted && widget.active) setState(_show);
      });
    } else {
      _wait?.cancel();
      _wait = null;
      _shown = false;
      // Shown and hidden again before a frame drew it: the opacity never
      // changes, so no fade ends to stop the ticker; stop it here.
      if (!_shownBuilt && _ticker.isActive) _ticker.stop();
    }
  }

  /// [_shown] as the last build drew it.
  bool _shownBuilt = false;

  void _show() {
    _shown = true;
    if (_depsReady) _syncTicker();
  }

  /// The ticker runs only while the ring is shown and motion is allowed;
  /// a fading-out ring keeps turning until [_faded].
  void _syncTicker() {
    if (StashMotion.reduced(context)) {
      if (_ticker.isActive) _ticker.stop();
    } else if (_shown && !_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) => _elapsed.value = elapsed;

  void _faded() {
    if (!_shown && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _ticker.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final bool reduced = StashMotion.reduced(context);
    _shownBuilt = _shown;
    final Widget ring = SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _RingPainter(
          elapsed: reduced ? null : _elapsed,
          color: p.mediaInk,
          shadow: p.mediaShadow,
          stroke: widget.strokeWidth,
        ),
      ),
    );
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: reduced
            ? Duration.zero
            : (_shown
                  ? StashTokens.durBufferingIn
                  : StashTokens.durBufferingOut),
        curve: _shown ? StashTokens.easeSheet : StashTokens.easeOut,
        onEnd: _faded,
        child: Semantics(
          label: _shown ? widget.semanticLabel : null,
          liveRegion: _shown && widget.semanticLabel != null,
          child: ring,
        ),
      ),
    );
  }
}

/// Head-and-tail sweep: within each [StashTokens.durBufferingSweep] the
/// head runs ahead (first half), then the tail catches up (second half);
/// every sweep also turns the whole ring half a turn, carried over from
/// sweep to sweep so the arc never jumps.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.elapsed,
    required this.color,
    required this.shadow,
    required this.stroke,
  }) : super(repaint: elapsed);

  /// Null = still (reduced motion).
  final ValueNotifier<Duration>? elapsed;
  final Color color;
  final Color shadow;
  final double stroke;

  static const double _grow = 0.75;
  static const double _turn = 0.5;
  static const double _min = 0.03;

  /// Start and end of the arc, in turns, at [t] sweeps since the start.
  static (double, double) arcAt(double t) {
    final int cycle = t.floor();
    final double f = t - cycle;
    final double head =
        Curves.easeInOut.transform((f / 0.5).clamp(0.0, 1.0)) * _grow;
    final double tail =
        Curves.easeInOut.transform(((f - 0.5) / 0.5).clamp(0.0, 1.0)) * _grow;
    final double base = cycle * (_grow + _turn) + f * _turn;
    return (base + tail, base + head + _min);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ValueNotifier<Duration>? e = elapsed;
    final (double from, double to) = e == null
        ? (0.0, 0.3)
        : arcAt(
            e.value.inMicroseconds /
                StashTokens.durBufferingSweep.inMicroseconds,
          );
    final Rect rect = (Offset.zero & size).deflate(stroke);
    final double start = from * 2 * math.pi - math.pi / 2;
    final double sweep = (to - from) * 2 * math.pi;
    final Paint halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke + 1.5
      ..color = shadow.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = color;
    canvas
      ..drawArc(rect, start, sweep, false, halo)
      ..drawArc(rect, start, sweep, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.elapsed != elapsed ||
      old.color != color ||
      old.shadow != shadow ||
      old.stroke != stroke;
}

/// The arc of the buffering ring at [sweeps] sweeps since it appeared, in
/// turns (tests check the arc never jumps between sweeps).
@visibleForTesting
(double, double) bufferingArcAt(double sweeps) => _RingPainter.arcAt(sweeps);
