import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/edit/bulk.graphql.dart';
import '../../graphql/__generated/schema/types/gallery-chapter.graphql.dart';
import '../../graphql/__generated/schema/types/gallery.graphql.dart';
import '../../graphql/__generated/schema/types/group.graphql.dart';
import '../../graphql/__generated/schema/types/image.graphql.dart';
import '../../graphql/__generated/schema/types/performer.graphql.dart';
import '../../graphql/__generated/schema/types/scene.graphql.dart';
import '../../graphql/__generated/schema/types/studio.graphql.dart';
import '../../graphql/__generated/schema/types/tag.graphql.dart';
import '../../models/edit/edit_snapshot.dart';
import '../../models/entities/entity_common.dart' show displayTitleFrom;
import 'entity_repository.dart';
import 'playlist_repository.dart' show PlaylistRepository;

/// One page of a list's ids ("select all matching", C10).
class IdsPage {
  const IdsPage({required this.ids, required this.count});

  final List<String> ids;

  /// Items matching the list on the server.
  final int count;
}

/// A gallery chapter as the chapter editor shows it (D9).
class ChapterRecord {
  const ChapterRecord({
    required this.id,
    required this.title,
    required this.imageIndex,
  });

  final String id;
  final String title;

  /// 1-based position of the chapter's first image in the gallery order.
  final int imageIndex;
}

/// One scene of a group, with every group the scene is in (D18).
class GroupSceneRecord {
  const GroupSceneRecord({
    required this.id,
    required this.title,
    required this.sceneIndex,
    required this.groups,
    this.date,
    this.screenshotPath,
  });

  final String id;
  final String title;
  final String? date;
  final String? screenshotPath;

  /// The scene's number in the group being ordered (null: none).
  final int? sceneIndex;

  /// Every group of the scene: group id → scene number there.
  final Map<String, int?> groups;
}

/// One sub-group of a group, in the group's order (D18).
class SubGroupRecord {
  const SubGroupRecord({
    required this.id,
    required this.name,
    this.description,
  });

  final String id;
  final String name;
  final String? description;
}

/// A group's scenes and sub-groups for the order screens (D18).
class GroupOrderRecord {
  const GroupOrderRecord({
    required this.id,
    required this.name,
    required this.scenes,
    required this.subGroups,
  });

  final String id;
  final String name;

  /// In the group's order: by scene number, those without one last (then
  /// by title).
  final List<GroupSceneRecord> scenes;
  final List<SubGroupRecord> subGroups;
}

/// How a bulk list field changes (`BulkUpdateIdMode`).
enum BulkListMode {
  set('SET'),
  add('ADD'),
  remove('REMOVE');

  const BulkListMode(this.wire);
  final String wire;
}

/// Many-item writes (P3.G: C10 ids of a list, C11 bulk update, C12 bulk
/// delete) and the content writes of gallery and group pages (D9, D18).
///
/// Inputs arrive as plain maps in the server's input shape and are checked
/// against the generated input classes before anything is sent. Callers
/// send writes through `session.mutate` (offline block, late-response
/// drop).
class BulkRepository {
  BulkRepository(this._client, {this.log});

  final GraphQLClient _client;
  final RedactingLogger? log;

  /// Playlist groups are left out of a group list's "select all matching"
  /// (D104 8), as they are out of the list itself. Null: nothing hidden.
  PlaylistRepository? playlists;

  /// Largest page of ids asked for at once.
  static const int maxIdsPage = 1000;

  // ------------------------------------------------------------ ids

