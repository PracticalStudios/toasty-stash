import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Size;

/// One segment of the gallery progress line, placed inside the line box.
@immutable
class SegmentSpec {
  const SegmentSpec({
    required this.index,
    required this.center,
    required this.scale,
    required this.opacity,
  });

  /// 0-based image index.
  final int index;

  /// Horizontal centre inside the line box (dp).
  final double center;

  /// 1 = full size; edge segments shrink toward [SegmentWindow.minScale].
  final double scale;

  /// 1 = opaque; edge segments fade to 0 just past the window.
  final double opacity;
}

/// D82.15: the line's sizes for one screen: segment width and gap, and how
/// many segments the window draws. Phones use [SegmentWindow.phone]; wider
/// screens get a longer line from [SegmentWindow.forScreen].
///
/// D89 G2a: a touch makes the line taller, never wider. The touched width
/// and gap equal the resting ones on every built-in line; only the height
/// grows ([SegmentWindow.height] → [pressedHeight], the same on every
/// screen).
@immutable
class LineMetrics {
  const LineMetrics({
    required this.width,
    required this.gap,
    required this.pressedWidth,
    required this.pressedGap,
    required this.reach,
    required this.fadeCount,
    this.pressedHeight = SegmentWindow.pressedHeight,
  });

  /// Segment height while a touch is held.
  final double pressedHeight;

  /// Segment width and gap at rest.
  final double width;
  final double gap;

  /// Segment width and gap while a touch is held (D89 G2a: the resting
  /// ones on every built-in line).
  final double pressedWidth;
  final double pressedGap;

  /// Segments drawn on each side of the current one.
  final int reach;

  /// Segments nearest each edge that shrink and fade.
  final int fadeCount;

  /// Every segment full size up to this many images.
  int get fullUpTo => 2 * reach + 1;

  double get slot => width + gap;
  double get pressedSlot => pressedWidth + pressedGap;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// Segment width at pressed progress [t] (0 at rest, 1 fully pushed).
  double widthAt(double t) => _lerp(width, pressedWidth, t);

  /// Gap between segments at pressed progress [t].
  double gapAt(double t) => _lerp(gap, pressedGap, t);

  /// Centre-to-centre slot at pressed progress [t].
  double slotAt(double t) => widthAt(t) + gapAt(t);

  /// Segment height at pressed progress [t] (the same on every screen).
  double heightAt(double t) => _lerp(SegmentWindow.height, pressedHeight, t);

  /// Natural (unclamped) width of the line box for [count] images at
  /// pressed progress [t].
  double naturalWidth(int count, double t) {
    final double w = widthAt(t);
    final double g = gapAt(t);
    return count <= fullUpTo
        ? math.max(0, count * (w + g) - g)
        : (2 * reach + 1) * (w + g) - g;
  }

  /// Width of the line box for [count] images at pressed progress [t],
  /// clamped to [maxWidth] when given.
  double boxWidth(int count, [double t = 0, double? maxWidth]) {
    final double nat = naturalWidth(count, t);
    return maxWidth == null ? nat : math.min(nat, maxWidth);
  }

  /// The image index under [dx] inside the line box (see
  /// [SegmentWindow.indexAt]).
  int indexAt(
    double dx,
    int count,
    double center, {
    double t = 0,
    double? maxWidth,
    bool rtl = false,
  }) {
    if (count <= 1) return 0;
    final double mid = boxWidth(count, t, maxWidth) / 2;
    final double d = (dx - mid) / slotAt(t);
    return (rtl ? center - d : center + d).round().clamp(0, count - 1);
  }

