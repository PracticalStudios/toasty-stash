/// Inline preview players of the Feed (FEED-PORT-SPEC §16): the current
/// scene card plays muted and looping, the next one is prepared, and the
/// one after it gets only its start (the video start cache pre-fetch)
/// half a second later if the current card did not change
/// ([planFeedPreviews]); it opens natively once it is next (D71.5 r3 B1).
/// Players go through the app's [PlayerPool] and [PlayerService] only,
/// and never more than the device's native player limit (ADR-08) or
/// three.
///
/// Bandwidth (D84.12): the card that plays reads at most 30 s ahead, a
/// prepared card that does not play only 3 MiB ([ReadAhead]); opening
/// the full player from a card keeps the next card's player (paused)
/// instead of releasing it, so Back downloads nothing again (B2).
///
/// Memory: ≤ 3 player services (each ≤ 1 native player) and one scene
/// detail per prepared card. Each change of the current card is
/// O(scene cards) to find its neighbours plus O(3) player work.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../player/domain/stream_models.dart';
import '../../player/domain/stream_selection.dart';
import '../../player/service/playable_scene_mapper.dart';
import '../../player/service/player_pool.dart';
import '../../player/service/player_providers.dart' show asPreviewPlayer;
import '../../player/service/player_service.dart';
import '../../player/service/read_ahead.dart';
import '../../player/service/video_start_target.dart';
import '../../settings/prefs/app_preferences.dart';
import '../../player/domain/stream_fallback.dart'
    show quietRetryDelay, quietRetryLimit;
import '../domain/feed_tracking.dart';

part 'feed_previews_retry.dart';

/// Playback choices the previews follow (the Feed settings).
class FeedPlaybackPrefs {
  const FeedPlaybackPrefs({this.speed = 1});

  final double speed;
}

/// One prepared preview.
class FeedPreviewSlot {
  FeedPreviewSlot._(this.key, this.sceneId, this.service);

  final String key;
  final String sceneId;
  final PlayerService service;

  /// Streams and markers, once loaded.
  SceneDetail? detail;

  /// Muted until the user unmutes this card (every card starts muted).
  bool muted = true;

  /// The scene could not be loaded or played.
  bool failed = false;

  /// Paused by the user (the play / pause control); cleared when it plays
  /// again or the card becomes current again (X: a card scrolled back to
  /// resumes). Loading and user pause look different (O-F25).
  bool userPaused = false;

  Future<void>? _opening;

  /// The native open was asked for (the player is opening or open).
  bool _openCalled = false;
  VoidCallback? _listener;
  double _reported = 0;
}

/// Where the playing card was when the app was left, kept in memory only.
class _Place {
  _Place(this.key, this.at, {required this.paused, required this.muted});
  final String key;
  final Duration at;
  bool paused;
  final bool muted;
}

class FeedPreviews extends ChangeNotifier {
  FeedPreviews({
    required PlayerService Function() create,
    required this.loadScene,
    required int liveCap,
    required this.prefs,
    required this.onProgress,
    this.prefetch,
    this.startMuted = _alwaysMuted,
    this.onMuteChoice,
    PreloadVideos preload = PreloadVideos.normal,
    RedactingLogger? log,
  }) : players = liveCap.clamp(1, FeedPreviewPlan.maxPlayers),
       _ahead = preload.value,
       _log = log ?? logger {
    pool = PlayerPool(
      liveCap: players,
      create: create,
      // D61 "Preload next videos": Off preloads nothing, Normal keeps
      // today's depth, More looks two cards further ahead (the pool's
      // [liveCap] still caps how many actually go live).
      preloadDepth: switch (preload) {
        PreloadVideos.off => 0,
        PreloadVideos.more => players + 1,
        PreloadVideos.normal => players - 1,
      },
    );
  }

  /// Full scene of an id (streams and markers).
  final Future<Result<SceneDetail?>> Function(String id) loadScene;

  /// Current playback choices.
  final FeedPlaybackPrefs Function() prefs;

  /// The Feed plays each scene's original file (D193); nothing is
  /// checked first, so it never waits.
  PlaybackSource? _source(PlayableScene scene) => originalSource(scene);

  /// Watched fraction of a card (reported when it rises by > 0.02).
  final void Function(String key, double fraction) onProgress;

