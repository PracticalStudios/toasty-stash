import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/edit/bulk.graphql.dart';
import '../../graphql/__generated/operations/edit/edit.graphql.dart';
import '../../graphql/__generated/schema/types/gallery.graphql.dart';
import '../../graphql/__generated/schema/types/group.graphql.dart';
import '../../graphql/__generated/schema/types/image.graphql.dart';
import '../../graphql/__generated/schema/types/performer.graphql.dart';
import '../../graphql/__generated/schema/types/scene-marker.graphql.dart';
import '../../graphql/__generated/schema/types/scene.graphql.dart';
import '../../graphql/__generated/schema/types/studio.graphql.dart';
import '../../graphql/__generated/schema/types/tag.graphql.dart';
import '../../graphql/scalars.dart';
import '../../models/edit/edit_snapshot.dart';
import '../../models/entities/entity_common.dart' show displayTitleFrom;
import 'entity_repositories.dart' show SceneMarkerRepository;
import 'entity_repository.dart';

export '../../models/edit/edit_snapshot.dart';

part 'edit_repository_mappers.dart';

/// Reads and writes of the single-item editors (P3.2 / P3.3 / P3.5): the
/// edit form of one item, its full update, create and delete, and the
/// server settings the delete confirmation and the pickers follow.
///
/// Inputs arrive as plain maps in the server's input shape and are checked
/// against the generated input classes before anything is sent; a map the
/// schema would reject becomes [GraphQLValidationFailure] without a
/// request. Callers send writes through `session.mutate` (offline block,
/// late-response drop).
class EditRepository {
  EditRepository(this._client, {this.log});

  final GraphQLClient _client;
  final RedactingLogger? log;

  // ------------------------------------------------------------ reads

  /// The editable fields of [kind] [id]; `Ok(null)` when no such item.
  Future<Result<EditSnapshot?>> load(EditEntity kind, String id) async {
    final _Ops ops = _ops[kind]!;
    final Result<EditSnapshot?> r = await _run<EditSnapshot?>(
      ops.find,
      ops.findName,
      kind == EditEntity.marker
          ? <String, dynamic>{
              'ids': <String>[id],
            }
          : <String, dynamic>{'id': id},
      ops.readFind,
    );
    if (r
        case Err<EditSnapshot?>(
          failure: GraphQLValidationFailure(:final String message),
        )
        when kind == EditEntity.marker &&
            SceneMarkerRepository.markerNotFound.hasMatch(message)) {
      return const Ok<EditSnapshot?>(null);
    }
    return r;
  }

