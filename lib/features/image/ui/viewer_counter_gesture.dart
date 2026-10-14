part of 'viewer_counter.dart';

/// The line's gesture state machine: the drag, tap, fling and growth
/// helpers that drive [_ViewerCounterState]. Split out of
/// viewer_counter.dart to keep each file short; every behaviour (and every
/// key) is unchanged.
extension _ViewerCounterGesture on _ViewerCounterState {
  /// F7: the viewer changed image under a finger that is still down.
  void _reanchor() {
    final double at = widget.index.toDouble();
    _slide.stop();
    _cFrom = _cTo = at;
    _from = at;
    _g = 0;
    _tapIndex = null;
    if (_dragging) {
      _tickIndex = widget.index;
      // The photo layer follows: it shows the image the strip is on.
      if (_scrubbing) widget.onScrub?.call(widget.index);
    }
  }

  /// Slides the resting centre from [from] to image [to] (at once under
  /// reduced motion).
  void _slideTo(double from, int to) {
    _cFrom = from;
    _cTo = to.toDouble();
    if (_reduced) {
      _slide.value = 1;
      _slide.stop();
    } else {
      _slide.forward(from: 0);
    }
  }

  /// Stops the resting centre where it is now (a touch caught it).
  void _freeze() {
    final double c = _center;
    _slide.stop();
    _cFrom = _cTo = c;
  }

  /// G2a: grow taller after [ViewerCounter.growDelay].
  void _press() {
    if (_reduced) return _setT(1);
    _pressing = true;
    _gFrom = _tc;
    _gDur = ViewerCounter.grow * (1 - _tc);
    if (_gDur < const Duration(milliseconds: 1)) {
      _gDur = const Duration(milliseconds: 1);
    }
    _grow.duration = ViewerCounter.growDelay + _gDur;
    _grow.forward(from: 0);
  }

  /// Shrinks back with the release's slide.
  void _shrink() {
    if (_reduced) return _setT(0);
    _pressing = false;
    _gT1 = _t;
    _grow.duration = ViewerCounter.slide;
    _grow.forward(from: 0);
  }

  void _setT(double t) {
    _grow.stop();
    _tc = _t = t;
    _repaint();
  }

  void _onGrowTick() {
    final double v = _grow.value;
    if (_pressing) {
      final double total = (ViewerCounter.growDelay + _gDur).inMicroseconds
          .toDouble();
      final double p =
          ((v * total - ViewerCounter.growDelay.inMicroseconds) /
                  _gDur.inMicroseconds)
              .clamp(0.0, 1.0);
      _tc = _gFrom + (1 - _gFrom) * p;
      _t = ViewerCounter.growCurve.transform(_tc);
    } else {
      _t = _gT1 * (1 - ViewerCounter.slideCurve.transform(v));
      _tc = _t;
    }
    // A drag's selection is counted in slots; the slot never changes
    // (G2a), so only the drawing needs the new height.
    _repaint();
  }

  /// D82.4: a light selection tick per image passed, at most one per
  /// [ViewerCounter.tickGap] (frame clock, so tests can drive it). D89
  /// G1: the viewer hears each new image to show.
  void _tick() {
    final int at = _selected;
    if (at == _tickIndex) return;
    _tickIndex = at;
    _scrubbing = true;
    widget.onScrub?.call(at);
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    if (now - _tickAt < ViewerCounter.tickGap) return;
    _tickAt = now;
    StashHaptics.selection();
  }

  int _hitIndex(double globalX) {
    final double off = (globalX - _axis) / _slot;
    return (_drawCenter + (_rtl ? -off : off)).round().clamp(0, _last);
  }

  /// Pointer down: catches a coasting strip, or notes the image under the
  /// finger for a tap. Either way the strip is held where it is and
  /// follows the finger from here, and the line starts to grow.
  void _down(double globalX) {
    if (!_interactive) return;
    if (_fling.isAnimating) {
      final double? p = _pos;
      _fling.stop();
      _caught = true;
      _from = p ?? _drawCenter;
    } else {
      _caught = false;
      _dragging = false;
      _tapIndex = _hitIndex(globalX);
      _from = _drawCenter;
    }
    _freeze();
    _update(() {
      _g = 0;
      _held = true;
    });
    _press();
  }

  /// The finger's raw moves before the drag is recognised (inside the
  /// slop) move the strip with it too, so it follows from touch-down.
  void _pointerMove(PointerMoveEvent e) {
    if (!_held || _dragging || e.pointer != _pointer) return;
    _update(() => _g += _rtl ? e.delta.dx : -e.delta.dx);
  }

  /// The band's pointer went up or was cancelled: if neither the tap nor
  /// the drag took the gesture (another gesture won), the line settles.
  void _pointerEnd(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    scheduleMicrotask(() {
      if (mounted && _held && !_dragging && !_fling.isAnimating) {
        _settle(_idx);
      }
    });
  }

  void _tapUp() {
    if (!_held) return;
    final int? at = _tapIndex;
    _tapIndex = null;
    if (_caught) return _commit();
    _settle(_interactive && at != null ? at : _idx);
  }

