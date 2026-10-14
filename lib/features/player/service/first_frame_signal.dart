/// [PlayerSnapshot.firstFrame] for `DefaultPlayerService`: the best
/// "a real picture is on the output" signal the pinned video_player can
/// give (blips level 1, rule "reveal video only on a real first frame").
///
/// What the plugin offers. video_player_android 2.12.2 has no
/// rendered-first-frame event: "initialized" comes from ExoPlayer's
/// READY state, and the Flutter `Texture` has no frame callback. What is
/// left, strongest first:
///
/// * **Position advance while playing.** ExoPlayer starts its playback
///   clock only once every renderer is ready, and its video renderer
///   releases frames to the output surface from then on, so a position
///   that moved past the one seen at "ready" means frames are flowing.
///   Only a step of at most [FirstFrameSignal.maxStep] counts: a jump
///   (backwards, or a seek before the first frame, whose target is
///   published before the player buffers) moves the start point instead.
///   A forward seek shorter than that still counts (early, never late).
///   It is seen late, not early: the controller reports position every
///   100 ms (direct files) and the service polls transcodes every 250 ms.
/// * **Ready, sized and still for [settle]** (a paused open, e.g. a Feed
///   card's preview position): ExoPlayer renders the first frame of a
///   prepared, paused source on its own; the texture has had about nine
///   vsyncs to receive it. This one stays an estimate.
///
/// Limits (level 2, on a device, measures them): the Flutter-visible
/// frame lags the native one by at least one vsync; a surface the engine
/// recreates under the same native player (background and resume) is not
/// seen, the flag stays true; a playing source whose position never moves
/// keeps the cover on (D150: the loading look, no failure UI).
///
/// Cost: O(1) per snapshot, one timer at most.
library;

import 'dart:async';

import 'player_types.dart';

class FirstFrameSignal {
  FirstFrameSignal({required this.onSettled, this.settle = defaultSettle});

  /// How long a ready, sized, not buffering and paused player must stay
  /// so before its first frame counts as shown (≈ 9 frames at 60 Hz).
  static const Duration defaultSettle = Duration(milliseconds: 150);

  final Duration settle;

  /// Called when [settle] elapsed: publish `apply(current)` again.
  final void Function() onSettled;

  bool _shown = false;
  int _instance = 0;
  int _init = 0;

  /// Position at the first snapshot that was ready, sized, not buffering
  /// and playing (null: none yet since the last reset).
  Duration? _playingFrom;
  Timer? _timer;
  bool _settled = false;

  /// [s] with [PlayerSnapshot.firstFrame] set.
  PlayerSnapshot apply(PlayerSnapshot s) {
    if (s.instanceId != _instance || s.initCount != _init) {
      _instance = s.instanceId;
      _init = s.initCount;
      _reset();
    }
    final bool closed =
        s.instanceId == 0 ||
        s.status == PlayerStatus.idle ||
        s.status == PlayerStatus.opening ||
        s.status == PlayerStatus.stopped ||
        s.status == PlayerStatus.disposed;
    if (closed) {
      _reset();
      return s.firstFrame == false ? s : s.copyWith(firstFrame: false);
    }
    if (!_shown) _watch(s);
    return s.firstFrame == _shown ? s : s.copyWith(firstFrame: _shown);
  }

  void _watch(PlayerSnapshot s) {
    final bool candidate =
        s.status == PlayerStatus.ready && !s.size.isEmpty && !s.buffering;
    if (!candidate) {
      _playingFrom = null;
      _cancel();
      return;
    }
    if (s.playing) {
      _cancel();
      final Duration? from = _playingFrom;
      if (from == null || _jumped(from, s.position)) {
        // A seek (the target is published before the player buffers) or
        // any other jump is not playback: follow on from there.
        _playingFrom = s.position;
      } else if (s.position != from) {
        _shown = true;
      }
      return;
    }
    _playingFrom = null;
    if (_settled) {
      _shown = true;
      return;
    }
    _timer ??= Timer(settle, () {
      _timer = null;
      _settled = true;
      onSettled();
    });
  }

  /// Larger than any step between two published positions of a playing
  /// source (100 ms controller ticks, 250 ms transcode polls, a late tick).
  static const Duration maxStep = Duration(seconds: 1);

  /// [to] is not playback progress from [from]: backwards, or forward by
  /// more than [maxStep].
  static bool _jumped(Duration from, Duration to) =>
      to < from || to - from > maxStep;

  void _cancel() {
    _timer?.cancel();
    _timer = null;
    _settled = false;
  }

  void _reset() {
    _shown = false;
    _playingFrom = null;
    _cancel();
  }

  void dispose() => _cancel();
}
