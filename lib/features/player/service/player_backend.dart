/// The narrow seam between the player service state machine and a media
/// package. The Android implementation is video_player's platform
/// interface (`platform_player_backend.dart`); tests use a fake. Only the backend
/// implementation may import a media package.
library;

import 'package:flutter/widgets.dart';

import 'player_types.dart';

/// Container hint for the backend.
enum BackendFormat { hls, dash, other }

/// Raw state of one native player, as the backend reports it.
@immutable
class BackendValue {
  const BackendValue({
    this.initialized = false,
    this.playing = false,
    this.buffering = false,
    this.completed = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.size = Size.zero,
    this.error,
  });

  final bool initialized;
  final bool playing;
  final bool buffering;
  final bool completed;

  /// Clamped to [duration] by video_player (wrong for server transcodes).
  final Duration position;
  final Duration duration;
  final Size size;

  /// Error text from the native player, or null.
  final String? error;
}

/// One native player instance for one URL.
abstract interface class BackendPlayer {
  /// Stable identity of the native player.
  int get id;

  BackendValue get value;
  void addListener(VoidCallback listener);
  void removeListener(VoidCallback listener);

  /// Prepares the source. Throws with the native error text on failure.
  Future<void> initialize();

  /// Native position without the duration clamp.
  Future<Duration?> rawPosition();

  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(Duration position);

  /// Playback speed (1 = normal). Throws when the player refuses it.
  Future<void> setPlaybackSpeed(double speed);

  /// Native repeat of the item (ExoPlayer repeat mode). A looping player
  /// never reports `completed`.
  Future<void> setLooping(bool looping);

  Future<List<AudioTrackInfo>> audioTracks();

  /// Throws when [id] cannot be selected.
  Future<void> selectAudioTrack(String id);
  Future<List<VideoTrackInfo>> videoTracks();

  /// Null returns to automatic selection. Throws on failure.
  Future<void> selectVideoTrack(String? id);

  Future<void> dispose();
}

/// A native player that can prepare straight at a start point (watch
/// page start, investigation F2a): it seeks right after it is created,
/// while it prepares, and with `play` asks to play as soon as it is
/// ready, so nothing is loaded at 0 first and the "ready, now play" round
/// trip through Dart is not waited for.
abstract interface class BackendStartAt {
  /// Whether [initializeAt] really starts at the point (a wrapper may
  /// hold a player that cannot).
  bool get startsAtPoint;

  /// Like [BackendPlayer.initialize], with the playhead at [at] from the
  /// start and, when [play], playing once ready (no separate play call
  /// is needed). Completes when the player is ready at [at].
  Future<void> initializeAt(Duration at, {required bool play});
}

/// Output volume of a native player. Separate from [BackendPlayer] so
/// players that cannot change volume (test fakes) need not implement it.
abstract interface class BackendVolume {
  /// 0 (silent) .. 1 (full). Set before [BackendPlayer.initialize] it
  /// applies from the first frame.
  Future<void> setVolume(double volume);
}

/// Create-time settings of one native player.
@immutable
class BackendCreateOptions {
  const BackendCreateOptions({
    this.backBuffer = Duration.zero,
    this.mixWithOthers = false,
  });

  /// The player takes no audio focus (previews that never have sound).
  final bool mixWithOthers;

  /// Media kept behind the playhead, so a seek back inside it needs no
  /// new request (media3 `DefaultLoadControl` back buffer, kept from the
  /// keyframe before it). Zero is media3's default: nothing is kept.
  final Duration backBuffer;

  @override
  bool operator ==(Object other) =>
      other is BackendCreateOptions &&
      other.backBuffer == backBuffer &&
      other.mixWithOthers == mixWithOthers;

  @override
  int get hashCode => Object.hash(backBuffer, mixWithOthers);

  @override
  String toString() =>
      'BackendCreateOptions(backBuffer: $backBuffer, '
      'mixWithOthers: $mixWithOthers)';
}

/// Creates native players and their render views.
abstract interface class PlayerBackend {
  /// A player for [uri]. The URL is always a loopback relay URL; no
  /// headers are ever passed (ADR-08 Amendment 1).
  BackendPlayer create(
    Uri uri,
    BackendFormat format, {
    BackendCreateOptions options = const BackendCreateOptions(),
  });

  /// The render view for [player]. Placing it in any route or size reuses
  /// the same native player and texture.
  Widget buildView(BackendPlayer player);
}
