part of 'default_player_service.dart';

/// Watch mode of [DefaultPlayerService] ([PlayerWatchMode]; investigation
/// watch-start-seek-20261004).
///
/// * F1, back buffer: the watch page's player keeps [watchBackBuffer] of
///   video behind the playhead (media3 keeps it from the keyframe before),
///   so a skip back or a short rewind is served from memory instead of a
///   new request through the relay. Sized by the file's rate so it holds
///   at most [watchBackBufferBytes] (60 MB, owner D200: the library sits
///   on a NAS, so re-reads cost most): 30 s up to 16 Mbit/s, 12 s for a
///   40 Mbit/s 4K file (a skip back of 10 s stays in memory), never under
///   2 s. Memory: media3 counts
///   the back buffer inside the same per-player byte target (its default,
///   ~131 MB of video plus audio), so a player never holds more than
///   before at high rates (the forward buffer gives way); at 1080p rates
///   it holds up to 60 MB more than without it (plus at most one keyframe
///   interval). One such player at a time (the watch page); Feed, Reels,
///   wall and viewer clips keep none.
/// * F2a, start at the point: the player is created with the start point
///   sought while it prepares and asked to play before it is ready
///   ([BackendStartAt]), so a resumed video is not loaded at 0 first and
///   the ready -> Dart -> play round trip is gone. Failures, stalls and
///   the first-frame rule are unchanged (D150, D199).
extension _WatchMode on DefaultPlayerService {
  /// [p] can start at its point and this open is a watch-mode open of a
  /// direct file.
  bool _startsAt(BackendPlayer p, bool progressive) =>
      _watch &&
      !progressive &&
      p is BackendStartAt &&
      (p as BackendStartAt).startsAtPoint;

  /// Longest wait for a source to become ready. A watch-mode start at a
  /// point loads the start point inside that wait, which the old open did
  /// after it (its seek ran under the first-frame watchdog), so it gets
  /// both budgets (review r1 N4): a slow far resume is not called stalled
  /// sooner than before.
  Duration _prepareTimeout(bool direct, Duration at) =>
      direct && at > Duration.zero
      ? initTimeout + firstFrameTimeout
      : initTimeout;
}

/// Most bytes of video the watch page keeps behind the playhead.
const int watchBackBufferBytes = 60 * 1000 * 1000;

/// Longest and shortest back buffer.
const Duration watchBackBufferMax = Duration(seconds: 30);
const Duration watchBackBufferMin = Duration(seconds: 2);

/// Back buffer when the file's rate is unknown: 60 MB holds it up to
/// 120 Mbit/s, so an unknown file never keeps more than D200's 60 MB
/// (review r1 N8).
const Duration watchBackBufferUnknown = Duration(seconds: 4);

/// The watch page's back buffer for [scene]: [watchBackBufferBytes] worth
/// of its video, between [watchBackBufferMin] and [watchBackBufferMax].
/// O(1).
Duration watchBackBuffer(PlayableScene scene) {
  final double? rate = scene.bytesPerSecond;
  if (rate == null || !rate.isFinite || rate <= 0) {
    return watchBackBufferUnknown;
  }
  final int ms = (watchBackBufferBytes / rate * 1000).floor();
  return Duration(
    milliseconds: ms.clamp(
      watchBackBufferMin.inMilliseconds,
      watchBackBufferMax.inMilliseconds,
    ),
  );
}
