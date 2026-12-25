import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gql/ast.dart' show DocumentNode;
import 'package:gql/language.dart' show parseString;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/connection/proxy_settings.dart';
import '../../data/connection/raw_graphql.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/server_registry.dart';
import '../../data/connection/tls_trust.dart';
import '../../data/graphql/stash_client.dart' show NoRedirectHttpClient;

/// D222: proof that a server at a new address is the same Stash.
///
/// Stash has no server id, so one scene of its database stands in: the
/// scene's id, its creation time and its file's hashes (oshash / MD5 /
/// phash), read while the server answered at its old address. At the new
/// address that scene id must exist with the same creation instant and,
/// for every hash type both sides have (at least one), the same hash.
///
/// A creation time is stamped by the server's own database when a scan
/// first meets the file, so only that database (or a copy or restore of
/// it, where the same ids name the same items) has the scene: another
/// Stash scanning the same files gives it another time, almost always
/// another id. Anything that cannot be read (no record, server
/// unreachable, key refused, scene gone, older schema) is NOT the same.
class ServerIdentity {
  const ServerIdentity({
    required this.sceneId,
    required this.createdAt,
    required this.hashes,
  });

  final String sceneId;

  /// As the server wrote it (RFC 3339); compared as an instant, so a
  /// server moved to another time zone still matches.
  final String createdAt;

  /// Hash type (`oshash`, `md5`, `phash`) to value, of the scene's first
  /// file. Never empty.
  final Map<String, String> hashes;

  Map<String, Object?> toJson() => <String, Object?>{
    'scene': sceneId,
    'created': createdAt,
    'hashes': hashes,
  };

  static ServerIdentity? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? id = json['scene'];
    final Object? created = json['created'];
    final Object? hashes = json['hashes'];
    if (id is! String || id.isEmpty || created is! String || created.isEmpty) {
      return null;
    }
    if (hashes is! Map || hashes.isEmpty) return null;
    return ServerIdentity(
      sceneId: id,
      createdAt: created,
      hashes: <String, String>{
        for (final MapEntry<Object?, Object?> e in hashes.entries)
          '${e.key}': '${e.value}',
      },
    );
  }

  /// A scene answer (`id created_at files { fingerprints { type value } }`)
  /// as an identity; null when anything is missing.
  static ServerIdentity? fromScene(Object? scene) {
    if (scene is! Map) return null;
    final Object? id = scene['id'];
    final Object? created = scene['created_at'];
    final Object? files = scene['files'];
    if (id == null || created is! String || files is! List || files.isEmpty) {
      return null;
    }
    final Object? first = files.first;
    final Object? prints = first is Map ? first['fingerprints'] : null;
    if (prints is! List) return null;
    final Map<String, String> hashes = <String, String>{
      for (final Object? p in prints)
        if (p is Map && p['type'] is String && p['value'] != null)
          p['type'] as String: '${p['value']}',
    };
    return fromJson(<String, Object?>{
      'scene': '$id',
      'created': created,
      'hashes': hashes,
    });
  }

  /// Whether [other] proves the same database (see the class doc).
  bool sameAs(ServerIdentity other) =>
      compare(other) == SceneComparison.match;

  /// How [other] (the same scene id read elsewhere) compares:
  ///
  /// - another scene id, or another creation instant: [SceneComparison.
  ///   contradict] (a creation time is stamped by the database itself);
  /// - same id and instant, and every hash type both sides have (at least
  ///   one) equal: [SceneComparison.match];
  /// - same id and instant but no hash type in common, or a hash that
  ///   changed: [SceneComparison.neutral]. The file was re-encoded,
  ///   rescanned or another file of the scene became its first one; that is
  ///   no proof either way (review S2 / S5).
  SceneComparison compare(ServerIdentity other) {
    if (sceneId != other.sceneId) return SceneComparison.contradict;
    final DateTime? a = DateTime.tryParse(createdAt);
    final DateTime? b = DateTime.tryParse(other.createdAt);
    final bool sameTime = a != null && b != null
        ? a.isAtSameMomentAs(b)
        : createdAt == other.createdAt;
    if (!sameTime) return SceneComparison.contradict;
    int common = 0;
    for (final MapEntry<String, String> e in hashes.entries) {
      final String? theirs = other.hashes[e.key];
      if (theirs == null) continue;
      if (theirs != e.value) return SceneComparison.neutral;
      common++;
    }
    return common > 0 ? SceneComparison.match : SceneComparison.neutral;
  }
}

