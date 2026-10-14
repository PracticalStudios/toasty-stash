/// The server's folder tree for the task scope picker (D107), kept per
/// server so reopening the picker is instant.
///
/// One level is one `directory` read (`ServerSetupDirectory`,
/// [ServerTasksRepository.directory]); this cache keys each answer by the
/// normalized path it was read for, so a cached level is shown at once on
/// its next open and re-read in the background (once per open). A tree
/// is only adopted for the library roots it was read under, so a library
/// settings change never mixes two trees.
///
/// Disk: the same [JsonSnapshotStore] pattern as the Home snapshot
/// (`home_snapshot.dart`), entry name [folderTreeSnapshotName], one entry
/// per server; a missing, damaged or older entry reads as no snapshot.
///
/// Scope (D118.3): the whole tree under the library folders is fetched in
/// the background ([FolderTreeCache.crawl]) while a task page or the picker
/// is open: breadth-first, one `directory` read at a time with a pause
/// between reads (low priority), per server, cancelled when the last
/// holder lets go, the server changes or Refresh drops the levels. It stops
/// at the caps below (never evicting a level the user opened) and runs to
/// the end at most once per server per app run. Still display only: the
/// picker's + needs the server's fresh answer for the level on screen.
///
/// Size (r1 P2-2, raised for D118.3): at most [FolderTreeCache.maxLevels]
/// (5,000) levels and [FolderTreeCache.maxPaths] (50,000) child folders in
/// all; the least recently used levels go first when the user opens more.
/// At ~70 characters a path that is ~3.5 MB of JSON on disk and ~9 MB of
/// memory at most (the extra levels add ~1 MB of map entries over the old
/// 200-level cap), held only while a holder is open (the last one to close
/// writes what changed and lets go of the levels, [FolderTreeCache.release]).
/// A typical library (a few hundred folders) is tens of KB. A full crawl of
/// 5,000 levels is 5,000 reads (one `ReadDir` each on the server), about 5
/// minutes at the default pause; during it the file is written at most
/// every [FolderTreeCache.crawlWriteDelay] (r6 P3-4).
///
/// Cost per tap: a revalidated level that did not change writes nothing;
/// changes are written at most once per [FolderTreeCache.writeDelay] and
/// when the picker closes, encoded off the UI isolate when large (and a
/// large file is decoded off it, [FileJsonSnapshotStore]).
library;

import 'dart:async';
import 'dart:collection' show Queue;
import 'dart:convert';

import 'package:flutter/foundation.dart' show compute, listEquals;

import '../../../core/result.dart';
import '../../../data/connection/server_setup_models.dart' show ServerDirectory;
import '../../../data/local/json_snapshot_store.dart';
import '../../../data/models/admin/server_tasks.dart' show serverIsWindows;
import '../domain/clean_findings.dart'
    show isStrictlyWithinServerPath, normalizeServerPath;

export '../../../data/local/json_snapshot_store.dart'
    show folderTreeSnapshotName;

/// Bump when the JSON below changes shape: older snapshots are ignored.
const int folderTreeVersion = 1;

/// The folder-tree levels read for one server under one set of library
/// roots. [directories] is keyed by normalized path.
class FolderTree {
  const FolderTree({required this.roots, required this.directories});

  /// Library roots every level was read under.
  final List<String> roots;

  /// Normalized path -> the level's answer.
  final Map<String, ServerDirectory> directories;
}

/// [tree] as plain JSON; each answer keeps the normalized path it was read
/// for as its `key`.
Map<String, Object?> folderTreeJson(FolderTree tree) => <String, Object?>{
  'v': folderTreeVersion,
  'roots': tree.roots,
  'dirs': <Object?>[
    for (final MapEntry<String, ServerDirectory> e in tree.directories.entries)
      <String, Object?>{
        'key': e.key,
        'path': e.value.path,
        'parent': e.value.parent,
        'directories': e.value.directories,
      },
  ],
};

/// The tree of [json], or null when it is damaged or not a current snapshot.
FolderTree? folderTreeFromJson(Object? json) {
  try {
    if (json is! Map || json['v'] != folderTreeVersion) return null;
    final Object? roots = json['roots'];
    final Object? dirs = json['dirs'];
    if (roots is! List || dirs is! List) return null;
    final Map<String, ServerDirectory> out = <String, ServerDirectory>{};
    for (final Object? e in dirs) {
      final Map<Object?, Object?> m = e! as Map<Object?, Object?>;
      final Object? key = m['key'];
      final Object? path = m['path'];
      if (key is! String || path is! String) return null;
      out[key] = ServerDirectory(
        path: path,
        parent: m['parent'] as String?,
        directories: <String>[
          for (final Object? d
              in (m['directories'] as List<Object?>? ?? const <Object?>[]))
            d! as String,
        ],
      );
    }
    return FolderTree(
      roots: <String>[
        for (final Object? r in roots)
          if (r is String) r,
      ],
      directories: out,
    );
  } on Object {
    return null;
  }
}

