/// Which source's start can be pre-fetched into the video start cache
/// (D44.3).
library;

import '../domain/stream_models.dart';
import '../domain/stream_selection.dart';

/// The direct file URL and start key of [source] when it is the scene's
/// direct stream and the file is identified; null for server transcodes
/// (ffmpeg output differs between requests, so it is never cached) and
/// for files without id/size. O(1).
({Uri url, String key})? videoStartTarget(
  PlayableScene scene,
  PlaybackSource? source,
) {
  final String? key = scene.startKey;
  if (source == null || key == null || source.isTranscode) return null;
  if (source.url != scene.streamUrl) return null;
  final Uri? url = Uri.tryParse(source.url);
  if (url == null || !url.hasScheme) return null;
  return (url: url, key: key);
}
