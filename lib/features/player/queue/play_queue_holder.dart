/// Play queue of the active server (P2.5, FEATURE-PARITY E5, A10): scene
/// ids only, shared by the player and by any screen that offers "Play
/// next" / "Add to queue" / "Play all". The order rules live in the domain
/// [PlayQueue]; this holder adds what the app needs around it: whether the
/// current item has been played yet, and a durable copy per server (under
/// `servers/<id>/`, so deleting a server with its data clears it) so the
/// queue survives a restart. Switching servers swaps in that server's
/// queue; ids never cross servers.
///
/// Memory O(Q) ids (Q <= [playlistWindow] + [playlistPrefetch] in list
/// mode); every operation O(Q); persistence writes O(Q) bytes.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/result.dart';
import '../../../data/connection/server_registry.dart';
import '../../settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;
import '../domain/play_queue.dart';
import 'player_server_scope.dart';

/// Immutable view of the queue for widgets.
class PlayQueueState {
  const PlayQueueState({
    this.ids = const <String>[],
    this.currentIndex,
    this.currentStarted = false,
    this.repeatMode = RepeatMode.off,
    this.shuffle = false,
    this.upNext = const <String>[],
    this.previousId,
    this.listOffset = 0,
    this.listTotal,
    this.playOrder = const <int>[],
  });

  final List<String> ids;
  final int? currentIndex;

  /// The player has started the current item (so it counts as watched
  /// when another scene is opened from outside the player).
  final bool currentStarted;
  final RepeatMode repeatMode;
  final bool shuffle;

  /// Ids after the current one, in play order.
  final List<String> upNext;

  /// Id that "previous" moves to, or null.
  final String? previousId;

  /// Continuous playback from a list: index in that list of the first id
  /// in [ids], and the list's length (null when the queue is not a list).
  final int listOffset;
  final int? listTotal;

  /// Indexes into [ids] in the order they play (list order unless
  /// shuffled). The playlist shows the queue in this order.
  final List<int> playOrder;

  String? get currentId => currentIndex == null ? null : ids[currentIndex!];
  String? get nextId => upNext.isEmpty ? null : upNext.first;
  bool get hasNext => nextId != null;
  bool get hasPrevious => previousId != null;
  bool get isEmpty => ids.isEmpty;
}

/// A list the player walks through in continuous playback (for example a
/// Browse result): its length and the ids of a range. Implemented by the
/// list's owner; only ids cross this seam.
abstract interface class PlayListSource {
  int get total;

  /// Ids of items [start] .. [start] + [count] - 1.
  Future<List<String>> idsAt(int start, int count);
}

/// Fork `PlaybackPage.kt`: `MAX_PLAYLIST_SIZE`, `PLAYLIST_THRESHOLD`,
/// `PLAYLIST_PREFETCH`.
const int playlistWindow = 50;
const int playlistThreshold = 10;
const int playlistPrefetch = 15;

/// Storage key of the durable queue, under the server's prefix.
const String playQueueStorageKey = 'player.queue.v1';

/// Where the queue of [serverId] is stored.
String playQueueStorageKeyFor(String serverId) =>
    '${ServerRegistry.serverPrefix(serverId)}$playQueueStorageKey';

/// Owns the [PlayQueue] of the active server.
class PlayQueueHolder extends Notifier<PlayQueueState> {
  PlayQueue _queue = PlayQueue();
  bool _started = false;

  /// Server this queue belongs to (null: none open, nothing is stored).
  String? _server;

  /// Continuous playback: the list being walked and where the loaded
  /// window starts in it (fork `PlaylistPlaybackPage` sliding window).
  PlayListSource? _source;
  int _offset = 0;
  bool _extending = false;
  bool _restored = false;

  @override
  PlayQueueState build() {
    // A server switch rebuilds the holder with that server's queue.
    _server = ref.watch(playbackServerIdProvider);
    _queue = PlayQueue();
    _started = false;
    _source = null;
    _offset = 0;
    _extending = false;
    _restored = false;
    unawaited(_restore(_server));
    return const PlayQueueState();
  }