  /// The ids of the scenes matching [q] and [filter] in [sort] order, at
  /// most [atMost], in one request (one answer: no page boundary for a
  /// change on the server to shift videos across).
  Future<Result<List<String>>> sceneIdsInOrder({
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    required int atMost,
  }) {
    final _IdsOp op = _idsOps[EditEntity.scene]!;
    return _run<List<String>>(
      op.doc,
      op.name,
      <String, dynamic>{
        'filter': <String, dynamic>{
          if (q != null && q.isNotEmpty) 'q': q,
          'page': 1,
          'per_page': atMost,
          'sort': ?sort,
          'direction': ?direction,
        },
        op.filterVariable: ?filter,
      },
      (Map<String, dynamic> d) {
        final Map<String, dynamic> found = d[op.root]! as Map<String, dynamic>;
        return <String>[
          for (final Object? i in found[op.list]! as List<Object?>)
            '${(i! as Map<String, dynamic>)['id']}',
        ];
      },
    );
  }

  /// One page of the ids of [kind] items matching [q] and [filter] (the
  /// Browse list's `*FilterType` input), in id order, and the total.
  Future<Result<IdsPage>> ids(
    EditEntity kind, {
    String? q,
    Map<String, dynamic>? filter,
    int page = 1,
    int perPage = maxIdsPage,
  }) async {
    if (page < 1 || perPage < 1 || perPage > maxIdsPage) {
      return Future<Result<IdsPage>>.value(
        Err<IdsPage>(GraphQLValidationFailure('Bad ids page $page / $perPage')),
      );
    }
    final _IdsOp op = _idsOps[kind]!;
    final Map<String, dynamic>? listFilter =
        kind == EditEntity.group && playlists != null
        ? await playlists!.withoutPlaylists(filter)
        : filter;
    return _run<IdsPage>(
      op.doc,
      op.name,
      <String, dynamic>{
        'filter': <String, dynamic>{
          if (q != null && q.isNotEmpty) 'q': q,
          'page': page,
          'per_page': perPage,
          'sort': 'id',
          'direction': 'ASC',
        },
        op.filterVariable: ?listFilter,
      },
      (Map<String, dynamic> d) {
        final Map<String, dynamic> found = d[op.root]! as Map<String, dynamic>;
        return IdsPage(
          count: (found['count'] as num).toInt(),
          ids: <String>[
            for (final Object? i in found[op.list]! as List<Object?>)
              '${(i! as Map<String, dynamic>)['id']}',
          ],
        );
      },
    );
  }

  static final Map<EditEntity, _IdsOp> _idsOps = <EditEntity, _IdsOp>{
    EditEntity.scene: _IdsOp(
      documentNodeQueryBulkSceneIds,
      'BulkSceneIds',
      'scene_filter',
      'findScenes',
      'scenes',
    ),
    EditEntity.image: _IdsOp(
      documentNodeQueryBulkImageIds,
      'BulkImageIds',
      'image_filter',
      'findImages',
      'images',
    ),
    EditEntity.gallery: _IdsOp(
      documentNodeQueryBulkGalleryIds,
      'BulkGalleryIds',
      'gallery_filter',
      'findGalleries',
      'galleries',
    ),
    EditEntity.performer: _IdsOp(
      documentNodeQueryBulkPerformerIds,
      'BulkPerformerIds',
      'performer_filter',
      'findPerformers',
      'performers',
    ),
    EditEntity.studio: _IdsOp(
      documentNodeQueryBulkStudioIds,
      'BulkStudioIds',
      'studio_filter',
      'findStudios',
      'studios',
    ),
    EditEntity.tag: _IdsOp(
      documentNodeQueryBulkTagIds,
      'BulkTagIds',
      'tag_filter',
      'findTags',
      'tags',
    ),
    EditEntity.group: _IdsOp(
      documentNodeQueryBulkGroupIds,
      'BulkGroupIds',
      'group_filter',
      'findGroups',
      'groups',
    ),
    EditEntity.marker: _IdsOp(
      documentNodeQueryBulkMarkerIds,
      'BulkMarkerIds',
      'scene_marker_filter',
      'findSceneMarkers',
      'scene_markers',
    ),
  };

  // ------------------------------------------------------------ bulk update

  /// Kinds with a bulk update (markers have none in the app).
  static bool canBulkUpdate(EditEntity kind) => kind != EditEntity.marker;

