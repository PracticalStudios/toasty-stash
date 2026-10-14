/// Auto-hiding bars of Home, Feed and Reels (D33, D36.1), built once in
/// the shell: the bottom bar (and Home's chip bar, the Feed header, and
/// Reels' title, performer and progress line) follow the finger like
/// X/Twitter's.
///
/// Values (owner-approved, `mockups/nav-autohide/index.html`):
/// * the content must move [AutoHideBarsSpec.threshold] px in one
///   direction before the bars start to follow; after that they move 1:1
///   with it across the bottom bar's own height;
/// * on release a fling of at least [AutoHideBarsSpec.flingVelocity]
///   px/s decides by direction (forward hides, back shows); slower, the
///   bars go to the nearest end (half or more hidden → hide);
/// * the settle takes [AutoHideBarsSpec.settle] on
///   [AutoHideBarsSpec.curve], shortened with the distance left, down to
///   [AutoHideBarsSpec.minSettleFraction] of it;
/// * fully hidden bars are at [AutoHideBarsSpec.hiddenOpacity] opacity;
/// * no reveal on pause; momentum after the finger lifts never moves the
///   bars; reaching the top or the end of the list brings them back, and
///   so does a tap on the status-bar strip;
/// * reduced motion: past the threshold the bars jump to the end.
///
/// The shell owns one [ShellBarsController]; a screen opts in by
/// wrapping itself in [AutoHideBarsRegion] (the Home, Feed and Reels
/// roots),
/// which claims the controller while the screen is on top. Every other
/// screen keeps the always-visible bar (D29).
///
/// Cost: one AnimationController; per scroll update O(1) work and at
/// most a handful of velocity samples (the last 100 ms).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The approved values (D36.1).
abstract final class AutoHideBarsSpec {
  /// Scroll in one direction ignored before the bars follow (px).
  static const double threshold = 10;

  /// Full settle time.
  static const Duration settle = Duration(milliseconds: 200);

  /// X-like decelerate curve.
  static const Curve curve = Cubic(0, 0, 0.2, 1);

  /// Shortest settle, as a fraction of [settle].
  static const double minSettleFraction = 0.45;

  /// Release speed that decides by direction (px/s).
  static const double flingVelocity = 300;

  /// Hidden fraction from which a slow release hides.
  static const double hideAt = 0.5;

  /// Opacity of fully hidden bars.
  static const double hiddenOpacity = 0.6;

  /// Velocity is measured over this window.
  static const Duration velocityWindow = Duration(milliseconds: 100);

  /// A sample older than this at release means the finger had stopped.
  static const Duration staleSample = Duration(milliseconds: 120);

  /// Quiet time that ends a mouse-wheel gesture.
  static const Duration wheelQuiet = Duration(milliseconds: 160);

  /// Height of the status-bar tap strip when the system reports none.
  static const double minStatusStrip = 24;

  /// Settle time from [from] to [to] (hidden fractions).
  static Duration settleDuration(double from, double to) {
    final double f = math.max(minSettleFraction, (to - from).abs());
    return Duration(microseconds: (settle.inMicroseconds * f).round());
  }

  /// Opacity at hidden fraction [p].
  static double opacityAt(double p) =>
      1 - (1 - hiddenOpacity) * p.clamp(0.0, 1.0);
}

/// The gesture rules, free of widgets (unit-tested). Hidden fraction:
/// 0 = shown, 1 = hidden.
class AutoHideBarsModel {
  bool _following = false;
  double _acc = 0;
  int _accDir = 0;
  double _pos = 0;
  final List<(Duration, double)> _samples = <(Duration, double)>[];

  /// A finger (or wheel burst) is driving the bars.
  bool get following => _following;

  /// A gesture starts (finger down, first wheel tick).
  void begin() {
    _following = true;
    _acc = 0;
    _accDir = 0;
    _samples.clear();
  }

  /// The gesture was taken away (screen left).
  void cancel() {
    _following = false;
    _samples.clear();
  }