/// The answer of [ServerIdentity.compare].
enum SceneComparison { match, contradict, neutral }

/// Where a Stash keeps its files (`systemStatus`): never an identity alone
/// (two installs with default paths look the same), only a corroboration.
class ServerPaths {
  const ServerPaths({this.databasePath, this.configPath});

  final String? databasePath;
  final String? configPath;

  bool get isEmpty =>
      (databasePath ?? '').isEmpty && (configPath ?? '').isEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    if (databasePath != null) 'db': databasePath,
    if (configPath != null) 'config': configPath,
  };

  static ServerPaths? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? db = json['db'];
    final Object? config = json['config'];
    final ServerPaths out = ServerPaths(
      databasePath: db is String && db.isNotEmpty ? db : null,
      configPath: config is String && config.isNotEmpty ? config : null,
    );
    return out.isEmpty ? null : out;
  }

  /// True when both sides know a path in common and every path known on both
  /// sides is equal.
  bool corroborates(ServerPaths other) {
    int common = 0;
    if (databasePath != null && other.databasePath != null) {
      if (databasePath != other.databasePath) return false;
      common++;
    }
    if (configPath != null && other.configPath != null) {
      if (configPath != other.configPath) return false;
      common++;
    }
    return common > 0;
  }
}

/// What is remembered of one server (multi-address A3): up to
/// [maxScenes] of its oldest scenes, plus where its files live. With more
/// than one scene a deleted or rescanned scene no longer ends the proof.
class ServerIdentityRecord {
  const ServerIdentityRecord({required this.scenes, this.paths});

  /// How many of the oldest scenes are remembered.
  static const int maxScenes = 3;

  /// Oldest first; never empty.
  final List<ServerIdentity> scenes;
  final ServerPaths? paths;

  Map<String, Object?> toJson() => <String, Object?>{
    'scenes': <Object?>[for (final ServerIdentity s in scenes) s.toJson()],
    if (paths != null) 'paths': paths!.toJson(),
  };

  /// Null when no scene can be read from [json].
  static ServerIdentityRecord? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? raw = json['scenes'];
    if (raw is! List) return null;
    final List<ServerIdentity> scenes = <ServerIdentity>[
      for (final Object? e in raw)
        if (ServerIdentity.fromJson(e) case final ServerIdentity s) s,
    ];
    if (scenes.isEmpty) return null;
    return ServerIdentityRecord(
      scenes: scenes.take(maxScenes).toList(growable: false),
      paths: ServerPaths.fromJson(json['paths']),
    );
  }
}

/// How sure [checkSameServer] is.
enum IdentityVerdict {
  /// At least one remembered scene exists with the same id, creation instant
  /// and a shared hash, and no remembered scene contradicts.
  same,

  /// A remembered scene exists at the address with another creation
  /// instant: another database.
  different,

  /// Nothing to compare: no record (an empty library when it was learned),
  /// the server or key refused, or none of the remembered scenes is there.
  /// Never merged automatically: the user is asked, default No.
  unknown,
}

/// The answer of [checkSameServer].
class IdentityCheck {
  const IdentityCheck(
    this.verdict, {
    this.matchedScenes = 0,
    this.rememberedScenes = 0,
    this.pathsCorroborate = false,
    this.otherScenesThere = false,
  });

  final IdentityVerdict verdict;

