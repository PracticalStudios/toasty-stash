/// The player's "Up next" (D43, D45.5): For you recommendations for the
/// scene that opened the player, from the shared For you engine
/// ([ForYouConsumer.player], nudged towards that scene's performers,
/// studio and tags). There is no queue: nothing is added by hand, and the
/// list is not the list the scene was opened from.
///
/// The list is read for the scene that plays and re-ranked for each new
/// one (a fresh For you order related to it), and walked in order: the end-of-scene card, autoplay and Next take
/// its first item; tapping any item plays it. Previous goes back through
/// the scenes played in this player. When fewer than [UpNextFeed.lowWater]
/// remain, or the list is scrolled near its end, the next page is read:
/// Up next is endless (D52.2), paged like Home.
///
/// Memory: at most [UpNextFeed.windowItems] scene cards (8 pages of 20,
/// ~2 KB each: ~320 KB), windowed like Home (B2-4), plus the ids listed
/// and played in this player.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../feed/domain/feed_items.dart';
import '../../feed/engine/feed_engine.dart' show FeedItemType, feedItemKey;
import '../../foryou/engine/foryou_engine.dart';
import '../../foryou/state/foryou_service.dart';
import '../../playlists/data/playlist_source.dart' show playlistSourceProvider;
import '../../playlists/state/playlist_playback.dart';
import 'feed_pager_up_next.dart';
import 'playlist_up_next.dart';
import 'up_next_scope.dart';

export 'feed_pager_up_next.dart'
    show FeedPagerRequest, feedPagerRequestProvider;
export 'playlist_up_next.dart' show PlaylistNow;
export 'up_next_scope.dart';

/// Where Up next comes from. The real one is [ForYouUpNextSource]; tests
/// pass fakes.
abstract interface class UpNextSource {
  /// The next [count] recommendations for a player opened on [about];
  /// [restart] starts a new list. An empty list means no more.
  Future<Result<List<SceneCard>>> page(
    SceneCard about, {
    required bool restart,
    required int count,
  });
}

/// [UpNextSource] over the shared For you engine (scenes only).
class ForYouUpNextSource implements UpNextSource {
  ForYouUpNextSource(this.forYou);

  final ForYouService forYou;

  @override
  Future<Result<List<SceneCard>>> page(
    SceneCard about, {
    required bool restart,
    required int count,
  }) async {
    final ForYouService f = forYou;
    final Result<List<FeedItem>> r = f is ForYouRelatedService
        ? await f.nextRelated(
            ForYouConsumer.player,
            pageSize: count,
            restart: restart,
            related: ForYouRelated.ofScene(about),
          )
        : await f.next(
            ForYouConsumer.player,
            pageSize: count,
            restart: restart,
          );
    return switch (r) {
      Ok<List<FeedItem>>(:final List<FeedItem> value) => Ok<List<SceneCard>>(
        <SceneCard>[
          for (final FeedItem i in value)
            if (i.scene case final SceneCard s) s,
        ],
      ),
      Err<List<FeedItem>>(:final Failure failure) => Err<List<SceneCard>>(
        failure,
      ),
    };
  }
}

/// Up next for the active server; null without one.
final Provider<UpNextSource?> upNextSourceProvider = Provider<UpNextSource?>((
  Ref ref,
) {
  final ForYouService? forYou = ref.watch(forYouServiceProvider);
  return forYou == null ? null : ForYouUpNextSource(forYou);
});

/// What the player shows as Up next.
///
/// Positions: the cards in [items], with [gap] dropped positions (B2-4)
/// sitting before `items[gapAt]`. A dropped position is never read again
/// (For you pages are one-off rankings, like Home's For you).
class UpNextState {
  const UpNextState({
    this.items = const <SceneCard>[],
    this.history = const <String>[],
    this.loading = false,
    this.failed = false,
    this.loadingMore = false,
    this.moreFailed = false,
    this.exhausted = false,
    this.gapAt = 0,
    this.gap = 0,
    this.playlist,
    this.playingId,
    this.generation = 0,
  });

