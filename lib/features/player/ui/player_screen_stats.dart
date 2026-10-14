part of 'player_screen.dart';

/// Player screen: "Stats for nerds" (YouTube): what plays (always the
/// original file, D193), source and shown resolution, speed, buffering,
/// captions, viewport and the failed tries. No address, key, server
/// label, format or codec name is shown.
extension _PlayerScreenStats on _PlayerScreenState {
  List<String> _debugLines(AppLocalizations l) {
    if (!_showDebug) return const <String>[];
    final PlayerSnapshot s = _service?.state.value ?? const PlayerSnapshot();
    final PlaybackSource? src = s.activeSource;
    final PlayableScene? scene = _playable;
    final Size view = MediaQuery.sizeOf(context);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    return <String>[
      l.playerDebugStream(src == null ? '-' : l.streamOriginal),
      l.playerDebugVideo(
        s.size.isEmpty
            ? '-'
            : '${s.size.width.round()}×${s.size.height.round()}',
      ),
      l.playerStatsScene(_sceneId),
      l.playerStatsSource(
        scene?.videoHeight == null
            ? '-'
            : l.playerQualityHeight(scene!.videoHeight!),
      ),
      l.playerStatsSpeed(speedText(s.speed)),
      l.playerStatsBuffering(s.buffering ? l.playerYes : l.playerNo),
      l.playerStatsCaptions(
        s.activeCaption == null
            ? l.playerCaptionsOff
            : s.activeCaption!.languageCode.toUpperCase(),
      ),
      l.playerStatsViewport(
        '${view.width.round()}×${view.height.round()} '
        '@${dpr.toStringAsFixed(1)}x',
      ),
      if (s.attempts.isNotEmpty)
        l.playerDebugFailed(
          s.attempts.map((FailedAttempt _) => l.streamOriginal).join(', '),
        ),
    ];
  }
}
