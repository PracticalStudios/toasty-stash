/// How a full-screen media page opens from the card that was tapped (the
/// owner's picks on `mockups/decisions/d82-batch.html`, D83), and closes
/// back:
///
/// * [PageOpenStyle.pop] — D83.1 B, "near-instant (100 ms), one piece":
///   the whole page fades in while it scales from 0.96 to 1 about the
///   tapped card's middle (the Feed's fullscreen player, the image
///   viewer). The Feed's handed-over player is on the page from its first
///   frame, so the video plays on throughout; nothing flies over the page.
/// * [PageOpenStyle.slide] — D83.3 C, "sliding door (160 ms)": the whole
///   page (player, title, Up next) slides up from the bottom of the window
///   as one opaque panel.
///
/// Both run on the emphasized curve. Close runs the same motion back.
/// Reduced motion: the caller shows the page as is (instant).
///
/// **The page is fully built before it moves.** The motion runs on its
/// own clock ([OpenFrameClock]), started after the page's first frame:
/// that frame (the heavy one: layout, the stage, the poster) is drawn
/// with the page not yet showing, and the next frames only move it (one
/// transform, plus one opacity for [PageOpenStyle.pop]). The clock follows
/// real time but moves at most 1/`minFrames` per drawn frame, so the
/// motion is drawn even where frames are slow, and it ends
/// [StashTokens.durOpenMaxWall] after it started at the latest (review r2
/// N5). The route keeps the page below painted until then
/// ([OpenBelowHold], [OpenPageRoute]).
///
/// **Nothing depends on the window keeping its size** (review r2 N1: a
/// rotation during the open threw and lost the Feed's handed-over
/// player). The tapped card's rect ([PageOpenMotion.origin]) is only used
/// as the pop's focal point while the window has the size it had at the
/// tap; otherwise the window's middle is. The widgets around the page are
/// the same whatever the progress, the size or the direction, so the
/// page's element (and its state, and its player) never moves.
///
/// Cost per frame while moving: one transform (a translation or a scale;
/// no layer when it is the identity) and, for the pop only, one opacity
/// layer over the page for [StashTokens.durOpenFullscreen]. O(1).
library;

import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/tokens.dart';

/// The two open motions (see library).
enum PageOpenStyle {
  /// D83.1 B: fade + scale from the card, 100 ms.
  pop,

  /// D83.3 C: the whole page slides up, 160 ms.
  slide;

  /// How long the open takes.
  Duration get duration => switch (this) {
    PageOpenStyle.pop => StashTokens.durOpenFullscreen,
    PageOpenStyle.slide => StashTokens.durOpenPage,
  };

  /// Drawn frames the motion takes at least (see [OpenFrameClock]): at
  /// 60 Hz it runs in real time.
  int get minFrames => switch (this) {
    PageOpenStyle.pop => 5,
    PageOpenStyle.slide => 8,
  };
}

/// Start scale of [PageOpenStyle.pop] (the overlay route's, D83.1 demo).
const double pageOpenStartScale = 0.96;

/// A route that can keep the page below it painted while its page's open
/// is still moving ([OpenPageRoute]): its entry turns opaque only once
/// the motion is done, whatever the route's own animation says.
abstract interface class OpenBelowHold {
  void holdBelow(bool hold);
}

/// Progress 0..1 that follows real time over [duration] but moves at most
/// 1/[minFrames] per frame, and completes after [maxWall] of real time at
/// the latest. Driven by a [Ticker]; O(1) per frame.
class OpenFrameClock {
  OpenFrameClock({
    required TickerProvider vsync,
    required this.duration,
    required this.onTick,
    required this.minFrames,
    Duration? maxWall,
  }) : _maxWall = maxWall ?? StashTokens.durOpenMaxWall {
    _ticker = vsync.createTicker(_tick);
  }

  final Duration duration;
  final int minFrames;
  final VoidCallback onTick;
  final Duration _maxWall;
  late final Ticker _ticker;

  /// Frame time when [start] ran (the frame the page was first drawn in),
  /// and of the last tick: time is counted from that frame, so the first
  /// tick already moves (no extra frame at 0), in tests' fake time too.
  Duration? _origin;
  Duration _last = Duration.zero;

  /// Frames drawn with the value strictly between 0 and 1.
  int frames = 0;
  double value = 0;
  bool get isDone => value >= 1;
  bool get isRunning => _ticker.isActive;

