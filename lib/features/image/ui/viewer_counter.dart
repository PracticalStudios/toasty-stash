import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show DeviceGestureSettings, DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
// intl also exports a TextDirection; keep Flutter's (dart:ui) for
// Directionality checks.
import 'package:intl/intl.dart' hide TextDirection;

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'viewer_counter_geometry.dart';

export 'viewer_counter_geometry.dart';

part 'viewer_counter_gesture.dart';
part 'viewer_counter_line.dart';
part 'viewer_counter_parts.dart';

/// Light ink for anything drawn straight on media in the viewer: the same
/// theme-independent on-media ink the cards, player and Reels draw with,
/// so the counter matches the rest of the app over a photo.
Color viewerMediaInk(StashPalette p) => p.mediaInk;

/// D64 variant B: the gallery position counter at the bottom centre of the
/// full-screen viewer, above the system gesture area — a small "12 / 40"
/// pill (translucent dark, 12 sp tabular figures) with the gallery line
/// ([SegmentWindow]) above it.
///
/// D89 (the owner's picks on mockups/decisions/gallery-line.html; the
/// page's prototype is the spec):
/// * G2b / G4a, filmstrip for every gallery size: the current image's
///   segment sits in the middle, above the pill; a page change slides the
///   strip there ([slide], [slideCurve]); a small gallery hangs off to one
///   side at its first and last image.
/// * G3a: a drag on the line moves the strip 1:1 with the finger, swipe
///   left = next (like paging the photos); the selection is the image
///   under the middle. A release faster than [minFlingVelocity] coasts on
///   ([flingDrag]); a touch catches a coasting strip. A tap on the band
///   selects the image under the finger.
/// * G1: the counter floats no preview; it reports the image being
///   scrubbed to [onScrub] (the viewer shows that image itself) and hands
///   the chosen one to [onSeek] on release.
/// * G2a: [growDelay] after the finger lands the segments grow taller
///   ([grow], [growCurve]) to [SegmentWindow.pressedHeight], never wider,
///   and shrink back with the release's [slide].
/// * G4b: past either end the strip gives a little
///   ([SegmentWindow.rubber]) and springs back over [slide] on release.
///   A fling stops at the end.
/// * G3b: the touch band is the full width of the counter's area and
///   [SegmentWindow.touchHeight] tall (from the pill's top, so a tap on
///   the pill still opens the details), with a full-width
///   [SegmentWindow.deadZone] strip above it where nothing responds.
/// * A light selection tick plays per image passed ([tickGap]).
/// * Hides with the viewer's controls ([shown] false: zoomed in or a
///   slideshow running) and stays when the details overlay is open.
///   Reduced motion: every slide, growth and fling lands at once.
/// * D82.15: the line scales with the screen ([SegmentWindow.forScreen]).
///   R77 (N3): with the tablet details pane open ([endInset]) the whole
///   counter centres in the space beside the pane.
/// * Screen readers: the pill is a polite live region reading "Image 12
///   of 40", so it is announced once per page change; the line is a slider
///   with the same value and increase / decrease actions (one image per
///   step). The segment boxes themselves are not read.
/// * Right-to-left locales flip the swipe direction and mirror the strip.
class ViewerCounter extends StatefulWidget {
  const ViewerCounter({
    super.key,
    required this.index,
    required this.total,
    required this.shown,
    this.onSeek,
    this.onScrub,
    this.endInset = 0,
    this.top = false,
  });

  /// 0-based.
  final int index;
  final int total;
  final bool shown;

  /// D106.2: mirror the counter to the top of the viewer, under the status
  /// bar / safe area, with the pill at the top edge, the line below it,
  /// then the touch band and the dead strip (the drawn order is reversed).
  /// Every behaviour (grow, filmstrip, tap, rubber band, fling) is the
  /// same, with the growth's fixed edge and direction mirrored.
  final bool top;

  /// Jumps the viewer to image [i] (0-based): a tap on the band or the end
  /// of a drag. Null (or [shown] false) makes the line non-interactive.
  final ValueChanged<int>? onSeek;

  /// D89 G1: the image a gesture on the line is choosing (0-based), each
  /// time it changes, so the viewer can show that image itself; null once
  /// the gesture has settled (after [onSeek], if any).
  final ValueChanged<int?>? onScrub;

  /// Width of the details side pane at the window's end edge (0 when it
  /// is closed). R77 (N3): the counter (line, pill, touch band and dead
  /// strip) centres in the space beside the pane and never covers it.
  final double endInset;

  /// Gap above the system gesture area / bottom inset.
  static const double bottomGap = StashTokens.space3;

