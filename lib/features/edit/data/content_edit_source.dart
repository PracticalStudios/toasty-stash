import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import 'edit_source.dart' show ItemUsageReader, itemUsageCount;

export '../../../data/repos/entities/entity_repositories.dart'
    show
        BulkListMode,
        BulkRepository,
        ChapterRecord,
        DeleteOptions,
        EditEntity,
        EditSnapshot,
        GroupOrderRecord,
        GroupSceneRecord,
        IdsPage,
        SubGroupRecord;

/// Many-item and content writes for one server (P3.G): the ids of a list
/// (select all matching, C10), bulk update and delete (C11 / C12), the
/// reads a bulk undo needs, gallery images / cover / chapters (D9) and a
/// group's scene and sub-group order (D18). Entity images (D15) use the
/// single-item update of `EditSource`. The real implementation is
/// [SessionContentEditSource]; tests pass fakes.
abstract class ContentEditSource {
  /// One page of the ids of [kind] items matching [q] and [filter].
  Future<Result<IdsPage>> ids(
    EditEntity kind, {
    String? q,
    Map<String, dynamic>? filter,
    required int page,
    required int perPage,
  });

  /// Edit fields of several items (bounded by the caller).
  Future<Result<List<EditSnapshot>>> loadMany(
    EditEntity kind,
    List<String> ids,
  );

  /// Bulk update of [ids] (one server transaction); the ids the server
  /// answered with. Blocked while offline.
  Future<Result<List<String>>> bulkUpdate(
    EditEntity kind,
    List<String> ids,
    Map<String, Object?> input,
  );

  /// Single-item update (a bulk undo puts each item back). Blocked while
  /// offline.
  Future<Result<EditSnapshot>> update(
    EditEntity kind,
    String id,
    Map<String, Object?> input,
  );

  /// Bulk delete of [ids] (one server transaction). Blocked while
  /// offline.
  Future<Result<bool>> bulkDelete(
    EditEntity kind,
    List<String> ids,
    DeleteOptions options,
  );

  Future<Result<bool>> addGalleryImages(String galleryId, List<String> ids);
  Future<Result<bool>> removeGalleryImages(String galleryId, List<String> ids);
  Future<Result<bool>> setGalleryCover(String galleryId, String imageId);
  Future<Result<bool>> resetGalleryCover(String galleryId);
  Future<Result<ChapterRecord>> createChapter(
    String galleryId, {
    required String title,
    required int imageIndex,
  });
  Future<Result<ChapterRecord>> updateChapter(
    String id, {
    required String title,
    required int imageIndex,
  });
  Future<Result<bool>> deleteChapter(String id);

  /// A group's scenes and sub-groups in order; `Ok(null)` when gone.
  Future<Result<GroupOrderRecord?>> groupOrder(String groupId);

  /// Full group lists of several scenes (scene id → group id → number).
  Future<Result<List<String>>> setSceneGroups(
    Map<String, Map<String, int?>> scenes,
  );

  Future<Result<bool>> reorderSubGroups(
    String groupId, {
    required List<String> subGroupIds,
    required String insertAtId,
    bool after = true,
  });
}

/// [ContentEditSource] over the active [ServerSession]: reads through
/// `session.run`, writes through `session.mutate` (blocked offline, late
/// answers dropped). Every successful write drops the memoized counts.
class SessionContentEditSource implements ContentEditSource, ItemUsageReader {
  SessionContentEditSource(this.session);

  final ServerSession session;

  BulkRepository get _bulk => session.entities.bulk;

  @override
  Future<Result<IdsPage>> ids(
    EditEntity kind, {
    String? q,
    Map<String, dynamic>? filter,
    required int page,
    required int perPage,
  }) => session.run(
    () => _bulk.ids(kind, q: q, filter: filter, page: page, perPage: perPage),
  );

  @override
  Future<Result<List<EditSnapshot>>> loadMany(
    EditEntity kind,
    List<String> ids,
  ) => session.run(() => session.entities.edits.loadMany(kind, ids));

  @override
  Future<Result<List<String>>> bulkUpdate(
    EditEntity kind,
    List<String> ids,
    Map<String, Object?> input,
  ) => _written(session.mutate(() => _bulk.update(kind, ids, input)));

  @override
  Future<Result<EditSnapshot>> update(
    EditEntity kind,
    String id,
    Map<String, Object?> input,
  ) => _written(
    session.mutate(() => session.entities.edits.update(kind, id, input)),
  );

  @override
  Future<Result<bool>> bulkDelete(
    EditEntity kind,
    List<String> ids,
    DeleteOptions options,
  ) => _written(
    session.mutate(() => _bulk.destroy(kind, ids, options: options)),
  );

  @override
  Future<Result<bool>> addGalleryImages(String galleryId, List<String> ids) =>
      _written(session.mutate(() => _bulk.addGalleryImages(galleryId, ids)));

  @override
  Future<Result<bool>> removeGalleryImages(
    String galleryId,
    List<String> ids,
  ) =>
      _written(session.mutate(() => _bulk.removeGalleryImages(galleryId, ids)));

  @override
  Future<Result<bool>> setGalleryCover(String galleryId, String imageId) =>
      _written(session.mutate(() => _bulk.setGalleryCover(galleryId, imageId)));

  @override
  Future<Result<bool>> resetGalleryCover(String galleryId) =>
      _written(session.mutate(() => _bulk.resetGalleryCover(galleryId)));

  @override
  Future<Result<ChapterRecord>> createChapter(
    String galleryId, {
    required String title,
    required int imageIndex,
  }) => _written(
    session.mutate(
      () =>
          _bulk.createChapter(galleryId, title: title, imageIndex: imageIndex),
    ),
  );

  @override
  Future<Result<ChapterRecord>> updateChapter(
    String id, {
    required String title,
    required int imageIndex,
  }) => _written(
    session.mutate(
      () => _bulk.updateChapter(id, title: title, imageIndex: imageIndex),
    ),
  );

  @override
  Future<Result<bool>> deleteChapter(String id) =>
      _written(session.mutate(() => _bulk.destroyChapter(id)));

  @override
  Future<Result<GroupOrderRecord?>> groupOrder(String groupId) =>
      session.run(() => _bulk.groupOrder(groupId));

  @override
  Future<Result<List<String>>> setSceneGroups(
    Map<String, Map<String, int?>> scenes,
  ) => _written(session.mutate(() => _bulk.setSceneGroups(scenes)));

  @override
  Future<Result<bool>> reorderSubGroups(
    String groupId, {
    required List<String> subGroupIds,
    required String insertAtId,
    bool after = true,
  }) => _written(
    session.mutate(
      () => _bulk.reorderSubGroups(
        groupId,
        subGroupIds: subGroupIds,
        insertAtId: insertAtId,
        after: after,
      ),
    ),
  );

  @override
  Future<Result<int>> itemUsage(EditEntity kind, String id) =>
      session.run(() => itemUsageCount(session.entities, kind, id));

  Future<Result<T>> _written<T>(Future<Result<T>> write) async {
    final Result<T> r = await write;
    if (r.isOk) session.entities.invalidateCounts();
    return r;
  }
}

/// The active session's [ContentEditSource]; null while no server is open.
final Provider<ContentEditSource?> contentEditSourceProvider =
    Provider<ContentEditSource?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      return session == null ? null : SessionContentEditSource(session);
    });
