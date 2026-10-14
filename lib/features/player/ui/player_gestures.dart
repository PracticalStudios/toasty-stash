/// The touch layer over the video (owner finding O-F10), one place for
/// every gesture so they never fight:
///
/// | Gesture | Action |
/// |---|---|
/// | tap | show / hide the controls |
/// | double-tap on a half | seek back / forward (fork overlay) |
/// | press and hold | 2x speed while held (only while playing) |
/// | two-finger pinch | zoom (fit, fill, free); never seeks or swipes |
/// | one finger, zoomed freely | pan the frame |
/// | vertical swipe | up = enter fullscreen (in fullscreen: Up next, D80.1), down = leave it (or close) |
/// | pull down (with a dock) | the video follows into the mini player (D52.8) |
/// | vertical swipe on a side ([PlayerSideSwipe], fullscreen) | brightness (left) / volume (right), D67 |
/// | vertical drag in the Feed's full screen ([PlayerSideSwipe.pages]) | the pager: next / previous video, followed live (D194) |
///
/// Conflict rules: once a second finger lands, the touch is a pinch until
/// every finger is up (lifting one finger never turns it into a swipe); a
/// hold wins only when the finger stays still, and moving past the slop
/// makes the touch a swipe or pan instead; double-tap needs two short
/// taps, so a hold after one tap is a hold. A side swipe (D67) is chosen
/// once the finger passes the slop, from where it went down: vertical
/// travel on a side zone that takes it, clear of the top and bottom edges;
/// anything else (a horizontal drag, a pinch) keeps its own meaning.
/// With side zones (fullscreen) a swipe up counts only from the middle
/// strip (D80.1: it opens Up next), also on a side whose level is off; a
/// swipe down there still leaves fullscreen.
///
/// The same drag handling is also wrapped around the stage as a
/// transparent layer ([PlayerGestureLayer.overlay], OC85): the controls
/// sit above this touch layer, so a vertical drag that starts on a control
/// button never reaches it (on a tablet those buttons cover much of where
/// a pull down is made). The wrapper has no tap, double-tap or hold
/// recognizer — the controls keep their taps — and for a touch on the
/// video itself the layer here is earlier in the gesture arena, so it
/// keeps every gesture it handles today.
library;

import 'package:flutter/widgets.dart';

import 'player_tokens.dart';
import 'player_zoom.dart';

enum PlayerSwipe { up, down }

/// Vertical swipes on a side of the video set a level (D67): brightness
/// on the left, volume on the right. As in ReVanced's swipe zones each
/// side is the outer [zone] of the width; a swipe in the middle strip
/// stays the plain swipe (down leaves fullscreen, up opens Up next,
/// D80.1).
class PlayerSideSwipe {
  /// Share of the width each side zone covers.
  static const double zone = 0.4;

  const PlayerSideSwipe({
    required this.left,
    required this.right,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    this.edges = EdgeInsets.zero,
    this.pages = false,
  });

  /// The Feed pager's full screen (D194): the pull is followed both ways
  /// (up = next video, down = previous), from anywhere a level does not
  /// take the swipe, side zones of a level that is off included. A level
  /// that is on keeps its side zone (it wins there).
  final bool pages;

  /// Which sides take a vertical swipe (the others keep the plain
  /// swipe).
  final bool left;
  final bool right;

  /// A side swipe starts: true on the right side.
  final ValueChanged<bool> onStart;

  /// The finger moved, as a share of the layer's height (up is +).
  final ValueChanged<double> onUpdate;
  final VoidCallback onEnd;

  /// Bands at the top and bottom where a swipe does not start (system
  /// gestures, the seek bar).
  final EdgeInsets edges;
}

class PlayerGestureLayer extends StatefulWidget {
  /// The touch layer on the video itself (below the controls).
  const PlayerGestureLayer({
    super.key,
    required this.zoom,
    required this.onTap,
    required this.onSwipe,
    required this.onZoomSettled,
    this.onDoubleTap,
    this.onHoldStart,
    this.onHoldEnd,
    this.onPinchStart,
    this.onPullDown,
    this.onPullEnd,
    this.sideSwipe,
  }) : overlay = false,
       child = null;

