/// The Reels 3-player pool at run time (REELS-PORT-SPEC §5, §6, §9):
/// runs the controller's player effects through [PlayerPool] and
/// [PlayerService] only, sets the native loop, reports video ends, keeps
/// the native players within the device limit, and feeds the watch
/// trackers.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../player/domain/play_accounting.dart';
import '../../player/domain/stream_fallback.dart'
    show quietRetryDelay, quietRetryLimit;
import '../../player/domain/stream_models.dart';
import '../../player/domain/stream_selection.dart';
import '../../player/service/playable_scene_mapper.dart';
import '../../player/service/player_pool.dart';
import '../../player/service/play_activity_sender.dart';
import '../../player/service/player_service.dart';
import '../../player/service/read_ahead.dart';
import '../../player/service/video_start_target.dart';
import '../domain/reels_domain.dart';
import 'reels_prepare_permits.dart';

part 'reels_players_retry.dart';

/// Watch-time tracking inputs (D17 fix 6 is decided by the controller;
/// the sender checks the settings again at send time).
class ReelsTracking {
  const ReelsTracking({
    required this.sender,
    required this.serverId,
    required this.config,
    required this.now,
  });

  final PlayActivitySender sender;

  /// Server the scenes come from; writes go only there (A10).
  final String? serverId;
  final PlayAccountingConfig config;
  final NowMs now;
}

/// Three players, one per slot (`page mod 3`), created lazily through a
/// [PlayerPool] keyed by slot. Lives while the Reels screen is shown.
///
/// At most [maxLive] of them hold a native player at once (ADR-08 device
/// limit, shared with every other player). Below 3 (low-memory devices,
/// limit 2) only the current page and the next one are kept prepared: the
/// page before is stopped (decoder freed), and the next page is prepared
/// once the current one settles when there was no room during the swipe.
///
/// Bandwidth (D84.12, the Feed's R76 policy): the settled reel reads at
/// most [ReadAhead.ahead] (30 s) past its playhead, every request of it
/// getting [ReadAhead.floor] (15 s) at once on start and seek; the prepared
/// neighbours only read [ReadAhead.heldBytes] (3 MiB) per request until
/// they settle. A page two or more away from the settled one is not given
/// a native player at all: only its start goes to the video start cache,
/// and it opens natively once it is next.
///
/// Memory: at most 3 player services, at most [maxLive] native players,
/// plus O(1) per slot. Each effect is O(1) except the preload pass,
/// O(steps) ≤ 3.
class ReelsPlayers {
  ReelsPlayers({
    required PlayerService Function() create,
    required this.loadScene,
    required this.accepts,
    required this.onEnded,
    required this.tracking,
    bool Function(int page)? wanted,
    double Function()? volume,
    int maxLive = ReelsPoolPolicy.poolSize,
    VideoStartPrefetch? Function()? prefetch,
    RedactingLogger? log,
  }) : // A named parameter cannot be private.
       // ignore: prefer_initializing_formals
       _prefetch = prefetch,
       maxLive = maxLive.clamp(1, ReelsPoolPolicy.poolSize),
       _wanted = wanted ?? _always,
       _volume = volume ?? _full,
       _log = log ?? logger,
       pool = PlayerPool(
         liveCap: ReelsPoolPolicy.poolSize,
         create: create,
         // D61 Off (maxLive 1): nothing is preloaded ahead.
         preloadDepth: maxLive > 1 ? ReelsPoolPolicy.poolSize - 1 : 0,
       ) {
    final ReelsTracking? t = tracking;
    if (t != null) {
      trackers = ReelsWatchTrackers(config: t.config, now: t.now);
      _tickTimer = Timer(t.config.initialDelay, () {
        _tick();
        _tickTimer = Timer.periodic(t.config.tickInterval, (_) => _tick());
      });
    }
  }

  final PlayerPool pool;

  /// Most slots holding a native player at once (device limit, at most 3).
  final int maxLive;

  /// Full scene of an id (streams for the player).
  final Future<Result<SceneDetail?>> Function(String id) loadScene;

  /// Whether page work of an epoch is still current (D17 fix 5).
  final bool Function(int epoch) accepts;

