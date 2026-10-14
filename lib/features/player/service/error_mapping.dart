/// Maps player error strings to typed failures (ADR-08 Amendment 1).
///
/// video_player on Android reports errors only as text, e.g.
/// `Video player had error androidx.media3.exoplayer.ExoPlaybackException:
/// Source error` or `... MediaCodecVideoRenderer error, index=0, format=...,
/// format_supported=NO_EXCEEDS_CAPABILITIES`. The ExoPlayer error code is not
/// passed to Dart, so the class is recovered from the text.
library;

import '../../../core/result.dart';
import '../domain/stream_fallback.dart';

/// Classifies one player error message into the domain error class (a
/// decode failure or a source failure).
PlayerErrorKind classifyPlayerError(String message) {
  final String m = message.toLowerCase();
  if (m.contains('format_supported=no_exceeds_capabilities')) {
    return PlayerErrorKind.decodingFormatExceedsCapabilities;
  }
  if (m.contains('format_supported=no_unsupported_type') ||
      m.contains('format_supported=no_unsupported_subtype') ||
      m.contains('format_supported=no_unsupported_drm')) {
    return PlayerErrorKind.decodingFormatUnsupported;
  }
  if (m.contains('decoderinitializationexception') ||
      m.contains('decoder init failed') ||
      m.contains('decoder_init_failed') ||
      m.contains('failed to initialize decoder')) {
    return PlayerErrorKind.decoderInitFailed;
  }
  if (m.contains('offload')) {
    return PlayerErrorKind.audioTrackOffloadInitFailed;
  }
  if (m.contains('audiosink\$initializationexception') ||
      m.contains('audiotrack init failed') ||
      m.contains('audio_track_init_failed') ||
      m.contains('initializationexception: audiotrack')) {
    return PlayerErrorKind.audioTrackInitFailed;
  }
  if (m.contains('renderer error') ||
      m.contains('mediacodec') ||
      m.contains('decoderexception') ||
      m.contains('decoding failed') ||
      m.contains('decoding_failed')) {
    return PlayerErrorKind.decodingFailed;
  }
  return PlayerErrorKind.other;
}

/// Typed failure for one failed source: decoder classes are
/// [MediaDecodeFailure], everything else (HTTP, format, parse, timeout) is
/// [MediaSourceFailure].
MediaFailure failureForAttempt(
  PlayerErrorKind kind,
  String label,
  String detail,
) {
  final String text = '"$label": ${scrubRelayUrls(detail)}';
  return kind.decoderClass
      ? MediaDecodeFailure(text)
      : MediaSourceFailure(text);
}

final RegExp _relayUrl = RegExp(
  r'http://127\.0\.0\.1:\d+/[A-Za-z0-9_\-]{16,}[^\s,;)]*',
);

/// Removes loopback relay URLs (which carry the per-session token) from
/// text that may be shown or logged.
String scrubRelayUrls(String text) => text.replaceAll(_relayUrl, '<relay>');
