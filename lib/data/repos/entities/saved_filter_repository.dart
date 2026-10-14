import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/entities/common.graphql.dart';
import '../../graphql/__generated/operations/settings/settings.graphql.dart'
    show documentNodeMutationSettingsConfigureUiSetting;
import '../../models/entities/saved_filter_record.dart';
import 'entity_mappers.dart';
import 'entity_repository.dart';

/// Server saved filters (B2/B3/B6). Modes are raw `FilterMode` strings
/// (`SCENES`, `GROUPS`, ...). Inputs are plain JSON maps (the Browse domain
/// builds `SaveFilterInput`) sent through unchanged.
///
/// [save] and [destroy] are writes: run them through the session's
/// `mutate` so they are blocked while offline.
class SavedFilterRepository {
  SavedFilterRepository(this._client, {this.log});

  final GraphQLClient _client;

  /// Session logger (E21).
  final RedactingLogger? log;

  /// All saved filters, or only those of [mode].
  Future<Result<List<SavedFilterRecord>>> list({String? mode}) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFindSavedFilters,
        operationName: 'FindSavedFilters',
        variables: <String, dynamic>{'mode': ?mode},
        map: (Map<String, dynamic> d) => <SavedFilterRecord>[
          for (final Object? f in d['findSavedFilters'] as List<dynamic>)
            mapSavedFilter(f! as Map<String, dynamic>),
        ],
      );

  /// One saved filter, or `Ok(null)` when [id] does not exist.
  Future<Result<SavedFilterRecord?>> get(String id) => runRawOperation(
    client: _client,
    log: log,
    document: documentNodeQueryFindSavedFilter,
    operationName: 'FindSavedFilter',
    variables: <String, dynamic>{'id': id},
    map: (Map<String, dynamic> d) {
      final Object? f = d['findSavedFilter'];
      return f == null ? null : mapSavedFilter(f as Map<String, dynamic>);
    },
  );

  /// The server-stored default filter for [mode] (deprecated on the server
  /// in favor of UI config, still answered by v0.31.1), or `Ok(null)`.
  Future<Result<SavedFilterRecord?>> defaultFilter(String mode) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeQueryFindDefaultFilter,
        operationName: 'FindDefaultFilter',
        variables: <String, dynamic>{'mode': mode},
        map: (Map<String, dynamic> d) {
          final Object? f = d['findDefaultFilter'];
          return f == null ? null : mapSavedFilter(f as Map<String, dynamic>);
        },
      );

  /// Makes [value] (a `{mode, find_filter, object_filter, ui_options}`
  /// map) the server's default filter for [mode] (D41.4). Written exactly
  /// as the Stash web UI's saved-filter list does it ("Set as default",
  /// v0.26 and later, v0.30.x and v0.31.1 alike): the UI config setting
  /// `defaultFilters.<view>` through `configureUISetting`, where the view
  /// is the lower-case mode (`scenes`, `scene_markers`, ...). The web UI
  /// and `findDefaultFilter` both read it from there. A write: run it
  /// through the session's `mutate`.
  Future<Result<void>> setDefault(String mode, Map<String, dynamic> value) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeMutationSettingsConfigureUiSetting,
        operationName: 'SettingsConfigureUiSetting',
        variables: <String, dynamic>{
          'key': defaultFilterKey(mode),
          'value': value,
        },
        mutation: true,
        map: (Map<String, dynamic> _) {},
      );

  /// UI config key of [mode]'s default filter (`SCENE_MARKERS` ->
  /// `defaultFilters.scene_markers`), as the web UI names it.
  static String defaultFilterKey(String mode) =>
      'defaultFilters.${mode.toLowerCase()}';

  /// Creates (no `id`) or overwrites (with `id`) a saved filter from a
  /// `SaveFilterInput` JSON map.
  Future<Result<SavedFilterRecord>> save(Map<String, dynamic> input) =>
      runRawOperation(
        client: _client,
        log: log,
        document: documentNodeMutationSaveFilter,
        operationName: 'SaveFilter',
        variables: <String, dynamic>{'input': input},
        mutation: true,
        map: (Map<String, dynamic> d) =>
            mapSavedFilter(d['saveFilter'] as Map<String, dynamic>),
      );

  /// Deletes saved filter [id]; `Ok(true)` when the server confirmed it.
  Future<Result<bool>> destroy(String id) => runRawOperation(
    client: _client,
    log: log,
    document: documentNodeMutationDestroySavedFilter,
    operationName: 'DestroySavedFilter',
    variables: <String, dynamic>{
      'input': <String, dynamic>{'id': id},
    },
    mutation: true,
    map: (Map<String, dynamic> d) =>
        Mutation$DestroySavedFilter.fromJson(d).destroySavedFilter,
  );
}
