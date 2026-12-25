import '../../player/domain/play_accounting.dart';

/// Reels watch-time tracking (REELS-PORT-SPEC §9).
///
/// Reels, unlike Feed, saves watch time with `sceneSaveActivity` and adds a
/// play with `sceneAddPlay`, using the shared [PlayActivityTracker]
/// (`ReelsPage.kt:331-338`).
///
/// This class applies the controller's tracker effects:
/// - start: a new tracker for the settled page, attached to that page's
///   player slot;
/// - release: stop the current tracker and save with the given position.
///
/// D17 fixes 3 and 6: Kotlin dropped a live tracker without releasing it
/// when the scene list changed (`ReelsPage.kt:303`), leaving a second
/// tracker timing the same video; the controller now always releases
/// before starting another, so at most one tracker runs and watch time is
/// saved once. The controller starts trackers only when the app's "save
/// play history" and the server's "track activity" settings are both on.
///
/// Every tracker attached to a slot receives that slot's player events,
/// because Kotlin never removes a tracker from its player.
class ReelsWatchTrackers {
  ReelsWatchTrackers({required this.config, required this.now});

  final PlayAccountingConfig config;
  final NowMs now;

  final List<_Attached> _attached = [];
  PlayActivityTracker? _current;

  PlayActivityTracker? get current => _current;

  /// Trackers still running (at most the current one).
  List<PlayActivityTracker> get live => [
    for (final a in _attached)
      if (!a.tracker.isReleased) a.tracker,
  ];

  /// Starts the tracker for a settled page.
  PlayActivityTracker start({
    required int slot,
    required String sceneId,
    required double? sceneDurationSeconds,
    required PositionMs currentPosition,
    int carriedPlayMs = 0,
    bool playCounted = false,
  }) {
    final t = PlayActivityTracker(
      sceneId: sceneId,
      sceneDurationSeconds: sceneDurationSeconds,
      config: config,
      now: now,
      currentPosition: currentPosition,
      carriedPlayMs: carriedPlayMs,
      playCounted: playCounted,
    );
    _attached.add(_Attached(slot, t));
    _current = t;
    return t;
  }

  /// Kotlin `release(position)`: stop and save [positionMs] with the unsaved
  /// time. No-op without a current tracker.
  List<PlayActivityCommand> releaseCurrent(int positionMs) {
    final t = _current;
    _current = null;
    if (t == null) return const [];
    return t.releaseAt(positionMs);
  }

  /// Timer tick for every running tracker (each ticks every 1 s after 1 s).
  List<PlayActivityCommand> tick() => [for (final t in live) ...t.tick()];

  List<PlayActivityCommand> onIsPlayingChanged(int slot, bool isPlaying) => [
    for (final a in List.of(_attached))
      if (a.slot == slot) ...a.tracker.onIsPlayingChanged(isPlaying),
  ];

  List<PlayActivityCommand> onEnded(int slot) => [
    for (final a in List.of(_attached))
      if (a.slot == slot) ...a.tracker.onEnded(),
  ];

  /// Players released (screen left): nothing stays attached.
  void clearAll() {
    _attached.clear();
    _current = null;
  }
}

class _Attached {
  _Attached(this.slot, this.tracker);
  final int slot;
  final PlayActivityTracker tracker;
}
