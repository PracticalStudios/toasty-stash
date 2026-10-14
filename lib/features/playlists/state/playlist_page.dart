/// One playlist's page (D104 7 A): its videos in playlist order, paged
/// 40 at a time (only this playlist's rows are read), with reorder and
/// remove. Every write is one `scenesUpdate` through [PlaylistActions];
/// a failed write puts the list back as it was.
///
/// Memory: the loaded pages (cards, about 2 KB each; a 1000-video
/// playlist is about 2 MB). A reorder touches the rows between the old and
/// the new place; Move to bottom (and a list with unnumbered rows) reads
/// the rest of the playlist first.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityPage, SceneCard, SceneGroupLink;
import '../data/playlist_source.dart';
import '../domain/playlist_order.dart';
import 'playlist_state.dart';

class PlaylistPageState {
  const PlaylistPageState({
    this.items = const <SceneCard>[],
    this.total = 0,
    this.loading = true,
    this.loadingMore = false,
    this.failure,
    this.busy = false,
    this.fromLoad = false,
  });

  final List<SceneCard> items;
  final int total;
  final bool loading;
  final bool loadingMore;

  /// The first page failed (a later page failing keeps the list).
  final Failure? failure;

  /// A write is running (drags wait).
  final bool busy;

  /// The newest `items` came from a page read or a refresh (never animated),
  /// not from a user add, remove, move, undo or bulk remove. Not kept by
  /// [copyWith]: any later change starts as a user change.
  final bool fromLoad;

  bool get hasMore => items.length < total;

  PlaylistPageState copyWith({
    List<SceneCard>? items,
    int? total,
    bool? loading,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    bool? busy,
    bool fromLoad = false,
  }) => PlaylistPageState(
    items: items ?? this.items,
    total: total ?? this.total,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: clearFailure ? null : (failure ?? this.failure),
    busy: busy ?? this.busy,
    // Deliberately not kept: the flag is the cause of the newest change only.
    // Two changes landing in the same frame are drawn as the later cause,
    // both ways: a loadMore after a user remove adds its rows instantly, but
    // the row the user removed still closes (the tracker keeps a closing
    // row on a non-animated update), and a loadMore followed by a user
    // remove animates the loaded rows too. Accepted (rare). The one case
    // that matters is handled by the screen: rows a load added during a
    // drag come in without motion at the drop even though the drop's move
    // is a user change.
    fromLoad: fromLoad,
  );
}

/// A video taken out, with what an Undo needs to put it back.
class RemovedVideo {
  const RemovedVideo({
    required this.card,
    required this.position,
    required this.number,
  });

  final SceneCard card;
  final int position;
  final int? number;
}

class PlaylistPageController extends Notifier<PlaylistPageState> {
  PlaylistPageController(this.listId);

  final String listId;

  /// Videos read per page.
  static const int pageSize = 40;

  int _serial = 0;

  /// Rows taken out by the last [removeMany] that were loaded, with their
  /// places, so its Undo puts them back in memory.
  /// One slot: a second Remove watched before the first Undo replaces it
  /// (its toast replaces the first one, so that Undo is gone too).
  List<RemovedVideo> _bulkRemoved = const <RemovedVideo>[];

  /// A move (or a read it needs first) is in flight: a second drag or menu
  /// move waits, so two plans never start from the same stale numbers.
  bool _moving = false;

  @override
  PlaylistPageState build() {
    ref.watch(playlistSourceProvider);
    unawaited(Future<void>.microtask(load));
    return const PlaylistPageState();
  }

  PlaylistSource? get _source => ref.read(playlistSourceProvider);

  /// Number of [card] in this playlist (null: none).
  int? numberOf(SceneCard card) {
    for (final SceneGroupLink g in card.groups) {
      if (g.group.id == listId) return g.sceneIndex;
    }
    return null;
  }

  /// Reads the first page again (pull to refresh). The new list is drawn at
  /// once. Undo and bulk remove do not call this: they change the list in
  /// memory (see [restore]).
  Future<void> load() async {
    final PlaylistSource? s = _source;
    if (s == null) return;
    final int serial = ++_serial;
    state = state.copyWith(loading: state.items.isEmpty, clearFailure: true);
    final Result<EntityPage<SceneCard>> r = await s.scenesOf(
      listId,
      page: 1,
      perPage: pageSize,
    );
    if (!ref.mounted || serial != _serial) return;
    switch (r) {
      case Ok<EntityPage<SceneCard>>(:final EntityPage<SceneCard> value):
        state = PlaylistPageState(
          items: value.items,
          total: value.count,
          loading: false,
          fromLoad: true,
        );
      case Err<EntityPage<SceneCard>>(:final Failure failure):
        state = state.copyWith(loading: false, failure: failure);
    }
  }