  /// Scenes to play next that are in memory, in For you order.
  final List<SceneCard> items;

  /// Scenes played before the current one in this player, oldest first.
  final List<String> history;

  /// A page is being read (the first one: nothing to show yet).
  final bool loading;

  /// The first page failed; [UpNextFeed.retry] asks again.
  final bool failed;

  /// A further page is being read (a loading row ends the list).
  final bool loadingMore;

  /// A further page failed (an error row with Retry ends the list).
  final bool moreFailed;

  /// For you has nothing more.
  final bool exhausted;

  /// Index in [items] before which the [gap] dropped positions sit.
  final int gapAt;

  /// Positions whose cards were dropped from memory (B2-4).
  final int gap;

  /// A playlist is playing (D104 6 A): this list is the playlist and the
  /// header shows its name, "3 / 8", Loop and Shuffle. Null: For you.
  final PlaylistNow? playlist;

  /// D213 Q1 D: the card in [items] that is playing now. After a move the
  /// old list stays as it is, this card marked, until the list re-ranked
  /// for it swaps in; null when no card is marked.
  final String? playingId;

  /// Bumped each time a re-ranked list replaces the shown one (D213: the
  /// rows cross-fade once).
  final int generation;

  /// Positions in the list (dropped ones included).
  int get length => items.length + gap;

  /// The card at position [i], or null when it was dropped.
  SceneCard? cardAt(int i) {
    if (i < gapAt) return items[i];
    if (i < gapAt + gap) return null;
    final int k = i - gap;
    return k < items.length ? items[k] : null;
  }

  /// The cards still to play: [items] without the marked one.
  Iterable<SceneCard> get upcoming =>
      items.where((SceneCard c) => c.id != playingId);

  /// Next and autoplay never land on the marked card ([playingId]).
  SceneCard? get next {
    for (final SceneCard c in items) {
      if (c.id != playingId) return c;
    }
    return null;
  }

  String? get nextId => next?.id;
  bool get hasNext => next != null;
  bool get hasPrevious => history.isNotEmpty;

  /// The card of [id] when it is in the list.
  SceneCard? cardOf(String id) {
    for (final SceneCard c in items) {
      if (c.id == id) return c;
    }
    return null;
  }

  UpNextState copyWith({
    List<SceneCard>? items,
    List<String>? history,
    bool? loading,
    bool? failed,
    bool? loadingMore,
    bool? moreFailed,
    bool? exhausted,
    int? gapAt,
    int? gap,
    PlaylistNow? playlist,
    String? playingId,
    bool clearPlaying = false,
    int? generation,
  }) => UpNextState(
    items: items ?? this.items,
    history: history ?? this.history,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
    exhausted: exhausted ?? this.exhausted,
    gapAt: gapAt ?? this.gapAt,
    gap: gap ?? this.gap,
    playlist: playlist ?? this.playlist,
    playingId: clearPlaying ? null : playingId ?? this.playingId,
    generation: generation ?? this.generation,
  );
}

/// The Up next list of the open player (dropped when the player closes).
class UpNextFeed extends Notifier<UpNextState> {
  UpNextFeed(this.key);

  /// The player this list belongs to.
  final UpNextKey key;

  /// Scenes read per page.
  static const int pageSize = 20;

  /// Fewer upcoming scenes than this reads the next page.
  static const int lowWater = 5;

  /// Most cards kept in memory (8 pages, B2-4 like Home; ~2 KB each, about
  /// 320 KB). Past that the oldest page after the first [lowWater] scenes
  /// (the ones autoplay and Next take) is dropped; its positions stay as
  /// still placeholders, so the list never jumps.
  static const int windowItems = pageSize * 8;

  /// The list reads the next page when a row this close to its end is
  /// built (scrolling, like Home's load-ahead).
  static const int loadAhead = 5;

