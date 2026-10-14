/// Player stage: each full double tap seeks one step (D207), accumulating
/// D63 feedback. Single taps during feedback do nothing, even if feedback
/// hides before tap recognition. Afterwards singles toggle controls.
///
/// A scene change in the middle of a run (a skip past the end starts the
/// next scene, D71.6) ends the "+N" but not the run's window (R79, review
/// r2 R1): until the old run would have hidden (800 ms after its last
/// tap, each swallowed tap restarting it like a step would), taps on the
/// video neither seek the new scene nor toggle its controls. The touch
/// state itself lives in `player_stage.dart`; this file has the logic.
part of 'player_stage.dart';

/// What a touch on the video does, decided at its touch-down.
enum _TapStart {
  /// No run is live: a single tap toggles the controls.
  toggle,

  /// The "+N" feedback shows: ignore a leftover single tap.
  ignore,

  /// A run outlived its scene: the tap does nothing (R79).
  absorb,
}

extension _PlayerStageSeek on _PlayerStageState {
  /// Feedback or the scene-change swallow window is live.
  bool get _tapLive => _tapVisible || _tapSwallow;

  _TapStart get _tapStartNow => _tapSwallow
      ? _TapStart.absorb
      : _tapVisible
      ? _TapStart.ignore
      : _TapStart.toggle;

  /// A full double tap seeks one step and accumulates D63 feedback.
  /// Playing hides controls; paused keeps its pause UI (D84.13).
  void _doubleTap(Offset at, double width) {
    if (_tapSwallow || _tapStart == _TapStart.absorb) {
      _armTapTimer();
      return;
    }
    final PlayerService? svc = widget.service;
    if (width <= 0 ||
        svc == null ||
        svc.state.value.status != PlayerStatus.ready) {
      return;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    // D119.1: the outer thirds seek (left third back, right third forward,
    // mirrored in RTL). The middle third is a dead zone: no seek, no
    // feedback, no controls, and the seek run's timer is left alone (keep
    // this return above all of those).
    final bool leadingThird = at.dx < width / 3;
    final bool trailingThird = at.dx > width * 2 / 3;
    if (!leadingThird && !trailingThird) return;
    final bool forward = rtl ? leadingThird : trailingThird;
    final PlayerStageModel m = widget.model;
    final int secs = forward ? m.skipForwardSeconds : m.skipBackSeconds;
    // Playing hides the controls a seek must never show; paused shows them
    // and leaves any scheduled auto-hide alone (the screen only schedules
    // one while playing, so a paused player keeps its pause UI; OC93).
    final bool playing = svc.state.value.playing;
    if (m.controlsVisible == playing) {
      // Paused and hidden: this run reveals the pause controls; they stay
      // tap-through until the run ends (review r4 P2-1).
      if (!playing) _tapRevealed = true;
      widget.actions.toggleControls();
    }
    // A step past the end may start the next scene here (the stage then
    // turns this run into a swallow window in didUpdateWidget).
    widget.actions.seekBy(Duration(seconds: forward ? secs : -secs));
    _setTapState(() {
      // A change of side starts the count again (fork).
      if (_tapForward != forward || !_tapVisible) _tapSeconds = 0;
      _tapForward = forward;
      _tapSeconds += secs;
      _tapVisible = true;
    });
    _armTapTimer();
  }

  /// (Re)starts the 800 ms window of the run: when it runs out the "+N"
  /// hides and any swallowing ends.
  void _armTapTimer() {
    _tapTimer?.cancel();
    _tapTimer = Timer(doubleTapOverlayHide, () {
      if (mounted) {
        _setTapState(() {
          _tapVisible = false;
          _tapSwallow = false;
          _tapRevealed = false;
          _tapSeconds = 0;
        });
      }
    });
  }

  /// Ignore singles from feedback; otherwise toggle controls.
  void _onTap() {
    if (_tapSwallow) {
      _armTapTimer();
      return;
    }
    switch (_tapStart) {
      case _TapStart.absorb:
        return;
      case _TapStart.ignore:
        return;
      case _TapStart.toggle:
        widget.actions.toggleControls();
    }
  }

  /// The stage's scene or service changed (review r1 S2, r2 R1): the "+N"
  /// ends. If a run was live, its window keeps running as a swallow
  /// window (the run's timer is kept and ends it), so leftover taps can't
  /// seek the new scene or toggle its controls; the new scene's first
  /// double-tap works once the window is over. Called from
  /// didUpdateWidget, so no setState.
  void _resetTapFeedback() {
    final bool live = _tapLive;
    _tapVisible = false;
    _tapSeconds = 0;
    _tapSwallow = live;
    if (!live) {
      _tapRevealed = false;
      _tapTimer?.cancel();
      _tapTimer = null;
    }
  }
}
