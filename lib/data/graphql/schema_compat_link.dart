import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import 'schema_compat.dart';
import 'schema_probe.dart';

/// Browse entity of a `find*` root field, as used in sort keys
/// (`scene:resolution`).
const Map<String, String> _findFieldEntity = <String, String>{
  'findScenes': 'scene',
  'findImages': 'image',
  'findGalleries': 'gallery',
  'findPerformers': 'performer',
  'findStudios': 'studio',
  'findTags': 'tag',
  'findGroups': 'group',
  'findSceneMarkers': 'sceneMarker',
};

final RegExp _invalidSort = RegExp(r'invalid sort:\s*(\S+)');

/// Link that adapts every operation to the connected server's schema (D31,
/// COMPAT-RANGE §3.3). It waits for the session's schema probe, then:
///
/// * sends the document with the fields/arguments the server lacks pruned
///   and the variables without unknown input or filter keys;
/// * fills the pruned keys back into the answer ([SchemaCompat.fill]);
/// * on an "invalid sort: KEY" answer, remembers the key for the session
///   and retries once with the entity's fallback sort ([fallbackSorts];
///   no sort at all, the server's own order, when there is none or it was
///   refused too). The probe records which sort was used instead, so the
///   UI can show it ([SchemaProbe.sortUsedInstead]);
/// * sends a key already refused this session as that fallback straight
///   away, so a list kept on a refused key costs one request, not two.
///
/// Requests carrying [SchemaCompatBypass] (the probe itself) pass through.
/// When the probe cannot run the request is sent unchanged.
class SchemaCompatLink extends Link {
  SchemaCompatLink(
    this.probe, {
    RedactingLogger? log,
    this.fallbackSorts = const <String, String>{},
  }) : _log = log ?? logger;

  final SchemaProbe probe;
  final RedactingLogger _log;

  /// Sort key sent in place of a refused one, per entity (`scene` ->
  /// `date`). Direction and random seed are kept.
  final Map<String, String> fallbackSorts;

  @override
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    if (request.context.entry<SchemaCompatBypass>() != null) {
      yield* forward!(request);
      return;
    }
    final SchemaCompat? compat =
        (await probe.ensure()).valueOrNull?.compat;
    PreparedDocument? prepared;
    final String? entity = _findEntity(request.operation.document);
    Map<String, dynamic> variables = request.variables;
    if (entity != null) {
      final String? sent = _sortKey(variables);
      if (sent != null && probe.isSortRefused(entity, _baseKey(sent))) {
        variables =
            _replaceSort(
              variables,
              probe.sortUsedInstead(entity, _baseKey(sent)),
            ) ??
            variables;
      }
    }
    Request outgoing = identical(variables, request.variables)
        ? request
        : Request(
            operation: request.operation,
            variables: variables,
            context: request.context,
          );
    if (compat != null) {
      final Map<String, dynamic> base = variables;
      prepared = compat.prepare(request.operation.document);
      final List<String> droppedKeys = <String>[];
      variables = compat.pruneVariables(
        prepared,
        base,
        onDrop: droppedKeys.add,
      );
      if (prepared.dropped.isNotEmpty || droppedKeys.isNotEmpty) {
        _log.debug(
          'Schema compat ${request.operation.operationName}: '
          'pruned ${prepared.dropped.join(', ')}'
          '${droppedKeys.isEmpty ? '' : '; dropped keys ${droppedKeys.join(', ')}'}',
        );
      }
      outgoing = _rebuild(request, prepared, variables);
    }

    await for (final Response response in forward!(outgoing)) {
      final (String, String)? refused = _refusedSort(response);
      final String? instead = refused == null
          ? null
          : _fallbackFor(refused.$1, refused.$2);
      final Map<String, dynamic>? retryVariables = refused == null
          ? null
          : _replaceSort(variables, instead);
      if (refused != null && retryVariables != null) {
        probe.markInvalidSort(refused.$1, refused.$2, usedInstead: instead);
        final Request retry = prepared == null
            ? Request(
                operation: request.operation,
                variables: retryVariables,
                context: request.context,
              )
            : _rebuild(request, prepared, retryVariables);
        yield* forward(retry).map(
          (Response r) => _filled(compat, prepared, r),
        );
        return;
      }
      yield _filled(compat, prepared, response);
    }
  }

  static Request _rebuild(
    Request request,
    PreparedDocument prepared,
    Map<String, dynamic> variables,
  ) {
    if (!prepared.changed && identical(variables, request.variables)) {
      return request;
    }
    return Request(
      operation: Operation(
        document: prepared.document,
        operationName: request.operation.operationName,
      ),
      variables: variables,
      context: request.context,
    );
  }

  static Response _filled(
    SchemaCompat? compat,
    PreparedDocument? prepared,
    Response r,
  ) {
    if (compat == null || prepared == null || !prepared.needsFill) return r;
    return Response(
      errors: r.errors,
      data: compat.fill(prepared, r.data),
      context: r.context,
      response: r.response,
    );
  }

  /// The fallback sort key for [entity] when [refused] was refused, or
  /// null (send no sort) when there is none or it was refused too.
  String? _fallbackFor(String entity, String refused) {
    final String? f = fallbackSorts[entity];
    if (f == null || f == refused || probe.isSortRefused(entity, f)) {
      return null;
    }
    return f;
  }

  /// Browse entity of the operation's first root field, when it is a
  /// `find*` list field.
  static String? _findEntity(DocumentNode document) {
    for (final DefinitionNode d in document.definitions) {
      if (d is! OperationDefinitionNode) continue;
      for (final SelectionNode s in d.selectionSet.selections) {
        if (s is FieldNode) return _findFieldEntity[s.name.value];
      }
    }
    return null;
  }

  /// The sort key carried by a top-level find filter variable, if any.
  static String? _sortKey(Map<String, dynamic> variables) {
    for (final Object? v in variables.values) {
      if (v is Map && v['sort'] is String) return v['sort'] as String;
    }
    return null;
  }

  /// Sort keys as the probe records them (`random_<seed>` -> `random`).
  static String _baseKey(String key) =>
      key.startsWith('random_') ? 'random' : key;

  /// `(entity, key)` of an "invalid sort" error on a `find*` field.
  static (String, String)? _refusedSort(Response r) {
    for (final GraphQLError e in r.errors ?? const <GraphQLError>[]) {
      final RegExpMatch? m = _invalidSort.firstMatch(e.message);
      if (m == null) continue;
      final Object? root = (e.path == null || e.path!.isEmpty)
          ? null
          : e.path!.first;
      final String? entity = _findFieldEntity[root];
      if (entity == null) continue;
      return (entity, _baseKey(m.group(1)!));
    }
    return null;
  }

  /// [variables] with the `sort` of every top-level find filter set to
  /// [key] (removed when null), or null when no variable carries a sort.
  static Map<String, dynamic>? _replaceSort(
    Map<String, dynamic> variables,
    String? key,
  ) {
    bool found = false;
    final Map<String, dynamic> out = <String, dynamic>{
      for (final MapEntry<String, dynamic> e in variables.entries)
        e.key: e.value is Map && (e.value as Map).containsKey('sort')
            ? () {
                found = true;
                return <String, dynamic>{
                  for (final MapEntry<Object?, Object?> f
                      in (e.value as Map).entries)
                    if (f.key != 'sort') f.key as String: f.value,
                  'sort': ?key,
                };
              }()
            : e.value,
    };
    return found ? out : null;
  }
}