  /// Whether preparing a page is still useful (the controller's
  /// `wantsPreload`): a preload step whose page the swipe has moved away
  /// from is skipped, before its scene load and again before its native
  /// open (packet R15). Settle prepares are never skipped.
  final bool Function(int page) _wanted;
  static bool _always(int _) => true;

  /// Reels' output volume (level, or 0 when muted, D51.2), read when a
  /// slot's service is made.
  final double Function() _volume;
  static double _full() => 1;

  /// The player of a slot reached the end of a video that does not repeat.
  final void Function(int slot) onEnded;
  final ReelsTracking? tracking;
  final RedactingLogger _log;

  /// Video start pre-fetch of the session relay (D44.3), read at call
  /// time; null in tests without a relay.
  final VideoStartPrefetch? Function()? _prefetch;

  /// The stream [scene] opens with: its original file, with nothing
  /// checked first (D191, D193: main offers no other stream).
  static PlaybackSource? _source(PlayableScene scene) => originalSource(scene);

  /// Owner name of Reels pre-fetches (see [VideoStartPrefetch.retain]).
  static const String prefetchOwner = 'reels';

  /// Null when tracking inputs are missing (no server).
  ReelsWatchTrackers? trackers;
  Timer? _tickTimer;

  final List<PlayerService?> _slots = List<PlayerService?>.filled(
    ReelsPoolPolicy.poolSize,
    null,
  );
  final List<VoidCallback?> _listeners = List<VoidCallback?>.filled(
    ReelsPoolPolicy.poolSize,
    null,
  );
  final List<PlayerSnapshot> _last = List<PlayerSnapshot>.filled(
    ReelsPoolPolicy.poolSize,
    const PlayerSnapshot(),
  );
  final List<bool> _repeat = List<bool>.filled(
    ReelsPoolPolicy.poolSize,
    ReelsPoolPolicy.defaultRepeatOne,
  );

  final List<Future<bool>?> _openFuture = List<Future<bool>?>.filled(
    ReelsPoolPolicy.poolSize,
    null,
  );

  /// Scene the running or last successful [prepare] of each slot is for.
  final List<String?> _openFor = List<String?>.filled(
    ReelsPoolPolicy.poolSize,
    null,
  );

  /// Whether each slot's service holds a native player (opened and not
  /// stopped since).
  final List<bool> _holding = List<bool>.filled(
    ReelsPoolPolicy.poolSize,
    false,
  );

  /// Page last played (the settled page).
  int? _current;

  /// D150 quiet retry of the settled reel when it failed (Auto, the same
  /// pauses and cap as Watch), per slot.
  final List<Timer?> _retry = List<Timer?>.filled(
    ReelsPoolPolicy.poolSize,
    null,
  );
  final List<int> _retries = List<int>.filled(ReelsPoolPolicy.poolSize, 0);

  /// Next page skipped during a swipe for lack of room (limit below 3);
  /// prepared once the target settles.
  ({int epoch, ReelsPrepareStep step, void Function(int, String) done})?
  _deferred;

  /// Bumped by [cancelWork]: running preload / settle work stops.
  int _work = 0;
  bool _disposed = false;

  bool get isDisposed => _disposed;

  /// Services created so far and not released (tests, diagnostics).
  int get liveCount => _slots.whereType<PlayerService>().length;

  /// Slots holding a native player now (tests, diagnostics).
  int get holdingCount => _holding.where((bool h) => h).length;

  bool get _limited => maxLive < ReelsPoolPolicy.poolSize;

  /// D61 "Preload next videos" Off keeps only the current reel live
  /// (maxLive 1, ReelsPoolPolicy caps are 2+ on every device): the pool
  /// preloads no neighbour and writes no neighbour's start to the video
  /// start cache.
  bool get _preloadEnabled => maxLive > 1;

  static String _key(int slot) => 'reels-slot-$slot';

  /// The service of [page]'s slot, if created.
  PlayerService? serviceOf(int page) {
    final int slot = ReelsPoolPolicy.slotFor(page);
    return slot < 0 ? null : _slots[slot];
  }

