/// Backend-neutral value types of the player service (ADR-08). Nothing here
/// imports a media package; features only ever see these types.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../../core/result.dart';
import '../domain/stream_models.dart';
import '../domain/stream_selection.dart';

/// Life-cycle of the player service.
enum PlayerStatus {
  /// Nothing opened yet.
  idle,

  /// A source is being prepared (or a fallback source after a failure).
  opening,

  /// A source is prepared; see [PlayerSnapshot.playing].
  ready,

  /// The source failed and no fallback applies; see [PlayerSnapshot.failure].
  failed,

  /// [PlayerService.stop] freed the native player; the source is kept and
  /// [PlayerService.play] prepares it again.
  stopped,

  /// [PlayerService.dispose] was called.
  disposed,
}

/// What to play: the scene and the stream it opens with ([first]: the
/// original file, `originalSource`). A failure ends the open; nothing else
/// is tried (D193).
@immutable
class PlayerOpenRequest {
  const PlayerOpenRequest({
    required this.scene,
    required this.first,
    this.startAt = Duration.zero,
    this.autoPlay = true,
  });

  /// Plays one media file straight from [url] (through the session relay,
  /// like every source), with no stream choice and nothing to fall back
  /// to: the image viewer's video clips. [id] names the item in logs and
  /// the player state.
  factory PlayerOpenRequest.directUrl({
    required String id,
    required String url,
    bool autoPlay = true,
  }) => PlayerOpenRequest(
    scene: PlayableScene(id: id, streamUrl: url),
    first: PlaybackSource(
      sceneId: id,
      url: url,
      label: directStreamLabel,
      mimeType: null,
      isTranscode: false,
      kind: StreamKind.original,
    ),
    autoPlay: autoPlay,
  );

  final PlayableScene scene;
  final PlaybackSource first;

  final Duration startAt;
  final bool autoPlay;
}

/// One audio track of the open source.
@immutable
class AudioTrackInfo {
  const AudioTrackInfo({
    required this.id,
    this.label,
    this.language,
    required this.selected,
  });

  final String id;
  final String? label;
  final String? language;
  final bool selected;

  @override
  bool operator ==(Object other) =>
      other is AudioTrackInfo &&
      other.id == id &&
      other.label == label &&
      other.language == language &&
      other.selected == selected;

  @override
  int get hashCode => Object.hash(id, label, language, selected);

  @override
  String toString() => 'Audio($id, $label, $language, selected=$selected)';
}

/// One video track (quality variant) of the open source.
@immutable
class VideoTrackInfo {
  const VideoTrackInfo({
    required this.id,
    this.width,
    this.height,
    this.bitrate,
    required this.selected,
  });

  final String id;
  final int? width;
  final int? height;
  final int? bitrate;
  final bool selected;

  @override
  bool operator ==(Object other) =>
      other is VideoTrackInfo &&
      other.id == id &&
      other.width == width &&
      other.height == height &&
      other.bitrate == bitrate &&
      other.selected == selected;

  @override
  int get hashCode => Object.hash(id, width, height, bitrate, selected);

  @override
  String toString() =>
      'Video($id, ${width}x$height, $bitrate bps, selected=$selected)';
}

/// A source that failed, with the failure it produced.
@immutable
class FailedAttempt {
  const FailedAttempt(this.label, this.failure);
  final String label;
  final MediaFailure failure;

  @override
  String toString() => 'FailedAttempt($label, ${failure.id})';
}

/// Everything the player UI renders. Immutable; a new value on every change.
@immutable
class PlayerSnapshot {
  const PlayerSnapshot({
    this.status = PlayerStatus.idle,
    this.playing = false,
    this.buffering = false,
    this.completed = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.size = Size.zero,
    this.caption = '',
    this.activeSource,
    this.activeCaption,
    this.failure,
    this.attempts = const <FailedAttempt>[],
    this.instanceId = 0,
    this.initCount = 0,
    this.speed = 1,
    this.firstFrame,
  });

  final PlayerStatus status;
  final bool playing;
  final bool buffering;

  /// Playback reached the end of the source.
  final bool completed;
  final Duration position;

  /// For server MP4/WEBM transcodes this is the scene metadata duration.
  final Duration duration;

  /// Video size in pixels; zero before the first frame is known.
  final Size size;

  /// Caption text at [position]; empty when captions are off.
  final String caption;
  final PlaybackSource? activeSource;
  final SubtitleSource? activeCaption;

  /// The failure shown to the user (terminal for this open).
  final MediaFailure? failure;

  /// Sources that failed during this open, in order (recovered or not).
  final List<FailedAttempt> attempts;

  /// Identity of the live native player; unchanged across route changes
  /// and resizes (surface reuse).
  final int instanceId;

  /// How many native players this service has prepared.
  final int initCount;

  /// Playback speed (1 = normal).
  final double speed;

  /// The live native player has put a real picture on its output, so a
  /// poster or cover laid over the surface may go (D71.5, blips level 1).
  /// Reset to false for every new native player ([instanceId] /
  /// [initCount]) and while a source opens; once true it stays true for
  /// that player (its output keeps the last picture through pauses and
  /// rebuffers).
  ///
  /// Null: this service gives no such signal (simple test fakes); the UI
  /// then falls back to its own estimate. `DefaultPlayerService` always
  /// sets it; how it is derived and its limits: `first_frame_signal.dart`.
  final bool? firstFrame;

  bool get isReady => status == PlayerStatus.ready;

  double get aspectRatio =>
      size.width > 0 && size.height > 0 ? size.width / size.height : 16 / 9;

  PlayerSnapshot copyWith({
    PlayerStatus? status,
    bool? playing,
    bool? buffering,
    bool? completed,
    Duration? position,
    Duration? duration,
    Size? size,
    String? caption,
    PlaybackSource? activeSource,
    SubtitleSource? activeCaption,
    bool clearCaption = false,
    MediaFailure? failure,
    bool clearFailure = false,
    List<FailedAttempt>? attempts,
    int? instanceId,
    int? initCount,
    double? speed,
    bool? firstFrame,
  }) => PlayerSnapshot(
    status: status ?? this.status,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    completed: completed ?? this.completed,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    size: size ?? this.size,
    caption: caption ?? this.caption,
    activeSource: activeSource ?? this.activeSource,
    activeCaption: clearCaption ? null : (activeCaption ?? this.activeCaption),
    failure: clearFailure ? null : (failure ?? this.failure),
    attempts: attempts ?? this.attempts,
    instanceId: instanceId ?? this.instanceId,
    initCount: initCount ?? this.initCount,
    speed: speed ?? this.speed,
    firstFrame: firstFrame ?? this.firstFrame,
  );
}