  /// Applies [input] (bulk update input fields without `ids`) to [ids] in
  /// one server transaction and returns the ids the server answered with.
  Future<Result<List<String>>> update(
    EditEntity kind,
    List<String> ids,
    Map<String, Object?> input,
  ) {
    final Map<String, dynamic> m = <String, dynamic>{...input, 'ids': ids};
    final (DocumentNode, String, Map<String, dynamic> Function(), String)? op;
    try {
      op = switch (kind) {
        EditEntity.scene => (
          documentNodeMutationBulkUpdateScenes,
          'BulkUpdateScenes',
          () => Input$BulkSceneUpdateInput.fromJson(m).toJson(),
          'bulkSceneUpdate',
        ),
        EditEntity.image => (
          documentNodeMutationBulkUpdateImages,
          'BulkUpdateImages',
          () => Input$BulkImageUpdateInput.fromJson(m).toJson(),
          'bulkImageUpdate',
        ),
        EditEntity.gallery => (
          documentNodeMutationBulkUpdateGalleries,
          'BulkUpdateGalleries',
          () => Input$BulkGalleryUpdateInput.fromJson(m).toJson(),
          'bulkGalleryUpdate',
        ),
        EditEntity.performer => (
          documentNodeMutationBulkUpdatePerformers,
          'BulkUpdatePerformers',
          () => Input$BulkPerformerUpdateInput.fromJson(m).toJson(),
          'bulkPerformerUpdate',
        ),
        EditEntity.studio => (
          documentNodeMutationBulkUpdateStudios,
          'BulkUpdateStudios',
          () => Input$BulkStudioUpdateInput.fromJson(m).toJson(),
          'bulkStudioUpdate',
        ),
        EditEntity.tag => (
          documentNodeMutationBulkUpdateTags,
          'BulkUpdateTags',
          () => Input$BulkTagUpdateInput.fromJson(m).toJson(),
          'bulkTagUpdate',
        ),
        EditEntity.group => (
          documentNodeMutationBulkUpdateGroups,
          'BulkUpdateGroups',
          () => Input$BulkGroupUpdateInput.fromJson(m).toJson(),
          'bulkGroupUpdate',
        ),
        EditEntity.marker => null,
      };
    } catch (e) {
      return _bad<List<String>>('Bad bulk input: $e');
    }
    if (op == null) {
      return Future<Result<List<String>>>.value(
        const Err<List<String>>(
          CapabilityMissingFailure('Markers have no bulk edit'),
        ),
      );
    }
    final Map<String, dynamic> input0;
    try {
      input0 = op.$3();
    } catch (e) {
      return _bad<List<String>>('Bad bulk input: $e');
    }
    final String root = op.$4;
    return _run<List<String>>(
      op.$1,
      op.$2,
      <String, dynamic>{'input': input0},
      (Map<String, dynamic> d) => <String>[
        for (final Object? i
            in (d[root] as List<Object?>?) ?? const <Object?>[])
          if (i is Map) '${i['id']}',
      ],
      mutation: true,
    );
  }

  // ------------------------------------------------------------ bulk delete