  /// The segments to draw (see [SegmentWindow.layout]). D89 G2b / G4a:
  /// the window is centred on [center] for every gallery size (the
  /// filmstrip: the current image sits in the middle, above the pill, and
  /// a small gallery hangs off to one side at its ends). [rtl] mirrors the
  /// strip, as the pager flips in a right-to-left locale.
  ///
  /// R77 (N2): [edgeHalf], when given, is half the width the strip may be
  /// drawn in, measured from the box's centre (the line's full available
  /// width, wider than the box for a small gallery). Any segment within
  /// [SegmentWindow.edgeFadeSlots] slots of that edge shrinks and fades
  /// like the window's own edge and is gone before its outer end reaches
  /// it, so a strip never ends in a cut-off segment.
  List<SegmentSpec> layout(
    int count,
    double center, {
    double t = 0,
    double? maxWidth,
    bool rtl = false,
    double? edgeHalf,
  }) {
    final List<SegmentSpec> out = _layout(count, center, t, maxWidth, rtl);
    if (edgeHalf == null) return out;
    final double mid = boxWidth(count, t, maxWidth) / 2;
    // Where a full-size segment's centre sits when its end touches the
    // edge: a fading segment only shrinks, so it never crosses the edge.
    final double end = edgeHalf - widthAt(t) / 2;
    // Full size up to [full] from the middle. A gallery that draws every
    // segment fades only in the last slot before the edge (and never
    // within its own half-length).
    double full = end - SegmentWindow.edgeFadeSlots * slotAt(t);
    if (count <= fullUpTo) {
      full = math.max(end - slotAt(t), count / 2 * slotAt(t));
    }
    full = math.min(full, end - 1e-6);
    return <SegmentSpec>[
      for (final SegmentSpec s in out)
        if (end - (s.center - mid).abs() > 0)
          _faded(
            s,
            ((end - (s.center - mid).abs()) / (end - full)).clamp(0, 1),
          ),
    ];
  }

  static SegmentSpec _faded(SegmentSpec s, double e) {
    if (e >= 1) return s;
    final double f = s.opacity * e;
    return SegmentSpec(
      index: s.index,
      center: s.center,
      scale: SegmentWindow.minScale + (1 - SegmentWindow.minScale) * f,
      opacity: f,
    );
  }