  PlayerService _acquire(int slot) {
    final PlayerService? have = _slots[slot];
    if (have != null) return have;
    final PlayerService svc = pool.acquire(_key(slot));
    _slots[slot] = svc;
    _last[slot] = svc.state.value;
    void listener() => _onSnapshot(slot, svc);
    _listeners[slot] = listener;
    svc.state.addListener(listener);
    // Players start repeating one item (`ReelsPlayerPool.kt:122`).
    unawaited(svc.setLooping(_repeat[slot]));
    _applyVolume(svc, _volume());
    return svc;
  }

  void _detach(int slot) {
    final PlayerService? svc = _slots[slot];
    final VoidCallback? l = _listeners[slot];
    if (svc != null && l != null) svc.state.removeListener(l);
    _slots[slot] = null;
    _listeners[slot] = null;
    _openFuture[slot] = null;
    _openFor[slot] = null;
    _endRetry(slot);
    _holding[slot] = false;
    _last[slot] = const PlayerSnapshot();
  }

  /// Frees the native player of [slot]; the service stays (its next play
  /// prepares the source again) and a later [prepare] opens it again.
  void _stopSlot(int slot) {
    final PlayerService? svc = _slots[slot];
    if (svc == null) return;
    _holding[slot] = false;
    _openFuture[slot] = null;
    _openFor[slot] = null;
    unawaited(svc.stop());
  }

  /// Read-ahead policy of [slot] (D84.12, Feed R76): the settled reel's
  /// slot plays and reads a window ahead; every other one is held to its
  /// start. O(1).
  void _readAhead(int slot) {
    final PlayerService? svc = _slots[slot];
    if (svc is! PlayerReadAhead) return;
    final int? cur = _current;
    final bool settled = cur != null && ReelsPoolPolicy.slotFor(cur) == slot;
    (svc as PlayerReadAhead).setReadAhead(
      settled ? ReadAhead.window : ReadAhead.held,
    );
  }

  /// Room for one more native player in [slot]: at the limit another
  /// slot is stopped, the current page's only when no other can go.
  void _makeRoom(int slot) {
    if (_holding[slot] || holdingCount < maxLive) return;
    final int? cur = _current;
    final int curSlot = cur == null ? -1 : ReelsPoolPolicy.slotFor(cur);
    for (final bool spareCurrent in <bool>[true, false]) {
      for (int s = 0; s < ReelsPoolPolicy.poolSize; s++) {
        if (holdingCount < maxLive) return;
        if (s == slot || !_holding[s]) continue;
        if (spareCurrent && s == curSlot) continue;
        _stopSlot(s);
      }
    }
  }

  /// [slot] can take a native player without stopping another slot.
  bool _hasRoom(int slot) => _holding[slot] || holdingCount < maxLive;

  // ----------------------------------------------------------- page work

  /// Most preload steps preparing at once (perf/reels-feed-load): the
  /// steps of a pass no longer wait for each other's READY (up to the 20 s
  /// open timeout) but run two at a time, the forward neighbour first.
  /// The bound holds across passes and counts only NEW opens
  /// ([ReelsPreparePermits]). [maxLive] still bounds the players.
  static const int parallelPrepares = 2;

  /// The latest preload pass, and the places of its steps.
  int _pass = 0;
  final ReelsPreparePermits _permits = ReelsPreparePermits(parallelPrepares);

  /// The settle of [page] began (perf/reels-feed-load): it is the current
  /// reel from now on, before its prepare ends, so its open reads the full
  /// window at once ([ReadAhead.window]: 15 s per request, 30 s ahead)
  /// instead of the held neighbour allowance. A slot still opening this
  /// scene gets the window at once (the relay applies a cap change to
  /// requests already streaming); a slot holding another scene gets it
  /// right before its own open. Every other slot is held. O(1).
  Future<bool> prepareSettled(int epoch, int page, String sceneId) {
    if (_disposed) return Future<bool>.value(false);
    _current = page;
    final int slot = ReelsPoolPolicy.slotFor(page);
    for (int s = 0; s < ReelsPoolPolicy.poolSize; s++) {
      if (s == slot && _openFor[s] != sceneId) continue;
      _readAhead(s);
    }
    return prepare(epoch, page, sceneId);
  }

