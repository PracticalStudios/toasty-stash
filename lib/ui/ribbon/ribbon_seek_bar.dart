import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../media/progress_glide.dart';
import 'metadata_ribbon.dart';

/// Player timeline — the metadata ribbon expanded into a scrub bar split
/// into chapter segments at the markers (D26) with a time bubble (DESIGN-SYSTEM §3 appearance 2; prototype
/// `.seek`, `.seek-dot`, `.seek-tip`).
///
/// * Rest: 4 dp rail, buffered range, accent fill, 14 dp thumb; a 3 dp
///   transparent gap at each marker (no dots). No markers: one rail.
/// * Scrubbing (drag or tap): rail grows to 8 dp, thumb scales 1.35 on the
///   spring, the bubble fades up 6 dp in 160 ms with
///   [bubbleLabelBuilder]'s text (caller formats time and marker name).
/// * Unknown duration (zero) = loading: rail only, no thumb, no input.
/// * Disabled: [onSeek] null.
/// * Focused: accent ring; Left/Right arrows seek by [step].
/// * Screen readers: one adjustable node with increase/decrease by [step].
/// * 48 dp tall touch area; the gesture wins over horizontal swipes inside
///   the player (INTERACTION-MOTION-SPEC §5 row 3).
class RibbonSeekBar extends StatefulWidget {
  const RibbonSeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.semanticLabel,
    required this.valueLabelBuilder,
    required this.bubbleLabelBuilder,
    required this.onSeek,
    this.buffered,
    this.markers = const <RibbonMarker>[],
    this.onScrub,
    this.onScrubStart,
    this.step = const Duration(seconds: 10),
    this.focusNode,
    this.gliding = false,
  });

  final Duration position;

  /// Playing and not buffering: the fill and thumb glide between the
  /// position reports ([ProgressGlide]).
  final bool gliding;
  final Duration duration;
  final Duration? buffered;
  final List<RibbonMarker> markers;

  /// Caller text naming the control (for example "Seek").
  final String semanticLabel;

  /// Caller text for a position (for example "1:02 of 12:00").
  final String Function(Duration position) valueLabelBuilder;

  /// Caller text for the time bubble; [nearest] is the marker within 2% of
  /// the scrub point, if any.
  final String Function(Duration position, RibbonMarker? nearest)
  bubbleLabelBuilder;

  /// Commit a seek (drag end, tap, keyboard, screen-reader adjust).
  final ValueChanged<Duration>? onSeek;

  /// Live scrub position while dragging.
  final ValueChanged<Duration>? onScrub;
  final VoidCallback? onScrubStart;
  final Duration step;
  final FocusNode? focusNode;

  @override
  State<RibbonSeekBar> createState() => _RibbonSeekBarState();
}

class _RibbonSeekBarState extends State<RibbonSeekBar> {
  bool _scrubbing = false;
  bool _focused = false;
  double _scrubFraction = 0;

  bool get _known => widget.duration > Duration.zero;
  bool get _enabled => widget.onSeek != null && _known;

  double _fractionOf(Duration d) => _known
      ? (d.inMicroseconds / widget.duration.inMicroseconds)
            .clamp(0.0, 1.0)
            .toDouble()
      : 0;

  Duration _durationAt(double f) =>
      Duration(microseconds: (widget.duration.inMicroseconds * f).round());