  /// The content moved forward by [delta] px (negative = back) at [time].
  /// Returns the new hidden fraction, or null when the bars stay.
  double? follow(
    double delta,
    Duration time, {
    required double current,
    required double travel,
    bool reduced = false,
  }) {
    if (!_following || delta == 0 || travel <= 0) return null;
    _pos += delta;
    _samples.add((time, _pos));
    while (_samples.length > 2 &&
        time - _samples.first.$1 > AutoHideBarsSpec.velocityWindow) {
      _samples.removeAt(0);
    }
    final int dir = delta > 0 ? 1 : -1;
    if (dir != _accDir) {
      _accDir = dir;
      _acc = 0;
    }
    _acc += delta.abs();
    if (_acc < AutoHideBarsSpec.threshold) return null;
    if (reduced) return dir > 0 ? 1 : 0;
    // Only the part past the threshold moves the bars.
    final double moved = math.min(
      delta.abs(),
      _acc - AutoHideBarsSpec.threshold,
    );
    return (current + dir * moved / travel).clamp(0.0, 1.0);
  }

  /// Content speed at [now] in px/s (+ = forward); 0 when the finger had
  /// stopped.
  double velocity(Duration now) {
    if (_samples.length < 2) return 0;
    final (Duration, double) a = _samples.first;
    final (Duration, double) b = _samples.last;
    final int dt = (b.$1 - a.$1).inMicroseconds;
    if (dt <= 0 || now - b.$1 > AutoHideBarsSpec.staleSample) return 0;
    return (b.$2 - a.$2) / dt * Duration.microsecondsPerSecond;
  }

  /// The gesture ended at [now] with the bars at [current]: the end they
  /// settle to, or null when no gesture was running.
  double? release(Duration now, double current) {
    if (!_following) return null;
    _following = false;
    if (current <= 0.001) return 0;
    if (current >= 0.999) return 1;
    final double v = velocity(now);
    if (v.abs() >= AutoHideBarsSpec.flingVelocity) return v > 0 ? 1 : 0;
    return current >= AutoHideBarsSpec.hideAt ? 1 : 0;
  }

  /// At the top or the end of the list (bars come back).
  static bool atEdge(ScrollMetrics m) =>
      m.pixels <= m.minScrollExtent || m.pixels >= m.maxScrollExtent - 2;
}

/// The shell's bars state: the hidden fraction (an animation) and which
/// screen, if any, drives it. Notifies when [active] changes.
class ShellBarsController extends ChangeNotifier {
  ShellBarsController({required TickerProvider vsync})
    : _anim = AnimationController(vsync: vsync) {
    _anim.addListener(_syncDown);
  }

  final AnimationController _anim;
  final AutoHideBarsModel _model = AutoHideBarsModel();
  Object? _owner;
  int _pointers = 0;
  Duration _lastEvent = Duration.zero;
  Timer? _wheel;

  /// Distance the bottom bar travels (its height with the inset).
  double travel = 56;

  /// Reduced motion: no follow, no settle animation.
  bool reduced = false;

  /// Hidden fraction, 0 = shown, 1 = hidden.
  Animation<double> get hidden => _anim;

  /// A screen drives the bars (Home, Feed or Reels on top).
  bool get active => _owner != null;

  /// [owner] is on top and drives the bars; they start shown.
  void attach(Object owner) {
    if (identical(_owner, owner)) return;
    _owner = owner;
    _reset();
    _anim.value = 0;
    notifyListeners();
  }

