/// The full player shrinking into the mini player and growing back out of
/// it (D52.8, YouTube; the motion is D158 Q1 B,
/// mockups/decisions/mini-player-drag.html):
///
/// * only the video flies: it is drawn on its own, above the page, from
///   its box on the watch page to the mini player window, clipped to the
///   video's own rect (the black bands never travel), its corners rounding
///   in to the window's on the way;
/// * the page around it does not shrink: it slides down
///   [MiniPlayerTokens.pageSlide] and fades out in
///   [MiniPlayerTokens.pageFade] from the start of the pull (time-based,
///   not tied to the finger), and comes back the same way when the pull
///   springs back;
/// * the release lands in [MiniPlayerTokens.release] on an ease-out cubic,
///   the video's top, left edge and size on the same eased progress (one
///   straight diagonal), with a small landing snap late in the release:
///   the top goes [MiniPlayerTokens.landingSnap] past its resting place at
///   [MiniPlayerTokens.snapPeak] of the release and settles back by its
///   end;
/// * the expand runs it backwards without the snap: the video grows from
///   the window while the page slides up and fades in with it.
///
/// Reduced motion: every settle jumps; the page leaves and returns at
/// once.
///
/// [PlayerDockMotion] holds the progress (0 = full player, 1 = docked),
/// the page's own timeline and the landing's vertical curve.
/// [PlayerDockTransform] (around the page) paints the page with its slide,
/// then the video ([PlayerDockVideo], around the stage) over it with the
/// flight transform and clip. Layout never changes while it moves: one
/// repaint of the frame per frame, no rebuilds.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';
import 'mini_player.dart';

/// Progress of the dock motion (0 full, 1 docked), the page's own fade and
/// the landing snap.
class PlayerDockMotion {
  PlayerDockMotion(TickerProvider vsync)
    : controller = AnimationController(vsync: vsync),
      page = AnimationController(
        vsync: vsync,
        duration: MiniPlayerTokens.pageFade,
      ),
      _clock = AnimationController(
        vsync: vsync,
        duration: MiniPlayerTokens.release,
      ) {
    _clock.addListener(_tick);
    controller.addListener(_syncSplit);
    page.addListener(_syncSplit);
  }

  /// The video's way to the window: its left edge and size (and its top,
  /// outside the landing).
  final AnimationController controller;

  /// The page around the video: 0 shown, 1 gone (slid down, faded).
  final AnimationController page;

  /// Drives a settle (0 → 1, linear, over [MiniPlayerTokens.release]).
  final AnimationController _clock;

  Animation<double> get progress => controller;

  /// Page chrome opacity (1 shown, 0 gone): the page's own timeline, not
  /// the video's progress (D158: the page clears fast, the video flies).
  late final Animation<double> chrome = ReverseAnimation(page);

  double get value => controller.value;

  bool get moving => controller.value > 0 || _clock.isAnimating;

  /// The video is drawn apart from the page: flying, or the page is away
  /// (or on its way back). The stage's slot stops drawing the video in
  /// place while this is true.
  final ValueNotifier<bool> split = ValueNotifier<bool>(false);

  void _syncSplit() => split.value = controller.value > 0 || page.value > 0;

  /// Everything a frame of the motion paints from.
  late final Listenable repaint = Listenable.merge(<Listenable>[
    controller,
    page,
    _clock,
  ]);

  /// The video's top on its way (0 full, 1 docked): [value], except late
  /// in the landing, where it blends into the snap ([landingFrame]).
  double get topValue => _top ?? controller.value;
  double? _top;

  /// The landing snap's pixels (0 outside it), added along the way the
  /// video travels: at its peak the top is exactly this far past its
  /// resting place.
  double get lift => _lift;
  double _lift = 0;

  /// The end [settle] is moving to (1 the dock, 0 the full player), or
  /// null at rest, under the finger, or once the settle finished. A page
  /// pushed over a player docking under it must not leave the motion
  /// stuck (its ticker is muted there, OC131).
  double? get settlingTo => _settlingTo;
  double? _settlingTo;
  double _from = 0;

  /// Bumped by every settle: a stopped settle's late completion (its
  /// future errors in a microtask) must not touch the one that replaced
  /// it.
  int _settleId = 0;

