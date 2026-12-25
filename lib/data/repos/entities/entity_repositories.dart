import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/data_stamp.dart';
import '../../../core/result.dart';
import '../../connection/server_address.dart';
import '../../graphql/__generated/operations/entities/galleries.graphql.dart';
import '../../graphql/__generated/operations/entities/groups.graphql.dart';
import '../../graphql/__generated/operations/entities/images.graphql.dart';
import '../../graphql/__generated/operations/entities/performers.graphql.dart';
import '../../graphql/__generated/operations/entities/scene_markers.graphql.dart';
import '../../graphql/__generated/operations/entities/scenes.graphql.dart';
import '../../graphql/__generated/operations/entities/studios.graphql.dart';
import '../../graphql/__generated/operations/entities/tags.graphql.dart';
import '../../graphql/request_abort.dart' show RequestAbortToken;
import '../../media/media_url.dart';
import '../../models/entities/entity_common.dart';
import '../../models/entities/gallery.dart';
import '../../models/entities/group.dart';
import '../../models/entities/image.dart';
import '../../models/entities/performer.dart';
import '../../models/entities/scene.dart';
import '../../models/entities/scene_marker.dart';
import '../../models/entities/studio.dart';
import '../../models/entities/tag.dart';
import 'bulk_repository.dart';
import 'edit_repository.dart';
import 'entity_mappers.dart';
import 'entity_repository.dart';
import 'merge_repository.dart';
import 'playlist_repository.dart';
import 'saved_filter_repository.dart';
import 'scrape_repository.dart';
import 'tagger_repository.dart';
import 'tools_repository.dart';

export '../../models/entities/entity_common.dart';
export '../../models/entities/gallery.dart';
export '../../models/entities/group.dart';
export '../../models/entities/image.dart';
export '../../models/entities/performer.dart';
export '../../models/entities/saved_filter_record.dart';
export '../../models/entities/scene.dart';
export '../../models/entities/scene_marker.dart';
export '../../models/entities/studio.dart';
export '../../models/entities/tag.dart';
export 'playlist_repository.dart';
export 'bulk_repository.dart';
export 'edit_repository.dart';
export 'entity_repository.dart' show EntityNames, EntityRepository;
export 'merge_repository.dart';
export 'saved_filter_repository.dart';
export 'scrape_repository.dart';
export 'tagger_repository.dart';
export 'tools_repository.dart';

part 'named_entity_repositories.dart';

/// O-counter change of one image (fork `incrementImageOCounter` /
/// `decrementImageOCounter` / `resetImageOCounter`).
enum OCountChange { increment, decrement, reset }

List<EntityRef> _refs(Iterable<({String id, String name})> items) =>
    <EntityRef>[
      for (final ({String id, String name}) e in items)
        EntityRef(id: e.id, name: e.name),
    ];

/// Scenes: list / count / detail plus the random scene wall (C3).
class SceneRepository extends EntityRepository<SceneCard, SceneDetail> {
  SceneRepository(this._gql, MediaUrlResolver media, {super.log})
    : super(_gql, media, _ops);

  final GraphQLClient _gql;

