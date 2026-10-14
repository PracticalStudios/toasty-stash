/// Everything the Feed reads from the server (FEED-PORT-SPEC §9.8-§9.10,
/// §11.4, §14, §17): display cards for ranked ids, the sorted and
/// filtered finds, a scene's streams for its preview, a gallery's images,
/// and the index's reads. The real one runs through the active session;
/// tests pass fakes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../data/repos/feed_repository.dart';
import '../../image/data/image_list_ref.dart';
import '../index/feed_index_sync.dart';

/// Display cards for ranked ids, and the ids the server no longer has
/// (reported to the index prune, `AO:src/features/algorithm/candidates.ts:
/// 308-364`).
class FeedDisplay {
  const FeedDisplay({
    this.scenes = const <String, SceneCard>{},
    this.galleries = const <String, GalleryCard>{},
    this.missingScenes = const <String>[],
    this.missingGalleries = const <String>[],
  });

  final Map<String, SceneCard> scenes;
  final Map<String, GalleryCard> galleries;
  final List<String> missingScenes;
  final List<String> missingGalleries;
}

abstract interface class FeedSource {
  /// Server the Feed's index and saved state belong to.
  String get serverId;

  /// Reads for the local index.
  FeedIndexRemote get indexRemote;

  /// Cards for [sceneIds] and [galleryIds] (network only).
  Future<Result<FeedDisplay>> display({
    List<String> sceneIds = const <String>[],
    List<String> galleryIds = const <String>[],
  });

  /// One `findScenes` page (sorted modes and filtered pools). With
  /// [withCount] false the caller never shows the total and skips the
  /// count query: the page's count is then a lower bound (exact for a
  /// short page), so paging can still stop on it. The count runs
  /// alongside the list and is memoized per query shape
  /// (EntityRepository.count), so skipping it saves at most one
  /// count query per shape per session (none when another screen
  /// already counted that shape) and no round trip; a failed count
  /// can no longer fail the page.
  Future<Result<EntityPage<SceneCard>>> scenes({
    required int page,
    required int perPage,
    required String sort,
    required String direction,
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
    bool withCount = true,
  });

  /// One `findGalleries` page. [withCount] as in [scenes].
  Future<Result<EntityPage<GalleryCard>>> galleries({
    required int page,
    required int perPage,
    required String sort,
    required String direction,
    String? q,
    Map<String, dynamic>? filter,
    bool withCount = true,
  });

  /// Full scene (streams and markers for the preview), or `Ok(null)`.
  Future<Result<SceneDetail?>> sceneDetail(String id);

  /// One page of a gallery's images in [sort] / [direction].
  Future<Result<EntityPage<ImageCard>>> galleryImages(
    String galleryId, {
    required int page,
    required int perPage,
    required String sort,
    required String direction,
  });
}

/// A [FeedSource] that reads the first images of many galleries in one
/// request (the session's; test fakes without it fall back to one
/// [FeedSource.galleryImages] read per gallery, all at once).
abstract interface class FeedGalleryBatchSource {
  /// The first [perPage] images of each of [galleryIds] in [sort] /
  /// [direction]; a gallery the answer lacks is left out.
  Future<Result<Map<String, List<ImageCard>>>> galleryImageBatch(
    List<String> galleryIds, {
    required int perPage,
    required String sort,
    required String direction,
  });
}

/// [FeedSource] over the active session.
class SessionFeedSource implements FeedSource, FeedGalleryBatchSource {
  SessionFeedSource(this.session)
    : _repo = FeedRepository(
        session.client,
        session.entities.media,
        log: session.log,
      );

  final ServerSession session;
  final FeedRepository _repo;

  @override
  String get serverId => session.server.id;

  @override
  late final FeedIndexRemote indexRemote = _SessionIndexRemote(session, _repo);

  @override
  Future<Result<FeedDisplay>> display({
    List<String> sceneIds = const <String>[],
    List<String> galleryIds = const <String>[],
  }) async {
    final Map<String, SceneCard> scenes = <String, SceneCard>{};
    final Map<String, GalleryCard> galleries = <String, GalleryCard>{};
    final List<String> missingScenes = <String>[];
    final List<String> missingGalleries = <String>[];
    // D129: both reads go out at once (one round trip instead of two); a
    // scene failure still wins over a gallery failure, as before.
    final Future<Result<List<SceneCard>>>? sceneRead = sceneIds.isEmpty
        ? null
        : session.run(
            () => session.entities.scenes.cardsByIds(
              <String>{...sceneIds}.toList(),
            ),
          );
    final Future<Result<({List<GalleryCard> cards, List<String> missing})>>?
    galleryRead = galleryIds.isEmpty
        ? null
        : session.run(() => _repo.galleryCardsByIds(galleryIds));
    // A failed scene read returns before the gallery answer is awaited.
    galleryRead?.ignore();
    if (sceneRead != null) {
      final Result<List<SceneCard>> r = await sceneRead;
      switch (r) {
        case Err<List<SceneCard>>(:final Failure failure):
          return Err<FeedDisplay>(failure);
        case Ok<List<SceneCard>>(:final List<SceneCard> value):
          for (final SceneCard s in value) {
            scenes[s.id] = s;
          }
          missingScenes.addAll(<String>{
            for (final String id in sceneIds)
              if (!scenes.containsKey(id)) id,
          });
      }
    }
    if (galleryRead != null) {
      final Result<({List<GalleryCard> cards, List<String> missing})> r =
          await galleryRead;
      switch (r) {
        case Err<({List<GalleryCard> cards, List<String> missing})>(
          :final Failure failure,
        ):
          return Err<FeedDisplay>(failure);
        case Ok<({List<GalleryCard> cards, List<String> missing})>(
          :final value,
        ):
          for (final GalleryCard g in value.cards) {
            galleries[g.id] = g;
          }
          missingGalleries.addAll(value.missing);
      }
    }
    return Ok<FeedDisplay>(
      FeedDisplay(
        scenes: scenes,
        galleries: galleries,
        missingScenes: missingScenes,
        missingGalleries: missingGalleries,
      ),
    );
  }