  double _fractionFromDx(double dx, double width) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double f = (dx / width).clamp(0.0, 1.0).toDouble();
    return rtl ? 1 - f : f;
  }

  RibbonMarker? _nearest(double f) {
    RibbonMarker? best;
    double bestD = 0.02;
    for (final RibbonMarker m in widget.markers) {
      final double d = (m.position - f).abs();
      if (d <= bestD) {
        best = m;
        bestD = d;
      }
    }
    return best;
  }

  void _start(double f) {
    widget.onScrubStart?.call();
    setState(() {
      _scrubbing = true;
      _scrubFraction = f;
    });
    widget.onScrub?.call(_durationAt(f));
  }

  void _update(double f) {
    setState(() => _scrubFraction = f);
    widget.onScrub?.call(_durationAt(f));
  }

  void _end() {
    final double f = _scrubFraction;
    setState(() => _scrubbing = false);
    widget.onSeek?.call(_durationAt(f));
  }

  void _nudge(int direction) {
    if (!_enabled) return;
    Duration next = widget.position + widget.step * direction;
    if (next < Duration.zero) next = Duration.zero;
    if (next > widget.duration) next = widget.duration;
    widget.onSeek!(next);
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final bool reduced = StashMotion.reduced(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double f = _scrubbing ? _scrubFraction : _fractionOf(widget.position);
    final double buffered = widget.buffered == null
        ? 0
        : _fractionOf(widget.buffered!);
    final double rail = _scrubbing
        ? StashTokens.seekTrackActive
        : StashTokens.seekTrack;
    // While scrubbing, the segment under the thumb grows (D26); reduced
    // motion keeps the static style.
    final double grow = _scrubbing && !reduced && widget.markers.isNotEmpty
        ? StashTokens.seekSegmentGrow
        : 0;
    final Duration micro = StashMotion.of(context, StashTokens.durMicro);
    final TextStyle bubbleStyle =
        (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).copyWith(
          color: p.textPrimary,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        );

    final Widget bar = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double w = c.maxWidth;
        double x(double t) => (rtl ? 1 - t : t) * w;
        final Duration at = _durationAt(f);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onHorizontalDragStart: _enabled
              ? (DragStartDetails d) =>
                    _start(_fractionFromDx(d.localPosition.dx, w))
              : null,
          onHorizontalDragUpdate: _enabled
              ? (DragUpdateDetails d) =>
                    _update(_fractionFromDx(d.localPosition.dx, w))
              : null,
          onHorizontalDragEnd: _enabled ? (_) => _end() : null,
          onHorizontalDragCancel: _enabled
              ? () => setState(() => _scrubbing = false)
              : null,
          onTapDown: _enabled
              ? (TapDownDetails d) =>
                    _start(_fractionFromDx(d.localPosition.dx, w))
              : null,
          onTapUp: _enabled ? (_) => _end() : null,
          onTapCancel: _enabled
              ? () => setState(() => _scrubbing = false)
              : null,
          child: SizedBox(
            height: StashTokens.minTouchTarget,
            width: w,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: <Widget>[
                // Rail, buffered, fill and thumb: they glide between the
                // player's position reports (ux-motion r1 P2-6), and only
                // they rebuild per frame.
                Positioned.fill(
                  child: ProgressGlide.listen(
                    position: widget.position,
                    duration: widget.duration,
                    gliding: widget.gliding && !_scrubbing,
                    listenBuilder:
                        (BuildContext context, ValueListenable<Duration> pos) {
                          double gOf(Duration d) =>
                              _scrubbing ? _scrubFraction : _fractionOf(d);
                          final double g = gOf(pos.value);
                          return Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.centerLeft,
                            children: <Widget>[
                              // Rail, buffered, fill.
                              Positioned.fill(
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: micro,
                                    curve: StashTokens.easeEmphasized,
                                    height: rail + grow,
                                    child: ValueListenableBuilder<Duration>(
                                      valueListenable: pos,
                                      builder: (_, Duration d, _) =>
                                          CustomPaint(
                                            key: const ValueKey<String>(
                                              'seek-rail',
                                            ),
                                            size: Size(w, rail + grow),
                                            painter: SeekRailPainter(
                                              fraction: _known ? gOf(d) : 0,
                                              buffered: buffered,
                                              markers: <double>[
                                                for (final RibbonMarker m
                                                    in widget.markers)
                                                  m.position,
                                              ],
                                              thickness: rail,
                                              growActive: grow > 0,
                                              rail: p.seekRail,
                                              bufferedColor: p.seekBuffered,
                                              fill: p.action,
                                              rtl: rtl,
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                              // Thumb (moved at paint time as it glides).
                              if (_known)
                                Positioned(
                                  left: x(g) - StashTokens.seekThumb / 2,
                                  top:
                                      (StashTokens.minTouchTarget -
                                          StashTokens.seekThumb) /
                                      2,
                                  child: GlideShift(
                                    position: pos,
                                    dx: (Duration d) => x(gOf(d)) - x(g),
                                    child: IgnorePointer(
                                      child: AnimatedScale(
                                        key: const ValueKey<String>(
                                          'seek-thumb',
                                        ),
                                        scale: _scrubbing && !reduced
                                            ? StashTokens.seekThumbActiveScale
                                            : 1,
                                        duration: micro,
                                        curve: StashTokens.springPop,
                                        child: Container(
                                          width: StashTokens.seekThumb,
                                          height: StashTokens.seekThumb,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: p.action,
                                            border: Border.all(
                                              color: p.textPrimary,
                                              width: StashTokens.focusRingWidth,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                  ),
                ),
                // Time bubble.
                if (_known)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: StashTokens.minTouchTarget - StashTokens.space2,
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment(
                          (x(f) / (w == 0 ? 1 : w)) * 2 - 1,
                          1,
                        ),
                        child: AnimatedOpacity(
                          opacity: _scrubbing ? 1 : 0,
                          duration: micro,
                          curve: StashTokens.easeOut,
                          child: AnimatedSlide(
                            offset: _scrubbing
                                ? Offset.zero
                                : const Offset(0, 0.25),
                            duration: micro,
                            curve: StashTokens.easeOut,
                            child: DecoratedBox(
                              key: const ValueKey<String>('seek-bubble'),
                              decoration: BoxDecoration(
                                color: p.mediaPill,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(StashTokens.radiusSm),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: StashTokens.space2,
                                  vertical: StashTokens.space1,
                                ),
                                child: ExcludeSemantics(
                                  child: Text(
                                    widget.bubbleLabelBuilder(at, _nearest(f)),
                                    maxLines: 1,
                                    style: bubbleStyle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    final Widget focusable = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _SeekIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowRight): _SeekIntent(1),
      },
      actions: <Type, Action<Intent>>{
        _SeekIntent: CallbackAction<_SeekIntent>(
          onInvoke: (_SeekIntent i) {
            _nudge(rtl ? -i.direction : i.direction);
            return null;
          },
        ),
      },
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: _focused && _enabled
              ? Border.all(color: p.action, width: StashTokens.focusRingWidth)
              : null,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusSm),
          ),
        ),
        child: bar,
      ),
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
      value: widget.valueLabelBuilder(widget.position),
      increasedValue: _known ? widget.valueLabelBuilder(up) : null,
      decreasedValue: _known ? widget.valueLabelBuilder(down) : null,
      onIncrease: _enabled ? () => _nudge(1) : null,
      onDecrease: _enabled ? () => _nudge(-1) : null,
      excludeSemantics: true,
      child: focusable,
    );
  }
}

class _SeekIntent extends Intent {
  const _SeekIntent(this.direction);
  final int direction;
}

/// Seek rail: track, buffered range and fill, split into chapter segments
/// at each marker by a [gap] (D26; no dots). While scrubbing with
/// [growActive], the segment under the thumb uses the full canvas height
/// and the others stay [thickness] high. Exposed for tests.
class SeekRailPainter extends CustomPainter {
  SeekRailPainter({
    required this.fraction,
    required this.buffered,
    required this.markers,
    required this.thickness,
    required this.rail,
    required this.bufferedColor,
    required this.fill,
    required this.rtl,
    this.growActive = false,
    this.gap = StashTokens.seekMarkerGap,
    this.anchorBottom = false,
  });

  final double fraction;
  final double buffered;

  /// Marker positions, 0–1.
  final List<double> markers;
  final double thickness;
  final Color rail;
  final Color bufferedColor;
  final Color fill;
  final bool rtl;
  final bool growActive;
  final double gap;

  /// The rail sits on the bottom of the box and grows upward (the watch
  /// page's bar on the video's bottom edge, D173); otherwise centred.
  final bool anchorBottom;

  /// The segments for a rail [width] wide.
  List<(double, double)> spansFor(double width) =>
      segmentSpans(markers, width, gap: gap, rtl: rtl);

  @override
  void paint(Canvas canvas, Size size) {
    final List<(double, double)> spans = spansFor(size.width);
    final double thumbX = (rtl ? 1 - fraction : fraction) * size.width;
    double left(double t) => rtl ? size.width - t * size.width : 0;
    double right(double t) => rtl ? size.width : t * size.width;
    for (final (double a, double b) in spans) {
      final bool active = growActive && thumbX >= a && thumbX <= b;
      final double h = active ? size.height : thickness;
      final double top = anchorBottom ? size.height - h : (size.height - h) / 2;
      final Radius r = Radius.circular(h / 2);
      void part(double t, Color c) {
        if (t <= 0) return;
        final double l = a < left(t) ? left(t) : a;
        final double rr = b > right(t) ? right(t) : b;
        if (rr <= l) return;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(l, top, rr, top + h), r),
          Paint()..color = c,
        );
      }

      part(1, rail);
      part(buffered, bufferedColor);
      part(fraction, fill);
    }
  }

  @override
  bool shouldRepaint(SeekRailPainter old) =>
      old.fraction != fraction ||
      old.buffered != buffered ||
      !listEquals(old.markers, markers) ||
      old.thickness != thickness ||
      old.rail != rail ||
      old.bufferedColor != bufferedColor ||
      old.fill != fill ||
      old.rtl != rtl ||
      old.growActive != growActive ||
      old.gap != gap ||
      old.anchorBottom != anchorBottom;
}
