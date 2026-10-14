/// Pure value types of playback: the scene slice playback needs. No
/// GraphQL, Flutter or I/O types appear here; the data layer maps server
/// scenes into [PlayableScene].
///
/// Main plays only the original file (owner, D193): there is no stream or
/// quality choice and no server transcode.
library;

/// One entry of the server's `sceneStreams` list.
class SceneStreamSource {
  const SceneStreamSource({required this.url, this.mimeType, this.label});

  final String url;
  final String? mimeType;
  final String? label;
}

/// One caption file offered by the server.
class SceneCaption {
  const SceneCaption({required this.languageCode, required this.captionType});

  final String languageCode;
  final String captionType;
}

/// The playback-relevant slice of a scene.
class PlayableScene {
  const PlayableScene({
    required this.id,
    this.streamUrl,
    this.streams = const [],
    this.videoWidth,
    this.videoHeight,
    this.format,
    this.durationSeconds,
    this.resumeTimeSeconds,
    this.captionUrl,
    this.captions = const [],
    this.startKey,
    this.bytesPerSecond,
  });

  final String id;

  /// `paths.stream`: the original file.
  final String? streamUrl;
  final List<SceneStreamSource> streams;

  /// Pixels of the file behind the stream, when the server knows them.
  /// With [videoHeight] this is the video's shape before it plays, which
  /// is what the mini player window is drawn with from its first frame
  /// (D98.6, D119.3). A known size also means the file has a picture.
  final int? videoWidth;
  final int? videoHeight;

  /// The video's width / height from the file metadata, or null when
  /// either side is missing or not positive.
  double? get metadataAspect {
    final int? w = videoWidth;
    final int? h = videoHeight;
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    return w / h;
  }

  /// Container name of the file as Stash reports it (logs only).
  final String? format;
  final double? durationSeconds;
  final double? resumeTimeSeconds;
  final String? captionUrl;
  final List<SceneCaption> captions;

  /// Video start cache key of the file [streamUrl] serves (D44: file id,
  /// size, mod time, fingerprint), or null when it can't be identified.
  /// Only the original file uses it; transcodes are never start-cached.
  final String? startKey;

  /// Average bytes per second of video of the original file (its bit
  /// rate, else size / duration), or null when unknown. Sizes the watch
  /// page's back buffer in bytes.
  final double? bytesPerSecond;

  /// Label to URL; unlabelled entries are left out and a repeated label
  /// keeps its last URL.
  Map<String, String> get streamsByLabel => <String, String>{
    for (final SceneStreamSource s in streams)
      if (s.label != null) s.label!: s.url,
  };

  int? get durationMs =>
      durationSeconds == null ? null : (durationSeconds! * 1000).toInt();

  /// A caption URL and at least one caption language.
  bool get hasCaptions =>
      captionUrl != null &&
      captionUrl!.trim().isNotEmpty &&
      captions.isNotEmpty;
}