  /// [IdentityVerdict.unknown] only: the address answered with a scene of
  /// its own that this server cannot have (not a remembered one, and
  /// created before the newest remembered scene: the remembered ones were
  /// its oldest, so that one proves another library). Not set for an empty
  /// or unreadable library, nor when the address's oldest scene is newer
  /// than the remembered ones: the same Stash after its oldest scenes were
  /// deleted looks exactly like that (review S1). Read with the same key as
  /// the lookups.
  final bool otherScenesThere;

  /// Remembered scenes found unchanged at the address.
  final int matchedScenes;

  /// How many scenes were remembered.
  final int rememberedScenes;

  /// The database and config paths equal the remembered ones (read only when
  /// some scene matched).
  final bool pathsCorroborate;

  bool get isSame => verdict == IdentityVerdict.same;

  /// Every remembered scene matched, or the paths agree: not just a lone
  /// survivor among several.
  bool get isStrong =>
      isSame && (matchedScenes == rememberedScenes || pathsCorroborate);
}

/// Where and how to ask one server.
class ServerIdentityTarget {
  const ServerIdentityTarget({
    required this.address,
    this.apiKey,
    this.proxyHeaders = ProxyHeaders.none,
    this.trustedCertSha256,
  });

  final ServerAddress address;
  final String? apiKey;
  final ProxyHeaders proxyHeaders;
  final String? trustedCertSha256;
}

/// Reads [ServerIdentity] answers from a server.
abstract interface class ServerIdentityProbe {
  /// One scene of the server (the oldest), as an identity to remember.
  Future<ServerIdentity?> sample(ServerIdentityTarget target);

  /// The scene [sceneId] of the server, as an identity to compare.
  Future<ServerIdentity?> lookup(ServerIdentityTarget target, String sceneId);

  /// Up to [count] of the server's oldest scenes, oldest first; empty when
  /// none can be read (empty library, key refused, older schema).
  Future<List<ServerIdentity>> sampleMany(
    ServerIdentityTarget target, {
    int count = ServerIdentityRecord.maxScenes,
  });

  /// The server's database and config paths (`systemStatus`); null when
  /// unreadable.
  Future<ServerPaths?> readPaths(ServerIdentityTarget target);
}

/// Reads nothing (the default, so tests never reach a network): nothing is
/// remembered and no server is ever proven the same.
class NoServerIdentityProbe implements ServerIdentityProbe {
  const NoServerIdentityProbe();

  @override
  Future<ServerIdentity?> sample(ServerIdentityTarget target) async => null;

  @override
  Future<ServerIdentity?> lookup(
    ServerIdentityTarget target,
    String sceneId,
  ) async => null;

  @override
  Future<List<ServerIdentity>> sampleMany(
    ServerIdentityTarget target, {
    int count = ServerIdentityRecord.maxScenes,
  }) async => const <ServerIdentity>[];

  @override
  Future<ServerPaths?> readPaths(ServerIdentityTarget target) async => null;
}

final DocumentNode _sampleDoc = parseString(
  'query ChampIdentitySample { findScenes(filter: '
  '{per_page: 1, sort: "created_at", direction: ASC}) '
  '{ scenes { id created_at files { fingerprints { type value } } } } }',
);

final DocumentNode _sampleManyDoc = parseString(
  r'query ChampIdentitySampleMany($n: Int!) { findScenes(filter: '
  r'{per_page: $n, sort: "created_at", direction: ASC}) '
  '{ scenes { id created_at files { fingerprints { type value } } } } }',
);

final DocumentNode _pathsDoc = parseString(
  'query ChampIdentityPaths { systemStatus { databasePath configPath } }',
);

final DocumentNode _lookupDoc = parseString(
  r'query ChampIdentityLookup($id: ID!) { findScene(id: $id) '
  '{ id created_at files { fingerprints { type value } } } }',
);

/// Asks the server itself: one small GraphQL POST, with the server's own
/// key, reverse-proxy headers and pinned certificate, never following a
/// redirect (the key stays on the address's origin).
class HttpServerIdentityProbe implements ServerIdentityProbe {
  const HttpServerIdentityProbe(
    this.httpClientFactory, {
    this.timeout = const Duration(seconds: 5),
  });

