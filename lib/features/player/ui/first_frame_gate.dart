/// Poster until the first rendered frame (D71.5): tells when a player's
/// surface really shows a picture, so the poster laid over it may go.
///
/// "Ready" alone is too early. The native player reports ready once it is
/// prepared; the Flutter texture receives that frame one or more vsyncs
/// later, and until then the surface is its black backdrop. An open at a
/// start point (a Feed card's preview position) is also still buffering
/// the seek. Crossfading the poster out at "ready" showed those black
/// frames (the "black screen stutters" of the owner's report).
///
/// A service that reports [PlayerSnapshot.firstFrame] (the app's
/// `DefaultPlayerService`, see `first_frame_signal.dart`) decides alone:
/// the gate opens when it says a real picture is on the output, and not
/// before, however long that takes (blips level 1; D150: the poster
/// simply stays). For a service without that signal (simple test fakes)
/// the gate keeps its own estimate: it opens when the player is ready
/// with a video size and not buffering, and then either its position
/// moves or it stays so for [settle]. A new native player (a stream
/// switch, a reopen) closes it
/// again, so the poster covers that switch too. A player whose picture
/// is already on screen elsewhere ([markShowing]: the Feed card's player
/// handed to the full player) opens it at once.
///
/// Cost: O(1) per snapshot, one timer at most.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../service/player_types.dart';

class FirstFrameGate extends ChangeNotifier {
  FirstFrameGate({this.settle = defaultSettle});

  /// How long a ready, not buffering player must stay so before its first
  /// frame counts as shown when its position does not move (≈ 9 frames at
  /// 60 Hz: the texture has had several vsyncs to receive it).
  static const Duration defaultSettle = Duration(milliseconds: 150);

  final Duration settle;

  bool _open = false;
  int _instance = 0;
  int _init = 0;
  Duration? _readyAt;
  Timer? _timer;
  bool _disposed = false;

  /// The surface shows a picture: the poster may fade out.
  bool get open => _open;

  /// Native players whose texture is drawing a picture on another surface
  /// now (by service: the instance id), see [markShowing].
  static final Expando<int> _showing = Expando<int>('first-frame-showing');

  /// [service]'s current native player has a picture on screen and is
  /// moving to another surface (a Feed card's player handed to the full
  /// player and back, D71.5): a gate that [attach]es to it opens at once.
  static void markShowing(Object service, PlayerSnapshot now) {
    if (now.instanceId != 0) _showing[service] = now.instanceId;
  }

  /// Starts following [service], whose snapshot is [s] now. A player
  /// [markShowing] marked (same native player, ready) opens the gate at
  /// once; any other starts closed.
  void attach(PlayerSnapshot s, {Object? service}) {
    if (_disposed) return;
    _instance = s.instanceId;
    _init = s.initCount;
    _readyAt = null;
    _timer?.cancel();
    _timer = null;
    final bool showing =
        service != null &&
        _readyFor(s) &&
        _showing[service] == s.instanceId;
    if (showing) {
      _set(true);
    } else {
      _set(false);
      update(s);
    }
  }

  static bool _readyFor(PlayerSnapshot s) =>
      s.instanceId != 0 &&
      s.status == PlayerStatus.ready &&
      !s.size.isEmpty &&
      !s.buffering;

  /// Feeds one player snapshot (call on every change).
  void update(PlayerSnapshot s) {
    if (_disposed) return;
    if (s.instanceId != _instance || s.initCount != _init) {
      _instance = s.instanceId;
      _init = s.initCount;
      _readyAt = null;
      _timer?.cancel();
      _timer = null;
      _set(false);
    }
    final bool? frame = s.firstFrame;
    if (frame != null) {
      _readyAt = null;
      _timer?.cancel();
      _timer = null;
      final bool reopening =
          s.status == PlayerStatus.idle || s.status == PlayerStatus.opening;
      // false from a player marked showing ([markShowing]) leaves the
      // gate open: that picture is already on screen.
      if (reopening) {
        _set(false);
      } else if (frame) {
        _set(true);
      }
      return;
    }
    if (_open) {
      // A reopen of the same native player (idle / opening again).
      if (s.status == PlayerStatus.idle || s.status == PlayerStatus.opening) {
        _set(false);
      }
      return;
    }
    if (!_readyFor(s)) {
      _readyAt = null;
      _timer?.cancel();
      _timer = null;
      return;
    }
    final Duration? at = _readyAt;
    if (at == null) {
      _readyAt = s.position;
      _timer = Timer(settle, () => _set(true));
      return;
    }
    if (s.position != at) {
      _timer?.cancel();
      _timer = null;
      _set(true);
    }
  }

  void _set(bool open) {
    if (_disposed || open == _open) return;
    _open = open;
    if (open) {
      _timer?.cancel();
      _timer = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
