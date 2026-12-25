/// The player seam every feature depends on (ADR-08, ARCHITECTURE §8).
/// No media-package type appears here; the Android implementation is
/// `DefaultPlayerService` over the video_player backend, and an iOS
/// implementation can sit behind the same interface (D5).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/result.dart';
import '../domain/stream_selection.dart';
import 'player_types.dart';
import 'sprite_scrubber.dart';

export 'player_types.dart';

abstract interface class PlayerService {
  /// Current render state.
  ValueListenable<PlayerSnapshot> get state;

  /// Every media failure in order, including ones recovered by fallback.
  Stream<MediaFailure> get failures;

  /// Opens [request.first]; on failure falls back through the domain chain
  /// (`StreamFallbackTracker`: decoder-class errors only, never for forced
  /// modes). Returns the source that is playing, or the failure shown.
  /// A newer [open] cancels an older one (it returns [CancelledFailure]).
  Future<Result<PlaybackSource>> open(PlayerOpenRequest request);

  /// Starts or resumes playback. After [stop] this prepares the stopped
  /// source again at the position it was stopped at, then plays.
  Future<void> play();
  Future<void> pause();

  /// Frees the native player (its decoder and buffers) but keeps the
  /// service usable: the source and position are remembered, [play]
  /// prepares them again and [open] works as usual. Status becomes
  /// [PlayerStatus.stopped]. Does nothing when nothing is open.
  Future<void> stop();

  /// Repeats the item natively (the native player loops) while
  /// [looping] is true; a looping item never reports `completed`. For
  /// server MP4/WEBM transcodes the native loop is used whenever the
  /// stream starts at 0; a stream reopened at `start=` (after a seek) is
  /// reopened at 0 once when it ends. Stays set across [open], seeks and
  /// fallback sources for the rest of this service's life.
  Future<void> setLooping(bool looping);

  /// Seeks. For server MP4/WEBM transcodes this reopens the stream at
  /// `start=<seconds>` (the only seek Stash offers for them).
  Future<Result<void>> seekTo(Duration position);

  /// Playback speed (fork speed options 0.25-2.0; 1 = normal). It stays
  /// for the rest of this service's life, also across seeks that reopen
  /// the stream and across fallback sources.
  Future<Result<void>> setPlaybackSpeed(double speed);

  Future<Result<List<AudioTrackInfo>>> audioTracks();
  Future<Result<void>> selectAudioTrack(String id);
  Future<Result<List<VideoTrackInfo>>> videoTracks();

  /// Null returns to automatic quality.
  Future<Result<void>> selectVideoTrack(String? id);

  /// Sidecar caption files offered for the open source.
  List<SubtitleSource> get captionOptions;

  /// Turns a sidecar caption on (downloaded through the key-scoped relay)
  /// or off (null).
  Future<Result<void>> selectCaption(SubtitleSource? caption);

  /// Loads the sprite scrubber for a scene thumbnail VTT URL.
  Future<Result<SpriteScrubber>> loadScrubber(Uri vttUrl);

  /// The render surface. It can be placed in any route and any size; the
  /// native player is never recreated by doing so.
  Widget buildSurface({Key? key});

  Future<void> dispose();
}

/// A separate interface so other services (test fakes) need not implement
/// it.
abstract interface class PlayerHeldOpen {
  /// The latest open asked to play but ended paused: a pause arrived while
  /// it ran, or the app was not in front.
  bool get openHeld;
}

/// Output volume of a player service. A separate interface so services
/// that never change volume (the main player, test fakes) need not
/// implement it; the Feed's muted inline previews use it (F4).
abstract interface class PlayerVolumeControl {
  /// Current volume, 0 (muted) .. 1.
  double get volume;

  /// Sets the volume (clamped to 0..1). It stays for the rest of the
  /// service's life, across seeks that reopen the stream, fallback
  /// sources and [PlayerService.stop] / play.
  Future<void> setVolume(double volume);
}

/// Watch-page playback (investigation watch-start-seek-20261004, F1 and
/// F2a). A separate interface so other services (test fakes) need not
/// implement it; only the watch page turns it on, for the players it
/// creates itself (never a Feed card's player it adopts, nor Reels, Feed
/// or wall previews).
abstract interface class PlayerWatchMode {
  /// On: every later open keeps a back buffer sized by the file's rate
  /// (seeks back of up to ~30 s need no new request) and starts at its
  /// start point directly (no load at 0 first; playing as soon as ready).
  void setWatchMode(bool on);
}