  final ServerHttpClientFactory httpClientFactory;
  final Duration timeout;

  @override
  Future<ServerIdentity?> sample(ServerIdentityTarget target) async {
    final Map<String, dynamic>? data = await _post(target, _sampleDoc);
    final Object? found = data?['findScenes'];
    final Object? scenes = found is Map ? found['scenes'] : null;
    if (scenes is! List || scenes.isEmpty) return null;
    return ServerIdentity.fromScene(scenes.first);
  }

  @override
  Future<ServerIdentity?> lookup(
    ServerIdentityTarget target,
    String sceneId,
  ) async {
    final Map<String, dynamic>? data = await _post(
      target,
      _lookupDoc,
      <String, dynamic>{'id': sceneId},
    );
    return ServerIdentity.fromScene(data?['findScene']);
  }

  @override
  Future<List<ServerIdentity>> sampleMany(
    ServerIdentityTarget target, {
    int count = ServerIdentityRecord.maxScenes,
  }) async {
    final Map<String, dynamic>? data = await _post(
      target,
      _sampleManyDoc,
      <String, dynamic>{'n': count},
    );
    final Object? found = data?['findScenes'];
    final Object? scenes = found is Map ? found['scenes'] : null;
    if (scenes is! List) return const <ServerIdentity>[];
    return <ServerIdentity>[
      for (final Object? e in scenes)
        if (ServerIdentity.fromScene(e) case final ServerIdentity s) s,
    ];
  }

  @override
  Future<ServerPaths?> readPaths(ServerIdentityTarget target) async {
    final Map<String, dynamic>? data = await _post(target, _pathsDoc);
    final Object? status = data?['systemStatus'];
    if (status is! Map) return null;
    return ServerPaths.fromJson(<String, Object?>{
      'db': status['databasePath'],
      'config': status['configPath'],
    });
  }

  Future<Map<String, dynamic>?> _post(
    ServerIdentityTarget target,
    DocumentNode doc, [
    Map<String, dynamic> variables = const <String, dynamic>{},
  ]) async {
    final ServerAddress a = target.address;
    final http.Client client = NoRedirectHttpClient(
      httpClientFactory(trust: trustFor(a.base, target.trustedCertSha256)),
    );
    try {
      final String? key = target.apiKey;
      final RawGraphQLResponse r = await postGraphQL(
        client: client,
        endpoint: a.graphqlEndpoint,
        document: doc,
        variables: variables,
        headers: <String, String>{
          ...target.proxyHeaders.forUrl(a.graphqlEndpoint),
          if (key != null && key.isNotEmpty) 'ApiKey': key,
        },
        timeout: timeout,
      );
      if (r.statusCode != 200 || r.errorMessages.isNotEmpty) return null;
      return r.data;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }
}

/// The probe in use. The default reads nothing; `main.dart` installs
/// [HttpServerIdentityProbe].
final Provider<ServerIdentityProbe> serverIdentityProbeProvider =
    Provider<ServerIdentityProbe>((Ref ref) => const NoServerIdentityProbe());

/// The remembered [ServerIdentity] per server id, in the server's own
/// preferences (`servers/<id>/identity`: a delete with its local data
/// removes it). Since multi-address the fuller [ServerIdentityRecord] (up to
/// three scenes plus paths) sits beside it under `servers/<id>/identity.v2`;
/// the old single-scene key is still written (its first scene), so older
/// readers and a downgrade keep working, and a server that only has the old
/// key reads as a record of one scene.
class ServerIdentityStore {
  ServerIdentityStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static String keyFor(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}identity';

  static String recordKeyFor(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}identity.v2';