  /// [owner] left; the bars come back.
  void detach(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _reset();
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // Left while the tree is locked (a whole stack taken out at once,
      // as a server switch does): the bars come back after this frame.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (_disposed || _owner != null) return;
        show();
        notifyListeners();
      });
      return;
    }
    show();
    notifyListeners();
  }

  bool _disposed = false;

  void _reset() {
    _atEdge = false;
    _pointers = 0;
    _wheel?.cancel();
    _model.cancel();
  }

  /// A finger touched the screen.
  void pointerDown(Duration time) {
    _lastEvent = time;
    if (!active) return;
    _pointers++;
    if (_pointers == 1) {
      // A new gesture takes over from any settle animation.
      _anim.stop();
      _model.begin();
    }
  }

  void pointerMoved(Duration time) => _lastEvent = time;

  /// A finger lifted (or was cancelled).
  void pointerUp(Duration time) {
    _lastEvent = time;
    if (_pointers == 0) return;
    _pointers--;
    if (_pointers == 0) _release(time);
  }

  /// A mouse-wheel tick: a burst of them is one gesture.
  void wheel(Duration time) {
    _lastEvent = time;
    if (!active || _pointers > 0) return;
    if (!_model.following) {
      _anim.stop();
      _model.begin();
    }
    _wheel?.cancel();
    _wheel = Timer(
      AutoHideBarsSpec.wheelQuiet,
      () => _release(_lastEvent + AutoHideBarsSpec.wheelQuiet),
    );
  }

  void _release(Duration now) {
    final double? target = _model.release(now, _anim.value);
    // A gesture that ended at the top or the end leaves the bar shown.
    if (target != null) _settle(_atEdge ? 0 : target);
  }

  /// The driving list was at its top or end on its last update.
  bool _atEdge = false;

  /// Where the running settle animation goes (null: none running).
  double? _goingTo;

  /// The driving screen's list scrolled.
  void scrolled(ScrollNotification n) {
    if (!active || n is! ScrollUpdateNotification) return;
    final ScrollMetrics m = n.metrics;
    _atEdge = AutoHideBarsModel.atEdge(m);
    if (_atEdge) {
      // Also when a fling reaches the end while the bar is still
      // settling hidden: the end brings it back.
      if (_anim.value > 0 && !(_anim.isAnimating && _goingTo == 0)) {
        _settle(0);
      }
      return;
    }
    final double? next = _model.follow(
      n.scrollDelta ?? 0,
      n.dragDetails?.sourceTimeStamp ?? _lastEvent,
      current: _anim.value,
      travel: travel,
      reduced: reduced,
    );
    if (next == null) return;
    if (_anim.isAnimating) _anim.stop();
    _anim.value = next;
  }

  /// Brings the bars back (status-bar tap, screen left); ends the
  /// gesture so its release cannot hide them again.
  void show() {
    _model.cancel();
    _settle(0);
  }

  /// Hides the bars once a gesture decided so on its own terms (Reels:
  /// the swipe is heading to the next reel). No-op while no screen
  /// drives the bars.
  void hide() {
    if (!active) return;
    _model.cancel();
    _settle(1);
  }

  void _settle(double target) {
    final double from = _anim.value;
    if (reduced || (target - from).abs() < 0.002) {
      _goingTo = null;
      _anim.value = target;
      _syncDown();
      return;
    }
    _goingTo = target;
    unawaited(
      _anim
          .animateTo(
            target,
            duration: AutoHideBarsSpec.settleDuration(from, target),
            curve: AutoHideBarsSpec.curve,
          )
          .orCancel
          .then((_) {}, onError: (Object _) {})
          .whenComplete(() {
            if (_goingTo == target) _goingTo = null;
          }),
    );
    _syncDown();
  }

  // ------------------------------------------------ back ladder (D47)

  final ValueNotifier<bool> _down = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _atTop = ValueNotifier<bool>(true);
  Object? _front;
  ScrollPosition? _frontList;
  bool _frontScrollsToTop = true;

  /// The bars are hidden or on their way down (not settling back up).
  ValueListenable<bool> get barsDown => _down;

  /// The list of the screen on top is at its start (true when that
  /// screen has no list).
  ValueListenable<bool> get listAtTop => _atTop;

  /// Back may bring the list of the screen on top to its start (false on
  /// Feed and Reels, where back only reveals the bar).
  bool get frontScrollsToTop => _frontScrollsToTop;

  void _syncDown() => _down.value =
      _anim.value > 0.002 && !(_goingTo == 0 && _anim.isAnimating);

  /// [owner] is the screen on top (its tab selected, nothing over it),
  /// with its last scrolled [list].
  void front(
    Object owner,
    ScrollPosition? list, {
    required bool scrollsToTop,
  }) {
    _front = owner;
    _frontList = list;
    _frontScrollsToTop = scrollsToTop;
    _atTop.value = _isAtTop(_liveList);
  }

  /// [owner] is no longer on top.
  void leaveFront(Object owner) {
    if (!identical(_front, owner)) return;
    _front = null;
    _frontList = null;
    _frontScrollsToTop = true;
    _atTop.value = true;
  }

  /// The list [list] of the screen [owner] moved or changed size.
  void frontScrolled(Object owner, ScrollPosition list) {
    if (!identical(_front, owner)) return;
    _frontList = list;
    _atTop.value = _isAtTop(list);
  }

  /// The front list while its widget is still in the tree.
  ScrollPosition? get _liveList {
    final ScrollPosition? p = _frontList;
    // Null once the list's widget is gone (never asks a disposed State
    // for its context).
    final BuildContext? c = p?.context.notificationContext;
    if (p == null || c == null || !c.mounted) return null;
    return p;
  }

  static bool _isAtTop(ScrollPosition? p) =>
      p == null ||
      !p.hasPixels ||
      !p.hasContentDimensions ||
      p.pixels <= p.minScrollExtent + 0.5;

  /// Brings the front list to its start over [duration] (zero: at once).
  /// From far down it first jumps to one screen from the start, so the
  /// ride is short and builds few items.
  void scrollFrontToTop({required Duration duration, required Curve curve}) {
    final ScrollPosition? p = _liveList;
    if (p == null || _isAtTop(p)) return;
    final double top = p.minScrollExtent;
    if (duration == Duration.zero) {
      p.jumpTo(top);
      return;
    }
    if (p.pixels - top > 3 * p.viewportDimension) {
      p.jumpTo(top + p.viewportDimension);
    }
    unawaited(p.animateTo(top, duration: duration, curve: curve));
  }

  @override
  void dispose() {
    _disposed = true;
    _wheel?.cancel();
    _anim.dispose();
    _down.dispose();
    _atTop.dispose();
    super.dispose();
  }
}

