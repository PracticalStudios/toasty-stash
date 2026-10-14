import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart';
import '../../../data/local/json_snapshot_store.dart';
import '../data/browse_source.dart';
import '../domain/saved_filter.dart';
import '../hub/hub_queries.dart'
    show
        hubClockProvider,
        hubFavoritesFilter,
        hubOrganizedFilter,
        hubStatsProvider,
        hubUnratedFilter,
        hubWeekFilter;
import '../model/browse_kind.dart';
import 'browse_controller.dart' show browseTotalProvider;

// The library's last known numbers per server ("library book"): the Browse
// kind totals, the hub's Library stats cells, saved-filter match counts and
// Settings > Statistics. Read from disk when a server becomes active, shown
// at once, refreshed in the background (owner 2026-10-09).
//
// Rules (plan `library-counts-cache-20261009.md`):
// - only answered, typed values are recorded; a failure, a stat that was
//   not asked for or a missing source never writes a number (no false 0);
// - a number tagged with another server than the book's is dropped (A10:
//   server A's number never shows on server B, also while a provider that
//   still holds A's value reloads for B);
// - separate from the session's 64-entry count memo
//   (`EntityRepository._counts`): `invalidateCounts` does not touch it.
//
// Stored under [libraryCountsSnapshotName], one file per server.

/// On-disk format version; any other version reads as an empty book.
const int libraryCountsVersion = 1;

/// Most entries kept per server (least recently answered go first).
const int libraryCountsMaxEntries = 400;

/// A visit refreshes the book only when its last pass is older than this.
const Duration libraryCountsStaleAfter = Duration(seconds: 60);

/// Book key of the unfiltered total of [kind] (`lib.scene`, ...).
String libraryKindKey(BrowseKind kind) => 'lib.${kind.segment}';

/// Book key of a saved filter's match count: by its server id, never by the
/// [SavedFilter] object (it has no `==`).
String librarySavedKey(SavedFilter f) =>
    'saved.${f.id ?? '${f.modeWire}:${f.name}'}';

/// Book keys of the hub's scene stats.
const String libraryWeekKey = 'lib.scene.week';
const String libraryOrganizedKey = 'lib.scene.organized';
const String libraryFavoritesKey = 'lib.scene.favorites';
const String libraryUnratedKey = 'lib.scene.unrated';
const String libraryRuntimeKey = 'lib.scene.runtime';
const String libraryStorageKey = 'lib.scene.storage';

/// One server's book: [serverId] ('' = no server) and its numbers.
@immutable
class LibraryBook {
  const LibraryBook(this.serverId, [this.entries = const <String, num>{}]);

  final String serverId;

  /// Key -> last answered number.
  final Map<String, num> entries;

  /// The last answer for [key], or null when it was never counted here.
  num? value(String key) => entries[key];

  int? count(String key) => entries[key]?.toInt();
}

/// The server a [BrowseSource] reads from, or null for a source with no
/// server identity (tests' fakes: trusted as the active one).
String? librarySourceServer(BrowseSource? src) =>
    src is SessionBrowseSource ? src.session.server.id : null;

/// Whether automatic passes (session open, visit, job finished, server
/// back, pull) run for [src]. Only real sessions by default, so a test's
/// fake source is not asked for counts it did not expect; tests override.
final Provider<bool Function(BrowseSource src)>
libraryCountsPassEnabledProvider = Provider<bool Function(BrowseSource src)>(
  (Ref ref) =>
      (BrowseSource src) => src is SessionBrowseSource,
);

/// Clock of the 60 s staleness rule (tests override it).
final Provider<DateTime Function()> libraryCountsClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

class LibraryCountsController extends Notifier<LibraryBook> {
  /// Order of last answers (LRU) of the current book.
  final LinkedHashMap<String, num> _lru = LinkedHashMap<String, num>();
  Future<void>? _pass;
  final Map<String, DateTime> _lastPass = <String, DateTime>{};
  int _generation = 0;

  // A refresh asked for while a pass runs: one more pass follows, with the
  // strongest arguments asked (single flight, requests coalesce).
  bool _rerun = false;
  _Drop _rerunDrop = _Drop.none;
  bool _rerunReread = false;

