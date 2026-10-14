/// Playlist state shared by every entry point (D104): what exists on the
/// server, which playlists a scene is in, the last list used, and the one
/// serialized write path (save, remove, create).
///
/// Nothing here writes until an action is called; reading the layout only
/// asks the server what exists (2-3 tiny requests once per session).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show EntityPage, SceneCard;
import '../data/playlist_prefs.dart';
import '../data/playlist_source.dart';

/// The server's playlists (Watch later first). A failed read is an [Err]
/// (the Saved screen shows it); everything else treats it as "none".
final FutureProvider<Result<PlaylistLayout>> playlistLayoutProvider =
    FutureProvider<Result<PlaylistLayout>>((Ref ref) async {
      final PlaylistSource? source = ref.watch(playlistSourceProvider);
      if (source == null) return const Ok<PlaylistLayout>(PlaylistLayout.none);
      return source.layout();
    });

/// The cover of playlist [listId]: the picture of its most recently added
/// video still in it (owner, 2026-10-02), null for an empty playlist. A
/// video added gets the highest number ([PlaylistSource.nextIndex]), so it
/// is the last one in playlist order: page 1 of one video gives the count,
/// and with more than one video the last page of one video is the cover
/// (two tiny reads; one for a playlist of one). Every write through
/// [PlaylistActions] refreshes the covers of the playlists it touched, so
/// a removed video never stays the cover (owner bug 2026-10-02).
///
/// Caveat: a video moved to the bottom (D104 reorder) takes the highest
/// number too, so it becomes the cover; the server keeps no date of when
/// a video was added to a group.
final playlistCoverProvider = FutureProvider.autoDispose
    .family<String?, String>((Ref ref, String listId) async {
      final PlaylistSource? s = ref.watch(playlistSourceProvider);
      if (s == null || listId.isEmpty) return null;
      final Result<EntityPage<SceneCard>> first = await s.scenesOf(
        listId,
        page: 1,
        perPage: 1,
      );
      final EntityPage<SceneCard>? head = first.valueOrNull;
      if (head == null) return null;
      SceneCard? cover = head.items.firstOrNull;
      if (head.count > 1) {
        final Result<EntityPage<SceneCard>> last = await s.scenesOf(
          listId,
          page: head.count,
          perPage: 1,
        );
        // The list changed between the two reads: the first one stands.
        cover = last.valueOrNull?.items.firstOrNull ?? cover;
      }
      return cover?.paths.screenshot;
    });

/// The layout, or none while loading / failed.
final Provider<PlaylistLayout> playlistsNowProvider = Provider<PlaylistLayout>(
  (Ref ref) =>
      ref.watch(playlistLayoutProvider).value?.valueOrNull ??
      PlaylistLayout.none,
);

/// Ids of the root and every playlist (what scene chips leave out).
final Provider<Set<String>> playlistGroupIdsProvider = Provider<Set<String>>(
  (Ref ref) => ref.watch(playlistsNowProvider.select((l) => l.groupIds)),
);

/// The playlists a scene is known to be in (scene id → playlist ids), set
/// by fresh reads and by this app's own saves and removals; a card that was
/// loaded earlier falls back to its own group links.
class PlaylistMembership extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() {
    ref.watch(playlistSourceProvider); // A server switch starts empty.
    return const <String, Set<String>>{};
  }

  void set(String sceneId, Set<String> lists) =>
      state = <String, Set<String>>{...state, sceneId: lists};

  void add(String sceneId, String listId, Set<String> fallback) =>
      set(sceneId, <String>{...(state[sceneId] ?? fallback), listId});

  void remove(String sceneId, String listId, Set<String> fallback) =>
      set(sceneId, <String>{...(state[sceneId] ?? fallback)}..remove(listId));

  void removePlaylist(String listId) => state = <String, Set<String>>{
    for (final MapEntry<String, Set<String>> entry in state.entries)
      entry.key: <String>{...entry.value}..remove(listId),
  };
}

