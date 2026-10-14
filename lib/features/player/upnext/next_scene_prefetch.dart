/// The watch page gets the next scene ready while the current one plays
/// (investigation watch-start-seek-20261004, F5): Next and autoplay used
/// to start fully cold (the scene detail request only after the switch,
/// then the file from byte 0 over the network).
///
/// Once the current video has played steadily for [NextScenePrefetch.steady]
/// (ready, playing, first frame shown, not buffering), the scene that Next
/// and autoplay would play (the head of Up next) is prepared:
/// * its detail (one `findScene`, ~15 KB) is kept here and handed to the
///   detail controller when the player switches to it ([take]), so the
///   switch sends no request;
/// * its first 2 MiB go into the video start cache through the relay's
///   bounded pre-fetcher (at most 2 downloads at once, D44.3), so its
///   start (and its index, for a resume) comes from disk.
///
/// Bounded: one scene at a time (a new head cancels the older download),
/// cancelled when the page leaves ([dispose]). Only the immediate next
/// (D126 lets playback keep it). No network-cost rule (D61); it follows
/// the "Preload next videos" setting (Off: nothing) and the start cache
/// size (0: no start download).
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../../data/repos/entities/entity_repositories.dart' show SceneDetail;
import '../../browse/model/browse_item.dart';
import '../../scene/data/scene_detail_source.dart';
import '../../scene/state/scene_detail_controller.dart';
import '../../search/data/recent_scenes.dart';
import '../domain/stream_models.dart';
import '../domain/stream_selection.dart';
import '../service/playable_scene_mapper.dart';
import '../service/player_types.dart';
import '../service/video_start_target.dart';

class NextScenePrefetch {
  NextScenePrefetch({
    required this.load,
    required this.prefetcher,
    required this.nextId,
    required this.allowed,
    this.steady = defaultSteady,
    this.loadTimeout = const Duration(seconds: 15),
  });

  /// One scene detail load (`findScene`).
  final Future<Result<SceneDetail?>> Function(String id) load;

  /// The session's start pre-fetcher (the relay), or null.
  final VideoStartPrefetch? Function() prefetcher;

  /// The scene Next and autoplay would play now, or null.
  final String? Function() nextId;

  /// Whether preloading the next video is allowed (the setting).
  final bool Function() allowed;

  /// Steady playback needed before anything is fetched.
  final Duration steady;
  final Duration loadTimeout;

  static const Duration defaultSteady = Duration(seconds: 10);

  /// Pre-fetch owner of the watch page (`VideoStartPrefetch.retain`).
  static const String owner = 'watch';

  String? _current;
  bool _fired = false;

  /// The head the latest fire prepared, and the scene whose start is
  /// downloading under [owner] (null: none).
  String? _firedFor;
  String? _downloading;
  Timer? _timer;
  int _epoch = 0;
  bool _disposed = false;

  String? _detailFor;
  SceneDetail? _detail;

  /// Scene whose detail is held (tests).
  String? get heldId => _detailFor;

  /// Follows the current scene's playback. O(1).
  void onSnapshot(PlayerSnapshot s, {required String currentId}) {
    if (_disposed) return;
    if (currentId != _current) {
      _current = currentId;
      _fired = false;
      _cancelRun();
    }
    // "Preload next videos" turned Off: a running download stops too.
    if (_downloading != null && !allowed()) _stopDownload();
    // The Up next head changed after the fire (a ranking refresh, a row
    // removed): the new head is prepared too (review r1 N2).
    if (_fired && nextId() != _firedFor) _fired = false;
    if (_fired) return;
    final bool steadyNow =
        s.status == PlayerStatus.ready &&
        s.playing &&
        !s.buffering &&
        (s.firstFrame ?? false);
    if (!steadyNow) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer(steady, _fire);
  }

  /// The held detail of [id] (handed over once), or null.
  /// Called as the player switches scenes: a fetch still running for the
  /// scene it leaves stops here (after rapid Next nothing stale starts).
  SceneDetail? take(String id) {
    _cancelRun();
    // Switching to another scene: its start download frees the link for
    // the open that starts now (review r1 N1). The prepared scene's own
    // download goes on: the player's first request joins it.
    if (_downloading != id) _stopDownload();
    if (_detailFor != id) return null;
    final SceneDetail? d = _detail;
    _detailFor = null;
    _detail = null;
    return d;
  }

  void _stopDownload() {
    if (_downloading == null) return;
    _downloading = null;
    prefetcher()?.retain(owner, const <String>{});
  }

  /// Stops the steady-play wait and drops a fetch still running.
  void _cancelRun() {
    _epoch++;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _fire() async {
    _timer = null;
    final String? current = _current;
    final String? id = nextId();
    if (_disposed || id == null || id == current || !allowed()) return;
    _fired = true;
    _firedFor = id;
    final int epoch = ++_epoch;
    SceneDetail? d = _detailFor == id ? _detail : null;
    if (d == null) {
      final Result<SceneDetail?> r;
      try {
        r = await load(id).timeout(loadTimeout);
      } catch (_) {
        return;
      }
      if (_disposed || epoch != _epoch) return;
      d = r.valueOrNull;
      if (d == null || d.card.id != id) return;
      _detailFor = id;
      _detail = d;
    }
    if (_disposed || epoch != _epoch) return;
    final VideoStartPrefetch? pf = prefetcher();
    if (pf == null) return;
    final PlayableScene scene = playableSceneFromDetail(d);
    final ({Uri url, String key})? t = videoStartTarget(
      scene,
      originalSource(scene),
    );
    // One scene at a time: an older head's download stops.
    pf.retain(owner, <String>{id});
    _downloading = null;
    if (t != null) {
      pf.prefetch(owner: owner, tag: id, url: t.url, key: t.key);
      _downloading = id;
    }
  }

  /// The page left: nothing more is fetched and the download stops.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _epoch++;
    _timer?.cancel();
    _timer = null;
    _detail = null;
    _detailFor = null;
    _downloading = null;
    prefetcher()?.retain(owner, const <String>{});
  }
}

/// One scene detail load through the session's detail source (no
/// session: nothing).
Future<Result<SceneDetail?>> loadNextSceneDetail(
  ProviderContainer c,
  String id,
) {
  final SceneDetailSource? source = c.read(sceneDetailSourceProvider);
  return source == null
      ? Future<Result<SceneDetail?>>.value(const Ok<SceneDetail?>(null))
      : source.load(id);
}

/// Hands [d] (made ready by [NextScenePrefetch]) to its detail controller
/// as the player switches to it, so the switch sends no request. Kept
/// alive until the page watches it on the next frame. D92: the scene the
/// watch page plays counts as opened (the seeded detail skips the load
/// that records it).
void seedNextSceneDetail(ProviderContainer c, SceneDetail d) {
  final provider = sceneDetailControllerProvider(d.card.id);
  final ProviderSubscription<SceneDetailState> hold = c.listen(
    provider,
    (SceneDetailState? _, SceneDetailState _) {},
  );
  c.read(provider.notifier).seed(d);
  c.read(recentScenesProvider.notifier).record(BrowseItem.fromScene(d.card));
  SchedulerBinding.instance.addPostFrameCallback((_) => hold.close());
}
