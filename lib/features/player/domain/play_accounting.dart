/// Resume position, play duration and play count accounting
/// (FEATURE-PARITY E4).
///
/// Ported from Kotlin `playback/TrackActivityPlaybackListener.kt`,
/// `util/MutationEngine.kt:105-138`, `util/ServerPreferences.kt:200-214` and
/// `playback/PlaybackFragment.kt:650-669`. The tracker is a pure state
/// machine: it returns the server writes to perform; the caller runs the
/// timer and sends `sceneSaveActivity` / `sceneAddPlay`.
library;

/// Milliseconds since some fixed point; injected so tests control time.
typedef NowMs = int Function();

/// Current player position in milliseconds.
typedef PositionMs = int Function();

/// Server-side and cadence settings for play accounting.
class PlayAccountingConfig {
  const PlayAccountingConfig({
    this.minimumPlayPercent = 0,
    this.resumeClearPercent = defaultResumeClearPercent,
    this.tickInterval = const Duration(seconds: 1),
    this.initialDelay = const Duration(seconds: 1),
    this.saveInterval = const Duration(seconds: 10),
  });

  /// Kotlin hard-coded 98 (`TrackActivityPlaybackListener.kt:36`,
  /// `PlaybackFragment.kt:655`).
  static const int defaultResumeClearPercent = 98;

  /// Played share of the scene, in percent, before the play count goes up.
  /// Server UI setting `minimumPlayPercent`, default 0
  /// (`ServerPreferences.kt:213-214`).
  final int minimumPlayPercent;

  /// Position share, in percent, at or above which the resume point is saved
  /// as 0 (`TrackActivityPlaybackListener.kt:127-137`).
  final int resumeClearPercent;

  /// Timer period (`TrackActivityPlaybackListener.kt:45,73`).
  final Duration tickInterval;

  /// Delay before the first tick (`TrackActivityPlaybackListener.kt:45,73`).
  final Duration initialDelay;

  /// Accumulated playing time that forces a save
  /// (`TrackActivityPlaybackListener.kt:44,59`).
  final Duration saveInterval;

  /// Builds the config from the server's UI configuration map.
  ///
  /// `minimumPlayPercent` is read case-insensitively; a missing or
  /// non-integer value becomes 0 (`ServerPreferences.kt:213-214`).
  /// [resumeClearPercent] is the server's completion threshold when the
  /// caller has one; null or outside 1..100 falls back to 98.
  factory PlayAccountingConfig.fromServer({
    Map<String, Object?>? uiConfig,
    int? resumeClearPercent,
  }) {
    return PlayAccountingConfig(
      minimumPlayPercent: _parseIntSetting(
              _getCaseInsensitive(uiConfig, 'minimumPlayPercent')) ??
          0,
      resumeClearPercent: (resumeClearPercent != null &&
              resumeClearPercent >= 1 &&
              resumeClearPercent <= 100)
          ? resumeClearPercent
          : defaultResumeClearPercent,
    );
  }
}

Object? _getCaseInsensitive(Map<String, Object?>? map, String key) {
  if (map == null) return null;
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final e in map.entries) {
    if (e.key.toLowerCase() == lower) return e.value;
  }
  return null;
}