final NotifierProvider<PlaylistMembership, Map<String, Set<String>>>
playlistMembershipProvider =
    NotifierProvider<PlaylistMembership, Map<String, Set<String>>>(
      PlaylistMembership.new,
    );

/// Playlist ids of a scene from its card's group links: the links that
/// are playlists (the root is not one).
Set<String> playlistLinksOf(Iterable<String> groupIds, PlaylistLayout l) => {
  for (final String g in groupIds)
    if (l.byId(g) != null) g,
};

/// The playlists a scene is in now: this app's own knowledge, else the
/// playlist links among the card's group ids ([cardGroups], comma
/// separated so the key compares by value).
final sceneListsProvider = Provider.autoDispose
    .family<Set<String>, ({String sceneId, String cardGroups})>((
      Ref ref,
      ({String sceneId, String cardGroups}) key,
    ) {
      final PlaylistLayout l = ref.watch(playlistsNowProvider);
      final Set<String> known =
          ref.watch(
            playlistMembershipProvider.select(
              (Map<String, Set<String>> m) => m[key.sceneId],
            ),
          ) ??
          playlistLinksOf(
            key.cardGroups.isEmpty
                ? const <String>[]
                : key.cardGroups.split(','),
            l,
          );
      return known;
    });

/// Whether the scene is in a playlist: the Save button's "check" state.
bool sceneIsSaved(
  WidgetRef ref,
  String sceneId, {
  Iterable<String> cardGroups = const <String>[],
}) => ref
    .watch(
      sceneListsProvider((sceneId: sceneId, cardGroups: cardGroups.join(','))),
    )
    .isNotEmpty;

/// A save's outcome: the playlist, and whether the video was already in it
/// (then nothing was written and it kept its place).
class SaveResult {
  const SaveResult(this.list, {this.already = false});

  final PlaylistInfo list;
  final bool already;
}

/// Writes of the playlist features, one after another (two quick saves
/// never create Watch later twice).
class PlaylistActions {
  PlaylistActions(this._ref);

  final Ref _ref;
  Future<void> _chain = Future<void>.value();

  PlaylistSource? get _source => _ref.read(playlistSourceProvider);

  Future<T> _serial<T>(Future<T> Function() job) {
    final Completer<T> c = Completer<T>();
    _chain = _chain.then((_) async {
      try {
        c.complete(await job());
      } catch (e, st) {
        c.completeError(e, st);
      }
    });
    return c.future;
  }

  /// The playlists as the server has them now (read again).
  Future<PlaylistLayout> freshLayout() async {
    final PlaylistSource? s = _source;
    if (s == null) return PlaylistLayout.none;
    final Result<PlaylistLayout> r = await s.layout(refresh: true);
    _ref.invalidate(playlistLayoutProvider);
    return r.valueOrNull ?? PlaylistLayout.none;
  }

  /// Where a tap on Save goes: the last list used when it still exists,
  /// else Watch later (the virtual one before the first save). Waits for
  /// the playlists to be read, so the remembered list can be resolved.
  Future<PlaylistInfo> tapTarget() async {
    final PlaylistSource? s = _source;
    final PlaylistLayout l =
        (await _ref.read(playlistLayoutProvider.future)).valueOrNull ??
        PlaylistLayout.none;
    if (s != null) {
      final String? last = await _ref
          .read(playlistPrefsProvider)
          .lastList(s.serverId);
      final PlaylistInfo? p = last == null ? null : l.byId(last);
      if (p != null) return p;
    }
    return l.watchLater ?? const PlaylistInfo.virtualWatchLater();
  }