  static final EntityOperations<SceneCard, SceneDetail> _ops =
      EntityOperations<SceneCard, SceneDetail>(
        filterVariable: 'scene_filter',
        listDocument: documentNodeQueryFindScenesCards,
        listOperationName: 'FindScenesCards',
        countDocument: documentNodeQueryCountScenes,
        countOperationName: 'CountScenes',
        detailDocument: documentNodeQueryFindSceneDetail,
        detailOperationName: 'FindSceneDetail',
        readList: (Map<String, dynamic> d, MediaUrlResolver m) => <SceneCard>[
          for (final Fragment$SceneCard s in Query$FindScenesCards.fromJson(
            d,
          ).findScenes.scenes)
            mapSceneCard(s, m),
        ],
        readCount: (Map<String, dynamic> d) {
          final Query$CountScenes$findScenes r = Query$CountScenes.fromJson(d)
              .findScenes;
          return ListTotals(
            count: r.count,
            durationSeconds: r.duration,
            sizeBytes: r.filesize,
          );
        },
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final Fragment$SceneDetail? s = Query$FindSceneDetail.fromJson(d)
              .findScene;
          return s == null ? null : mapSceneDetail(s, m);
        },
      );

  /// Random scenes for the wall view; [q] narrows by text.
  Future<Result<List<SceneCard>>> wall({String? q}) => runRawOperation(
    client: _gql,
    log: log,
    document: documentNodeQuerySceneWall,
    operationName: 'SceneWall',
    variables: <String, dynamic>{if (q != null && q.isNotEmpty) 'q': q},
    map: (Map<String, dynamic> d) => <SceneCard>[
      for (final Fragment$SceneCard s in Query$SceneWall.fromJson(d).sceneWall)
        mapSceneCard(s, media),
    ],
  );

  /// Rating-only write (E8): sends only `id` and `rating100`; null clears
  /// the rating. Returns the rating the server stored.
  Future<Result<int?>> setRating(String id, int? rating100) => writeField(
    documentNodeMutationSceneUpdateRating,
    'SceneUpdateRating',
    Variables$Mutation$SceneUpdateRating.fromJson(<String, dynamic>{
      'id': id,
      'rating100': rating100,
    }).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$SceneUpdateRating$sceneUpdate? e =
          Mutation$SceneUpdateRating.fromJson(d).sceneUpdate;
      if (e == null) {
        throw const FormatException('sceneUpdate returned nothing');
      }
      return e.rating100;
    },
  );

  /// Play accounting write (E4): sets the resume point and adds
  /// [playDurationSeconds] to the scene's play duration. Callers send it
  /// through `session.mutate`.
  Future<Result<void>> saveActivity(
    String id, {
    required double resumeTimeSeconds,
    double? playDurationSeconds,
  }) => writeField<void>(
    documentNodeMutationSceneSaveActivity,
    'SceneSaveActivity',
    Variables$Mutation$SceneSaveActivity(
      id: id,
      resume_time: resumeTimeSeconds,
      playDuration: playDurationSeconds,
    ).toJson(),
    (Map<String, dynamic> d) {
      Mutation$SceneSaveActivity.fromJson(d);
    },
  );

  /// The detail, stamped with when it was asked for ([dataStamps]): the
  /// player tells an answer read after a resume point reached the server
  /// from an older one.
  @override
  Future<Result<SceneDetail?>> detail(String id) async {
    final int asked = nextDataStamp();
    final Result<SceneDetail?> r = await super.detail(id);
    final Object? d = switch (r) {
      Ok<SceneDetail?>(:final SceneDetail? value) => value,
      Err<SceneDetail?>(failure: PartialDataFailure(:final partialData)) =>
        partialData,
      _ => null,
    };
    if (d is SceneDetail) dataStamps[d] = asked;
    return r;
  }

  /// Adds one play (E4); returns the new play count.
  Future<Result<int>> addPlay(String id) => writeField<int>(
    documentNodeMutationSceneAddPlay,
    'SceneAddPlay',
    Variables$Mutation$SceneAddPlay(id: id).toJson(),
    (Map<String, dynamic> d) =>
        Mutation$SceneAddPlay.fromJson(d).sceneAddPlay.count,
  );

  /// Adds one O (the player's O-count button); returns the new count.
  Future<Result<int>> addO(String id) => writeField<int>(
    documentNodeMutationSceneAddO,
    'SceneAddO',
    Variables$Mutation$SceneAddO(id: id).toJson(),
    (Map<String, dynamic> d) => Mutation$SceneAddO.fromJson(d).sceneAddO.count,
  );

  /// Takes the newest O off (D21); returns the new count.
  Future<Result<int>> deleteO(String id) => writeField<int>(
    documentNodeMutationSceneDeleteO,
    'SceneDeleteO',
    Variables$Mutation$SceneDeleteO(id: id).toJson(),
    (Map<String, dynamic> d) =>
        Mutation$SceneDeleteO.fromJson(d).sceneDeleteO.count,
  );

  /// Queues a new cover from the frame at [atSeconds] (R22, D3); returns
  /// the server's job id.
  Future<Result<String>> generateScreenshot(String id, double atSeconds) =>
      writeField<String>(
        documentNodeMutationSceneGenerateScreenshot,
        'SceneGenerateScreenshot',
        Variables$Mutation$SceneGenerateScreenshot(
          id: id,
          at: atSeconds,
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$SceneGenerateScreenshot.fromJson(d)
                .sceneGenerateScreenshot,
      );

  /// Resets the O-count to 0 (D21); returns the new count.
  Future<Result<int>> resetO(String id) => writeField<int>(
    documentNodeMutationSceneResetO,
    'SceneResetO',
    Variables$Mutation$SceneResetO(id: id).toJson(),
    (Map<String, dynamic> d) => Mutation$SceneResetO.fromJson(d).sceneResetO,
  );

  /// Adds Os at the given [times] (undo of a decrement or reset puts the
  /// removed ones back as they were); returns the new count.
  Future<Result<int>> addOAt(String id, List<DateTime> times) =>
      writeField<int>(
        documentNodeMutationSceneAddOAt,
        'SceneAddOAt',
        Variables$Mutation$SceneAddOAt(
          id: id,
          times: <String>[
            for (final DateTime t in times) t.toUtc().toIso8601String(),
          ],
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$SceneAddOAt.fromJson(d).sceneAddO.count,
      );

  /// Cards for [ids] in one request, without a count query (player queue
  /// rows). Stash v0.31.1 rejects the whole request when one id is
  /// unknown (errors, `data: null`, "scene with id N not found", naming
  /// only the first unknown id), so that id is left out and the rest are
  /// asked for again. Ids the server does not know are missing from the
  /// answer. O(m + 1) requests for m unknown ids.
  Future<Result<List<SceneCard>>> cardsByIds(List<String> ids) async {
    final List<String> left = <String>[...ids];
    while (left.isNotEmpty) {
      final Result<List<SceneCard>> r = await _cardsOnce(List<String>.of(left));
      if (r case Err<List<SceneCard>>(:final Failure failure)) {
        final String? gone = sceneNotFound
            .firstMatch(failure.message)
            ?.group(1);
        if (gone != null && left.remove(gone)) continue;
      }
      return r;
    }
    return const Ok<List<SceneCard>>(<SceneCard>[]);
  }

  /// Server message for an unknown scene id; group 1 is the id.
  static final RegExp sceneNotFound = RegExp(
    r'\bscene with id (\S+) not found',
    caseSensitive: false,
  );

  Future<Result<List<SceneCard>>> _cardsOnce(List<String> ids) =>
      runRawOperation(
        client: _gql,
        log: log,
        document: documentNodeQueryFindSceneCardsByIds,
        operationName: 'FindSceneCardsByIds',
        variables: Variables$Query$FindSceneCardsByIds(
          ids: ids,
          per_page: ids.length,
        ).toJson(),
        map: (Map<String, dynamic> d) => <SceneCard>[
          for (final Fragment$SceneCard s in Query$FindSceneCardsByIds.fromJson(
            d,
          ).findScenes.scenes)
            mapSceneCard(s, media),
        ],
      );
}

/// Scene markers: list / count / detail plus the random marker wall (C3).
class SceneMarkerRepository
    extends EntityRepository<SceneMarkerCard, SceneMarkerDetail> {
  SceneMarkerRepository(this._gql, MediaUrlResolver media, {super.log})
    : super(_gql, media, _ops);

  final GraphQLClient _gql;

  static final EntityOperations<SceneMarkerCard, SceneMarkerDetail> _ops =
      EntityOperations<SceneMarkerCard, SceneMarkerDetail>(
        filterVariable: 'scene_marker_filter',
        listDocument: documentNodeQueryFindSceneMarkersCards,
        listOperationName: 'FindSceneMarkersCards',
        countDocument: documentNodeQueryCountSceneMarkers,
        countOperationName: 'CountSceneMarkers',
        detailDocument: documentNodeQueryFindSceneMarkerDetail,
        detailOperationName: 'FindSceneMarkerDetail',
        detailVariables: (String id) => <String, dynamic>{
          'ids': <String>[id],
        },
        readList: (Map<String, dynamic> d, MediaUrlResolver m) =>
            <SceneMarkerCard>[
              for (final Fragment$SceneMarkerCard x
                  in Query$FindSceneMarkersCards.fromJson(d)
                      .findSceneMarkers
                      .scene_markers)
                mapSceneMarkerCard(x, m),
            ],
        readCount: (Map<String, dynamic> d) => ListTotals(
          count: Query$CountSceneMarkers.fromJson(d).findSceneMarkers.count,
        ),
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final List<Fragment$SceneMarkerDetail> found =
              Query$FindSceneMarkerDetail.fromJson(d)
                  .findSceneMarkers
                  .scene_markers;
          return found.isEmpty ? null : mapSceneMarkerDetail(found.first, m);
        },
      );

  /// Marker detail by id (`findSceneMarkers(ids: [id])`); an empty list is
  /// "not found". Stash v0.31.1 instead answers an unknown id with a
  /// GraphQL error ("scene marker with id N not found"), so that error is
  /// also read as not found (E20); only a message naming a marker matches.
  @override
  Future<Result<SceneMarkerDetail?>> detail(String id) async {
    final Result<SceneMarkerDetail?> r = await super.detail(id);
    if (r
        case Err<SceneMarkerDetail?>(
          failure: GraphQLValidationFailure(:final String message),
        )
        when markerNotFound.hasMatch(message)) {
      return const Ok<SceneMarkerDetail?>(null);
    }
    return r;
  }

  /// Server message for an unknown marker id.
  static final RegExp markerNotFound = RegExp(
    r'marker\b.*\bnot found',
    caseSensitive: false,
  );

  /// Random markers for the wall view; [q] narrows by text.
  Future<Result<List<SceneMarkerCard>>> wall({String? q}) => runRawOperation(
    client: _gql,
    log: log,
    document: documentNodeQueryMarkerWall,
    operationName: 'MarkerWall',
    variables: <String, dynamic>{if (q != null && q.isNotEmpty) 'q': q},
    map: (Map<String, dynamic> d) => <SceneMarkerCard>[
      for (final Fragment$SceneMarkerCard x in Query$MarkerWall.fromJson(
        d,
      ).markerWall)
        mapSceneMarkerCard(x, media),
    ],
  );
}

