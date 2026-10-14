/// Recent searches (matrix B7): kept on this device, one list per server
/// (under the server's preference namespace, so deleting the server wipes
/// it — A10), newest first, at most [searchHistoryMax] entries.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../../data/connection/stash_server.dart';
import '../../settings/prefs/app_preferences.dart';
import 'recent_scenes.dart';

/// Entries kept per server.
const int searchHistoryMax = 20;

/// [history] with [query] added at the front: trimmed, an earlier equal
/// entry (ignoring letter case) removed, cut to [searchHistoryMax].
/// Blank queries change nothing. O(max).
List<String> withSearch(List<String> history, String query) {
  final String q = query.trim();
  if (q.isEmpty) return history;
  final String lower = q.toLowerCase();
  return <String>[
    q,
    ...history.where((String h) => h.toLowerCase() != lower),
  ].take(searchHistoryMax).toList(growable: false);
}

/// Reads and writes one server's list in shared preferences.
class SearchHistoryStore {
  SearchHistoryStore(this.serverId, this._preferences);

  final String serverId;
  final Future<SharedPreferences> Function() _preferences;

  static const String keySuffix = 'search.history';

  String get key => '${ServerRegistry.serverPrefix(serverId)}$keySuffix';

  Future<List<String>> read() async {
    final SharedPreferences p = await _preferences();
    final String? raw = p.getString(key);
    if (raw == null) return const <String>[];
    try {
      final Object? v = jsonDecode(raw);
      if (v is! List) return const <String>[];
      return <String>[
        for (final Object? e in v)
          if (e is String && e.trim().isNotEmpty) e,
      ].take(searchHistoryMax).toList(growable: false);
    } on FormatException {
      return const <String>[];
    }
  }

  Future<void> write(List<String> entries) async {
    final SharedPreferences p = await _preferences();
    if (entries.isEmpty) {
      await p.remove(key);
    } else {
      await p.setString(key, jsonEncode(entries));
    }
  }
}

/// The active server's recent searches. Adding respects Settings > Search
/// > "Remember searches"; removing and clearing always work.
class SearchHistoryController extends Notifier<List<String>> {
  SearchHistoryStore? _store;
  Future<void> _pending = Future<void>.value();

  @override
  List<String> build() {
    final StashServer? server = ref.watch(activeServerProvider);
    final Future<SharedPreferences> Function() prefs = ref.watch(
      appPreferencesStorageProvider,
    );
    final SearchHistoryStore? store = server == null
        ? null
        : SearchHistoryStore(server.id, prefs);
    _store = store;
    if (store != null) {
      store.read().then((List<String> stored) {
        if (!ref.mounted || !identical(_store, store)) return;
        if (state.isEmpty) {
          state = stored;
          return;
        }
        // Searched before the stored list arrived: keep both.
        List<String> merged = stored;
        for (final String q in state.reversed) {
          merged = withSearch(merged, q);
        }
        _set(merged);
      }, onError: (Object e) => logger.warn('Search history unreadable: $e'));
    }
    return const <String>[];
  }

  /// Records [query] as the newest search (no-op when history is off).
  void add(String query) {
    if (!ref.read(searchPreferencesProvider).keepHistory) return;
    _set(withSearch(state, query));
  }

  void remove(String query) =>
      _set(<String>[...state.where((String h) => h != query)]);

  /// Clears the recent searches and the recently opened scene titles
  /// (Settings > "Clear search history", the recents "Clear").
  void clear() {
    _set(const <String>[]);
    ref.read(recentScenesProvider.notifier).clear();
  }

  void _set(List<String> next) {
    if (next == state) return;
    state = next;
    final SearchHistoryStore? store = _store;
    if (store == null) return;
    // Writes are chained so the last one always wins.
    _pending = _pending
        .then((_) => store.write(next))
        .catchError((Object e) => logger.warn('Search history not saved: $e'));
  }

  /// Completes when every write so far has finished (tests).
  Future<void> get flushed => _pending;
}

final NotifierProvider<SearchHistoryController, List<String>>
searchHistoryProvider = NotifierProvider<SearchHistoryController, List<String>>(
  SearchHistoryController.new,
);