/// Kotlin `value.toString().toIntOrNull()`: an int, or a string holding one.
int? _parseIntSetting(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

/// Whether the server wants activity tracked.
///
/// A value from the server wins (string/bool "true"); otherwise servers at
/// 0.26.0 or later default to true and older ones to false
/// (`ServerPreferences.kt:200-211`).
bool serverTracksActivity(
  Map<String, Object?>? uiConfig, {
  required bool serverAtLeast0_26,
}) {
  final raw = _getCaseInsensitive(uiConfig, 'trackActivity');
  if (raw != null) return raw.toString().toLowerCase() == 'true';
  return serverAtLeast0_26;
}

/// Tracking runs only when the app setting, the server setting and a
/// non-marker queue all allow it (`PlaybackPageContent.kt:566-570`,
/// `PlaybackFragment.kt:721-725`).
bool shouldTrackActivity({
  required bool appSavePlayHistory,
  required bool serverTrackActivity,
  required bool isMarkerQueue,
}) =>
    appSavePlayHistory && serverTrackActivity && !isMarkerQueue;

/// Resume point to store for [positionMs]: 0 when the position is at or past
/// [resumeClearPercent] of the scene, otherwise the position. Unknown or
/// non-positive duration keeps the position.
/// Kotlin: `TrackActivityPlaybackListener.kt:126-137`,
/// `PlaybackFragment.kt:653-664`.
int resumePositionToSave({
  required int positionMs,
  required double? sceneDurationSeconds,
  int resumeClearPercent = PlayAccountingConfig.defaultResumeClearPercent,
}) {
  if (sceneDurationSeconds == null || sceneDurationSeconds <= 0) {
    return positionMs;
  }
  final percent = (positionMs / 1000.0) / sceneDurationSeconds * 100;
  return percent >= resumeClearPercent ? 0 : positionMs;
}

/// A server write produced by the tracker, in the order to send it.
sealed class PlayActivityCommand {
  const PlayActivityCommand(this.sceneId);
  final String sceneId;
}

/// `sceneSaveActivity(id, resume_time, play_duration)`.
///
/// Both values are seconds. [playDurationSeconds] is null when under 1 ms
/// (`MutationEngine.kt:117-118`).
final class SaveSceneActivity extends PlayActivityCommand {
  const SaveSceneActivity(
    super.sceneId, {
    required this.resumeTimeSeconds,
    required this.playDurationSeconds,
  });

  final double resumeTimeSeconds;
  final double? playDurationSeconds;

  @override
  bool operator ==(Object other) =>
      other is SaveSceneActivity &&
      other.sceneId == sceneId &&
      other.resumeTimeSeconds == resumeTimeSeconds &&
      other.playDurationSeconds == playDurationSeconds;

  @override
  int get hashCode =>
      Object.hash(sceneId, resumeTimeSeconds, playDurationSeconds);

  @override
  String toString() =>
      'SaveSceneActivity($sceneId, resume=$resumeTimeSeconds, '
      'duration=$playDurationSeconds)';
}

/// `sceneAddPlay(id)` — at most once per tracker.
final class AddScenePlay extends PlayActivityCommand {
  const AddScenePlay(super.sceneId);

  @override
  bool operator ==(Object other) =>
      other is AddScenePlay && other.sceneId == sceneId;

  @override
  int get hashCode => sceneId.hashCode;

  @override
  String toString() => 'AddScenePlay($sceneId)';
}

/// Per-scene play accounting for one playback session.
///
/// Create one when a scene starts; call [tick] every
/// [PlayAccountingConfig.tickInterval] after
/// [PlayAccountingConfig.initialDelay]; forward player events; call
/// [releaseAt] (exit with a known position) or [release] (scene switch).
/// After release every call returns no commands.
///
/// Memory O(1); each call O(1).
class PlayActivityTracker {
  PlayActivityTracker({
    required this.sceneId,
    required this.sceneDurationSeconds,
    required this.config,
    required this.now,
    required this.currentPosition,
    int carriedPlayMs = 0,
    bool playCounted = false,
    int keepResumeMs = 0,
  }) : _keepResumeMs = keepResumeMs,
       _timestamp = now(),
       _totalPlayMs = carriedPlayMs > 0 ? carriedPlayMs : 0,
       _incrementedPlayCount = playCounted;

  final String sceneId;

  /// Null when the server has no file duration.
  final double? sceneDurationSeconds;
  final PlayAccountingConfig config;

  /// Injected clock.
  final NowMs now;

  /// Live player position, used when a save has no explicit position.
  final PositionMs currentPosition;

  int _timestamp;

  /// The stored resume point of a video that was started from the beginning
  /// instead ("Play all", D260): it stays stored until playback reaches it,
  /// then positions are saved as usual. 0: nothing to keep.
  int _keepResumeMs;

  /// The position to store for [positionMs].
  int _kept(int positionMs) {
    if (positionMs < _keepResumeMs) return _keepResumeMs;
    _keepResumeMs = 0;
    return positionMs;
  }

  /// Starts at the carried playing time and play count of an earlier
  /// tracker on the same continuous watch ([carriedPlayMs], [playCounted]:
  /// a player screen that took over the docked copy's running player), so
  /// one watch counts one play; a new watch starts at 0 and not counted.
  int _totalPlayMs;
  int _currentChunkMs = 0;
  bool _isPlaying = false;
  bool _incrementedPlayCount;
  bool _released = false;

  /// Playing time counted toward the play count, in milliseconds.
  int get totalPlayMs => _totalPlayMs;

  /// Playing time not yet sent, in milliseconds.
  int get pendingPlayMs => _currentChunkMs;
  bool get isReleased => _released;
  bool get playCountIncremented => _incrementedPlayCount;

  double? get _duration =>
      (sceneDurationSeconds != null && sceneDurationSeconds! > 0)
          ? sceneDurationSeconds
          : null;

  /// Timer tick. While playing, adds wall time since the last tick; once the
  /// chunk reaches [PlayAccountingConfig.saveInterval] it is moved into the
  /// total and saved with the live position. The tick time is recorded either
  /// way. Kotlin: `TrackActivityPlaybackListener.kt:47-71`.
  List<PlayActivityCommand> tick() {
    if (_released) return const [];
    final nowMs = now();
    final out = <PlayActivityCommand>[];
    if (_isPlaying) {
      _currentChunkMs += nowMs - _timestamp;
      final current = _currentChunkMs;
      if (current >= config.saveInterval.inMilliseconds) {
        _currentChunkMs = 0;
        _totalPlayMs += current;
        out.addAll(_save(null, current));
      }
    }
    _timestamp = nowMs;
    // Reaching the kept point counts between two saves too.
    if (_isPlaying && _keepResumeMs > 0) _kept(currentPosition());
    return out;
  }

  /// Kotlin: `TrackActivityPlaybackListener.kt:90-99`. Pausing flushes the
  /// pending chunk into the total and saves it with the live position.
  List<PlayActivityCommand> onIsPlayingChanged(bool isPlaying) {
    if (_released) return const [];
    _isPlaying = isPlaying;
    if (isPlaying) return const [];
    final diff = _currentChunkMs;
    _currentChunkMs = 0;
    if (diff <= 0) return const [];
    _totalPlayMs += diff;
    return _save(null, diff);
  }

  /// Playback reached the end: flush the chunk and save the scene duration
  /// as the position (which clears the resume point). Nothing is saved
  /// without a duration. Kotlin: `TrackActivityPlaybackListener.kt:101-111`.
  List<PlayActivityCommand> onEnded() {
    if (_released) return const [];
    final diff = _currentChunkMs;
    _currentChunkMs = 0;
    _totalPlayMs += diff;
    final d = _duration;
    if (d == null) return const [];
    return _save((d * 1000).toInt(), diff);
  }

  /// Stop without a final save (scene switch).
  /// Kotlin: `TrackActivityPlaybackListener.kt:76-80`.
  void release() => _released = true;

  /// Stop and save [positionMs] with the pending chunk when the position is
  /// known (>= 0). Kotlin: `TrackActivityPlaybackListener.kt:82-88`.
  ///
  /// Deviation: the pending chunk is also added to the total before the
  /// play-count check; Kotlin sent it as play duration but left it out of the
  /// total, so the last seconds never counted toward the play count.
  List<PlayActivityCommand> releaseAt(int positionMs) {
    if (_released) return const [];
    _released = true;
    if (positionMs < 0) return const [];
    final diff = _currentChunkMs;
    _currentChunkMs = 0;
    _totalPlayMs += diff;
    return _save(positionMs, diff);
  }

  /// Kotlin: `TrackActivityPlaybackListener.kt:113-157`.
  /// - position: given, else the live player position (`:120`).
  /// - with a duration: resume zeroed at or past the clear percent
  ///   (`:127-138`); play count added once when the total played share
  ///   reaches the minimum (`:139-151`).
  /// - without a duration: position saved as-is, no play count (`:152-155`).
  ///
  /// Deviations: a non-positive duration is treated as missing (Kotlin
  /// divided by it), and the play count needs some counted playing time
  /// (Kotlin, with the default minimum of 0, counted a play on release even
  /// when nothing had played).
  List<PlayActivityCommand> _save(int? positionMs, int durationMs) {
    final position = _kept(positionMs ?? currentPosition());
    final d = _duration;
    final playDuration = durationMs >= 1 ? durationMs / 1000.0 : null;
    if (d == null) {
      return [
        SaveSceneActivity(sceneId,
            resumeTimeSeconds: position / 1000.0,
            playDurationSeconds: playDuration),
      ];
    }
    final toSave = resumePositionToSave(
      positionMs: position,
      sceneDurationSeconds: d,
      resumeClearPercent: config.resumeClearPercent,
    );
    final out = <PlayActivityCommand>[
      SaveSceneActivity(sceneId,
          resumeTimeSeconds: toSave / 1000.0,
          playDurationSeconds: playDuration),
    ];
    final totalPercent = (_totalPlayMs / 1000.0) / d * 100;
    if (_totalPlayMs > 0 &&
        totalPercent >= config.minimumPlayPercent &&
        !_incrementedPlayCount) {
      _incrementedPlayCount = true;
      out.add(AddScenePlay(sceneId));
    }
    return out;
  }
}
