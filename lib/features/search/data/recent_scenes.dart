/// Scenes opened lately on this device (D92 Q2 C): the local history the
/// suggestions draw scene titles from, so typing a title finds "that scene
/// I watched" with no server read (a title lookup is a full scan of the
/// scene table, D88.13).
///
/// One list per server (under the server's preference namespace, like
/// recent searches), newest first, at most [recentScenesMax] entries;
/// recording and filtering are O(max). Settings > Search > "Remember
/// searches" off means nothing is recorded, nothing is shown, and what was
/// stored is wiped; "Clear search history" clears these titles too.
///
/// The one recording point is the scene detail load
/// (`SceneDetailController`): the watch page and the scene page both load a
/// scene through it, so every open (Browse, For you, entity pages,
/// galleries, Feed, Reels, deep links, queue advance) is recorded there.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../settings/prefs/app_preferences.dart';
import '../domain/search_rank.dart';

/// Scenes kept per server.
const int recentScenesMax = 20;

/// Recent scene titles shown in one suggestion list.
const int recentSceneSuggestions = 2;

/// One scene opened on this device: what a suggestion row shows and what
/// opening it again needs.
class RecentScene {
  const RecentScene({
    required this.id,
    required this.title,
    required this.openedAtMs,
    this.imageUrl,
    this.durationSeconds,
    this.performer,
  });

  final String id;
  final String title;
  final int openedAtMs;
  final String? imageUrl;
  final double? durationSeconds;

  /// The first performer's name (the row's "Scene · 24:24 · Name" line).
  final String? performer;

  /// The scene as a list item (for the row's picture and for opening it).
  BrowseItem get item => BrowseItem(
    id: id,
    kind: BrowseKind.scene,
    title: title,
    imageUrl: imageUrl,
    durationSeconds: durationSeconds,
    performers: <PerformerRef>[
      if (performer != null && performer!.isNotEmpty)
        PerformerRef(id: '', name: performer!),
    ],
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'at': openedAtMs,
    if (imageUrl != null) 'img': imageUrl,
    if (durationSeconds != null) 'dur': durationSeconds,
    if (performer != null) 'perf': performer,
  };

  static RecentScene? fromJson(Object? v) {
    if (v is! Map) return null;
    final Object? id = v['id'];
    final Object? title = v['title'];
    final Object? at = v['at'];
    if (id is! String || id.isEmpty || title is! String || title.isEmpty) {
      return null;
    }
    final Object? img = v['img'];
    final Object? dur = v['dur'];
    final Object? perf = v['perf'];
    return RecentScene(
      id: id,
      title: title,
      openedAtMs: at is int ? at : 0,
      imageUrl: img is String ? img : null,
      durationSeconds: dur is num ? dur.toDouble() : null,
      performer: perf is String ? perf : null,
    );
  }
}

/// [list] with [scene] at the front (an earlier entry of the same id
/// removed), cut to [recentScenesMax]. O(max).
List<RecentScene> withRecentScene(List<RecentScene> list, RecentScene scene) =>
    <RecentScene>[
      scene,
      ...list.where((RecentScene r) => r.id != scene.id),
    ].take(recentScenesMax).toList(growable: false);

/// The entries of [list] whose title matches the typed [q] (every word in
/// the title, or a name-rank match), newest first, at most [limit]. Runs on
/// every keystroke over ≤ [recentScenesMax] entries.
List<RecentScene> matchingRecentScenes(
  List<RecentScene> list,
  String q, {
  int limit = recentSceneSuggestions,
}) {
  final List<String> words = q
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList(growable: false);
  if (words.isEmpty) return const <RecentScene>[];
  return <RecentScene>[
    for (final RecentScene r in list)
      if (words.every(r.title.toLowerCase().contains) ||
          searchNameRank(r.title, q) != null)
        r,
  ].take(limit).toList(growable: false);
}

/// Reads and writes one server's list in shared preferences.
class RecentScenesStore {
  RecentScenesStore(this.serverId, this._preferences);

  final String serverId;
  final Future<SharedPreferences> Function() _preferences;

  static const String keySuffix = 'search.recentScenes';

  String get key => '${ServerRegistry.serverPrefix(serverId)}$keySuffix';