class GalleryRepository extends EntityRepository<GalleryCard, GalleryDetail> {
  GalleryRepository(GraphQLClient client, MediaUrlResolver media, {super.log})
    : super(client, media, _ops);

  static final EntityOperations<GalleryCard, GalleryDetail> _ops =
      EntityOperations<GalleryCard, GalleryDetail>(
        filterVariable: 'gallery_filter',
        listDocument: documentNodeQueryFindGalleriesCards,
        listOperationName: 'FindGalleriesCards',
        countDocument: documentNodeQueryCountGalleries,
        countOperationName: 'CountGalleries',
        detailDocument: documentNodeQueryFindGalleryDetail,
        detailOperationName: 'FindGalleryDetail',
        readList: (Map<String, dynamic> d, MediaUrlResolver m) => <GalleryCard>[
          for (final Fragment$GalleryCard g
              in Query$FindGalleriesCards.fromJson(d).findGalleries.galleries)
            mapGalleryCard(g, m),
        ],
        readCount: (Map<String, dynamic> d) => ListTotals(
          count: Query$CountGalleries.fromJson(d).findGalleries.count,
        ),
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final Fragment$GalleryDetail? g = Query$FindGalleryDetail.fromJson(d)
              .findGallery;
          return g == null ? null : mapGalleryDetail(g, m);
        },
      );

  /// Rating-only write (D9): sends only `id` and `rating100`; null clears
  /// the rating. Returns the rating the server stored.
  Future<Result<int?>> setRating(String id, int? rating100) => writeField(
    documentNodeMutationGalleryUpdateRating,
    'GalleryUpdateRating',
    Variables$Mutation$GalleryUpdateRating(
      id: id,
      rating100: rating100,
    ).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$GalleryUpdateRating$galleryUpdate? g =
          Mutation$GalleryUpdateRating.fromJson(d).galleryUpdate;
      if (g == null) {
        throw const FormatException('galleryUpdate returned nothing');
      }
      return g.rating100;
    },
  );
}