  /// Longest wait for the For you source (the session opening after the
  /// player did: cold start, restore) before a read gives up with the failed
  /// list (Retry). Same bound as the editor's capabilities wait.
  static const Duration sourceWait = Duration(seconds: 5);

  SceneCard? _about;
  String? _current;
  bool _exhausted = false;
  bool _reading = false;
  int _serial = 0;

  /// The wait for the For you source, shared by the reads that need it
  /// (null when none is waiting), and its timeout.
  Completer<UpNextSource?>? _sourceWait;
  Timer? _sourceTimer;

  /// Every scene listed in this player (dropped cards included), so a
  /// later page never repeats one: O(positions) short ids.
  final Set<String> _listed = <String>{};

  /// Cards of played scenes, so Previous can put them back in the list.
  final Map<String, SceneCard> _played = <String, SceneCard>{};

  /// The playlist being played (D104 6 A), else null (For you).
  PlaylistUpNext? _pl;

  /// Place in the playlist order of the videos read so far (ordered play).
  final Map<String, int> _plPos = <String, int>{};

  /// Videos played since Shuffle started, the playing one included.
  int _shuffled = 1;

  /// The Feed pager's own pick (D194), else null.
  FeedPagerSource? _pager;

  /// Up next is the Feed pager's pick (D194): a player opened from a Feed
  /// card. The list is walked in order and never re-ranked per video.
  bool get isPager => _pager != null;

  @override
  UpNextState build() {
    // The session can open after the player: a read waiting for the source
    // runs as soon as it turns up (see [_waitForSource]).
    ref.listen<UpNextSource?>(upNextSourceProvider, (
      UpNextSource? _,
      UpNextSource? next,
    ) {
      if (next != null && _sourceWait != null) _endSourceWait(next);
    });
    ref.onDispose(() => _endSourceWait(null));
    return const UpNextState();
  }

  /// Whether [start] ran (Up next knows which scene it is about).
  bool get started => _about != null;

  /// The scene the list was last ranked for (or settled on by Previous):
  /// a second [start] for it does nothing.
  String? _listFor;

  /// The next read replaces the list (a re-rank for a new scene) instead of
  /// adding a page to it.
  bool _replace = false;

  /// A scene starts playing in the player: reads its recommendations.
  /// The player calls it at the moment of the move (a pick, Next, autoplay),
  /// with the card in hand; the scene's own detail arriving later is a no-op.
  ///
  /// - First call: the list for that scene (read once the For you source is
  ///   there: while the session is still opening, the list shows loading).
  /// - The same scene again: nothing.
  /// - A scene the player moved to ([advance], [take]): the list is
  ///   re-ranked for it, a fresh For you order related to that scene.
  ///   The old list stays until the new one is read, then swaps once
  ///   (no blank, no skeleton). Played scenes never come back; a playlist
  ///   keeps its own order (no re-rank).
  /// - A scene after [back]: the list stays (the scene left goes back to
  ///   its head).
  /// - A scene the player did not move to (another player route over this
  ///   one, a new video while another docks): its own list, from scratch.
  void start(SceneCard about) {
    final bool moved = _current == about.id;
    if (_about != null && !moved) _reset();
    _current = about.id;
    _played[about.id] = about;
    if (_about == null) {
      _about = about;
      _listFor = about.id;
      _beginPlaylist(about.id);
      if (_pl == null) _beginPager(about.id);
      unawaited(_read(restart: true));
      return;
    }
    if (_listFor == about.id) return;
    _listFor = about.id;
    if (_pl != null || _pager != null) return;
    _about = about;
    _replace = true;
    // Only scenes played here are left out; the rest of the old list may
    // be ranked again for the new scene.
    _listed
      ..clear()
      ..addAll(_played.keys)
      ..addAll(state.history);
    unawaited(_read(restart: true));
  }

