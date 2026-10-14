/// What happens after the stream fails: nothing else is tried.
///
/// Main plays only the original file (owner, D193): a failure of any kind
/// ends the open with a typed failure, never a switch to a server
/// transcode, and the screen tries the original again quietly (D150,
/// [quietRetryDelays]) while it shows the loading look (D189).
///
/// Clean-room (2026-10-04): written from the owner's rules only.
library;

import 'package:champ/core/result.dart';

import 'stream_models.dart';

/// D150 quiet retries of a failed video (Watch, Reels and the Feed): the
/// pauses before each (the last repeats) and the most per video, an
/// invisible cap that saves data. Every retry opens the original again.
const List<Duration> quietRetryDelays = <Duration>[
  Duration(seconds: 5),
  Duration(seconds: 15),
  Duration(seconds: 30),
  Duration(seconds: 60),
];
const int quietRetryLimit = 10;

/// The pause before quiet retry number [done] + 1.
Duration quietRetryDelay(int done) =>
    quietRetryDelays[done.clamp(0, quietRetryDelays.length - 1)];

/// Player failure classes (logs and the failure type shown nowhere).
enum PlayerErrorKind {
  decoderInitFailed,
  decodingFailed,
  decodingFormatExceedsCapabilities,
  decodingFormatUnsupported,
  audioTrackInitFailed,
  audioTrackOffloadInitFailed,

  /// Opened but never prepared, or never moved, in time.
  stalled,

  /// Network, HTTP, server and every other failure.
  other;

  /// A decoder or renderer failure (a typed decode failure); a stall and
  /// everything else are source failures.
  bool get decoderClass =>
      this != PlayerErrorKind.other && this != PlayerErrorKind.stalled;
}

/// The streams one open has tried. There is never a next one: every
/// failure is the end of the open (D193).
class StreamFallbackTracker {
  StreamFallbackTracker({required this.scene});

  final PlayableScene scene;
  final Set<String> _attempted = <String>{};

  /// Labels tried in this open.
  Set<String> get attempted => Set<String>.unmodifiable(_attempted);

  /// Records that [currentLabel] failed with [kind] and returns the
  /// failure that ends the open.
  MediaFailure onError(PlayerErrorKind kind, {required String currentLabel}) {
    _attempted.add(currentLabel);
    return kind.decoderClass
        ? MediaDecodeFailure(
            '"$currentLabel" could not be decoded for scene ${scene.id}',
          )
        : MediaSourceFailure(
            'Playback failed on "$currentLabel" for scene ${scene.id}',
          );
  }
}