/// [tree] encoded; top level so it can run on another isolate.
String _encodeFolderTree(FolderTree tree) => jsonEncode(folderTreeJson(tree));

/// One server's folder tree in memory, with the last one on disk.
///
/// Reads and writes are O(1) map work. A change marks the tree dirty; the
/// disk copy is written at most once per [writeDelay] (and on [flush],
/// [release] and [close]), through the entry's shared write queue so
/// writes never race a rename or another instance's clear. [close] (server
/// switch, app closing) writes what is pending and stops later writes;
/// [discard] also clears the stored tree for a credentials change
/// (sign-out). A caller must re-read this object's [serverId] before
/// trusting it.
class FolderTreeCache {
  FolderTreeCache({
    required JsonSnapshotStore store,
    required this.serverId,
    this.writeDelay = const Duration(seconds: 2),
    this.crawlPause = const Duration(milliseconds: 50),
    this.crawlWriteDelay = const Duration(seconds: 30),
  }) // A named parameter cannot be private.
    // ignore: prefer_initializing_formals
    : _store = store;

  /// Most levels kept (least recently used dropped first). D118.3: raised
  /// from 200 for the whole-tree crawl (memory cost in the file header).
  static const int maxLevels = 5000;

  /// Most child folders kept over all levels (least recently used levels
  /// dropped first; the level just read is always kept).
  static const int maxPaths = 50000;

  /// Trees with at least this many child folders are encoded off the UI
  /// isolate (~350 KB of JSON).
  static const int encodeOffThreadPaths = 5000;

  final JsonSnapshotStore _store;

  /// The server this tree belongs to; null = nothing is cached (no server).
  final String? serverId;

  /// How long changes wait before they are written (coalesced).
  final Duration writeDelay;

  /// D118.3: the crawl's pause between two reads (low priority).
  final Duration crawlPause;

  /// r6 P3-4: while a crawl runs, changes are written at most this often
  /// (and once when it ends), not every [writeDelay]: at the cap a crawl
  /// takes ~6 minutes, so ~12 writes growing to ~3.5 MB (under ~25 MB of
  /// flash writes per full crawl, instead of ~300 MB); a typical library
  /// (a few hundred folders) is crawled in seconds and written once.
  final Duration crawlWriteDelay;

  int _holds = 0;
  bool _crawling = false;
  bool _crawlDone = false;
  bool _crawlCapped = false;
  int _crawlToken = 0;
  Timer? _crawlTimer;
  Completer<void>? _crawlWait;

  /// Levels the crawl read in this app run (kept across [release], so a
  /// crawl cut short resumes without reading them again).
  final Set<String> _crawled = <String>{};

  /// D118.3: whether a crawl is running now (diagnostics and tests).
  bool get crawling => _crawling;

  /// D118.3: the crawl stopped at [maxLevels] / [maxPaths].
  bool get crawlCapped => _crawlCapped;

  // A map literal keeps insertion order: least recently used first.
  final Map<String, ServerDirectory> _directories = <String, ServerDirectory>{};
  int _paths = 0;
  List<String> _roots = const <String>[];

  /// The server's kind, from the library roots (r5 P3-7).
  bool get _win => serverIsWindows(_roots);
  bool _hydrating = false;
  bool _hydrated = false;
  bool _closed = false;
  bool _dirty = false;
  Timer? _timer;
  int _generation = 0;

  /// Whether this cache may read or write anything.
  bool get isEnabled => serverId != null && !_closed;

  /// Levels loaded now (diagnostics and tests).
  int get length => _directories.length;

  /// Child folders loaded now over all levels (diagnostics and tests).
  int get pathCount => _paths;

  /// Increases every time the loaded levels are dropped ([invalidate] or a
  /// library-roots change). A background revalidate captures this before its
  /// read and skips its [put] when it no longer matches, so its older answer
  /// cannot land after a newer one (Refresh).
  int get generation => _generation;

  /// Writes what is pending now and completes when every disk write
  /// scheduled so far was attempted; for tests, which check what a later
  /// [hydrate] reads.
  Future<void> get pendingWrites => flush();

