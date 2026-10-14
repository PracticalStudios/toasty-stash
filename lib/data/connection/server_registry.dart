import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import 'stash_server.dart';

/// Snapshot of configured servers and which one is active.
class ServerRegistryState {
  const ServerRegistryState({required this.servers, this.activeId});

  static const ServerRegistryState empty =
      ServerRegistryState(servers: <StashServer>[]);

  final List<StashServer> servers;
  final String? activeId;

  StashServer? get active {
    for (final StashServer s in servers) {
      if (s.id == activeId) return s;
    }
    return null;
  }

  StashServer? byId(String id) {
    for (final StashServer s in servers) {
      if (s.id == id) return s;
    }
    return null;
  }

  bool get isEmpty => servers.isEmpty;
}

/// Persists the server list and active-server choice in shared_preferences
/// (ADR-05 light prefs). Never stores secrets: [StashServer] has no
/// credential fields, and API keys live in the secure credential store.
///
/// Per-server app preferences written by other features use keys prefixed
/// with [serverPrefix]; [wipeServerData] removes all of them (A10/A1 delete).
class ServerRegistry {
  ServerRegistry({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const String serversKey = 'champ.servers.v1';
  static const String activeKey = 'champ.activeServer.v1';

  /// Namespace for per-server light preferences.
  static String serverPrefix(String serverId) => 'servers/$serverId/';

  Future<Result<ServerRegistryState>> load() async {
    try {
      final SharedPreferences prefs = await _preferences();
      return Ok(_read(prefs));
    } on FormatException catch (e) {
      return Err(CacheCorruptFailure('Saved server list is unreadable', e));
    } catch (e) {
      logger.error('Server registry load failed', e);
      return Err(UnknownFailure('Could not read saved servers', e));
    }
  }

  /// Adds [server] or replaces the entry with the same id.
  Future<Result<ServerRegistryState>> upsert(StashServer server) =>
      _mutate((List<StashServer> list, String? active) {
        final int at = list.indexWhere((StashServer s) => s.id == server.id);
        if (at >= 0) {
          list[at] = server;
        } else {
          list.add(server);
        }
        return active;
      });

  /// Removes the server entry (and clears the active choice if it was the
  /// active one). Credentials and cached data are wiped separately.
  Future<Result<ServerRegistryState>> remove(String id) =>
      _mutate((List<StashServer> list, String? active) {
        list.removeWhere((StashServer s) => s.id == id);
        return active == id ? null : active;
      });

  Future<Result<ServerRegistryState>> setActive(String? id) =>
      _mutate((List<StashServer> list, String? active) {
        if (id != null && !list.any((StashServer s) => s.id == id)) {
          return active;
        }
        return id;
      });

  /// Removes every per-server preference under [serverPrefix].
  Future<Result<void>> wipeServerData(String id) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final String prefix = serverPrefix(id);
      for (final String key in prefs.getKeys().toList()) {
        if (key.startsWith(prefix)) await prefs.remove(key);
      }
      return const Ok<void>(null);
    } catch (e) {
      return Err(UnknownFailure('Could not wipe local server data', e));
    }
  }

  /// Servers deleted with their local data (D221), not added again since:
  /// whatever a late write leaves of them is wiped before one is added
  /// again and at the next start. Outside every server's [serverPrefix],
  /// so [wipeServerData] keeps it.
  static const String wipedKey = 'champ.wipedServers.v1';

  /// Ids in [wipedKey]; empty when unreadable.
  Future<Set<String>> wipedIds() async {
    try {
      final SharedPreferences prefs = await _preferences();
      return <String>{...?prefs.getStringList(wipedKey)};
    } catch (_) {
      return <String>{};
    }
  }

  /// Adds [id] to [wipedKey]; Ok(true) when this call added it (it was
  /// not listed yet).
  Future<Result<bool>> markWiped(String id) => _setWiped(id, wiped: true);

  /// Removes [id] from [wipedKey]; Ok(true) when it was listed.
  Future<Result<bool>> unmarkWiped(String id) => _setWiped(id, wiped: false);

  Future<Result<bool>> _setWiped(String id, {required bool wiped}) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final Set<String> ids = <String>{...?prefs.getStringList(wipedKey)};
      if (!(wiped ? ids.add(id) : ids.remove(id))) return const Ok<bool>(false);
      if (ids.isEmpty) {
        await prefs.remove(wipedKey);
      } else {
        await prefs.setStringList(wipedKey, ids.toList()..sort());
      }
      return const Ok<bool>(true);
    } catch (e) {
      return Err(UnknownFailure('Could not save the wiped servers', e));
    }
  }

  Future<Result<ServerRegistryState>> _mutate(
      String? Function(List<StashServer> list, String? active) change) async {
    try {
      final SharedPreferences prefs = await _preferences();
      final ServerRegistryState current = _read(prefs);
      final List<StashServer> list = List<StashServer>.of(current.servers);
      final String? active = change(list, current.activeId);
      await prefs.setString(serversKey,
          jsonEncode(<Object>[for (final StashServer s in list) s.toJson()]));
      if (active == null) {
        await prefs.remove(activeKey);
      } else {
        await prefs.setString(activeKey, active);
      }
      return Ok(ServerRegistryState(servers: list, activeId: active));
    } on FormatException catch (e) {
      return Err(CacheCorruptFailure('Saved server list is unreadable', e));
    } catch (e) {
      logger.error('Server registry write failed', e);
      return Err(UnknownFailure('Could not save servers', e));
    }
  }

  static ServerRegistryState _read(SharedPreferences prefs) {
    final String? raw = prefs.getString(serversKey);
    final List<StashServer> servers = <StashServer>[];
    if (raw != null && raw.isNotEmpty) {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('server list is not a JSON list');
      }
      for (final Object? item in decoded) {
        if (item is Map<String, dynamic>) {
          servers.add(StashServer.fromJson(item));
        }
      }
    }
    final String? active = prefs.getString(activeKey);
    return ServerRegistryState(
      servers: servers,
      activeId: servers.any((StashServer s) => s.id == active) ? active : null,
    );
  }
}