  /// What the current book has to write. One per book (server and
  /// generation): a switch or credentials change starts a new one, so a
  /// write still queued for the old book writes only the old book's answers
  /// under the old server's id (never A's numbers into B's file).
  _PendingWrite _pending = _PendingWrite();

  @override
  LibraryBook build() {
    final String id = ref.watch(activeServerProvider)?.id ?? '';
    // D113.2: a credentials change empties the book (on disk through
    // signInSnapshotNames); read it again after that write.
    final int revision = ref.watch(credentialsRevisionProvider);
    _generation++;
    _lru.clear();
    _pass = null;
    _rerun = false;
    _rerunDrop = _Drop.none;
    _rerunReread = false;
    _pending = _PendingWrite();
    // The book this run last held for [id] shows at once (also when the
    // provider rebuilds only when it is next read); the disk read below
    // merges the stored numbers under it. A credentials change forgets
    // every book in memory too (D113.2).
    final LibraryBooksMemory memory = ref.read(libraryBooksMemoryProvider);
    if (memory.revision != revision) {
      memory
        ..revision = revision
        ..books.clear();
    }
    if (id.isEmpty) return const LibraryBook('');
    final Map<String, num>? kept = memory.books[id];
    if (kept != null) _lru.addAll(kept);
    unawaited(_load(id, _generation));
    return LibraryBook(id, Map<String, num>.unmodifiable(_lru));
  }

  /// A server was deleted: its numbers leave memory (server ids are the
  /// address's hash, so the same address added again would otherwise show
  /// the deleted server's book), and until it is added again no answer is
  /// recorded or written for it (a late count answer must not recreate the
  /// wiped file). Call first thing when deleting.
  void forget(String serverId) {
    if (serverId.isEmpty) return;
    ref.read(libraryBooksMemoryProvider).forget(serverId);
    _lastPass.remove(serverId);
    if (state.serverId == serverId) {
      _lru.clear();
      _pending = _PendingWrite();
      if (state.entries.isNotEmpty) state = LibraryBook(serverId);
    }
  }

  /// [serverId] is a configured server again (added, or a delete failed):
  /// its book takes answers once more.
  void unforget(String serverId) {
    ref.read(libraryBooksMemoryProvider).unforget(serverId);
    // A failed delete of the shown server: forget() emptied its book in
    // memory, the file on disk is intact: read it again.
    if (serverId.isNotEmpty && state.serverId == serverId) {
      unawaited(_load(serverId, _generation));
    }
  }

  bool _isForgotten(String id) =>
      ref.read(libraryBooksMemoryProvider).forgotten.contains(id);

  /// Keeps the current book in memory for the next time its server is
  /// active in this run.
  void _remember(String id) {
    if (id.isEmpty || _isForgotten(id)) return;
    ref.read(libraryBooksMemoryProvider).books[id] = Map<String, num>.of(_lru);
  }

  JsonSnapshotStore get _store => ref.read(jsonSnapshotStoreProvider);

  Future<void> _load(String id, int generation) async {
    final JsonSnapshotStore store = _store;
    Object? json;
    try {
      await snapshotWritesDone(store, libraryCountsSnapshotName, id);
      json = await store.read(libraryCountsSnapshotName, id);
    } on Object {
      json = null;
    }
    // A switch (or credentials change) mid-read started another book: this
    // read and the answers recorded so far belong to the old one.
    if (!ref.mounted ||
        generation != _generation ||
        state.serverId != id ||
        _isForgotten(id)) {
      return;
    }
    final Map<String, num> disk = libraryBookFromJson(json);
    if (disk.isNotEmpty) {
      // Answers that landed while the file was read are newer: they win.
      final Map<String, num> live = Map<String, num>.of(_lru);
      _lru
        ..clear()
        ..addAll(disk);
      for (final MapEntry<String, num> e in live.entries) {
        _lru.remove(e.key);
        _lru[e.key] = e.value;
      }
      _trim();
      _remember(id);
      state = LibraryBook(id, Map<String, num>.unmodifiable(_lru));
    }
  }

