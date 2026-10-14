// The swipe list's scroll handling (moved out of reels_screen.dart with
// the early settle, owner bug 2026-10-03 "instant play"): target, current
// and settled pages, the early settle at the lift ([ReelsSnapPhysics]),
// and the bars' follow rule.
part of 'reels_screen.dart';

extension _ReelsScroll on _ReelsViewState {
  /// The pager's physics: [ReelsSnapPhysics] reports where a released
  /// swipe lands, so the settle runs at the lift.
  ScrollPhysics get _snapPhysics => ReelsSnapPhysics(onLanding: _land);

  /// A released swipe heads for [to] (pages): settle there now instead of
  /// when the snap ends ~0.85 s later. The reel there plays at once (its
  /// paused first picture is already on screen); the old one pauses as it
  /// slides out. A snap back to the settled page changes nothing.
  void _land(double to) {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (rt == null || sc == null || rt.state.isEmpty) return;
    final int last = rt.state.sceneIds.length - 1;
    final int page = to.round().clamp(0, last < 0 ? 0 : last);
    if (page == sc.settledPage) return;
    _landing.page = page;
    _landing.startSettled ??= sc.settledPage;
    _later(() {
      if (_landing.page != page) return;
      _dispatch(ReelsTargetPageChanged(page));
      _dispatch(ReelsCurrentPageChanged(page));
      _dispatch(ReelsSettledPageChanged(page));
    });
  }

  bool _onScroll(ScrollNotification n) {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (n.depth != 0 || rt == null || sc == null || rt.state.isEmpty) {
      return false;
    }
    final ScrollMetrics m = n.metrics;
    if (m is! PageMetrics) return false;
    final double p = m.page ?? sc.settledPage.toDouble();
    final int last = rt.state.sceneIds.length - 1;
    int clampPage(int v) => v.clamp(0, last < 0 ? 0 : last);
    if (n is ScrollStartNotification) {
      _landing.startSettled = sc.settledPage;
    }
    // The bars compare with the page settled when the scroll began (the
    // early settle moves it before the scroll ends).
    _pageBars(n, p, _landing.startSettled ?? sc.settledPage, last);
    if (n is ScrollStartNotification) _seekFeedback.clear();
    if (n is ScrollEndNotification) {
      _landing.clear();
      final int settled = clampPage(p.round());
      _later(() {
        _dispatch(ReelsTargetPageChanged(settled));
        _dispatch(ReelsCurrentPageChanged(settled));
        _dispatch(ReelsSettledPageChanged(settled));
      });
    } else if (n is ScrollUpdateNotification) {
      // A finger took over a landing snap: the pages follow it again.
      // Known and harmless (instant-play review r1): a touch with no drag
      // right after the lift (the page still ~0.3 short) flips the settle
      // 0 -> 1 -> 0, so the next reel plays for one frame and pauses and
      // the current one pauses and resumes; a finger takes over, as asked.
      if (n.dragDetails != null) _landing.page = null;
      // The snap heads for the page already settled at the lift: target
      // and current stay there (no flip back while it slides in).
      if (_landing.page != null) return false;
      const double eps = 0.01;
      final int settled = sc.settledPage;
      final int target = clampPage(
        p > settled + eps
            ? p.ceil()
            : p < settled - eps
            ? p.floor()
            : settled,
      );
      final int current = clampPage(p.round());
      _later(() {
        final ReelsScreen? now = _rt?.state.screen;
        if (now == null) return;
        if (now.targetPage != target) {
          _dispatch(ReelsTargetPageChanged(target));
        }
        if (now.currentPage != current) {
          _dispatch(ReelsCurrentPageChanged(current));
        }
      });
    }
    return false;
  }

  /// O-F19 (D33, D36.1): the bars follow the finger like a list's, but a
  /// quick flick changes the reel on the pager's own fling physics after
  /// only a few pixels of drag, too few for the bars' follow-and-release
  /// rule (one drag sample, so no speed; less than half the bar's
  /// height moved) — the reel changed while the bars stayed put. So the
  /// page decides: once the finger lifts and the pager heads to the
  /// previous reel the bars come back; heading to the next reel (not the
  /// last, which shows them) they hide. A reel that snaps back to where
  /// it was leaves them to the follow rule. Pages changed without a
  /// finger (keys, the tablet buttons) bring them back when going back.
  void _pageBars(ScrollNotification n, double p, int settled, int last) {
    final ShellBars? bars = context.getInheritedWidgetOfExactType<ShellBars>();
    if (bars == null || !bars.active) return;
    if (n is ScrollStartNotification) {
      _dragging = n.dragDetails != null;
      return;
    }
    if (n is ScrollUpdateNotification) {
      if (n.dragDetails != null) {
        _dragging = true;
        return;
      }
      if (!_dragging) return;
      // The first frame after the finger lifted: where is it heading?
      _dragging = false;
      final double d = n.scrollDelta ?? 0;
      const double eps = 0.01;
      if (p < settled - eps && d < 0) {
        bars.controller.show();
      } else if (p > settled + eps && d > 0 && settled + 1 < last) {
        bars.controller.hide();
      }
      return;
    }
    if (n is ScrollEndNotification) {
      _dragging = false;
      if (p.round() < settled) bars.controller.show();
    }
  }
}