  /// The playlists [sceneId] is in, read from the server now (a checkbox
  /// list must show the truth, not a card's old links).
  Future<Result<Set<String>>> listsOf(String sceneId) async {
    final PlaylistSource? s = _source;
    if (s == null) return const Ok<Set<String>>(<String>{});
    final Result<Map<String, Map<String, int?>>> r = await s.sceneLinks(
      <String>[sceneId],
    );
    return r.map((Map<String, Map<String, int?>> m) {
      final PlaylistLayout l = _ref.read(playlistsNowProvider);
      final Set<String> lists = playlistLinksOf(
        (m[sceneId] ?? const <String, int?>{}).keys,
        l,
      );
      _ref.read(playlistMembershipProvider.notifier).set(sceneId, lists);
      return lists;
    });
  }

  /// Puts [sceneId] at the end of [target] (creating Watch later, the
  /// root and the tag first when this is the first save of all). Returns
  /// the playlist it went to. Remembers it as the last list used.
  Future<Result<SaveResult>> saveTo(String sceneId, PlaylistInfo target) =>
      _serial<Result<SaveResult>>(() async {
        final PlaylistSource? s = _source;
        if (s == null) return const Err<SaveResult>(CancelledFailure());
        PlaylistInfo list = target;
        if (list.isVirtual) {
          final Result<PlaylistLayout> e = await s.ensure(watchLater: true);
          switch (e) {
            case Ok<PlaylistLayout>(:final PlaylistLayout value):
              final PlaylistInfo? w = value.watchLater;
              if (w == null) {
                return const Err<SaveResult>(
                  UnknownFailure('Watch later could not be created'),
                );
              }
              list = w;
            case Err<PlaylistLayout>(:final Failure failure):
              return Err<SaveResult>(failure);
          }
        }
        return _put(s, sceneId, list);
      });

  /// A new playlist [name] holding [sceneId] (null: an empty one).
  Future<Result<PlaylistInfo>> createPlaylist(String name, {String? sceneId}) =>
      _serial<Result<PlaylistInfo>>(() async {
        final PlaylistSource? s = _source;
        if (s == null) return const Err<PlaylistInfo>(CancelledFailure());
        final Result<PlaylistInfo> c = await s.createPlaylist(name);
        _ref.invalidate(playlistLayoutProvider);
        if (sceneId == null || c is! Ok<PlaylistInfo>) return c;
        final Result<SaveResult> r = await _put(s, sceneId, c.value);
        return r.map((SaveResult v) => v.list);
      });

  /// D147: delete through the same queue as saves. Neither a failed write
  /// nor a response from a different session changes the visible layout.
  Future<Result<void>> deletePlaylist(
    PlaylistInfo info, {
    required PlaylistSource expectedSource,
  }) => _serial<Result<void>>(() async {
    if (!_ref.mounted) return const Err<void>(CancelledFailure());
    final PlaylistSource? source = _source;
    if (info.isVirtual ||
        info.isWatchLater ||
        !identical(source, expectedSource)) {
      return const Err<void>(CancelledFailure());
    }
    if (source is! PlaylistDeletionSource) {
      return const Err<void>(CapabilityMissingFailure());
    }
    final Result<void> result;
    try {
      result = await (source as PlaylistDeletionSource).deletePlaylist(info);
    } catch (e) {
      return Err<void>(UnknownFailure('Playlist deletion failed', e));
    }
    if (!_ref.mounted || !identical(_source, source)) {
      return const Err<void>(CancelledFailure());
    }
    if (result.isOk) {
      _ref.read(playlistMembershipProvider.notifier).removePlaylist(info.id);
      _ref.invalidate(playlistLayoutProvider);
      await _ref
          .read(playlistPrefsProvider)
          .forgetList(source!.serverId, info.id);
    }
    return result;
  });

  /// "Restore playlists" (the owner deleted the Playlists group in the web
  /// UI): makes a new root and links the tagged playlists back into it.
  Future<Result<void>> restore() => _serial<Result<void>>(() async {
    final PlaylistSource? s = _source;
    if (s == null) return const Err<void>(CancelledFailure());
    final Result<PlaylistLayout> r = await s.ensure(watchLater: false);
    _ref.invalidate(playlistLayoutProvider);
    return r.map((_) {});
  });