  /// Reads the next page (the list neared its end).
  Future<void> loadMore() async {
    final PlaylistSource? s = _source;
    if (s == null || state.loading || state.loadingMore || !state.hasMore) {
      return;
    }
    final int serial = _serial;
    // The page that holds the first row not loaded yet. Removes and undos
    // change the list in memory, so the loaded rows are not always whole
    // pages; rows read twice are dropped below.
    final int nextPage = state.items.length ~/ pageSize + 1;
    state = state.copyWith(loadingMore: true);
    final Result<EntityPage<SceneCard>> r = await s.scenesOf(
      listId,
      page: nextPage,
      perPage: pageSize,
    );
    if (!ref.mounted || serial != _serial) return;
    switch (r) {
      case Ok<EntityPage<SceneCard>>(:final EntityPage<SceneCard> value):
        final Set<String> have = <String>{
          for (final SceneCard c in state.items) c.id,
        };
        final List<SceneCard> items = <SceneCard>[
          ...state.items,
          for (final SceneCard c in value.items)
            if (have.add(c.id)) c,
        ];
        state = state.copyWith(
          items: items,
          // A page that adds no new row (empty, or only rows already held)
          // ends the list even if the total disagrees; otherwise the row
          // builder would ask for the same page again and again.
          total: items.length == state.items.length
              ? items.length
              : value.count,
          loadingMore: false,
          fromLoad: true,
        );
      case Err<EntityPage<SceneCard>>():
        state = state.copyWith(loadingMore: false);
    }
  }

  /// Reads every remaining page (before a move that needs the whole list).
  Future<bool> loadAll() async {
    while (ref.mounted && state.hasMore) {
      final int before = state.items.length;
      await loadMore();
      if (!ref.mounted || state.items.length == before) break;
    }
    return ref.mounted && !state.hasMore;
  }

  /// Moves the video at [from] to [to]. Null on success, else the failure
  /// (the list is back as it was).
  Future<Failure?> move(int from, int to) async {
    if (_moving || state.busy || from == to) return null;
    _moving = true;
    try {
      return await _move(from, to);
    } finally {
      _moving = false;
    }
  }

  Future<Failure?> _move(int from, int to) async {
    List<SceneCard> items = state.items;
    List<int?> numbers = <int?>[for (final SceneCard c in items) numberOf(c)];
    List<NumberAt>? plan = planMove(numbers, from, to);
    if (plan == null) {
      // Unnumbered or repeated numbers in the way: number the whole list.
      if (state.hasMore && !await loadAll()) {
        return const UnknownFailure('The playlist could not be read');
      }
      items = state.items;
      numbers = <int?>[for (final SceneCard c in items) numberOf(c)];
      plan = renumberAll(numbers, from, to);
    }
    final List<SceneCard> moved = List<SceneCard>.of(items);
    moved.insert(to, moved.removeAt(from));
    final List<SceneCard> next = <SceneCard>[...moved];
    final List<MembershipChange> changes = <MembershipChange>[];
    for (final NumberAt n in plan) {
      final SceneCard c = moved[n.place];
      changes.add(MembershipChange(c.id, put: <String, int>{listId: n.number}));
      next[n.place] = _withNumber(c, n.number);
    }
    final PlaylistPageState before = state;
    state = state.copyWith(items: next, busy: true);
    final Result<void> r = await ref
        .read(playlistActionsProvider)
        .changeMany(changes);
    if (!ref.mounted) return null;
    if (r case Err<void>(:final Failure failure)) {
      state = before.copyWith(busy: false);
      return failure;
    }
    state = state.copyWith(busy: false);
    return null;
  }

  Future<Failure?> moveToTop(int i) => move(i, 0);

  Future<Failure?> moveToBottom(int i) async {
    if (_moving || state.busy) return null;
    _moving = true;
    try {
      if (state.hasMore && !await loadAll()) {
        return const UnknownFailure('The playlist could not be read');
      }
      return await _move(i, state.items.length - 1);
    } finally {
      _moving = false;
    }
  }

  SceneCard _withNumber(SceneCard c, int number) => c.copyWith(
    groups: <SceneGroupLink>[
      for (final SceneGroupLink g in c.groups)
        if (g.group.id == listId) g.copyWith(sceneIndex: number) else g,
    ],
  );