  @override
  Future<Result<EntityPage<SceneCard>>> scenes({
    required int page,
    required int perPage,
    required String sort,
    required String direction,
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
    bool withCount = true,
  }) => session.run(
    () => session.entities.scenes.list(
      page: page,
      perPage: perPage,
      sort: sort,
      direction: direction,
      q: q,
      filter: filter,
      ids: ids,
      withCount: withCount,
    ),
  );

  @override
  Future<Result<EntityPage<GalleryCard>>> galleries({
    required int page,
    required int perPage,
    required String sort,
    required String direction,
    String? q,
    Map<String, dynamic>? filter,
    bool withCount = true,
  }) => session.run(
    () => session.entities.galleries.list(
      page: page,
      perPage: perPage,
      sort: sort,
      direction: direction,
      q: q,
      filter: filter,
      withCount: withCount,
    ),
  );

  @override
  Future<Result<SceneDetail?>> sceneDetail(String id) => session.runCached(
    'FindSceneDetail:$id',
    () => session.entities.scenes.detail(id),
  );

  @override
  Future<Result<EntityPage<ImageCard>>> galleryImages(
    String galleryId, {
    required int page,
    required int perPage,
    required String sort,
    required String direction,
  }) => session.runCached(
    'feed:gallery-images:$galleryId:$sort:$direction:$page:$perPage',
    () => session.entities.images.list(
      page: page,
      perPage: perPage,
      sort: sort,
      direction: direction.toUpperCase(),
      filter: ImageListRef.galleryImagesFilter(galleryId),
    ),
  );

  @override
  Future<Result<Map<String, List<ImageCard>>>> galleryImageBatch(
    List<String> galleryIds, {
    required int perPage,
    required String sort,
    required String direction,
  }) => session.run(
    () => _repo.galleryImageBatch(
      galleryIds,
      perPage: perPage,
      sort: sort,
      direction: direction,
    ),
  );
}

/// The index reads through the session (dropped when it closes).
class _SessionIndexRemote
    implements FeedIndexRemote, FeedNamesRemote, FeedPlaysRemote {
  _SessionIndexRemote(this.session, this.repo);

  final ServerSession session;
  final FeedRepository repo;

  @override
  Future<Result<List<FeedServerScene>>> scenesAfterId(
    int lastId,
    int perPage,
  ) => session.run(() => repo.scenesAfterId(lastId, perPage));

  @override
  Future<Result<List<FeedServerGallery>>> galleriesAfterId(
    int lastId,
    int perPage,
  ) => session.run(() => repo.galleriesAfterId(lastId, perPage));

  @override
  Future<Result<List<FeedServerScene>>> scenesChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => session.run(() => repo.scenesChangedAfter(cursor, page, perPage));

  @override
  Future<Result<List<FeedServerGallery>>> galleriesChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => session.run(() => repo.galleriesChangedAfter(cursor, page, perPage));

  @override
  Future<Result<List<FeedServerScene>>> scenesByIds(List<String> ids) =>
      session.run(() => repo.scenesByIds(ids));

  @override
  Future<Result<List<FeedServerGallery>>> galleriesByIds(List<String> ids) =>
      session.run(() => repo.galleriesByIds(ids));

  @override
  Future<Result<FeedServerMaxUpdated>> maxUpdated() =>
      session.run(repo.maxUpdated);

  @override
  Future<Result<List<String>>> sceneIdsAfter(int lastId, int perPage) =>
      session.run(() => repo.sceneIdsAfter(lastId, perPage));

  @override
  Future<Result<List<String>>> galleryIdsAfter(int lastId, int perPage) =>
      session.run(() => repo.galleryIdsAfter(lastId, perPage));

  @override
  Future<Result<List<FeedServerPlay>>> scenePlaysAfterId(
    int lastId,
    int perPage,
  ) => session.run(() => repo.scenePlaysAfterId(lastId, perPage));

  @override
  Future<Result<FeedServerPlayPage>> recentScenePlays(int page, int perPage) =>
      session.run(() => repo.recentScenePlayPage(page, perPage));

  @override
  Future<Result<List<FeedServerRef>>> tagNames(int page, int perPage) =>
      session.run(() => repo.tagNames(page, perPage));
  @override
  Future<Result<List<FeedServerRef>>> performerNames(int page, int perPage) =>
      session.run(() => repo.performerNames(page, perPage));
  @override
  Future<Result<List<FeedServerRef>>> tagsChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => session.run(() => repo.tagsChangedAfter(cursor, page, perPage));
  @override
  Future<Result<List<FeedServerRef>>> performersChangedAfter(
    String cursor,
    int page,
    int perPage,
  ) => session.run(() => repo.performersChangedAfter(cursor, page, perPage));
  @override
  Future<FeedIdCheck> checkIds(
    List<String> ids, {
    bool galleries = false,
  }) async {
    if (session.isDisposed) return const FeedIdCheck();
    return repo.checkIds(ids, galleries: galleries);
  }
}

/// The active session's Feed source; null while no server is open.
final Provider<FeedSource?> feedSourceProvider = Provider<FeedSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null ? null : SessionFeedSource(session);
});