  /// Loads and prepares [sceneId] paused in the slot of [page]. False when
  /// the scene could not be loaded or the work went stale. A second call
  /// for the scene a slot is already opening waits for that open.
  ///
  /// A [neighbour] prepare (a preload step) gives up after the scene load
  /// when the page is no longer wanted, before any native player work.
  Future<bool> prepare(
    int epoch,
    int page,
    String sceneId, {
    bool neighbour = false,
    bool preCache = false,
  }) {
    final int slot = ReelsPoolPolicy.slotFor(page);
    if (slot < 0 || _disposed) return Future<bool>.value(false);
    final Future<bool>? running = _openFuture[slot];
    // A slot whose open failed is opened again (a swipe back to a failed
    // reel recovers it), never kept as done.
    final bool failed = _slots[slot]?.state.value.status == PlayerStatus.failed;
    if (running != null && _openFor[slot] == sceneId && !failed) {
      return running;
    }
    if (_openFor[slot] != sceneId) _endRetry(slot);
    final Future<bool> f = _prepare(
      epoch,
      slot,
      sceneId,
      stillWanted: neighbour ? () => _wanted(page) : null,
      preCache: preCache,
    );
    _openFuture[slot] = f;
    _openFor[slot] = sceneId;
    // A failed prepare is not remembered, so a later one tries again.
    unawaited(
      f.then((bool ok) {
        if (!ok && identical(_openFuture[slot], f)) {
          _openFuture[slot] = null;
          _openFor[slot] = null;
        }
      }),
    );
    return f;
  }

  Future<bool> _prepare(
    int epoch,
    int slot,
    String sceneId, {
    bool Function()? stillWanted,
    bool preCache = false,
  }) async {
    final int work = _work;
    Result<SceneDetail?> r;
    try {
      r = await loadScene(sceneId).timeout(ReelsPoolPolicy.sceneLoadTimeout);
    } on TimeoutException {
      _log.info('Reels scene load timed out');
      return false;
    }
    // D17 fix 5: stale work never reaches a player.
    if (_disposed || work != _work || !accepts(epoch)) return false;
    // R15: the swipe moved on while the scene loaded; no native work.
    if (stillWanted != null && !stillWanted()) return false;
    final SceneDetail? detail = r.valueOrNull;
    if (detail == null) return false;
    final PlayableScene scene = playableSceneFromDetail(detail);
    final PlaybackSource? first = _source(scene);
    if (first == null) return false;
    // D44.3 (`ReelsPlayerPool.preCacheVideo`): the first 2 MiB go to the
    // video start cache before the native open; the open's own request
    // waits for this download instead of fetching the same bytes again.
    if (preCache) _startPrefetch(sceneId, scene, first);
    final PlayerService svc = _acquire(slot);
    _makeRoom(slot);
    _holding[slot] = true;
    // D84.12: the cap is in place before the native open, so the player's
    // first request is already capped.
    _readAhead(slot);
    // Prepared once the player has the item, paused (Kotlin
    // `setMediaItem` + `prepare`). A failed open still counts: the page
    // shows the failure.
    await svc.open(
      PlayerOpenRequest(scene: scene, first: first, autoPlay: false),
    );
    if (_disposed || work != _work) return false;
    return true;
  }

  void _startPrefetch(String sceneId, PlayableScene scene, PlaybackSource? s) {
    final ({Uri url, String key})? t = videoStartTarget(scene, s);
    final VideoStartPrefetch? p = _prefetch?.call();
    if (t == null || p == null) return;
    p.prefetch(owner: prefetchOwner, tag: sceneId, url: t.url, key: t.key);
  }

  /// Pre-fetches the start of a page that gets no native player now (no
  /// room below 3 players, or two or more pages away from the settled
  /// reel): it opens from local bytes when it settles.
  ///
  /// [ahead] (the page two ahead, see [preload]) is not one the swipe
  /// heads to, so it skips the wanted check; the next pass's retain stops
  /// its download when it is no longer useful.
  Future<void> _preCacheOnly(
    int epoch,
    ReelsPrepareStep s, {
    bool ahead = false,
  }) async {
    final int work = _work;
    if (_prefetch?.call() == null) return;
    final Result<SceneDetail?> r;
    try {
      r = await loadScene(s.sceneId).timeout(ReelsPoolPolicy.sceneLoadTimeout);
    } catch (_) {
      return;
    }
    if (_disposed ||
        work != _work ||
        !accepts(epoch) ||
        (!ahead && !_wanted(s.page))) {
      return;
    }
    final SceneDetail? detail = r.valueOrNull;
    if (detail == null) return;
    final PlayableScene scene = playableSceneFromDetail(detail);
    _startPrefetch(s.sceneId, scene, _source(scene));
  }

