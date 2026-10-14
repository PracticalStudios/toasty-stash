import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';
import '../domain/viewer_zoom.dart';

/// Zoom and pan of the current viewer page (fork `ImagePage` zoom state
/// and telephoto's zoomable state for touch). Only the page on screen is
/// zoomable; every other page is shown fitted, and moving to another page
/// starts it fitted ([reset] without animation).
///
/// The page reports its layout ([layout]); gestures, buttons and keys all
/// go through the [ViewerZoom] rules, so a zoomed image never shows a gap
/// it could cover. Animated moves (double tap, buttons, reset, fling) take
/// [StashTokens.durState]; with reduced motion they jump.
///
/// D99: with [pullPinch] / [pullDown] on (the viewer has a grid), a pinch
/// in on the FITTED photo and a one-finger swipe down on it do not zoom
/// or pan: they pull the photo out ([pull]), and letting go reports
/// [onPullEnd] (the viewer then moves to the grid or calls [settlePull]).
class ViewerZoomController extends ValueNotifier<ViewerTransform> {
  ViewerZoomController({required TickerProvider vsync})
    : _anim = AnimationController(vsync: vsync, duration: StashTokens.durState),
      _pullAnim = AnimationController(
        vsync: vsync,
        duration: StashTokens.durState,
      ),
      super(ViewerTransform.identity) {
    _anim.addListener(_onTick);
    _pullAnim.addListener(_onPullTick);
  }

  final AnimationController _anim;

  /// D99: the photo pulled out of single mode (identity when none).
  final ValueNotifier<ViewerPull> pull = ValueNotifier<ViewerPull>(
    ViewerPull.none,
  );

  /// A pinch in on the fitted photo pulls it out (the viewer has a grid).
  bool pullPinch = false;

  /// A one-finger swipe down on the fitted photo pulls it out.
  bool pullDown = false;

  /// A swipe down is tracked and reported but not drawn (the details are
  /// open beside the photo: the swipe closes them, D99 r1 P3-2).
  bool pullQuiet = false;
  ViewerPull _quiet = ViewerPull.none;

  /// A pull was let go, with the fingers' velocity (dp/s).
  void Function(ViewerPull pull, Offset velocity)? onPullEnd;

  /// The pinch's change of scale per second at the last [onPullEnd]
  /// (negative while the fingers closed); 0 for a drag.
  double pullScaleVelocity = 0;

  final AnimationController _pullAnim;
  ViewerPull _pullFrom = ViewerPull.none;

  /// The gesture in progress had two fingers at some point.
  bool _multi = false;

  /// The last end left fingers down (the recognizer restarts the gesture).
  bool _midGesture = false;

  /// Fingers in the gesture at its last start or update.
  int _fingers = 0;
  ViewerTransform _from = ViewerTransform.identity;
  ViewerTransform _to = ViewerTransform.identity;
  Curve _curve = StashTokens.easeEmphasized;

  Size _viewport = Size.zero;
  Size _fit = Size.zero;

  /// With reduced motion every move is instant.
  bool reduceMotion = false;

  // Pinch / pan in progress.
  ViewerTransform _gestureStart = ViewerTransform.identity;
  Offset _gestureFocal = Offset.zero;

  bool get isZoomed => value.isZoomed;
  Size get viewport => _viewport;
  Size get fit => _fit;

  /// The transform for the layout in progress, until the frame ends and
  /// [value] takes it over (see [drawn]).
  ViewerTransform? _pending;
  bool _commitQueued = false;

  /// What the page paints now. A new viewport (rotation, window resize)
  /// is mapped onto the new geometry during layout, so the first frame
  /// at the new size already has it; [value] follows after the frame.
  ViewerTransform get drawn => _pending ?? value;

  /// The same image point stays at the viewport center when the fitted
  /// image changes size from [from] to [to]: the offset scales with it
  /// and the zoom (a multiple of the fit) is kept.
  static ViewerTransform _remap(
    ViewerTransform t,
    Size from,
    Size to,
    Size viewport,
  ) {
    if (!t.isZoomed || from.isEmpty || to.isEmpty) return t;
    final double kx = to.width / from.width;
    final double ky = to.height / from.height;
    return ViewerTransform(
      scale: t.scale,
      offset: ViewerZoom.clampOffset(
        Offset(t.offset.dx * kx, t.offset.dy * ky),
        t.scale,
        to,
        viewport,
      ),
    );
  }

  bool _disposed = false;