  /// Deletes [ids] of [kind] in one server transaction. [options] apply to
  /// scenes, images and galleries only. `Ok(true)` only when the server
  /// confirms; a `false` answer is a failure.
  Future<Result<bool>> destroy(
    EditEntity kind,
    List<String> ids, {
    DeleteOptions options = const DeleteOptions(),
  }) async {
    final Map<String, dynamic> files = <String, dynamic>{
      'ids': ids,
      'delete_file': options.deleteFile,
      'delete_generated': options.deleteGenerated,
    };
    final (
      DocumentNode doc,
      String name,
      Map<String, dynamic> vars,
      String root,
    ) = switch (kind) {
      EditEntity.scene => (
        documentNodeMutationBulkDestroyScenes,
        'BulkDestroyScenes',
        <String, dynamic>{
          'input': Input$ScenesDestroyInput.fromJson(files).toJson(),
        },
        'scenesDestroy',
      ),
      EditEntity.image => (
        documentNodeMutationBulkDestroyImages,
        'BulkDestroyImages',
        <String, dynamic>{
          'input': Input$ImagesDestroyInput.fromJson(files).toJson(),
        },
        'imagesDestroy',
      ),
      EditEntity.gallery => (
        documentNodeMutationBulkDestroyGalleries,
        'BulkDestroyGalleries',
        <String, dynamic>{
          'input': Input$GalleryDestroyInput.fromJson(files).toJson(),
        },
        'galleryDestroy',
      ),
      EditEntity.performer => (
        documentNodeMutationBulkDestroyPerformers,
        'BulkDestroyPerformers',
        <String, dynamic>{'ids': ids},
        'performersDestroy',
      ),
      EditEntity.studio => (
        documentNodeMutationBulkDestroyStudios,
        'BulkDestroyStudios',
        <String, dynamic>{'ids': ids},
        'studiosDestroy',
      ),
      EditEntity.tag => (
        documentNodeMutationBulkDestroyTags,
        'BulkDestroyTags',
        <String, dynamic>{'ids': ids},
        'tagsDestroy',
      ),
      EditEntity.group => (
        documentNodeMutationBulkDestroyGroups,
        'BulkDestroyGroups',
        <String, dynamic>{'ids': ids},
        'groupsDestroy',
      ),
      EditEntity.marker => (
        documentNodeMutationBulkDestroyMarkers,
        'BulkDestroyMarkers',
        <String, dynamic>{'ids': ids},
        'sceneMarkersDestroy',
      ),
    };
    return _confirmed(
      await _run<bool>(
        doc,
        name,
        vars,
        (Map<String, dynamic> d) => d[root] == true,
        mutation: true,
      ),
      'The server did not delete them',
    );
  }

  // ------------------------------------------------------------ gallery

  /// Adds [imageIds] to gallery [galleryId].
  Future<Result<bool>> addGalleryImages(
    String galleryId,
    List<String> imageIds,
  ) async => _confirmed(
    await _run<bool>(
      documentNodeMutationGalleryAddImages,
      'GalleryAddImages',
      Variables$Mutation$GalleryAddImages(
        input: Input$GalleryAddInput(
          gallery_id: galleryId,
          image_ids: imageIds,
        ),
      ).toJson(),
      (Map<String, dynamic> d) => d['addGalleryImages'] == true,
      mutation: true,
    ),
    'The server did not add them',
  );

  /// Removes [imageIds] from gallery [galleryId] (the images stay in the
  /// library).
  Future<Result<bool>> removeGalleryImages(
    String galleryId,
    List<String> imageIds,
  ) async => _confirmed(
    await _run<bool>(
      documentNodeMutationGalleryRemoveImages,
      'GalleryRemoveImages',
      Variables$Mutation$GalleryRemoveImages(
        input: Input$GalleryRemoveInput(
          gallery_id: galleryId,
          image_ids: imageIds,
        ),
      ).toJson(),
      (Map<String, dynamic> d) => d['removeGalleryImages'] == true,
      mutation: true,
    ),
    'The server did not remove them',
  );

  /// Makes image [imageId] the cover of gallery [galleryId].
  Future<Result<bool>> setGalleryCover(
    String galleryId,
    String imageId,
  ) async => _confirmed(
    await _run<bool>(
      documentNodeMutationGallerySetCover,
      'GallerySetCover',
      Variables$Mutation$GallerySetCover(
        input: Input$GallerySetCoverInput(
          gallery_id: galleryId,
          cover_image_id: imageId,
        ),
      ).toJson(),
      (Map<String, dynamic> d) => d['setGalleryCover'] == true,
      mutation: true,
    ),
    'The server did not set the cover',
  );

