/// The Feed pager's warm players (D194): the video after the playing one
/// and the one before it are kept prepared, paused, so a swipe shows them
/// at once (Reels-level start: the screen adopts the prepared player as
/// it adopts a Feed card's, [LivePlayer]); the videos after the next only
/// get their start into the video start cache (D44.3).
///
/// * The next video is opened here (a preview player: the full player's
///   own open takes its room at the device limit, ADR-08) at its start
///   point, paused and silent, reading only its start ([ReadAhead.held]).
/// * The previous video is the player the screen just left, handed back
///   ([keep]) instead of being released: swiping back plays on from where
///   it was, with no new download.
/// * "Preload next videos" (D61): Off keeps nothing warm and fetches no
///   start; Normal also fetches the start of the video after the next;
///   More the one after that too.
/// * Native players: at most [slots] (the device limit less the full
///   player and the Feed card kept for Back, at most 2), the next video
///   first. A video that gets no player still gets its start cached.
///
/// Nothing here shows text or a failure (D189, D199): a video that cannot
/// be prepared is simply opened by the screen when it is reached, which
/// keeps its quiet loading look.
///
/// Memory: at most [slots] player services (each one native player and
/// its held start, 3 MiB + 2 s of the file) and [detailCache] scene
/// details. Each [want] is O(1) player work.
library;

import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../scene/data/scene_detail_source.dart'
    show sceneDetailSourceProvider;
import '../../settings/prefs/app_preferences.dart' show preloadNextProvider;
import '../domain/stream_models.dart';
import '../domain/stream_selection.dart';
import '../service/playable_scene_mapper.dart';
import '../service/player_pool.dart' show DeviceClass;
import '../service/player_providers.dart'
    show
        asPreviewPlayer,
        deviceClassProvider,
        mediaRelayProvider,
        previewPlayerServiceFactoryProvider;
import '../service/player_service.dart';
import '../service/read_ahead.dart';
import '../service/video_start_target.dart';
import 'player_launch.dart';

export 'player_pager_slide.dart';

/// The pager's warm players for the session [ref] reads from, starting
/// each video at [startOf]. Only what the session already runs (the Feed
/// made them) is used: this never starts a relay or a player factory of
/// its own. Slots: the device limit less the full player and the Feed
/// card kept for Back.
PagerPlayers pagerPlayersOf(
  WidgetRef ref,
  Duration Function(SceneDetail detail) startOf,
) {
  final PlayerService Function()? create =
      ref.exists(previewPlayerServiceFactoryProvider)
      ? ref.read(previewPlayerServiceFactoryProvider).value
      : null;
  final DeviceClass device = ref.exists(deviceClassProvider)
      ? ref.read(deviceClassProvider).value ?? DeviceClass.low
      : DeviceClass.low;
  final VideoStartPrefetch? relay = ref.exists(mediaRelayProvider)
      ? ref.read(mediaRelayProvider).value
      : null;
  return PagerPlayers(
    create: create ?? () => throw StateError('no player factory'),
    // The player's own scene source (what its page would load).
    loadScene: (String id) =>
        ref.read(sceneDetailSourceProvider)?.load(id) ??
        Future<Result<SceneDetail?>>.value(
          const Err<SceneDetail?>(CancelledFailure()),
        ),
    startOf: startOf,
    slots: create == null ? 0 : device.liveControllerCap - 2,
    ahead: ref.read(preloadNextProvider).value,
    prefetch: () => relay,
  );
}

class PagerPlayers {
  PagerPlayers({
    required this.create,
    required this.loadScene,
    required this.startOf,
    required int slots,
    required this.ahead,
    this.prefetch,
  }) : slots = ahead == 0 ? 0 : slots.clamp(0, 2);

  /// A new (preview) player service.
  final PlayerService Function() create;

  /// The full scene of an id (its file, for the open).
  final Future<Result<SceneDetail?>> Function(String id) loadScene;

  /// Where a video starts (the player's resume rule).
  final Duration Function(SceneDetail detail) startOf;

  /// Most native players held here.
  final int slots;

  /// "Preload next videos" (D61, `PreloadVideos.value`): 0 Off, 1 Normal,
  /// 2 More.
  final int ahead;

  /// The session relay's start pre-fetch; null in tests without one.
  final VideoStartPrefetch? Function()? prefetch;

  /// Owner name of pager pre-fetches (see [VideoStartPrefetch.retain]).
  static const String prefetchOwner = 'pager';

  /// Scene details kept (the warm videos and the ones just played).
  static const int detailCache = 8;

  final Map<String, LivePlayer> _held = <String, LivePlayer>{};
  final Set<String> _opening = <String>{};
  final LinkedHashMap<String, SceneDetail> _details =
      LinkedHashMap<String, SceneDetail>();
  List<String> _want = const <String>[];
  String _wantKey = '';
  bool _disposed = false;

  /// Ids holding a player here (tests, diagnostics).
  Iterable<String> get heldIds => _held.keys;

  /// The warm player of [id], left here (the slide draws its picture).
  PlayerService? peek(String id) => _held[id]?.service;

  /// The detail of [id] when known (no request).
  SceneDetail? detailOf(String id) => _details[id];

  /// Remembers [d] (the video the screen leaves), so a swipe back needs
  /// no request.
  void remember(SceneDetail? d) {
    if (d != null) _cache(d);
  }