  /// Gap between the line and the pill.
  static const double lineGap = StashTokens.space2;

  /// The strip's slide to its resting place (a page change, a release, the
  /// rubber band's spring back) and the shrink that goes with a release.
  static const Duration slide = Duration(milliseconds: 340);
  static const Curve slideCurve = Cubic(0.22, 0.8, 0.2, 1);

  /// D89 G2a: the growth on touch starts this long after the finger lands
  /// and runs [grow] on [growCurve].
  static const Duration growDelay = Duration(milliseconds: 100);
  static const Duration grow = Duration(milliseconds: 120);
  static const Curve growCurve = Curves.easeOut;

  /// D82.4: a drag moves this far (dp) before it scrubs (the decision
  /// page's slop); less is a tap.
  static const double touchSlop = 8;

  /// D82.4: releases faster than this (dp/s) coast on with momentum; the
  /// coasting speed keeps [flingDrag] of itself per second (a 3,000 dp/s
  /// phone fling passes ~35 images) and stops under [flingStopVelocity]
  /// images/s. Ticks play at most once per [tickGap].
  static const double minFlingVelocity = 500;
  static const double flingDrag = 0.05;
  static const double flingStopVelocity = 2;
  static const Duration tickGap = Duration(milliseconds: 30);

  /// Pill fill: the media pill tone (black 60%), readable over any photo
  /// and over the details overlay's dim.
  static const Color pillFill = StashTokens.mediaPill;

  /// Inactive segment: white 35%.
  static const Color inactive = Color(0x59FFFFFF);

  /// The faint dark edge under each segment (drawn at 35 % of its fade).
  static const Color segmentShadow = Color(0xFF000000);

  static final Map<String, NumberFormat> _formats = <String, NumberFormat>{};

  /// Distance of the counter's bottom edge from the window's bottom.
  static double bottomOf(BuildContext context) {
    final MediaQueryData m = MediaQuery.of(context);
    return math.max(m.padding.bottom, m.systemGestureInsets.bottom) + bottomGap;
  }

  /// D106.2: distance of the counter's top edge from the window's top (the
  /// mirror of [bottomOf]: the status bar / top safe area plus the gap).
  static double topOf(BuildContext context) {
    final MediaQueryData m = MediaQuery.of(context);
    return math.max(m.padding.top, m.systemGestureInsets.top) + bottomGap;
  }

  /// Pill text size (sp) and line height.
  static const double fontSize = 12;
  static const double lineHeight = 1.2;
  static const EdgeInsets pillPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: StashTokens.space1 + 1,
  );

  /// Height of the "12 / 40" pill: the scaled text line plus its padding,
  /// rounded up to whole physical pixels. R77 (N4): the pill is laid out
  /// at exactly this height, and the touch band, the dead strip and the
  /// counter's own box are all placed from it, so at any text size they
  /// meet edge to edge with no sub-pixel overlap or gap.
  static double pillHeightOf(BuildContext context) {
    final double raw =
        MediaQuery.textScalerOf(context).scale(fontSize) * lineHeight +
        pillPadding.vertical;
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    return dpr > 0 ? (raw * dpr - 1e-6).ceilToDouble() / dpr : raw;
  }

  /// Height of the window's bottom zone the counter takes for [total]
  /// images (from the bottom edge to the top of the dead strip above the
  /// touch band), so other layers keep their text out of it.
  static double zoneHeight(BuildContext context, int total) {
    final double pill = pillHeightOf(context);
    final double line = total > 1
        ? SegmentWindow.touchHeight + SegmentWindow.deadZone
        : 0;
    return bottomOf(context) + pill + line + StashTokens.space2;
  }

  /// D106.2: the mirror of [zoneHeight] at the top of the window: from the
  /// top edge to the bottom of the dead strip below the touch band. Other
  /// layers (the details overlay) keep their text out of it.
  static double topZoneHeight(BuildContext context, int total) {
    final double pill = pillHeightOf(context);
    final double line = total > 1
        ? SegmentWindow.touchHeight + SegmentWindow.deadZone
        : 0;
    return topOf(context) + pill + line + StashTokens.space2;
  }

  @override
  State<ViewerCounter> createState() => _ViewerCounterState();
}

