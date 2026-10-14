import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import 'playlist_prefs.dart';

export '../../../data/repos/entities/playlist_repository.dart'
    show
        MembershipChange,
        PlaylistInfo,
        PlaylistLayout,
        PlaylistNames,
        WatchedScene;

/// Everything the playlist features ask of the server (D104). The real
/// one is [SessionPlaylistSource] (reads through `session.run`, writes
/// through `session.mutate`); tests pass fakes.
abstract class PlaylistSource {
  /// Server id, for per-server device settings (the last list used).
  String get serverId;

  /// The convention as the server has it (memoized; [refresh] reads it
  /// again). Nothing exists before the first save: an empty layout.
  Future<Result<PlaylistLayout>> layout({bool refresh = false});

  /// Creates what is missing (Playlist tag, Playlists root, and with
  /// [watchLater] Watch later) and puts the tag back where it is missing.
  /// Returns the layout. Only ever called by a save.
  Future<Result<PlaylistLayout>> ensure({required bool watchLater});

  /// A new playlist [name] (and the tag and root when missing).
  Future<Result<PlaylistInfo>> createPlaylist(String name);

  /// The number a video added now gets in playlist [listId].
  Future<Result<int>> nextIndex(String listId);

  /// Current group links of scenes (scene id → group id → number).
  Future<Result<Map<String, Map<String, int?>>>> sceneLinks(
    List<String> sceneIds,
  );

  /// Applies the changes in ONE `scenesUpdate`; the ids written.
  Future<Result<List<String>>> apply(List<MembershipChange> changes);

  /// The played videos of playlist [listId].
  Future<Result<List<WatchedScene>>> watchedIn(String listId);

  /// Puts the Playlist tag back on [info] (best effort).
  Future<void> restoreTag(PlaylistInfo info, String tagId);

  /// One page of playlist [listId]'s videos in playlist order; with
  /// [shuffleSeed] in that seed's random order (Shuffle plays).
  Future<Result<EntityPage<SceneCard>>> scenesOf(
    String listId, {
    required int page,
    required int perPage,
    int? shuffleSeed,
  });
}

/// Preferences opener (tests pass a fake).
typedef PlaylistPrefsFactory = Future<SharedPreferences> Function();

/// Optional deletion boundary, separate so existing read/save sources keep
/// their contract. A delete must validate ownership against fresh server data.
abstract interface class PlaylistDeletionSource {
  Future<Result<void>> deletePlaylist(PlaylistInfo info);
}

class SessionPlaylistSource implements PlaylistSource, PlaylistDeletionSource {
  SessionPlaylistSource(this.session, {PlaylistPrefsFactory? prefs}) {
    // The ids found once are kept per server (a rename never loses them).
    session.entities.playlists.idStore = PrefsPlaylistIds(
      prefs ?? SharedPreferences.getInstance,
      session.server.id,
    );
  }

  final ServerSession session;

  PlaylistRepository get _repo => session.entities.playlists;

  @override
  String get serverId => session.server.id;

  @override
  Future<Result<PlaylistLayout>> layout({bool refresh = false}) =>
      session.run(() => _repo.layout(refresh: refresh));

  @override
  Future<Result<PlaylistLayout>> ensure({required bool watchLater}) =>
      _written(session.mutate(() => _repo.ensure(watchLater: watchLater)));

  @override
  Future<Result<PlaylistInfo>> createPlaylist(String name) =>
      _written(session.mutate(() => _repo.createPlaylist(name)));

  @override
  Future<Result<void>> deletePlaylist(PlaylistInfo info) =>
      _written(session.mutate(() => _repo.deletePlaylist(info)));

  @override
  Future<Result<int>> nextIndex(String listId) =>
      session.run(() => _repo.nextIndex(listId));

  @override
  Future<Result<Map<String, Map<String, int?>>>> sceneLinks(
    List<String> sceneIds,
  ) => session.run(() => _repo.sceneLinks(sceneIds));

  @override
  Future<Result<List<String>>> apply(List<MembershipChange> changes) =>
      _written(session.mutate(() => _repo.apply(changes)));

  @override
  Future<Result<List<WatchedScene>>> watchedIn(String listId) =>
      session.run(() => _repo.watchedIn(listId));

  @override
  Future<void> restoreTag(PlaylistInfo info, String tagId) async {
    await session.mutate(() async {
      await _repo.restoreTag(info, tagId);
      return const Ok<bool>(true);
    });
  }

  @override
  Future<Result<EntityPage<SceneCard>>> scenesOf(
    String listId, {
    required int page,
    required int perPage,
    int? shuffleSeed,
  }) => session.run(
    () => session.entities.scenes.list(
      page: page,
      perPage: perPage,
      sort: shuffleSeed == null ? 'group_scene_number' : 'random_$shuffleSeed',
      direction: 'ASC',
      filter: PlaylistRepository.sceneFilterOf(listId),
    ),
  );

  /// A successful write changes totals (counts), so the memoized ones go.
  Future<Result<T>> _written<T>(Future<Result<T>> write) async {
    final Result<T> r = await write;
    if (r.isOk) session.entities.invalidateCounts();
    return r;
  }
}

/// The active session's playlist source; null while no server is open.
final Provider<PlaylistSource?> playlistSourceProvider =
    Provider<PlaylistSource?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      return session == null ? null : SessionPlaylistSource(session);
    });