  /// Forgets everything about the previous player (a new, unrelated one
  /// started on this feed).
  void _reset() {
    _serial++;
    _about = null;
    _listFor = null;
    _current = null;
    _exhausted = false;
    _reading = false;
    _replace = false;
    _pl = null;
    _pager = null;
    _shuffled = 1;
    _listed.clear();
    _played.clear();
    _plPos.clear();
    _endSourceWait(null);
    state = const UpNextState();
  }

  /// A playlist asked for this player (Play all, Shuffle, a row tap): Up
  /// next becomes that playlist from [firstId] on (taken once).
  void _beginPlaylist(String firstId) {
    final PlaylistPlayRequest? req = ref
        .read(playlistPlayRequestProvider.notifier)
        .take(firstId);
    final source = ref.read(playlistSourceProvider);
    if (req == null || source == null) return;
    _pl = PlaylistUpNext(source: source, request: req);
    _plPos[firstId] = req.position;
    _shuffled = 1;
    state = state.copyWith(
      playlist: PlaylistNow(
        name: req.name,
        position: req.position + 1,
        total: req.total,
        loop: false,
        shuffle: req.shuffleSeed != null,
      ),
    );
  }

  /// The Feed's full screen was left (D194: the pager is that full
  /// screen's only): moves no longer count as shown in the Feed. D213 Q2 A:
  /// the Feed's list stays as it is (no swap while the video plays on);
  /// the first move (a tap, Next, autoplay) re-ranks it for the new video
  /// (D204 Q4 B, D213 Q1 D). More rows come from For you about the playing
  /// video.
  void endPager() {
    if (_pager == null) return;
    _pager = null;
    final SceneCard? now = _current == null ? null : _played[_current];
    if (now != null) _about = now;
    if (_exhausted) {
      _exhausted = false;
      state = state.copyWith(exhausted: false);
    }
  }

  /// A Feed card asked for the pager (D194) on [firstId] (taken once).
  void _beginPager(String firstId) {
    final FeedPagerRequest? req = ref
        .read(feedPagerRequestProvider.notifier)
        .take(firstId);
    final ForYouService? forYou = ref.read(forYouServiceProvider);
    if (req == null || forYou == null) return;
    _pager = FeedPagerSource(forYou, req);
  }

  /// Loop on or off. Turning it on at the end of the list reads the first
  /// videos again.
  void setPlaylistLoop(bool on) {
    final PlaylistUpNext? pl = _pl;
    final PlaylistNow? now = state.playlist;
    if (pl == null || now == null) return;
    pl.loop = on;
    state = state.copyWith(playlist: now.copyWith(loop: on));
    if (on && _exhausted) {
      _exhausted = false;
      unawaited(_read(restart: false));
    }
  }

  /// Shuffle on (a new random order after the playing video) or off
  /// (playlist order, from the playing video's place when it is known).
  void setPlaylistShuffle(bool on) {
    final PlaylistUpNext? pl = _pl;
    final PlaylistNow? now = state.playlist;
    if (pl == null || now == null || pl.shuffled == on) return;
    int position = 1;
    if (on) {
      pl.reorder(PlaylistUpNext.newSeed());
      _shuffled = 1;
    } else {
      final int at = _plPos[_current] ?? -1;
      pl.reorder(null, from: at + 1);
      position = at + 1;
    }
    _exhausted = false;
    _reading = false;
    state = state.copyWith(
      items: const <SceneCard>[],
      gapAt: 0,
      gap: 0,
      exhausted: false,
      playlist: now.copyWith(shuffle: on, position: on ? 1 : position),
    );
    unawaited(_read(restart: true));
  }

  /// The header's "3 / 8" after the player moved to [id].
  void _syncPlaylist(String id, {required bool forward}) {
    final PlaylistUpNext? pl = _pl;
    final PlaylistNow? now = state.playlist;
    if (pl == null || now == null) return;
    final int delta = forward ? 1 : -1;
    int position;
    if (pl.shuffled) {
      _shuffled = math.max(1, _shuffled + delta);
      position = _shuffled;
    } else {
      position = (_plPos[id] ?? now.position - 1 + delta) + 1;
    }
    if (now.total > 0) position = position.clamp(1, now.total);
    state = state.copyWith(playlist: now.copyWith(position: position));
  }