  /// The first remembered scene (the old single-scene record).
  Future<ServerIdentity?> read(String serverId) async {
    try {
      final String? raw = (await _preferences()).getString(keyFor(serverId));
      return raw == null ? null : ServerIdentity.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  /// Remembers one scene (and nothing else) for [serverId].
  Future<void> write(String serverId, ServerIdentity identity) => writeRecord(
    serverId,
    ServerIdentityRecord(scenes: <ServerIdentity>[identity]),
  );

  /// The full record; the old single-scene key when no record was written.
  Future<ServerIdentityRecord?> readRecord(String serverId) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final String? raw = prefs.getString(recordKeyFor(serverId));
      if (raw != null) {
        // A damaged record is not "no identity": the old single-scene key
        // is the fallback.
        try {
          final ServerIdentityRecord? record = ServerIdentityRecord.fromJson(
            jsonDecode(raw),
          );
          if (record != null) return record;
        } catch (_) {}
      }
      final ServerIdentity? single = await read(serverId);
      return single == null
          ? null
          : ServerIdentityRecord(scenes: <ServerIdentity>[single]);
    } catch (_) {
      return null;
    }
  }

  /// Saves [record]: the old key first (its first scene), then the record.
  Future<void> writeRecord(String serverId, ServerIdentityRecord record) async {
    try {
      final SharedPreferences prefs = await _preferences();
      await prefs.setString(
        keyFor(serverId),
        jsonEncode(record.scenes.first.toJson()),
      );
      await prefs.setString(
        recordKeyFor(serverId),
        jsonEncode(record.toJson()),
      );
    } catch (_) {
      // Not remembered this time: the next session start tries again.
    }
  }