  List<SegmentSpec> _layout(
    int count,
    double center,
    double t,
    double? maxWidth,
    bool rtl,
  ) {
    if (count <= 0) return const <SegmentSpec>[];
    final double slot = slotAt(t);
    final double mid = boxWidth(count, t, maxWidth) / 2;
    final double sign = rtl ? -1 : 1;
    if (count <= fullUpTo) {
      return <SegmentSpec>[
        for (int i = 0; i < count; i++)
          SegmentSpec(
            index: i,
            center: mid + sign * (i - center) * slot,
            scale: 1,
            opacity: 1,
          ),
      ];
    }
    // Full size up to [fadeStart] away, gone at [fadeEnd].
    final double fadeStart = (reach - fadeCount).toDouble();
    final double fadeEnd = reach + 1.0;
    final int first = math.max(0, (center - fadeEnd).ceil());
    final int last = math.min(count - 1, (center + fadeEnd).floor());
    final List<SegmentSpec> out = <SegmentSpec>[];
    for (int i = first; i <= last; i++) {
      final double d = i - center;
      final double ad = d.abs();
      if (ad >= fadeEnd) continue;
      final double fade = ad <= fadeStart
          ? 1
          : ((fadeEnd - ad) / (fadeEnd - fadeStart)).clamp(0.0, 1.0);
      out.add(
        SegmentSpec(
          index: i,
          center: mid + sign * d * slot,
          scale: SegmentWindow.minScale + (1 - SegmentWindow.minScale) * fade,
          opacity: fade,
        ),
      );
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is LineMetrics &&
      other.width == width &&
      other.gap == gap &&
      other.pressedWidth == pressedWidth &&
      other.pressedGap == pressedGap &&
      other.reach == reach &&
      other.fadeCount == fadeCount &&
      other.pressedHeight == pressedHeight;

  @override
  int get hashCode => Object.hash(
    width,
    gap,
    pressedWidth,
    pressedGap,
    reach,
    fadeCount,
    pressedHeight,
  );
}

/// D64 / S1 / D89: the gallery line, a filmstrip of one segment per image.
/// At most [reach] segments are drawn on each side of the centre (19 in
/// all, 282 dp on phones); in a bigger gallery the [fadeCount] nearest
/// each end of that window shrink and fade, so more are felt beyond.
///
/// D89 (mockups/decisions/gallery-line.html, the owner's picks):
/// * G2b / G4a: every gallery, whatever its size, is a filmstrip: the
///   current image sits in the middle above the pill, and the whole strip
///   slides with the finger while scrubbing.
/// * G2a: a touch makes the segments taller ([height] → [pressedHeight]),
///   never wider: widths, gaps and positions never change.
/// * G4b: dragging past the first or last image gives a little
///   ([rubber]: at most [rubberMax] slots) and springs back on release.
/// * G3b: the touch band spans the full width of the counter's area,
///   [touchHeight] tall, with a [deadZone] strip above it.
///
/// D82.15: on tablets ([forScreen]) the line grows with the screen, about
/// [tabletFraction] of the width up to [tabletMaxWidth], with somewhat
/// wider segments and more of them. The static members below are the
/// phone line ([phone]).
///
/// Cost: O(visible) = at most 2 x reach + 3 specs per layout, whatever
/// the gallery size (2,000 images lay out the same boxes as 40).
abstract final class SegmentWindow {
  static const double width = 12;
  static const double height = 6;

  /// D89 G2a: segment height while a touch is held (6 → 10 dp; the
  /// owner's note asked for 10 rather than the page's 8, for more
  /// feedback).
  static const double pressedHeight = 10;

  /// D84.6 / D89 G3b: the line's invisible touch area, the full width of
  /// the counter's area: from the pill's top (8 dp below the drawn line)
  /// up to 42 dp above the resting line's top, so it never covers the
  /// pill (a tap there still opens the details).
  static const double touchHeight = 56;

  /// D84.6 / D89 G3b: the full-width strip between the touch area and the
  /// image pager where neither responds, so an image swipe and a line
  /// swipe never mix.
  static const double deadZone = 12;

  /// D89 G2a: the touched segment is exactly as wide as the resting one.
  static const double pressedWidth = width;
  static const double pressedGap = gap;
  static const double pressedSlot = pressedWidth + pressedGap;

  static const double gap = 3;
  static const double slot = width + gap;

  /// Inset the line keeps from each edge of its area.
  static const double sideMargin = 16;

  /// Every segment full size up to this many images.
  static const int fullUpTo = 19;

  /// Segments drawn on each side of the current one.
  static const int reach = 9;

  /// Segments nearest each edge that shrink and fade.
  static const int fadeCount = 4;
  static const double minScale = 0.5;

  /// R77 (N2): segments within this many slots of the edge of the area
  /// the strip may be drawn in shrink and fade out (see
  /// [LineMetrics.layout]'s edgeHalf).
  static const double edgeFadeSlots = 1.5;

  /// D89 G4b: the rubber band past either end. A drag [x] slots past the
  /// end shows the strip rubberMax × (1 − 1 / (1 + x × [rubberStiffness]
  /// / rubberMax)) slots past it: 1:1 at first, never more than
  /// [rubberMax] slots (the decision page's constants).
  static const double rubberMax = 2.2;
  static const double rubberStiffness = 0.55;

  /// D89 G4b: the drawn position (in images, fractional) for a raw
  /// position [raw] in a gallery whose last index is [last]: [raw] inside
  /// the gallery, rubber-banded past either end.
  static double rubber(double raw, int last) {
    double give(double x) =>
        rubberMax * (1 - 1 / (1 + x * rubberStiffness / rubberMax));
    if (raw < 0) return -give(-raw);
    if (raw > last) return last + give(raw - last);
    return raw;
  }

  /// The phone line (D70 segments; D89 G2a: never wider when touched).
  static const LineMetrics phone = LineMetrics(
    width: width,
    gap: gap,
    pressedWidth: pressedWidth,
    pressedGap: pressedGap,
    reach: reach,
    fadeCount: fadeCount,
  );

  /// D82.15: screens whose shorter side is at least this wide are tablets.
  static const double tabletShortestSide = 600;

  /// D82.15: a tablet's resting line is about this fraction of the screen
  /// width, at most [tabletMaxWidth].
  static const double tabletFraction = 0.6;
  static const double tabletMaxWidth = 960;

  /// Segments on a tablet are at most this much wider than on a phone
  /// (the rest of the extra length is more segments).
  static const double maxSegmentScale = 1.6;

  /// The line's sizes for a screen of [size]: [phone] unless the shorter
  /// side is a tablet's. On a tablet the resting line aims for
  /// min([tabletFraction] x width, [tabletMaxWidth]): segment sizes scale
  /// by sqrt(target / phone line), capped at [maxSegmentScale], and the
  /// window draws as many (an odd number, at least the phone's 19) as fit.
  /// 1500 dp wide: 37 segments of 19.2 + 4.8 dp, an ~883 dp line (59 %).
  /// Touched, the segments keep that width and gap (D89 G2a).
  static LineMetrics forScreen(Size size) {
    if (size.shortestSide < tabletShortestSide) return phone;
    final double target = math.min(tabletFraction * size.width, tabletMaxWidth);
    final double phoneLine = phone.naturalWidth(1 << 20, 0);
    final double k = math
        .sqrt(math.max(1, target / phoneLine))
        .clamp(1.0, maxSegmentScale);
    final double w = width * k;
    final double g = gap * k;
    final int n = ((target + g) / (w + g)).floor();
    final int r = math.max(reach, (n - 1) ~/ 2);
    return LineMetrics(
      width: w,
      gap: g,
      pressedWidth: w,
      pressedGap: g,
      reach: r,
      fadeCount: (r * fadeCount / reach).round(),
    );
  }

  /// Segment width at pressed progress [t] (0 at rest, 1 fully pushed).
  static double widthAt(double t) => phone.widthAt(t);

  /// Gap between segments at pressed progress [t].
  static double gapAt(double t) => phone.gapAt(t);

  /// Centre-to-centre slot at pressed progress [t].
  static double slotAt(double t) => phone.slotAt(t);

  /// Segment height at pressed progress [t].
  static double heightAt(double t) => phone.heightAt(t);

  /// Natural (unclamped) width of the phone line box for [count] images
  /// at pressed progress [t].
  static double naturalWidth(int count, double t) =>
      phone.naturalWidth(count, t);

  /// Width of the phone line box for [count] images at pressed progress
  /// [t] (default 0: the resting line), clamped to [maxWidth] when given.
  static double boxWidth(int count, [double t = 0, double? maxWidth]) =>
      phone.boxWidth(count, t, maxWidth);

  /// The image index under [dx] inside the line box for [count] images,
  /// while the window is centred on [center] (0-based; fractional allowed)
  /// at pressed progress [t]. Used for taps; the inverse of [layout], so a
  /// tap on a segment's box always yields its index. [rtl] mirrors it.
  static int indexAt(
    double dx,
    int count,
    double center, {
    double t = 0,
    double? maxWidth,
    bool rtl = false,
  }) => phone.indexAt(dx, count, center, t: t, maxWidth: maxWidth, rtl: rtl);

  /// The segments to draw for [count] images with the window centred on
  /// [center] (0-based; fractional while it slides) at pressed progress
  /// [t], clamped to [maxWidth]. [rtl] mirrors the strip.
  static List<SegmentSpec> layout(
    int count,
    double center, {
    double t = 0,
    double? maxWidth,
    bool rtl = false,
    double? edgeHalf,
  }) => phone.layout(
    count,
    center,
    t: t,
    maxWidth: maxWidth,
    rtl: rtl,
    edgeHalf: edgeHalf,
  );
}
