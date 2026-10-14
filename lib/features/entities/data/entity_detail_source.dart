import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart'
    show jsonSnapshotStoreProvider;
import '../../../core/result.dart';
import '../../../data/local/json_snapshot_store.dart' show JsonSnapshotStore;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/model/browse_item.dart';
import '../../gallery/data/gallery_cover_choice.dart' show GalleryCoverPick;
import '../../gallery/data/gallery_cover_picker.dart';
import '../../browse/model/browse_kind.dart';
import '../domain/entity_detail.dart';
import '../domain/entity_related.dart';

/// One item of a related shelf.
class RelatedItem {
  const RelatedItem(this.item, {this.groupIndex});

  final BrowseItem item;

  /// Scene index inside the group the shelf belongs to (group scenes).
  final int? groupIndex;
}

/// First page of a related shelf plus the total (memoized count query).
class RelatedPage {
  const RelatedPage({required this.items, required this.count});

  final List<RelatedItem> items;
  final int count;
}

/// Everything the performer / studio / tag / group / marker detail screens
/// read and write for one server. The real implementation is
/// [SessionEntityDetailSource]; tests pass fakes.
abstract class EntityDetailSource {
  /// Full detail of [kind] [id], or `Ok(null)` when it doesn't exist.
  Future<Result<EntityDetail?>> load(BrowseKind kind, String id);

  /// Page [page] (1-based) of [perPage] items of [spec] and the matching
  /// total (an entity page's endless chip grid reads on, D52.3).
  Future<Result<RelatedPage>> related(
    RelatedSpec spec, {
    int perPage,
    int page,
  });

  /// Writes only the favorite flag (performer, studio, tag) and returns
  /// the stored value. Blocked with an offline failure while the server
  /// can't be reached.
  Future<Result<bool>> setFavorite(BrowseKind kind, String id, bool favorite);

  /// Writes only the rating (performer, studio, group); null clears it.
  /// Returns the stored value. Blocked while offline.
  Future<Result<int?>> setRating(BrowseKind kind, String id, int? rating100);

  /// Drops memoized counts (pull to refresh).
  void invalidateCounts();
}

/// Items per related shelf (prototype carousels show up to 12).
const int relatedShelfSize = 12;

/// A source whose detail answers carry the server's own counts (scene,
/// gallery, image, group, marker), so the channel page can decide which
/// chips to show from them instead of reading every chip's first page. A
/// test fake that builds details by hand does not implement it.
abstract interface class ExactDetailCounts {}

