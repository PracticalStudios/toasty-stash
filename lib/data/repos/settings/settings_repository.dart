import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/auth.graphql.dart';
import '../../graphql/__generated/operations/settings/settings.graphql.dart';
import '../../graphql/__generated/schema/types/config.graphql.dart';
import '../../graphql/__generated/schema/types/stash-box.graphql.dart';
import '../../graphql/query_runner.dart';
import '../../models/settings/server_settings.dart';

/// Server settings reads and `configure*` writes (P5.1; rows H1, H12, A12).
///
/// Generated GraphQL types stay inside this file. Writes are plain calls;
/// callers route them through `ServerSession.mutate` so they are blocked
/// while offline (O10).
class SettingsRepository {
  SettingsRepository(this._client, {this.log});

  final GraphQLClient _client;

  /// Session logger (E21).
  final RedactingLogger? log;

  /// Full non-secret configuration.
  Future<Result<ServerSettings>> load() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$SettingsConfiguration(
          Options$Query$SettingsConfiguration(
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$SettingsConfiguration q) =>
        ServerSettings.fromConfigurationJson(q.configuration.toJson()),
    mapPartial: (Map<String, dynamic> raw) => raw['configuration'] is Map
        ? ServerSettings.fromConfigurationJson(
            Map<String, dynamic>.from(raw['configuration'] as Map),
          )
        : null,
  );

  /// The server's login name; empty when the server has no login.
  Future<Result<String>> loginName() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$SettingsSecurity(
          Options$Query$SettingsSecurity(
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$SettingsSecurity q) => q.configuration.general.username,
  );

  Future<Result<DlnaRuntimeStatus>> dlnaStatus() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$SettingsDlnaStatus(
          Options$Query$SettingsDlnaStatus(
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$SettingsDlnaStatus q) => DlnaRuntimeStatus(
      running: q.dlnaStatus.running,
      until: q.dlnaStatus.until,
      recentIps: q.dlnaStatus.recentIPAddresses,
      allowedIps: <DlnaAllowedIp>[
        for (final Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses a
            in q.dlnaStatus.allowedIPAddresses)
          DlnaAllowedIp(a.ipAddress, a.until),
      ],
    ),
  );

  /// Lists the folders under [path] on the server (root when null).
  Future<Result<DirectoryListing>> directory(String? path) => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$SettingsDirectory(
          Options$Query$SettingsDirectory(
            variables: Variables$Query$SettingsDirectory(path: path),
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$SettingsDirectory q) => DirectoryListing(
      path: q.directory.path,
      parent: q.directory.parent,
      directories: q.directory.directories,
    ),
  );

  /// Checks stash-box credentials. When [apiKey] is null the saved key of
  /// the entry at [keepKeyOf] is used.
  Future<Result<StashBoxValidation>> validateStashBox(
    StashBoxEntry entry, {
    String? apiKey,
    int? keepKeyOf,
  }) async {
    String? key = apiKey;
    if (key == null && keepKeyOf != null) {
      final Result<List<_StashBoxWithKey>> keys = await _stashBoxKeys();
      if (keys case Err<List<_StashBoxWithKey>>(:final failure)) {
        return Err(failure);
      }
      final List<_StashBoxWithKey> list = keys.valueOrNull!;
      if (keepKeyOf < 0 || keepKeyOf >= list.length) {
        return const Err(StaleEditFailure());
      }
      key = list[keepKeyOf].apiKey;
    }
    return runTypedOperation(
      log: log,
      send: (FetchPolicy fetch, ErrorPolicy errors) =>
          _client.query$SettingsValidateStashBox(
            Options$Query$SettingsValidateStashBox(
              variables: Variables$Query$SettingsValidateStashBox(
                input: Input$StashBoxInput(
                  endpoint: entry.endpoint,
                  api_key: key ?? '',
                  name: entry.name,
                  max_requests_per_minute: entry.maxRequestsPerMinute,
                ),
              ),
              fetchPolicy: fetch,
              errorPolicy: errors,
            ),
          ),
      map: (Query$SettingsValidateStashBox q) => StashBoxValidation(
        valid: q.validateStashBoxCredentials.valid,
        status: q.validateStashBoxCredentials.status,
      ),
    );
  }