  /// Reads the first page again after a failure.
  void retry() {
    if (_about == null || !state.failed) return;
    unawaited(_read(restart: true));
  }

  /// Reads the next page (the list neared its end, or Retry on the error
  /// row). Does nothing while a page is read or when For you has no more.
  void loadMore() {
    if (_about == null || state.loading || state.failed) return;
    unawaited(_read(restart: false));
  }

  /// The row at position [i] was built: near the end the next page is
  /// read (after this build; never twice at once; not again after a
  /// failure until Retry).
  void rowBuilt(int i) {
    final UpNextState s = state;
    if (_exhausted || _reading || s.moreFailed || s.loading) return;
    if (i < s.length - loadAhead) return;
    Future<void>.microtask(() {
      if (ref.mounted) loadMore();
    });
  }

  /// The player moves on from [fromId] to the first scene (end of scene,
  /// autoplay, Next). Returns it, or null when there is none.
  SceneCard? advance(String fromId) {
    final SceneCard? n = state.next;
    if (n == null) return null;
    _moveTo(n, fromId);
    return n;
  }

  /// The player moves on from [fromId] to [id] (a tap on an Up next row).
  SceneCard? take(String id, String fromId) {
    // The marked card is the one playing: a tap on it does nothing.
    if (id == state.playingId) return null;
    final SceneCard? c = state.cardOf(id);
    if (c == null) return null;
    _moveTo(c, fromId);
    return c;
  }

  /// Previous: back to the scene played before [currentId]; the current
  /// scene goes back to the head of the list. Returns the id, or null.
  String? back(String currentId) {
    final List<String> h = state.history;
    if (h.isEmpty) return null;
    final String prev = h.last;
    final SceneCard? cur = _played[currentId];
    final int gapAt = _gapAfterRemoval(currentId) + (cur == null ? 0 : 1);
    // A re-rank in flight is about the scene being left: drop it, so it
    // cannot replace the list once the scene is back at the head. A page
    // (fill-more, or a playlist's next page, which has already advanced its
    // position) is kept: dropping it would lose those videos.
    final bool dropRead = _replace;
    if (dropRead) {
      _serial++;
      _reading = false;
    }
    _replace = false;
    state = state.copyWith(
      loading: dropRead ? false : null,
      loadingMore: dropRead ? false : null,
      history: h.sublist(0, h.length - 1),
      items: <SceneCard>[
        ?cur,
        ...state.items.where((SceneCard c) => c.id != currentId),
      ],
      gapAt: state.gap == 0 ? 0 : gapAt,
      clearPlaying: true,
    );
    if (cur != null) _listed.add(cur.id);
    _current = prev;
    _listFor = prev;
    _syncPlaylist(prev, forward: false);
    return prev;
  }

  /// The card of a scene played in this player (or listed), if known.
  SceneCard? cardOf(String id) => _played[id] ?? state.cardOf(id);

  /// [UpNextState.gapAt] once the card [id] leaves the list.
  int _gapAfterRemoval(String id) {
    final UpNextState s = state;
    for (int i = 0; i < s.gapAt && i < s.items.length; i++) {
      if (s.items[i].id == id) return s.gapAt - 1;
    }
    return s.gapAt;
  }