  /// Video start pre-fetch of the session relay (D44.3), read at call
  /// time; null in tests without a relay.
  final VideoStartPrefetch? Function()? prefetch;

  /// Whether a card's preview starts muted: yes unless the user
  /// explicitly unmuted (D75.2; read when a preview is prepared).
  final bool Function() startMuted;

  /// The user muted (true) or unmuted (false) a card: their choice for
  /// every card and the full player (D75.2).
  final void Function(bool muted)? onMuteChoice;

  static bool _alwaysMuted() => true;

  /// Owner name of Feed pre-fetches (see [VideoStartPrefetch.retain]).
  static const String prefetchOwner = 'feed';

  /// Most players held (device limit, at most 3).
  final int players;

  /// "Preload next videos" (D61, [PreloadVideos.value]): how far ahead the
  /// plan prepares ([planFeedPreviews]).
  int _ahead;

  /// "Preload next videos" changed (review r2 N5): the live plan follows
  /// at once (Off releases the next card's player, More warms one more).
  set preload(PreloadVideos p) {
    if (_disposed || p.value == _ahead) return;
    _ahead = p.value;
    final String? key = _current;
    if (key == null || _suspended) return;
    _current = null;
    setCurrent(key);
  }

  final RedactingLogger _log;

  late final PlayerPool pool;
  final Map<String, FeedPreviewSlot> _slots = <String, FeedPreviewSlot>{};

  /// Card that plays, or null.
  String? get current => _current;
  String? _current;
  FeedPreviewPlan _plan = const FeedPreviewPlan();
  Timer? _later;

  /// D150 quiet retry of a failed playing card (`feed_previews_retry.dart`).
  Timer? _retry;
  final Map<String, int> _retries = <String, int>{};
  bool _suspended = false;
  _Place? _place;
  bool _disposed = false;
  int _epoch = 0;

  /// Scene keys → scene ids, in feed order (set by [update]).
  List<String> _sceneKeys = const <String>[];
  Map<String, String> _ids = const <String, String>{};

  bool get suspended => _suspended;

  /// Slots holding a player now (tests, diagnostics).
  int get liveCount => _slots.length;
  Iterable<String> get liveKeys => _slots.keys;

  FeedPreviewSlot? slotOf(String key) => _slots[key];

  /// The feed's scene cards changed (order or content).
  void setScenes(List<({String key, String sceneId})> scenes) {
    _sceneKeys = <String>[for (final s in scenes) s.key];
    _ids = <String, String>{for (final s in scenes) s.key: s.sceneId};
  }

  /// The most visible scene card is [key] (null: none ≥ 50% visible →
  /// the current one pauses).
  void setCurrent(String? key) {
    if (_disposed) return;
    if (_suspended && _handed.isNotEmpty) {
      // Covered by the full player playing a handed-over card: layout
      // changes under it (a rotation) must not move the current card, or
      // the card comes back paused and another card gets a new player
      // (review r1 P2-1, P3-5). [resume] measures again.
      return;
    }
    if (key == null) {
      // Called on every measured frame while no card is ≥ 50% visible:
      // only the change current → none pauses and notifies (R22; the
      // fork's pauseCurrent runs only when the visible index changes).
      if (_current == null) return;
      unawaited(_slots[_current]?.service.pause());
      _current = null;
      notifyListeners();
      return;
    }
    if (_suspended) {
      // Remembered for [resume].
      _current = key;
      return;
    }
    if (key == _current && _slots.containsKey(key)) return;
    if (key != _place?.key) _place = null; // Another card: nothing to go on.
    if (key != _current) {
      _retry?.cancel();
      _retry = null;
    }
    final String? before = _current;
    _current = key;
    pool.currentId = key;
    _epoch++;
    _plan = planFeedPreviews(
      sceneKeys: _sceneKeys,
      currentKey: key,
      liveCap: players,
      ahead: _ahead,
    );
    if (before != null && before != key) {
      unawaited(_slots[before]?.service.pause());
    }
    _slots[key]?.userPaused = false;
    _followSoundChoice(_slots[key]);
    _slots.values.forEach(_readAhead);
    for (final String k in _slots.keys.toList()) {
      if (!_plan.keep.contains(k)) _release(k);
    }
    // D44.3: start downloads of cards scrolled past stop.
    prefetch?.call()?.retain(prefetchOwner, <String>{
      for (final String k in _plan.keep) ?_ids[k],
    });
    for (final String k in _plan.now) {
      _prepare(k);
    }
    _later?.cancel();
    final List<String> warm = <String>[?_plan.later, ..._plan.farther];
    if (warm.isNotEmpty) {
      final int epoch = _epoch;
      _later = Timer(FeedPreviewPlan.laterDelay, () {
        if (!_disposed && epoch == _epoch && _current == key) {
          for (final String k in warm) {
            unawaited(_warm(k, epoch));
          }
        }
      });
    }
    notifyListeners();
  }

