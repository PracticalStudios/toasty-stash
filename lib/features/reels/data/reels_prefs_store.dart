import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/connection/server_registry.dart';
import '../domain/reels_prefs.dart';

/// Stores [ReelsPrefs] in shared preferences under the server's namespace
/// ([ServerRegistry.serverPrefix]), so a saved-filter id from one server is
/// never applied on another, and deleting a server wipes them (A10, E18).
class ReelsPrefsStore {
  ReelsPrefsStore(
    this.serverId, {
    Future<SharedPreferences> Function()? preferences,
  }) : _preferences = preferences ?? SharedPreferences.getInstance;

  final String serverId;
  final Future<SharedPreferences> Function() _preferences;

  static const List<String> _keys = <String>[
    ReelsPrefs.keySort,
    ReelsPrefs.keySortDir,
    ReelsPrefs.keyLoop,
    ReelsPrefs.keyAutoAdvance,
    ReelsPrefs.keyFillScreen,
    ReelsPrefs.keyHideControls,
    ReelsPrefs.keyFilterName,
    ReelsPrefs.keyFilterId,
    ReelsPrefs.keyFilterCriteria,
    ReelsPrefs.keyQuickFilters,
    ReelsPrefs.keyQuickHidden,
    ReelsPrefs.keyQuickDefaults,
    ReelsPrefs.keyQuickShortSeconds,
    ReelsPrefs.keyQuickRecentDays,
    ReelsPrefs.keyPicks,
    ReelsPrefs.keyPins,
    ReelsPrefs.keyVolume,
    ReelsPrefs.keyMuted,
  ];

  /// Stored key for [key] on this server.
  String scoped(String key) => '${ServerRegistry.serverPrefix(serverId)}$key';

  /// Stored values with plain keys, as [ReelsPrefs.read] expects.
  Future<Map<String, Object?>> read() async {
    final SharedPreferences p = await _preferences();
    return <String, Object?>{
      for (final String k in _keys)
        if (p.containsKey(scoped(k))) k: p.get(scoped(k)),
    };
  }

  /// Writes one switch ([ReelsPrefs.keyLoop],
  /// [ReelsPrefs.keyAutoAdvance], [ReelsPrefs.keyFillScreen] or
  /// [ReelsPrefs.keyHideControls]) while
  /// Reels is not running: Settings > Feed & Reels edits the same stored
  /// value the Reels sheet does (D50, D90 2b).
  Future<void> writeFlag(String key, bool value) async {
    assert(
      key == ReelsPrefs.keyLoop ||
          key == ReelsPrefs.keyAutoAdvance ||
          key == ReelsPrefs.keyFillScreen ||
          key == ReelsPrefs.keyHideControls,
    );
    final SharedPreferences p = await _preferences();
    await p.setBool(scoped(key), value);
  }

  /// Writes every value; a null value removes its key.
  Future<void> write(ReelsPrefs prefs) async {
    final SharedPreferences p = await _preferences();
    for (final MapEntry<String, Object?> e in prefs.toStored().entries) {
      final String k = scoped(e.key);
      switch (e.value) {
        case null:
          await p.remove(k);
        case final String s:
          await p.setString(k, s);
        case final bool b:
          await p.setBool(k, b);
        case final double d:
          await p.setDouble(k, d);
        case final int i:
          await p.setInt(k, i);
        case final List<Object?> l:
          await p.setStringList(k, <String>[for (final Object? v in l) '$v']);
        case final Object other:
          await p.setString(k, other.toString());
      }
    }
  }
}
