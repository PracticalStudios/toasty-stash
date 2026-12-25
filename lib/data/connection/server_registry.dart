import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import 'server_address.dart';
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

  /// The stored list as it was, kept before a write replaces one that could
  /// not be read in full (`.2`, `.3`, ... when an earlier copy differs).
  static const String unreadableKey = 'champ.servers.v1.unreadable';

  /// Namespace for per-server light preferences.
  static String serverPrefix(String serverId) => 'servers/$serverId/';

  /// Whether server [id] is in a stored list that could not be read in
  /// full, now or before a write replaced it: it may be a server whose
  /// entry was left out, with its key still stored.
  Future<bool> leftOut(String id) async {
    final SharedPreferences prefs = await _preferences();
    final String? raw = prefs.getString(serversKey);
    if (raw != null && !_entries(raw).complete && raw.contains(id)) {
      return true;
    }
    for (int copy = 1; ; copy++) {
      final String? had = prefs.getString(
        copy == 1 ? unreadableKey : '$unreadableKey.$copy',
      );
      if (had == null) return false;
      if (had.contains(id)) return true;
    }
  }

  Future<Result<ServerRegistryState>> load() async {
    try {
      final SharedPreferences prefs = await _preferences();
      // A list that is not one at all stays a failure here (the start and
      // the merge tell it from "no servers"); a write can still replace it.
      final String? raw = prefs.getString(serversKey);
      if (raw != null && raw.isNotEmpty && !_entries(raw).isList) {
        throw const FormatException('server list is not a JSON list');
      }
      return Ok(_read(prefs));
    } on FormatException catch (e) {
      return Err(CacheCorruptFailure('Saved server list is unreadable', e));
    } catch (e) {
      logger.error('Server registry load failed', e);
      return Err(UnknownFailure('Could not read saved servers', e));
    }
  }

  /// Adds [server] or replaces the entry with the same id.
  ///
  /// A copy made by `StashServer.atAddress` is saved as its persisted form
  /// (primary first), so the chosen address never replaces the primary.
  Future<Result<ServerRegistryState>> upsert(StashServer given) =>
      _mutate((List<StashServer> list, String? active) {
        final StashServer server = given.persisted;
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

  /// Multi-address merge: the saved server [mergedId] is the same Stash as
  /// [survivorId]. In ONE write of the server list the survivor takes
  /// every address of the merged server (each with its certificate pin,
  /// label and last-good facts; an address the survivor already has is
  /// skipped) and the merged entry goes. The active choice moves to the
  /// survivor when it was the merged server's, or when [makeActive] is true
  /// (the caller's record that it was, for a run repeated after the list
  /// was already written). Idempotent: a merged server that is gone leaves
  /// the list as it is (only the active choice is still applied). Err when
  /// the survivor is not saved.
  Future<Result<ServerRegistryState>> absorb(
    String survivorId,
    String mergedId, {
    bool makeActive = false,
  }) => _mutate((List<StashServer> list, String? active) {
    final int at = list.indexWhere((StashServer s) => s.id == survivorId);
    if (at < 0) throw StateError('survivor is not a saved server');
    final int gone = list.indexWhere((StashServer s) => s.id == mergedId);
    if (gone >= 0) {
      StashServer survivor = list[at].persisted;
      for (final ServerAddressEntry e in list[gone].persisted.allAddresses) {
        survivor = survivor.withAddedAddress(e);
      }
      list[at] = survivor;
      list.removeAt(gone);
    }
    return makeActive || active == mergedId ? survivorId : active;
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
      // Never lose what could not be read: the copy comes first.
      if (!await _keepUnreadable(prefs)) {
        return const Err(UnknownFailure('Could not save servers'));
      }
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

  /// Copies the stored list under [unreadableKey] when part of it cannot be
  /// read. False when the copy could not be written.
  static Future<bool> _keepUnreadable(SharedPreferences prefs) async {
    final String? raw = prefs.getString(serversKey);
    if (raw == null || raw.isEmpty || _entries(raw).complete) return true;
    for (int copy = 1; ; copy++) {
      final String key = copy == 1 ? unreadableKey : '$unreadableKey.$copy';
      final String? had = prefs.getString(key);
      if (had == raw) return true;
      if (had == null) return prefs.setString(key, raw);
    }
  }

  /// The readable servers of [raw]; `complete` is false when anything of it
  /// was left out: the whole list, or a single entry.
  static ({List<StashServer> servers, bool complete, bool isList}) _entries(
    String raw,
  ) {
    final List<StashServer> servers = <StashServer>[];
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      decoded = null;
    }
    if (decoded is! List) {
      return (servers: servers, complete: false, isList: false);
    }
    bool complete = true;
    for (final Object? item in decoded) {
      try {
        final StashServer s = StashServer.fromJson(
          _withoutBadAddresses(item! as Map<String, dynamic>),
        );
        if (ServerAddress.tryParse(s.baseUrl) == null) {
          complete = false;
        } else {
          servers.add(s);
        }
      } catch (_) {
        complete = false;
      }
    }
    return (servers: servers, complete: complete, isList: true);
  }

  static ServerRegistryState _read(SharedPreferences prefs) {
    final String? raw = prefs.getString(serversKey);
    List<StashServer> servers = <StashServer>[];
    if (raw != null && raw.isNotEmpty) {
      final ({List<StashServer> servers, bool complete, bool isList}) read =
          _entries(raw);
      if (!read.complete) {
        logger.warn('Part of the saved server list is unreadable');
      }
      servers = read.servers;
    }
    final String? active = prefs.getString(activeKey);
    return ServerRegistryState(
      servers: servers,
      activeId: servers.any((StashServer s) => s.id == active) ? active : null,
    );
  }

  /// [item] with the extra addresses (`more`) that cannot be read left out
  /// (not a map, no usable `baseUrl`): one bad extra address must never make
  /// the whole server list fail to load. An optional field of a wrong type
  /// (a time that is not a date string, a pin that is not text) is
  /// dropped, the address kept. The skip is logged, no secret.
  static Map<String, dynamic> _withoutBadAddresses(Map<String, dynamic> item) {
    final Object? more = item['more'];
    if (more == null) return item;
    final List<Object?> good = <Object?>[];
    bool changed = more is! List;
    if (more is List) {
      for (final Object? e in more) {
        final Object? url = e is Map ? e['baseUrl'] : null;
        if (e is Map<String, dynamic> &&
            url is String &&
            ServerAddress.tryParse(url) != null) {
          final Map<String, dynamic> clean = _cleanOptionalFields(e);
          if (!identical(clean, e)) changed = true;
          good.add(clean);
        } else {
          changed = true;
        }
      }
    }
    if (!changed) return item;
    logger.warn('A saved extra address was unreadable and was skipped');
    return <String, dynamic>{...item, 'more': good};
  }

  /// [e] without optional fields of a wrong type; [e] itself when all fit.
  static Map<String, dynamic> _cleanOptionalFields(Map<String, dynamic> e) {
    final Object? at = e['lastGoodAt'];
    final List<String> bad = <String>[
      for (final String k in const <String>[
        'trustedCertSha256',
        'label',
        'lastPrefix',
      ])
        if (e[k] != null && e[k] is! String) k,
      if (at != null && (at is! String || DateTime.tryParse(at) == null))
        'lastGoodAt',
    ];
    if (bad.isEmpty) return e;
    return <String, dynamic>{
      for (final MapEntry<String, dynamic> f in e.entries)
        if (!bad.contains(f.key)) f.key: f.value,
    };
  }
}
