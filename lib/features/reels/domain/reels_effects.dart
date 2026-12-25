import 'reels_pool_policy.dart';
import 'reels_prefs.dart';
import 'reels_state.dart';

/// Work the Reels controller asks the screen/app to do, in order.
///
/// Page-work effects carry the flow `epoch`; the shell reports their results
/// back with the same epoch. When the flows restart the controller emits
/// [ReelsCancelPageWork] and ignores results of older epochs.
sealed class ReelsEffect {
  const ReelsEffect();

  List<Object?> get props;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is ReelsEffect &&
      _deepEq(other.props, props);

  @override
  int get hashCode => Object.hash(runtimeType, Object.hashAll(props));

  @override
  String toString() => '$runtimeType${props.isEmpty ? '' : props}';
}

bool _deepEq(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEq(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

/// Load all saved filters; report the SCENES ones (`ReelsViewModel.kt:81-89`).
final class ReelsLoadSavedFilters extends ReelsEffect {
  const ReelsLoadSavedFilters();
  @override
  List<Object?> get props => const [];
}

/// Run `findScenes(filter, scene_filter)` with the app's scene list fragment;
/// the query layer must not re-randomize (`useRandom = false`).
final class ReelsFetchScenes extends ReelsEffect {
  const ReelsFetchScenes(this.request);
  final ReelsPageRequest request;
  @override
  List<Object?> get props => [
    request.requestId,
    request.page,
    request.sort,
    request.append,
  ];
}

/// Write [prefs] to the `reels_prefs` store.
final class ReelsPersistPrefs extends ReelsEffect {
  const ReelsPersistPrefs(this.prefs);
  final ReelsPrefs prefs;
  @override
  List<Object?> get props => [prefs];
}

/// Load and prepare one page (paused), optionally pre-caching.
class ReelsPrepareStep {
  const ReelsPrepareStep(this.page, this.sceneId, {required this.preCache});
  final int page;
  final String sceneId;
  final bool preCache;

  @override
  bool operator ==(Object other) =>
      other is ReelsPrepareStep &&
      other.page == page &&
      other.sceneId == sceneId &&
      other.preCache == preCache;

  @override
  int get hashCode => Object.hash(page, sceneId, preCache);

  @override
  String toString() => 'Prepare($page:$sceneId${preCache ? ',cache' : ''})';
}

/// Preload pass for a new target page (REELS-PORT-SPEC §5.1). Run the steps
/// two at a time, forward neighbour first (perf/reels-feed-load): full
/// scene query (15 s timeout), stream decision
/// (mode "Choose"), prepare with play-when-ready off, then pre-cache when
/// asked. A failed step is skipped. Report each prepared page with
/// `ReelsPagePrepared`, then `ReelsPreloadFinished`.
final class ReelsPreloadPages extends ReelsEffect {
  const ReelsPreloadPages(this.epoch, this.steps);
  final int epoch;
  final List<ReelsPrepareStep> steps;
  @override
  List<Object?> get props => [epoch, steps];
}

/// Settled page had no media item: load and prepare it now; report
/// `ReelsPagePrepared` on success, then `ReelsSettlePrepareFinished`.
final class ReelsPrepareSettled extends ReelsEffect {
  const ReelsPrepareSettled(this.epoch, this.page, this.sceneId);
  final int epoch;
  final int page;
  final String sceneId;
  @override
  List<Object?> get props => [epoch, page, sceneId];
}

/// Play-when-ready on for the player of [page].
final class ReelsPlay extends ReelsEffect {
  const ReelsPlay(this.page, {this.paused = false});
  final int page;

  /// The reel is shown where it was, not started.
  final bool paused;
  @override
  List<Object?> get props => [page, paused];
}

/// Play-when-ready off for the player of [page].
final class ReelsPause extends ReelsEffect {
  const ReelsPause(this.page);
  final int page;
  @override
  List<Object?> get props => [page];
}

/// Repeat one (true) or no repeat (false) for the player of [page].
final class ReelsSetRepeat extends ReelsEffect {
  const ReelsSetRepeat(this.page, {required this.repeatOne});
  final int page;
  final bool repeatOne;
  @override
  List<Object?> get props => [page, repeatOne];
}

/// Stop (keep media) the players in [slots] if created.
final class ReelsStopSlots extends ReelsEffect {
  const ReelsStopSlots(this.slots);
  final List<int> slots;
  @override
  List<Object?> get props => [slots];
}

/// Stop every player and clear its media.
final class ReelsStopAndClearAll extends ReelsEffect {
  const ReelsStopAndClearAll();
  @override
  List<Object?> get props => const [];
}

/// Screen left: stop and release every player.
final class ReelsReleaseAll extends ReelsEffect {
  const ReelsReleaseAll();
  @override
  List<Object?> get props => const [];
}

/// Fetch full scene data of the settled page; report
/// `ReelsSettledSceneLoaded` (markers null when missing or failed).
final class ReelsFetchSettledScene extends ReelsEffect {
  const ReelsFetchSettledScene(this.epoch, this.page, this.sceneId);
  final int epoch;
  final int page;
  final String sceneId;
  @override
  List<Object?> get props => [epoch, page, sceneId];
}

/// Create a watch tracker for [sceneId] attached to the player of [page]
/// (see `ReelsWatchTrackers.start`).
final class ReelsStartWatchTracker extends ReelsEffect {
  const ReelsStartWatchTracker(this.page, this.sceneId);
  final int page;
  final String sceneId;
  int get slot => ReelsPoolPolicy.slotFor(page);
  @override
  List<Object?> get props => [page, sceneId];
}

/// Release the current tracker with the current position of the player of
/// [page] (`ReelsWatchTrackers.releaseCurrent`).
final class ReelsReleaseWatchTracker extends ReelsEffect {
  const ReelsReleaseWatchTracker(this.page);
  final int page;
  @override
  List<Object?> get props => [page];
}

/// Cancel running preload / settle work (the page flows restart).
final class ReelsCancelPageWork extends ReelsEffect {
  const ReelsCancelPageWork();
  @override
  List<Object?> get props => const [];
}

/// Animated scroll of the swipe list.
final class ReelsAnimateToPage extends ReelsEffect {
  const ReelsAnimateToPage(this.page);
  final int page;
  @override
  List<Object?> get props => [page];
}

/// Instant jump of the swipe list.
final class ReelsScrollToPage extends ReelsEffect {
  const ReelsScrollToPage(this.page);
  final int page;
  @override
  List<Object?> get props => [page];
}

/// Seek the player of [page].
final class ReelsSeek extends ReelsEffect {
  const ReelsSeek(this.page, this.positionMs);
  final int page;
  final int positionMs;
  @override
  List<Object?> get props => [page, positionMs];
}

/// Playback speed of the player of [page] (hold = 2x, D51.2).
final class ReelsSetSpeed extends ReelsEffect {
  const ReelsSetSpeed(this.page, this.speed);
  final int page;
  final double speed;
  @override
  List<Object?> get props => [page, speed];
}

/// Output volume of every Reels player, now and for players made later
/// (D51.2).
final class ReelsApplyVolume extends ReelsEffect {
  const ReelsApplyVolume(this.volume);
  final double volume;
  @override
  List<Object?> get props => [volume];
}

/// Long-press haptic tick (hold for 2x).
final class ReelsHaptic extends ReelsEffect {
  const ReelsHaptic();
  @override
  List<Object?> get props => const [];
}

/// Load full scene data for the info overlay; report
/// `ReelsSceneDetailLoaded`.
final class ReelsLoadSceneDetail extends ReelsEffect {
  const ReelsLoadSceneDetail(this.sceneId);
  final String sceneId;
  @override
  List<Object?> get props => [sceneId];
}

/// Leave the Reels screen.
final class ReelsNavigateBack extends ReelsEffect {
  const ReelsNavigateBack();
  @override
  List<Object?> get props => const [];
}

/// Open a performer / studio / tag page from the info overlay.
final class ReelsNavigate extends ReelsEffect {
  const ReelsNavigate(this.destination);
  final Object destination;
  @override
  List<Object?> get props => [destination];
}