  /// Lost to the drag (or to another gesture).
  void _tapCancel() => _tapIndex = null;

  void _dragStart() {
    if (!_interactive || !_held) return;
    _tapIndex = null;
    _caught = false;
    // The pointer was followed since touch-down ([_pointerMove]); the
    // drag's first update brings all of that travel again, so start over.
    _update(() {
      _dragging = true;
      _g = 0;
    });
    _tickIndex ??= _idx;
  }

  /// G3a: the strip moves 1:1 with the finger; travel to the left selects
  /// later images, as paging them does (in RTL travel to the right does).
  void _dragUpdate(double dx) {
    if (!_interactive || !_dragging) return;
    _update(() => _g += _rtl ? dx : -dx);
    _tick();
  }

  /// A slow release selects the image in the middle; a fast one coasts
  /// on, slowing like a scroll (reduced motion: straight to where it
  /// would stop). A coast that reaches an end stops there.
  void _dragEnd(double velocity) {
    if (!_interactive || !_dragging) return _settle(_idx);
    if (velocity.abs() < ViewerCounter.minFlingVelocity) return _commit();
    final double s = _slot;
    final FrictionSimulation sim = FrictionSimulation(
      ViewerCounter.flingDrag,
      _g,
      // A left fling (negative velocity) carries on forward; in RTL a
      // right fling does.
      _rtl ? velocity : -velocity,
      tolerance: Tolerance(velocity: ViewerCounter.flingStopVelocity * s),
    );
    if (_reduced) {
      final double raw = _from + sim.finalX / s;
      _g = (raw.clamp(0.0, _last.toDouble()) - _from) * s;
      return _commit();
    }
    _fling.value = _g;
    unawaited(_fling.animateWith(sim));
  }

  void _onFlingTick() {
    if (!_dragging || !mounted || !_fling.isAnimating) return;
    final double s = _slot;
    final double raw = _from + _fling.value / s;
    if (raw <= 0 || raw >= _last) {
      _g = (raw.clamp(0.0, _last.toDouble()) - _from) * s;
      _fling.stop();
      return _commit();
    }
    _update(() => _g = _fling.value);
    _tick();
  }

  void _onFlingStatus(AnimationStatus s) {
    if (s != AnimationStatus.completed || !_dragging || !mounted) return;
    // F6: the frame the coast ends on notifies [_onFlingTick] after the
    // controller stopped animating, which drops it; take its position here
    // so the commit rounds the real end, not the frame before.
    _g = _fling.value;
    _commit();
  }

  /// Selects the in-flight image (the one in the middle).
  void _commit() {
    final double? p = _pos;
    _settle(p == null ? _idx : p.round().clamp(0, _last));
  }

  /// The gesture ended on image [at]: the strip slides from where it is
  /// drawn to [at] (springing back from past an end), the line shrinks in
  /// step, and the viewer goes there. G1: the photo shows [at] (a tap's
  /// image, or a coast's end past the last image it showed), then lets
  /// it go.
  void _settle(int at) {
    final double c0 = _drawCenter;
    _fling.stop();
    final int prev = _idx;
    final int? shown = _tickIndex;
    _update(() {
      _held = false;
      _dragging = false;
      _caught = false;
      _tapIndex = null;
      if (at != prev) _scrub = at;
    });
    _tickIndex = null;
    _slideTo(c0, at);
    _shrink();
    if (at != prev) {
      if (shown != at) {
        _scrubbing = true;
        widget.onScrub?.call(at);
      }
      widget.onSeek?.call(at);
      _reconcile(at);
    }
    _endScrub();
  }

  /// A gesture given up without a choice (the viewer changed image under
  /// it): no seek, the line shrinks.
  void _abandon() {
    _fling.stop();
    _update(() {
      _held = false;
      _dragging = false;
      _caught = false;
      _tapIndex = null;
    });
    _tickIndex = null;
    _shrink();
    _endScrub();
  }

  /// F8: a seek to [at] the viewer skipped (its pager had nothing to move)
  /// must not leave the pill on an image the viewer never reached. Once the
  /// frame that would show the new image has been built, a choice still
  /// pending (the viewer's index is not [at]) is dropped and the strip
  /// slides back to where the viewer is.
  void _reconcile(int at) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scrub != at || widget.index == at) return;
      final double c0 = _drawCenter;
      _update(() => _scrub = null);
      _slideTo(c0, widget.index);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _endScrub() {
    if (!_scrubbing) return;
    _scrubbing = false;
    widget.onScrub?.call(null);
  }

  /// The drag lost to the tap (a caught strip then settles there) or was
  /// cancelled. A plain touch is left to the tap or to [_pointerEnd].
  void _dragCancel() {
    if (!_held) return;
    if (_caught) return _commit();
    if (_dragging) _settle(_idx);
  }

  void _nudge(int delta) {
    if (!_interactive) return;
    final int target = (widget.index + delta).clamp(0, _last);
    if (target == widget.index) return;
    final double c0 = _drawCenter;
    _update(() => _scrub = target);
    _slideTo(c0, target);
    widget.onSeek!(target);
    _reconcile(target);
  }
}
