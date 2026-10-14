part of 'player_screen.dart';

/// Player screen: keyboard / D-pad handling.
extension _PlayerScreenKeys on _PlayerScreenState {
  /// Keyboard / D-pad (tablet bonus; fork `PlaybackKeyHandler`):
  /// * controls hidden: Left / Right skip with the indicator, Enter shows
  ///   the controls, Up / Down show the controls;
  /// * controls shown: arrows move focus between the controls;
  /// * any time: media keys, Space / K play-pause, J / L skip, C captions,
  ///   F fullscreen, M mute, 0-9 jump to 0-90 %, Home / End start / end,
  ///   Shift+N / Shift+P next / previous, Esc = back (YouTube keyboard
  ///   shortcuts, owner finding O-F10).
  KeyEventResult _onKey(FocusNode root, KeyEvent e, UpNextState upNext) {
    final bool repeat = e is KeyRepeatEvent;
    if (e is! KeyDownEvent && !repeat) return KeyEventResult.ignored;
    final LogicalKeyboardKey k = e.logicalKey;
    if (_resumeAsk != null) {
      // Resume prompt shown: its buttons take the keys (focus moves with
      // the arrows); Esc closes the player.
      if (k != LogicalKeyboardKey.escape || repeat) {
        return KeyEventResult.ignored;
      }
      _back();
      return KeyEventResult.handled;
    }
    final bool shift = HardwareKeyboard.instance.isShiftPressed;
    final bool onRoot = FocusManager.instance.primaryFocus == root;
    final bool hidden = !_controlsVisible;
    if (hidden &&
        (k == LogicalKeyboardKey.arrowLeft ||
            k == LogicalKeyboardKey.arrowRight)) {
      _skipWithIndicator(k == LogicalKeyboardKey.arrowRight);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.keyJ ||
        k == LogicalKeyboardKey.mediaRewind ||
        k == LogicalKeyboardKey.mediaSkipBackward) {
      _skipWithIndicator(false);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.keyL ||
        k == LogicalKeyboardKey.mediaFastForward ||
        k == LogicalKeyboardKey.mediaSkipForward) {
      _skipWithIndicator(true);
      return KeyEventResult.handled;
    }
    if (repeat) return KeyEventResult.ignored;
    if (hidden &&
        (k == LogicalKeyboardKey.enter ||
            k == LogicalKeyboardKey.select ||
            k == LogicalKeyboardKey.arrowUp ||
            k == LogicalKeyboardKey.arrowDown)) {
      _showControls();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.space) {
      if (!onRoot && !hidden) return KeyEventResult.ignored;
      _togglePlay();
    } else if (k == LogicalKeyboardKey.keyK ||
        k == LogicalKeyboardKey.mediaPlayPause) {
      _togglePlay();
    } else if (k == LogicalKeyboardKey.mediaPlay) {
      unawaited(_service?.play());
    } else if (k == LogicalKeyboardKey.mediaPause) {
      unawaited(_service?.pause());
      _showControls(schedule: false);
    } else if (k == LogicalKeyboardKey.keyC) {
      _pickCaptions();
    } else if (k == LogicalKeyboardKey.keyF) {
      _toggleFullscreen();
    } else if (k == LogicalKeyboardKey.keyM) {
      _toggleMute();
    } else if (_digit(k) case final int d) {
      _jumpToPercent(d * 10);
    } else if (k == LogicalKeyboardKey.home) {
      _jumpToPercent(0);
    } else if (k == LogicalKeyboardKey.end) {
      _jumpToPercent(100);
    } else if (k == LogicalKeyboardKey.mediaTrackNext ||
        (shift && k == LogicalKeyboardKey.keyN)) {
      if (upNext.hasNext) _next();
    } else if (k == LogicalKeyboardKey.mediaTrackPrevious ||
        (shift && k == LogicalKeyboardKey.keyP)) {
      _previousOrRestart();
    } else if (k == LogicalKeyboardKey.escape) {
      _back();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }
}

const List<LogicalKeyboardKey> _digitKeys = <LogicalKeyboardKey>[
  LogicalKeyboardKey.digit0,
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

const List<LogicalKeyboardKey> _numpadKeys = <LogicalKeyboardKey>[
  LogicalKeyboardKey.numpad0,
  LogicalKeyboardKey.numpad1,
  LogicalKeyboardKey.numpad2,
  LogicalKeyboardKey.numpad3,
  LogicalKeyboardKey.numpad4,
  LogicalKeyboardKey.numpad5,
  LogicalKeyboardKey.numpad6,
  LogicalKeyboardKey.numpad7,
  LogicalKeyboardKey.numpad8,
  LogicalKeyboardKey.numpad9,
];

/// 0-9 for a digit key (top row or number pad), else null.
int? _digit(LogicalKeyboardKey k) {
  final int top = _digitKeys.indexOf(k);
  if (top >= 0) return top;
  final int pad = _numpadKeys.indexOf(k);
  return pad >= 0 ? pad : null;
}

extension _PlayerScreenJump on _PlayerScreenState {
  /// YouTube 0-9: jump to that share of the scene.
  void _jumpToPercent(int percent) {
    final PlayerService? svc = _service;
    if (svc == null || svc.state.value.status != PlayerStatus.ready) return;
    final Duration total = svc.state.value.duration > Duration.zero
        ? svc.state.value.duration
        : _durationHint;
    if (total <= Duration.zero) return;
    _seekTo(total * (percent / 100));
    if (_controlsVisible) _scheduleHide();
  }
}