  void _prepare(String key) {
    // A card whose player is out with the full player gets it back on
    // close ([takeBack]): no second player meanwhile (review r1 P2-1).
    if (_handed.containsKey(key)) return;
    if (_slots.containsKey(key) || _disposed) {
      if (key == _current) _playCurrent();
      return;
    }
    final String? sceneId = _ids[key];
    if (sceneId == null) return;
    final FeedPreviewSlot slot = FeedPreviewSlot._(
      key,
      sceneId,
      pool.acquire(key),
    )..muted = startMuted();
    _slots[key] = slot;
    _readAhead(slot);
    void listener() => _onSnapshot(slot);
    slot._listener = listener;
    slot.service.state.addListener(listener);
    final _Place? place = _place?.key == key ? _place : null;
    if (place != null) slot.userPaused = place.paused;
    slot._opening = _open(slot, at: place?.at ?? Duration.zero);
  }

  /// The card that plays reads a window ahead, every other one is held to
  /// its start (D71.5 r3 B1). O(1).
  void _readAhead(FeedPreviewSlot slot) {
    final PlayerService svc = slot.service;
    if (svc is! PlayerReadAhead) return;
    (svc as PlayerReadAhead).setReadAhead(
      slot.key == _current ? ReadAhead.window : ReadAhead.held,
    );
  }

  /// The card two ahead (D71.5 r3 B1): no native player, only its start
  /// fetched into the video start cache; it opens once it is next. One
  /// scene lookup; nothing when the plan moved on meanwhile.
  Future<void> _warm(String key, int epoch) async {
    final String? sceneId = _ids[key];
    final VideoStartPrefetch? pf = prefetch?.call();
    if (sceneId == null || pf == null || _slots.containsKey(key)) return;
    final Result<SceneDetail?> r;
    try {
      r = await loadScene(sceneId).timeout(const Duration(seconds: 15));
    } catch (_) {
      return;
    }
    final SceneDetail? detail = r.valueOrNull;
    if (_disposed || _suspended || epoch != _epoch || detail == null) return;
    final PlayableScene scene = playableSceneFromDetail(detail);
    final PlaybackSource? source = _source(scene);
    final ({Uri url, String key})? t = source == null
        ? null
        : videoStartTarget(scene, source);
    if (t == null) return;
    pf.prefetch(owner: prefetchOwner, tag: sceneId, url: t.url, key: t.key);
  }

  /// [slot] is still this live controller's slot for its key: every
  /// completion (success, error, timeout) checks this before it mutates
  /// or notifies (R02). A disposed controller, or a slot released or
  /// replaced while its await ran, is left alone. O(1).
  bool _owns(FeedPreviewSlot slot) =>
      !_disposed && identical(_slots[slot.key], slot);