  PlayQueueState _snapshot() {
    final List<int> order = _queue.playOrder;
    final int? cur = _queue.currentIndex;
    final int pos = cur == null ? -1 : order.indexOf(cur);
    final List<String> ids = _queue.ids;
    final int? prev = _queue.peekPrevious();
    final List<String> upNext = <String>[
      if (pos >= 0)
        for (final int i in order.sublist(pos + 1)) ids[i],
    ];
    // Repeat-all wraps: the first item follows the last one.
    final int? wrap = _queue.peekNext();
    if (upNext.isEmpty && wrap != null && wrap != cur) upNext.add(ids[wrap]);
    return PlayQueueState(
      ids: ids,
      currentIndex: cur,
      currentStarted: _started,
      repeatMode: _queue.repeatMode,
      shuffle: _queue.shuffle,
      upNext: upNext,
      previousId: prev == null || prev == cur ? null : ids[prev],
      listOffset: _source == null ? 0 : _offset,
      listTotal: _source?.total,
      playOrder: order,
    );
  }

  void _commit() {
    state = _snapshot();
    unawaited(_persist());
  }

  Future<void> _restore(String? server) async {
    if (_restored) return;
    _restored = true;
    try {
      final SharedPreferences prefs = await ref.read(
        appPreferencesStorageProvider,
      )();
      // The queue used to be one app-wide list; it is dropped, since its
      // ids can't be tied to a server.
      if (prefs.containsKey(playQueueStorageKey)) {
        await prefs.remove(playQueueStorageKey);
      }
      if (server == null || !ref.mounted || server != _server) return;
      final String? raw = prefs.getString(playQueueStorageKeyFor(server));
      if (raw == null) return;
      // A queue changed before the stored one finished loading wins.
      if (!_queue.isEmpty) return;
      final Object? json = jsonDecode(raw);
      final Result<PlayQueue> q = PlayQueue.fromJson(json);
      if (q case Ok<PlayQueue>(:final PlayQueue value)) {
        _queue = value;
        _started = json is Map && json['started'] == true;
        state = _snapshot();
      }
    } catch (_) {
      // Unreadable storage: start with an empty queue.
    }
  }

  Future<void> _persist() async {
    final String? server = _server;
    if (server == null) return;
    final String json = jsonEncode(<String, Object?>{
      ..._queue.toJson(),
      'started': _started,
    });
    try {
      final SharedPreferences prefs = await ref.read(
        appPreferencesStorageProvider,
      )();
      await prefs.setString(playQueueStorageKeyFor(server), json);
    } catch (_) {
      // Storage unavailable: the in-memory queue still works.
    }
  }

  /// Ids still to play when a scene is opened from outside the player:
  /// the current item too while it has not been started.
  List<String> _pending() {
    final PlayQueueState s = _snapshot();
    final String? cur = s.currentId;
    return <String>[if (cur != null && !_started) cur, ...s.upNext];
  }

  /// The player opens [sceneId] from outside (scene detail, a card). A
  /// queued id becomes current in place; any other id is put first, ahead
  /// of the items still to play (items already played are dropped).
  void open(String sceneId) {
    final int at = _queue.ids.indexOf(sceneId);
    if (at >= 0) {
      if (_queue.currentIndex != at) _started = false;
      _queue.jumpTo(at);
      _commit();
      return;
    }
    final List<String> rest = _pending();
    _source = null;
    _queue = PlayQueue(
      ids: <String>[sceneId, ...rest.where((String id) => id != sceneId)],
      repeatMode: _queue.repeatMode,
      shuffle: _queue.shuffle,
    );
    _started = false;
    _commit();
  }

  /// The player started playing the current item.
  void markStarted() {
    if (_started) return;
    _started = true;
    _commit();
  }

