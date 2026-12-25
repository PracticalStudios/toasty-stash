/// Runs the Reels controller (packet P4.4b): feeds it intents, carries out
/// its effects (server reads, prefs, the player pool, the swipe list) and
/// reports their results back. Lives per server for the app run, so the
/// list, sort, filter and last position survive leaving the screen
/// (REELS-PORT-SPEC §4; D17 fix 4).
library;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/saved_filter.dart';
import '../../player/domain/play_accounting.dart'
    show NowMs, PlayActivityTracker;
import '../../player/service/player_service.dart';
import '../../player/service/video_activity.dart' show VideoActivity;
import '../data/reels_prefs_store.dart';
import '../data/reels_source.dart';
import '../domain/reels_domain.dart';
import 'reels_players.dart';

/// One Reels page from the shared "For you" engine: a full load
/// ([ReelsPageRequest.append] false) starts its list over.
typedef ReelsForYouPages = Future<Result<List<SceneCard>>> Function(
  ReelsPageRequest request,
);

/// What the swipe list and the app do for the runtime.
abstract interface class ReelsScreenHost {
  void jumpToPage(int page);
  void animateToPage(int page);

  /// Back with no overlay open: leave Reels.
  void navigateBack();

  /// Performer / studio / tag from the info overlay.
  void navigate(Object destination);
  void haptic();
}

/// An entity the info overlay opens (performer, studio or tag page).
class ReelsDestination {
  const ReelsDestination(this.kind, this.id, this.name);

  /// `performer`, `studio` or `tag` (the Browse kind segment).
  final String kind;
  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is ReelsDestination &&
      other.kind == kind &&
      other.id == id &&
      other.name == name;

  @override
  int get hashCode => Object.hash(kind, id, name);
}

/// Inputs the screen hands over when it is shown.
class ReelsScreenInputs {
  const ReelsScreenInputs({
    required this.createPlayer,
    required this.skip,
    required this.savePlayHistory,
    required this.serverTrackActivity,
    this.tracking,
    this.maxLivePlayers = ReelsPoolPolicy.poolSize,
  });

  final PlayerService Function() createPlayer;

  /// Most Reels players holding a native player at once: the device
  /// limit (ADR-08), at most 3.
  final int maxLivePlayers;
  final ReelsSkipAmounts skip;
  final bool savePlayHistory;
  final bool serverTrackActivity;
  final ReelsTracking? tracking;
}

/// Where Reels was when the app was left (hidden), kept in memory only.
class _Place {
  _Place({
    required this.sceneId,
    required this.generation,
    required this.positionMs,
    required this.durationMs,
    required this.paused,
  });
  final String sceneId;
  final int generation;
  final int positionMs;
  final int durationMs;
  bool paused;
  int playMs = 0;
  bool counted = false;
}

/// The controller plus everything its effects need. Widgets listen to it.
///
/// Memory: O(n) scene cards for n listed scenes (20 per page) and at most
/// [detailCacheSize] full scenes. Each intent is O(1) plus the
/// controller's own cost.
class ReelsRuntime extends ChangeNotifier {
  ReelsRuntime({
    required this.source,
    required this.store,
    required this.now,
    this.forYou,
    this.prefetch,
    math.Random? random,
    RedactingLogger? log,
  }) : _random = random ?? math.Random(),
       _log = log ?? logger {
    _controller = ReelsController(
      now: now,
      nextSeed: (int limit) => _random.nextInt(limit),
    );
  }

  /// Full scenes kept for the settled page and the info overlay.
  static const int detailCacheSize = 8;

  /// Settled player position poll (`ReelsPage.kt:349-361`).
  static const Duration samplePeriod = ReelsProgressStyle.positionPollInterval;

  /// Reads the active session's source at call time.
  final ReelsSource? Function() source;

  /// The session relay's video start pre-fetch (D44.3), read at call time
  /// (the relay is replaced when its worker dies); null in tests.
  final VideoStartPrefetch? Function()? prefetch;

  /// Pages of the shared "For you" engine (D36.3), used instead of the
  /// server read while the sort is "For you". Null: that sort reads
  /// nothing.
  final ReelsForYouPages? forYou;
  final ReelsPrefsStore? store;
  final NowMs now;
  final math.Random _random;
  final RedactingLogger _log;

  late final ReelsController _controller;
  final Map<String, SceneCard> _cards = <String, SceneCard>{};
  final LinkedHashMap<String, SceneDetail> _details =
      LinkedHashMap<String, SceneDetail>();