class ImageRepository extends EntityRepository<ImageCard, ImageDetail> {
  ImageRepository(GraphQLClient client, MediaUrlResolver media, {super.log})
    : super(client, media, _ops);

  static final EntityOperations<ImageCard, ImageDetail> _ops =
      EntityOperations<ImageCard, ImageDetail>(
        filterVariable: 'image_filter',
        listDocument: documentNodeQueryFindImagesCards,
        listOperationName: 'FindImagesCards',
        countDocument: documentNodeQueryCountImages,
        countOperationName: 'CountImages',
        detailDocument: documentNodeQueryFindImageDetail,
        detailOperationName: 'FindImageDetail',
        readList: (Map<String, dynamic> d, MediaUrlResolver m) => <ImageCard>[
          for (final Fragment$ImageCard i in Query$FindImagesCards.fromJson(
            d,
          ).findImages.images)
            mapImageCard(i, m),
        ],
        readCount: (Map<String, dynamic> d) {
          final Query$CountImages$findImages r = Query$CountImages.fromJson(d)
              .findImages;
          // Count only: no screen shows the megapixel or file-size sums of
          // images, and they cost the server a scan of the whole set.
          return ListTotals(count: r.count);
        },
        readDetail: (Map<String, dynamic> d, MediaUrlResolver m) {
          final Fragment$ImageDetail? i = Query$FindImageDetail.fromJson(d)
              .findImage;
          return i == null ? null : mapImageDetail(i, m);
        },
      );