  /// Opens the original of [slot]'s failed reel again at its position (a
  /// quiet retry, or a swipe back to it); playing when it is the settled
  /// reel. No-op when the slot holds no player or no longer failed.
  Future<void> _reopen(int slot, String sceneId) async {
    if (slot < 0 || _disposed) return;
    final PlayerService? svc = _slots[slot];
    if (svc == null || !_holding[slot]) return;
    final Result<SceneDetail?> r;
    try {
      r = await loadScene(sceneId).timeout(ReelsPoolPolicy.sceneLoadTimeout);
    } on TimeoutException {
      return;
    }
    final SceneDetail? detail = r.valueOrNull;
    if (_disposed || detail == null || !identical(_slots[slot], svc)) return;
    final PlayableScene scene = playableSceneFromDetail(detail);
    final PlaybackSource? first = _source(scene);
    final PlayerSnapshot before = svc.state.value;
    if (first == null || before.status != PlayerStatus.failed) return;
    // A later prepare for the same scene is a no-op again.
    _openFor[slot] = sceneId;
    _openFuture[slot] = Future<bool>.value(true);
    await svc.open(
      PlayerOpenRequest(
        scene: scene,
        first: first,
        startAt: before.position,
        autoPlay: _isCurrent(slot),
      ),
    );
  }

  /// Runs a preload pass, [parallelPrepares] steps at a time, the target
  /// first, then the neighbour in the swipe's direction ([forwardFirst]);
  /// [onPrepared] for each prepared page. Stops when the work is
  /// cancelled.
  ///
  /// [ahead] is the page two ahead of the settled reel in the swipe's
  /// direction (item 7 of the 2026-10-04 Reels loading research): only its
  /// start goes to the video start cache, on every pass, so a fast double
  /// swipe lands on cached bytes. Data: at most 2 MiB per reel scrolled
  /// past, inside the start cache's budget.
  Future<void> preload(
    int epoch,
    List<ReelsPrepareStep> steps,
    void Function(int page, String sceneId) onPrepared, {
    ReelsPrepareStep? ahead,
  }) async {
    // D61 Off: only the settled reel is prepared (by ReelsPrepareSettled).
    if (!_preloadEnabled) {
      _prefetch?.call()?.retain(prefetchOwner, const <String>{});
      return;
    }
    final int work = _work;
    final int pass = ++_pass; // The older pass's waiting steps stop.
    _permits.wakeAll();
    bool stale() => _disposed || work != _work || pass != _pass;
    // Below 3 players: the page before is not prepared, and the next page
    // waits for the target to settle when there is no room now.
    int front = _current ?? -1;
    for (final ReelsPrepareStep s in steps) {
      if (!s.preCache && s.page > front) front = s.page;
    }
    // D44.3: start downloads of pages this pass no longer covers stop
    // (fast swipes); the target and its neighbours keep theirs.
    _prefetch?.call()?.retain(prefetchOwner, <String>{
      for (final ReelsPrepareStep s in steps) s.sceneId,
      ?ahead?.sceneId,
    });
    if (ahead != null) unawaited(_preCacheOnly(epoch, ahead, ahead: true));
    final List<ReelsPrepareStep> order = forwardFirst(steps, _current);
    int next = 0;
    Future<void> worker() async {
      while (next < order.length) {
        final ReelsPrepareStep s = order[next++];
        if (stale()) return;
        // R15: a page the swipe moved away from is not prepared.
        if (!_wanted(s.page)) continue;
        // D84.12 (Feed R76): a page two or more away from the settled reel
        // gets no native player yet; only its start goes to the video
        // start cache. It opens natively once it is the target or next.
        final int? cur = _current;
        if (s.preCache && cur != null && (s.page - cur).abs() > 1) {
          unawaited(_preCacheOnly(epoch, s));
          continue;
        }
        if (_limited && s.preCache) {
          if (s.page < front) continue;
          if (!_hasRoom(ReelsPoolPolicy.slotFor(s.page))) {
            _deferred = (epoch: epoch, step: s, done: onPrepared);
            unawaited(_preCacheOnly(epoch, s));
            continue;
          }
        }
        // Neighbours (Kotlin `preCacheVideo`, 1 MB there, 2 MiB here) also
        // get their start into the video start cache (D44.3).
        // Joining this scene's open already running takes no place (r3 B1).
        final bool joins =
            _openFuture[ReelsPoolPolicy.slotFor(s.page)] != null &&
            _openFor[ReelsPoolPolicy.slotFor(s.page)] == s.sceneId;
        if (!joins && !await _permits.take(stale)) return;
        if (await prepare(
          epoch,
          s.page,
          s.sceneId,
          neighbour: true,
          preCache: s.preCache,
        ).whenComplete(() => joins ? null : _permits.give())) {
          if (_disposed || work != _work) return;
          // A later prepare (a settle) took the slot over meanwhile: its
          // own report says what the slot holds.
          if (_openFor[ReelsPoolPolicy.slotFor(s.page)] != s.sceneId) {
            continue;
          }
          onPrepared(s.page, s.sceneId);
        }
      }
    }

    await Future.wait(<Future<void>>[
      for (int i = 0; i < parallelPrepares; i++) worker(),
    ]);
  }