  /// Takes the video at [i] out of the playlist. Returns what an Undo
  /// needs, or the failure.
  Future<Result<RemovedVideo>> remove(int i) async {
    if (state.busy || i < 0 || i >= state.items.length) {
      return const Err<RemovedVideo>(CancelledFailure());
    }
    final SceneCard card = state.items[i];
    final RemovedVideo undo = RemovedVideo(
      card: card,
      position: i,
      number: numberOf(card),
    );
    state = state.copyWith(busy: true);
    final Result<void> r = await ref
        .read(playlistActionsProvider)
        .removeFrom(card.id, listId);
    if (!ref.mounted) return Ok<RemovedVideo>(undo);
    if (r case Err<void>(:final Failure failure)) {
      state = state.copyWith(busy: false);
      return Err<RemovedVideo>(failure);
    }
    state = state.copyWith(
      items: <SceneCard>[
        for (final SceneCard c in state.items)
          if (c.id != card.id) c,
      ],
      total: state.total - 1,
      busy: false,
    );
    return Ok<RemovedVideo>(undo);
  }

  /// Puts a removed video back at its old number (an Undo). Null on
  /// success, else the failure.
  Future<Failure?> restore(RemovedVideo v) async {
    final PlaylistSource? s = _source;
    if (s == null) return const CancelledFailure();
    int? number = v.number;
    if (number == null) {
      final Result<int> next = await s.nextIndex(listId);
      if (next case Err<int>(:final Failure failure)) return failure;
      number = next.valueOrNull;
    }
    final Result<void> r = await ref.read(playlistActionsProvider).changeMany(
      <MembershipChange>[
        MembershipChange(v.card.id, put: <String, int>{listId: number!}),
      ],
    );
    if (r case Err<void>(:final Failure failure)) return failure;
    if (!ref.mounted) return null;
    ref
        .read(playlistMembershipProvider.notifier)
        .add(v.card.id, listId, const <String>{});
    // Undo, remove watched and its undo change the list in memory: the write
    // is what was awaited. Reading the loaded pages again would send one
    // request for every row loaded (800 rows after 20 pages: seconds on a
    // slow link, and a timeout would turn a good undo into "change failed").
    // Rows not loaded yet are read by the next page as before.
    // A video that had no number now sits at the end of the server's list
    // (its new number is the next free one). Append it in memory only when
    // every row is loaded, else the end is not here yet: the page that
    // reaches it brings it (a position past the loaded rows is skipped).
    final int position = v.number != null
        ? v.position
        : _freshPosition(state);
    state = _spliceBack(state, <RemovedVideo>[
      RemovedVideo(card: v.card, position: position, number: number),
    ]);
    return null;
  }

  /// Where a row that just got a new number sits: after the last numbered
  /// row, before any row still without a number. When every loaded row is
  /// numbered and more pages exist, that place is not loaded: one past the
  /// loaded rows (skipped; the page that reaches it brings the row).
  int _freshPosition(PlaylistPageState st) {
    int last = -1;
    for (int i = 0; i < st.items.length; i++) {
      if (numberOf(st.items[i]) != null) last = i;
    }
    final int p = last + 1;
    if (p < st.items.length) return p;
    return st.hasMore ? st.items.length + 1 : st.items.length;
  }

  /// [st] with the [cards] put back at their saved places (ascending), as
  /// the user's change (animated). The saved places are right only if
  /// nothing else changed the list since the removal (a move, a refresh or
  /// another remove in between can leave a card a few places off until the
  /// next read). A card already there is skipped (a read counted it); one
  /// whose place is past the loaded rows is left to the next page. [total]
  /// grows by every row that came back, loaded or not, plus [unloaded] rows
  /// that were never in memory.
  PlaylistPageState _spliceBack(
    PlaylistPageState st,
    List<RemovedVideo> cards, {
    int unloaded = 0,
  }) {
    final List<SceneCard> items = List<SceneCard>.of(st.items);
    final Set<String> have = <String>{for (final SceneCard c in items) c.id};
    int back = unloaded;
    for (final RemovedVideo v in cards) {
      if (have.contains(v.card.id)) continue;
      back++;
      if (v.position > items.length) continue;
      final int? n = v.number;
      items.insert(v.position, n == null ? v.card : _withNumber(v.card, n));
      have.add(v.card.id);
    }
    return st.copyWith(items: items, total: st.total + back);
  }

  /// Watch later videos that were played and have no resume point (the
  /// rows "Remove watched videos" would take out), with their numbers.
  Future<Result<List<WatchedScene>>> watched() async {
    final PlaylistSource? s = _source;
    if (s == null) return const Err<List<WatchedScene>>(CancelledFailure());
    final Result<List<WatchedScene>> r = await s.watchedIn(listId);
    return r.map(
      (List<WatchedScene> all) => <WatchedScene>[
        for (final WatchedScene w in all)
          if (w.playCount > 0 && w.resumeSeconds <= 0) w,
      ],
    );
  }