  /// Writes [fields] (dot path -> JSON value) with the mutation for
  /// [target]. `ui` fields are written one key at a time.
  Future<Result<void>> apply(
    SettingTarget target,
    Map<String, Object?> fields,
  ) async {
    if (fields.isEmpty) return const Ok<void>(null);
    if (target == SettingTarget.ui) {
      for (final MapEntry<String, Object?> e in fields.entries) {
        final Result<void> r = await _configureUiSetting(e.key, e.value);
        if (r is Err<void>) return r;
      }
      return const Ok<void>(null);
    }
    final Map<String, dynamic> input = nestFields(fields);
    return switch (target) {
      SettingTarget.general => _voidOp(
        (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$SettingsConfigureGeneral(
              Options$Mutation$SettingsConfigureGeneral(
                variables: Variables$Mutation$SettingsConfigureGeneral(
                  input: Input$ConfigGeneralInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
      ),
      SettingTarget.interface => _voidOp(
        (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$SettingsConfigureInterface(
              Options$Mutation$SettingsConfigureInterface(
                variables: Variables$Mutation$SettingsConfigureInterface(
                  input: Input$ConfigInterfaceInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
      ),
      SettingTarget.dlna => _voidOp(
        (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$SettingsConfigureDlna(
              Options$Mutation$SettingsConfigureDlna(
                variables: Variables$Mutation$SettingsConfigureDlna(
                  input: Input$ConfigDLNAInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
      ),
      SettingTarget.scraping => _voidOp(
        (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$SettingsConfigureScraping(
              Options$Mutation$SettingsConfigureScraping(
                variables: Variables$Mutation$SettingsConfigureScraping(
                  input: Input$ConfigScrapingInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
      ),
      SettingTarget.defaults => _voidOp(
        (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$SettingsConfigureDefaults(
              Options$Mutation$SettingsConfigureDefaults(
                variables: Variables$Mutation$SettingsConfigureDefaults(
                  input: Input$ConfigDefaultSettingsInput.fromJson(input),
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
      ),
      SettingTarget.ui => throw StateError('handled above'),
    };
  }

  /// Sets (or, with both empty, removes) the server login.
  Future<Result<void>> setCredentials({
    required String username,
    required String password,
  }) => apply(SettingTarget.general, <String, Object?>{
    'username': username,
    'password': password,
  });

  /// Generates a new server API key (returned) or clears it ([clear]).
  Future<Result<String>> generateApiKey({required bool clear}) =>
      runTypedOperation(
        log: log,
        send: (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$GenerateApiKey(
              Options$Mutation$GenerateApiKey(
                variables: Variables$Mutation$GenerateApiKey(clear: clear),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
        map: (Mutation$GenerateApiKey m) => m.generateAPIKey,
      );

  /// Replaces the stash-box list. Keys of kept entries are read from the
  /// server just before the write and never leave this call.
  Future<Result<void>> saveStashBoxes(List<StashBoxEdit> edits) async {
    List<_StashBoxWithKey> current = const <_StashBoxWithKey>[];
    if (edits.any((StashBoxEdit e) => e.apiKey == null)) {
      final Result<List<_StashBoxWithKey>> keys = await _stashBoxKeys();
      if (keys case Err<List<_StashBoxWithKey>>(:final failure)) {
        return Err(failure);
      }
      current = keys.valueOrNull!;
    }
    final List<Map<String, Object?>> boxes = <Map<String, Object?>>[];
    for (final StashBoxEdit e in edits) {
      String? key = e.apiKey;
      if (key == null) {
        final int at = e.keepKeyOf!;
        if (at < 0 || at >= current.length) {
          return const Err(StaleEditFailure());
        }
        key = current[at].apiKey;
      }
      boxes.add(<String, Object?>{
        'endpoint': e.entry.endpoint,
        'api_key': key,
        'name': e.entry.name,
        'max_requests_per_minute': e.entry.maxRequestsPerMinute,
      });
    }
    return apply(SettingTarget.general, <String, Object?>{'stashBoxes': boxes});
  }

  Future<Result<List<_StashBoxWithKey>>> _stashBoxKeys() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$SettingsStashBoxKeys(
          Options$Query$SettingsStashBoxKeys(
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$SettingsStashBoxKeys q) => <_StashBoxWithKey>[
      for (final Query$SettingsStashBoxKeys$configuration$general$stashBoxes b
          in q.configuration.general.stashBoxes)
        _StashBoxWithKey(b.api_key),
    ],
  );

  Future<Result<void>> _configureUiSetting(String key, Object? value) =>
      _voidOp(
        (FetchPolicy fetch, ErrorPolicy errors) =>
            _client.mutate$SettingsConfigureUiSetting(
              Options$Mutation$SettingsConfigureUiSetting(
                variables: Variables$Mutation$SettingsConfigureUiSetting(
                  key: key,
                  value: value,
                ),
                fetchPolicy: fetch,
                errorPolicy: errors,
              ),
            ),
      );

  Future<Result<void>> _voidOp<T>(
    Future<QueryResult<T>> Function(FetchPolicy, ErrorPolicy) send,
  ) => runTypedOperation<T, void>(log: log, send: send, map: (T _) {});

  /// `{'a.b': 1, 'c': 2}` -> `{'a': {'b': 1}, 'c': 2}`.
  static Map<String, dynamic> nestFields(Map<String, Object?> fields) {
    final Map<String, dynamic> out = <String, dynamic>{};
    for (final MapEntry<String, Object?> e in fields.entries) {
      final List<String> parts = e.key.split('.');
      Map<String, dynamic> node = out;
      for (final String part in parts.take(parts.length - 1)) {
        node = (node[part] ??= <String, dynamic>{}) as Map<String, dynamic>;
      }
      node[parts.last] = e.value;
    }
    return out;
  }
}

class _StashBoxWithKey {
  const _StashBoxWithKey(this.apiKey);
  final String apiKey;
}