  /// Reads the server's last tree from disk once and adopts its levels when
  /// they were read under [libraryRoots] (a changed library keeps nothing).
  /// Waits first for writes queued for this server's entry by any cache or
  /// by [forgetSignInSnapshots], so a sign-out's clear lands before this
  /// read (r1 P3-4).
  Future<void> hydrate(List<String> libraryRoots) async {
    final String? id = serverId;
    if (id == null || _closed || _hydrating || _hydrated) return;
    _hydrating = true;
    _ensureRoots(libraryRoots);
    final int generation = _generation;
    try {
      await snapshotWritesDone(_store, folderTreeSnapshotName, id);
      if (_closed) return;
      final Object? json = await _store.read(folderTreeSnapshotName, id);
      // Dropped (Refresh, discard) while reading: the stored tree is older.
      if (_closed || _generation != generation) return;
      final FolderTree? tree = folderTreeFromJson(json);
      if (tree == null) return;
      if (!_sameRoots(tree.roots, _roots)) return;
      // Stored oldest first; levels read while this ran stay newest.
      final Map<String, ServerDirectory> live = Map<String, ServerDirectory>.of(
        _directories,
      );
      _directories.clear();
      _paths = 0;
      for (final MapEntry<String, ServerDirectory> e
          in tree.directories.entries) {
        if (live.containsKey(e.key)) continue;
        _directories[e.key] = e.value;
        _paths += e.value.directories.length;
      }
      for (final MapEntry<String, ServerDirectory> e in live.entries) {
        _directories[e.key] = e.value;
        _paths += e.value.directories.length;
      }
      _trim(keep: null);
    } finally {
      _hydrating = false;
      _hydrated = true;
    }
  }

  /// The level read for [path] before, or null. [libraryRoots] is the
  /// picker's current library; different roots drop every level. For
  /// display only: the picker re-reads the level before a folder in it can
  /// be added.
  ServerDirectory? lookup(String path, {required List<String> libraryRoots}) {
    if (!isEnabled) return null;
    _ensureRoots(libraryRoots);
    final String key = normalizeServerPath(path, windows: _win);
    final ServerDirectory? hit = _directories.remove(key);
    if (hit != null) _directories[key] = hit; // most recently used
    return hit;
  }

  /// Keeps the answer the server gave for [path]. An answer equal to the
  /// kept one (the usual revalidate) writes nothing.
  void put(
    String path,
    ServerDirectory directory, {
    required List<String> libraryRoots,
  }) {
    if (!isEnabled) return;
    _ensureRoots(libraryRoots);
    final String key = normalizeServerPath(path, windows: _win);
    final ServerDirectory? old = _directories.remove(key);
    if (old != null && _same(old, directory)) {
      _directories[key] = old; // most recently used, nothing to write
      return;
    }
    _directories[key] = directory;
    _paths += directory.directories.length - (old?.directories.length ?? 0);
    _trim(keep: key);
    _persist();
  }

  /// Drops every level (the picker's Refresh, or the library roots
  /// changed). The disk copy is replaced by the next write.
  void invalidate() {
    if (!isEnabled) return;
    stopCrawl();
    _crawled.clear();
    _crawlDone = false;
    _crawlCapped = false;
    _generation++;
    _directories.clear();
    _paths = 0;
    _persist();
  }

