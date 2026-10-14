import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/edit/merge.graphql.dart';
import '../../graphql/__generated/schema/types/performer.graphql.dart';
import '../../graphql/__generated/schema/types/scene.graphql.dart';
import '../../graphql/__generated/schema/types/tag.graphql.dart';
import 'edit_repository.dart';
import 'entity_repository.dart';

/// Kinds the schema can merge: tags (`tagsMerge`), performers
/// (`performerMerge`, v0.31.0+) and scenes (`sceneMerge`). Studios,
/// groups, galleries, images and markers have no merge.
bool mergeSupportedKind(EditEntity kind) =>
    kind == EditEntity.tag ||
    kind == EditEntity.performer ||
    kind == EditEntity.scene;

/// The root mutation field that merges [kind]; null when none.
String? mergeMutationOf(EditEntity kind) => switch (kind) {
  EditEntity.tag => 'tagsMerge',
  EditEntity.performer => 'performerMerge',
  EditEntity.scene => 'sceneMerge',
  _ => null,
};

/// The merge input type of [kind] (for its `values` capability check).
String? mergeInputTypeOf(EditEntity kind) => switch (kind) {
  EditEntity.tag => 'TagsMergeInput',
  EditEntity.performer => 'PerformerMergeInput',
  EditEntity.scene => 'SceneMergeInput',
  _ => null,
};

/// One merge: [sources] are folded into [destination] and deleted by the
/// server in a single transaction (it either all happens or none of it).
class MergeRequest {
  const MergeRequest({
    required this.kind,
    required this.sources,
    required this.destination,
    this.values,
    this.playHistory = true,
    this.oHistory = true,
  });

  final EditEntity kind;
  final List<String> sources;
  final String destination;

  /// Update input fields (without `id`) that override the destination's
  /// values; null or empty for none.
  final Map<String, Object?>? values;

  /// Scenes: add the sources' play and O history to the destination.
  final bool playHistory;
  final bool oHistory;
}

/// Merge writes (P3.4, D5 / D14 / D17). Inputs are checked against the
/// generated input classes before anything is sent. Callers send it
/// through `session.mutate` (offline block, late-response drop).
class MergeRepository {
  MergeRepository(this._client, this._edits, {this.log});

  final GraphQLClient _client;
  final EditRepository _edits;
  final RedactingLogger? log;

  /// The edit fields of those [ids] that exist (preview, and the read-back
  /// after a merge). One request for all; when the server refuses because
  /// an id is gone (`findTags(ids:)` answers "tag with id N not found"
  /// instead of leaving it out), each id is read on its own (the caller
  /// bounds [ids]).
  Future<Result<List<EditSnapshot>>> loadExisting(
    EditEntity kind,
    List<String> ids,
  ) async {
    final Result<List<EditSnapshot>> all = await _edits.loadMany(kind, ids);
    if (all
        case Err<List<EditSnapshot>>(
          failure: GraphQLValidationFailure(:final String message),
        )
        when _notFound.hasMatch(message)) {
      final List<EditSnapshot> found = <EditSnapshot>[];
      for (final String id in ids) {
        switch (await _edits.load(kind, id)) {
          case Ok<EditSnapshot?>(:final EditSnapshot? value):
            if (value != null) found.add(value);
          case Err<EditSnapshot?>(:final Failure failure):
            return Err<List<EditSnapshot>>(failure);
        }
      }
      return Ok<List<EditSnapshot>>(found);
    }
    return all;
  }

  static final RegExp _notFound = RegExp(r'with id \S+ not found');

  /// Runs [r] and returns the destination's id as the server answered.
  Future<Result<String>> merge(MergeRequest r) {
    final Map<String, Object?>? values = r.values == null || r.values!.isEmpty
        ? null
        : <String, Object?>{...r.values!, 'id': r.destination};
    final Map<String, dynamic> base = <String, dynamic>{
      'source': r.sources,
      'destination': r.destination,
      'values': ?values,
    };
    final DocumentNode doc;
    final String name;
    final Map<String, dynamic> vars;
    final String? Function(Map<String, dynamic>) read;
    try {
      switch (r.kind) {
        case EditEntity.tag:
          doc = documentNodeMutationMergeTags;
          name = 'MergeTags';
          vars = <String, dynamic>{
            'input': Input$TagsMergeInput.fromJson(base).toJson(),
          };
          read = (Map<String, dynamic> d) =>
              Mutation$MergeTags.fromJson(d).tagsMerge?.id;
        case EditEntity.performer:
          doc = documentNodeMutationMergePerformers;
          name = 'MergePerformers';
          vars = <String, dynamic>{
            'input': Input$PerformerMergeInput.fromJson(base).toJson(),
          };
          read = (Map<String, dynamic> d) =>
              Mutation$MergePerformers.fromJson(d).performerMerge.id;
        case EditEntity.scene:
          doc = documentNodeMutationMergeScenes;
          name = 'MergeScenes';
          vars = <String, dynamic>{
            'input': Input$SceneMergeInput.fromJson(<String, dynamic>{
              ...base,
              'play_history': r.playHistory,
              'o_history': r.oHistory,
            }).toJson(),
          };
          read = (Map<String, dynamic> d) =>
              Mutation$MergeScenes.fromJson(d).sceneMerge?.id;
        case EditEntity.studio:
        case EditEntity.group:
        case EditEntity.gallery:
        case EditEntity.image:
        case EditEntity.marker:
          return Future<Result<String>>.value(
            Err<String>(
              CapabilityMissingFailure('${r.kind.name} cannot be merged'),
            ),
          );
      }
    } catch (e) {
      return Future<Result<String>>.value(
        Err<String>(GraphQLValidationFailure('Bad merge input: $e')),
      );
    }
    return runRawOperation<String?>(
      client: _client,
      log: log,
      document: doc,
      operationName: name,
      variables: vars,
      mutation: true,
      map: read,
    ).then(
      (Result<String?> res) => switch (res) {
        Ok<String?>(:final String? value) =>
          value == null
              ? const Err<String>(UnknownFailure('The server did not merge'))
              : Ok<String>(value),
        Err<String?>(:final Failure failure) => Err<String>(failure),
      },
    );
  }
}