  /// Under the finger. The page starts leaving on the first pull (at once
  /// under reduced motion).
  void follow(double t, {bool reduced = false}) {
    _stopSettle();
    controller.value = t.clamp(0.0, 1.0);
    if (controller.value > 0) _pageAway(reduced);
  }

  /// Puts the motion at [v] (0 or 1) with nothing moving: 1 is the video
  /// on the window with the page gone (an expand's first frame, a dock
  /// finished under another page), 0 the full player at rest.
  void jumpTo(double v) {
    _stopSettle();
    page.stop();
    controller.value = v.clamp(0.0, 1.0);
    page.value = controller.value > 0 ? 1 : 0;
  }

  /// Settles at [to] (0 or 1) in [MiniPlayerTokens.release]. Docking (1)
  /// ends with the landing snap; going back (0) brings the page back in
  /// [MiniPlayerTokens.pageFade] after a pull, or with the video when
  /// [grow] (the expand). [velocity] (progress per second) is accepted for
  /// the callers' sake: the release has a fixed time (D158: faster).
  /// Completes with false when a new touch, a jump or a dispose stopped
  /// it.
  Future<bool> settle(
    double to, {
    double velocity = 0,
    bool reduced = false,
    bool grow = false,
  }) {
    _stopSettle();
    _settlingTo = to;
    if (to > 0) {
      _pageAway(reduced);
    } else if (reduced) {
      page.stop();
      page.value = 0;
    } else if (grow) {
      page.animateBack(
        0,
        duration: MiniPlayerTokens.release,
        curve: Curves.easeOutCubic,
      );
    } else {
      page.reverse();
    }
    if (reduced) {
      _settlingTo = null;
      controller.value = to;
      return Future<bool>.value(true);
    }
    _from = controller.value;
    final int id = ++_settleId;
    return _clock
        .forward(from: 0)
        .orCancel
        .then<bool>(
          (_) {
            if (_disposed || id != _settleId) return false;
            _settlingTo = null;
            _top = null;
            _lift = 0;
            controller.value = to;
            if (to == 0) {
              page.stop();
              page.value = 0;
            }
            return true;
          },
          onError: (Object _) {
            if (id == _settleId) _settlingTo = null;
            return false;
          },
        );
  }

  void _pageAway(bool reduced) {
    if (reduced) {
      page.stop();
      page.value = 1;
      return;
    }
    if (page.status == AnimationStatus.forward ||
        page.status == AnimationStatus.completed) {
      return;
    }
    page.forward();
  }

  void _stopSettle() {
    _settleId++;
    if (_clock.isAnimating) _clock.stop();
    _settlingTo = null;
    _top = null;
    _lift = 0;
  }

  /// One frame of a settle: [landingEase] for the video's left edge and
  /// size; when docking, the top on [landingFrame].
  void _tick() {
    final double? to = _settlingTo;
    if (to == null) return;
    final double r = _clock.value;
    if (to > 0) {
      final LandingFrame f = landingFrame(r, from: _from);
      _top = f.top;
      _lift = f.lift;
    } else {
      _top = null;
      _lift = 0;
    }
    controller.value = _from + (to - _from) * landingEase(r);
  }

  /// The release's ease-out cubic, 1 − (1 − r)³. Pure.
  static double landingEase(double r) {
    final double u = 1 - r.clamp(0.0, 1.0);
    return 1 - u * u * u;
  }

