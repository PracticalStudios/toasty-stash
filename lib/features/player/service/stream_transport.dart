/// How a stream travels, for the player service: which ones seek by
/// reopening at a start time, the container hint for the native player,
/// and the start parameter of such a reopen.
library;

import '../domain/stream_selection.dart';
import 'player_backend.dart';

/// Live server streams that are not byte-seekable (seek = reopen with
/// `start=`): Stash's progressive transcodes ("MP4", "WEBM") and its
/// "MKV" entry.
bool isProgressiveTranscode(PlaybackSource s) => switch (s.kind) {
  StreamKind.mp4 || StreamKind.webm || StreamKind.mkv => true,
  _ => false,
};

/// Container hint from the source's kind, MIME type or path.
BackendFormat backendFormatFor(PlaybackSource s) {
  final String path = (Uri.tryParse(s.url)?.path ?? '').toLowerCase();
  if (s.kind == StreamKind.hls ||
      s.mimeType == hlsMimeType ||
      path.endsWith('.m3u8')) {
    return BackendFormat.hls;
  }
  if (s.kind == StreamKind.dash ||
      s.mimeType == dashMimeType ||
      path.endsWith('.mpd')) {
    return BackendFormat.dash;
  }
  return BackendFormat.other;
}

/// [url] with `start=<seconds>` (millisecond precision) replacing any
/// existing `start`; unchanged for a zero or negative [at].
Uri withStartParameter(Uri url, Duration at) {
  if (at <= Duration.zero) return url;
  return url.replace(
    queryParameters: <String, dynamic>{
      ...url.queryParametersAll,
      'start': (at.inMilliseconds / 1000).toStringAsFixed(3),
    },
  );
}
