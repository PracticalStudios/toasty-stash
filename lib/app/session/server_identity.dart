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
  bool sameAs(ServerIdentity other) {
    if (sceneId != other.sceneId) return false;
    final DateTime? a = DateTime.tryParse(createdAt);
    final DateTime? b = DateTime.tryParse(other.createdAt);
    final bool sameTime = a != null && b != null
        ? a.isAtSameMomentAs(b)
        : createdAt == other.createdAt;
    if (!sameTime) return false;
    int common = 0;
    for (final MapEntry<String, String> e in hashes.entries) {
      final String? theirs = other.hashes[e.key];
      if (theirs == null) continue;
      if (theirs != e.value) return false;
      common++;
    }
    return common > 0;
  }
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
}

final DocumentNode _sampleDoc = parseString(
  'query ChampIdentitySample { findScenes(filter: '
  '{per_page: 1, sort: "created_at", direction: ASC}) '
  '{ scenes { id created_at files { fingerprints { type value } } } } }',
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
/// removes it).
class ServerIdentityStore {
  ServerIdentityStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static String keyFor(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}identity';

  Future<ServerIdentity?> read(String serverId) async {
    try {
      final String? raw = (await _preferences()).getString(keyFor(serverId));
      return raw == null ? null : ServerIdentity.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String serverId, ServerIdentity identity) async {
    try {
      await (await _preferences()).setString(
        keyFor(serverId),
        jsonEncode(identity.toJson()),
      );
    } catch (_) {
      // Not remembered this time: the next session start tries again.
    }
  }
}

final Provider<ServerIdentityStore> serverIdentityStoreProvider =
    Provider<ServerIdentityStore>((Ref ref) => ServerIdentityStore());

/// Remembers the identity of the server at [target] under [serverId] (at
/// each session start, after the capabilities loaded). Only a proven
/// answer is written; a failed read keeps the last one, and one equal to
/// the record is not written again.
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
    final ServerIdentity? found = await ref
        .read(serverIdentityProbeProvider)
        .sample(target);
    if (found == null) return;
    final ServerIdentityStore store = ref.read(serverIdentityStoreProvider);
    final ServerIdentity? known = await store.read(serverId);
    if (known != null &&
        jsonEncode(known.toJson()) == jsonEncode(found.toJson())) {
      return;
    }
    await store.write(serverId, found);
  } catch (_) {
    // Disposed meanwhile: nothing to remember.
  }
}

/// D222: whether the server just saved as [target] is proven to be the one
/// that was [oldId] (see [ServerIdentity]). False whenever it cannot be
/// proven.
Future<bool> provenSameServer(
  Ref ref,
  String oldId,
  ServerIdentityTarget target,
) async {
  try {
    final ServerIdentity? before = await ref
        .read(serverIdentityStoreProvider)
        .read(oldId);
    if (before == null) return false;
    final ServerIdentity? now = await ref
        .read(serverIdentityProbeProvider)
        .lookup(target, before.sceneId);
    return now != null && before.sameAs(now);
  } catch (_) {
    return false;
  }
}
