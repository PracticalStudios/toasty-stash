part of 'player_screen.dart';

/// Player screen: "Stats for nerds" (YouTube): what plays (always the
/// original file, D193), source and shown resolution, speed, buffering,
/// captions, viewport and the failed tries. No address, key, server
/// label, format or codec name is shown.
extension _PlayerScreenStats on _PlayerScreenState {
  /// [spoken]: the same lines as a screen reader says them ("1920 by 1080"
  /// for "1920×1080", D240 Q3 B).
  List<String> _debugLines(AppLocalizations l, {bool spoken = false}) {
    String size(num w, num h) => spoken
        ? SpokenForms.dimensions(l, w.round(), h.round())
        : '${w.round()}×${h.round()}';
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
            : size(s.size.width, s.size.height),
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
        '${size(view.width, view.height)} '
        '@${dpr.toStringAsFixed(1)}x',
      ),
      if (s.attempts.isNotEmpty)
        l.playerDebugFailed(
          s.attempts.map((FailedAttempt _) => l.streamOriginal).join(', '),
        ),
    ];
  }
}
