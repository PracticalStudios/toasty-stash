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
import '../../playlists/data/playlist_source.dart'
    show PlaylistSource, playlistSourceProvider;
import '../../playlists/state/playlist_playback.dart';
import 'feed_pager_up_next.dart';
import 'list_up_next.dart';
import 'playlist_up_next.dart';
import 'up_next_scope.dart';

export 'feed_pager_up_next.dart'
    show FeedPagerRequest, feedPagerRequestProvider;
export 'list_up_next.dart' show sceneListReaderProvider;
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
    this.listOpen = false,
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

  /// The playlist's own list is open (it starts closed).
  final bool listOpen;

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
    bool? listOpen,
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
    listOpen: listOpen ?? this.listOpen,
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

  /// Every scene a For you read has answered with since the list started:
  /// a read with none but these adds nothing new, and the list is over (a
  /// source that repeats itself is never read again and again).
  final Set<String> _offered = <String>{};

  /// Cards of played scenes, so Previous can put them back in the list.
  final Map<String, SceneCard> _played = <String, SceneCard>{};

  /// The playlist being played (D104 6 A), else null (For you).
  PlaylistUpNext? _pl;

  /// Place in the playlist order of the videos read so far (ordered play).
  final Map<String, int> _plPos = <String, int>{};

  /// Videos played since Shuffle started, the playing one included.
  int _shuffled = 1;

  /// While a playlist plays: the player's other list, the suggestions for
  /// the playing video (For you, [suggest]), and the playlist's own videos,
  /// which it leaves out.
  final UpNextKey suggestionsKey = UpNextKey();
  ProviderSubscription<UpNextState>? _suggestions;
  Future<Set<String>?>? _playlistIds;

  /// The playlist's ids in list order, once read: the place of any video.
  List<String>? _listOrder;

  /// The video that was playing when the order changed under it: it is
  /// number 1 and is taken out of the order that follows. [_leadAt] is its
  /// place there, null until a page or the ids show it.
  String? _lead;
  int? _leadAt;

  /// Videos a row tap went to: Previous from one reads on from where it
  /// lands, not back to the row.
  final Set<String> _jumped = <String>{};

  /// Loop has read into its next round: the order of the round still shown,
  /// the next round's places, and its first videos while they wait for the
  /// last one of this round ([_turned]: still waiting).
  (int?,)? _round;
  Map<String, int> _nextPos = <String, int>{};
  List<SceneCard>? _ahead;
  bool _turned = false;

  /// The read in flight went round to the start of the playlist.
  bool _wrapped = false;

  /// A suggestions list only: the videos it leaves out, and how many reads
  /// in a row added nothing ([dryReads] end it: with most of the library in
  /// the playlist, For you is not read to its end).
  Future<Set<String>?>? _without;
  int _dry = 0;
  static const int dryReads = 5;

  /// Longest wait for the ids of a whole playlist (thousands: one answer).
  static const Duration idsWait = Duration(seconds: 30);

  /// Places in the random order (Shuffle) of the videos read, and the
  /// header's number of each video moved to (Previous shows it again).
  final Map<String, int> _randomPos = <String, int>{};
  final Map<String, int> _shown = <String, int>{};

  /// The Feed pager's own pick (D194), else null.
  FeedPagerSource? _pager;

  /// Up next is the Feed pager's pick (D194): a player opened from a Feed
  /// card. The list is walked in order and never re-ranked per video.
  bool get isPager => _pager != null;

  /// Up next is a video list ("Play all", D260): see [PlaylistUpNext.isList].
  bool get isList => _pl?.isList ?? false;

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
  ///
  /// [list] is the video list the player page was opened to play (D260). A
  /// list asked for the video already here starts it again as that list.
  void start(SceneCard about, {PlaylistPlayRequest? list}) {
    final PlaylistPlayRequest? asked = ref
        .read(playlistPlayRequestProvider.notifier)
        .pendingList;
    if (_about != null &&
        asked?.sceneId == about.id &&
        !identical(_pl?.request, asked)) {
      _reset();
    }
    final bool moved = _current == about.id;
    if (_about != null && !moved) _reset();
    _current = about.id;
    _played[about.id] = about;
    if (_about == null) {
      _about = about;
      _listFor = about.id;
      _beginPlaylist(about.id, list);
      if (_pl == null) _beginPager(about.id);
      unawaited(_read(restart: true));
      _suggest(about);
      return;
    }
    if (_listFor == about.id) return;
    _listFor = about.id;
    if (_pl != null) _suggest(about);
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
    _offered.clear();
    _played.clear();
    _plPos.clear();
    _randomPos.clear();
    _shown.clear();
    _suggestions?.close();
    _suggestions = null;
    _playlistIds = null;
    _without = null;
    _dry = 0;
    _endSourceWait(null);
    _listOrder = null;
    _lead = null;
    _leadAt = null;
    _jumped.clear();
    _round = null;
    _ahead = null;
    _turned = false;
    _wrapped = false;
    state = const UpNextState();
  }

  /// A playlist asked for this player (Play all, Shuffle, a row tap): Up
  /// next becomes that playlist from [firstId] on (taken once).
  void _beginPlaylist(String firstId, PlaylistPlayRequest? held) {
    final PlaylistPlayRequest? taken = ref
        .read(playlistPlayRequestProvider.notifier)
        .take(firstId);
    final PlaylistPlayRequest? req = held?.sceneId == firstId ? held : taken;
    if (req == null) return;
    final UpNextPageRead? read = _readerOf(req);
    if (read == null) return;
    _pl = PlaylistUpNext(page: read, request: req);
    (req.shuffleSeed == null ? _plPos : _randomPos)[firstId] = req.position;
    _shuffled = req.position + 1;
    _shown[firstId] = req.position + 1;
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

  UpNextPageRead? _readerOf(PlaylistPlayRequest req) {
    if (req.list case final SceneListQuery list) {
      return ref.read(sceneListReaderProvider)?.call(list);
    }
    final PlaylistSource? source = ref.read(playlistSourceProvider);
    if (source == null) return null;
    return (int page, int perPage, int? shuffleSeed) => source.scenesOf(
      req.listId,
      page: page,
      perPage: perPage,
      shuffleSeed: shuffleSeed,
    );
  }

  /// The ids of the whole playlist: one request of ids only (nothing when
  /// the playlist was already read as ids), ~50 bytes a video in memory.
  /// Null when they cannot be read: then there are no suggestions, rather
  /// than ones that may be the playlist's own videos.
  Future<Set<String>?> _idsOf(PlaylistPlayRequest req) async =>
      (await _orderOf(req, null))?.toSet();

  /// The playlist's ids in list order, or in [seed]'s random order.
  Future<List<String>?> _orderOf(PlaylistPlayRequest req, int? seed) async {
    if (req.list?.ids case final List<String> ids) {
      return seed == null
          ? ids
          : (<String>[...ids]..shuffle(math.Random(seed)));
    }
    try {
      final SceneListIds? read = ref.read(sceneListIdsProvider);
      if (read == null) return null;
      final SceneListQuery list =
          req.list ??
          SceneListQuery(
            sort: 'group_scene_number',
            direction: 'ASC',
            filter: PlaylistRepository.sceneFilterOf(req.listId),
          );
      final Result<List<String>> r = await read(
        seed == null
            ? list
            : SceneListQuery(
                sort: 'random_$seed',
                direction: 'ASC',
                q: list.q,
                filter: list.filter,
              ),
        req.total,
      ).timeout(idsWait);
      return r.valueOrNull;
    } on Object {
      return null;
    }
  }

  /// A playlist plays [about]: the suggestions beside it are read for it.
  /// They never hold up the playlist.
  void _suggest(SceneCard about) {
    final PlaylistUpNext? pl = _pl;
    if (pl == null) return;
    final Future<Set<String>?> ids = _playlistIds ??= _idsOf(pl.request);
    unawaited(
      ids.then((Set<String>? read) {
        if (!identical(_playlistIds, ids)) return;
        if (read == null) _playlistIds = null;
        _listOrder = read?.toList();
      }),
    );
    _suggestions ??= ref.listen<UpNextState>(
      upNextFeedProvider(suggestionsKey),
      (UpNextState? _, UpNextState _) {},
    );
    ref.read(upNextFeedProvider(suggestionsKey).notifier).suggest(about, ids);
  }

  /// This list is the suggestions beside a playlist: For you for [about],
  /// re-ranked for each new one like Up next, leaving out [without].
  void suggest(SceneCard about, Future<Set<String>?> without) {
    if (_listFor == about.id) return;
    final bool first = _about == null;
    _about = about;
    _current = about.id;
    _listFor = about.id;
    _played[about.id] = about;
    _without = without;
    _dry = 0;
    if (!first) {
      _replace = true;
      _listed
        ..clear()
        ..addAll(_played.keys);
    }
    unawaited(_read(restart: true));
  }

  /// Opens or closes the playlist's own list.
  void toggleList() => state = state.copyWith(listOpen: !state.listOpen);

  /// The playing video, its place in the play order (-1 when it leads it,
  /// null when not known) and what names that order.
  SceneCard? get playingCard => _played[_current];
  int? get playingPlace => _placeOf(_current);
  Object? get orderKey =>
      (_pl?.request, _round == null ? _pl?.shuffleSeed : _round!.$1, _lead);

  /// The video ahead of the order, and its own place in it when known.
  SceneCard? get leadCard => _played[_lead];
  int? get leadPlace => _leadAt;

  /// The place of [id] in the play order, when known.
  int? _placeOf(String? id) {
    if (id != null && id == _lead) return -1;
    if (_pl?.shuffled ?? false) return _randomPos[id];
    final int at = _plPos[id] ?? _listOrder?.indexOf(id ?? '') ?? -1;
    return at < 0 ? null : at;
  }

  /// The number (1 .. total) of video [id] at [place] of the play order.
  int numberAt(String? id, int place) {
    if (place < 0 || id == _lead) return 1;
    final int total = state.playlist?.total ?? 0;
    int number = place + 1;
    if (_lead != null) {
      // Not seen yet, the leading video is taken to come later, except
      // from the last page: that page shows it when it is there.
      final int? d = _leadAt;
      final bool after = d != null
          ? place > d
          : place ~/ pageSize == (total - 1) ~/ pageSize;
      if (!after) number = place + 2;
    }
    return total > 0 ? math.min(number, total) : number;
  }

  /// The leading video's own place is [place]: the numbers follow.
  void _foundLead(int place) {
    if (_lead == null || _leadAt != null) return;
    _leadAt = place;
    final PlaylistNow? now = state.playlist;
    final int? at = _placeOf(_current);
    if (now == null) return;
    state = state.copyWith(
      playlist: now.copyWith(
        position: at == null ? now.position : numberAt(_current, at),
      ),
    );
  }

  /// Leaves the next round that was read ahead: back to the order of the
  /// round being played, at its end.
  bool _leaveNextRound() {
    final (int?,)? round = _round;
    final PlaylistUpNext? pl = _pl;
    if (round == null || pl == null) return false;
    _round = null;
    _ahead = null;
    _turned = false;
    _wrapped = false;
    pl.reorder(round.$1, from: pl.total);
    return true;
  }

  /// One page of the playlist in its play order (the opened list).
  Future<Result<EntityPage<SceneCard>>>? orderPage(int page, int perPage) {
    final PlaylistUpNext? pl = _pl;
    if (pl == null) return null;
    final Future<Result<EntityPage<SceneCard>>> read = pl.page(
      page,
      perPage,
      _round == null ? pl.shuffleSeed : _round!.$1,
    );
    unawaited(
      read.then((Result<EntityPage<SceneCard>> r) {
        if (!ref.mounted || !identical(_pl, pl) || _lead == null) return;
        final int at =
            r.valueOrNull?.items.indexWhere((SceneCard c) => c.id == _lead) ??
            -1;
        if (at >= 0) _foundLead((page - 1) * perPage + at);
      }),
    );
    return read;
  }

  /// A tap on a row of the opened list: [card], at [place] of the play order
  /// and numbered [position] in the header, plays; the list goes on after it.
  SceneCard? jumpTo(SceneCard card, int place, int position, String fromId) {
    final PlaylistUpNext? pl = _pl;
    final PlaylistNow? now = state.playlist;
    if (pl == null || now == null || card.id == _current) return null;
    // Read ahead into the next round: a row is of this one.
    final bool left = _leaveNextRound();
    final int at = left || state.gap > 0
        ? -1
        : state.items.indexWhere((SceneCard c) => c.id == card.id);
    _played[card.id] = card;
    _current = card.id;
    if (card.id != _lead) {
      (pl.shuffled ? _randomPos : _plPos)[card.id] = place;
    }
    _jumped.add(card.id);
    _shuffled = position;
    _shown[card.id] = position;
    state = state.copyWith(
      history: <String>[
        ...state.history.where((String id) => id != fromId),
        fromId,
      ],
      items: at < 0 ? const <SceneCard>[] : state.items.sublist(at + 1),
      gapAt: 0,
      gap: 0,
      playlist: now.copyWith(position: position),
      clearPlaying: true,
    );
    if (at < 0) {
      _readFrom(pl, place + 1);
    } else if (state.items.length < lowWater) {
      unawaited(_read(restart: false));
    }
    return card;
  }

  /// Drops what is read ahead and reads the playlist again from [place].
  void _readFrom(PlaylistUpNext pl, int place) {
    _leaveNextRound();
    pl.reorder(pl.shuffleSeed, from: place);
    _wrapped = false;
    _serial++;
    _reading = false;
    _exhausted = false;
    state = state.copyWith(
      items: const <SceneCard>[],
      gapAt: 0,
      gap: 0,
      exhausted: false,
      loadingMore: false,
      moreFailed: false,
    );
    unawaited(_read(restart: true));
  }

  /// [id] could not be played and was skipped: Previous passes over it.
  void forget(String id) => state = state.copyWith(
    history: <String>[
      for (final String h in state.history)
        if (h != id) h,
    ],
  );

  /// The Feed's full screen was left (D194: the pager is that full
  /// screen's only): moves no longer count as shown in the Feed. D213 Q2 A:
  /// the Feed's list stays as it is (no swap while the video plays on);
  /// the first move (a tap, Next, autoplay) re-ranks it for the new video
  /// (D204 Q4 B, D213 Q1 D). More rows come from For you about the playing
  /// video.
  void endPager() {
    if (_pager == null) return;
    _pager = null;
    _offered.clear(); // For you takes over from the pager.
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
    if (!on && _round != null) {
      // What was read of the next round is not played: the list ends.
      // [_turned]: the videos waiting are still this round's.
      final bool keep = _turned;
      _leaveNextRound();
      _serial++;
      _reading = false;
      _exhausted = true;
      state = state.copyWith(
        items: keep ? state.items : const <SceneCard>[],
        gapAt: keep ? state.gapAt : 0,
        gap: keep ? state.gap : 0,
        loading: false,
        loadingMore: false,
        exhausted: true,
      );
    }
    if (on && _exhausted) {
      _exhausted = false;
      unawaited(_read(restart: false));
    }
  }

  /// Shuffle on (a new random order after the playing video) or off
  /// (playlist order, from the playing video's place when it is known).
  /// Never waits for the ids: a video whose place is not known leads.
  void setPlaylistShuffle(bool on) {
    final PlaylistUpNext? pl = _pl;
    final PlaylistNow? now = state.playlist;
    if (pl == null || now == null || pl.shuffled == on) return;
    int position = 1;
    _shown.clear();
    _jumped.clear();
    _round = null;
    _ahead = null;
    _turned = false;
    _wrapped = false;
    final String? playing = _current;
    final int at = on
        ? -1
        : _plPos[playing] ?? _listOrder?.indexOf(playing ?? '') ?? -1;
    _lead = at < 0 ? playing : null;
    _leadAt = null;
    if (on) {
      _randomPos.clear();
      final int seed = PlaylistUpNext.newSeed();
      pl.reorder(seed);
      if (playing != null) _findLead(pl, playing, seed);
    } else {
      pl.reorder(null, from: at + 1);
      position = math.max(1, at + 1);
      if (at < 0) _placeLater(pl);
    }
    _shuffled = position;
    if (playing != null) _shown[playing] = position;
    _exhausted = false;
    _reading = false;
    state = state.copyWith(
      items: const <SceneCard>[],
      gapAt: 0,
      gap: 0,
      exhausted: false,
      playlist: now.copyWith(shuffle: on, position: position),
    );
    unawaited(_read(restart: true));
  }

  /// Where [playing] is in the order of [seed], from the ids, whenever they
  /// come (nothing waits for them; a page can show it first).
  void _findLead(PlaylistUpNext pl, String playing, int seed) {
    unawaited(
      _orderOf(pl.request, seed).then((List<String>? read) {
        if (!ref.mounted || !identical(_pl, pl)) return;
        if (pl.shuffleSeed != seed || _lead != playing) return;
        final int at = read?.indexOf(playing) ?? -1;
        if (at >= 0) _foundLead(at);
      }),
    );
  }

  /// Shuffle went off before the ids were read: the playing video's place
  /// is taken from them when they come.
  void _placeLater(PlaylistUpNext pl) {
    unawaited(
      _playlistIds?.then((Set<String>? read) {
        if (!ref.mounted || !identical(_pl, pl) || pl.shuffled) return;
        final PlaylistNow? now = state.playlist;
        final int at = read?.toList().indexOf(_current ?? '') ?? -1;
        if (now == null || at < 0 || _lead == null) return;
        _lead = null;
        _leadAt = null;
        state = state.copyWith(playlist: now.copyWith(position: at + 1));
        _readFrom(pl, at + 1);
      }),
    );
  }

  /// The header's "3 / 8" after the player moved to [id].
  void _syncPlaylist(String id, {required bool forward}) {
    final PlaylistUpNext? pl = _pl;
    final PlaylistNow? now = state.playlist;
    if (pl == null || now == null) return;
    final int delta = forward ? 1 : -1;
    final int? place = _placeOf(id);
    int position;
    if (place != null) {
      position = numberAt(id, place);
    } else {
      final int counted = (pl.shuffled ? _shuffled : now.position) + delta;
      position = forward ? counted : _shown[id] ?? counted;
    }
    position = math.max(1, position);
    if (now.total > 0) position = math.min(position, now.total);
    _shuffled = position;
    _shown[id] = position;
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
    if (_pl case final PlaylistUpNext pl) {
      // A row tap can have left [prev] far from the video it was left for:
      // what follows is then what follows [prev] in the list.
      // Reached by a row tap, [currentId] can be far from [prev]: what
      // follows is then what follows [prev]. Else it comes next again.
      final bool jumped = _jumped.remove(currentId);
      final bool left = _leaveNextRound();
      final int? from = _placeOf(prev);
      final int? was = _placeOf(currentId);
      if (jumped && from != null && (left || was != from + 1)) {
        _readFrom(pl, from + 1);
      } else if (left && was != null) {
        _readFrom(pl, math.max(0, was));
      }
      if (_played[prev] case final SceneCard c) _suggest(c);
    }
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
    if (_round != null && !_turned) {
      // On into the next round: its order and numbers from here.
      _round = null;
      _lead = null;
      _leadAt = null;
      if (_pl?.shuffled ?? false) {
        _randomPos
          ..clear()
          ..addAll(_nextPos);
      }
    }
    _jumped.remove(c.id);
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

  /// The next playlist videos (Loop starts again after the last one). The
  /// next round is read while videos of this one are still to play, and
  /// joins the list when the last of them plays.
  Future<Result<List<SceneCard>>> _readPlaylist(PlaylistUpNext pl) async {
    if (_ahead case final List<SceneCard> ahead) {
      if (state.items.isNotEmpty) {
        return const Ok<List<SceneCard>>(<SceneCard>[]);
      }
      _ahead = null;
      _turned = false;
      _wrapped = true;
      return Ok<List<SceneCard>>(ahead);
    }
    Result<PlaylistChunk> r = await pl.read(pageSize);
    // A page of nothing but the leading video: on to the next one.
    if (r
        case Ok<PlaylistChunk>(
          value: PlaylistChunk(:final cards, :final places),
        )
        when _round == null && cards.length == 1 && cards.single.id == _lead) {
      _foundLead(places.single);
      r = await pl.read(pageSize);
    }
    if (r case Ok<PlaylistChunk>(value: PlaylistChunk(:final cards))
        when cards.isEmpty && !_turned && (state.playlist?.loop ?? false)) {
      pl.rewind();
      _round = (pl.shuffleSeed,);
      _nextPos = <String, int>{};
      if (pl.shuffled) pl.reorder(PlaylistUpNext.newSeed());
      _turned = true;
      r = await pl.read(pageSize);
    }
    // A new random order that starts with the video this round ends on
    // would skip it (never twice in a row): draw another one. About one
    // round in [total] costs a page read more.
    for (int draw = 0; draw < 8; draw++) {
      if (!_turned || !pl.shuffled || pl.total < 2) break;
      final String? ends = state.items.lastOrNull?.id ?? _current;
      if (r.valueOrNull?.cards.firstOrNull?.id != ends) break;
      pl.reorder(PlaylistUpNext.newSeed());
      r = await pl.read(pageSize);
    }
    if (r case Err<PlaylistChunk>(:final Failure failure)) {
      return Err<List<SceneCard>>(failure);
    }
    final PlaylistChunk chunk = (r as Ok<PlaylistChunk>).value;
    final List<SceneCard> cards = <SceneCard>[];
    for (int i = 0; i < chunk.cards.length; i++) {
      final String id = chunk.cards[i].id;
      final int place = chunk.places[i];
      if (_round != null) {
        (pl.shuffled ? _nextPos : _plPos)[id] = place;
      } else if (id == _lead) {
        _foundLead(place);
        continue;
      } else if (!pl.shuffled) {
        _plPos[id] = place;
      } else if (id != _current) {
        _randomPos[id] = place;
      }
      cards.add(chunk.cards[i]);
    }
    final PlaylistNow? now = state.playlist;
    if (now != null && now.total != pl.total) {
      state = state.copyWith(playlist: now.copyWith(total: pl.total));
    }
    if (_turned) {
      if (state.items.isNotEmpty) {
        _ahead = cards;
        return const Ok<List<SceneCard>>(<SceneCard>[]);
      }
      _turned = false;
      _wrapped = true;
    }
    return Ok<List<SceneCard>>(cards);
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
    Set<String>? out = const <String>{};
    if (_without case final Future<Set<String>?> without) out = await without;
    if (!ref.mounted || serial != _serial) return;
    if (out == null) {
      // Asked for again with the next video.
      _reading = false;
      _exhausted = true;
      _listFor = null;
      state = state.copyWith(
        loading: false,
        loadingMore: false,
        exhausted: true,
      );
      return;
    }
    _reading = false;
    // Loop, at the end of a round with videos of it still to play: nothing
    // is added until the last one of them.
    if (pl != null &&
        pl.loop &&
        state.items.isNotEmpty &&
        (r.valueOrNull?.isEmpty ?? false)) {
      state = state.copyWith(loading: false, loadingMore: false);
      return;
    }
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
        if (restart) _offered.clear();
        bool fresh = false;
        for (final SceneCard c in value) {
          if (_offered.add(c.id)) fresh = true;
        }
        if (value.isEmpty || (pl == null && !fresh)) _exhausted = true;
        // The re-ranked list takes the old one's place in one swap (D213:
        // one state change; the mark goes with the old list).
        final List<SceneCard> kept = replace
            ? const <SceneCard>[]
            : state.items;
        // A playlist may show a video again (Loop); only the playing one
        // and the ones already listed are left out.
        if (pl != null) _listed.clear();
        // A new round plays the last video again at its place in it, unless
        // that would be right away.
        final bool round = _wrapped;
        _wrapped = false;
        _listed
          ..addAll(<String>[if (!round) ?_current])
          ..addAll(pl == null ? state.history : const <String>[])
          ..addAll(kept.map((SceneCard c) => c.id));
        List<SceneCard> items = <SceneCard>[
          ...kept,
          for (final SceneCard c in value)
            if (!out.contains(c.id) &&
                !(round && c.id == value.first.id && c.id == _current) &&
                _listed.add(c.id))
              c,
        ];
        if (_without != null) {
          _dry = items.length > kept.length ? 0 : _dry + 1;
          if (_dry >= dryReads) _exhausted = true;
        }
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
        if (pl == null &&
            !_exhausted &&
            value.isNotEmpty &&
            state.items.length < lowWater) {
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