  Future<Result<SaveResult>> _put(
    PlaylistSource s,
    String sceneId,
    PlaylistInfo list,
  ) async {
    final Result<int> next = await s.nextIndex(list.id);
    if (next case Err<int>(:final Failure failure)) {
      return Err<SaveResult>(failure);
    }
    // Add-only: a video the server already has in this list keeps its
    // place (never renumbered), whatever the app believed.
    final Result<List<String>> w = await s.apply(<MembershipChange>[
      MembershipChange(sceneId, add: <String, int>{list.id: next.valueOrNull!}),
    ]);
    if (w case Err<List<String>>(:final Failure failure)) {
      return Err<SaveResult>(failure);
    }
    final bool already = !(w.valueOrNull ?? const <String>[]).contains(sceneId);
    unawaited(
      _ref.read(playlistPrefsProvider).setLastList(s.serverId, list.id),
    );
    _ref
        .read(playlistMembershipProvider.notifier)
        .add(sceneId, list.id, const <String>{});
    if (!already) await _repairTag(s, list);
    _ref.invalidate(playlistLayoutProvider);
    if (!already) _ref.invalidate(playlistCoverProvider(list.id));
    return Ok<SaveResult>(SaveResult(list, already: already));
  }

  /// The Playlist tag is a helper the owner may delete or take off in the
  /// web UI: when the layout we hold says it is missing, read it again and
  /// put it back on this playlist (best effort, after the save).
  Future<void> _repairTag(PlaylistSource s, PlaylistInfo list) async {
    final PlaylistLayout held = _ref.read(playlistsNowProvider);
    final String? heldTag = held.tagId;
    if (heldTag != null &&
        (held.byId(list.id)?.tagIds.contains(heldTag) ?? true)) {
      return;
    }
    Result<PlaylistLayout> r = await s.layout(refresh: true);
    if (r.valueOrNull?.tagId == null) {
      r = await s.ensure(watchLater: false);
    }
    final PlaylistLayout? l = r.valueOrNull;
    final PlaylistInfo? cur = l?.byId(list.id);
    final String? tag = l?.tagId;
    if (l == null || cur == null || tag == null || cur.tagIds.contains(tag)) {
      return;
    }
    await s.restoreTag(cur, tag);
  }

  /// Takes [sceneId] out of playlist [listId] (numbers of the other
  /// videos are not changed: gaps are harmless).
  Future<Result<void>> removeFrom(String sceneId, String listId) =>
      changeMany(<MembershipChange>[
        MembershipChange(sceneId, drop: <String>{listId}),
      ]).then((Result<void> r) {
        if (r.isOk) {
          _ref
              .read(playlistMembershipProvider.notifier)
              .remove(sceneId, listId, const <String>{});
        }
        return r;
      });

  /// Any set of membership changes in one write (one `scenesUpdate`).
  Future<Result<void>> changeMany(List<MembershipChange> changes) =>
      _serial<Result<void>>(() async {
        final PlaylistSource? s = _source;
        if (s == null) return const Err<void>(CancelledFailure());
        final Result<List<String>> r = await s.apply(changes);
        if (r.isOk) {
          _ref.invalidate(playlistLayoutProvider);
          _refreshCovers(changes);
        }
        return r.map((_) {});
      });

  /// The covers of the playlists [changes] touched are read again (a
  /// removed video must not stay the cover; an added or moved one may
  /// become it). The old picture stays up while the new one is read.
  void _refreshCovers(List<MembershipChange> changes) {
    final Set<String> lists = <String>{
      for (final MembershipChange c in changes) ...<String>[
        ...c.add.keys,
        ...c.put.keys,
        ...c.drop,
      ],
    };
    for (final String id in lists) {
      _ref.invalidate(playlistCoverProvider(id));
    }
  }
}

final Provider<PlaylistActions> playlistActionsProvider =
    Provider<PlaylistActions>(PlaylistActions.new);
