/// Pinch zoom of the video (YouTube "Pinch to zoom", owner finding O-F10):
/// fit ("Original") and fill ("Zoomed to fill") are the two resting
/// points; past fill the zoom is free and one finger pans the frame.
///
/// * A pinch that ends between fit and fill snaps to fill when the fingers
///   spread and to fit when they closed (YouTube's two-state pinch).
/// * Past fill it rests where it ended (snapping to fill within
///   [PlayerTokens.zoomSnapTolerance]); the frame's edges never come
///   inside the window when panned.
/// * The zoom keeps the point under the fingers in place.
/// * A resize (rotation) keeps fit / fill and clamps a free zoom.
///
/// The controller also carries the small vertical offset the video follows
/// during a swipe (fullscreen gesture), so one transform draws both.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';
import 'player_tokens.dart';

enum PlayerZoomMode { original, fill, free }

class PlayerZoomController extends ChangeNotifier {
  PlayerZoomController({required TickerProvider vsync})
    : _anim = AnimationController(vsync: vsync) {
    _anim.addListener(_tick);
  }

  final AnimationController _anim;

  double _scale = 1;
  Offset _pan = Offset.zero;
  double _drag = 0;
  PlayerZoomMode _mode = PlayerZoomMode.original;
  Size _box = Size.zero;
  double _aspect = StashTokens.aspectLandscape;
  double _start = 1;

  // Settle animation endpoints.
  double _fromScale = 1, _toScale = 1;
  Offset _fromPan = Offset.zero, _toPan = Offset.zero;
  double _fromDrag = 0;

  /// Zero under reduced motion.
  Duration settleDuration = PlayerTokens.zoomSettle;

  double get scale => _scale;
  Offset get pan => _pan;

  /// Vertical offset while a swipe is followed.
  double get drag => _drag;
  PlayerZoomMode get mode => _mode;

  /// One finger pans only when zoomed freely.
  bool get canPan => _mode == PlayerZoomMode.free;

  /// Size of the video when fitted in the window.
  Size get _fitted {
    if (_box.isEmpty) return Size.zero;
    return _box.width / _box.height > _aspect
        ? Size(_box.height * _aspect, _box.height)
        : Size(_box.width, _box.width / _aspect);
  }

  /// Zoom at which the video covers the window.
  double get fillScale {
    final Size f = _fitted;
    if (f.isEmpty) return 1;
    return math.max(_box.width / f.width, _box.height / f.height);
  }

  double get maxScale => fillScale * PlayerTokens.zoomMaxFactor;

  /// The window and the video's shape (called while building; does not
  /// notify, the caller builds with the new values).
  void layout(Size box, double aspect) {
    if (box == _box && aspect == _aspect) return;
    _box = box;
    _aspect = aspect > 0 ? aspect : StashTokens.aspectLandscape;
    _anim.stop();
    switch (_mode) {
      case PlayerZoomMode.original:
        _scale = 1;
        _pan = Offset.zero;
      case PlayerZoomMode.fill:
        _scale = fillScale;
        _pan = Offset.zero;
      case PlayerZoomMode.free:
        _scale = _scale.clamp(1.0, maxScale).toDouble();
        _pan = _clampPan(_pan, _scale);
    }
  }

  Offset _clampPan(Offset p, double s) {
    final Size f = _fitted;
    final double mx = math.max(0, (f.width * s - _box.width) / 2);
    final double my = math.max(0, (f.height * s - _box.height) / 2);
    return Offset(
      p.dx.clamp(-mx, mx).toDouble(),
      p.dy.clamp(-my, my).toDouble(),
    );
  }

  /// A pinch starts from the current zoom.
  void begin() {
    _anim.stop();
    _start = _scale;
  }

  /// Pinch update: [factor] since [begin], [focal] relative to the
  /// window's centre.
  void pinch(double factor, Offset focal) {
    final double next = (_start * factor).clamp(1.0, maxScale).toDouble();
    if (next == _scale) return;
    final double ratio = next / _scale;
    _pan = _clampPan(focal - (focal - _pan) * ratio, next);
    _scale = next;
    _mode = PlayerZoomMode.free;
    notifyListeners();
  }

  void panBy(Offset delta) {
    final Offset next = _clampPan(_pan + delta, _scale);
    if (next == _pan) return;
    _pan = next;
    notifyListeners();
  }

  /// Ends a pinch: snaps to fit or fill (see the library doc) and returns
  /// where it rests.
  PlayerZoomMode settle() {
    final double fill = fillScale;
    final bool spread = _scale >= _start;
    final double tol = fill * PlayerTokens.zoomSnapTolerance;
    final PlayerZoomMode target;
    if (_scale <= 1 + PlayerTokens.zoomSnapTolerance) {
      target = PlayerZoomMode.original;
    } else if ((_scale - fill).abs() <= tol) {
      target = PlayerZoomMode.fill;
    } else if (_scale < fill) {
      target = spread ? PlayerZoomMode.fill : PlayerZoomMode.original;
    } else {
      target = PlayerZoomMode.free;
    }
    _animateTo(target);
    return target;
  }

  /// Back to fit (the scale setting changed, or a new scene).
  void reset() {
    if (_mode == PlayerZoomMode.original && _scale == 1 && _drag == 0) return;
    _animateTo(PlayerZoomMode.original);
  }

  /// Animates to "Zoomed to fill" (the zoom button).
  void fill() => _animateTo(PlayerZoomMode.fill);

  /// Rest at fill without a pinch (the "Crop" setting turned into a pinch).
  void jumpToFill() {
    _anim.stop();
    _mode = PlayerZoomMode.fill;
    _scale = fillScale;
    _pan = Offset.zero;
    notifyListeners();
  }

  void setDrag(double dy) {
    if (dy == _drag) return;
    _anim.stop();
    _drag = dy;
    notifyListeners();
  }

  /// The swipe ended: the video returns to its place.
  void releaseDrag() {
    if (_drag == 0) return;
    _animateTo(_mode);
  }

  void _animateTo(PlayerZoomMode target) {
    _mode = target;
    _fromScale = _scale;
    _fromPan = _pan;
    _fromDrag = _drag;
    _toScale = switch (target) {
      PlayerZoomMode.original => 1,
      PlayerZoomMode.fill => fillScale,
      PlayerZoomMode.free => _scale,
    };
    _toPan = target == PlayerZoomMode.free
        ? _clampPan(_pan, _toScale)
        : Offset.zero;
    if (settleDuration == Duration.zero) {
      _anim.stop();
      _scale = _toScale;
      _pan = _toPan;
      _drag = 0;
      notifyListeners();
      return;
    }
    _anim
      ..duration = settleDuration
      ..forward(from: 0);
  }

  void _tick() {
    final double t = StashTokens.easeSheet.transform(_anim.value);
    _scale = lerpDouble(_fromScale, _toScale, t)!;
    _pan = Offset.lerp(_fromPan, _toPan, t)!;
    _drag = lerpDouble(_fromDrag, 0, t)!;
    notifyListeners();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }
}

/// Draws [child] with the controller's zoom, pan and swipe offset.
class PlayerZoomView extends StatelessWidget {
  const PlayerZoomView({
    super.key,
    required this.controller,
    required this.child,
  });

  final PlayerZoomController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (BuildContext context, Widget? child) => Transform.translate(
        key: const ValueKey<String>('player-zoom'),
        offset: controller.pan + Offset(0, controller.drag),
        child: Transform.scale(scale: controller.scale, child: child),
      ),
    ),
  );
}