  /// The docking top at release time [r] (0..1) from progress [from]. The
  /// top runs on the same [landingEase] as the left edge and size (one
  /// straight diagonal, the approved page's path); from
  /// [MiniPlayerTokens.snapStart] it blends (smoothstep weight w) toward a
  /// point [MiniPlayerTokens.landingSnap] past the window, is exactly there
  /// at [MiniPlayerTokens.snapPeak] (w = 1), and eases back onto the window
  /// by the end (w back to 0, arriving with no speed). [LandingFrame.top]
  /// is the progress part, [LandingFrame.lift] the snap's pixels (snap·w):
  /// the painted top is from + (to − from)·top + dir·lift. Smooth
  /// throughout (no jump, no kink), one peak, no second bounce. Pure.
  static LandingFrame landingFrame(double r, {required double from}) {
    const double a = MiniPlayerTokens.snapStart;
    const double b = MiniPlayerTokens.snapPeak;
    const double snap = MiniPlayerTokens.landingSnap;
    final double t = r.clamp(0.0, 1.0);
    final double p = from + (1 - from) * landingEase(t);
    final double w;
    if (t <= a || t >= 1) {
      w = 0;
    } else if (t <= b) {
      w = _smoothstep((t - a) / (b - a));
    } else {
      // Back down close to the page's dip (a quarter cosine there, within
      // about 1 dp) but arriving with no speed: (1 − v²)², flat at both
      // ends, so the last frames slow into the window.
      final double v = (t - b) / (1 - b);
      final double k = 1 - v * v;
      w = k * k;
    }
    return LandingFrame(p + (1 - p) * w, snap * w);
  }

  static double _smoothstep(double u) => u * u * (3 - 2 * u);

  bool _disposed = false;

  void dispose() {
    _disposed = true;
    _clock.dispose();
    controller.dispose();
    page.dispose();
    split.dispose();
  }

  RenderPlayerDockTransform? _frame;
  RenderPlayerDockVideo? _video;

  /// [slot]'s video is drawn by the page's frame, over the page, not by
  /// the slot in place.
  bool _drawnApart(RenderPlayerDockVideo slot) {
    final RenderPlayerDockTransform? f = _frame;
    return split.value &&
        identical(_video, slot) &&
        f != null &&
        f.attached &&
        _isAncestor(f, slot);
  }

  static bool _isAncestor(RenderObject ancestor, RenderObject node) {
    RenderObject? n = node.parent;
    while (n != null) {
      if (identical(n, ancestor)) return true;
      n = n.parent;
    }
    return false;
  }
}

/// A docking top: its progress (0 full, 1 on the window) and the landing
/// snap's pixels added along the way the video travels.
@immutable
class LandingFrame {
  const LandingFrame(this.top, this.lift);
  final double top;
  final double lift;
}

/// The video's place on the watch page ([child]: the stage). While the
/// motion is split it draws nothing there; [PlayerDockTransform] draws it
/// over the page instead (a repaint boundary, so the video's own frames
/// keep updating in place wherever it is drawn).
class PlayerDockVideo extends StatelessWidget {
  const PlayerDockVideo({super.key, required this.motion, required this.child});

  /// Null (no dock: the screen is not in a presentation): [child] as is.
  final PlayerDockMotion? motion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final PlayerDockMotion? m = motion;
    if (m == null) return child;
    return _PlayerDockVideoSlot(
      motion: m,
      child: RepaintBoundary(child: child),
    );
  }
}

class _PlayerDockVideoSlot extends SingleChildRenderObjectWidget {
  const _PlayerDockVideoSlot({required this.motion, super.child});

  final PlayerDockMotion motion;

  @override
  RenderPlayerDockVideo createRenderObject(BuildContext context) =>
      RenderPlayerDockVideo(motion);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPlayerDockVideo renderObject,
  ) => renderObject.motion = motion;
}

class RenderPlayerDockVideo extends RenderProxyBox {
  RenderPlayerDockVideo(this._motion);

  PlayerDockMotion _motion;

  set motion(PlayerDockMotion v) {
    if (identical(v, _motion)) return;
    if (attached) _detachFrom(_motion);
    _motion = v;
    if (attached) _attachTo(_motion);
    markNeedsPaint();
  }

  /// The video is drawn by the page's frame now, not here.
  bool get drawnApart => _motion._drawnApart(this);

  void _attachTo(PlayerDockMotion m) {
    m._video = this;
    m.split.addListener(markNeedsPaint);
  }

  void _detachFrom(PlayerDockMotion m) {
    if (identical(m._video, this)) m._video = null;
    m.split.removeListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _attachTo(_motion);
  }

  @override
  void detach() {
    _detachFrom(_motion);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (drawnApart) return;
    super.paint(context, offset);
  }
}