  ReelsPlayers? _players;
  _Place? _place;
  ReelsScreenHost? _host;
  ReelsScreenInputs? _inputs;
  Timer? _sampler;

  bool _starting = false;
  bool _disposed = false;
  bool _dispatching = false;
  final List<ReelsIntent> _queue = <ReelsIntent>[];

  /// Failure of the last full load; null once one succeeds.
  Failure? loadFailure;

  /// The info overlay's scene could not be loaded.
  bool infoMissing = false;

  ReelsState get state => _controller.state;
  bool get started => state.started;
  ReelsPlayers? get players => _players;
  bool get onScreen => _players != null;

  /// Card of a listed scene.
  SceneCard? card(String id) => _cards[id];

  /// Full scene, when loaded.
  SceneDetail? detail(String? id) => id == null ? null : _details[id];

  /// Scene id of [page], or null outside the list.
  String? sceneAt(int page) {
    final List<String> ids = state.sceneIds;
    return page >= 0 && page < ids.length ? ids[page] : null;
  }

  // ------------------------------------------------------------ lifecycle

  /// First open (Kotlin view-model `init`): reads the prefs, then starts.
  Future<void> start() async {
    if (started || _starting || _disposed) return;
    _starting = true;
    Map<String, Object?> stored = const <String, Object?>{};
    try {
      stored = await store?.read() ?? stored;
    } catch (e) {
      _log.warn('Reels prefs could not be read');
    }
    _starting = false;
    if (_disposed || started) return;
    dispatch(ReelsStart(stored));
    // Entered before the prefs arrived: the screen state is made now.
    final ReelsScreenInputs? inputs = _inputs;
    if (inputs != null && state.screen == null) _enter(inputs);
  }

  /// The screen is shown (tab active, not covered, app in front).
  void enterScreen(ReelsScreenHost host, ReelsScreenInputs inputs) {
    if (_disposed) return;
    _host = host;
    _inputs = inputs;
    if (!started) {
      unawaited(start());
      return;
    }
    if (state.screen == null) _enter(inputs);
  }

  void _enter(ReelsScreenInputs inputs) {
    _aheadBack = false; // A new screen visit starts forward (N1).
    _Place? place = _place;
    // The list changed or the reel left it meanwhile: the old place is gone.
    if (place != null &&
        (place.generation != state.generation ||
            sceneAt(
                  ReelsPoolPolicy.initialPage(
                    state.currentIndex,
                    state.sceneIds.length,
                  ),
                ) !=
                place.sceneId)) {
      place = _place = null;
    }
    _players = ReelsPlayers(
      // D201 note: Reels holds the index build, muted or not.
      create: () => VideoActivity.shared.alwaysCounting(inputs.createPlayer()),
      loadScene: _loadDetail,
      accepts: (int epoch) => _controller.acceptsPageWork(epoch),
      wanted: _controller.wantsPreload,
      volume: () => state.effectiveVolume,
      onEnded: (int slot) => dispatch(ReelsPlayerEnded(slot)),
      tracking: inputs.tracking,
      maxLive: inputs.maxLivePlayers,
      prefetch: prefetch,
      resume: place == null
          ? null
          : (
              sceneId: place.sceneId,
              at: Duration(milliseconds: place.positionMs),
            ),
      carry: place == null
          ? null
          : (
              sceneId: place.sceneId,
              playMs: place.playMs,
              counted: place.counted,
            ),
      log: _log,
    );
    dispatch(
      ReelsScreenEntered(
        paused: place?.paused ?? false,
        positionMs: place?.positionMs ?? 0,
        durationMs: place?.durationMs ?? 0,
        skip: inputs.skip,
        savePlayHistory: inputs.savePlayHistory,
        serverTrackActivity: inputs.serverTrackActivity,
      ),
    );
    _sampler = Timer.periodic(samplePeriod, (_) => _sample());
  }

  /// The screen is hidden: players released, watch time saved.
  /// [keepPlace]: the app was left, so the next visit goes on where this
  /// one was.
  void leaveScreen({bool keepPlace = false}) {
    _inputs = null;
    _sampler?.cancel();
    _sampler = null;
    final _Place? place = keepPlace ? _placeNow() : null;
    final PlayActivityTracker? tracker = _players?.trackers?.current;
    if (state.screen != null) dispatch(const ReelsScreenLeft());
    if (place != null && tracker != null && tracker.sceneId == place.sceneId) {
      place
        ..playMs = tracker.totalPlayMs
        ..counted = tracker.playCountIncremented;
    }
    _place = place;
    final ReelsPlayers? p = _players;
    _players = null;
    if (p != null && !p.isDisposed) unawaited(p.dispose());
    _host = null;
  }