class _ViewerCounterState extends State<ViewerCounter>
    with TickerProviderStateMixin {
  /// Image chosen on the line, until [ViewerCounter.index] catches up;
  /// null follows the viewer.
  int? _scrub;

  /// A touch owns the line: from touch-down until the gesture settles
  /// (a fling included). The strip is then drawn at the finger's position
  /// ([_raw], rubber-banded), not at the resting centre.
  bool _held = false;

  /// A drag or a fling is in flight: the selection then comes from the
  /// strip's position ([_pos]).
  bool _dragging = false;

  /// The strip's position (images, fractional) when the finger landed.
  double _from = 0;

  /// The finger's travel since it landed, in dp, positive toward the next
  /// images (left in LTR, right in RTL): a drag's own travel, or a fling's
  /// coasting.
  double _g = 0;

  /// Image under a tap's touch-down (committed on tap up).
  int? _tapIndex;

  /// A touch caught a running fling: the gesture settles there.
  bool _caught = false;

  /// D82.4: the last image a selection tick (and [ViewerCounter.onScrub])
  /// was given, and when the last tick played.
  int? _tickIndex;
  Duration _tickAt = Duration.zero;

  /// Whether [ViewerCounter.onScrub] was told an image this gesture.
  bool _scrubbing = false;

  /// The pointer the gesture follows (the first on the band).
  int? _pointer;

  /// The resting centre's slide: from [_cFrom] to [_cTo] on
  /// [ViewerCounter.slideCurve]. [_cTo] is the resting centre otherwise.
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: ViewerCounter.slide,
  )..addListener(_repaint);
  double _cFrom = 0;
  double _cTo = 0;

  /// D89 G2a: the growth's clock (0 → 1 over the delay plus the growth,
  /// or over the release's shrink). [_t] is the drawn progress (0 at
  /// rest, 1 fully tall), [_tc] its linear progress (the page's model).
  late final AnimationController _grow = AnimationController(vsync: this)
    ..addListener(_onGrowTick);
  bool _pressing = false;
  double _gFrom = 0;
  double _gT1 = 0;
  Duration _gDur = Duration.zero;
  double _tc = 0;
  double _t = 0;

  /// D82.4: the momentum after a fling, as finger travel in dp ([_g]).
  late final AnimationController _fling =
      AnimationController.unbounded(vsync: this)
        ..addListener(_onFlingTick)
        ..addStatusListener(_onFlingStatus);

  int get _last => widget.total - 1;

  /// The image the viewer is on (or the line's pending choice).
  int get _idx => (_scrub ?? widget.index).clamp(0, _last);

  int get _selected => (_pos?.round() ?? _idx).clamp(0, _last);

  bool get _interactive => widget.shown && widget.onSeek != null;

  /// Cached from [didChangeDependencies] so gesture callbacks never look
  /// up an ancestor while the tree may be torn down.
  bool _reduced = false;
  bool _rtl = false;

  /// D82.15: the line's sizes for this screen.
  LineMetrics _m = SegmentWindow.phone;

  double _screenWidth = 0;

  /// R77 (N3): the part of the screen the counter lives in: the whole
  /// width, or the space beside the details side pane when it is open
  /// (the pane sits at the end edge).
  double get _areaLeft => _rtl ? widget.endInset : 0;
  double get _areaWidth => math.max(0, _screenWidth - widget.endInset);

  /// Horizontal centre of the line and the pill on screen.
  double get _axis => _areaLeft + _areaWidth / 2;

  /// The line's maximum width: its area minus [SegmentWindow.sideMargin]
  /// on each side.
  double get _maxLineWidth =>
      math.max(0, _areaWidth - 2 * SegmentWindow.sideMargin);

  double get _slot => _m.slotAt(_t);

  /// The resting centre (mid-slide included).
  double get _center => _slide.isAnimating
      ? _cFrom +
            (_cTo - _cFrom) * ViewerCounter.slideCurve.transform(_slide.value)
      : _cTo;

  /// The finger's position on the strip, in images, unclamped.
  double get _raw => _from + _g / _slot;

  /// The centre the strip is drawn at: under a touch it follows the
  /// finger (rubber-banded past the ends, G4b); else the resting centre.
  double get _drawCenter => _held ? SegmentWindow.rubber(_raw, _last) : _center;

  /// The selection while a drag or a fling is in flight; null otherwise.
  double? get _pos => _dragging
      ? SegmentWindow.rubber(_raw, _last).clamp(0.0, _last.toDouble())
      : null;

  void _repaint() {
    if (mounted) setState(() {});
  }

  /// [setState] is protected to [State] subclasses; the gesture helpers in
  /// viewer_counter_gesture.dart go through this so they can rebuild too.
  void _update(VoidCallback fn) => setState(fn);

  @override
  void initState() {
    super.initState();
    _cFrom = _cTo = widget.index.toDouble();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = StashMotion.reduced(context);
    _rtl = Directionality.of(context) == TextDirection.rtl;
    final Size size = MediaQuery.sizeOf(context);
    _screenWidth = size.width;
    // Segment sizes follow the screen, not the pane (N3).
    _m = SegmentWindow.forScreen(size);
  }

  @override
  void didUpdateWidget(ViewerCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index) return;
    // Any view change supersedes a local choice: follow the viewer again.
    // A page change from elsewhere (a photo swipe, a key, the slideshow)
    // ends a gesture in flight, and the strip slides to the new image.
    _scrub = null;
    // F7: a finger still on the line keeps its drag. The gesture is
    // re-anchored on the new image (the strip is drawn there and the
    // finger's travel counts from now), so the rest of the drag is not
    // lost. A tap in progress ends without a seek; a coasting fling (no
    // finger) ends where the viewer is, explicitly, with the slide below.
    if (_held && !_fling.isAnimating) return _reanchor();
    final double c0 = _drawCenter;
    if (_held) _abandon();
    if (_cTo != widget.index.toDouble()) _slideTo(c0, widget.index);
  }

  @override
  void dispose() {
    _fling.dispose();
    _grow.dispose();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color ink = viewerMediaInk(p);
    final NumberFormat f = ViewerCounter._formats.putIfAbsent(
      l.localeName,
      () => NumberFormat.decimalPattern(l.localeName),
    );
    final int position = _selected + 1;
    final TextStyle base =
        Theme.of(context).textTheme.labelMedium ?? const TextStyle();
    final double pillHeight = ViewerCounter.pillHeightOf(context);
    final Widget pill = Semantics(
      key: const ValueKey<String>('viewer-counter-live'),
      container: true,
      liveRegion: true,
      label: l.imageCounterSemantic(widget.index + 1, widget.total),
      excludeSemantics: true,
      child: DecoratedBox(
        key: const ValueKey<String>('viewer-counter-pill'),
        decoration: const BoxDecoration(
          color: ViewerCounter.pillFill,
          borderRadius: BorderRadius.all(Radius.circular(999)),
        ),
        // N4: laid out at exactly [pillHeight] (whole physical pixels), the
        // number the band, the dead strip and this stack are placed from.
        child: SizedBox(
          height: pillHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ViewerCounter.pillPadding.horizontal / 2,
            ),
            child: Align(
              widthFactor: 1,
              child: Text(
                l.positionCounter(f.format(position), f.format(widget.total)),
                key: const ValueKey<String>('viewer-counter-text'),
                maxLines: 1,
                style: base.copyWith(
                  fontSize: ViewerCounter.fontSize,
                  height: ViewerCounter.lineHeight,
                  fontWeight: FontWeight.w600,
                  color: ink,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return AnimatedOpacity(
      key: const ValueKey<String>('viewer-counter-fade'),
      opacity: widget.shown ? 1 : 0,
      duration: StashMotion.of(context, StashTokens.durState),
      curve: StashTokens.easeSheet,
      // The live region keeps announcing page changes while hidden
      // (slideshow), so the counter stays in the semantics tree.
      alwaysIncludeSemantics: true,
      // One [SegmentWindow.deadZone] taller than the drawn column: a Stack
      // hit-tests only its own bounds, and the dead strip sits directly
      // above the touch band. The top padding keeps the column at the
      // stack's bottom, so nothing drawn moves.
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // N3: centred in the space beside the side pane when it is open.
          Padding(
            padding: EdgeInsetsDirectional.only(end: widget.endInset),
            child: Center(
              child: Padding(
                // D106.2: the dead strip is above the column at the bottom,
                // below it at the top, so nothing drawn moves.
                padding: EdgeInsets.only(
                  top: !widget.top && widget.total > 1
                      ? SegmentWindow.deadZone
                      : 0,
                  bottom: widget.top && widget.total > 1
                      ? SegmentWindow.deadZone
                      : 0,
                ),
                child: Column(
                  key: const ValueKey<String>('viewer-counter'),
                  mainAxisSize: MainAxisSize.min,
                  children: widget.top
                      ? <Widget>[
                          IgnorePointer(child: pill),
                          if (widget.total > 1) ...<Widget>[
                            const SizedBox(height: ViewerCounter.lineGap),
                            _visualLine(ink),
                          ],
                        ]
                      : <Widget>[
                          if (widget.total > 1) ...<Widget>[
                            _visualLine(ink),
                            const SizedBox(height: ViewerCounter.lineGap),
                          ],
                          IgnorePointer(child: pill),
                        ],
                ),
              ),
            ),
          ),
          if (widget.total > 1) ...<Widget>[
            _hitBand(l, pillHeight),
            if (_interactive) _deadBand(pillHeight),
          ],
        ],
      ),
    );
  }
}