  /// Copies [fromId]'s record to [toId] (an address edit that kept the
  /// server proven, under a new id). Nothing when there is none.
  Future<void> copyRecord(String fromId, String toId) async {
    final ServerIdentityRecord? record = await readRecord(fromId);
    if (record != null) await writeRecord(toId, record);
  }
}

final Provider<ServerIdentityStore> serverIdentityStoreProvider =
    Provider<ServerIdentityStore>((Ref ref) => ServerIdentityStore());

/// Remembers the identity of the server at [target] under [serverId] (at
/// each session start, after the capabilities loaded): its oldest three
/// scenes and its database and config paths. Only a proven answer is
/// written; a failed or empty read keeps the last record, a failed paths
/// read keeps the last paths, and a record equal to the saved one is not
/// written again.
///
/// The record is whatever Stash answers at that address with that key
/// when a session opens: it describes the server the app was using there,
/// not a server checked to be the "original" one.
Future<void> rememberServerIdentity(
  Ref ref,
  String serverId,
  ServerIdentityTarget target,
) async {
  try {
    final ServerIdentityProbe probe = ref.read(serverIdentityProbeProvider);
    final List<ServerIdentity> scenes = await probe.sampleMany(target);
    if (scenes.isEmpty) return;
    final ServerPaths? paths = await probe.readPaths(target);
    final ServerIdentityStore store = ref.read(serverIdentityStoreProvider);
    final ServerIdentityRecord? known = await store.readRecord(serverId);
    final ServerIdentityRecord found = ServerIdentityRecord(
      scenes: scenes
          .take(ServerIdentityRecord.maxScenes)
          .toList(growable: false),
      paths: paths ?? known?.paths,
    );
    if (known != null &&
        jsonEncode(known.toJson()) == jsonEncode(found.toJson()) &&
        await store.read(serverId) != null) {
      return;
    }
    await store.writeRecord(serverId, found);
  } catch (_) {
    // Disposed meanwhile: nothing to remember.
  }
}

/// Multi-address: compares the server at [target] with what was remembered
/// for [serverId] (see [ServerIdentityRecord]). Each remembered scene is
/// asked for at the address:
///
/// - found with another creation instant: [IdentityVerdict.different] (one
///   contradiction is enough);
/// - found unchanged: counts toward [IdentityVerdict.same];
/// - missing, unreadable, or the same id and instant with a changed hash or
///   no hash type in common: neutral (a deleted, rescanned or re-encoded
///   scene must not end the proof, nor call it another server).
///
/// No record, or no scene matched and none contradicted:
/// [IdentityVerdict.unknown]; with a record, one more small read then tells
/// whether the address has scenes of its own
/// ([IdentityCheck.otherScenesThere]). The database and config paths are
/// read only when a scene matched; they never decide, they mark the proof
/// as corroborated ([IdentityCheck.pathsCorroborate]).
Future<IdentityCheck> checkSameServer(
  Ref ref,
  String serverId,
  ServerIdentityTarget target,
) async {
  try {
    final ServerIdentityRecord? record = await ref
        .read(serverIdentityStoreProvider)
        .readRecord(serverId);
    if (record == null) return const IdentityCheck(IdentityVerdict.unknown);
    final ServerIdentityProbe probe = ref.read(serverIdentityProbeProvider);
    final List<ServerIdentity?> now =
        await Future.wait(<Future<ServerIdentity?>>[
          for (final ServerIdentity s in record.scenes)
            _lookupOrNull(probe, target, s.sceneId),
        ]);
    int matched = 0;
    for (int i = 0; i < now.length; i++) {
      final ServerIdentity? theirs = now[i];
      if (theirs == null) continue;
      switch (record.scenes[i].compare(theirs)) {
        case SceneComparison.contradict:
          return IdentityCheck(
            IdentityVerdict.different,
            rememberedScenes: record.scenes.length,
          );
        case SceneComparison.match:
          matched++;
        case SceneComparison.neutral:
          break;
      }
    }
    if (matched == 0) {
      bool others = false;
      try {
        final List<ServerIdentity> oldest = await probe.sampleMany(
          target,
          count: 1,
        );
        others = oldest.isNotEmpty && _cannotBeThisServer(oldest.first, record);
      } catch (_) {
        others = false;
      }
      return IdentityCheck(
        IdentityVerdict.unknown,
        rememberedScenes: record.scenes.length,
        otherScenesThere: others,
      );
    }
    bool corroborated = false;
    final ServerPaths? before = record.paths;
    if (before != null) {
      try {
        final ServerPaths? at = await probe.readPaths(target);
        corroborated = at != null && before.corroborates(at);
      } catch (_) {
        corroborated = false;
      }
    }
    return IdentityCheck(
      IdentityVerdict.same,
      matchedScenes: matched,
      rememberedScenes: record.scenes.length,
      pathsCorroborate: corroborated,
    );
  } catch (_) {
    return const IdentityCheck(IdentityVerdict.unknown);
  }
}

/// Whether [oldest], the oldest scene now at an address, cannot belong to
/// the server [record] was written for (review S1). The remembered scenes
/// were that server's oldest, so any other scene of the same database was
/// created after the newest of them. An older one that is not remembered
/// means another database. Unreadable times count as another one (the safe
/// side for the key).
bool _cannotBeThisServer(ServerIdentity oldest, ServerIdentityRecord record) {
  if (record.scenes.any((ServerIdentity s) => s.sceneId == oldest.sceneId)) {
    return false; // A remembered scene (its lookup was neutral or failed).
  }
  final DateTime? theirs = DateTime.tryParse(oldest.createdAt);
  if (theirs == null) return true;
  DateTime? newest;
  for (final ServerIdentity s in record.scenes) {
    final DateTime? t = DateTime.tryParse(s.createdAt);
    if (t == null) return true;
    if (newest == null || t.isAfter(newest)) newest = t;
  }
  return newest != null && theirs.isBefore(newest);
}

Future<ServerIdentity?> _lookupOrNull(
  ServerIdentityProbe probe,
  ServerIdentityTarget target,
  String sceneId,
) async {
  try {
    return await probe.lookup(target, sceneId);
  } catch (_) {
    return null;
  }
}

/// D222: whether the server just saved as [target] is proven to be the one
/// that was [oldId] (see [checkSameServer]). False whenever it cannot be
/// proven (different, or nothing to compare).
Future<bool> provenSameServer(
  Ref ref,
  String oldId,
  ServerIdentityTarget target,
) async => (await checkSameServer(ref, oldId, target)).isSame;
