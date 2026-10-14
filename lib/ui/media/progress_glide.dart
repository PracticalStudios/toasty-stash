/// A playing video's position between two reports (ux-motion r1 P2-6).
///
/// `video_player` reports the position about every 500 ms (a transcode is
/// polled every 250 ms), so a bar that draws the report steps: on a 30 s
/// reel across 360 dp that is a 3-6 dp jump two to four times a second.
/// [ProgressGlide] draws the position extrapolated from the last report
/// at the rate the reports themselves advance (so 2x playback glides at
/// 2x), frame by frame, only while [ProgressGlide.gliding] (playing, not
/// buffering, not dragged). It never draws the position going backwards
/// for a report that lags the glide a little (it holds until the glide
/// catches up); a pause, a seek or a far report snaps to the report.
/// Without a report for [ProgressGlide.horizon] it stops (a stalled
/// stream, or a test's fake player), so it never runs on its own.
/// Reduced motion: the report as is.
///
/// Cost: while gliding, one ticker and a rebuild of the [builder]'s small
/// subtree per frame inside its own [RepaintBoundary], so only the bar's
/// layer repaints. O(1) per frame.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../foundation/motion.dart';

class ProgressGlide extends StatefulWidget {
  const ProgressGlide({
    super.key,
    required this.position,
    required this.duration,
    required this.gliding,
    required Widget Function(BuildContext context, Duration position)
    this.builder,
  }) : listenBuilder = null;

  /// The glided position as a listenable: [listenBuilder] runs only when
  /// the widget itself rebuilds, and its parts listen for themselves
  /// (a painter's `repaint:`, a [GlideShift]), so a frame of the glide
  /// rebuilds nothing but what reads it.
  const ProgressGlide.listen({
    super.key,
    required this.position,
    required this.duration,
    required this.gliding,
    required Widget Function(
      BuildContext context,
      ValueListenable<Duration> position,
    )
    this.listenBuilder,
  }) : builder = null;

  /// The last reported position.
  final Duration position;

  /// The media's length (the glide never passes it); zero: unknown.
  final Duration duration;

  /// Playing, not buffering, not dragged.
  final bool gliding;

  /// Builds the bar at [Duration] (the glided position), every frame.
  final Widget Function(BuildContext context, Duration position)? builder;

  /// Builds the bar once per update with the glided position to listen to.
  final Widget Function(
    BuildContext context,
    ValueListenable<Duration> position,
  )?
  listenBuilder;

  /// How far past a report the glide goes without the next one.
  static const Duration horizon = Duration(seconds: 1);

  /// A report behind the glide by less than this is held, not snapped.
  static const Duration hold = Duration(milliseconds: 750);

  @override
  State<ProgressGlide> createState() => _ProgressGlideState();
}

class _ProgressGlideState extends State<ProgressGlide>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);

  /// Ticker time now, of the last report, and the rate (media µs per
  /// wall µs, from the reports; 1 until two reports are seen).
  Duration _now = Duration.zero;
  Duration _reportAt = Duration.zero;
  Duration? _prevAt;
  Duration? _prevPos;
  double _rate = 1;

  /// The report, and the floor the glide holds at (a lagging report).
  Duration _reported = Duration.zero;
  Duration _floor = Duration.zero;
  Duration _shown = Duration.zero;

  /// [_shown] (or the report when not gliding), for [ProgressGlide.listen].
  late final ValueNotifier<Duration> _value = ValueNotifier<Duration>(
    widget.position,
  );

  void _publish() => _value.value = _on ? _shown : widget.position;

  bool get _on =>
      widget.gliding &&
      widget.duration > Duration.zero &&
      !StashMotion.reduced(context);

  @override
  void initState() {
    super.initState();
    _reported = _floor = _shown = widget.position;
  }

  bool _synced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The first time, and when reduced motion changes.
    _sync(force: !_synced || (!_on && _ticker.isActive));
    _synced = true;
  }

  @override
  void didUpdateWidget(ProgressGlide old) {
    super.didUpdateWidget(old);
    _sync(
      force:
          old.position != widget.position ||
          old.gliding != widget.gliding ||
          old.duration != widget.duration,
    );
  }

  void _sync({required bool force}) {
    if (!_on) {
      if (!force && !_ticker.isActive) return;
      if (_ticker.isActive) _ticker.stop();
      _prevAt = _prevPos = null;
      _reported = _floor = _shown = widget.position;
      _publish();
      return;
    }
    // Nothing new (a rebuild for another reason): the glide goes on, or
    // stays stopped at the horizon.
    if (!force) {
      _publish();
      return;
    }
    if (!_ticker.isActive) {
      // A fresh run: no rate across a stop.
      _now = Duration.zero;
      _prevAt = _prevPos = null;
      _shown = widget.position;
    }
    final Duration p = widget.position;
    final Duration? pp = _prevPos;
    final Duration? pa = _prevAt;
    if (pp != null && pa != null) {
      final int wall = (_now - pa).inMicroseconds;
      final int media = (p - pp).inMicroseconds;
      if (wall > 100000 && media >= 0) {
        final double r = (media / wall).clamp(0.25, 4.0);
        _rate = (_rate + r) / 2;
      }
    }
    _prevPos = p;
    _prevAt = _now;
    final Duration ahead = _shown - p;
    _floor = ahead > Duration.zero && ahead < ProgressGlide.hold ? _shown : p;
    if (_floor == p) _shown = p;
    _reported = p;
    _reportAt = _now;
    _publish();
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    _now = elapsed;
    final Duration since = elapsed - _reportAt;
    if (since > ProgressGlide.horizon) {
      _ticker.stop();
      return;
    }
    Duration next =
        _reported +
        Duration(microseconds: (since.inMicroseconds * _rate).round());
    if (next < _floor) next = _floor;
    if (next > widget.duration) next = widget.duration;
    if (next == _shown) return;
    if (widget.listenBuilder != null) {
      _shown = next;
      _publish();
      return;
    }
    setState(() => _shown = next);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget Function(BuildContext, ValueListenable<Duration>)? listen =
        widget.listenBuilder;
    return RepaintBoundary(
      child: listen != null
          ? listen(context, _value)
          : widget.builder!(context, _on ? _shown : widget.position),
    );
  }
}

/// Paints [child] moved sideways by [dx] of [position] (read at paint
/// time; a change repaints, never rebuilds or relays out). Hit tests and
/// global positions follow the move.
class GlideShift extends SingleChildRenderObjectWidget {
  const GlideShift({
    super.key,
    required this.position,
    required this.dx,
    super.child,
  });

  final ValueListenable<Duration> position;
  final double Function(Duration position) dx;

  @override
  RenderGlideShift createRenderObject(BuildContext context) =>
      RenderGlideShift(position, dx);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderGlideShift renderObject,
  ) => renderObject
    ..position = position
    ..dx = dx;
}

class RenderGlideShift extends RenderProxyBox {
  RenderGlideShift(this._position, this._dx);

  ValueListenable<Duration> _position;
  set position(ValueListenable<Duration> v) {
    if (identical(v, _position)) return;
    if (attached) _position.removeListener(markNeedsPaint);
    _position = v;
    if (attached) _position.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  double Function(Duration) _dx;
  set dx(double Function(Duration) v) {
    _dx = v;
    markNeedsPaint();
  }

  Offset get _shift => Offset(_dx(_position.value), 0);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _position.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _shift,
        position: position,
        hitTest: (BoxHitTestResult r, Offset p) =>
            super.hitTestChildren(r, position: p),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_shift.dx, 0, 0, 1);

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, offset + _shift);
}
