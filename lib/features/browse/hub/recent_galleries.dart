/// Local gallery play history for the hub's "Recently played galleries"
/// module (D72.3): Stash keeps no gallery history, so the app records the
/// gallery id and the time whenever a gallery is opened (its images in the
/// viewer, or its page), newest first, at most [recentGalleriesCap], per
/// server, on this device only.
///
/// Stored as one small JSON value under the server's preference prefix
/// (O([recentGalleriesCap]) ids, under 3 KB). Nothing reaches the server.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;

/// Most galleries remembered per server.
const int recentGalleriesCap = 50;

/// One opened gallery.
@immutable
class RecentGallery {
  const RecentGallery(this.id, this.at);

  final String id;
  final DateTime at;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    't': at.millisecondsSinceEpoch,
  };

  static RecentGallery? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? t = raw['t'];
    if (id is! String || id.isEmpty || t is! int) return null;
    return RecentGallery(id, DateTime.fromMillisecondsSinceEpoch(t));
  }
}

/// One server's gallery history, newest first. Immutable.
class RecentGalleriesState {
  const RecentGalleriesState({
    this.loaded = false,
    this.entries = const <RecentGallery>[],
  });

  final bool loaded;
  final List<RecentGallery> entries;

  List<String> get ids => <String>[for (final RecentGallery e in entries) e.id];

  /// [id] opened at [at]: moved to the front, the list capped.
  RecentGalleriesState record(String id, DateTime at) => RecentGalleriesState(
    loaded: loaded,
    entries: List<RecentGallery>.unmodifiable(
      <RecentGallery>[
        RecentGallery(id, at),
        for (final RecentGallery e in entries)
          if (e.id != id) e,
      ].take(recentGalleriesCap),
    ),
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'v': 1,
    'galleries': <Object?>[for (final RecentGallery e in entries) e.toJson()],
  };

  static RecentGalleriesState fromJson(Object? raw) {
    final List<RecentGallery> list = <RecentGallery>[];
    if (raw is Map && raw['galleries'] is List) {
      final Set<String> seen = <String>{};
      for (final Object? e in raw['galleries'] as List<Object?>) {
        final RecentGallery? g = RecentGallery.fromJson(e);
        if (g != null && seen.add(g.id)) list.add(g);
        if (list.length == recentGalleriesCap) break;
      }
    }
    return RecentGalleriesState(
      loaded: true,
      entries: List<RecentGallery>.unmodifiable(list),
    );
  }
}

/// Reads and writes one server's gallery history.
class RecentGalleriesStore {
  RecentGalleriesStore(this.serverId, this._preferences);

  final String serverId;
  final Future<SharedPreferences> Function() _preferences;

  static const String keySuffix = 'gallery.recent';

  String get key => '${ServerRegistry.serverPrefix(serverId)}$keySuffix';

  Future<RecentGalleriesState> read() async {
    final String? raw = (await _preferences()).getString(key);
    if (raw == null) return const RecentGalleriesState(loaded: true);
    try {
      return RecentGalleriesState.fromJson(jsonDecode(raw));
    } on FormatException {
      return const RecentGalleriesState(loaded: true);
    }
  }

  Future<void> write(RecentGalleriesState s) async =>
      (await _preferences()).setString(key, jsonEncode(s.toJson()));
}

/// The active server's gallery history. Without a server nothing is kept.
class RecentGalleriesController extends Notifier<RecentGalleriesState> {
  RecentGalleriesStore? _store;
  Future<void> _pending = Future<void>.value();

  /// Clock (tests).
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @override
  RecentGalleriesState build() {
    final String? id = ref.watch(activeServerProvider.select((s) => s?.id));
    final Future<SharedPreferences> Function() prefs = ref.watch(
      appPreferencesStorageProvider,
    );
    if (id == null) {
      _store = null;
      return const RecentGalleriesState(loaded: true);
    }
    final RecentGalleriesStore store = RecentGalleriesStore(id, prefs);
    _store = store;
    store
        .read()
        .catchError((Object e) {
          logger.warn('Gallery history unreadable: $e');
          return const RecentGalleriesState(loaded: true);
        })
        .then((RecentGalleriesState stored) {
          if (!ref.mounted || !identical(_store, store)) return;
          // Opens recorded before the stored value arrived come first.
          RecentGalleriesState merged = stored;
          for (final RecentGallery e in state.entries.reversed) {
            merged = merged.record(e.id, e.at);
          }
          state = merged;
          if (state.entries.isNotEmpty) _write(state);
        });
    return const RecentGalleriesState();
  }

  /// Gallery [id] was opened now.
  void record(String id) {
    if (id.isEmpty || _store == null) return;
    state = state.record(id, now());
    if (state.loaded) _write(state);
  }

  void _write(RecentGalleriesState s) {
    final RecentGalleriesStore? store = _store;
    if (store == null) return;
    _pending = _pending
        .then((_) => store.write(s))
        .catchError((Object e) => logger.warn('Gallery history not saved: $e'));
  }

  /// Completes when every write so far has finished (tests).
  Future<void> get flushed => _pending;
}

final NotifierProvider<RecentGalleriesController, RecentGalleriesState>
recentGalleriesProvider =
    NotifierProvider<RecentGalleriesController, RecentGalleriesState>(
      RecentGalleriesController.new,
    );
