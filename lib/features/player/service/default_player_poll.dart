part of 'default_player_service.dart';

/// Position poll of server transcodes (MP4/WEBM streams opened at
/// `start=`, whose native position restarts at 0), every
/// [DefaultPlayerService.positionPollInterval].
///
/// R32: while the player is paused (not buffering) and a read found the
/// position unchanged, nothing can change until it plays, buffers or
/// seeks, so the native position is not read again and nothing is
/// published: a paused transcode used to publish an identical snapshot 4
/// times a second (every listener rebuilt, a frame each time) and make a
/// platform call per read, per live player (the Feed keeps 3). A new
/// position in the state (a seek) or playing again resumes the reads.
extension _PositionPoll on DefaultPlayerService {
  Future<void> _pollPosition(BackendPlayer p) async {
    final BackendValue now = p.value;
    final bool still = !now.playing && !now.buffering;
    if (still && _quietAt != null && _quietAt == _state.value.position) {
      return;
    }
    final Duration? raw = await p.rawPosition();
    if (raw == null || _player != p || _disposed) return;
    final Duration pos = _offset + raw;
    final Duration? total = _metadataDuration;
    final BackendValue v = p.value;
    final bool ended =
        total != null &&
        pos >= total - const Duration(milliseconds: 1500) &&
        !v.playing &&
        !v.buffering;
    if (ended && _looping) {
      // The native loop did not apply (a stream opened at `start=`):
      // reopen it at 0 once.
      unawaited(_restartLoop());
      return;
    }
    final PlayerSnapshot before = _state.value;
    final String caption = captionAt(_cues, pos);
    final bool same =
        before.position == pos &&
        before.completed == ended &&
        before.caption == caption;
    _quietAt = same && !v.playing && !v.buffering ? pos : null;
    if (same) return;
    _set(before.copyWith(position: pos, caption: caption, completed: ended));
  }
}
