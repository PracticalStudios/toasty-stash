/// Player timeline, ported from the owner's fork (`SeekBar` in
/// `ui/components/playback/SeekBar.kt`: a full-width bar with a round
/// thumb) with markers drawn the YouTube way (D26): the track is split
/// into segments at each marker by a small transparent gap, and the
/// segment under the thumb grows taller while scrubbing.
///
/// The thumb is YouTube's (D52.6): a round dot in the accent colour,
/// [PlayerTokens.seekThumb] at rest, [PlayerTokens.seekThumbDragging]
/// while dragging (the size change follows reduced motion).
///
/// The segments are drawn by the shared [SeekRailPainter] (one place for
/// the gap, right-to-left and active-segment rules, `lib/ui/ribbon`); this
/// bar only adds the thumb and the touch handling.
///
/// Touch: drag or tap anywhere on the 48 dp tall strip. Screen readers: one
/// adjustable slider node ([step] per increase / decrease).
///
/// The watch page outside full screen ([edge], D173) has this one bar
/// always there: its rail sits on the bottom of the box (the video's
/// bottom edge) and the box is the touch zone. At rest ([resting]) the
/// rail is [PlayerTokens.seekRestTrack] thick with no thumb; with the
/// controls shown the same bar thickens and gains its thumb in place, and
/// while dragging it has the active look. [dragOnly]: only a horizontal
/// drag belongs to the bar; a tap is not taken (it reaches the video under
/// the bar, D173 addendum), and a touch that moves past the slop is a
/// drag, never a tap.
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import 'player_tokens.dart';

class PlayerSeekBar extends StatefulWidget {
  const PlayerSeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.semanticLabel,
    required this.valueLabel,
    this.markers = const <double>[],
    this.scrubbing,
    this.onScrubStart,
    this.onScrub,
    this.onScrubEnd,
    this.step = const Duration(seconds: 10),
    this.gliding = false,
    this.edge = false,
    this.resting = false,
    this.dragOnly = false,
    this.lookChange = Duration.zero,
  });

  final Duration position;

  /// Zero = unknown (track only, no input).
  final Duration duration;

  /// Marker positions as fractions 0–1 of [duration], sorted (the caller
  /// builds this list once per scene).
  final List<double> markers;

  /// Scrub point shown instead of [position] while the parent scrubs.
  final Duration? scrubbing;
  final String semanticLabel;
  final String Function(Duration position) valueLabel;
  final VoidCallback? onScrubStart;
  final ValueChanged<Duration>? onScrub;

  /// Final point of a drag or tap (also screen-reader adjust).
  final ValueChanged<Duration>? onScrubEnd;
  final Duration step;

  /// Playing and not buffering: the bar glides between the player's
  /// position reports (ux-motion r1 P2-6, [ProgressGlide]).
  final bool gliding;

  /// D173: the rail lies on the bottom of the box (the video's bottom
  /// edge) and the whole box is the touch zone.
  final bool edge;

  /// D173 Q1 A: the resting look (thin rail, no thumb) unless dragging.
  final bool resting;

  /// D173 addendum: taps are not taken (they reach what is under the bar);
  /// only a horizontal drag scrubs.
  final bool dragOnly;

  /// How long the change between the resting and the shown look takes
  /// (the controls' fade; zero under reduced motion).
  final Duration lookChange;

  static const double trackHeight = StashTokens.seekTrack;
  static const double trackActiveHeight = StashTokens.seekTrackActive;
  static const double thumbSize = PlayerTokens.seekThumb;
  static const double thumbSizeDragging = PlayerTokens.seekThumbDragging;

  @override
  State<PlayerSeekBar> createState() => _PlayerSeekBarState();
}

class _PlayerSeekBarState extends State<PlayerSeekBar> {
  bool _dragging = false;
  Duration? _last;

  /// The thumb, built again only when its look changes (never on a
  /// position tick: the same widget is handed back).
  Widget? _thumbWidget;
  Object? _thumbInputs;

