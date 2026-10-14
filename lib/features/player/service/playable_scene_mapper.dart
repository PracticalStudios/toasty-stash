/// Builds the domain [PlayableScene] from a scene detail (data model).
library;

import '../../../data/models/entities/entity_common.dart';
import '../../../data/media/video_start_cache.dart';
import '../../../data/models/entities/scene.dart' as data;
import '../domain/stream_models.dart';

/// Playback slice of [detail]: streams, direct URL, picture size and
/// container of the first file, duration (metadata duration used for server
/// transcodes), resume point and captions. URLs are already session-resolved.
PlayableScene playableSceneFromDetail(data.SceneDetail detail) {
  final data.SceneCard card = detail.card;
  final MediaFileInfo? f = card.primaryFile;
  return PlayableScene(
    id: card.id,
    streamUrl: card.paths.stream,
    streams: <SceneStreamSource>[
      for (final data.SceneStream s in detail.streams)
        SceneStreamSource(url: s.url, mimeType: s.mimeType, label: s.label),
    ],
    videoWidth: f == null || f.width == 0 ? null : f.width,
    videoHeight: f == null || f.height == 0 ? null : f.height,
    format: f?.format,
    durationSeconds: f?.durationSeconds,
    resumeTimeSeconds: card.resumeTimeSeconds,
    captionUrl: card.paths.caption,
    captions: <SceneCaption>[
      for (final data.SceneCaption c in detail.captions)
        SceneCaption(languageCode: c.languageCode, captionType: c.captionType),
    ],
    startKey: f == null
        ? null
        : VideoStartKey.of(
            fileId: f.id,
            size: f.sizeBytes,
            modTime: f.modTime,
            fingerprints: f.fingerprints,
          ),
    bytesPerSecond: f == null ? null : _bytesPerSecond(f),
  );
}

/// The file's average rate: its bit rate, else size over duration.
double? _bytesPerSecond(MediaFileInfo f) {
  final int? bits = f.bitRate;
  if (bits != null && bits > 0) return bits / 8;
  final int? size = f.sizeBytes;
  final double? secs = f.durationSeconds;
  if (size != null && size > 0 && secs != null && secs > 0) return size / secs;
  return null;
}