  /// Records answered numbers read from [sourceServer] (null: the active
  /// one). Dropped when the book belongs to another server. Unchanged
  /// numbers neither rebuild nor write.
  void record(String? sourceServer, Map<String, num> answers) {
    final String id = state.serverId;
    if (answers.isEmpty) return;
    if (sourceServer != null && sourceServer != id) return;
    if (_isForgotten(id)) return;
    bool changed = false;
    for (final MapEntry<String, num> e in answers.entries) {
      final num? before = _lru.remove(e.key);
      _lru[e.key] = e.value;
      if (before != e.value) changed = true;
    }
    _trim();
    if (!changed) return;
    _remember(id);
    state = LibraryBook(id, Map<String, num>.unmodifiable(_lru));
    _save(id, _generation);
  }

  void _trim() {
    while (_lru.length > libraryCountsMaxEntries) {
      _lru.remove(_lru.keys.first);
    }
  }

  /// One queued write at a time per book; it writes the book's answers as
  /// they are when the write runs, so a burst of answers costs one write.
  /// The write reads the stored book first and merges the answers into it
  /// (newer answers win): an answer recorded before the disk read of
  /// [_load] ended never replaces the stored numbers with the few answers
  /// known so far. Reads and writes share the per-entry queue, so the
  /// stored book read here is never older than a queued write.
  void _save(String id, int generation) {
    // No server id ('' = a source with no server, tests): memory only.
    if (id.isEmpty || _isForgotten(id)) return;
    final _PendingWrite pending = _pending..entries = Map<String, num>.of(_lru);
    if (pending.queued) return;
    pending.queued = true;
    final JsonSnapshotStore store = _store;
    unawaited(
      queueSnapshotWrite(store, libraryCountsSnapshotName, id, () async {
        pending.queued = false;
        // Deleted since this write was queued: nothing may recreate the file.
        if (!ref.mounted || _isForgotten(id) || generation != _generation) {
          return;
        }
        final Map<String, num> answers = pending.entries;
        final LinkedHashMap<String, num> merged = LinkedHashMap<String, num>.of(
          libraryBookFromJson(await store.read(libraryCountsSnapshotName, id)),
        );
        for (final MapEntry<String, num> e in answers.entries) {
          merged
            ..remove(e.key)
            ..[e.key] = e.value;
        }
        while (merged.length > libraryCountsMaxEntries) {
          merged.remove(merged.keys.first);
        }
        await store.write(
          libraryCountsSnapshotName,
          id,
          libraryBookToJson(merged),
        );
      }),
    );
  }

  /// A visit: refreshes only when the last pass on this server is older
  /// than [libraryCountsStaleAfter] (or there was none).
  Future<void> refreshIfStale() {
    final DateTime? last = _lastPass[state.serverId];
    final DateTime now = ref.read(libraryCountsClockProvider)();
    if (last != null && now.difference(last) < libraryCountsStaleAfter) {
      return Future<void>.value();
    }
    // Only the eight unfiltered kind totals and the hub's four filtered
    // scene counts are asked again: the other filtered counts of list pages
    // and Home rows stay memoized (a large library would count them all
    // again on every visit).
    return _refresh(_Drop.kindTotals, true);
  }

  /// One background pass (single flight: a call while one runs asks for one
  /// more pass after it, with the strongest arguments of all such calls).
  /// [dropCounts] empties the session's count memo first so the answers
  /// are fresh; [reread] makes the readers ask again. A pull that already
  /// did both (D210) passes false for each: the pass then only waits for
  /// the kind totals and restarts the 60 s clock.
  Future<void> refresh({bool dropCounts = true, bool reread = true}) =>
      _refresh(dropCounts ? _Drop.all : _Drop.none, reread);

  Future<void> _refresh(_Drop drop, bool reread) {
    final Future<void>? running = _pass;
    if (running == null) return _pass = _runAll(drop, reread);
    _rerun = true;
    if (drop.index > _rerunDrop.index) _rerunDrop = drop;
    _rerunReread = _rerunReread || reread;
    return running;
  }

  Future<void> _runAll(_Drop drop, bool reread) async {
    final int generation = _generation;
    try {
      while (true) {
        await _runPass(drop, reread);
        if (!_rerun || generation != _generation) break;
        drop = _rerunDrop;
        reread = _rerunReread;
        _rerun = false;
        _rerunDrop = _Drop.none;
        _rerunReread = false;
      }
    } finally {
      if (generation == _generation) _pass = null;
    }
  }