  _Place? _placeNow() {
    final ReelsScreen? sc = state.screen;
    if (sc == null) return _place;
    final String? id = sceneAt(sc.settledPage);
    if (id == null) return null;
    // A player still loading has no position of its own yet.
    final _Place? before = _place?.sceneId == id ? _place : null;
    final PlayerSnapshot? s = _players?.serviceOf(sc.settledPage)?.state.value;
    final bool loaded =
        sc.sceneInSlotOf(sc.settledPage) == id && (s?.isReady ?? false);
    final _Place place = _Place(
      sceneId: id,
      generation: state.generation,
      positionMs: loaded
          ? s!.position.inMilliseconds
          : (before?.positionMs ?? 0),
      durationMs: loaded
          ? s!.duration.inMilliseconds
          : (before?.durationMs ?? 0),
      paused:
          sc.isPaused ||
          (sc.settleJob?.held ?? false) ||
          sc.pausedPage == sc.settledPage,
    );
    if (before != null) {
      place
        ..playMs = before.playMs
        ..counted = before.counted;
    }
    return place;
  }

  /// The kept place would be heard if it went on.
  bool get placeWouldSound =>
      _place != null && !_place!.paused && state.effectiveVolume > 0;

  /// Headphones removed or other audio while away: it comes back paused.
  void holdPlace() => _place?.paused = true;

  /// Reels was left for another tab: nothing is kept.
  void dropPlace() => _place = null;

  /// Either tracking setting changed while shown.
  void trackingChanged({
    required bool savePlayHistory,
    required bool serverTrackActivity,
  }) {
    if (state.screen == null) return;
    dispatch(
      ReelsTrackingSettingsChanged(
        savePlayHistory: savePlayHistory,
        serverTrackActivity: serverTrackActivity,
      ),
    );
  }

  /// Tries the failed first load again (the controller's retry intent).
  /// Before the start ran (prefs still unread) it starts instead.
  Future<void> retry() async {
    if (_disposed) return;
    if (!started) return start();
    loadFailure = null;
    notifyListeners();
    dispatch(const ReelsRetryLoad());
  }

  void _sample() {
    final ReelsScreen? sc = state.screen;
    if (sc == null) return;
    final PlayerSnapshot? s = _players?.serviceOf(sc.settledPage)?.state.value;
    if (s != null) {
      dispatch(
        ReelsPositionSample(
          isPlaying: s.playing,
          positionMs: s.position.inMilliseconds,
          durationMs: s.duration.inMilliseconds,
        ),
      );
    }
  }

  // ------------------------------------------------------------ dispatch

  /// Feeds [intent] to the controller and runs its effects in order.
  /// Intents raised while effects run are queued.
  void dispatch(ReelsIntent intent) {
    if (_disposed) return;
    _queue.add(intent);
    if (_dispatching) return;
    _dispatching = true;
    bool changed = false;
    try {
      while (_queue.isNotEmpty) {
        final ReelsIntent next = _queue.removeAt(0);
        final ReelsState before = _controller.state;
        final List<ReelsEffect> fx = _controller.dispatch(next);
        changed = changed || !identical(before, _controller.state);
        for (final ReelsEffect e in fx) {
          _run(e);
        }
      }
    } finally {
      _dispatching = false;
    }
    if (changed && !_disposed) notifyListeners();
  }