  /// Any other write replaces the mapped transform of a layout.
  @override
  set value(ViewerTransform v) {
    _pending = null;
    super.value = v;
  }

  /// The page on screen reports its viewport and the fitted image size.
  /// A new viewport (rotation, window resize) keeps the zoom and the image
  /// point at the center ([drawn] is already mapped for this layout, no
  /// frame at the old geometry); the pan is clamped to the new bounds.
  void layout(Size viewport, Size fit) {
    final bool resized = viewport != _viewport;
    final Size oldFit = _fit;
    final Size oldViewport = _viewport;
    _viewport = viewport;
    _fit = fit;
    final ViewerTransform base = drawn;
    ViewerTransform next = base;
    if (resized && !oldViewport.isEmpty) {
      next = _remap(base, oldFit, fit, viewport);
      if (_anim.isAnimating) {
        // A move in flight goes on, mapped to the new size.
        _from = _remap(_from, oldFit, fit, viewport);
        _to = _remap(_to, oldFit, fit, viewport);
      }
      _gestureStart = _remap(_gestureStart, oldFit, fit, viewport);
      _gestureFocal = Offset(
        _gestureFocal.dx * viewport.width / oldViewport.width,
        _gestureFocal.dy * viewport.height / oldViewport.height,
      );
    } else if (base.isZoomed) {
      next = ViewerTransform(
        scale: base.scale,
        offset: ViewerZoom.clampOffset(base.offset, base.scale, fit, viewport),
      );
    }
    if (next == value && _pending == null) return;
    _pending = next;
    if (_commitQueued) return;
    _commitQueued = true;
    // During layout: [value] changes after this frame.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _commitQueued = false;
      if (_disposed) return;
      final ViewerTransform? p = _pending;
      _pending = null;
      if (p != null) value = p;
    });
  }

  void _onTick() {
    value = ViewerTransform.lerp(_from, _to, _curve.transform(_anim.value));
  }

  void _onPullTick() {
    pull.value = ViewerPull.lerp(
      _pullFrom,
      ViewerPull.none,
      StashTokens.easeSheet.transform(_pullAnim.value),
    );
  }

  /// A pull let go short: the photo springs back to fit (240 ms on the
  /// sheet curve; at once under reduced motion).
  void settlePull() {
    if (!pull.value.active) return;
    if (reduceMotion) {
      clearPull();
      return;
    }
    _pullFrom = pull.value;
    _pullAnim.forward(from: 0);
  }

  /// Drops a pull at once (the viewer took the photo over).
  void clearPull() {
    _quiet = ViewerPull.none;
    _pullAnim.stop();
    pull.value = ViewerPull.none;
  }

  void _animateTo(ViewerTransform target, {Curve? curve}) {
    _anim.stop();
    if (reduceMotion || target == value) {
      value = target;
      return;
    }
    _from = value;
    _to = target;
    _curve = curve ?? StashTokens.easeEmphasized;
    _anim.forward(from: 0);
  }

  /// Back to fit; [animate] false jumps (page change).
  void reset({bool animate = true}) {
    if (animate) {
      _animateTo(ViewerTransform.identity);
    } else {
      _anim.stop();
      value = ViewerTransform.identity;
    }
  }

  /// Zoom buttons and keys: [delta] added around the center.
  void zoomBy(double delta, {bool animate = true}) {
    final ViewerTransform t = ViewerZoom.zoomBy(value, delta, _viewport, _fit);
    animate ? _animateTo(t) : _jump(t);
  }

  /// Arrow keys while zoomed.
  void panBy(Offset delta) =>
      _animateTo(ViewerZoom.panBy(value, delta, _viewport, _fit));

  /// Double tap at [focal]: zoom in there, or back to fit.
  void doubleTap(Offset focal) =>
      _animateTo(ViewerZoom.doubleTap(value, focal, _viewport, _fit));

  void _jump(ViewerTransform t) {
    _anim.stop();
    value = t;
  }

  // ------------------------------------------------------------ gestures

  /// The page reports how many fingers are on it. With none, the gesture
  /// is over for good: a lifted finger that never moved again leaves no end
  /// from the recognizer, and the next touch is a new gesture (its first
  /// swipe down may pull).
  void fingersChanged(int count) {
    if (count == 0) {
      _midGesture = false;
      _fingers = 0;
    }
  }

  void scaleStart(ScaleStartDetails d) {
    _anim.stop();
    _fingers = d.pointerCount;
    // A touch during a spring back: the photo is back at once.
    if (_pullAnim.isAnimating) clearPull();
    _gestureStart = value;
    _gestureFocal = d.localFocalPoint;
    // A finger lifted mid-gesture restarts it: still the same gesture.
    _multi = d.pointerCount >= 2 || _midGesture;
    _midGesture = false;
  }

  /// Pinch zooms around the fingers; one finger pans a zoomed image. A
  /// fitted image ignores one-finger moves (the pager swipes instead).
  void scaleUpdate(ScaleUpdateDetails d) {
    _fingers = d.pointerCount;
    if (d.pointerCount >= 2) _multi = true;
    final ViewerPullKind pulling = pull.value.active
        ? pull.value.kind
        : _quiet.kind;
    if (d.pointerCount >= 2 &&
        pullPinch &&
        !_gestureStart.isZoomed &&
        pulling != ViewerPullKind.drag) {
      if (d.scale < 1) {
        // D99.4a: pinching in below fit pulls the photo toward the grid.
        pull.value = ViewerPull.pinch(
          d.scale,
          d.localFocalPoint - _gestureFocal,
        );
        return;
      }
      if (pulling == ViewerPullKind.pinch) clearPull();
    }
    if (pulling == ViewerPullKind.pinch) return;
    if (d.pointerCount < 2 &&
        pullDown &&
        !_multi &&
        !value.isZoomed &&
        (pulling == ViewerPullKind.drag ||
            d.localFocalPoint.dy - _gestureFocal.dy > 0)) {
      // D99.2: a swipe down on the fitted photo pulls it toward the grid.
      final ViewerPull p = ViewerPull.drag(
        d.localFocalPoint - _gestureFocal,
        _viewport,
      );
      if (pullQuiet || _quiet.active) {
        _quiet = p;
      } else {
        pull.value = p;
      }
      return;
    }
    if (d.pointerCount >= 2) {
      final double s = _gestureStart.scale * d.scale;
      // Zoom around the start focal point, then follow the fingers.
      final ViewerTransform zoomed = ViewerZoom.zoomAt(
        _gestureStart,
        s,
        _gestureFocal,
        _viewport,
        _fit,
      );
      value = ViewerZoom.panBy(
        zoomed,
        d.localFocalPoint - _gestureFocal,
        _viewport,
        _fit,
      );
    } else if (value.isZoomed) {
      value = ViewerZoom.panBy(value, d.focalPointDelta, _viewport, _fit);
    }
  }

  /// A zoomed image keeps gliding a little after a quick pan.
  void scaleEnd(ScaleEndDetails d) {
    _midGesture = d.pointerCount > 0;
    // The end of a pinch (two fingers, one now lifted) reports 1.
    final bool pinchEnd = _fingers >= 2 && d.pointerCount == 1;
    _fingers = d.pointerCount;
    final ViewerPull p = pull.value.active ? pull.value : _quiet;
    if (p.active) {
      // The last finger up ends the pull (a pinch lifting one finger
      // first keeps it). D113.9: the recognizer's end for a two-finger
      // pinch reports pointerCount 1, so waiting for 0 left the pull
      // frozen between the photo and the grid; a pinch settles on the
      // end it gets, a drag still waits for its finger to be up.
      // A third finger lifting leaves two down: the pinch goes on.
      if (p.kind == ViewerPullKind.drag && d.pointerCount > 0) return;
      if (p.kind == ViewerPullKind.pinch && d.pointerCount >= 2) return;
      _quiet = ViewerPull.none;
      pullScaleVelocity = p.kind == ViewerPullKind.pinch ? d.scaleVelocity : 0;
      final void Function(ViewerPull, Offset)? end = onPullEnd;
      if (end == null) {
        settlePull();
      } else {
        end(p, d.velocity.pixelsPerSecond);
      }
      return;
    }
    // A zoomed pinch lifted (one finger still down) glides too: the finger
    // left on the glass starts a new gesture that stops the glide.
    if (!value.isZoomed || (d.pointerCount > 0 && !pinchEnd)) return;
    final Offset v = d.velocity.pixelsPerSecond;
    if (v.distance < kMinFlingVelocity) return;
    const double glideSeconds = 0.2;
    _animateTo(
      ViewerZoom.panBy(value, v * glideSeconds, _viewport, _fit),
      curve: Curves.decelerate,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _anim.dispose();
    _pullAnim.dispose();
    pull.dispose();
    super.dispose();
  }
}