  Future<void> _runPass(_Drop drop, bool reread) async {
    // Never inside a build or a listener of another provider.
    await Future<void>.value();
    try {
      if (!ref.mounted) return;
      final BrowseSource? src = ref.read(browseSourceProvider);
      final String id = state.serverId;
      if (src == null || id.isEmpty) return;
      if (!ref.read(libraryCountsPassEnabledProvider)(src)) return;
      final String? from = librarySourceServer(src);
      // The session of the previous server is still open: not this book's.
      if (from != null && from != id) return;
      _lastPass[id] = ref.read(libraryCountsClockProvider)();
      if (drop == _Drop.all) {
        src.invalidateCounts();
      } else if (drop == _Drop.kindTotals) {
        if (src is KindTotalsSource) {
          src.invalidateKindTotals();
          final BrowseSource any = src;
          if (any is FilteredCountsSource) {
            final DateTime now = ref.read(hubClockProvider)();
            for (final Map<String, dynamic> f in <Map<String, dynamic>>[
              hubWeekFilter(now),
              hubOrganizedFilter(),
              hubFavoritesFilter(),
              hubUnratedFilter(),
            ]) {
              any.invalidateFilteredCount(BrowseKind.scene, f);
            }
          }
        } else {
          src.invalidateCounts();
        }
      }
      // Every reader records its own answers; the shown numbers stay until
      // then (and when a read fails).
      if (reread) {
        ref.invalidate(browseTotalProvider);
        ref.invalidate(hubStatsProvider);
      }
      await Future.wait(<Future<Object?>>[
        for (final BrowseKind k in BrowseKind.values)
          ref.read(browseTotalProvider(k).future),
      ]);
    } on Object {
      // A pass is only a refresh: what is shown stays.
    }
  }
}

/// How much of the session's count memo a pass empties first, weakest first.
enum _Drop { none, kindTotals, all }

/// Every server's book as this run last held it, and the credentials
/// revision they were read under.
class LibraryBooksMemory {
  int? revision;
  final Map<String, Map<String, num>> books = <String, Map<String, num>>{};

  /// Servers deleted in this run and not added again.
  final Set<String> forgotten = <String>{};

  /// A server was deleted: its numbers leave memory and no answer is
  /// recorded for it until [unforget]. Plain object, so a caller never has
  /// to build the controller (and its provider chain) for this.
  void forget(String serverId) {
    books.remove(serverId);
    forgotten.add(serverId);
  }

  /// The server is configured again (added, or its delete failed).
  void unforget(String serverId) => forgotten.remove(serverId);
}

final Provider<LibraryBooksMemory> libraryBooksMemoryProvider =
    Provider<LibraryBooksMemory>((Ref ref) => LibraryBooksMemory());

/// The answers one book still has to write (see [LibraryCountsController]).
class _PendingWrite {
  Map<String, num> entries = const <String, num>{};
  bool queued = false;
}

final NotifierProvider<LibraryCountsController, LibraryBook>
libraryCountsProvider = NotifierProvider<LibraryCountsController, LibraryBook>(
  LibraryCountsController.new,
);

/// The book's entries from disk JSON; damaged JSON or another version
/// reads as empty. Only numbers are kept.
Map<String, num> libraryBookFromJson(Object? json) {
  if (json is! Map || json['v'] != libraryCountsVersion) {
    return const <String, num>{};
  }
  final Object? entries = json['entries'];
  if (entries is! Map) return const <String, num>{};
  return <String, num>{
    for (final MapEntry<Object?, Object?> e in entries.entries)
      if (e.key is String && e.value is num) e.key! as String: e.value! as num,
  };
}

/// Disk JSON of a book's entries (oldest first, so the order is the LRU).
Map<String, Object?> libraryBookToJson(Map<String, num> entries) =>
    <String, Object?>{
      'v': libraryCountsVersion,
      'entries': Map<String, num>.of(entries),
    };

/// The total of [kind] for a widget: keeps the live read going (its answer
/// is recorded into the book) and shows only the book's number for the
/// active server, never a provider value kept from another server.
int? watchLibraryKindTotal(WidgetRef ref, BrowseKind kind) {
  ref.watch(browseTotalProvider(kind));
  return ref.watch(
    libraryCountsProvider.select(
      (LibraryBook b) => b.count(libraryKindKey(kind)),
    ),
  );
}