  void _run(ReelsEffect e) {
    final ReelsPlayers? p = _players;
    final ReelsScreenHost? host = _host;
    switch (e) {
      case ReelsLoadSavedFilters():
        unawaited(_loadSavedFilters());
      case ReelsFetchScenes(:final ReelsPageRequest request):
        unawaited(_fetchScenes(request));
      case ReelsPersistPrefs(:final ReelsPrefs prefs):
        unawaited(_persist(prefs));
      case ReelsLoadSceneDetail(:final String sceneId):
        infoMissing = false;
        unawaited(_loadInfo(sceneId));
      case ReelsPreloadPages(
        :final int epoch,
        :final List<ReelsPrepareStep> steps,
      ):
        if (p == null) return;
        void report(ReelsIntent i) {
          if (!_disposed && identical(p, _players)) dispatch(i);
        }
        unawaited(
          p
              .preload(
                epoch,
                steps,
                (int page, String id) =>
                    report(ReelsPagePrepared(epoch, page, id)),
                ahead: _twoAhead(steps),
              )
              .whenComplete(() => report(ReelsPreloadFinished(epoch))),
        );
      case ReelsPrepareSettled(
        :final int epoch,
        :final int page,
        :final String sceneId,
      ):
        if (p == null) return;
        unawaited(
          // The settling reel reads its full window from now on, not from
          // its play (perf/reels-feed-load).
          p.prepareSettled(epoch, page, sceneId).then((bool ok) {
            if (_disposed || !identical(p, _players)) return;
            if (ok) dispatch(ReelsPagePrepared(epoch, page, sceneId));
            dispatch(ReelsSettlePrepareFinished(epoch));
          }),
        );
      case ReelsPlay(:final int page, :final bool paused):
        _place = null; // Its reel is prepared: the player holds the place.
        p?.play(page, paused: paused);
      case ReelsPause(:final int page):
        p?.pause(page);
      case ReelsSetRepeat(:final int page, :final bool repeatOne):
        p?.setRepeat(page, repeatOne: repeatOne);
      case ReelsStopSlots(:final List<int> slots):
        p?.stopSlots(slots);
      case ReelsStopAndClearAll():
        if (p != null) unawaited(p.stopAndClearAll());
      case ReelsReleaseAll():
        _players = null;
        if (p != null) unawaited(p.dispose());
      case ReelsSeek(:final int page, :final int positionMs):
        p?.seek(page, positionMs);
      case ReelsSetSpeed(:final int page, :final double speed):
        p?.setSpeed(page, speed);
      case ReelsApplyVolume(:final double volume):
        p?.setVolume(volume);
      case ReelsFetchSettledScene(
        :final int epoch,
        :final int page,
        :final String sceneId,
      ):
        unawaited(_fetchSettled(epoch, page, sceneId));
      case ReelsStartWatchTracker(:final int page, :final String sceneId):
        p?.startTracker(page, sceneId, _durationOf(sceneId));
      case ReelsReleaseWatchTracker(:final int page):
        p?.releaseTracker(page);
      case ReelsCancelPageWork():
        p?.cancelWork();
      case ReelsAnimateToPage(:final int page):
        host?.animateToPage(page);
      case ReelsScrollToPage(:final int page):
        host?.jumpToPage(page);
      case ReelsHaptic():
        host?.haptic();
      case ReelsNavigateBack():
        host?.navigateBack();
      case ReelsNavigate(:final Object destination):
        host?.navigate(destination);
    }
  }

  double? _durationOf(String id) =>
      _details[id]?.card.durationSeconds ?? _cards[id]?.durationSeconds;

  /// The swipe went back (toward page 0): remembered from the last pass
  /// whose target differed from the settled page, so the pass re-run at
  /// the settle (target = settled; planned on a later dispatch, when
  /// previousSettled already moved) keeps that swipe's direction. Forward
  /// again on entering the screen and on every new list (review r2 N1).
  bool _aheadBack = false;

  /// The list generation [_aheadBack] belongs to.
  int _aheadGeneration = -1;

  /// The page two from the landing reel (the target) in the swipe's
  /// direction, when the pass [steps] do not cover it (start cache only,
  /// see [ReelsPlayers.preload]). The direction is the target's side of
  /// the settled page, or, on the pass re-run at a settle, the direction
  /// of the swipe that settled there ([_aheadBack]). A jump measures from
  /// where it lands, not from where it left. O(steps).
  ReelsPrepareStep? _twoAhead(List<ReelsPrepareStep> steps) {
    final ReelsScreen? sc = state.screen;
    final List<String> ids = state.sceneIds;
    if (sc == null) return null;
    if (state.generation != _aheadGeneration) {
      _aheadGeneration = state.generation;
      _aheadBack = false;
    }
    final int settled = sc.settledPage;
    final int target = sc.targetPage;
    if (target != settled) _aheadBack = target < settled;
    final bool back = _aheadBack;
    final int page = target + (back ? -2 : 2);
    if (page < 0 || page >= ids.length) return null;
    for (final ReelsPrepareStep s in steps) {
      if (s.page == page) return null;
    }
    return ReelsPrepareStep(page, ids[page], preCache: true);
  }

  // ---------------------------------------------------------------- data