/// Paints [child] (the page) slid by the motion's page timeline, then the
/// video ([PlayerDockVideo]) over it, moved from its own rect in the stage
/// ([stageKey]) toward [target] (global coordinates; [targetOf] reads it
/// live at paint time when given). Pointers are ignored while the motion
/// is away from rest.
class PlayerDockTransform extends SingleChildRenderObjectWidget {
  const PlayerDockTransform({
    super.key,
    required this.motion,
    required this.stageKey,
    required this.target,
    this.targetOf,
    this.videoAspect,
    super.child,
  });

  final PlayerDockMotion motion;
  final GlobalKey stageKey;
  final Rect target;

  /// The window's rect now (the bottom bar may move while the video
  /// flies); null: [target].
  final Rect Function()? targetOf;

  /// The video's progress (0 full, 1 docked).
  Animation<double> get progress => motion.progress;

  /// The video's width / height when known (D98.6): the video's own rect
  /// in the stage lands on [target] (the aspect-true mini window) and is
  /// all that travels (the bands are clipped, D158). Null: the stage box.
  final double? videoAspect;

  @override
  RenderPlayerDockTransform createRenderObject(BuildContext context) =>
      RenderPlayerDockTransform(
        motion,
        stageKey,
        target,
        targetOf,
        videoAspect,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPlayerDockTransform renderObject,
  ) {
    renderObject
      ..motion = motion
      ..stageKey = stageKey
      ..target = target
      ..targetOf = targetOf
      ..videoAspect = videoAspect;
  }
}

/// Where the flying video is drawn in one frame (the frame's own
/// coordinates).
@immutable
class PlayerDockFlight {
  const PlayerDockFlight({
    required this.from,
    required this.rect,
    required this.radius,
  });

  /// The video's own rect at rest (inside the stage box): the clip.
  final Rect from;

  /// Where that rect is drawn now.
  final Rect rect;

  /// Its corner radius now (logical pixels on screen).
  final double radius;
}

class RenderPlayerDockTransform extends RenderProxyBox {
  RenderPlayerDockTransform(
    this._motion,
    this.stageKey,
    this._target,
    this._targetOf,
    this._videoAspect,
  );

  PlayerDockMotion _motion;
  GlobalKey stageKey;
  Rect _target;
  Rect Function()? _targetOf;
  double? _videoAspect;
  final LayerHandle<TransformLayer> _videoTransform =
      LayerHandle<TransformLayer>();
  final LayerHandle<ClipRRectLayer> _videoClip = LayerHandle<ClipRRectLayer>();

  /// Progress now (0 full, 1 docked).
  double get progressValue => _motion.value;

  /// The page's timeline now (0 shown, 1 gone).
  double get pageValue => _motion.page.value;

  /// The flying video at the last paint (null: drawn in place).
  PlayerDockFlight? get debugFlight => _lastFlight;
  PlayerDockFlight? _lastFlight;

  /// The flying video's transform layer at the last paint (null: drawn in
  /// place).
  TransformLayer? get debugVideoLayer => _videoTransform.layer;

  set motion(PlayerDockMotion v) {
    if (identical(v, _motion)) return;
    if (attached) _detachFrom(_motion);
    _motion = v;
    if (attached) _attachTo(_motion);
    markNeedsPaint();
  }

  set videoAspect(double? v) {
    if (v == _videoAspect) return;
    _videoAspect = v;
    markNeedsPaint();
  }

  set target(Rect v) {
    if (v == _target) return;
    _target = v;
    markNeedsPaint();
  }

  set targetOf(Rect Function()? v) {
    if (identical(v, _targetOf)) return;
    _targetOf = v;
    markNeedsPaint();
  }

  void _attachTo(PlayerDockMotion m) {
    m._frame = this;
    m.repaint.addListener(markNeedsPaint);
  }

  void _detachFrom(PlayerDockMotion m) {
    if (identical(m._frame, this)) m._frame = null;
    m.repaint.removeListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _attachTo(_motion);
  }

  @override
  void detach() {
    _detachFrom(_motion);
    super.detach();
  }

  @override
  void dispose() {
    _videoTransform.layer = null;
    _videoClip.layer = null;
    super.dispose();
  }

