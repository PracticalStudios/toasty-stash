/// Sizes and placement of the floating mini player window (D62, YouTube's
/// current mini player; sizes per D69): a video window in one of the four
/// corners with the video's exact aspect ratio (D98.6), its size a
/// fraction of the app window's width that the user picks with a pinch,
/// on phones and tablets alike. The share is the width of the 16:9
/// window it would be for a landscape video; a taller video keeps that
/// window's area, its height capped at [MiniPlayerTokens.tallCap] times
/// the 16:9 height.
///
/// Pure geometry: no widgets, so the dock, the dock motion's target and
/// the list insets all place the window the same way.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';

/// A corner of the app window (physical: left / right do not flip in
/// right-to-left; the default is resolved from the direction instead).
enum MiniPlayerCorner {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight;

  bool get left => this == topLeft || this == bottomLeft;
  bool get bottom => this == bottomLeft || this == bottomRight;

  static MiniPlayerCorner of({required bool left, required bool bottom}) =>
      bottom ? (left ? bottomLeft : bottomRight) : (left ? topLeft : topRight);
}

/// The window's width limits in one orientation, each a share of the app
/// window's WIDTH (D69; no dp cap on the maximum).
class MiniPlayerSize {
  const MiniPlayerSize(this.min, this.defaultShare, this.max);

  /// Portrait (the app window is not wider than it is tall).
  static const MiniPlayerSize portrait = MiniPlayerSize(0.40, 0.60, 0.80);

  /// Landscape (the app window is wider than it is tall).
  static const MiniPlayerSize landscape = MiniPlayerSize(0.25, 0.35, 0.50);

  final double min;
  final double defaultShare;
  final double max;

  static MiniPlayerSize of(Size size) =>
      size.width > size.height ? landscape : portrait;

  /// [share] pulled into [min]..[max].
  double clamp(double share) => share.clamp(min, max).toDouble();
}

/// Sizes and motion of the mini player.
abstract final class MiniPlayerTokens {
  /// Gap between the window and the edges it snaps to (safe area, bottom
  /// bar, keyboard).
  static const double margin = StashTokens.space3;

  /// A tall video's window is never taller than this many times the 16:9
  /// window's height at the same share (D98.6).
  static const double tallCap = 1.6;

  /// The window changes shape (the scene's file metadata, or the first
  /// frame's reported size, gave the video's real one) in this time, on
  /// [StashTokens.easeSheet]; at once under reduced motion. A window that
  /// appears with the video's own shape never changes (D119.3).
  static const Duration reshape = StashTokens.durState;

  /// Thin progress line along the window's bottom edge (always shown).
  static const double progressHeight = 2;

  /// The overlay controls hide by themselves after this long.
  static const Duration overlayDwell = Duration(seconds: 3);

  /// Overlay fade in / out.
  static const Duration overlayFade = Duration(milliseconds: 150);

  /// Two taps within this time expand (the first one already toggled the
  /// overlay; its buttons wake up once this has passed).
  static const Duration doubleTap = Duration(milliseconds: 300);

  /// Released, the window flies on for this long of its speed before the
  /// nearest corner is picked (a flick carries it across).
  static const double flingProjection = 0.12;

  /// A sideways fling faster than this, outward on the side the window is
  /// on, throws it away (closes).
  static const double dismissVelocity = 1200;

  /// A window dragged more than this share of its size past a side or the
  /// bottom edge closes on release.
  static const double dismissOutside = 0.5;

  /// A pull down on the full player's video docks past this share of its
  /// way to the window or past [dockDistance], or with a fling; less
  /// springs back (D57.1: YouTube's feel).
  static const double dockThreshold = 0.2;
  static const double dockDistance = 120;

  /// Fling speed (logical px / s) that docks the full player.
  static const double flingVelocity = 700;

  /// Spring of the window's corner snap (critically damped, no overshoot:
  /// the window lands exactly in its corner). The dock and the expand run
  /// on [release] instead (D158).
  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 41, // 2 * sqrt(420) ≈ 41: critical
  );

  /// D91 6a: the X / swipe-away close fades and shrinks the window toward
  /// its corner in this time, to this share of its size.
  static const Duration closeTime = Duration(milliseconds: 200);
  static const double closeScale = 0.4;

  /// Chevron / back: the player shrinks into the window in this time.
  static const Duration dock = release;

  /// D158 Q1 B (mockups/decisions/mini-player-drag.html): a release (or
  /// the chevron / Back) lands the video on the window in this time, on an
  /// ease-out cubic; the expand grows it back out in the same time.
  static const Duration release = Duration(milliseconds: 350);

  /// D158: the video's top goes this far past the window, then settles
  /// back (the landing snap; inside [margin], so above the bottom bar).
  static const double landingSnap = 6;

  /// D158: the landing snap starts at this share of [release]: before it
  /// the video's top runs on the same ease as its left edge and size (one
  /// straight diagonal, as on the approved page).
  static const double snapStart = 0.6;

  /// D158: the snap is [landingSnap] past the window at this share of
  /// [release] (the approved page's dip peaks at about 84 %), then eases
  /// back onto it by the end.
  static const double snapPeak = 0.84;

  /// D158: from the start of a pull the page around the video slides down
  /// [pageSlide] and fades out in this time (linear), never scaled.
  static const Duration pageFade = Duration(milliseconds: 140);
  static const double pageSlide = 64;
}

