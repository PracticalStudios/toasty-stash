part of 'default_player_service.dart';

/// Play intent of [DefaultPlayerService] (D84.13 device bug, 2026-09-28):
/// [PlayerSnapshot.playing] is the user's play state, not "frames are
/// advancing right now".
///
/// Why: ExoPlayer (through video_player 2.14, `onIsPlayingChanged`)
/// reports `isPlaying` false whenever it rebuffers: after every seek, and
/// on a slow network or decoder at any time. The app read that as a
/// pause: the player screen showed the controls with the dim scrim and no
/// auto-hide, the centre button turned into Play, and a double-tap skip
/// took its paused-video branch; the owner's next tap then landed on the
/// revealed centre button and really paused. The fake backend of the host
/// tests never reported that flip, so only the real player showed it.
///
/// The owner's Kotlin fork has no such flip: its Play/Pause button follows
/// ExoPlayer's `playWhenReady` (`shouldShowPlayButton`), so a buffering
/// player keeps showing Pause, and its controls never open on their own
/// when playback stalls. video_player does not expose `playWhenReady`, so
/// the service keeps the intent itself:
/// * it becomes true when the native player plays, and false on [pause],
///   [stop], a new open, dispose, the end of the source and an error;
/// * while it is true, a native "not playing" (buffering, or a seek reopen
///   still preparing) keeps [PlayerSnapshot.playing] true;
/// * a native player seen neither playing nor buffering on two checks
///   [DefaultPlayerService.playIntentCheck] apart has really stopped
///   (e.g. audio focus lost): the intent ends and the snapshot says
///   paused within about a second.
/// O(1) memory; one periodic timer only while the native player is not
/// playing against the intent.
extension _PlayIntent on DefaultPlayerService {
  /// [v]'s playing flag as the app sees it (see the extension doc).
  bool _playingOf(BackendValue v) {
    if (v.playing) {
      _playIntent = true;
      _stopIntentCheck();
      return true;
    }
    if (v.completed || v.error != null) _endPlayIntent();
    if (!_playIntent) return false;
    _startIntentCheck();
    return true;
  }

  /// Paused on purpose: the next native "not playing" is a pause.
  void _endPlayIntent() {
    _playIntent = false;
    _stopIntentCheck();
  }

  void _startIntentCheck() {
    if (_intentTimer != null) return;
    _intentIdle = 0;
    _intentTimer = Timer.periodic(
      DefaultPlayerService.playIntentCheck,
      (_) => _checkPlayIntent(),
    );
  }

  void _stopIntentCheck() {
    _intentIdle = 0;
    _intentTimer?.cancel();
    _intentTimer = null;
  }

  void _checkPlayIntent() {
    final BackendPlayer? p = _player;
    if (!_playIntent || _disposed) {
      _stopIntentCheck();
      return;
    }
    // A seek reopen (server transcode) is still preparing its player.
    if (_seeking != null || p == null) return;
    final BackendValue v = p.value;
    if (v.playing) {
      _stopIntentCheck();
      return;
    }
    if (v.buffering) {
      _intentIdle = 0;
      return;
    }
    if (++_intentIdle < 2) return;
    // Neither playing nor buffering for a while: a real stop.
    _endPlayIntent();
    if (_state.value.playing) _set(_state.value.copyWith(playing: false));
  }
}