  /// Rating-only write (D11): sends only `id` and `rating100`; null clears
  /// the rating. Returns the rating the server stored.
  Future<Result<int?>> setRating(String id, int? rating100) => writeField(
    documentNodeMutationImageUpdateRating,
    'ImageUpdateRating',
    Variables$Mutation$ImageUpdateRating(id: id, rating100: rating100).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$ImageUpdateRating$imageUpdate? i =
          Mutation$ImageUpdateRating.fromJson(d).imageUpdate;
      if (i == null) {
        throw const FormatException('imageUpdate returned nothing');
      }
      return i.rating100;
    },
  );

  /// Replaces the image's tags; returns them as stored.
  Future<Result<List<EntityRef>>> setTags(String id, List<String> tagIds) =>
      writeField(
        documentNodeMutationImageUpdateTags,
        'ImageUpdateTags',
        Variables$Mutation$ImageUpdateTags(id: id, tag_ids: tagIds).toJson(),
        (Map<String, dynamic> d) {
          final Mutation$ImageUpdateTags$imageUpdate? i =
              Mutation$ImageUpdateTags.fromJson(d).imageUpdate;
          if (i == null) {
            throw const FormatException('imageUpdate returned nothing');
          }
          return _refs(i.tags.map((t) => (id: t.id, name: t.name)));
        },
      );

  /// Replaces the image's performers; returns them as stored.
  Future<Result<List<EntityRef>>> setPerformers(
    String id,
    List<String> performerIds,
  ) => writeField(
    documentNodeMutationImageUpdatePerformers,
    'ImageUpdatePerformers',
    Variables$Mutation$ImageUpdatePerformers(
      id: id,
      performer_ids: performerIds,
    ).toJson(),
    (Map<String, dynamic> d) {
      final Mutation$ImageUpdatePerformers$imageUpdate? i =
          Mutation$ImageUpdatePerformers.fromJson(d).imageUpdate;
      if (i == null) {
        throw const FormatException('imageUpdate returned nothing');
      }
      return _refs(i.performers.map((p) => (id: p.id, name: p.name)));
    },
  );

  /// Changes the O-counter; returns the new count.
  Future<Result<int>> changeO(String id, OCountChange change) =>
      switch (change) {
        OCountChange.increment => writeField<int>(
          documentNodeMutationImageIncrementO,
          'ImageIncrementO',
          Variables$Mutation$ImageIncrementO(id: id).toJson(),
          (Map<String, dynamic> d) =>
              Mutation$ImageIncrementO.fromJson(d).imageIncrementO,
        ),
        OCountChange.decrement => writeField<int>(
          documentNodeMutationImageDecrementO,
          'ImageDecrementO',
          Variables$Mutation$ImageDecrementO(id: id).toJson(),
          (Map<String, dynamic> d) =>
              Mutation$ImageDecrementO.fromJson(d).imageDecrementO,
        ),
        OCountChange.reset => writeField<int>(
          documentNodeMutationImageResetO,
          'ImageResetO',
          Variables$Mutation$ImageResetO(id: id).toJson(),
          (Map<String, dynamic> d) =>
              Mutation$ImageResetO.fromJson(d).imageResetO,
        ),
      };
}