/// Where the mini player window sits in an app window of [size].
class MiniPlayerGeometry {
  MiniPlayerGeometry._(
    this.bounds,
    this.box,
    this.corner,
    this.share,
    this.sizes,
    this.app,
    this.aspect,
  );

  /// [padding]: the system insets; [bottom]: the top of the bottom bar
  /// above the window's bottom edge; [keyboard]: the keyboard's height.
  /// [corner] null: the bottom end corner. [share]: width as a fraction of
  /// the app width (D69); null: the orientation's default. [aspect]: the
  /// video's width / height (D98.6; 16:9 while unknown).
  factory MiniPlayerGeometry.of({
    required Size size,
    required EdgeInsets padding,
    required double bottom,
    double keyboard = 0,
    MiniPlayerCorner? corner,
    double? share,
    double aspect = StashTokens.aspectLandscape,
    required TextDirection direction,
  }) {
    const double m = MiniPlayerTokens.margin;
    final double floor = bottom > keyboard ? bottom : keyboard;
    final Rect bounds = Rect.fromLTRB(
      padding.left + m,
      padding.top + m,
      size.width - padding.right - m,
      size.height - (floor > padding.bottom ? floor : padding.bottom) - m,
    );
    final MiniPlayerCorner c =
        corner ??
        MiniPlayerCorner.of(left: direction == TextDirection.rtl, bottom: true);
    final MiniPlayerSize sizes = MiniPlayerSize.of(size);
    final double f = sizes.clamp(share ?? sizes.defaultShare);
    final double a = aspect.isFinite && aspect > 0
        ? aspect
        : StashTokens.aspectLandscape;
    return MiniPlayerGeometry._(
      bounds,
      _place(bounds, size, c, f, a),
      c,
      f,
      sizes,
      size,
      a,
    );
  }

  /// The window's size for a width [share] of [app] and a video of
  /// [aspect] (D98.6). Landscape (16:9 or wider): the width of the 16:9
  /// window, so no wider than today; taller: the same area as that 16:9
  /// window, the height at most [MiniPlayerTokens.tallCap] times its own.
  /// Then scaled down (same shape) to fit [bounds] (a short landscape
  /// phone, the keyboard). Pure; O(1).
  static Size sizeFor(Rect bounds, Size app, double share, double aspect) {
    const double wide = StashTokens.aspectLandscape;
    final double a = aspect.isFinite && aspect > 0 ? aspect : wide;
    final double w16 = app.width * share;
    final double h16 = w16 / wide;
    double w;
    double h;
    if (a >= wide) {
      w = w16;
      h = w16 / a;
    } else {
      h = math.min(math.sqrt(w16 * h16 / a), h16 * MiniPlayerTokens.tallCap);
      w = h * a;
    }
    final double maxW = bounds.width < 0 ? 0 : bounds.width;
    final double maxH = bounds.height < 0 ? 0 : bounds.height;
    final double k = math.min(
      1,
      math.min(w > 0 ? maxW / w : 1, h > 0 ? maxH / h : 1),
    );
    return Size(w * k, h * k);
  }

  static Rect _place(
    Rect bounds,
    Size app,
    MiniPlayerCorner c,
    double share,
    double aspect,
  ) {
    final Size s = sizeFor(bounds, app, share, aspect);
    return Rect.fromLTWH(
      c.left ? bounds.left : bounds.right - s.width,
      c.bottom ? bounds.bottom - s.height : bounds.top,
      s.width,
      s.height,
    );
  }

  /// The area the window snaps inside.
  final Rect bounds;

  /// The window (all video, the video's aspect ratio).
  final Rect box;

  /// The video's width / height the window has (16:9 while unknown).
  final double aspect;

  final MiniPlayerCorner corner;

  /// Width as a fraction of the app window's width (in [sizes]).
  final double share;

  /// The width limits of this orientation (D69).
  final MiniPlayerSize sizes;

  /// The video fills the window (kept for the dock motion's target).
  Rect get video => box;

  /// The same window in another corner / size.
  MiniPlayerGeometry at(MiniPlayerCorner c, [double? share]) {
    final double f = sizes.clamp(share ?? this.share);
    return MiniPlayerGeometry._(
      bounds,
      _place(bounds, app, c, f, aspect),
      c,
      f,
      sizes,
      app,
      aspect,
    );
  }

  /// The app window.
  final Size app;

  /// The corner whose quarter of [bounds] holds [point].
  MiniPlayerCorner nearest(Offset point) => MiniPlayerCorner.of(
    left: point.dx < bounds.center.dx,
    bottom: point.dy >= bounds.center.dy,
  );

  /// Room the window takes over the bottom of the pages under it: only in
  /// a bottom corner (the pages span the app's width, so there it always
  /// covers their end); a top corner covers no list end.
  double get inset => corner.bottom ? box.height + MiniPlayerTokens.margin : 0;
}
