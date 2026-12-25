/// D263: the Reels controls leave while a reel is watched. Only the state
/// and the count live here; the screen draws the fades.
///
/// Sound, Sort by and Filter ("tools") and title, names, Save and Like
/// ("info") leave together after [ReelsAutoHide.delay] of playing. A tap,
/// a pause or a key brings both back; a new reel brings back the info. The
/// progress line never leaves.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// What the count does on a tick.
enum ReelsCount {
  /// The reel is playing with nothing in the way.
  run,

  /// Loading, buffering or paused: the count stands still.
  wait,

  /// A window, a hold or a drag: the count starts again after it.
  restart,
}

class ReelsAutoHide extends ChangeNotifier {
  ReelsAutoHide({required this.watching});

  /// Playing time before the controls leave.
  static const Duration delay = Duration(seconds: 3);
  static const Duration _tick = Duration(milliseconds: 100);

  /// The fade of the controls leaving on their own.
  static const Duration fadeOut = Duration(milliseconds: 400);

  /// Read on every tick and [poke].
  final ReelsCount Function() watching;

  bool _enabled = false;
  bool _active = false;
  bool _toolsHidden = false;
  bool _infoHidden = false;
  int _ticks = 0;
  Timer? _timer;

  /// Fingers on a control; the count waits while there is one.
  final Set<int> _touches = <int>{};

  bool get toolsHidden => _toolsHidden;
  bool get infoHidden => _infoHidden;

  /// The setting is on. Off shows everything.
  set enabled(bool on) {
    if (on == _enabled) return;
    _enabled = on;
    final bool back = !on && (_toolsHidden || _infoHidden);
    if (!on) _toolsHidden = _infoHidden = false;
    _restart();
    if (back) notifyListeners();
  }

  /// The Reels screen is in view. Coming back shows everything.
  set active(bool on) {
    if (on == _active) return;
    _active = on;
    _toolsHidden = _infoHidden = false;
    _restart();
  }

  /// A tap, a pause or a key: everything comes back, the count starts
  /// again.
  void revealAll() => _reveal(tools: true);

  /// A new reel: its title, names, Save and Like come back.
  void revealInfo() => _reveal(tools: false);

  void _reveal({required bool tools}) {
    final bool changed = _infoHidden || (tools && _toolsHidden);
    _infoHidden = false;
    if (tools) _toolsHidden = false;
    _restart();
    if (changed) notifyListeners();
  }

  /// A finger went down on a control.
  void touch(PointerDownEvent down) {
    final int pointer = down.pointer;
    if (!_touches.add(pointer)) return;
    void route(PointerEvent e) {
      if (e is! PointerUpEvent && e is! PointerCancelEvent) return;
      _touches.remove(pointer);
      GestureBinding.instance.pointerRouter.removeRoute(pointer, route);
    }

    GestureBinding.instance.pointerRouter.addRoute(pointer, route);
  }

  bool get _wanted => _enabled && _active && !(_toolsHidden && _infoHidden);

  void _restart() {
    _ticks = 0;
    _stop();
    if (_wanted) _timer = Timer.periodic(_tick, _onTick);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// The reel changed in some way (the runtime notified): counting goes on
  /// if it plays. No timer runs while it does not.
  void poke() {
    if (!_wanted) return;
    switch (watching()) {
      case ReelsCount.restart:
        _ticks = 0;
        _stop();
      case ReelsCount.wait:
        _stop();
      case ReelsCount.run:
        _timer ??= Timer.periodic(_tick, _onTick);
    }
  }

  void _onTick(Timer _) {
    switch (watching()) {
      case ReelsCount.restart:
        _ticks = 0;
        _stop();
      case ReelsCount.wait:
        _stop();
      case ReelsCount.run:
        if (_touches.isNotEmpty) return;
        if (++_ticks < delay.inMilliseconds ~/ _tick.inMilliseconds) return;
        _stop();
        _toolsHidden = _infoHidden = true;
        notifyListeners();
    }
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
