/// Masonry for the Images list in Browse (D114, browse-cards Q2 B): every
/// photo keeps its own shape, columns of equal width, each photo placed in
/// the shorter column. The plan and the shape memory are in
/// `state/masonry_memory.dart`; this file lays the plan out.
///
/// The plan is handed to a plain [SliverGridDelegate]
/// ([MasonryGridDelegate]): nothing measures a tile and nothing calls back
/// after layout (Feed B12/B13). When a new plan moves the tiles on screen
/// (an earlier page landed after a jump), [MasonrySliverGrid] takes the
/// move back from the scroll offset in the same layout, so the photo at
/// the top stays where it is (browse review r1 P2-1).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../state/masonry_memory.dart';

export '../state/masonry_memory.dart';

/// The grid layout a [MasonryPlan] gives the sliver.
class _MasonryLayout extends SliverGridLayout {
  const _MasonryLayout(this.plan, {required this.reverseCrossAxis});

  final MasonryPlan plan;

  final bool reverseCrossAxis;

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) {
    if (plan.count == 0) return 0;
    // A tile whose top is more than the tallest tile above the offset
    // ended before it.
    return plan
        .firstReaching(scrollOffset - plan.maxHeight)
        .clamp(0, plan.count - 1);
  }

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) {
    if (plan.count == 0) return 0;
    return (plan.lowerBound(scrollOffset) - 1).clamp(0, plan.count - 1);
  }

  @override
  SliverGridGeometry getGeometryForChildIndex(int index) {
    final double left = plan.leftOf(index);
    final double full =
        plan.columns * plan.columnWidth + (plan.columns - 1) * plan.gap;
    return SliverGridGeometry(
      scrollOffset: plan.tops[index],
      crossAxisOffset: reverseCrossAxis ? full - left - plan.columnWidth : left,
      mainAxisExtent: plan.heights[index],
      crossAxisExtent: plan.columnWidth,
    );
  }

  @override
  double computeMaxScrollOffset(int childCount) => plan.totalHeight;
}

/// Sliver-grid delegate over a finished [MasonryPlan].
class MasonryGridDelegate extends SliverGridDelegate {
  const MasonryGridDelegate(this.plan);

  final MasonryPlan plan;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) => _MasonryLayout(
    plan,
    reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
  );

  @override
  bool shouldRelayout(MasonryGridDelegate oldDelegate) =>
      !identical(oldDelegate.plan, plan);
}

/// A [SliverGrid] over a [MasonryGridDelegate] that keeps the photo at
/// the top of the screen in place when the plan changes.
class MasonrySliverGrid extends SliverGrid {
  const MasonrySliverGrid({
    super.key,
    required super.delegate,
    required MasonryGridDelegate super.gridDelegate,
  });

  @override
  RenderMasonrySliverGrid createRenderObject(BuildContext context) =>
      RenderMasonrySliverGrid(
        childManager: context as SliverMultiBoxAdaptorElement,
        gridDelegate: gridDelegate,
      );
}

/// The render object of [MasonrySliverGrid]. After each layout it notes a
/// tile on screen (the first one at or below the top edge whose photo size
/// is known, else the first one) and its planned top. A new plan that
/// moves that tile asks the viewport to scroll by the same amount before
/// anything is painted ([SliverGeometry.scrollOffsetCorrection]).
class RenderMasonrySliverGrid extends RenderSliverGrid {
  RenderMasonrySliverGrid({
    required super.childManager,
    required super.gridDelegate,
  });

  int? _anchor;
  double _anchorTop = 0;
  double _pending = 0;

  @override
  set gridDelegate(SliverGridDelegate value) {
    final SliverGridDelegate old = gridDelegate;
    super.gridDelegate = value;
    final int? a = _anchor;
    if (a == null ||
        old is! MasonryGridDelegate ||
        value is! MasonryGridDelegate ||
        identical(old.plan, value.plan)) {
      return;
    }
    final MasonryPlan plan = value.plan;
    if (a >= plan.count) {
      _anchor = null;
      return;
    }
    _pending += plan.tops[a] - _anchorTop;
    _anchorTop = plan.tops[a];
  }

  @override
  void performLayout() {
    final double move = _pending;
    _pending = 0;
    if (move.abs() > 0.01 && constraints.scrollOffset > 0) {
      geometry = SliverGeometry(scrollOffsetCorrection: move);
      return;
    }
    super.performLayout();
    _noteAnchor();
  }

  void _noteAnchor() {
    _anchor = null;
    final SliverGridDelegate d = gridDelegate;
    final SliverConstraints c = constraints;
    if (d is! MasonryGridDelegate || c.scrollOffset <= 0) return;
    final MasonryPlan plan = d.plan;
    final double top = c.scrollOffset;
    final double bottom = top + c.remainingPaintExtent;
    int? pick;
    double best = double.infinity;
    bool bestSeen = false;
    // The highest tile starting at or below the top edge, preferring one
    // whose photo size is known (it never changes shape).
    final int end = plan.lowerBound(bottom);
    for (int i = plan.firstReaching(top); i < end; i++) {
      final double t = plan.tops[i];
      if (t < top || t >= bottom) continue;
      final bool seen = plan.isSeen(i);
      if ((seen && !bestSeen) || (seen == bestSeen && t < best)) {
        pick = i;
        best = t;
        bestSeen = seen;
      }
    }
    if (pick == null) return;
    _anchor = pick;
    _anchorTop = best;
  }
}