  void _moveTo(SceneCard c, String fromId) {
    _played[c.id] = c;
    _current = c.id;
    // D213 Q1 D: a For you list is re-ranked for [c] right after the move
    // ([start]): until then it stays exactly as it is, [c] marked as
    // playing, and swaps once. A playlist or the Feed pager walks its own
    // list (no re-rank): the card leaves it now.
    final bool hold = _pl == null && _pager == null;
    // Held: only a card marked by an earlier move (now history) leaves.
    final String? drop = hold ? state.playingId : c.id;
    final int gapAt = drop == null ? state.gapAt : _gapAfterRemoval(drop);
    final List<SceneCard> items = drop == null
        ? state.items
        : <SceneCard>[
            for (final SceneCard i in state.items)
              if (i.id != drop) i,
          ];
    // Nothing left to play before the dropped positions: they go
    // (placeholders at the head of the next scene's list help no one).
    final bool ahead = items.take(gapAt).any((SceneCard i) => i.id != c.id);
    state = state.copyWith(
      history: <String>[
        ...state.history.where((String id) => id != fromId),
        fromId,
      ],
      items: items,
      gapAt: gapAt,
      gap: ahead ? state.gap : 0,
      playingId: hold ? c.id : null,
      clearPlaying: !hold,
    );
    _syncPlaylist(c.id, forward: true);
    // D194: a video the pager moved to counts as shown in the Feed.
    _pager?.request.shown?.call(feedItemKey(FeedItemType.scene, c.id));
    // A held list is replaced by the re-rank: a page read for it now would
    // be dropped unseen.
    if (!hold && state.items.length < lowWater) {
      unawaited(_read(restart: false));
    }
  }

  /// The next playlist videos (Loop starts again after the last one).
  Future<Result<List<SceneCard>>> _readPlaylist(PlaylistUpNext pl) async {
    Result<PlaylistChunk> r = await pl.read(pageSize);
    if (r case Ok<PlaylistChunk>(value: PlaylistChunk(:final cards))
        when cards.isEmpty && (state.playlist?.loop ?? false)) {
      pl.rewind();
      if (pl.shuffled) pl.reorder(PlaylistUpNext.newSeed());
      r = await pl.read(pageSize);
    }
    return r.map((PlaylistChunk chunk) {
      if (!pl.shuffled) {
        for (int i = 0; i < chunk.cards.length; i++) {
          _plPos[chunk.cards[i].id] = chunk.first + i;
        }
      }
      final PlaylistNow? now = state.playlist;
      if (now != null && now.total != pl.total) {
        state = state.copyWith(playlist: now.copyWith(total: pl.total));
      }
      return chunk.cards;
    });
  }

  /// A page once the For you source is there. No source after [sourceWait]
  /// (no server, or a session that never opens) is a failed page, so the
  /// list shows Retry; a read superseded meanwhile asks For you for nothing.
  Future<Result<List<SceneCard>>> _pageWhenSourceOpens(
    SceneCard about, {
    required bool restart,
    required int serial,
  }) async {
    final UpNextSource? source = await _waitForSource();
    if (serial != _serial || !ref.mounted) {
      return const Err<List<SceneCard>>(
        TimeoutFailure('Up next read superseded'),
      );
    }
    if (source == null) {
      return const Err<List<SceneCard>>(
        TimeoutFailure('Up next waited too long for the session'),
      );
    }
    return source.page(about, restart: restart, count: pageSize);
  }

  /// The For you source: now, or when the session opens (the listener in
  /// [build] ends the wait). Null after [sourceWait]. Reads that wait at the
  /// same time share one wait; each new read restarts the full [sourceWait]
  /// (only the newest read matters, so it never inherits an older clock).
  Future<UpNextSource?> _waitForSource() {
    final UpNextSource? now = ref.read(upNextSourceProvider);
    if (now != null) return Future<UpNextSource?>.value(now);
    final Completer<UpNextSource?> wait = _sourceWait ??=
        Completer<UpNextSource?>();
    _sourceTimer?.cancel();
    _sourceTimer = Timer(sourceWait, () => _endSourceWait(null));
    return wait.future;
  }

  /// Ends the wait with [source]; null when it timed out or was dropped.
  void _endSourceWait(UpNextSource? source) {
    _sourceTimer?.cancel();
    _sourceTimer = null;
    final Completer<UpNextSource?>? wait = _sourceWait;
    _sourceWait = null;
    if (wait != null && !wait.isCompleted) wait.complete(source);
  }