  void start() {
    if (_ticker.isActive || isDone) return;
    _origin = _frameTime();
    _last = Duration.zero;
    unawaited(_ticker.start());
  }

  /// The current frame's time stamp, or null outside a frame.
  static Duration? _frameTime() {
    final SchedulerBinding b = SchedulerBinding.instance;
    return b.schedulerPhase == SchedulerPhase.idle
        ? null
        : b.currentFrameTimeStamp;
  }

  void finish() {
    value = 1;
    if (_ticker.isActive) _ticker.stop();
  }

  void _tick(Duration _) {
    final Duration now = _frameTime() ?? _last;
    final Duration elapsed = now - (_origin ??= now);
    final int us = duration.inMicroseconds;
    final double dt = us <= 0 ? 1 : (elapsed - _last).inMicroseconds / us;
    _last = elapsed;
    final double step = dt < 1 / minFrames ? dt : 1 / minFrames;
    final double next = value + step;
    // (A hair under 1 after summed steps counts as done.)
    value = elapsed >= _maxWall || next > 1 - 1e-6 ? 1 : next;
    if (value > 0 && value < 1) frames++;
    if (value >= 1) _ticker.stop();
    onTick();
  }

  void dispose() => _ticker.dispose();
}

/// The sliding door's and the pop's curve (D83): cubic-bezier(0.2, 0.6,
/// 0.1, 1) (owner pick D on open-curve-2.html, D132, replacing curve C of
/// D111; trial build). A hidden build switch keeps the others, durations
/// unchanged: `--dart-define=OPEN_CURVE=cubic` ([Curves.easeOutCubic]),
/// `OPEN_CURVE=emphasized` ([StashTokens.easeEmphasized]) or
/// `OPEN_CURVE=decel` (the previous default).
final Curve pageOpenCurve = switch (const String.fromEnvironment(
  'OPEN_CURVE',
)) {
  'cubic' => Curves.easeOutCubic,
  'emphasized' => StashTokens.easeEmphasized,
  'decel' => const Cubic(0.05, 0.7, 0.1, 1),
  _ => const Cubic(0.2, 0.6, 0.1, 1),
};

class PageOpenMotion extends StatefulWidget {
  const PageOpenMotion({
    super.key,
    required this.animation,
    required this.style,
    required this.child,
    this.origin,
    this.originWindow,
  });

  /// The route's animation (forward: open, reverse: close).
  final Animation<double> animation;

  final PageOpenStyle style;

  /// The tapped card's rect in global coordinates, or null.
  final Rect? origin;

  /// The window size at the tap: [origin] means nothing in another one
  /// (a rotation).
  final Size? originWindow;

  final Widget child;

  /// Whether the open around [context] is done (null when [context] is
  /// not inside a [PageOpenMotion]): work that would disturb the open (a
  /// rotation) waits for it.
  static ValueListenable<bool>? openedOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OpenScope>()?.opened;

  /// The page around [context] no longer shows what it opened with (Up
  /// next, another image): its close goes to the window's middle instead
  /// of the card it came from (review r1 P3-3).
  static void leaveOrigin(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OpenScope>()?.leave();

  @override
  State<PageOpenMotion> createState() => _PageOpenMotionState();
}

class _OpenScope extends InheritedWidget {
  const _OpenScope({
    required this.opened,
    required this.leave,
    required super.child,
  });

  final ValueListenable<bool> opened;
  final VoidCallback leave;

