import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import '../../../data/connection/server_registry.dart';
import '../../../data/repos/entities/playlist_models.dart';

/// The playlist the Save button used last, kept per server on this device
/// (D104 3 A: a tap on Save goes there; Watch later until one is chosen).
/// Storage failures read as "none" and drop writes.
class PlaylistPrefs {
  PlaylistPrefs(this._prefs);

  final Future<SharedPreferences> Function() _prefs;

  static String keyOf(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}playlists.last';

  Future<String?> lastList(String serverId) async {
    try {
      final String? id = (await _prefs()).getString(keyOf(serverId));
      return id == null || id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastList(String serverId, String listId) async {
    try {
      await (await _prefs()).setString(keyOf(serverId), listId);
    } catch (_) {
      // Storage unavailable: the choice lasts for this run only.
    }
  }

  /// A deleted last-used list falls back to Watch later on the next save.
  Future<void> forgetList(String serverId, String listId) async {
    try {
      final SharedPreferences prefs = await _prefs();
      if (prefs.getString(keyOf(serverId)) == listId) {
        await prefs.remove(keyOf(serverId));
      }
    } catch (_) {
      // tapTarget also checks that the remembered playlist still exists.
    }
  }
}

/// The tag, root and Watch later ids of one server, kept on the device so
/// a rename in the web UI never loses them (falls back to the app's marker
/// when an id is gone).
class PrefsPlaylistIds implements PlaylistIdStore {
  PrefsPlaylistIds(this._prefs, this.serverId);

  final Future<SharedPreferences> Function() _prefs;
  final String serverId;

  String get _key => '${ServerRegistry.serverPrefix(serverId)}playlists.ids';

  @override
  Future<PlaylistIds?> read() async {
    try {
      final String? text = (await _prefs()).getString(_key);
      if (text == null) return null;
      final Object? j = jsonDecode(text);
      if (j is! Map) return null;
      return PlaylistIds(
        tagId: j['t'] as String?,
        rootId: j['r'] as String?,
        watchLaterId: j['w'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(PlaylistIds ids) async {
    try {
      await (await _prefs()).setString(
        _key,
        jsonEncode(<String, String?>{
          't': ids.tagId,
          'r': ids.rootId,
          'w': ids.watchLaterId,
        }),
      );
    } catch (_) {
      // Storage unavailable: discovery finds them again by the marker.
    }
  }
}

final Provider<PlaylistPrefs> playlistPrefsProvider = Provider<PlaylistPrefs>(
  (Ref ref) => PlaylistPrefs(SharedPreferences.getInstance),
);