  Future<List<RecentScene>> read() async {
    final SharedPreferences p = await _preferences();
    final String? raw = p.getString(key);
    if (raw == null) return const <RecentScene>[];
    try {
      final Object? v = jsonDecode(raw);
      if (v is! List) return const <RecentScene>[];
      return <RecentScene>[
        for (final Object? e in v)
          if (RecentScene.fromJson(e) case final RecentScene r) r,
      ].take(recentScenesMax).toList(growable: false);
    } on FormatException {
      return const <RecentScene>[];
    }
  }

  Future<void> write(List<RecentScene> entries) async {
    final SharedPreferences p = await _preferences();
    if (entries.isEmpty) {
      await p.remove(key);
    } else {
      await p.setString(
        key,
        jsonEncode(<Object?>[for (final RecentScene r in entries) r.toJson()]),
      );
    }
  }
}

/// The active server's recently opened scenes.
class RecentScenesController extends Notifier<List<RecentScene>> {
  RecentScenesStore? _store;
  Future<void> _pending = Future<void>.value();

  /// Completes when the stored list has been read (records wait for it, so
  /// the first record never rewrites the list from a partial state).
  Future<void> _loaded = Future<void>.value();
  bool _ready = true;

  @override
  List<RecentScene> build() {
    final bool keep = ref.watch(
      searchPreferencesProvider.select((SearchPreferences p) => p.keepHistory),
    );
    final StashServer? server = ref.watch(activeServerProvider);
    final Future<SharedPreferences> Function() prefs = ref.watch(
      appPreferencesStorageProvider,
    );
    final RecentScenesStore? store = server == null
        ? null
        : RecentScenesStore(server.id, prefs);
    _store = store;
    if (!keep) {
      // History is off: nothing shown, and what was stored is wiped.
      _ready = true;
      _loaded = Future<void>.value();
      if (store != null) {
        _pending = _pending
            .then((_) => store.write(const <RecentScene>[]))
            .catchError((Object e) => logger.warn('Recent scenes: $e'));
      }
      return const <RecentScene>[];
    }
    if (store != null) {
      _ready = false;
      _loaded = store.read().then(
        (List<RecentScene> stored) {
          _ready = true;
          if (!ref.mounted || !identical(_store, store)) return;
          state = stored;
        },
        onError: (Object e) {
          _ready = true;
          logger.warn('Recent scenes unreadable: $e');
        },
      );
    } else {
      _ready = true;
      _loaded = Future<void>.value();
    }
    return const <RecentScene>[];
  }

  /// Records [item] (a scene) as the newest opened one; other kinds and
  /// untitled scenes are ignored. No-op when history is off.
  void record(BrowseItem item) {
    if (item.kind != BrowseKind.scene || item.title.trim().isEmpty) return;
    if (!ref.read(searchPreferencesProvider).keepHistory) return;
    if (_ready) {
      _add(item);
      return;
    }
    // The stored list is still being read: add after it landed.
    final RecentScenesStore? store = _store;
    _loaded.then((_) {
      if (ref.mounted && identical(_store, store)) _add(item);
    });
  }

  void _add(BrowseItem item) {
    _set(
      withRecentScene(
        state,
        RecentScene(
          id: item.id,
          title: item.title,
          openedAtMs: DateTime.now().millisecondsSinceEpoch,
          imageUrl: item.imageUrl,
          durationSeconds: item.durationSeconds,
          performer: item.performers.isEmpty
              ? null
              : item.performers.first.name,
        ),
      ),
    );
  }

  void clear() => _set(const <RecentScene>[]);

  void _set(List<RecentScene> next) {
    state = next;
    final RecentScenesStore? store = _store;
    if (store == null) return;
    // Writes are chained so the last one always wins.
    _pending = _pending
        .then((_) => store.write(next))
        .catchError((Object e) => logger.warn('Recent scenes not saved: $e'));
  }

  /// Completes when every write so far has finished (tests).
  Future<void> get flushed => _pending;
}

final NotifierProvider<RecentScenesController, List<RecentScene>>
recentScenesProvider =
    NotifierProvider<RecentScenesController, List<RecentScene>>(
      RecentScenesController.new,
    );
