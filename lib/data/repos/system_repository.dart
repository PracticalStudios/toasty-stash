import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/system.graphql.dart';
import '../graphql/__generated/schema/types/metadata.graphql.dart';
import '../graphql/query_runner.dart';
import '../models/server_info.dart';

/// Phase-1 system reads (P1.6): `version`, `systemStatus`, `configuration`,
/// `stats`. Generated GraphQL types stay inside this file; callers only see
/// the domain models from `models/server_info.dart`.
class SystemRepository {
  SystemRepository(this._client, {this.log});

  final GraphQLClient _client;

  /// Session logger (E21).
  final RedactingLogger? log;

  Future<Result<ServerVersionInfo>> version() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) => _client.query$Version(
      Options$Query$Version(fetchPolicy: fetch, errorPolicy: errors),
    ),
    map: (Query$Version q) => ServerVersionInfo(
      version: q.version.version,
      hash: q.version.hash,
      buildTime: q.version.build_time,
    ),
  );

  Future<Result<SystemStatusInfo>> systemStatus() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) => _client.query$SystemStatus(
      Options$Query$SystemStatus(fetchPolicy: fetch, errorPolicy: errors),
    ),
    map: (Query$SystemStatus q) => SystemStatusInfo(
      state: _setupState(q.systemStatus.status),
      appSchema: q.systemStatus.appSchema,
      databaseSchema: q.systemStatus.databaseSchema,
      os: q.systemStatus.os,
    ),
  );

  Future<Result<ServerConfigSnapshot>> configuration() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$Configuration(
          Options$Query$Configuration(fetchPolicy: fetch, errorPolicy: errors),
        ),
    map: _mapConfiguration,
    mapPartial: mapConfigurationLenient,
  );

  Future<Result<LibraryStats>> stats() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) => _client.query$Stats(
      Options$Query$Stats(fetchPolicy: fetch, errorPolicy: errors),
    ),
    map: (Query$Stats q) {
      final Query$Stats$stats s = q.stats;
      return LibraryStats(
        sceneCount: s.scene_count,
        scenesSizeBytes: s.scenes_size,
        scenesDurationSeconds: s.scenes_duration,
        imageCount: s.image_count,
        imagesSizeBytes: s.images_size,
        galleryCount: s.gallery_count,
        performerCount: s.performer_count,
        studioCount: s.studio_count,
        groupCount: s.group_count,
        tagCount: s.tag_count,
        totalOCount: s.total_o_count,
        totalPlayDurationSeconds: s.total_play_duration,
        totalPlayCount: s.total_play_count,
        scenesPlayed: s.scenes_played,
      );
    },
  );

  static ServerSetupState _setupState(Enum$SystemStatusEnum status) =>
      switch (status) {
        Enum$SystemStatusEnum.OK => ServerSetupState.ok,
        Enum$SystemStatusEnum.SETUP => ServerSetupState.setupRequired,
        Enum$SystemStatusEnum.NEEDS_MIGRATION =>
          ServerSetupState.migrationRequired,
        Enum$SystemStatusEnum.$unknown => ServerSetupState.unknown,
      };

  static ServerConfigSnapshot _mapConfiguration(Query$Configuration q) {
    final Query$Configuration$configuration c = q.configuration;
    return ServerConfigSnapshot(
      trashPath: c.general.deleteTrashPath,
      maxStreamingTranscodeSize: c.general.maxStreamingTranscodeSize?.toJson(),
      createGalleriesFromFolders: c.general.createGalleriesFromFolders,
      stashBoxEndpoints: <String>[
        for (final Query$Configuration$configuration$general$stashBoxes box
            in c.general.stashBoxes)
          box.endpoint,
      ],
      sfwContentMode: c.$interface.sfwContentMode,
      menuItems: c.$interface.menuItems ?? const <String>[],
      showStudioAsText: c.$interface.showStudioAsText ?? false,
      language: c.$interface.language,
      disableCustomizations: c.$interface.disableCustomizations ?? false,
      deleteFileDefault: c.defaults.deleteFile ?? false,
      deleteGeneratedDefault: c.defaults.deleteGenerated ?? false,
      ui: c.ui,
      plugins: <PluginSummary>[
        for (final Query$Configuration$plugins p
            in q.plugins ?? const <Query$Configuration$plugins>[])
          PluginSummary(id: p.id, name: p.name, enabled: p.enabled),
      ],
    );
  }

  /// Field-by-field mapping of a raw `configuration` response that the
  /// typed parser rejected (e.g. a sub-object nulled by a partial error).
  /// Every missing or mistyped field falls back to its default.
  static ServerConfigSnapshot? mapConfigurationLenient(
    Map<String, dynamic> raw,
  ) {
    final Object? config = raw['configuration'];
    if (config is! Map) return null;
    Map<Object?, Object?> section(String key) => config[key] is Map
        ? config[key] as Map<Object?, Object?>
        : const <Object?, Object?>{};
    final Map<Object?, Object?> general = section('general');
    final Map<Object?, Object?> iface = section('interface');
    final Map<Object?, Object?> defaults = section('defaults');
    T? read<T>(Map<Object?, Object?> m, String k) {
      final Object? v = m[k];
      return v is T ? v : null;
    }

    final Object? stashBoxes = general['stashBoxes'];
    final Object? menuItems = iface['menuItems'];
    final Object? ui = config['ui'];
    final Object? plugins = raw['plugins'];
    return ServerConfigSnapshot(
      trashPath: read<String>(general, 'deleteTrashPath') ?? '',
      maxStreamingTranscodeSize: read<String>(
        general,
        'maxStreamingTranscodeSize',
      ),
      createGalleriesFromFolders:
          read<bool>(general, 'createGalleriesFromFolders') ?? false,
      stashBoxEndpoints: <String>[
        if (stashBoxes is List)
          for (final Object? b in stashBoxes)
            if (b is Map && b['endpoint'] is String) b['endpoint'] as String,
      ],
      sfwContentMode: read<bool>(iface, 'sfwContentMode') ?? false,
      menuItems: menuItems is List
          ? menuItems.whereType<String>().toList()
          : const <String>[],
      showStudioAsText: read<bool>(iface, 'showStudioAsText') ?? false,
      language: read<String>(iface, 'language'),
      disableCustomizations:
          read<bool>(iface, 'disableCustomizations') ?? false,
      deleteFileDefault: read<bool>(defaults, 'deleteFile') ?? false,
      deleteGeneratedDefault: read<bool>(defaults, 'deleteGenerated') ?? false,
      ui: ui is Map ? Map<String, dynamic>.from(ui) : const <String, dynamic>{},
      plugins: <PluginSummary>[
        if (plugins is List)
          for (final Object? p in plugins)
            if (p is Map && p['id'] is String)
              PluginSummary(
                id: p['id'] as String,
                name: p['name'] is String ? p['name'] as String : '',
                enabled: p['enabled'] == true,
              ),
      ],
    );
  }
}