  /// Goes back to the server's default cover of gallery [galleryId].
  Future<Result<bool>> resetGalleryCover(String galleryId) async => _confirmed(
    await _run<bool>(
      documentNodeMutationGalleryResetCover,
      'GalleryResetCover',
      Variables$Mutation$GalleryResetCover(
        input: Input$GalleryResetCoverInput(gallery_id: galleryId),
      ).toJson(),
      (Map<String, dynamic> d) => d['resetGalleryCover'] == true,
      mutation: true,
    ),
    'The server did not reset the cover',
  );

  /// Creates a chapter of gallery [galleryId].
  Future<Result<ChapterRecord>> createChapter(
    String galleryId, {
    required String title,
    required int imageIndex,
  }) => _run<ChapterRecord>(
    documentNodeMutationGalleryChapterCreate,
    'GalleryChapterCreate',
    Variables$Mutation$GalleryChapterCreate(
      input: Input$GalleryChapterCreateInput(
        gallery_id: galleryId,
        title: title,
        image_index: imageIndex,
      ),
    ).toJson(),
    (Map<String, dynamic> d) => _chapter(
      Mutation$GalleryChapterCreate.fromJson(d).galleryChapterCreate,
    ),
    mutation: true,
  );

  /// Changes chapter [id].
  Future<Result<ChapterRecord>> updateChapter(
    String id, {
    required String title,
    required int imageIndex,
  }) => _run<ChapterRecord>(
    documentNodeMutationGalleryChapterUpdate,
    'GalleryChapterUpdate',
    Variables$Mutation$GalleryChapterUpdate(
      input: Input$GalleryChapterUpdateInput(
        id: id,
        title: title,
        image_index: imageIndex,
      ),
    ).toJson(),
    (Map<String, dynamic> d) => _chapter(
      Mutation$GalleryChapterUpdate.fromJson(d).galleryChapterUpdate,
    ),
    mutation: true,
  );

  /// Deletes chapter [id] (the images stay).
  Future<Result<bool>> destroyChapter(String id) async => _confirmed(
    await _run<bool>(
      documentNodeMutationGalleryChapterDestroy,
      'GalleryChapterDestroy',
      Variables$Mutation$GalleryChapterDestroy(id: id).toJson(),
      (Map<String, dynamic> d) => d['galleryChapterDestroy'] == true,
      mutation: true,
    ),
    'The server did not delete it',
  );

  static ChapterRecord _chapter(Fragment$ChapterEdit? c) {
    if (c == null) throw const FormatException('The server returned nothing');
    return ChapterRecord(id: c.id, title: c.title, imageIndex: c.image_index);
  }

  // ------------------------------------------------------------ group

  /// Scenes and sub-groups of group [id] in their order; `Ok(null)` when
  /// the group is gone.
  Future<Result<GroupOrderRecord?>> groupOrder(
    String id,
  ) => _run<GroupOrderRecord?>(
    documentNodeQueryGroupOrder,
    'GroupOrder',
    Variables$Query$GroupOrder(id: id).toJson(),
    (Map<String, dynamic> d) {
      final Query$GroupOrder$findGroup? g = Query$GroupOrder.fromJson(d)
          .findGroup;
      if (g == null) return null;
      final List<GroupSceneRecord> scenes = <GroupSceneRecord>[
        for (final Query$GroupOrder$findGroup$scenes s in g.scenes)
          GroupSceneRecord(
            id: s.id,
            title: displayTitleFrom(s.title, s.files.map((f) => f.basename)),
            date: s.date,
            screenshotPath: s.paths.screenshot,
            sceneIndex: s.groups
                .where((x) => x.group.id == g.id)
                .firstOrNull
                ?.scene_index,
            groups: <String, int?>{
              for (final x in s.groups) x.group.id: x.scene_index,
            },
          ),
      ]..sort(compareGroupScenes);
      return GroupOrderRecord(
        id: g.id,
        name: g.name,
        scenes: scenes,
        subGroups: <SubGroupRecord>[
          for (final Query$GroupOrder$findGroup$sub_groups x in g.sub_groups)
            SubGroupRecord(
              id: x.group.id,
              name: x.group.name,
              description: x.description,
            ),
        ],
      );
    },
  );