  /// Takes [scenes] out in one write. Null on success, else the failure.
  Future<Failure?> removeMany(List<WatchedScene> scenes) async {
    final Result<void> r = await ref.read(playlistActionsProvider).changeMany(
      <MembershipChange>[
        for (final WatchedScene w in scenes)
          MembershipChange(w.sceneId, drop: <String>{listId}),
      ],
    );
    if (r case Err<void>(:final Failure failure)) return failure;
    if (!ref.mounted) return null;
    final PlaylistMembership m = ref.read(playlistMembershipProvider.notifier);
    for (final WatchedScene w in scenes) {
      m.remove(w.sceneId, listId, <String>{listId});
    }
    // In memory, like [restore]: no full reload. The loaded rows that go are
    // kept with their places for the Undo.
    final Set<String> gone = <String>{
      for (final WatchedScene w in scenes) w.sceneId,
    };
    final List<RemovedVideo> kept = <RemovedVideo>[];
    for (int i = 0; i < state.items.length; i++) {
      final SceneCard c = state.items[i];
      if (gone.contains(c.id)) {
        kept.add(RemovedVideo(card: c, position: i, number: numberOf(c)));
      }
    }
    _bulkRemoved = kept;
    state = state.copyWith(
      items: <SceneCard>[
        for (final SceneCard c in state.items)
          if (!gone.contains(c.id)) c,
      ],
      total: math.max(0, state.total - gone.length),
    );
    return null;
  }

  /// Puts [scenes] back at their old numbers in one write (Undo).
  Future<Failure?> restoreMany(List<WatchedScene> scenes) async {
    final PlaylistSource? s = _source;
    if (s == null) return const CancelledFailure();
    final Result<int> next = await s.nextIndex(listId);
    if (next case Err<int>(:final Failure failure)) return failure;
    int fresh = next.valueOrNull!;
    // The number each scene gets on the server (a numberless one takes the
    // next free numbers, in this order).
    final List<int> numbers = <int>[
      for (final WatchedScene w in scenes) w.sceneIndex ?? fresh++,
    ];
    final Result<void> r = await ref.read(playlistActionsProvider).changeMany(
      <MembershipChange>[
        for (int k = 0; k < scenes.length; k++)
          MembershipChange(
            scenes[k].sceneId,
            put: <String, int>{listId: numbers[k]},
          ),
      ],
    );
    if (r case Err<void>(:final Failure failure)) return failure;
    if (!ref.mounted) return null;
    final PlaylistMembership m = ref.read(playlistMembershipProvider.notifier);
    for (final WatchedScene w in scenes) {
      m.add(w.sceneId, listId, const <String>{});
    }
    // In memory: the saved cards go back at their saved places (ascending, so
    // each index is true when inserted); rows that were never loaded come
    // with the next page.
    final Map<String, RemovedVideo> saved = <String, RemovedVideo>{
      for (final RemovedVideo v in _bulkRemoved) v.card.id: v,
    };
    final List<RemovedVideo> back = <RemovedVideo>[];
    final List<RemovedVideo> atEnd = <RemovedVideo>[];
    int unloaded = 0;
    for (int k = 0; k < scenes.length; k++) {
      final WatchedScene w = scenes[k];
      final RemovedVideo? v = saved[w.sceneId];
      if (v == null) {
        unloaded++;
      } else if (w.sceneIndex == null) {
        // The server put it at the end under a new number: same here, and
        // the card carries that number.
        atEnd.add(
          RemovedVideo(card: v.card, position: v.position, number: numbers[k]),
        );
      } else {
        back.add(v);
      }
    }
    back.sort((RemovedVideo a, RemovedVideo b) => a.position - b.position);
    _bulkRemoved = const <RemovedVideo>[];
    PlaylistPageState st = _spliceBack(state, back, unloaded: unloaded);
    // Rows that got a new number go where the server puts them: after the
    // last numbered row and before the rows still without a number (it reads
    // numbered rows first). One at a time, so each sees the ones before it.
    for (final RemovedVideo v in atEnd) {
      st = _spliceBack(st, <RemovedVideo>[
        RemovedVideo(
          card: v.card,
          position: _freshPosition(st),
          number: v.number,
        ),
      ]);
    }
    state = st;
    return null;
  }
}

/// The page of playlist [listId].
final playlistPageProvider = NotifierProvider.autoDispose
    .family<PlaylistPageController, PlaylistPageState, String>(
      PlaylistPageController.new,
    );
