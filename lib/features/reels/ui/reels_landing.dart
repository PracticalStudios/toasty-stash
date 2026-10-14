/// Where a released Reels swipe lands, known the moment the finger lifts
/// (owner bug 2026-10-03: the next reel started ~1 s after the swipe).
///
/// The pager's snap is media3-independent Flutter physics: an overdamped
/// spring (mass 0.5, stiffness 100, ratio 1.1, `ScrollPhysics.spring`)
/// whose slow mode decays by e every 110 ms. From a release 300–700 px
/// short of the page it is within 2 px after ~0.6 s, but the scroll only
/// ENDS once it is within 1/devicePixelRatio px and slower than
/// 20/devicePixelRatio px/s: ~0.85 s after the lift on a phone. The
/// settle (pause the old reel, play the new one) waited for that end, so
/// a prepared, paused reel whose first picture was already on screen sat
/// still for ~0.25 s after the motion looked finished, ~0.85 s after the
/// lift.
///
/// [ReelsSnapPhysics] is [PageScrollPhysics] unchanged (same target page,
/// same spring, same feel) that also reports the page the snap heads for
/// as soon as it starts, so the screen settles there at the lift — like
/// Android's ViewPager2 `onPageSelected`. Cost: O(1) per released drag.
library;

import 'package:flutter/widgets.dart';

/// [PageScrollPhysics] that reports where each snap lands ([onLanding],
/// in pages) when the snap starts. Use with `PageView(pageSnapping:
/// false)` so it is the pager's only snapping physics.
class ReelsSnapPhysics extends PageScrollPhysics {
  const ReelsSnapPhysics({required this.onLanding, super.parent});

  /// The page (fractional only for an off-grid end) a snap now heads for.
  /// Called from the gesture's pointer-up (or a layout's re-snap): the
  /// callee must not build or dispatch during layout.
  final void Function(double page) onLanding;

  @override
  ReelsSnapPhysics applyTo(ScrollPhysics? ancestor) =>
      ReelsSnapPhysics(onLanding: onLanding, parent: buildParent(ancestor));

  /// Far enough in the future that any spring is done: a done
  /// [ScrollSpringSimulation] answers its exact end position.
  static const double _done = 1e6;

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final Simulation? sim = super.createBallisticSimulation(position, velocity);
    if (sim is ScrollSpringSimulation && position is PageMetrics) {
      final double extent =
          position.viewportDimension * position.viewportFraction;
      if (extent > 0) onLanding(sim.x(_done) / extent);
    }
    return sim;
  }
}

/// The early settle of one swipe (see library): the page it lands on,
/// set at the lift, cleared when the swipe ends or a finger takes over.
class ReelsLanding {
  /// Page the running snap settles on (already dispatched as settled).
  int? page;

  /// Settled page when the scroll started: what the bars' "where is it
  /// heading" rule compares with (the settle moved before the scroll
  /// ended).
  int? startSettled;

  void clear() {
    page = null;
    startSettled = null;
  }
}
