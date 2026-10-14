import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'schema_snapshot.dart';

/// Where schema probe answers survive a cold start (B2-8, COMPAT-RANGE
/// §3.1): one snapshot per server, keyed by the server's version and build
/// hash. A cold start then sends only the small `version` query; the
/// ~40–120 KB introspection runs again only when the server answers a
/// different version or hash (an upgrade or downgrade).
abstract interface class SchemaSnapshotStore {
  /// The stored snapshot for [serverId] at [version] / [hash], or null.
  Future<SchemaSnapshot?> read(String serverId, String version, String hash);

  /// Stores [snapshot] for [serverId] at [version] / [hash], replacing the
  /// server's older snapshot.
  Future<void> write(
    String serverId,
    String version,
    String hash,
    SchemaSnapshot snapshot,
  );
}

/// In-memory store (tests, and the fallback when no directory exists).
class MemorySchemaSnapshotStore implements SchemaSnapshotStore {
  final Map<String, ({String key, SchemaSnapshot snapshot})> _byServer =
      <String, ({String key, SchemaSnapshot snapshot})>{};

  /// Number of reads that found a snapshot (tests).
  int hits = 0;

  @override
  Future<SchemaSnapshot?> read(
    String serverId,
    String version,
    String hash,
  ) async {
    final ({String key, SchemaSnapshot snapshot})? e = _byServer[serverId];
    if (e == null || e.key != '$version|$hash') return null;
    hits++;
    return e.snapshot;
  }

  @override
  Future<void> write(
    String serverId,
    String version,
    String hash,
    SchemaSnapshot snapshot,
  ) async {
    _byServer[serverId] = (key: '$version|$hash', snapshot: snapshot);
  }
}

/// Files under [directory] (the app support folder's `schema/`): one file
/// per server, named by a hash of the server id; the file records the
/// version and build hash it belongs to. A missing, damaged or other-version
/// file reads as null. I/O errors never fail a request: the probe then
/// introspects as before.
///
/// Size: one snapshot per saved server, about 100–300 KB of JSON each.
class FileSchemaSnapshotStore implements SchemaSnapshotStore {
  FileSchemaSnapshotStore(this.directory);

  /// Resolves the folder (may fail on platforms without one).
  final Future<Directory> Function() directory;

  Future<File> _file(String serverId) async {
    final Directory dir = await directory();
    final String name = sha1.convert(utf8.encode(serverId)).toString();
    return File('${dir.path}${Platform.pathSeparator}$name.json');
  }

  @override
  Future<SchemaSnapshot?> read(
    String serverId,
    String version,
    String hash,
  ) async {
    try {
      final File f = await _file(serverId);
      if (!await f.exists()) return null;
      final Object? json = jsonDecode(await f.readAsString());
      if (json is! Map ||
          json['version'] != version ||
          json['hash'] != hash) {
        return null;
      }
      return SchemaSnapshot.tryFromJson(json['snapshot']);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(
    String serverId,
    String version,
    String hash,
    SchemaSnapshot snapshot,
  ) async {
    try {
      final File f = await _file(serverId);
      await f.parent.create(recursive: true);
      final File tmp = File('${f.path}.tmp');
      await tmp.writeAsString(
        jsonEncode(<String, Object?>{
          'version': version,
          'hash': hash,
          'snapshot': snapshot.toJson(),
        }),
        flush: true,
      );
      await tmp.rename(f.path);
    } on Object {
      // A cache that can't be written is only a slower next cold start.
    }
  }
}