/// Gives the shell's bars to the destinations.
class ShellBars extends InheritedWidget {
  const ShellBars({
    super.key,
    required this.controller,
    required this.barExtent,
    required this.active,
    required super.child,
  });

  final ShellBarsController controller;

  /// Bottom bar height with the system inset.
  final double barExtent;

  /// Bars are auto-hiding now.
  final bool active;

  static ShellBars? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellBars>();

  @override
  bool updateShouldNotify(ShellBars old) =>
      !identical(old.controller, controller) ||
      old.barExtent != barExtent ||
      old.active != active;
}

/// Room taken above the bottom bar by what floats there (the mini player
/// window while it sits in a bottom corner, D62); pages that lay themselves
/// out around the bar keep it as bottom padding.
class ShellBottomOverlay extends InheritedWidget {
  const ShellBottomOverlay({
    super.key,
    required this.extent,
    required super.child,
  });

  final double extent;

  static double extentOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShellBottomOverlay>()
          ?.extent ??
      0;

  @override
  bool updateShouldNotify(ShellBottomOverlay old) => old.extent != extent;
}

/// Moves [child] with the bars: down (bottom bar and what rides on it) or
/// up (a top header) by [travel] × the hidden fraction; [fade] also fades
/// it to the hidden opacity. Plain [child] while the bars do not hide.
class ShellBarsSlide extends StatelessWidget {
  const ShellBarsSlide({
    super.key,
    required this.child,
    this.travel,
    this.up = false,
    this.fade = false,
  });

  final Widget child;

  /// Distance at fully hidden; null = the bottom bar's height.
  final double? travel;

  /// Moves up instead of down.
  final bool up;
  final bool fade;

  @override
  Widget build(BuildContext context) {
    final ShellBars? bars = ShellBars.maybeOf(context);
    final bool on = bars != null && bars.active;
    final double distance = on ? (travel ?? bars.barExtent) * (up ? -1 : 1) : 0;
    // The same widgets whether auto-hide is on or off (CAP-3): switching
    // it (a screen reader or a sheet comes and goes) must never rebuild
    // [child] from scratch, which reset the Home chip bar's scroll.
    return AnimatedBuilder(
      animation: on ? bars.controller.hidden : kAlwaysDismissedAnimation,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double p = on ? bars.controller.hidden.value : 0;
        return Transform.translate(
          offset: Offset(0, distance * p),
          child: Opacity(
            opacity: fade ? AutoHideBarsSpec.opacityAt(p) : 1,
            child: RepaintBoundary(child: child), // P3-16: a layer moves
          ),
        );
      },
    );
  }
}

