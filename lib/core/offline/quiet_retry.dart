import 'dart:async';

import 'connectivity.dart';

/// Quiet background reconnect (D57.7–8): while the server can't be
/// reached, one cheap request is sent after a growing pause (3 s, 6 s,
/// 12 s, 24 s, 48 s, then every 60 s). Its outcome goes through the
/// session's [ConnectivityTracker], so the first answer flips the state
/// back to online and every screen's reconnect hook reloads what it shows.
/// Nothing is shown to the user while this runs.
///
/// Cost: one timer while offline and one small request per attempt; no
/// work at all while online.
class QuietRetry {
  QuietRetry(
    this._tracker, {
    required this.probe,
    this.backoff = defaultBackoff,
  }) {
    _sub = _tracker.changes.listen(_onChange);
    if (!_tracker.isOnline) _schedule();
  }

  /// Pauses between attempts; the last one repeats.
  static const List<Duration> defaultBackoff = <Duration>[
    Duration(seconds: 3),
    Duration(seconds: 6),
    Duration(seconds: 12),
    Duration(seconds: 24),
    Duration(seconds: 48),
    Duration(seconds: 60),
  ];

  final ConnectivityTracker _tracker;

  /// The cheap request; its outcome must go through the tracker.
  final Future<void> Function() probe;

  /// Pauses between attempts; the last one repeats.
  final List<Duration> backoff;

  /// The pause after [nudge], so a burst of signals sends one request.
  static const Duration nudgePause = Duration(seconds: 1);
  bool _nudged = false;
  bool _again = false;
  late final StreamSubscription<ConnectivityState> _sub;
  Timer? _timer;
  int _attempt = 0;
  bool _probing = false;
  bool _disposed = false;

  /// Attempts sent since the server was last reached (for tests).
  int get attempts => _attempt;

  /// A retry is waiting to fire.
  bool get pending => _timer?.isActive ?? false;

  /// The connection may be back (the app resumed, the network changed):
  /// tries after [nudgePause] instead of the pending wait, and the pauses
  /// start over. While an attempt is in flight, one more follows it if it
  /// fails. Nothing while online.
  void nudge() {
    if (_disposed || _tracker.isOnline) return;
    _attempt = 0;
    if (_probing) {
      _again = true;
      return;
    }
    if (_nudged && pending) return;
    _nudged = true;
    _timer?.cancel();
    _timer = Timer(nudgePause, _fire);
  }

  void _onChange(ConnectivityState s) {
    switch (s) {
      case ConnectivityState.online:
        _timer?.cancel();
        _timer = null;
        _attempt = 0;
        _nudged = false;
        _again = false;
      case ConnectivityState.offline:
        _schedule();
      case ConnectivityState.reconnecting:
        break;
    }
  }

  void _schedule() {
    if (_disposed || _probing || pending) return;
    final Duration wait = backoff[_attempt.clamp(0, backoff.length - 1)];
    _timer = Timer(wait, _fire);
  }

  Future<void> _fire() async {
    _timer = null;
    _nudged = false;
    if (_disposed || _tracker.isOnline) return;
    _attempt++;
    _probing = true;
    try {
      await probe();
    } catch (_) {
      // The tracker already recorded the outcome; a throw only means the
      // attempt was abandoned.
    } finally {
      _probing = false;
    }
    final bool again = _again;
    _again = false;
    if (_disposed || _tracker.isOnline) return;
    if (again) {
      nudge();
    } else {
      _schedule();
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    unawaited(_sub.cancel());
  }
}