  Future<void> _open(
    FeedPreviewSlot slot, {
    Duration at = Duration.zero,
  }) async {
    final Result<SceneDetail?> r;
    try {
      r = await loadScene(slot.sceneId).timeout(const Duration(seconds: 15));
    } catch (_) {
      // Timeout or a thrown read: a failure only for the slot still owned.
      _fail(slot);
      return;
    }
    if (!_owns(slot)) return;
    final SceneDetail? detail = r.valueOrNull;
    if (detail == null) {
      _fail(slot);
      return;
    }
    slot.detail = detail;
    final FeedPlaybackPrefs p = prefs();
    final PlayableScene scene = playableSceneFromDetail(detail);
    final PlaybackSource? source = _source(scene);
    if (source == null) {
      _fail(slot);
      return;
    }
    // D44.3: a pre-selected next card's start goes to the video start
    // cache first; its native open waits for that download (one fetch).
    if (slot.key != _current) {
      final ({Uri url, String key})? t = videoStartTarget(scene, source);
      final VideoStartPrefetch? pf = prefetch?.call();
      if (t != null && pf != null) {
        pf.prefetch(
          owner: prefetchOwner,
          tag: slot.sceneId,
          url: t.url,
          key: t.key,
        );
      }
    }
    final PlayerService svc = slot.service;
    if (svc is PlayerVolumeControl) {
      await (svc as PlayerVolumeControl).setVolume(slot.muted ? 0 : 1.0);
      if (!_owns(slot)) return;
    }
    await svc.setLooping(true);
    if (!_owns(slot)) return;
    if (p.speed != 1) {
      await svc.setPlaybackSpeed(p.speed);
      if (!_owns(slot)) return;
    }
    slot._openCalled = true;
    final Result<PlaybackSource> opened = await svc.open(
      PlayerOpenRequest(
        scene: scene,
        first: source,
        autoPlay: false,
        startAt: at,
      ),
    );
    if (!_owns(slot)) return;
    if (!opened.isOk) {
      _log.info('Feed preview could not open');
      slot.failed = true;
      _scheduleRetry(slot.key);
    }
    notifyListeners();
    if (slot.key == _current && !_suspended && !slot.userPaused) {
      await svc.play();
    }
  }

  void _fail(FeedPreviewSlot slot) {
    if (!_owns(slot)) return;
    slot.failed = true;
    _scheduleRetry(slot.key);
    notifyListeners();
  }

  void _playCurrent() {
    final FeedPreviewSlot? s = _slots[_current];
    if (s == null || _suspended) return;
    final Future<void>? opening = s._opening;
    if (opening != null) {
      unawaited(
        opening.then((_) {
          if (_owns(s) && _current == s.key && !_suspended && !s.userPaused) {
            unawaited(s.service.play());
          }
        }),
      );
    }
  }

  void _onSnapshot(FeedPreviewSlot slot) {
    final PlayerSnapshot s = slot.service.state.value;
    if (s.status == PlayerStatus.failed && !slot.failed && _owns(slot)) {
      // Failed while playing: the loading look and the quiet retry.
      slot.failed = true;
      _scheduleRetry(slot.key);
      notifyListeners();
    } else if (s.status == PlayerStatus.ready && s.playing) {
      _retries.remove(slot.key);
    }
    if (s.isReady && _place?.key == slot.key) _place = null;
    final int d = s.duration.inMilliseconds;
    if (d <= 0) return;
    final double pct = s.position.inMilliseconds / d;
    if (pct > slot._reported + 0.02) {
      slot._reported = pct;
      onProgress(slot.key, pct);
    }
  }

  void _release(String key) {
    final FeedPreviewSlot? slot = _slots.remove(key);
    if (slot == null) return;
    final VoidCallback? l = slot._listener;
    if (l != null) slot.service.state.removeListener(l);
    unawaited(pool.release(key));
  }

  /// Hands [key]'s live preview player over to the app's player (D71.5):
  /// the same native player, already buffered and playing, so opening the
  /// full player needs no second stream, no rebuffer and never shows a
  /// black stage. A player still opening is handed over too: it goes on
  /// buffering for the full player (review r1 P2-4). The slot leaves the
  /// Feed without being released (the caller owns the player now); the
  /// card keeps drawing the player's picture ([handedSlotOf], review r1
  /// P1-2) until it comes back ([takeBack]) or is dropped
  /// ([forgetHanded]). Null (nothing handed) when the card's player has
  /// not started opening, or failed.
  PlayerService? handOff(String key) {
    if (_disposed) return null;
    final FeedPreviewSlot? slot = _slots[key];
    if (slot == null ||
        slot.failed ||
        slot.detail == null ||
        !(slot._openCalled || slot.service.state.value.isReady)) {
      return null;
    }
    _slots.remove(key);
    final VoidCallback? l = slot._listener;
    if (l != null) slot.service.state.removeListener(l);
    pool.take(key);
    _handed[key] = slot;
    // The full player reads ahead as the watch page does.
    final PlayerService svc = slot.service;
    if (svc is PlayerReadAhead) {
      (svc as PlayerReadAhead).setReadAhead(ReadAhead.unlimited);
    }
    notifyListeners();
    return slot.service;
  }

