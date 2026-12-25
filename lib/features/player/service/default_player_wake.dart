part of 'default_player_service.dart';

/// The screen stays on while this player really plays a video someone is
/// watching: the Watch page, the mini player and Reels muted or not, any
/// other player only with sound (muted previews never), the same rule as
/// [VideoActivity.counts]. Paused, ended, failed, stopped or disposed
/// lets the screen sleep at once; a video that only loads keeps it on for
/// [DefaultPlayerService.awakeStallLimit] at most.
extension _ScreenOn on DefaultPlayerService {
  void _syncWake() {
    if (wake == null) return;
    final PlayerSnapshot s = _state.value;
    final bool on =
        s.playing &&
        !s.completed &&
        s.status != PlayerStatus.failed &&
        s.status != PlayerStatus.stopped &&
        VideoActivity.shared.counts(this, _volume);
    if (!on) {
      _setAwake(false);
    } else if (s.status == PlayerStatus.ready && !s.buffering) {
      _awakeStall?.cancel();
      _awakeStall = null;
      _setAwake(true);
    } else if (_awake) {
      _awakeStall ??= Timer(
        DefaultPlayerService.awakeStallLimit,
        () => _setAwake(false),
      );
    }
  }

  void _setAwake(bool on) {
    if (!on) {
      _awakeStall?.cancel();
      _awakeStall = null;
    }
    if (on == _awake) return;
    _awake = on;
    unawaited(wake?.keepOn(on) ?? Future<void>.value());
  }
}