  Widget _thumb(
    StashPalette p, {
    required bool rest,
    required bool active,
    required double size,
    required Duration grow,
  }) {
    final Object inputs = (
      rest,
      active,
      size,
      grow,
      widget.lookChange,
      p.action,
    );
    if (_thumbWidget != null && _thumbInputs == inputs) return _thumbWidget!;
    _thumbInputs = inputs;
    return _thumbWidget = IgnorePointer(
      // D173 Q2 A: no thumb at rest; it fades in with the controls and
      // shows at once for a drag.
      child: AnimatedOpacity(
        key: const ValueKey<String>('player-seek-thumb-fade'),
        opacity: rest ? 0 : 1,
        duration: active ? Duration.zero : widget.lookChange,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: size),
          duration: grow,
          curve: StashTokens.easeSheet,
          builder: (BuildContext context, double d, _) => SizedBox.square(
            dimension: d,
            child: DecoratedBox(
              key: const ValueKey<String>('player-seek-thumb'),
              decoration: BoxDecoration(
                color: p.action,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(PlayerSeekBar old) {
    super.didUpdateWidget(old);
    // Disabled mid-drag: the recognizer is dropped without an end call, so
    // the bubble must not stay (D173 r1 P2-1).
    if (_dragging && !_enabled) {
      _dragging = false;
      _last = null;
    }
  }

  bool get _enabled =>
      widget.duration > Duration.zero && widget.onScrubEnd != null;

  Duration _at(double dx, double width) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    double f = width <= 0 ? 0 : (dx / width).clamp(0.0, 1.0).toDouble();
    if (rtl) f = 1 - f;
    return Duration(microseconds: (widget.duration.inMicroseconds * f).round());
  }

  void _start(double dx, double w) {
    setState(() => _dragging = true);
    widget.onScrubStart?.call();
    widget.onScrub?.call(_last = _at(dx, w));
  }

  void _move(double dx, double w) => widget.onScrub?.call(_last = _at(dx, w));

  void _end() {
    if (!_dragging) return;
    // The bar was removed under a held finger (the stream failed): the
    // recognizer is disposed while the frame finalizes the tree and its
    // tap-cancel lands here with the tree locked. Nothing may be marked
    // dirty then, and the drag is dropped without an end call, like a
    // disabled bar (D173 r1 P2-1).
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _dragging = false;
      _last = null;
      return;
    }
    setState(() => _dragging = false);
    final Duration at = _last ?? widget.position;
    _last = null;
    widget.onScrubEnd?.call(at);
  }

  void _nudge(int dir) {
    if (!_enabled) return;
    Duration t = widget.position + widget.step * dir;
    if (t < Duration.zero) t = Duration.zero;
    if (t > widget.duration) t = widget.duration;
    widget.onScrubEnd!(t);
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool known = widget.duration > Duration.zero;
    final bool active = _dragging || widget.scrubbing != null;
    final double thumb = active
        ? PlayerSeekBar.thumbSizeDragging
        : PlayerSeekBar.thumbSize;
    final Duration grow = StashMotion.of(context, StashTokens.durMicro);
    final bool edge = widget.edge;
    final bool rest = widget.resting && !active;
    final bool taps = _enabled && !widget.dragOnly;
    final Widget bar = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double w = c.maxWidth;
        final double h = edge && c.hasBoundedHeight
            ? c.maxHeight
            : StashTokens.minTouchTarget;
        // On the edge the thumb is centred on the rail: above the video's
        // bottom by half the rail (D173 Q2 A).
        final double thumbMid = active
            ? PlayerSeekBar.trackActiveHeight / 2
            : PlayerSeekBar.trackHeight / 2;
        return GestureDetector(
          // Drag only (D173): the drawing below takes no hits, so a tap
          // reaches the video under the bar.
          behavior: widget.dragOnly
              ? HitTestBehavior.translucent
              : HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onHorizontalDragStart: _enabled
              ? (DragStartDetails d) => _start(d.localPosition.dx, w)
              : null,
          onHorizontalDragUpdate: _enabled
              ? (DragUpdateDetails d) => _move(d.localPosition.dx, w)
              : null,
          onHorizontalDragEnd: _enabled ? (_) => _end() : null,
          onHorizontalDragCancel: _enabled ? _end : null,
          onTapDown: taps
              ? (TapDownDetails d) => _start(d.localPosition.dx, w)
              : null,
          onTapUp: taps ? (_) => _end() : null,
          onTapCancel: taps ? _end : null,
          child: IgnorePointer(
            ignoring: widget.dragOnly,
            child: ProgressGlide(
              position: widget.scrubbing ?? widget.position,
              duration: widget.duration,
              gliding: widget.gliding && !active,
              builder: (BuildContext context, Duration shown) {
                final double f = widget.duration > Duration.zero
                    ? (shown.inMicroseconds / widget.duration.inMicroseconds)
                          .clamp(0.0, 1.0)
                          .toDouble()
                    : 0;
                final Widget rail = TweenAnimationBuilder<double>(
                  // D173 Q2 A: on the edge the rail thickens in place when
                  // the controls show (2 to 4 dp).
                  tween: Tween<double>(
                    end: edge && rest
                        ? PlayerTokens.seekRestTrack
                        : PlayerSeekBar.trackHeight,
                  ),
                  duration: widget.lookChange,
                  curve: StashTokens.easeSheet,
                  builder: (BuildContext context, double thick, _) =>
                      CustomPaint(
                        key: const ValueKey<String>('player-seek-rail'),
                        painter: SeekRailPainter(
                          fraction: f,
                          buffered: 0,
                          markers: widget.markers,
                          thickness: thick,
                          rail: p.seekRail,
                          bufferedColor: p.seekBuffered,
                          fill: p.action,
                          rtl: rtl,
                          growActive: active,
                          anchorBottom: edge,
                        ),
                      ),
                );
                return SizedBox(
                  key: const ValueKey<String>('player-seek-track'),
                  height: h,
                  width: w,
                  child: Stack(
                    // On the edge the thumb reaches a little below the
                    // video (D173 Q2 A).
                    clipBehavior: edge ? Clip.none : Clip.hardEdge,
                    children: <Widget>[
                      // Render-only wrappers: a position tick rebuilds
                      // just the glide and the rail (O-F17 budget).
                      Align(
                        alignment: edge
                            ? Alignment.bottomCenter
                            : Alignment.center,
                        child: SizedBox(
                          height: PlayerSeekBar.trackActiveHeight,
                          width: w,
                          child: rail,
                        ),
                      ),
                      if (known)
                        // The slot follows the position at once; only the
                        // dot's size and opacity animate.
                        CustomSingleChildLayout(
                          delegate: _ThumbSlot(
                            Offset(
                              (rtl ? 1 - f : f) * w,
                              edge ? h - thumbMid : h / 2,
                            ),
                          ),
                          child: _thumb(
                            p,
                            rest: rest,
                            active: active,
                            size: thumb,
                            grow: grow,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
    final Duration up = widget.position + widget.step > widget.duration
        ? widget.duration
        : widget.position + widget.step;
    final Duration down = widget.position - widget.step < Duration.zero
        ? Duration.zero
        : widget.position - widget.step;
    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      value: widget.valueLabel(widget.position),
      increasedValue: _enabled ? widget.valueLabel(up) : null,
      decreasedValue: _enabled ? widget.valueLabel(down) : null,
      onIncrease: _enabled ? () => _nudge(1) : null,
      onDecrease: _enabled ? () => _nudge(-1) : null,
      excludeSemantics: true,
      child: bar,
    );
  }
}

/// Places the thumb with its centre on [centre] (the scrub point on the
/// rail's middle line); it may reach past the box (on the edge, below the
/// video).
class _ThumbSlot extends SingleChildLayoutDelegate {
  const _ThumbSlot(this.centre);

  final Offset centre;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) =>
      centre - Offset(child.width / 2, child.height / 2);

  @override
  bool shouldRelayout(_ThumbSlot old) => old.centre != centre;
}