  /// [steps] in start order: the target (the step that is not a
  /// pre-cache) first, then the neighbour in the swipe's direction
  /// (backward when the target is before the [settled] page), then the
  /// other one. O(steps) ≤ 3.
  @visibleForTesting
  static List<ReelsPrepareStep> forwardFirst(
    List<ReelsPrepareStep> steps,
    int? settled,
  ) {
    int? target;
    for (final ReelsPrepareStep s in steps) {
      if (!s.preCache) target = s.page;
    }
    final int from = target ?? settled ?? 0;
    final bool back = target != null && settled != null && target < settled;
    int rank(ReelsPrepareStep s) {
      if (!s.preCache) return 0;
      return (s.page > from) != back ? 1 : 2;
    }

    return List<ReelsPrepareStep>.of(steps)
      ..sort((ReelsPrepareStep a, ReelsPrepareStep b) => rank(a) - rank(b));
  }

  /// Drops running page work (the page flows restarted).
  void cancelWork() {
    _work++;
    _deferred = null;
    _permits.wakeAll();
    // Start downloads for the old page flow stop too (D44.3).
    _prefetch?.call()?.retain(prefetchOwner, const <String>{});
  }

  // ------------------------------------------------------------- players

  /// Plays the settled [page]. Below 3 players, every slot except this
  /// page's and the next page's is stopped, then a next page that was
  /// skipped for lack of room is prepared.
  void play(int page) {
    _current = page;
    final int slot = ReelsPoolPolicy.slotFor(page);
    // A swipe back to a reel whose open failed opens it again.
    final String? failedScene =
        slot >= 0 && serviceOf(page)?.state.value.status == PlayerStatus.failed
        ? _openFor[slot]
        : null;
    // The settled reel reads a window ahead; every other one is held to
    // its start (D84.12, Feed R76). Set before play resumes so a start or
    // seek is never held.
    for (int s = 0; s < ReelsPoolPolicy.poolSize; s++) {
      _readAhead(s);
    }
    if (_limited) {
      final Set<int> keep = <int>{
        ReelsPoolPolicy.slotFor(page),
        ReelsPoolPolicy.slotFor(page + 1),
      };
      for (int s = 0; s < ReelsPoolPolicy.poolSize; s++) {
        if (_holding[s] && !keep.contains(s)) _stopSlot(s);
      }
    }
    if (failedScene != null) {
      unawaited(_reopen(slot, failedScene));
    } else {
      unawaited(serviceOf(page)?.play());
    }
    final d = _deferred;
    _deferred = null;
    if (d != null && d.step.page == page + 1 && !_disposed) {
      final int work = _work;
      unawaited(
        prepare(d.epoch, d.step.page, d.step.sceneId).then((bool ok) {
          if (ok && !_disposed && work == _work) {
            d.done(d.step.page, d.step.sceneId);
          }
        }),
      );
    }
  }

  void pause(int page) => unawaited(serviceOf(page)?.pause());

