import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the automatic moved-server recovery remembers about a saved
/// server from its last successful connection (D85.4 M2):
///
/// * [prefix] — the Wi-Fi /24 the phone was on (`192.168.1.`). The quiet
///   scan only runs when the phone is back on that same subnet, never on
///   a hotel, office or friend's network.
/// * [version] — the server version the saved key proved.
/// * [sceneCount] — the authenticated `stats` scene count. Null when it
///   was never read; a failed later read never overwrites a known count.
///   A null count is never a match: with none, nothing is scanned or
///   offered (D89.4, review r2 S2).
///
/// A server with no fingerprint is never auto-scanned: nothing is known
/// to compare a found Stash against.
class MovedServerFingerprint {
  const MovedServerFingerprint({
    required this.prefix,
    required this.version,
    this.sceneCount,
  });

  final String prefix;
  final String version;
  final int? sceneCount;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'prefix': prefix,
    'version': version,
    'sceneCount': sceneCount,
  };

  static MovedServerFingerprint? tryParse(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;
    final Object? prefix = decoded['prefix'];
    final Object? version = decoded['version'];
    if (prefix is! String || version is! String) return null;
    final Object? scenes = decoded['sceneCount'];
    return MovedServerFingerprint(
      prefix: prefix,
      version: version,
      sceneCount: scenes is int ? scenes : (scenes is num ? scenes.toInt() : null),
    );
  }
}

/// Persists [MovedServerFingerprint] per server id in shared_preferences
/// (light prefs, no secrets: version and counts only). The key lives
/// under the server's namespace, so deleting the server wipes it too.
class MovedServerFingerprintStore {
  MovedServerFingerprintStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  /// Storage key of [serverId]'s fingerprint.
  static String keyFor(String serverId) => 'servers/$serverId/fingerprint';

  Future<MovedServerFingerprint?> read(String serverId) async {
    final SharedPreferences prefs = await _preferences();
    return MovedServerFingerprint.tryParse(prefs.getString(keyFor(serverId)));
  }

  Future<void> write(String serverId, MovedServerFingerprint fp) async {
    final SharedPreferences prefs = await _preferences();
    await prefs.setString(keyFor(serverId), jsonEncode(fp.toJson()));
  }

  Future<void> clear(String serverId) async {
    final SharedPreferences prefs = await _preferences();
    await prefs.remove(keyFor(serverId));
  }
}

final Provider<MovedServerFingerprintStore> movedServerFingerprintStoreProvider =
    Provider<MovedServerFingerprintStore>(
      (Ref ref) => MovedServerFingerprintStore(),
    );