  Future<void> _loadSavedFilters() async {
    final ReelsSource? s = source();
    final Result<List<SavedFilter>> r = s == null
        ? const Err<List<SavedFilter>>(CancelledFailure())
        : await s.savedFilters();
    if (_disposed) return;
    switch (r) {
      case Ok<List<SavedFilter>>(:final List<SavedFilter> value):
        dispatch(ReelsSavedFiltersLoaded(value));
      case Err<List<SavedFilter>>(:final Failure failure):
        _log.info('Reels saved filters could not be loaded');
        dispatch(ReelsSavedFiltersFailed(failure));
    }
  }

  Future<void> _fetchScenes(ReelsPageRequest req) async {
    final ReelsSource? s = source();
    final ReelsForYouPages? fy = forYou;
    final Result<List<SceneCard>> r = ReelsSort.isForYou(req.sort)
        ? (fy == null
              ? const Err<List<SceneCard>>(CancelledFailure())
              : await fy(req))
        : s == null
        ? const Err<List<SceneCard>>(CancelledFailure())
        : await s.findScenes(req);
    if (_disposed) return;
    handleScenesResult(req, r);
  }

  /// Applies the answer to [req]. Review R11: only the request the
  /// controller still waits for may touch the runtime's own state (the
  /// failure shown and the card map); a stale answer changes nothing.
  /// Review R09: after a full load the card map keeps only what the new
  /// list, the players and the info overlay still use. O(n) for the n
  /// cards kept.
  @visibleForTesting
  void handleScenesResult(ReelsPageRequest req, Result<List<SceneCard>> r) {
    if (_disposed || state.inFlight?.requestId != req.requestId) return;
    switch (r) {
      case Ok<List<SceneCard>>(:final List<SceneCard> value):
        for (final SceneCard c in value) {
          _cards[c.id] = c;
        }
        if (!req.append) loadFailure = null;
        dispatch(
          ReelsScenesLoaded(req.requestId, <String>[
            for (final SceneCard c in value) c.id,
          ]),
        );
        if (!req.append) {
          _pruneCards(<String>[for (final SceneCard c in value) c.id]);
        }
      case Err<List<SceneCard>>(:final Failure failure):
        _log.info('Reels scenes could not be loaded: ${failure.id}');
        if (!req.append) loadFailure = failure;
        dispatch(ReelsScenesFailed(req.requestId));
        // Shown even when the state did not change otherwise.
        notifyListeners();
    }
  }

  /// Drops cards no longer needed: keeps the listed scenes, the scenes the
  /// players hold and the info overlay's scene (R09).
  void _pruneCards(List<String> listed) {
    final ReelsState st = state;
    final Set<String> keep = <String>{
      ...listed,
      ...st.sceneIds,
      ...?st.screen?.slotScene.whereType<String>(),
      ?st.sceneDetailId,
    };
    _cards.removeWhere((String id, SceneCard _) => !keep.contains(id));
  }

  /// Cards held now (tests: the map reaches a plateau).
  @visibleForTesting
  int get cardCount => _cards.length;

  Future<void> _persist(ReelsPrefs prefs) async {
    try {
      await store?.write(prefs);
    } catch (e) {
      _log.warn('Reels prefs could not be written');
    }
  }

  Future<Result<SceneDetail?>> _loadDetail(String id) async {
    final SceneDetail? have = _details[id];
    if (have != null) return Ok<SceneDetail?>(have);
    final ReelsSource? s = source();
    if (s == null) return const Err<SceneDetail?>(CancelledFailure());
    final Result<SceneDetail?> r = await s.sceneDetail(id);
    final SceneDetail? d = r.valueOrNull;
    if (d != null) {
      _details.remove(id);
      _details[id] = d;
      while (_details.length > detailCacheSize) {
        _details.remove(_details.keys.first);
      }
    }
    return r;
  }

  Future<void> _fetchSettled(int epoch, int page, String id) async {
    final Result<SceneDetail?> r = await _loadDetail(id);
    if (_disposed) return;
    final SceneDetail? d = r.valueOrNull;
    dispatch(
      ReelsSettledSceneLoaded(
        epoch,
        page,
        d == null
            ? null
            : <double>[for (final SceneMarkerCard m in d.markers) m.seconds],
      ),
    );
  }

  Future<void> _loadInfo(String id) async {
    final Result<SceneDetail?> r = await _loadDetail(id);
    if (_disposed) return;
    infoMissing = r.valueOrNull == null;
    dispatch(ReelsSceneDetailLoaded(infoMissing ? null : id));
    // Shown even when the state did not change otherwise.
    if (infoMissing) notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    leaveScreen();
    _disposed = true;
    super.dispose();
  }
}
