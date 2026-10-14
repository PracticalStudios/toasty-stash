import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/connection/server_registry.dart';
import 'edit_source.dart' show EditPick;

/// Tags this device added lately, kept per server (D93 2: the tag
/// picker's "Recent" section; "the last ~20 tags you added from this
/// phone"). Local only, newest first, at most [limit] kept. Storage
/// failures (no preferences on this platform) read as empty and drop
/// writes, like the editor drafts.
class RecentTagStore {
  RecentTagStore(this._prefs);

  final Future<SharedPreferences> Function() _prefs;

  /// Tags stored per server.
  static const int limit = 20;

  /// The picker shows at most this many.
  static const int shown = 5;

  static String keyOf(String serverId) =>
      '${ServerRegistry.serverPrefix(serverId)}tags.recent';

  /// Stored tags, newest first; empty when nothing is stored.
  Future<List<EditPick>> read(String serverId) async {
    try {
      final String? text = (await _prefs()).getString(keyOf(serverId));
      if (text == null) return const <EditPick>[];
      final Object? j = jsonDecode(text);
      if (j is! List) return const <EditPick>[];
      return <EditPick>[
        for (final Object? x in j)
          if (x is Map && x['id'] != null)
            EditPick('${x['id']}', '${x['name'] ?? x['id']}'),
      ];
    } catch (_) {
      return const <EditPick>[]; // No preferences on this platform.
    }
  }

  /// Puts [added] in front (newest first) and drops tags already stored
  /// (by id), keeping at most [limit].
  Future<void> record(String serverId, List<EditPick> added) async {
    if (added.isEmpty) return;
    try {
      final List<EditPick> old = await read(serverId);
      final Set<String> newIds = <String>{for (final EditPick a in added) a.id};
      final List<EditPick> next = <EditPick>[
        ...added,
        for (final EditPick o in old)
          if (!newIds.contains(o.id)) o,
      ];
      final String text = jsonEncode(<Map<String, Object?>>[
        for (final EditPick p in next.take(limit))
          <String, Object?>{'id': p.id, 'name': p.name},
      ]);
      await (await _prefs()).setString(keyOf(serverId), text);
    } catch (_) {
      // Storage unavailable: recent tags live only for this session.
    }
  }
}

final Provider<RecentTagStore> recentTagStoreProvider =
    Provider<RecentTagStore>(
      (Ref ref) => RecentTagStore(SharedPreferences.getInstance),
    );