  /// Plays [sceneId] right after the current item (or first, when nothing
  /// has been started). An id already queued moves there.
  void playNext(String sceneId) {
    _source = null;
    if (_queue.isEmpty) {
      _queue = PlayQueue(
        ids: <String>[sceneId],
        repeatMode: _queue.repeatMode,
        shuffle: _queue.shuffle,
      );
      _started = false;
      _commit();
      return;
    }
    if (_queue.currentId == sceneId) return;
    _removeId(sceneId);
    final int cur = _queue.currentIndex ?? 0;
    final int target = _started ? cur + 1 : cur;
    _queue.append(<String>[sceneId]);
    _queue.move(_queue.length - 1, target.clamp(0, _queue.length - 1));
    if (!_started) _queue.jumpTo(target.clamp(0, _queue.length - 1));
    _commit();
  }

  /// Adds [sceneId] at the end (no-op when it is already queued).
  void addToQueue(String sceneId) {
    if (_queue.ids.contains(sceneId)) return;
    _source = null;
    if (_queue.isEmpty) _started = false;
    _queue.append(<String>[sceneId]);
    _commit();
  }

  void _removeId(String sceneId) {
    final int at = _queue.ids.indexOf(sceneId);
    if (at >= 0) _queue.removeAt(at);
  }

  /// Removes [sceneId] from the queue.
  void remove(String sceneId) {
    _source = null;
    final String? cur = _queue.currentId;
    _removeId(sceneId);
    if (cur == sceneId) _started = false;
    _commit();
  }

  /// Moves to the next item; its id, or null at the end.
  String? next() {
    if (!_queue.next()) return null;
    _started = false;
    _commit();
    unawaited(extendWindow());
    return _queue.currentId;
  }

  /// Moves to the previous item; its id, or null at the start.
  String? previous() {
    if (!_queue.previous()) return null;
    _started = false;
    _commit();
    unawaited(extendWindow());
    return _queue.currentId;
  }

  /// Makes [sceneId] current; false when it is not queued.
  bool jumpTo(String sceneId) {
    final int at = _queue.ids.indexOf(sceneId);
    if (at < 0 || !_queue.jumpTo(at)) return false;
    _started = false;
    _commit();
    unawaited(extendWindow());
    return true;
  }

  /// The current item finished by itself. Returns the id to play next
  /// (the same id for repeat-one), or null when the queue is done.
  String? onItemEnded() {
    final String? before = _queue.currentId;
    final QueueAdvance a = _queue.onItemEnded();
    switch (a) {
      case PlayIndex():
        if (_queue.currentId != before) _started = false;
        _commit();
        unawaited(extendWindow());
        return _queue.currentId;
      case QueueFinished():
        return null;
    }
  }

  // ------------------------------------------------ continuous playback

  /// Continuous playback (fork, on by default since bc98c208): playing a
  /// scene from a list makes the list the queue. Only a window of ids is
  /// held — [playlistWindow] around [startIndex] — and it slides as the
  /// player moves (fork 4b8c41dc: works past 50 items). Editing the queue
  /// by hand (Play next, Add to queue, remove, opening another scene)
  /// ends list mode and keeps the ids already loaded. Completes with false
  /// (queue unchanged) when no id could be read.
  Future<bool> playList(PlayListSource source, int startIndex) async {
    final int total = source.total;
    if (total <= 0) return false;
    final int start = startIndex.clamp(0, total - 1);
    final int windowStart = start - playlistThreshold < 0
        ? 0
        : start - playlistThreshold;
    final int windowEnd = windowStart + playlistWindow > total
        ? total
        : windowStart + playlistWindow;
    final String? server = _server;
    final List<String> ids = await source.idsAt(
      windowStart,
      windowEnd - windowStart,
    );
    if (!ref.mounted || server != _server || ids.isEmpty) return false;
    _source = source;
    _offset = windowStart;
    _queue = PlayQueue(
      ids: ids,
      currentIndex: (start - windowStart).clamp(0, ids.length - 1),
      repeatMode: _queue.repeatMode,
      shuffle: _queue.shuffle,
    );
    _started = false;
    _commit();
    return true;
  }