  /// The editable fields of several [kind] items at once (what a bulk edit
  /// may change, so one undo can put it back). Items that no longer exist
  /// are left out. [ids] must be bounded by the caller: one request,
  /// O(ids) snapshots.
  Future<Result<List<EditSnapshot>>> loadMany(
    EditEntity kind,
    List<String> ids,
  ) {
    if (ids.isEmpty) {
      return Future<Result<List<EditSnapshot>>>.value(
        const Ok<List<EditSnapshot>>(<EditSnapshot>[]),
      );
    }
    final (
      DocumentNode doc,
      String name,
      List<EditSnapshot> Function(Map<String, dynamic>) read,
    ) = switch (kind) {
      EditEntity.scene => (
        documentNodeQueryBulkEditScenes,
        'BulkEditScenes',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$SceneEdit s
              in Query$BulkEditScenes.fromJson(d).findScenes.scenes)
            _scene(s),
        ],
      ),
      EditEntity.image => (
        documentNodeQueryBulkEditImages,
        'BulkEditImages',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$ImageEdit s
              in Query$BulkEditImages.fromJson(d).findImages.images)
            _image(s),
        ],
      ),
      EditEntity.gallery => (
        documentNodeQueryBulkEditGalleries,
        'BulkEditGalleries',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$GalleryEdit s
              in Query$BulkEditGalleries.fromJson(d).findGalleries.galleries)
            _gallery(s),
        ],
      ),
      EditEntity.performer => (
        documentNodeQueryBulkEditPerformers,
        'BulkEditPerformers',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$PerformerEdit s
              in Query$BulkEditPerformers.fromJson(
                d,
              ).findPerformers.performers)
            _performer(s),
        ],
      ),
      EditEntity.studio => (
        documentNodeQueryBulkEditStudios,
        'BulkEditStudios',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$StudioEdit s
              in Query$BulkEditStudios.fromJson(d).findStudios.studios)
            _studio(s),
        ],
      ),
      EditEntity.tag => (
        documentNodeQueryBulkEditTags,
        'BulkEditTags',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$TagEdit s
              in Query$BulkEditTags.fromJson(d).findTags.tags)
            _tag(s),
        ],
      ),
      EditEntity.group => (
        documentNodeQueryBulkEditGroups,
        'BulkEditGroups',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$GroupEdit s
              in Query$BulkEditGroups.fromJson(d).findGroups.groups)
            _group(s),
        ],
      ),
      EditEntity.marker => (
        documentNodeQueryEditFindMarker,
        'EditFindMarker',
        (Map<String, dynamic> d) => <EditSnapshot>[
          for (final Fragment$MarkerEdit m
              in Query$EditFindMarker.fromJson(
                d,
              ).findSceneMarkers.scene_markers)
            _marker(m),
        ],
      ),
    };
    return _run<List<EditSnapshot>>(
      doc,
      name,
      kind == EditEntity.marker
          ? <String, dynamic>{'ids': ids}
          : <String, dynamic>{
              'filter': <String, dynamic>{'per_page': ids.length},
              'ids': ids,
            },
      read,
    );
  }

  /// A new marker's scene (name and length); `Ok(null)` when unknown.
  Future<Result<EditMarkerScene?>> markerScene(String sceneId) =>
      _run<EditMarkerScene?>(
        documentNodeQueryEditMarkerScene,
        'EditMarkerScene',
        Variables$Query$EditMarkerScene(id: sceneId).toJson(),
        (Map<String, dynamic> d) {
          final Query$EditMarkerScene$findScene? s = Query$EditMarkerScene
              .fromJson(d)
              .findScene;
          if (s == null) return null;
          return EditMarkerScene(
            id: s.id,
            title: displayTitleFrom(s.title, s.files.map((f) => f.basename)),
            durationSeconds: s.files.isEmpty ? null : s.files.first.duration,
          );
        },
      );

  /// Trash folder, delete switch defaults and picker create rules.
  Future<Result<EditServerSettings>> settings() => _run<EditServerSettings>(
    documentNodeQueryEditServerSettings,
    'EditServerSettings',
    const <String, dynamic>{},
    (Map<String, dynamic> d) {
      final Query$EditServerSettings$configuration c =
          Query$EditServerSettings.fromJson(d).configuration;
      final Query$EditServerSettings$configuration$interface$disableDropdownCreate
      off = c.$interface.disableDropdownCreate;
      return EditServerSettings(
        trashConfigured: (c.general.deleteTrashPath).trim().isNotEmpty,
        deleteFileDefault: c.defaults.deleteFile ?? false,
        deleteGeneratedDefault: c.defaults.deleteGenerated ?? true,
        createDisabled: <EditEntity>{
          if (off.performer) EditEntity.performer,
          if (off.tag) EditEntity.tag,
          if (off.studio) EditEntity.studio,
          if (off.movie) EditEntity.group,
          if (off.gallery) EditEntity.gallery,
        },
      );
    },
  );

  // ------------------------------------------------------------ writes

  /// Sends [input] (update input fields without `id`) for [kind] [id] and
  /// returns what the server stored.
  Future<Result<EditSnapshot>> update(
    EditEntity kind,
    String id,
    Map<String, Object?> input,
  ) {
    final _Ops ops = _ops[kind]!;
    final Map<String, dynamic> vars;
    try {
      vars = ops.updateVariables(<String, dynamic>{...input, 'id': id});
    } catch (e) {
      return Future<Result<EditSnapshot>>.value(
        Err<EditSnapshot>(GraphQLValidationFailure('Bad update input: $e')),
      );
    }
    return _run<EditSnapshot>(
      ops.update,
      ops.updateName,
      vars,
      ops.readUpdate,
      mutation: true,
    );
  }

  /// Creates a [kind] from [input] (create input fields) and returns it as
  /// stored. Scenes and images are not created from the app.
  Future<Result<EditSnapshot>> create(
    EditEntity kind,
    Map<String, Object?> input,
  ) {
    final _Ops ops = _ops[kind]!;
    final DocumentNode? doc = ops.create;
    if (doc == null) {
      return Future<Result<EditSnapshot>>.value(
        Err<EditSnapshot>(
          CapabilityMissingFailure('${kind.name} cannot be created'),
        ),
      );
    }
    final Map<String, dynamic> vars;
    try {
      vars = ops.createVariables!(<String, dynamic>{...input});
    } catch (e) {
      return Future<Result<EditSnapshot>>.value(
        Err<EditSnapshot>(GraphQLValidationFailure('Bad create input: $e')),
      );
    }
    return _run<EditSnapshot>(
      doc,
      ops.createName!,
      vars,
      ops.readCreate!,
      mutation: true,
    );
  }

  /// Deletes [kind] [id]. [options] apply to scenes, galleries and images
  /// only. `Ok(true)` only when the server confirms the delete; a `false`
  /// answer is a failure.
  Future<Result<bool>> destroy(
    EditEntity kind,
    String id, {
    DeleteOptions options = const DeleteOptions(),
  }) async {
    final (
      DocumentNode doc,
      String name,
      Map<String, dynamic> vars,
      bool Function(Map<String, dynamic>) read,
    ) = switch (kind) {
      EditEntity.scene => (
        documentNodeMutationEditDestroyScene,
        'EditDestroyScene',
        Variables$Mutation$EditDestroyScene(
          input: Input$SceneDestroyInput(
            id: id,
            delete_file: options.deleteFile,
            delete_generated: options.deleteGenerated,
          ),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyScene.fromJson(d).sceneDestroy,
      ),
      EditEntity.image => (
        documentNodeMutationEditDestroyImage,
        'EditDestroyImage',
        Variables$Mutation$EditDestroyImage(
          input: Input$ImageDestroyInput(
            id: id,
            delete_file: options.deleteFile,
            delete_generated: options.deleteGenerated,
          ),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyImage.fromJson(d).imageDestroy,
      ),
      EditEntity.gallery => (
        documentNodeMutationEditDestroyGallery,
        'EditDestroyGallery',
        Variables$Mutation$EditDestroyGallery(
          input: Input$GalleryDestroyInput(
            ids: <String>[id],
            delete_file: options.deleteFile,
            delete_generated: options.deleteGenerated,
          ),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyGallery.fromJson(d).galleryDestroy,
      ),
      EditEntity.performer => (
        documentNodeMutationEditDestroyPerformer,
        'EditDestroyPerformer',
        Variables$Mutation$EditDestroyPerformer(
          input: Input$PerformerDestroyInput(id: id),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyPerformer.fromJson(d).performerDestroy,
      ),
      EditEntity.studio => (
        documentNodeMutationEditDestroyStudio,
        'EditDestroyStudio',
        Variables$Mutation$EditDestroyStudio(
          input: Input$StudioDestroyInput(id: id),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyStudio.fromJson(d).studioDestroy,
      ),
      EditEntity.tag => (
        documentNodeMutationEditDestroyTag,
        'EditDestroyTag',
        Variables$Mutation$EditDestroyTag(
          input: Input$TagDestroyInput(id: id),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyTag.fromJson(d).tagDestroy,
      ),
      EditEntity.group => (
        documentNodeMutationEditDestroyGroup,
        'EditDestroyGroup',
        Variables$Mutation$EditDestroyGroup(
          input: Input$GroupDestroyInput(id: id),
        ).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyGroup.fromJson(d).groupDestroy,
      ),
      EditEntity.marker => (
        documentNodeMutationEditDestroyMarker,
        'EditDestroyMarker',
        Variables$Mutation$EditDestroyMarker(id: id).toJson(),
        (Map<String, dynamic> d) =>
            Mutation$EditDestroyMarker.fromJson(d).sceneMarkerDestroy,
      ),
    };
    final Result<bool> r = await _run<bool>(
      doc,
      name,
      vars,
      read,
      mutation: true,
    );
    if (r case Ok<bool>(value: false)) {
      return const Err<bool>(UnknownFailure('The server did not delete it'));
    }
    return r;
  }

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

  // ------------------------------------------------------------ table

  static final Map<EditEntity, _Ops> _ops = <EditEntity, _Ops>{
    EditEntity.scene: _Ops(
      find: documentNodeQueryEditFindScene,
      findName: 'EditFindScene',
      readFind: (Map<String, dynamic> d) {
        final Fragment$SceneEdit? s = Query$EditFindScene.fromJson(
          d,
        ).findScene;
        return s == null ? null : _scene(s);
      },
      update: documentNodeMutationEditUpdateScene,
      updateName: 'EditUpdateScene',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateScene(
            input: Input$SceneUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) =>
          _scene(_required(Mutation$EditUpdateScene.fromJson(d).sceneUpdate)),
    ),
    EditEntity.performer: _Ops(
      find: documentNodeQueryEditFindPerformer,
      findName: 'EditFindPerformer',
      readFind: (Map<String, dynamic> d) {
        final Fragment$PerformerEdit? p = Query$EditFindPerformer.fromJson(
          d,
        ).findPerformer;
        return p == null ? null : _performer(p);
      },
      update: documentNodeMutationEditUpdatePerformer,
      updateName: 'EditUpdatePerformer',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdatePerformer(
            input: Input$PerformerUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) => _performer(
        _required(Mutation$EditUpdatePerformer.fromJson(d).performerUpdate),
      ),
      create: documentNodeMutationEditCreatePerformer,
      createName: 'EditCreatePerformer',
      createVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditCreatePerformer(
            input: Input$PerformerCreateInput.fromJson(m),
          ).toJson(),
      readCreate: (Map<String, dynamic> d) => _performer(
        _required(Mutation$EditCreatePerformer.fromJson(d).performerCreate),
      ),
    ),
    EditEntity.studio: _Ops(
      find: documentNodeQueryEditFindStudio,
      findName: 'EditFindStudio',
      readFind: (Map<String, dynamic> d) {
        final Fragment$StudioEdit? s = Query$EditFindStudio.fromJson(
          d,
        ).findStudio;
        return s == null ? null : _studio(s);
      },
      update: documentNodeMutationEditUpdateStudio,
      updateName: 'EditUpdateStudio',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateStudio(
            input: Input$StudioUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) => _studio(
        _required(Mutation$EditUpdateStudio.fromJson(d).studioUpdate),
      ),
      create: documentNodeMutationEditCreateStudio,
      createName: 'EditCreateStudio',
      createVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditCreateStudio(
            input: Input$StudioCreateInput.fromJson(m),
          ).toJson(),
      readCreate: (Map<String, dynamic> d) => _studio(
        _required(Mutation$EditCreateStudio.fromJson(d).studioCreate),
      ),
    ),
    EditEntity.tag: _Ops(
      find: documentNodeQueryEditFindTag,
      findName: 'EditFindTag',
      readFind: (Map<String, dynamic> d) {
        final Fragment$TagEdit? t = Query$EditFindTag.fromJson(d).findTag;
        return t == null ? null : _tag(t);
      },
      update: documentNodeMutationEditUpdateTag,
      updateName: 'EditUpdateTag',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateTag(
            input: Input$TagUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) =>
          _tag(_required(Mutation$EditUpdateTag.fromJson(d).tagUpdate)),
      create: documentNodeMutationEditCreateTag,
      createName: 'EditCreateTag',
      createVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditCreateTag(
            input: Input$TagCreateInput.fromJson(m),
          ).toJson(),
      readCreate: (Map<String, dynamic> d) =>
          _tag(_required(Mutation$EditCreateTag.fromJson(d).tagCreate)),
    ),
    EditEntity.group: _Ops(
      find: documentNodeQueryEditFindGroup,
      findName: 'EditFindGroup',
      readFind: (Map<String, dynamic> d) {
        final Fragment$GroupEdit? g = Query$EditFindGroup.fromJson(
          d,
        ).findGroup;
        return g == null ? null : _group(g);
      },
      update: documentNodeMutationEditUpdateGroup,
      updateName: 'EditUpdateGroup',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateGroup(
            input: Input$GroupUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) =>
          _group(_required(Mutation$EditUpdateGroup.fromJson(d).groupUpdate)),
      create: documentNodeMutationEditCreateGroup,
      createName: 'EditCreateGroup',
      createVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditCreateGroup(
            input: Input$GroupCreateInput.fromJson(m),
          ).toJson(),
      readCreate: (Map<String, dynamic> d) =>
          _group(_required(Mutation$EditCreateGroup.fromJson(d).groupCreate)),
    ),
    EditEntity.gallery: _Ops(
      find: documentNodeQueryEditFindGallery,
      findName: 'EditFindGallery',
      readFind: (Map<String, dynamic> d) {
        final Fragment$GalleryEdit? g = Query$EditFindGallery.fromJson(
          d,
        ).findGallery;
        return g == null ? null : _gallery(g);
      },
      update: documentNodeMutationEditUpdateGallery,
      updateName: 'EditUpdateGallery',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateGallery(
            input: Input$GalleryUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) => _gallery(
        _required(Mutation$EditUpdateGallery.fromJson(d).galleryUpdate),
      ),
      create: documentNodeMutationEditCreateGallery,
      createName: 'EditCreateGallery',
      createVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditCreateGallery(
            input: Input$GalleryCreateInput.fromJson(m),
          ).toJson(),
      readCreate: (Map<String, dynamic> d) => _gallery(
        _required(Mutation$EditCreateGallery.fromJson(d).galleryCreate),
      ),
    ),
    EditEntity.image: _Ops(
      find: documentNodeQueryEditFindImage,
      findName: 'EditFindImage',
      readFind: (Map<String, dynamic> d) {
        final Fragment$ImageEdit? i = Query$EditFindImage.fromJson(
          d,
        ).findImage;
        return i == null ? null : _image(i);
      },
      update: documentNodeMutationEditUpdateImage,
      updateName: 'EditUpdateImage',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateImage(
            input: Input$ImageUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) =>
          _image(_required(Mutation$EditUpdateImage.fromJson(d).imageUpdate)),
    ),
    EditEntity.marker: _Ops(
      find: documentNodeQueryEditFindMarker,
      findName: 'EditFindMarker',
      readFind: (Map<String, dynamic> d) {
        final List<Fragment$MarkerEdit> found = Query$EditFindMarker.fromJson(
          d,
        ).findSceneMarkers.scene_markers;
        return found.isEmpty ? null : _marker(found.first);
      },
      update: documentNodeMutationEditUpdateMarker,
      updateName: 'EditUpdateMarker',
      updateVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditUpdateMarker(
            input: Input$SceneMarkerUpdateInput.fromJson(m),
          ).toJson(),
      readUpdate: (Map<String, dynamic> d) => _marker(
        _required(Mutation$EditUpdateMarker.fromJson(d).sceneMarkerUpdate),
      ),
      create: documentNodeMutationEditCreateMarker,
      createName: 'EditCreateMarker',
      createVariables: (Map<String, dynamic> m) =>
          Variables$Mutation$EditCreateMarker(
            input: Input$SceneMarkerCreateInput.fromJson(m),
          ).toJson(),
      readCreate: (Map<String, dynamic> d) => _marker(
        _required(Mutation$EditCreateMarker.fromJson(d).sceneMarkerCreate),
      ),
    ),
  };
}