  @override
  bool updateShouldNotify(_OpenScope old) => !identical(old.opened, opened);
}

class _PageOpenMotionState extends State<PageOpenMotion>
    with SingleTickerProviderStateMixin {
  late CurvedAnimation _closing = _curve(widget.animation);

  /// The open's own clock (null: the page opened without motion).
  OpenFrameClock? _clock;

  /// Repaints on every tick of [_clock].
  final ValueNotifier<int> _ticks = ValueNotifier<int>(0);

  /// True once the open is done.
  final ValueNotifier<bool> _opened = ValueNotifier<bool>(false);

  OpenBelowHold? _hold;
  bool _left = false;

  static CurvedAnimation _curve(Animation<double> a) => CurvedAnimation(
    parent: a,
    curve: pageOpenCurve,
    reverseCurve: pageOpenCurve.flipped,
  );

  bool get _opening => _clock != null && !_clock!.isDone;

  /// The route this page is on (null outside a route).
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    // Only a route being pushed opens with motion (a restored page, or
    // one shown with no transition, is simply there).
    if (widget.animation.status == AnimationStatus.forward &&
        widget.animation.value < 1) {
      // The page's first frame is drawn before it starts moving.
      _begin(afterFrame: true, rebuild: false);
    }
    widget.animation.addStatusListener(_routeStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    // A pushed page route's first frame is drawn offstage with its
    // animation shown as complete (the hero controller measuring it); on
    // a slow first frame the real animation is over by the time it comes
    // onstage. Offstage on the first build means a fresh push: the open
    // moves from the frame after this one either way (review r1 P1-1).
    if (_clock == null &&
        (_route?.offstage ?? false) &&
        widget.animation.status != AnimationStatus.reverse &&
        widget.animation.status != AnimationStatus.dismissed) {
      _begin(afterFrame: true, rebuild: false);
    }
    _holdBelow();
    _checkOpened();
  }

  /// The open starts moving: now, or once this frame is drawn.
  void _begin({required bool afterFrame, bool rebuild = true}) {
    if (_clock != null) return;
    final OpenFrameClock c = _clock = OpenFrameClock(
      vsync: this,
      duration: widget.style.duration,
      minFrames: widget.style.minFrames,
      onTick: _tick,
    );
    if (afterFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) c.start();
      });
    } else {
      c.start();
    }
    _holdBelow();
    if (rebuild && mounted) setState(() {});
  }

  void _holdBelow() {
    final ModalRoute<Object?>? route = _route;
    if (_opening && _hold == null && route is OpenBelowHold) {
      _hold = route as OpenBelowHold;
      _hold!.holdBelow(true);
    }
  }

  void _tick() {
    if (!mounted) return;
    _ticks.value++;
    if (_clock!.isDone) _done();
  }

  /// The open is over (or cut short): the page is drawn as itself.
  void _done() {
    _clock?.finish();
    _hold?.holdBelow(false);
    _hold = null;
    if (mounted) setState(() {});
    _checkOpened();
    _replayTap();
  }

  // ------------------------------------------------- taps during the open

  /// Where the page is hit (inside its moving transform), so a tap is
  /// kept in the page's own coordinates.
  final GlobalKey _tapArea = GlobalKey();

  /// A tap that went down while the page moved (page coordinates), and
  /// the tap to play once it lands. The spec: "User taps are never
  /// silently dropped" (ux-motion r1 friction): the page ignores pointers
  /// while it moves, and the last tap lands where it was aimed, on the
  /// same spot of the page, once the open is over. O(1).
  Offset? _tapDown;
  int? _tapPointer;
  Offset? _queuedTap;

  void _openPointerDown(PointerDownEvent e) {
    if (!_opening) return;
    _tapDown = e.localPosition;
    _tapPointer = e.pointer;
  }

  void _openPointerUp(PointerUpEvent e) {
    final Offset? down = _tapDown;
    if (down == null || e.pointer != _tapPointer) return;
    _tapDown = null;
    if ((e.localPosition - down).distance > kTouchSlop) return;
    _queuedTap = down;
    if (!_opening) _replayTap();
  }

  void _openPointerCancel(PointerCancelEvent e) {
    if (e.pointer == _tapPointer) _tapDown = null;
  }

  static int _replays = 0;

  void _replayTap() {
    final Offset? local = _queuedTap;
    _queuedTap = null;
    if (local == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _opening) return;
      final AnimationStatus s = widget.animation.status;
      if (s == AnimationStatus.reverse || s == AnimationStatus.dismissed) {
        return;
      }
      if (!(_route?.isCurrent ?? true)) return;
      final RenderObject? box = _tapArea.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      if (!(Offset.zero & box.size).contains(local)) return;
      final Offset at = box.localToGlobal(local);
      // A pointer id of its own, clear of the platform's.
      final int pointer = 0x3f000000 + (_replays++ & 0xffff);
      GestureBinding.instance
        ..handlePointerEvent(PointerDownEvent(pointer: pointer, position: at))
        ..handlePointerEvent(PointerUpEvent(pointer: pointer, position: at));
    });
  }

  void _routeStatus(AnimationStatus s) {
    // A pushed page route's first frame is drawn offstage with its
    // animation shown as complete (the hero controller measuring it):
    // the open starts when the real animation takes over. Its page was
    // laid out in that frame already, so it moves from the next one.
    if (s == AnimationStatus.forward &&
        _clock == null &&
        widget.animation.value < 1) {
      _begin(afterFrame: false);
    }
    // Closed during the open: the close takes over from where it is.
    if (_opening &&
        (s == AnimationStatus.reverse || s == AnimationStatus.dismissed)) {
      _done();
    }
    _checkOpened();
  }

  void _checkOpened() {
    _opened.value =
        !_opening &&
        !(_route?.offstage ?? false) &&
        widget.animation.status == AnimationStatus.completed;
  }

  @override
  void didUpdateWidget(PageOpenMotion old) {
    super.didUpdateWidget(old);
    if (!identical(old.animation, widget.animation)) {
      old.animation.removeStatusListener(_routeStatus);
      widget.animation.addStatusListener(_routeStatus);
      _closing.dispose();
      _closing = _curve(widget.animation);
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_routeStatus);
    _hold?.holdBelow(false);
    _clock?.dispose();
    _closing.dispose();
    _ticks.dispose();
    _opened.dispose();
    super.dispose();
  }

  void _leave() => _left = true;

  /// How far the page is in, 0..1 (eased).
  double get _t {
    final AnimationStatus s = widget.animation.status;
    if (s == AnimationStatus.reverse || s == AnimationStatus.dismissed) {
      return _closing.value.clamp(0.0, 1.0);
    }
    final OpenFrameClock? c = _clock;
    if (c == null || c.isDone) return 1;
    return pageOpenCurve.transform(c.value.clamp(0.0, 1.0));
  }

  /// The pop's focal point in [window]: the card's middle while the
  /// window still has the size it had at the tap, else the window's.
  Offset _focus(Size window) {
    final Rect? o = widget.origin;
    if (_left || o == null || o.isEmpty || widget.originWindow != window) {
      return window.center(Offset.zero);
    }
    return o.center;
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = _OpenScope(
      opened: _opened,
      leave: _leave,
      child: widget.child,
    );
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_ticks, _closing]),
      child: page,
      builder: (BuildContext context, Widget? page) {
        final Size window = MediaQuery.sizeOf(context);
        final double t = _t;
        final Matrix4 m;
        final double opacity;
        switch (widget.style) {
          case PageOpenStyle.pop:
            final double k = lerpDouble(pageOpenStartScale, 1, t)!;
            final Offset f = _focus(window);
            m = Matrix4.identity()
              ..translateByDouble(f.dx * (1 - k), f.dy * (1 - k), 0, 1)
              ..scaleByDouble(k, k, 1, 1);
            opacity = t;
          case PageOpenStyle.slide:
            m = Matrix4.translationValues(0, (1 - t) * window.height, 0);
            opacity = 1;
        }
        final bool opening = _opening;
        return Opacity(
          opacity: opacity,
          child: Transform(
            transform: m,
            child: Listener(
              key: _tapArea,
              behavior: opening
                  ? HitTestBehavior.opaque
                  : HitTestBehavior.deferToChild,
              onPointerDown: _openPointerDown,
              onPointerUp: _openPointerUp,
              onPointerCancel: _openPointerCancel,
              child: IgnorePointer(ignoring: opening, child: page),
            ),
          ),
        );
      },
    );
  }
}

/// A page route whose entry keeps the page below painted while its
/// [PageOpenMotion] is still moving ([OpenBelowHold]): the route's own
/// animation may end before the motion on a slow device, and an opaque
/// entry then stops painting the page the open comes in over (a black
/// edge around a fading or sliding page).
class OpenPageRoute<T> extends PageRoute<T> implements OpenBelowHold {
  OpenPageRoute({
    required this.pageBuilder,
    required this.transitionsBuilder,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    this.pageOpaque = true,
    super.settings,
  });

  final WidgetBuilder pageBuilder;
  final RouteTransitionsBuilder transitionsBuilder;

  /// Opaque once the open (if any) is done.
  final bool pageOpaque;
  bool _held = false;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  @override
  bool get opaque => pageOpaque && !_held;

  @override
  void holdBelow(bool hold) {
    if (_held == hold) return;
    _held = hold;
    if (!hold &&
        animation?.status == AnimationStatus.completed &&
        overlayEntries.isNotEmpty) {
      overlayEntries.first.opaque = opaque;
    }
  }

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => pageBuilder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => transitionsBuilder(context, animation, secondaryAnimation, child);
}