  /// Plays item [listIndex] of the list; a far jump reloads the window
  /// around it (fork: reset the window on large jumps). Returns its id.
  Future<String?> jumpToListIndex(int listIndex) async {
    final PlayListSource? source = _source;
    if (source == null) return null;
    final int local = listIndex - _offset;
    if (local >= 0 && local < _queue.length) {
      _queue.jumpTo(local);
      _started = false;
      _commit();
      await extendWindow();
      return _queue.currentId;
    }
    await playList(source, listIndex);
    return _queue.currentId;
  }

  /// Loads [playlistPrefetch] more ids when fewer than
  /// [playlistThreshold] remain on either side of the current one, then
  /// drops ids far from the current one so at most [playlistWindow] stay
  /// (the offset follows). Shuffle order is kept. O(prefetch + Q) per call.
  Future<void> extendWindow() async {
    final PlayListSource? source = _source;
    final int? cur = _queue.currentIndex;
    if (source == null || cur == null || _extending) return;
    _extending = true;
    try {
      final int count = _queue.length;
      final int loadedEnd = _offset + count;
      if (count - cur < playlistThreshold && source.total > loadedEnd) {
        final int n = loadedEnd + playlistPrefetch > source.total
            ? source.total - loadedEnd
            : playlistPrefetch;
        final List<String> more = await source.idsAt(loadedEnd, n);
        if (!ref.mounted || !identical(_source, source)) return;
        _queue.append(more);
        // Keep [playlistThreshold] ids behind the current one at least.
        final int drop = _queue.length - playlistWindow;
        final int behind = (_queue.currentIndex ?? 0) - playlistThreshold;
        final int front = drop < behind ? drop : behind;
        if (front > 0) {
          _queue.trimFront(front);
          _offset += front;
        }
        _commit();
      }
      final int? now = _queue.currentIndex;
      if (now != null && now < playlistThreshold && _offset > 0) {
        final int newStart = _offset - playlistPrefetch < 0
            ? 0
            : _offset - playlistPrefetch;
        final List<String> before = await source.idsAt(
          newStart,
          _offset - newStart,
        );
        if (!ref.mounted || !identical(_source, source)) return;
        _queue.prepend(before);
        _offset = newStart;
        // Keep [playlistThreshold] ids after the current one at least.
        final int drop = _queue.length - playlistWindow;
        final int ahead =
            _queue.length - 1 - (_queue.currentIndex ?? 0) - playlistThreshold;
        final int back = drop < ahead ? drop : ahead;
        if (back > 0) _queue.trimBack(back);
        _commit();
      }
    } finally {
      _extending = false;
    }
  }

  /// Moves the item at [from] to [to] (drag to reorder in the playlist).
  /// A reordered list is the user's own queue: list mode ends and the ids
  /// already loaded stay.
  void move(int from, int to) {
    if (!_queue.move(from, to)) return;
    _source = null;
    _commit();
  }

  /// Drag to reorder on the playlist as shown: [from] and [to] are
  /// positions in play order. While shuffled this changes what plays next
  /// (R3-4); otherwise it is [move]. List mode ends like for [move].
  void movePlayed(int from, int to) {
    if (!_queue.movePlayOrder(from, to)) return;
    _source = null;
    _commit();
  }

  void setRepeat(RepeatMode mode) {
    _queue.repeatMode = mode;
    _commit();
  }

  void setShuffle(bool enabled) {
    _queue.setShuffle(enabled);
    _commit();
  }

  /// Empties the queue.
  void clear() {
    _source = null;
    _queue = PlayQueue(repeatMode: _queue.repeatMode, shuffle: _queue.shuffle);
    _started = false;
    _commit();
  }
}

/// The queue of the active server (ids only).
final NotifierProvider<PlayQueueHolder, PlayQueueState> playQueueProvider =
    NotifierProvider<PlayQueueHolder, PlayQueueState>(PlayQueueHolder.new);