/// [EntityDetailSource] over the active [ServerSession]: reads through
/// `session.run`, writes through `session.mutate` (offline block,
/// late-response drop).
class SessionEntityDetailSource
    implements EntityDetailSource, ExactDetailCounts {
  SessionEntityDetailSource(this.session, {this.coverStore});

  final ServerSession session;

  /// Where the D97.1 cover picks are remembered (binds the session's one
  /// picker); null keeps them in memory.
  final JsonSnapshotStore? coverStore;

  EntityRepositories get _repos => session.entities;

  @override
  Future<Result<EntityDetail?>> load(BrowseKind kind, String id) {
    Future<Result<EntityDetail?>> run<D>(
      EntityRepository<Object?, D> repo,
      EntityDetail Function(D) wrap,
    ) async {
      final Result<D?> r = await session.runCached(
        '${kind.segment}-detail:$id',
        () => repo.detail(id),
      );
      return switch (r) {
        Ok<D?>(:final D? value) => Ok<EntityDetail?>(
          value == null ? null : wrap(value),
        ),
        Err<D?>(:final Failure failure) => Err<EntityDetail?>(
          failure is PartialDataFailure && failure.partialData is D
              ? PartialDataFailure(
                  failure.message,
                  affectedFields: failure.affectedFields,
                  partialData: wrap(failure.partialData as D),
                )
              : failure,
        ),
      };
    }

    return switch (kind) {
      BrowseKind.performer => run(_repos.performers, PerformerEntity.new),
      BrowseKind.studio => run(_repos.studios, StudioEntity.new),
      BrowseKind.tag => run(_repos.tags, TagEntity.new),
      BrowseKind.group => run(_repos.groups, GroupEntity.new),
      // The repository reads an unknown marker id as not found (E20).
      BrowseKind.marker => run(_repos.sceneMarkers, MarkerEntity.new),
      _ => Future<Result<EntityDetail?>>.value(
        Err<EntityDetail?>(UnknownFailure('No detail for ${kind.segment}')),
      ),
    };
  }

  @override
  Future<Result<RelatedPage>> related(
    RelatedSpec spec, {
    int perPage = relatedShelfSize,
    int page = 1,
  }) {
    final Map<String, dynamic> filter = spec.filterInput;
    Future<Result<RelatedPage>> run<C>(
      EntityRepository<C, Object?> repo,
      RelatedItem Function(C) map,
    ) async {
      final Result<EntityPage<C>> r = await session.runCached(
        'related:${spec.kind.segment}:$perPage:$page:'
        '${spec.query.sort.sortKey}:${spec.query.sort.direction.wire}:'
        '${jsonEncode(filter)}',
        () => repo.list(
          page: page,
          perPage: perPage,
          sort: spec.query.sort.sortKey,
          direction: spec.query.sort.direction.wire,
          filter: filter,
        ),
      );
      RelatedPage toPage(EntityPage<C> p) => RelatedPage(
        items: <RelatedItem>[for (final C c in p.items) map(c)],
        count: p.count,
      );
      return switch (r) {
        Ok<EntityPage<C>>(:final EntityPage<C> value) => Ok<RelatedPage>(
          toPage(value),
        ),
        Err<EntityPage<C>>(
          failure: PartialDataFailure(partialData: final EntityPage<C> p),
        ) =>
          Ok<RelatedPage>(toPage(p)),
        Err<EntityPage<C>>(:final Failure failure) => Err<RelatedPage>(failure),
      };
    }

    RelatedItem plain<C>(BrowseItem Function(C) f, C c) => RelatedItem(f(c));

    return switch (spec.kind) {
      BrowseKind.scene => run(_repos.scenes, (SceneCard s) {
        int? index;
        for (final SceneGroupLink g in s.groups) {
          if (g.group.id == spec.groupId) index = g.sceneIndex;
        }
        return RelatedItem(BrowseItem.fromScene(s), groupIndex: index);
      }),
      BrowseKind.image => run(
        _repos.images,
        (ImageCard c) => plain(BrowseItem.fromImage, c),
      ),
      BrowseKind.gallery => _withCovers(
        run(
          _repos.galleries,
          (GalleryCard c) => plain(BrowseItem.fromGallery, c),
        ),
      ),
      BrowseKind.performer => run(
        _repos.performers,
        (PerformerCard c) => plain(BrowseItem.fromPerformer, c),
      ),
      BrowseKind.studio => run(
        _repos.studios,
        (StudioCard c) => plain(BrowseItem.fromStudio, c),
      ),
      BrowseKind.tag => run(
        _repos.tags,
        (TagCard c) => plain(BrowseItem.fromTag, c),
      ),
      BrowseKind.group => run(
        _repos.groups,
        (GroupCard c) => plain(BrowseItem.fromGroup, c),
      ),
      BrowseKind.marker => run(
        _repos.sceneMarkers,
        (SceneMarkerCard c) => plain(BrowseItem.fromMarker, c),
      ),
    };
  }

  /// A shelf page of galleries is handed on once the D97.1 covers of its
  /// landscape-cover galleries are decided (one batched read, capped; never
  /// fails the page), so no card switches from the cover to a pick.
  Future<Result<RelatedPage>> _withCovers(
    Future<Result<RelatedPage>> read,
  ) async {
    final Result<RelatedPage> r = await read;
    if (r case Ok<RelatedPage>(:final RelatedPage value)) {
      await GalleryCoverPicker.of(session, store: coverStore).settle(
        <GalleryCoverPick>[
          for (final RelatedItem i in value.items)
            ?GalleryCoverPick.maybeOf(i.item),
        ],
      );
    }
    return r;
  }

  /// Favorite and rating writes go through the generated, schema-checked
  /// operations on the entity repositories (E8), inside `session.mutate`.
  Future<Result<T>> _write<T>(
    BrowseKind kind,
    String field,
    Future<Result<T>> Function()? write,
  ) {
    if (write == null) {
      return Future<Result<T>>.value(
        Err<T>(UnknownFailure('${kind.segment} has no $field')),
      );
    }
    return session.mutate(write);
  }

  @override
  Future<Result<bool>> setFavorite(BrowseKind kind, String id, bool favorite) =>
      _write<bool>(kind, 'favorite', switch (kind) {
        BrowseKind.performer => () => _repos.performers.setFavorite(
          id,
          favorite,
        ),
        BrowseKind.studio => () => _repos.studios.setFavorite(id, favorite),
        BrowseKind.tag => () => _repos.tags.setFavorite(id, favorite),
        _ => null,
      });

  @override
  Future<Result<int?>> setRating(BrowseKind kind, String id, int? rating100) =>
      _write<int?>(kind, 'rating100', switch (kind) {
        BrowseKind.performer => () => _repos.performers.setRating(
          id,
          rating100,
        ),
        BrowseKind.studio => () => _repos.studios.setRating(id, rating100),
        BrowseKind.group => () => _repos.groups.setRating(id, rating100),
        _ => null,
      });

  @override
  void invalidateCounts() => _repos.invalidateCounts();
}

/// The active session's entity source; null while no server is open.
final Provider<EntityDetailSource?> entityDetailSourceProvider =
    Provider<EntityDetailSource?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      return session == null
          ? null
          : SessionEntityDetailSource(
              session,
              coverStore: ref.read(jsonSnapshotStoreProvider),
            );
    });
