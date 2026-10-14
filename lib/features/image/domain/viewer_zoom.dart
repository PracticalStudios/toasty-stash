import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show Matrix4;

/// Zoom and pan of one viewer page.
///
/// A point `x` of the page (laid out at scale 1, image fitted inside the
/// viewport) is drawn at `c + offset + scale * (x - c)`, where `c` is the
/// viewport center. [offset] is clamped so a zoomed image never leaves a
/// gap at an edge it can cover, and a fitted image stays centered.
@immutable
class ViewerTransform {
  const ViewerTransform({this.scale = 1, this.offset = Offset.zero});

  static const ViewerTransform identity = ViewerTransform();

  final double scale;
  final Offset offset;

  /// Fork: `zoomFactor * 100 > 102`.
  bool get isZoomed => scale > ViewerZoom.zoomedThreshold;

  Matrix4 matrix(Size viewport) {
    final Offset c = viewport.center(Offset.zero);
    return Matrix4.identity()
      ..translateByDouble(c.dx + offset.dx, c.dy + offset.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }

  static ViewerTransform lerp(ViewerTransform a, ViewerTransform b, double t) =>
      ViewerTransform(
        scale: a.scale + (b.scale - a.scale) * t,
        offset: Offset.lerp(a.offset, b.offset, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is ViewerTransform &&
      other.scale == scale &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(scale, offset);

  @override
  String toString() => 'ViewerTransform(${scale.toStringAsFixed(2)}, $offset)';
}

/// Zoom rules of the viewer (fork `ImagePage.kt`: zoom 1–5, double tap
/// adds 1.5 to the zoom, zoom buttons ±0.15, holding up/down ±0.05, arrow
/// keys pan 30 dp) and the decode size for zoomed detail.
abstract final class ViewerZoom {
  static const double minScale = 1;
  static const double maxScale = 5;

  /// Fork `zoom(1.5f)` from 1.
  static const double doubleTapScale = 2.5;
  static const double buttonStep = 0.15;
  static const double holdStep = 0.05;

  /// Arrow-key pan per press while zoomed (logical px).
  static const double keyPanStep = 30;
  static const double zoomedThreshold = 1.02;

  /// Zoomed detail: from this scale the page decodes a sharper copy.
  static const double detailFromScale = 1.5;

  /// Sharper copy at most this many times the display size...
  static const double maxDetailScale = 3;

  /// ...and at most this many pixels (48 MB decoded).
  static const int maxDetailPixels = 12000000;

  /// [content] (intrinsic aspect) fitted inside [viewport]; the viewport
  /// itself when the content size is unknown.
  static Size fitted(Size? content, Size viewport) {
    if (content == null ||
        content.isEmpty ||
        !content.isFinite ||
        viewport.isEmpty) {
      return viewport;
    }
    final double s = math.min(
      viewport.width / content.width,
      viewport.height / content.height,
    );
    return Size(content.width * s, content.height * s);
  }

  /// [offset] limited for [scale] with the image [fit] inside [viewport].
  static Offset clampOffset(
    Offset offset,
    double scale,
    Size fit,
    Size viewport,
  ) {
    final double mx = math.max(0, (fit.width * scale - viewport.width) / 2);
    final double my = math.max(0, (fit.height * scale - viewport.height) / 2);
    return Offset(offset.dx.clamp(-mx, mx), offset.dy.clamp(-my, my));
  }

  /// Zooms to [scale] (clamped to 1–5) keeping the page point under
  /// [focal] (viewport coordinates) where it is.
  static ViewerTransform zoomAt(
    ViewerTransform t,
    double scale,
    Offset focal,
    Size viewport,
    Size fit,
  ) {
    final double s = scale.clamp(minScale, maxScale);
    if (s <= zoomedThreshold) return ViewerTransform.identity;
    final Offset c = viewport.center(Offset.zero);
    final Offset x = c + (focal - c - t.offset) / t.scale;
    final Offset o = focal - c - (x - c) * s;
    return ViewerTransform(scale: s, offset: clampOffset(o, s, fit, viewport));
  }

  /// Adds [delta] to the zoom around the viewport center (buttons, keys).
  static ViewerTransform zoomBy(
    ViewerTransform t,
    double delta,
    Size viewport,
    Size fit,
  ) => zoomAt(t, t.scale + delta, viewport.center(Offset.zero), viewport, fit);

  /// Moves a zoomed image by [delta]; a fitted image does not move.
  static ViewerTransform panBy(
    ViewerTransform t,
    Offset delta,
    Size viewport,
    Size fit,
  ) {
    if (!t.isZoomed) return ViewerTransform.identity;
    return ViewerTransform(
      scale: t.scale,
      offset: clampOffset(t.offset + delta, t.scale, fit, viewport),
    );
  }

  /// Double tap: zoom in at [focal], or back to fit when zoomed.
  static ViewerTransform doubleTap(
    ViewerTransform t,
    Offset focal,
    Size viewport,
    Size fit,
  ) => t.isZoomed
      ? ViewerTransform.identity
      : zoomAt(t, doubleTapScale, focal, viewport, fit);

  /// How many times the display size the zoomed-detail copy decodes at,
  /// or 1 when no sharper copy is needed. [displayPixels] is the fitted
  /// size in physical pixels.
  static double detailScale(double scale, Size displayPixels) {
    if (scale < detailFromScale || displayPixels.isEmpty) return 1;
    final double want = math.min(scale, maxDetailScale);
    final double area = displayPixels.width * displayPixels.height;
    final double cap = math.sqrt(maxDetailPixels / area);
    final double f = math.min(want, cap);
    return f <= 1 ? 1 : f;
  }
}

/// How a fitted photo is being pulled out of single mode (D99.2 / D99.4a).
enum ViewerPullKind { none, pinch, drag }

/// A fitted photo pulled out of single mode toward the grid (D99): a pinch
/// in below the fitted size (the photo follows the fingers and shrinks)
/// or a one-finger swipe down (it follows the finger and shrinks up to
/// 30 %). Drawn as `c + offset + scale * (x - c)` about the viewport
/// center, like [ViewerTransform]; the ground behind thins with
/// [progress] so the grid shows through.
@immutable
class ViewerPull {
  const ViewerPull({
    this.kind = ViewerPullKind.none,
    this.scale = 1,
    this.offset = Offset.zero,
  });

  static const ViewerPull none = ViewerPull();

  final ViewerPullKind kind;
  final double scale;
  final Offset offset;

  bool get active => kind != ViewerPullKind.none;

  /// A swipe down this far (dp) or a fling this fast (dp/s) goes to the
  /// grid when let go; shorter, the photo springs back (D99.2 A).
  static const double dragCommit = 80;
  static const double flingCommit = 700;

  /// Let go below this share of the fitted size, a pinch goes to the
  /// grid; above it, the photo springs back to fit (D99.4a A).
  static const double pinchCommit = 0.85;

  /// D113.9 (flick): a pinch let go this fast (scale per second, the same
  /// speed the grid's pinch-out uses) follows its direction: shrinking
  /// commits, spreading springs back, whatever the size.
  static const double pinchFling = 1;

  /// A fast pinch in commits only once it is at least this far in (a
  /// twitch at the start of a pinch is not a flick to the grid).
  static const double pinchFlingMinPull = 0.97;

  /// Smallest a pinch draws the photo, and the most a swipe shrinks it.
  static const double minPinchScale = 0.3;
  static const double maxDragShrink = 0.3;

  /// At full pull the ground behind the photo is down to this opacity.
  static const double groundAtPull = 0.3;

  /// A one-finger pull [dy] down (and [dx] across) in [viewport].
  factory ViewerPull.drag(Offset delta, Size viewport) {
    final double dy = math.max(0, delta.dy);
    final double h = math.max(1, viewport.height);
    return ViewerPull(
      kind: ViewerPullKind.drag,
      scale: 1 - math.min(maxDragShrink, dy / h * 0.9),
      offset: Offset(delta.dx, dy),
    );
  }

  /// A pinch at [scale] (< 1) whose fingers moved [shift].
  factory ViewerPull.pinch(double scale, Offset shift) => ViewerPull(
    kind: ViewerPullKind.pinch,
    scale: scale.clamp(minPinchScale, 1),
    offset: shift,
  );

  /// How far out the photo is, 0..1 (the ground thins with it).
  double progress(Size viewport) => switch (kind) {
    ViewerPullKind.none => 0,
    ViewerPullKind.drag =>
      (offset.dy / math.max(1, viewport.height * 0.25)).clamp(0.0, 1.0),
    ViewerPullKind.pinch => ((1 - scale) / 0.38).clamp(0.0, 1.0),
  };

  /// Opacity of the ground behind the photo.
  double ground(Size viewport) => 1 - (1 - groundAtPull) * progress(viewport);

  /// Whether letting go now goes to the grid ([velocity] in dp/s;
  /// [scaleVelocity] is the pinch's change of scale per second, negative
  /// while the fingers close).
  bool commits(Offset velocity, {double scaleVelocity = 0}) => switch (kind) {
    ViewerPullKind.none => false,
    ViewerPullKind.drag =>
      offset.dy >= dragCommit || velocity.dy >= flingCommit,
    ViewerPullKind.pinch =>
      scaleVelocity >= pinchFling
          ? false
          : scaleVelocity <= -pinchFling && scale < pinchFlingMinPull
          ? true
          : scale < pinchCommit,
  };

  /// Where [fitted] (a rect in the viewport) is drawn under this pull.
  Rect apply(Rect fitted, Size viewport) {
    final Offset c = viewport.center(Offset.zero);
    Offset map(Offset x) => c + offset + (x - c) * scale;
    return Rect.fromPoints(map(fitted.topLeft), map(fitted.bottomRight));
  }

  Matrix4 matrix(Size viewport) {
    final Offset c = viewport.center(Offset.zero);
    return Matrix4.identity()
      ..translateByDouble(c.dx + offset.dx, c.dy + offset.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }

  static ViewerPull lerp(ViewerPull a, ViewerPull b, double t) => ViewerPull(
    kind: t >= 1 ? b.kind : (a.active ? a.kind : b.kind),
    scale: a.scale + (b.scale - a.scale) * t,
    offset: Offset.lerp(a.offset, b.offset, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is ViewerPull &&
      other.kind == kind &&
      other.scale == scale &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(kind, scale, offset);
}