/// Default: the screen's own vertical list (not nested or sideways ones).
bool _primaryVertical(ScrollNotification n) =>
    n.depth == 0 && n.metrics.axis == Axis.vertical;

/// Opts a destination root into auto-hiding bars while it is on top (its
/// tab selected, no page, sheet or dialog over it, no screen reader
/// navigating).
class AutoHideBarsRegion extends StatefulWidget {
  const AutoHideBarsRegion({
    super.key,
    required this.child,
    this.accepts = _primaryVertical,
    this.reserveBar = false,
    this.backScrollsToTop = true,
  });

  final Widget child;

  /// System back on this screen with the bars hidden also brings its list
  /// to the start (D47). Feed and Reels turn it off: there back only
  /// reveals the bar, and the card or reel in view stays.
  final bool backScrollsToTop;

  /// D39 screens (Browse, details, Settings, search): the page does not
  /// lay itself out around the bar, so the region does it. The page's
  /// bottom edge follows the bar: above it while it shows, and down into
  /// its place as it hides, so the content extends where the bar was, the
  /// end of a list is never covered once the bar is back, and a screen
  /// without scrolling keeps everything above the (visible) bar. Home,
  /// Feed and Reels pad for the bar themselves and leave this off.
  final bool reserveBar;

  /// Which scroll notifications drive the bars.
  final bool Function(ScrollNotification n) accepts;

  static const Key statusStripKey = ValueKey<String>('bars-status-strip');

  @override
  State<AutoHideBarsRegion> createState() => _AutoHideBarsRegionState();
}

class _AutoHideBarsRegionState extends State<AutoHideBarsRegion> {
  ShellBarsController? _ctl;
  ValueListenable<TickerModeData>? _ticker;
  bool _attached = false;
  bool _screenReader = false;
  bool _routeOnTop = true;

  /// On top for back (D47): like [_attached], but also with a screen
  /// reader (the bars then stay, the list still counts).
  bool _front = false;

