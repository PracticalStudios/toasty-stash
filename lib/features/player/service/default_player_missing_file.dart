part of 'default_player_service.dart';

/// Tells the rest of the app that the scene's file is gone from the server.
extension _MissingFile on DefaultPlayerService {
  /// Every stream failed to load: asks the server whether the scene's file
  /// is still there. Stash answers the direct stream of a scene whose file
  /// is gone with 404, which the player reports only as "Source error".
  /// The failure then becomes a [MediaFileMissingFailure] so a neutral
  /// notice can name the reason (D123, D132.4: no error screen text here).
  /// Only the failure type changes, and only while [terminal] is still the
  /// one shown.
  Future<void> _explainMissingFile(MediaFailure terminal) async {
    if (terminal is! MediaSourceFailure ||
        terminal is MediaFileMissingFailure) {
      return;
    }
    final MediaRouter r = router;
    final Uri? direct = Uri.tryParse(_directUrl ?? '');
    if (r is! UpstreamStatusRouter || direct == null || !direct.hasScheme) {
      return;
    }
    final int? status = await (r as UpstreamStatusRouter).upstreamStatus(
      direct,
    );
    if (status != 404 || _disposed) return;
    final PlayerSnapshot now = _state.value;
    if (now.status != PlayerStatus.failed ||
        !identical(now.failure, terminal)) {
      return;
    }
    _log.warn('Player: the scene file is missing on the server (HTTP 404)');
    _set(
      now.copyWith(
        failure: MediaFileMissingFailure(terminal.message, terminal.cause),
      ),
    );
  }
}
