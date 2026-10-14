import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/saved_filter.dart';
import '../domain/reels_state.dart';

/// Everything the Reels screen reads from the server (REELS-PORT-SPEC §1,
/// §3, §5.1, §11). The real one is [SessionReelsSource]; tests pass fakes.
abstract interface class ReelsSource {
  /// One `findScenes` page for [request] (scene cards, list order).
  Future<Result<List<SceneCard>>> findScenes(ReelsPageRequest request);

  /// Every saved filter of the server; the controller keeps the SCENES
  /// ones (fork commit f5996398).
  Future<Result<List<SavedFilter>>> savedFilters();

  /// Full scene (streams, markers, performers, tags), or `Ok(null)` when
  /// no scene has [id].
  Future<Result<SceneDetail?>> sceneDetail(String id);
}

/// [ReelsSource] over the active [ServerSession]. Reads go through
/// `session.runCached`, so the last answer is shown while offline (O10).
class SessionReelsSource implements ReelsSource {
  SessionReelsSource(this.session);

  final ServerSession session;

  @override
  Future<Result<List<SceneCard>>> findScenes(ReelsPageRequest r) async {
    final Map<String, dynamic>? filter = r.sceneFilterInput;
    final Result<EntityPage<SceneCard>> page = await session.runCached(
      'reels:${jsonEncode(<String, Object?>{'find': r.findFilter, 'filter': filter, 'ids': r.ids})}',
      () => session.entities.scenes.list(
        page: r.page,
        perPage: r.perPage,
        sort: r.sort.sortKey,
        direction: r.sort.direction.wire,
        filter: filter,
        ids: r.ids,
        // Reels never shows the total: no count request.
        withCount: false,
      ),
    );
    return switch (page) {
      Ok<EntityPage<SceneCard>>(:final EntityPage<SceneCard> value) =>
        Ok<List<SceneCard>>(value.items),
      // A partial page still shows what arrived.
      Err<EntityPage<SceneCard>>(
        failure: PartialDataFailure(partialData: final EntityPage<SceneCard> p),
      ) =>
        Ok<List<SceneCard>>(p.items),
      Err<EntityPage<SceneCard>>(:final Failure failure) =>
        Err<List<SceneCard>>(failure),
    };
  }

  @override
  Future<Result<List<SavedFilter>>> savedFilters() async {
    final Result<List<SavedFilterRecord>> r = await session.runCached(
      'reels:savedFilters',
      () => session.entities.savedFilters.list(),
    );
    return r.map(
      (List<SavedFilterRecord> list) => <SavedFilter>[
        for (final SavedFilterRecord f in list)
          SavedFilter.parse(f.toSavedJson()),
      ],
    );
  }

  @override
  Future<Result<SceneDetail?>> sceneDetail(String id) => session.runCached(
    'FindSceneDetail:$id',
    () => session.entities.scenes.detail(id),
  );
}

/// The active session's Reels source; null while no server is open.
final Provider<ReelsSource?> reelsSourceProvider = Provider<ReelsSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionReelsSource(session);
});