  /// The screen's list, from its last accepted scroll notification.
  ScrollPosition? _list;
  Offset? _stripDown;
  Duration _stripDownAt = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ShellBarsController? ctl = ShellBars.maybeOf(context)?.controller;
    if (!identical(ctl, _ctl)) {
      if (_attached) _ctl?.detach(this);
      if (_front) _ctl?.leaveFront(this);
      _attached = false;
      _front = false;
      _ctl = ctl;
    }
    _screenReader = MediaQuery.accessibleNavigationOf(context);
    // A sheet or dialog over the screen: bars back, laid out as usual.
    _routeOnTop = ModalRoute.isCurrentOf(context) ?? true;
    final ValueListenable<TickerModeData> t = TickerMode.getValuesNotifier(
      context,
    );
    if (!identical(t, _ticker)) {
      _ticker?.removeListener(_syncLater);
      _ticker = t;
      t.addListener(_syncLater);
    }
    _syncLater();
  }

  @override
  void dispose() {
    _ticker?.removeListener(_syncLater);
    if (_attached) _ctl?.detach(this);
    if (_front) _ctl?.leaveFront(this);
    super.dispose();
  }

  void _syncLater() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _sync());
    } else {
      _sync();
    }
  }

  void _sync() {
    if (!mounted) return;
    final ShellBarsController? ctl = _ctl;
    final bool front =
        ctl != null && (_ticker?.value.enabled ?? false) && _routeOnTop;
    if (front != _front) {
      _front = front;
      if (front) {
        ctl.front(this, _list, scrollsToTop: widget.backScrollsToTop);
      } else {
        ctl?.leaveFront(this);
      }
    }
    final bool want = front && !_screenReader;
    if (want == _attached) return;
    _attached = want;
    if (want) {
      ctl.attach(this);
    } else {
      ctl?.detach(this);
    }
  }

  void _stripUp(PointerUpEvent e) {
    final Offset? down = _stripDown;
    _stripDown = null;
    if (down == null) return;
    final bool tap =
        (e.position - down).distance < AutoHideBarsSpec.threshold &&
        e.timeStamp - _stripDownAt < kLongPressTimeout;
    if (tap) _ctl?.show();
  }

  @override
  Widget build(BuildContext context) {
    final double strip = math.max(
      MediaQuery.viewPaddingOf(context).top,
      AutoHideBarsSpec.minStatusStrip,
    );
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (PointerDownEvent e) => _ctl?.pointerDown(e.timeStamp),
      onPointerMove: (PointerMoveEvent e) => _ctl?.pointerMoved(e.timeStamp),
      onPointerUp: (PointerUpEvent e) => _ctl?.pointerUp(e.timeStamp),
      onPointerCancel: (PointerCancelEvent e) => _ctl?.pointerUp(e.timeStamp),
      onPointerSignal: (PointerSignalEvent e) {
        if (e is PointerScrollEvent) _ctl?.wheel(e.timeStamp);
      },
      // A list that appears or changes size (rotation, restore, a chip
      // switch) tells back where it is without scrolling (D47).
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (ScrollMetricsNotification n) {
          final ScrollUpdateNotification u = n.asScrollUpdate();
          if (widget.accepts(u)) _track(u);
          return false;
        },
        child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification n) {
          if (!widget.accepts(n)) return false;
          _track(n);
          if (_attached) _ctl?.scrolled(n);
          return false;
        },
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (widget.reserveBar)
              _BarReserve(child: widget.child)
            else
              widget.child,
            // Status-bar tap brings the bars back. It only watches the
            // pointer, so whatever lies under it still gets the tap.
            Positioned(
              key: AutoHideBarsRegion.statusStripKey,
              top: 0,
              left: 0,
              right: 0,
              height: strip,
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (PointerDownEvent e) {
                  _stripDown = e.position;
                  _stripDownAt = e.timeStamp;
                },
                onPointerUp: _stripUp,
                onPointerCancel: (_) => _stripDown = null,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  /// Remembers the list [n] came from, for back (D47).
  void _track(ScrollNotification n) {
    final BuildContext? c = n.context;
    final ScrollPosition? p = c == null || !c.mounted
        ? null
        : Scrollable.maybeOf(c)?.position;
    if (p == null) return;
    _list = p;
    if (_front) _ctl?.frontScrolled(this, p);
  }
}

/// Keeps a page's bottom edge on the top of the shell's bottom bar as it
/// slides ([AutoHideBarsRegion.reserveBar]). The same widgets whether the
/// bars auto-hide or not, so switching never rebuilds the page. Cost: one
/// relayout of the page per frame while the bar moves (its children keep
/// their sizes, so lists only re-place what is on screen).
class _BarReserve extends StatelessWidget {
  const _BarReserve({required this.child});

  final Widget child;

  static MediaQueryData _overlayOnly(MediaQueryData mq, BuildContext c) {
    final MediaQueryData none = mq.removePadding(removeBottom: true);
    final double overlay = ShellBottomOverlay.extentOf(c);
    if (overlay == 0) return none;
    return none.copyWith(padding: none.padding.copyWith(bottom: overlay));
  }

  @override
  Widget build(BuildContext context) {
    final ShellBars? bars = ShellBars.maybeOf(context);
    final bool on = bars != null && bars.active;
    final MediaQueryData mq = MediaQuery.of(context);
    // The keyboard covers the bottom bar; its room goes to the page
    // instead of staying as a blank strip above the keys (review r1 #9).
    final bool reserve = on && mq.viewInsets.bottom <= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: MediaQuery(
            // The bar's room is the spacer below; the page itself pads
            // only for what floats over it (the mini player, D52.8).
            data: on ? _overlayOnly(mq, context) : mq,
            child: child,
          ),
        ),
        AnimatedBuilder(
          animation: on ? bars.controller.hidden : kAlwaysDismissedAnimation,
          builder: (BuildContext context, Widget? _) => SizedBox(
            key: const ValueKey<String>('bars-reserve'),
            height: reserve
                ? bars.barExtent * (1 - bars.controller.hidden.value)
                : 0,
          ),
        ),
      ],
    );
  }
}