  /// A transparent copy of the drag handling around the whole stage
  /// (OC85): the controls sit above the touch layer, so a vertical drag
  /// that starts on a control button (the centre transport, a top bar
  /// button) never reaches it — on a tablet those buttons cover much of
  /// where a pull down is made. This layer wraps the stage and takes that
  /// drag. It recognizes no tap, double-tap or hold, so taps on the
  /// controls and double-taps on the video behave exactly as before; the
  /// layer inside the stage still wins every gesture of the video itself.
  const PlayerGestureLayer.overlay({
    super.key,
    required this.zoom,
    required this.onSwipe,
    required this.onZoomSettled,
    this.onPinchStart,
    this.onPullDown,
    this.onPullEnd,
    this.sideSwipe,
    this.child,
  }) : overlay = true,
       onTap = null,
       onDoubleTap = null,
       onHoldStart = null,
       onHoldEnd = null;

  /// Fullscreen only (D67); null = vertical swipes are plain swipes.
  final PlayerSideSwipe? sideSwipe;

  /// A one-finger pull down, followed live (distance down, never below
  /// zero) instead of the swipe-down; [onPullEnd] gets the release
  /// (distance, vertical velocity), also when a pinch or hold takes over
  /// (0, 0).
  final ValueChanged<double>? onPullDown;
  final void Function(double dy, double vy)? onPullEnd;

  final PlayerZoomController zoom;
  final VoidCallback? onTap;

  /// True on the transparent layer wrapped around the stage (OC85).
  final bool overlay;

  /// The stage under the drag layer ([overlay] only); the layer paints
  /// nothing itself.
  final Widget? child;

  /// Null disables double-tap when there is nothing to seek yet.
  final ValueChanged<Offset>? onDoubleTap;

  /// Null disables the hold (not playing).
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final VoidCallback? onPinchStart;
  final ValueChanged<PlayerSwipe> onSwipe;
  final ValueChanged<PlayerZoomMode> onZoomSettled;

  @override
  State<PlayerGestureLayer> createState() => _PlayerGestureLayerState();
}

class _PlayerGestureLayerState extends State<PlayerGestureLayer> {
  final Set<int> _pointers = <int>{};

  /// A second finger landed during this touch (cleared when all are up).
  bool _pinchLatched = false;
  bool _pinching = false;
  double _pinchBase = 1;
  bool _holding = false;
  Offset _swipe = Offset.zero;
  Offset? _doubleTapAt;

  /// A pull toward the mini player is being followed.
  bool _pulling = false;

  /// The pull of this touch was ended for it (the pull went away under
  /// the finger, [didUpdateWidget]); the rest of the touch does nothing.
  bool _pullLost = false;

  /// Where the touch went down; whether its side swipe was decided and
  /// the side it runs on (true = right, null = none).
  Offset _downAt = Offset.zero;
  bool _sideDecided = false;
  bool? _sideRight;

  void _endSide() {
    if (_sideRight == null) return;
    _sideRight = null;
    widget.sideSwipe?.onEnd();
  }

  /// Starts a side swipe for a touch that has moved [moved] from where it
  /// went down, when it is vertical on a side zone that takes it.
  bool _startSide(Offset moved) {
    _sideDecided = true;
    final PlayerSideSwipe? side = widget.sideSwipe;
    final Size size = context.size ?? Size.zero;
    if (side == null || size.isEmpty || !_vertical(moved)) return false;
    if (_downAt.dy < side.edges.top ||
        _downAt.dy > size.height - side.edges.bottom) {
      return false;
    }
    final double x = _downAt.dx / size.width;
    final bool right = x >= 1 - PlayerSideSwipe.zone;
    if (!right && x > PlayerSideSwipe.zone) return false;
    if (!(right ? side.right : side.left)) return false;
    _sideRight = right;
    side.onStart(right);
    side.onUpdate(-moved.dy / size.height);
    return true;
  }