  /// Slots whose players are out with the app's player ([handOff]).
  final Map<String, FeedPreviewSlot> _handed = <String, FeedPreviewSlot>{};

  /// [key]'s player while it is out with the app's player: the card draws
  /// its picture (the same texture) instead of turning into a still.
  FeedPreviewSlot? handedSlotOf(String key) => _handed[key];

  /// The app's player released [key]'s handed-over player (it went on to
  /// another scene): the card gets a preview of its own again.
  void forgetHanded(String key) {
    if (_handed.remove(key) == null || _disposed) return;
    // The full player moved on: the next card kept for Back (B2) goes.
    if (_suspended && _handed.isEmpty) _releaseSlots();
    if (key == _current && !_suspended) _prepare(key);
    notifyListeners();
  }

  /// The app's player gives [key]'s player back (D71.5): the card plays on
  /// from where the player left, looping, as its preview (muted unless the
  /// user unmuted, D75.2; a
  /// preview prepared meanwhile for the card is dropped). Released instead
  /// when the Feed is gone or hidden, or the card left the list.
  void takeBack(String key, PlayerService svc) {
    final SceneDetail? detail = _handed.remove(key)?.detail;
    final String? sceneId = _ids[key];
    if (_disposed || _suspended || detail == null || sceneId == null) {
      unawaited(svc.dispose());
      return;
    }
    _release(key);
    final FeedPreviewSlot slot = FeedPreviewSlot._(
      key,
      sceneId,
      pool.adopt(key, asPreviewPlayer(svc)),
    )..detail = detail;
    slot.muted = startMuted();
    _slots[key] = slot;
    void listener() => _onSnapshot(slot);
    slot._listener = listener;
    svc.state.addListener(listener);
    final FeedPlaybackPrefs p = prefs();
    slot._opening = () async {
      if (svc is PlayerVolumeControl) {
        await (svc as PlayerVolumeControl).setVolume(slot.muted ? 0 : 1.0);
      }
      await svc.setLooping(true);
      await svc.setPlaybackSpeed(p.speed);
    }();
    // Back returns to the same card still playing (review r1 P3-5); it
    // pauses only when another card has become current since.
    if (_current == null) {
      _current = key;
      pool.currentId = key;
    }
    _readAhead(slot);
    if (key == _current) {
      if (!svc.state.value.playing) unawaited(svc.play());
    } else {
      unawaited(svc.pause());
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ input

  /// Headphones unplugged (E7, R22): an unmuted playing or still loading
  /// card pauses as if the user paused it (it stays paused until played again); muted
  /// previews make no sound and keep playing.
  Future<void> pauseAudible() async {
    if (_disposed) return;
    final FeedPreviewSlot? slot = _slots[_current];
    if (_suspended) {
      if (!(_place?.muted ?? true)) _place!.paused = true;
      return;
    }
    if (slot == null || slot.muted || slot.userPaused) return;
    slot.userPaused = true;
    notifyListeners();
    await slot.service.pause();
  }

  /// The card's always-shown mute button (D206): toggles the sound, and a
  /// card paused meanwhile ([FeedPreviewSlot.userPaused], e.g. headphones
  /// unplugged, [pauseAudible]) plays again. Returns true when it unmuted
  /// the card (the card counts as played).
  Future<bool> toggleSound(String key) async {
    if (_disposed) return false;
    final FeedPreviewSlot? slot = _slots[key];
    if (slot == null) return false;
    final bool unmute = slot.muted;
    final bool resume = slot.userPaused;
    slot.userPaused = false;
    await setMuted(key, !unmute);
    if (resume && _owns(slot)) {
      notifyListeners();
      if (!slot.service.state.value.playing) await slot.service.play();
    }
    return unmute;
  }

  /// Mutes or unmutes [key]; unmuted playback uses full app volume.
  Future<void> setMuted(String key, bool muted) async {
    if (_disposed) return;
    final FeedPreviewSlot? slot = _slots[key];
    if (slot == null) return;
    slot.muted = muted;
    onMuteChoice?.call(muted);
    final PlayerService svc = slot.service;
    if (svc is PlayerVolumeControl) {
      await (svc as PlayerVolumeControl).setVolume(muted ? 0 : 1.0);
    }
    if (_owns(slot)) notifyListeners();
  }

  /// A card prepared earlier becomes current: its sound follows the
  /// user's choice as it is now (D75.2).
  void _followSoundChoice(FeedPreviewSlot? slot) {
    if (slot == null) return;
    final bool muted = startMuted();
    if (slot.muted == muted) return;
    slot.muted = muted;
    final PlayerService svc = slot.service;
    if (svc is PlayerVolumeControl) {
      unawaited((svc as PlayerVolumeControl).setVolume(muted ? 0 : 1.0));
    }
  }

  // -------------------------------------------------------- lifecycle

  /// The Feed is not on screen (tab switch, app background, covered by the
  /// player): every preview player is released so its decoder is free.
  ///
  /// Covered by the full player playing a handed-over card (D71.5 r3 B2):
  /// the next card's player is kept, paused and held to its start, so
  /// Back finds it prepared and downloads nothing again. Only the plan's
  /// next card is kept, and only while the device has a native player to
  /// spare next to the handed one; the rest is released as before (a
  /// foreground player can still pre-empt it, [NativePlayerBudget]).
  ///
  /// [keepPlace]: the app was left, so [resume] goes on where the card was.
  void suspend({bool keepPlace = false}) {
    if (_suspended || _disposed) return;
    _place = keepPlace && _handed.isEmpty ? _placeNow() : null;
    _suspended = true;
    _later?.cancel();
    final Set<String> keep = _handed.isEmpty || players < 2
        ? const <String>{}
        : <String>{
            ..._plan.now
                .where((String k) => !_handed.containsKey(k))
                .take(players - _handed.length),
          };
    prefetch?.call()?.retain(prefetchOwner, <String>{
      for (final String k in keep) ?_ids[k],
    });
    for (final String k in _slots.keys.toList()) {
      if (!keep.contains(k)) {
        _release(k);
        continue;
      }
      final FeedPreviewSlot s = _slots[k]!;
      _readAhead(s);
      unawaited(s.service.pause());
    }
    notifyListeners();
  }

  _Place? _placeNow() {
    final String? key = _current;
    final FeedPreviewSlot? slot = _slots[key];
    if (key == null || slot == null) return _place;
    final PlayerSnapshot s = slot.service.state.value;
    return _Place(
      key,
      s.isReady
          ? s.position
          : (_place?.key == key ? _place!.at : Duration.zero),
      paused: slot.userPaused,
      muted: slot.muted,
    );
  }

  /// The kept card would be heard if it went on.
  bool get placeWouldSound =>
      _place != null && !_place!.paused && !_place!.muted;

  /// Other audio while away: the card comes back paused.
  void holdPlace() => _place?.paused = true;

  /// The Feed was left for another tab: nothing is kept.
  void dropPlace() => _place = null;

  /// Every kept slot released (suspended, nothing handed any more).
  void _releaseSlots() {
    prefetch?.call()?.retain(prefetchOwner, const <String>{});
    for (final String k in _slots.keys.toList()) {
      _release(k);
    }
  }

  /// Back on screen: the current card is prepared and plays again.
  void resume() {
    if (!_suspended || _disposed) return;
    _suspended = false;
    final String? key = _current;
    _current = null;
    setCurrent(key);
    // The card left the list meanwhile.
    if (!_slots.containsKey(_place?.key)) _place = null;
  }

  /// Every preview released (controls changed, list replaced).
  void releaseAll() {
    _place = null;
    _later?.cancel();
    prefetch?.call()?.retain(prefetchOwner, const <String>{});
    for (final String k in _slots.keys.toList()) {
      _release(k);
    }
    _current = null;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _later?.cancel();
    _retry?.cancel();
    prefetch?.call()?.retain(prefetchOwner, const <String>{});
    for (final FeedPreviewSlot s in _slots.values) {
      final VoidCallback? l = s._listener;
      if (l != null) s.service.state.removeListener(l);
    }
    _slots.clear();
    unawaited(pool.dispose());
    super.dispose();
  }
}
