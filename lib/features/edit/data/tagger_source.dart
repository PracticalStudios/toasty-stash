import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';

export '../../../data/repos/entities/entity_repositories.dart'
    show
        EditEntity,
        ScrapedTagMatch,
        StashBoxInfo,
        TaggerItem,
        TaggerRepository,
        TaggerStashId;

/// Reads of the scene batch tagger (D8) and the tag tagger (D17): the
/// server's stash-boxes, the items with their stash IDs, the stash-box
/// match of many scenes and the tag search. Saving goes through the
/// editors' `EditSource`. The real implementation is
/// [SessionTaggerSource]; tests pass fakes.
abstract class TaggerSource {
  Future<Result<List<StashBoxInfo>>> stashBoxes();

  /// Scenes or tags [ids] (order kept, gone ids left out).
  Future<Result<List<TaggerItem>>> items(EditEntity kind, List<String> ids);

  /// Stash-box candidates of each of [sceneIds] (raw `ScrapedScene`
  /// JSON), by fingerprints.
  Future<Result<List<List<Map<String, Object?>>>>> matchScenes(
    String endpoint,
    List<String> sceneIds,
  );

  /// Stash-box tags matching [query] (a name or a stash ID).
  Future<Result<List<ScrapedTagMatch>>> searchTags(
    String endpoint,
    String query,
  );
}

/// [TaggerSource] over the active [ServerSession].
class SessionTaggerSource implements TaggerSource {
  SessionTaggerSource(this.session);

  final ServerSession session;

  TaggerRepository get _repo => session.entities.tagger;

  @override
  Future<Result<List<StashBoxInfo>>> stashBoxes() =>
      session.run(session.entities.scrapes.stashBoxes);

  @override
  Future<Result<List<TaggerItem>>> items(EditEntity kind, List<String> ids) =>
      session.run(
        () => kind == EditEntity.tag ? _repo.tags(ids) : _repo.scenes(ids),
      );

  @override
  Future<Result<List<List<Map<String, Object?>>>>> matchScenes(
    String endpoint,
    List<String> sceneIds,
  ) => session.run(() => _repo.matchScenes(endpoint, sceneIds));

  @override
  Future<Result<List<ScrapedTagMatch>>> searchTags(
    String endpoint,
    String query,
  ) => session.run(() => _repo.searchTags(endpoint, query));
}

/// The active session's [TaggerSource]; null while no server is open.
final Provider<TaggerSource?> taggerSourceProvider = Provider<TaggerSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionTaggerSource(session);
});