  /// The video's flight this frame ([video]: the slot's boundary), or null
  /// when it has no box.
  PlayerDockFlight? _flight(RenderBox video) {
    final double t = _motion.value;
    // The stage's box (the slot's when the stage is not there).
    RenderBox box = video;
    final RenderObject? stage = stageKey.currentContext?.findRenderObject();
    if (stage is RenderBox &&
        stage.hasSize &&
        stage.attached &&
        PlayerDockMotion._isAncestor(this, stage)) {
      box = stage;
    }
    final Rect boxRect = MatrixUtils.transformRect(
      box.getTransformTo(this),
      Offset.zero & box.size,
    );
    if (boxRect.isEmpty) return null;
    // The video's own rect in the stage (contained, centred): a stage
    // taller or wider than the video does not offset the landing (D98.6),
    // and its bands are clipped away (D158).
    final double? a = _videoAspect;
    Rect from = boxRect;
    if (a != null && a > 0 && a.isFinite) {
      final double k = math.min(boxRect.width / a, boxRect.height);
      from = Rect.fromCenter(center: boxRect.center, width: k * a, height: k);
    }
    final Rect target = (_targetOf?.call() ?? _target).shift(
      -localToGlobal(Offset.zero),
    );
    // One scale for both axes, centred in the target: with the video's
    // aspect known the video lands exactly on the aspect-true mini window
    // (D98.6); a stage box without it lands pillarboxed, never squashed.
    final double fit = math.min(
      target.width / from.width,
      target.height / from.height,
    );
    final Rect to = Rect.fromCenter(
      center: target.center,
      width: from.width * fit,
      height: from.height * fit,
    );
    final Rect r = Rect.lerp(from, to, t)!;
    // The landing: the top on the same ease as the rest, blending into the
    // snap late in the release, the snap along the way the video travels
    // (down to a bottom corner, up to a top one).
    final double dir = to.top >= from.top ? 1 : -1;
    final double top =
        from.top + (to.top - from.top) * _motion.topValue + dir * _motion.lift;
    return PlayerDockFlight(
      from: from,
      rect: Rect.fromLTWH(r.left, top, r.width, r.height),
      radius: StashTokens.radiusThumb * t.clamp(0.0, 1.0),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (_motion.split.value) return false;
    return super.hitTest(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final RenderPlayerDockVideo? slot = _motion._video;
    final RenderBox? video = slot?.child;
    if (slot == null ||
        video == null ||
        !video.hasSize ||
        !_motion._drawnApart(slot)) {
      _lastFlight = null;
      _videoTransform.layer = null;
      _videoClip.layer = null;
      layer = null;
      super.paint(context, offset);
      return;
    }
    // The page: slid down, never scaled (its parts fade with [chrome]).
    final double dy = MiniPlayerTokens.pageSlide * _motion.page.value;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.translationValues(0, dy, 0),
      super.paint,
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
    final PlayerDockFlight? f = _flight(video);
    _lastFlight = f;
    if (f == null) {
      _videoTransform.layer = null;
      _videoClip.layer = null;
      return;
    }
    // Over the page: the video alone, its own rect flown to the window.
    final Matrix4 toFrame = video.getTransformTo(this);
    final Matrix4? fromFrame = Matrix4.tryInvert(toFrame);
    final Rect src = f.from;
    final Rect dst = f.rect;
    final double sx = dst.width / src.width;
    final double sy = dst.height / src.height;
    final Matrix4 flight = Matrix4.translationValues(dst.left, dst.top, 0)
      ..multiply(Matrix4.diagonal3Values(sx, sy, 1))
      ..multiply(Matrix4.translationValues(-src.left, -src.top, 0))
      ..multiply(toFrame);
    final Rect clip = fromFrame == null
        ? Offset.zero & video.size
        : MatrixUtils.transformRect(fromFrame, src);
    final double radius = sx > 0 ? f.radius / sx : 0;
    _videoTransform.layer = context.pushTransform(
      needsCompositing,
      offset,
      flight,
      (PaintingContext c, Offset o) {
        _videoClip.layer = c.pushClipRRect(
          needsCompositing,
          o,
          Offset.zero & video.size,
          RRect.fromRectAndRadius(clip, Radius.circular(radius)),
          (PaintingContext c2, Offset o2) => c2.paintChild(video, o2),
          oldLayer: _videoClip.layer,
        );
      },
      oldLayer: _videoTransform.layer,
    );
  }
}