  /// Group order: by scene number, those without one last, then by title.
  static int compareGroupScenes(GroupSceneRecord a, GroupSceneRecord b) {
    final int? x = a.sceneIndex;
    final int? y = b.sceneIndex;
    if (x != y) {
      if (x == null) return 1;
      if (y == null) return -1;
      return x.compareTo(y);
    }
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  }

  /// Writes the groups of several scenes at once (`scenesUpdate`): each
  /// entry is a scene id and its full group list (group id → scene
  /// number), so the scene keeps its other groups. `Ok` with the ids the
  /// server answered with.
  Future<Result<List<String>>> setSceneGroups(
    Map<String, Map<String, int?>> scenes,
  ) {
    final List<Map<String, dynamic>> input;
    try {
      input = <Map<String, dynamic>>[
        for (final MapEntry<String, Map<String, int?>> e in scenes.entries)
          Input$SceneUpdateInput(
            id: e.key,
            groups: <Input$SceneGroupInput>[
              for (final MapEntry<String, int?> g in e.value.entries)
                Input$SceneGroupInput(group_id: g.key, scene_index: g.value),
            ],
          ).toJson(),
      ];
    } catch (e) {
      return _bad<List<String>>('Bad scene order: $e');
    }
    return _run<List<String>>(
      documentNodeMutationGroupScenesUpdate,
      'GroupScenesUpdate',
      <String, dynamic>{'input': input},
      (Map<String, dynamic> d) => <String>[
        for (final Mutation$GroupScenesUpdate$scenesUpdate? s
            in Mutation$GroupScenesUpdate.fromJson(d).scenesUpdate ??
                const <Mutation$GroupScenesUpdate$scenesUpdate?>[])
          ?s?.id,
      ],
      mutation: true,
    );
  }

  /// Moves [subGroupIds] (in this order) before or [after] sub-group
  /// [insertAtId] of group [groupId].
  Future<Result<bool>> reorderSubGroups(
    String groupId, {
    required List<String> subGroupIds,
    required String insertAtId,
    bool after = true,
  }) async => _confirmed(
    await _run<bool>(
      documentNodeMutationGroupReorderSubGroups,
      'GroupReorderSubGroups',
      Variables$Mutation$GroupReorderSubGroups(
        input: Input$ReorderSubGroupsInput(
          group_id: groupId,
          sub_group_ids: subGroupIds,
          insert_at_id: insertAtId,
          insert_after: after,
        ),
      ).toJson(),
      (Map<String, dynamic> d) => d['reorderSubGroups'] == true,
      mutation: true,
    ),
    'The server did not reorder them',
  );

  // ------------------------------------------------------------ plumbing

  static Result<bool> _confirmed(Result<bool> r, String message) {
    if (r case Ok<bool>(value: false)) {
      return Err<bool>(UnknownFailure(message));
    }
    return r;
  }

  static Future<Result<T>> _bad<T>(String message) =>
      Future<Result<T>>.value(Err<T>(GraphQLValidationFailure(message)));

  Future<Result<T>> _run<T>(
    DocumentNode document,
    String operationName,
    Map<String, dynamic> variables,
    T Function(Map<String, dynamic> data) map, {
    bool mutation = false,
  }) => runRawOperation<T>(
    client: _client,
    log: log,
    document: document,
    operationName: operationName,
    variables: variables,
    mutation: mutation,
    map: map,
  );
}

class _IdsOp {
  const _IdsOp(this.doc, this.name, this.filterVariable, this.root, this.list);

  final DocumentNode doc;
  final String name;
  final String filterVariable;
  final String root;
  final String list;
}