  Future<void> _read({required bool restart}) async {
    final SceneCard? about = _about;
    final PlaylistUpNext? pl = _pl;
    final UpNextSource? source = pl == null
        ? _pager ?? ref.read(upNextSourceProvider)
        : null;
    if (about == null) return;
    if (!restart && (_exhausted || _reading)) return;
    final int serial = ++_serial;
    _reading = true;
    if (restart) {
      _exhausted = false;
      state = state.copyWith(
        loading: state.items.isEmpty,
        failed: false,
        exhausted: false,
      );
    } else {
      state = state.copyWith(loadingMore: true, moreFailed: false);
    }
    final Result<List<SceneCard>> r = await (pl != null
        ? _readPlaylist(pl)
        : source != null
        ? source.page(about, restart: restart, count: pageSize)
        : _pageWhenSourceOpens(about, restart: restart, serial: serial));
    if (!ref.mounted || serial != _serial) return;
    _reading = false;
    final bool replace = _replace;
    _replace = false;
    switch (r) {
      case Ok<List<SceneCard>>(:final List<SceneCard> value):
        if (replace && value.isEmpty) {
          // Nothing came back for the new scene: the rows that are shown
          // stay (like a failed re-rank); nothing more is asked for.
          _exhausted = true;
          state = state.copyWith(
            loading: false,
            loadingMore: false,
            exhausted: true,
          );
          return;
        }
        if (value.isEmpty) _exhausted = true;
        // The re-ranked list takes the old one's place in one swap (D213:
        // one state change; the mark goes with the old list).
        final List<SceneCard> kept = replace
            ? const <SceneCard>[]
            : state.items;
        // A playlist may show a video again (Loop); only the playing one
        // and the ones already listed are left out.
        if (pl != null) _listed.clear();
        _listed
          ..addAll(<String>[?_current])
          ..addAll(pl == null ? state.history : const <String>[])
          ..addAll(kept.map((SceneCard c) => c.id));
        List<SceneCard> items = <SceneCard>[
          ...kept,
          for (final SceneCard c in value)
            if (_listed.add(c.id)) c,
        ];
        int gapAt = replace ? 0 : state.gapAt;
        int gap = replace ? 0 : state.gap;
        // B2-4: keep at most [windowItems]; drop the oldest page after the
        // scenes that play next.
        while (items.length > windowItems) {
          if (gap == 0) gapAt = math.min(lowWater, items.length);
          final int drop = math.min(pageSize, items.length - gapAt);
          if (drop <= 0) break;
          items = <SceneCard>[
            ...items.sublist(0, gapAt),
            ...items.sublist(gapAt + drop),
          ];
          gap += drop;
        }
        state = state.copyWith(
          loading: false,
          failed: false,
          loadingMore: false,
          moreFailed: false,
          exhausted: _exhausted,
          items: items,
          gapAt: gapAt,
          gap: gap,
          clearPlaying: replace,
          generation: replace ? state.generation + 1 : null,
        );
        // Everything on this page was already played or listed.
        if (pl == null && value.isNotEmpty && state.items.length < lowWater) {
          unawaited(_read(restart: false));
        }
      case Err<List<SceneCard>>() when replace:
        // A failed re-rank quietly keeps the list that is shown.
        state = state.copyWith(loading: false, loadingMore: false);
      case Err<List<SceneCard>>():
        state = state.copyWith(
          loading: false,
          loadingMore: false,
          failed: state.items.isEmpty,
          moreFailed: state.items.isNotEmpty,
        );
    }
  }
}

/// One player's Up next, by its [UpNextKey] (see [UpNextScope]); a closed
/// player drops it.
final upNextFeedProvider = NotifierProvider.autoDispose
    .family<UpNextFeed, UpNextState, UpNextKey>(UpNextFeed.new);