  /// Writes a pending change now (see [pendingWrites]).
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    final String? id = serverId;
    if (id == null) return Future<void>.value();
    if (_dirty && !_closed) {
      _dirty = false;
      _write(
        id,
        FolderTree(
          roots: _roots,
          directories: Map<String, ServerDirectory>.of(_directories),
        ),
      );
    }
    return snapshotWritesDone(_store, folderTreeSnapshotName, id);
  }

  /// A task page or the picker is open and uses this cache (D118.3: the
  /// crawl runs while anyone holds it). Balanced by [release].
  void hold() => _holds++;

  /// A holder closed. When the last one lets go: stops the crawl, writes
  /// what changed and lets go of the levels (the next open reads them back
  /// from disk with [hydrate]).
  void release() {
    if (_holds > 0) _holds--;
    if (_holds > 0) return;
    stopCrawl();
    unawaited(flush());
    if (_closed) return;
    _directories.clear();
    _paths = 0;
    _hydrated = false;
  }

  /// D118.3: reads the whole tree under [libraryRoots] in the background,
  /// breadth-first, one [read] at a time with [crawlPause] between reads.
  /// Only folders strictly inside the level just read are followed (never
  /// above or outside a library folder). Stops when cancelled ([stopCrawl],
  /// [release] by the last holder, [close], [discard], [invalidate]), when
  /// the caps are reached (a level the user opened is never evicted for
  /// it), or when the tree is done; a done crawl is not repeated in this
  /// app run. A failed read skips that level. What it reads is display only.
  Future<void> crawl(
    Future<Result<ServerDirectory>> Function(String path) read, {
    required List<String> libraryRoots,
  }) async {
    if (!isEnabled || _crawling || _crawlDone) return;
    _crawling = true;
    final int token = ++_crawlToken;
    _ensureRoots(libraryRoots);
    final int generation = _generation;
    bool live() =>
        isEnabled && token == _crawlToken && _generation == generation;
    try {
      final Queue<String> level = Queue<String>.of(libraryRoots);
      final Set<String> seen = <String>{};
      while (level.isNotEmpty) {
        final String path = level.removeFirst();
        final String key = normalizeServerPath(path, windows: _win);
        if (!seen.add(key)) continue;
        List<String>? children;
        if (_crawled.contains(key) && _directories[key] != null) {
          children = _directories[key]!.directories;
        } else {
          if (_directories.length >= maxLevels || _paths >= maxPaths) {
            _crawlCapped = true;
            return;
          }
          await _pause();
          if (!live()) return;
          final Result<ServerDirectory> r = await read(path);
          if (!live()) return;
          if (r case Ok<ServerDirectory>(:final ServerDirectory value)) {
            final bool known = _directories.containsKey(key);
            if (!known &&
                (_directories.length + 1 > maxLevels ||
                    _paths + value.directories.length > maxPaths)) {
              _crawlCapped = true;
              return;
            }
            put(path, value, libraryRoots: libraryRoots);
            _crawled.add(key);
            children = value.directories;
          }
        }
        for (final String c in children ?? const <String>[]) {
          if (isStrictlyWithinServerPath(c, path, windows: _win)) level.add(c);
        }
      }
      _crawlDone = true;
    } finally {
      if (token == _crawlToken) {
        _crawling = false;
        // One write when the crawl ends (r6 P3-4).
        if (_dirty) unawaited(flush());
      }
    }
  }

  /// D118.3: cancels a running crawl (it resumes on the next [crawl]).
  void stopCrawl() {
    _crawlToken++;
    _crawling = false;
    _crawlTimer?.cancel();
    _crawlTimer = null;
    final Completer<void>? w = _crawlWait;
    _crawlWait = null;
    if (w != null && !w.isCompleted) w.complete();
  }

  Future<void> _pause() {
    final Completer<void> w = Completer<void>();
    _crawlWait = w;
    _crawlTimer = Timer(crawlPause, () {
      _crawlTimer = null;
      if (!w.isCompleted) w.complete();
    });
    return w.future;
  }

  /// The cache is done (server switched, signed out, app closing): what is
  /// pending is written, nothing after.
  void close() {
    stopCrawl();
    unawaited(flush());
    _closed = true;
  }

  /// Drops every level and empties the disk copy, even after [close]: a
  /// credentials change (sign-out, key removed) must not leave the old
  /// session's listings for a later [hydrate] of the same server to adopt.
  void discard() {
    stopCrawl();
    _crawled.clear();
    _crawlDone = false;
    _timer?.cancel();
    _timer = null;
    _dirty = false;
    _directories.clear();
    _paths = 0;
    _generation++;
    final String? id = serverId;
    if (id == null) return;
    _write(
      id,
      FolderTree(roots: _roots, directories: const <String, ServerDirectory>{}),
    );
  }

  /// Drops least recently used levels beyond [maxLevels] / [maxPaths],
  /// never [keep] (the level just read).
  void _trim({required String? keep}) {
    while (_directories.length > maxLevels ||
        (_paths > maxPaths && _directories.length > 1)) {
      String? oldest;
      for (final String k in _directories.keys) {
        if (k != keep) {
          oldest = k;
          break;
        }
      }
      if (oldest == null) return;
      final ServerDirectory? gone = _directories.remove(oldest);
      _paths -= gone?.directories.length ?? 0;
    }
  }

  void _ensureRoots(List<String> libraryRoots) {
    if (_sameRoots(libraryRoots, _roots)) return;
    _roots = List<String>.unmodifiable(libraryRoots);
    _generation++;
    _directories.clear();
    _paths = 0;
  }

  void _persist() {
    if (serverId == null || _closed) return;
    _dirty = true;
    _timer ??= Timer(
      _crawling ? crawlWriteDelay : writeDelay,
      () => unawaited(flush()),
    );
  }

  void _write(String id, FolderTree tree) {
    int paths = 0;
    for (final ServerDirectory d in tree.directories.values) {
      paths += d.directories.length;
    }
    final bool large = paths >= encodeOffThreadPaths;
    unawaited(
      queueSnapshotWrite(_store, folderTreeSnapshotName, id, () async {
        final Object json = large
            ? EncodedJson(await compute(_encodeFolderTree, tree))
            : folderTreeJson(tree);
        await _store.write(folderTreeSnapshotName, id, json);
      }),
    );
  }

  static bool _same(ServerDirectory a, ServerDirectory b) =>
      a.path == b.path &&
      a.parent == b.parent &&
      listEquals(a.directories, b.directories);

  static bool _sameRoots(List<String> a, List<String> b) {
    final Set<String> x = <String>{
      for (final String s in a)
        normalizeServerPath(s, windows: serverIsWindows(a)),
    };
    final Set<String> y = <String>{
      for (final String s in b)
        normalizeServerPath(s, windows: serverIsWindows(b)),
    };
    return x.length == y.length && x.containsAll(y);
  }
}
