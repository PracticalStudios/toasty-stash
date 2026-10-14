import 'package:flutter/material.dart';

/// Scroll physics that recommend deferring image loads while the list
/// moves faster than [viewportsPerSecond] viewports per second.
///
/// Flutter's `Image` (through `ScrollAwareImageProvider`) then holds back
/// images that are not in the cache until the scroll slows down, so a fling
/// past hundreds of cards starts no downloads for cells nobody can see.
/// Flutter's own default is one physical screen length per second, which a
/// fling only crosses at its very start; a screen a second is about the
/// speed at which a thumbnail can still be read.
///
/// A [DeferLoadSpeed] above the list raises the threshold while the
/// connection is fast (thumbnail-speed fix 4: on a LAN pictures keep
/// loading through a normal scroll); [viewportsPerSecond] stays the floor.
class DeferLoadScrollPhysics extends ScrollPhysics {
  const DeferLoadScrollPhysics({super.parent, this.viewportsPerSecond = 1});

  final double viewportsPerSecond;

  @override
  DeferLoadScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      DeferLoadScrollPhysics(
        parent: buildParent(ancestor),
        viewportsPerSecond: viewportsPerSecond,
      );

  @override
  bool recommendDeferredLoading(
    double velocity,
    ScrollMetrics metrics,
    BuildContext context,
  ) {
    // Images can ask before the scroll view's first layout (a page that swaps
    // its skeleton for a new list in one frame); there is no viewport yet, and
    // reading it throws, which Image shows as a failed picture (performer bug).
    if (!metrics.hasViewportDimension) return false;
    final double fast = DeferLoadSpeed.screensPerSecondOf(context);
    final double limit = fast > viewportsPerSecond ? fast : viewportsPerSecond;
    return velocity.abs() > metrics.viewportDimension * limit;
  }
}

/// Supplies the scroll speed (screens per second) up to which lists keep
/// loading pictures, read on every deferral check (the app ties it to the
/// session's measured picture throughput). Without one: 1.
class DeferLoadSpeed extends InheritedWidget {
  const DeferLoadSpeed({
    super.key,
    required this.screensPerSecond,
    required super.child,
  });

  /// Current threshold; asked each time an image decides (O(1) expected).
  final double Function() screensPerSecond;

  /// The nearest scope's current value, or 1. Does not make [context]
  /// depend on the scope (the value is read fresh each time anyway).
  static double screensPerSecondOf(BuildContext context) {
    final DeferLoadSpeed? scope = context
        .getInheritedWidgetOfExactType<DeferLoadSpeed>();
    return scope?.screensPerSecond() ?? 1;
  }

  @override
  bool updateShouldNotify(DeferLoadSpeed oldWidget) => false;
}

/// The app's scroll behavior: the platform's own, with
/// [DeferLoadScrollPhysics] on top.
class StashScrollBehavior extends MaterialScrollBehavior {
  const StashScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      DeferLoadScrollPhysics(parent: super.getScrollPhysics(context));
}