/// Every entity repository for one server session, sharing one client and
/// one media URL resolver. Build it where the session is built so the count
/// memos and URL rules never cross servers.
class EntityRepositories {
  EntityRepositories(
    GraphQLClient client,
    ServerAddress server, {
    RedactingLogger? log,
  }) : this.withResolver(client, MediaUrlResolver(server), log: log);

  /// [log] is the session logger every repository reports failures to.
  EntityRepositories.withResolver(
    GraphQLClient client,
    this.media, {
    RedactingLogger? log,
  }) : scenes = SceneRepository(client, media, log: log),
       galleries = GalleryRepository(client, media, log: log),
       images = ImageRepository(client, media, log: log),
       performers = PerformerRepository(client, media, log: log),
       studios = StudioRepository(client, media, log: log),
       tags = TagRepository(client, media, log: log),
       groups = GroupRepository(client, media, log: log),
       sceneMarkers = SceneMarkerRepository(client, media, log: log),
       savedFilters = SavedFilterRepository(client, log: log),
       edits = EditRepository(client, log: log),
       bulk = BulkRepository(client, log: log),
       scrapes = ScrapeRepository(client, log: log),
       tools = ToolsRepository(client, media, log: log),
       tagger = TaggerRepository(client, media, log: log),
       playlists = PlaylistRepository(client, log: log),
       merges = MergeRepository(
         client,
         EditRepository(client, log: log),
         log: log,
       ) {
    groups.playlists = playlists;
    bulk.playlists = playlists;
  }

  final MediaUrlResolver media;
  final SceneRepository scenes;
  final GalleryRepository galleries;
  final ImageRepository images;
  final PerformerRepository performers;
  final StudioRepository studios;
  final TagRepository tags;
  final GroupRepository groups;
  final SceneMarkerRepository sceneMarkers;
  final SavedFilterRepository savedFilters;

  /// Single-item edit, create and delete (P3.2 / P3.3 / P3.5).
  final EditRepository edits;

  /// Many-item writes and gallery / group content writes (P3.G).
  final BulkRepository bulk;

  /// Scraper and stash-box reads for the editors (P3.4).
  final ScrapeRepository scrapes;

  /// Merges of tags, performers and scenes (P3.4).
  final MergeRepository merges;

  /// Playlists on groups (D104): discovery and the membership writes.
  final PlaylistRepository playlists;

  /// Duplicate finder and export (R24: D5, C13).
  final ToolsRepository tools;

  /// Scene and tag tagger reads (R24: D8, D17).
  final TaggerRepository tagger;

  List<EntityRepository<Object?, Object?>> get _all =>
      <EntityRepository<Object?, Object?>>[
        scenes,
        galleries,
        images,
        performers,
        studios,
        tags,
        groups,
        sceneMarkers,
      ];

  /// Drops every memoized count (after writes that change totals).
  void invalidateCounts() {
    for (final EntityRepository<Object?, Object?> r in _all) {
      r.invalidateCounts();
    }
  }

  /// Drops only the eight unfiltered kind totals (the library book's
  /// background passes), not the filtered counts.
  void invalidateKindTotals() {
    for (final EntityRepository<Object?, Object?> r in _all) {
      r.invalidateKindTotal();
    }
  }
}