  /// The touch went down on a side zone (fullscreen; D80.1).
  bool get _downOnSide {
    final double w = context.size?.width ?? 0;
    if (widget.sideSwipe == null || w <= 0) return false;
    final double x = _downAt.dx / w;
    return x <= PlayerSideSwipe.zone || x >= 1 - PlayerSideSwipe.zone;
  }

  void _endPull(double dy, double vy) {
    if (!_pulling) return;
    _pulling = false;
    widget.onPullEnd?.call(dy, vy);
  }

  PlayerZoomController get _zoom => widget.zoom;

  @override
  void didUpdateWidget(PlayerGestureLayer old) {
    super.didUpdateWidget(old);
    // The pull went away under a held finger (rotated into fullscreen,
    // where a swipe down leaves fullscreen instead): the old callback
    // still ends it, or the video would stay part-way with the page inert
    // until Back (D158 plan 8.2). The rest of that touch is ignored, so
    // its release is not read as a swipe.
    if (_pulling && widget.onPullDown == null) {
      _pulling = false;
      _pullLost = true;
      _swipe = Offset.zero;
      // Not during this build: the end rebuilds the screen above.
      final void Function(double, double)? end = old.onPullEnd;
      if (end != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => end(0, 0));
      }
    }
  }

  @override
  void dispose() {
    _endPull(0, 0);
    _endSide();
    if (_holding) widget.onHoldEnd?.call();
    super.dispose();
  }

  void _endHold() {
    if (!_holding) return;
    _holding = false;
    widget.onHoldEnd?.call();
  }

  void _pointerUp(PointerEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.isEmpty) {
      _pinchLatched = false;
      _endHold();
    }
  }

  Offset _fromCentre(Offset local) {
    final Size size = context.size ?? Size.zero;
    return local - size.center(Offset.zero);
  }

  void _startPinch(ScaleUpdateDetails d) {
    _endPull(0, 0);
    _endSide();
    _pinching = true;
    _pinchLatched = true;
    _pinchBase = d.scale == 0 ? 1 : d.scale;
    _swipe = Offset.zero;
    _zoom.setDrag(0);
    widget.onPinchStart?.call();
    _zoom.begin();
  }

  void _scaleStart(ScaleStartDetails d) {
    _pullLost = false;
    _swipe = Offset.zero;
    _pinching = false;
    _sideDecided = false;
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    if (_holding || _pullLost) return;
    if (d.pointerCount > 1) {
      if (!_pinching) _startPinch(d);
      _zoom.pinch(d.scale / _pinchBase, _fromCentre(d.localFocalPoint));
      return;
    }
    if (_pinchLatched || _zoom.canPan) {
      if (_zoom.canPan) _zoom.panBy(d.focalPointDelta);
      return;
    }
    _swipe += d.focalPointDelta;
    if (_sideRight != null) {
      final double h = context.size?.height ?? 0;
      if (h > 0) widget.sideSwipe?.onUpdate(-d.focalPointDelta.dy / h);
      return;
    }
    if (!_sideDecided && _startSide(d.localFocalPoint - _downAt)) return;
    final ValueChanged<double>? pull = widget.onPullDown;
    final bool pages = widget.sideSwipe?.pages ?? false;
    if (pull != null &&
        (_pulling || (_vertical(_swipe) && (_swipe.dy > 0 || pages)))) {
      _pulling = true;
      pull(_swipe.dy < 0 && !pages ? 0 : _swipe.dy);
      return;
    }
    if (_vertical(_swipe)) {
      final double follow = (_swipe.dy * PlayerTokens.swipeFollow)
          .clamp(-PlayerTokens.swipeFollowMax, PlayerTokens.swipeFollowMax)
          .toDouble();
      _zoom.setDrag(follow);
    }
  }

  static bool _vertical(Offset o) =>
      o.dy.abs() >= o.dx.abs() * PlayerTokens.swipeVerticalRatio;

  void _scaleEnd(ScaleEndDetails d) {
    if (_pullLost) {
      _pullLost = false;
      _swipe = Offset.zero;
      return;
    }
    if (_pinching) {
      _pinching = false;
      widget.onZoomSettled(_zoom.settle());
      return;
    }
    if (_pinchLatched || _zoom.canPan || _holding) return;
    final Offset swipe = _swipe;
    _swipe = Offset.zero;
    if (_sideRight != null) {
      _endSide();
      return;
    }
    if (_pulling) {
      // D206: a second finger landing during a pager swipe ends it here
      // (the recognizer restarts for two fingers): it springs back,
      // whatever the distance. A lifted finger (no pointer left) ends it
      // normally.
      final bool pages = widget.sideSwipe?.pages ?? false;
      if (pages && d.pointerCount > 0) {
        _endPull(0, 0);
        return;
      }
      _endPull(swipe.dy, d.velocity.pixelsPerSecond.dy);
      return;
    }
    _zoom.releaseDrag();
    final double vy = d.velocity.pixelsPerSecond.dy;
    if (!_vertical(swipe) || swipe.dy == 0) return;
    if (swipe.dy < 0 &&
        (swipe.dy <= -PlayerTokens.swipeDistance ||
            vy <= -PlayerTokens.swipeVelocity)) {
      if (!_downOnSide) widget.onSwipe(PlayerSwipe.up);
    } else if (swipe.dy > 0 &&
        (swipe.dy >= PlayerTokens.swipeDistance ||
            vy >= PlayerTokens.swipeVelocity)) {
      widget.onSwipe(PlayerSwipe.down);
    }
  }

  /// The transparent layer around the stage (OC85): the same scale
  /// gestures as [PlayerGestureLayer] (pull, swipe, pinch, pan) with no
  /// tap, double-tap or hold recognizer, so the controls under it keep
  /// their taps.
  Widget _dragOverlay() {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (PointerDownEvent e) {
        if (_pointers.isEmpty) _downAt = e.localPosition;
        _pointers.add(e.pointer);
      },
      onPointerUp: _pointerUp,
      onPointerCancel: _pointerUp,
      child: GestureDetector(
        key: const ValueKey<String>('player-drag-layer'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onScaleStart: _scaleStart,
        onScaleUpdate: _scaleUpdate,
        onScaleEnd: _scaleEnd,
        child: widget.child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.overlay) return _dragOverlay();
    final ValueChanged<Offset>? doubleTap = widget.onDoubleTap;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (PointerDownEvent e) {
        if (_pointers.isEmpty) _downAt = e.localPosition;
        _pointers.add(e.pointer);
      },
      onPointerUp: _pointerUp,
      onPointerCancel: _pointerUp,
      child: GestureDetector(
        key: const ValueKey<String>('player-gesture-layer'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap,
        onDoubleTapDown: doubleTap == null
            ? null
            : (TapDownDetails d) => _doubleTapAt = d.localPosition,
        onDoubleTap: doubleTap == null
            ? null
            : () {
                final Offset? at = _doubleTapAt;
                if (at != null) doubleTap(at);
              },
        onLongPressStart: widget.onHoldStart == null
            ? null
            : (LongPressStartDetails _) {
                if (_pointers.length > 1) return;
                _endPull(0, 0);
                _holding = true;
                _zoom.setDrag(0);
                widget.onHoldStart!();
              },
        onLongPressEnd: widget.onHoldStart == null
            ? null
            : (LongPressEndDetails _) => _endHold(),
        onLongPressCancel: widget.onHoldStart == null ? null : _endHold,
        onScaleStart: _scaleStart,
        onScaleUpdate: _scaleUpdate,
        onScaleEnd: _scaleEnd,
      ),
    );
  }
}
