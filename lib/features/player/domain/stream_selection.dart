/// The stream a scene plays: its original file (owner, D193). Main offers
/// no other stream and never switches to a server transcode; a file that
/// cannot play is retried quietly (D150).
///
/// Clean-room (2026-10-04): written from the owner's rules and Stash's
/// GraphQL API only (`Scene.paths.stream`, the `sceneStreams` labels).
/// [StreamKind] still names Stash's other endpoints so the player service
/// can treat any URL it is given correctly; the app never chooses one.
library;

import 'stream_models.dart';

/// Stash's label of the original file in `sceneStreams`.
const String directStreamLabel = 'Direct stream';

/// MIME types the player is told for segmented streams.
const String hlsMimeType = 'application/x-mpegURL';
const String dashMimeType = 'application/dash+xml';

/// Captions are always WebVTT.
const String vttMimeType = 'text/vtt';

/// Which Stash endpoint a stream comes from (internal only).
enum StreamKind {
  /// The original file.
  original,

  /// Stash's "MKV" entry (the file rewrapped by the server).
  mkv,

  /// Stash's segmented transcode ("HLS"): seeks by segment.
  hls,

  /// Stash's progressive transcode ("MP4"): seeks by reopening at a time.
  mp4,

  /// Stash's "WEBM" and "DASH" transcodes.
  webm,
  dash,

  /// A label this app does not know.
  unknown;

  /// Made by the server (anything but the original file).
  bool get converted => this != StreamKind.original;
}

/// The kind of one `sceneStreams` entry, from its label, MIME type and URL
/// path.
StreamKind classifyStream({String? label, String? mimeType, String? url}) {
  final String l = (label ?? '').trim();
  if (l == directStreamLabel) return StreamKind.original;
  final String mime = (mimeType ?? '').toLowerCase();
  final String path = (Uri.tryParse(url ?? '')?.path ?? '').toLowerCase();
  final String family = l.split(' ').first.toUpperCase();
  if (family == 'MKV' || mime == 'video/x-matroska' || path.endsWith('.mkv')) {
    return StreamKind.mkv;
  }
  if (family == 'HLS' || mime.contains('mpegurl') || path.endsWith('.m3u8')) {
    return StreamKind.hls;
  }
  if (family == 'DASH' || mime == dashMimeType || path.endsWith('.mpd')) {
    return StreamKind.dash;
  }
  if (family == 'WEBM' || mime == 'video/webm' || path.endsWith('.webm')) {
    return StreamKind.webm;
  }
  if (family == 'MP4' || mime == 'video/mp4' || path.endsWith('.mp4')) {
    return StreamKind.mp4;
  }
  return StreamKind.unknown;
}

/// One stream the player opens.
class PlaybackSource {
  PlaybackSource({
    required this.sceneId,
    required this.url,
    required this.label,
    required this.mimeType,
    bool? isTranscode,
    StreamKind? kind,
    this.subtitles = const [],
  }) : kind = kind ?? _kindOf(label, mimeType, url, isTranscode),
       isTranscode =
           isTranscode ??
           (kind ?? _kindOf(label, mimeType, url, null)).converted;

  static StreamKind _kindOf(
    String label,
    String? mime,
    String url,
    bool? isTranscode,
  ) {
    final StreamKind k = classifyStream(label: label, mimeType: mime, url: url);
    // A source built by hand with an unknown label: the flag decides.
    if (k == StreamKind.unknown && isTranscode == false) {
      return StreamKind.original;
    }
    return k;
  }

  final String sceneId;
  final String url;

  /// The server's label (logs, the failure record); never shown.
  final String label;

  /// Explicit MIME type for the player, or null to let it sniff.
  final String? mimeType;

  /// Made by the server (not the original file).
  final bool isTranscode;
  final StreamKind kind;

  final List<SubtitleSource> subtitles;

  @override
  String toString() => 'PlaybackSource($label, ${kind.name})';
}

/// One side-loaded caption track.
class SubtitleSource {
  const SubtitleSource({
    required this.uri,
    required this.languageCode,
    required this.captionType,
  });

  final Uri uri;
  final String languageCode;
  final String captionType;

  String get mimeType => vttMimeType;
}

/// The caption track in [languageCode] (the device's language), or null
/// when there is none. O(n).
SubtitleSource? defaultCaption(
  List<SubtitleSource> options,
  String languageCode,
) {
  final String want = languageCode.toLowerCase();
  for (final SubtitleSource o in options) {
    if (o.languageCode.toLowerCase() == want) return o;
  }
  return null;
}

/// Caption URLs: Stash's caption URL with `lang` and `type` set (other
/// query parameters kept). An unparseable URL gives none.
List<SubtitleSource> buildSubtitleSources(PlayableScene scene) {
  if (!scene.hasCaptions) return const [];
  final Uri? base = Uri.tryParse(scene.captionUrl!);
  if (base == null) return const [];
  return <SubtitleSource>[
    for (final SceneCaption c in scene.captions)
      SubtitleSource(
        uri: base.replace(
          queryParameters: <String, dynamic>{
            ...base.queryParametersAll,
            'lang': c.languageCode,
            'type': c.captionType,
          },
        ),
        languageCode: c.languageCode,
        captionType: c.captionType,
      ),
  ];
}

/// The original file of [scene] (its `paths.stream`, else the "Direct
/// stream" entry), or null when the server gave neither.
PlaybackSource? originalSource(PlayableScene scene) {
  String? url = scene.streamUrl;
  if (url == null || url.isEmpty) {
    for (final SceneStreamSource s in scene.streams) {
      if (s.label == directStreamLabel && s.url.isNotEmpty) url = s.url;
    }
  }
  if (url == null || url.isEmpty) return null;
  return PlaybackSource(
    sceneId: scene.id,
    url: url,
    label: directStreamLabel,
    mimeType: null,
    isTranscode: false,
    kind: StreamKind.original,
    subtitles: buildSubtitleSources(scene),
  );
}