  /// Playback speed of [page]'s player (hold = 2x, D51.2).
  void setSpeed(int page, double speed) =>
      unawaited(serviceOf(page)?.setPlaybackSpeed(speed));

  /// Output volume of every slot (D51.2); slots made later read it too.
  void setVolume(double volume) {
    for (final PlayerService? svc in _slots) {
      if (svc != null) _applyVolume(svc, volume);
    }
  }

  static void _applyVolume(PlayerService svc, double volume) {
    if (svc is! PlayerVolumeControl) return;
    final PlayerVolumeControl v = svc as PlayerVolumeControl;
    final double output = volume <= 0 ? 0 : 1.0;
    if (v.volume != output) unawaited(v.setVolume(output));
  }

  /// Native loop of [page]'s player (Kotlin repeat mode).
  void setRepeat(int page, {required bool repeatOne}) {
    final int slot = ReelsPoolPolicy.slotFor(page);
    if (slot < 0) return;
    _repeat[slot] = repeatOne;
    unawaited(_slots[slot]?.setLooping(repeatOne));
  }

  /// Kotlin `stop()`: the far players free their decoders and keep their
  /// item; playing one again prepares it again.
  void stopSlots(List<int> slots) {
    for (final int s in slots) {
      _stopSlot(s);
    }
  }

  void seek(int page, int positionMs) => unawaited(
    serviceOf(page)
        ?.seekTo(Duration(milliseconds: positionMs < 0 ? 0 : positionMs)),
  );

  /// Stops every player and clears its item (reload).
  Future<void> stopAndClearAll() async {
    cancelWork();
    final List<Future<void>> gone = <Future<void>>[];
    for (int s = 0; s < ReelsPoolPolicy.poolSize; s++) {
      if (_slots[s] == null) continue;
      _detach(s);
      gone.add(pool.release(_key(s)));
    }
    await Future.wait(gone);
  }

  void _onSnapshot(int slot, PlayerService svc) {
    if (_disposed || !identical(_slots[slot], svc)) return;
    final PlayerSnapshot s = svc.state.value;
    final PlayerSnapshot before = _last[slot];
    _last[slot] = s;
    if (s.status == PlayerStatus.failed &&
        before.status != PlayerStatus.failed) {
      _scheduleRetry(slot);
    }
    if (s.status == PlayerStatus.ready && s.playing) _retries[slot] = 0;
    if (s.playing != before.playing) {
      _send(trackers?.onIsPlayingChanged(slot, s.playing));
    }
    // A looping player never completes (native repeat-one).
    if (s.completed && !before.completed && !_repeat[slot]) {
      _send(trackers?.onEnded(slot));
      onEnded(slot);
    }
  }

  // ------------------------------------------------------------ tracking

  void startTracker(int page, String sceneId, double? durationSeconds) {
    final ReelsWatchTrackers? t = trackers;
    final PlayerService? svc = serviceOf(page);
    if (t == null) return;
    final PlayActivityTracker tracker = t.start(
      slot: ReelsPoolPolicy.slotFor(page),
      sceneId: sceneId,
      sceneDurationSeconds: durationSeconds,
      currentPosition: () => svc?.state.value.position.inMilliseconds ?? 0,
    );
    // The tracker starts on a player that already plays.
    if (svc?.state.value.playing ?? false) tracker.onIsPlayingChanged(true);
  }

  void releaseTracker(int page) {
    final int pos = serviceOf(page)?.state.value.position.inMilliseconds ?? 0;
    _send(trackers?.releaseCurrent(pos));
  }

  void _tick() {
    if (_disposed) return;
    _send(trackers?.tick());
  }

  void _send(List<PlayActivityCommand>? commands) {
    final ReelsTracking? t = tracking;
    if (t == null || commands == null || commands.isEmpty) return;
    unawaited(t.sender.send(commands, serverId: t.serverId));
  }

  /// Screen left: every player released.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _work++;
    _permits.wakeAll();
    _prefetch?.call()?.retain(prefetchOwner, const <String>{});
    _tickTimer?.cancel();
    for (int s = 0; s < ReelsPoolPolicy.poolSize; s++) {
      _detach(s);
    }
    trackers?.clearAll();
    await pool.dispose();
  }
}