  /// What should be warm now: [next] and [previous] (in that order, up to
  /// [slots] players), and the starts of [later] (the videos after the
  /// next, as many as [ahead] allows). [screen] is the video the screen's
  /// own player holds: never opened here. Repeated calls with the same
  /// inputs do nothing.
  void want({
    String? next,
    String? previous,
    List<String> later = const <String>[],
    String? screen,
  }) {
    if (_disposed) return;
    final List<String> starts = <String>[
      ?next,
      ?previous,
      ...later.take(ahead),
    ];
    final String key = '$screen|${starts.join(',')}';
    if (key == _wantKey) return;
    _wantKey = key;
    _want = <String>[?next, ?previous].take(slots).toList();
    for (final String id in _held.keys.toList()) {
      if (!_want.contains(id)) _let(_held.remove(id)!);
    }
    final VideoStartPrefetch? p = ahead == 0 ? null : prefetch?.call();
    p?.retain(prefetchOwner, starts.toSet());
    if (ahead == 0) return;
    for (final String id in starts) {
      if (_want.contains(id) && id != screen) {
        if (!_held.containsKey(id)) unawaited(_prepare(id));
      } else if (!_held.containsKey(id) && id != screen) {
        unawaited(_startOnly(id));
      }
    }
  }

  /// Takes [id]'s warm player for the screen (null when none, or when it
  /// lost its native player meanwhile: the screen opens the video
  /// itself): the screen owns it now, and it reads ahead as the watch page
  /// does.
  LivePlayer? take(String id) {
    LivePlayer? p = _held.remove(id);
    if (p != null && !_usable(p.service)) {
      _let(p);
      p = null;
    }
    final PlayerService? svc = p?.service;
    if (svc is PlayerReadAhead) {
      (svc as PlayerReadAhead).setReadAhead(ReadAhead.unlimited);
    }
    return p;
  }

  /// The screen moved on from [player]'s video (it is the previous video
  /// now): kept warm (paused, silent, held to its start) when the pager
  /// holds players at all; the next [want] releases it if it is not
  /// wanted after all.
  void keep(LivePlayer player) {
    if (_disposed ||
        slots == 0 ||
        _held.containsKey(player.sceneId) ||
        !_usable(player.service)) {
      _let(player);
      return;
    }
    final PlayerService svc = asPreviewPlayer(player.service);
    _hold(svc);
    unawaited(svc.pause());
    _held[player.sceneId] = player;
    _wantKey = ''; // The next want looks again.
  }

  /// Releases every player and stops the pager's start downloads; a Feed
  /// card's player still kept goes back to its card (it plays on there).
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    prefetch?.call()?.retain(prefetchOwner, const <String>{});
    final List<LivePlayer> all = _held.values.toList();
    _held.clear();
    for (final LivePlayer p in all) {
      p.returnTo != null ? p.giveBack() : _let(p);
    }
  }

  /// Still holds (or is opening) its video: not stopped by the device
  /// limit, failed or gone.
  static bool _usable(PlayerService svc) => switch (svc.state.value.status) {
    PlayerStatus.stopped ||
    PlayerStatus.failed ||
    PlayerStatus.disposed => false,
    _ => true,
  };

  // ------------------------------------------------------------- work

  /// Paused, silent and reading only its start.
  static void _hold(PlayerService svc) {
    if (svc is PlayerVolumeControl) {
      unawaited((svc as PlayerVolumeControl).setVolume(0));
    }
    if (svc is PlayerReadAhead) {
      (svc as PlayerReadAhead).setReadAhead(ReadAhead.held);
    }
  }

  /// Disposes [p]'s player; a Feed card's player is dropped there too
  /// (its card prepares a preview of its own again).
  static void _let(LivePlayer p) {
    unawaited(p.service.dispose());
    p.dropped?.call();
  }

  void _cache(SceneDetail d) {
    _details.remove(d.card.id);
    _details[d.card.id] = d;
    while (_details.length > detailCache) {
      _details.remove(_details.keys.first);
    }
  }

  Future<SceneDetail?> _detail(String id) async {
    final SceneDetail? have = _details[id];
    if (have != null) return have;
    final Result<SceneDetail?> r;
    try {
      r = await loadScene(id).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      return null;
    }
    final SceneDetail? d = r.valueOrNull;
    if (d != null && !_disposed) _cache(d);
    return d;
  }

  bool _stillWanted(String id) =>
      !_disposed && _want.contains(id) && !_held.containsKey(id);

  Future<void> _prepare(String id) async {
    if (!_opening.add(id)) return;
    try {
      final SceneDetail? d = await _detail(id);
      if (d == null || !_stillWanted(id)) return;
      final PlayableScene scene = playableSceneFromDetail(d);
      final PlaybackSource? first = originalSource(scene);
      if (first == null) return;
      _startPrefetch(id, scene, first);
      final PlayerService svc = create();
      _hold(svc);
      _held[id] = LivePlayer(id, svc);
      await svc.open(
        PlayerOpenRequest(
          scene: scene,
          first: first,
          startAt: startOf(d),
          autoPlay: false,
        ),
      );
    } finally {
      _opening.remove(id);
    }
  }

  Future<void> _startOnly(String id) async {
    if (prefetch?.call() == null) return;
    final SceneDetail? d = await _detail(id);
    if (d == null || _disposed) return;
    final PlayableScene scene = playableSceneFromDetail(d);
    _startPrefetch(id, scene, originalSource(scene));
  }

  void _startPrefetch(String id, PlayableScene scene, PlaybackSource? s) {
    final ({Uri url, String key})? t = videoStartTarget(scene, s);
    final VideoStartPrefetch? p = prefetch?.call();
    if (t == null || p == null) return;
    p.prefetch(owner: prefetchOwner, tag: id, url: t.url, key: t.key);
  }
}
