/// The user's own Feed data per server (data safety, 2026-10-03): the
/// saved engine state JSON (likes D36.6 / D184, the For you learning, Feed
/// settings, More / Less). It lives in its own small SQLite file,
/// `feed-user-<hash>.sqlite`, next to the index file, because the index is
/// a rebuildable copy of the server's library that a schema change or
/// damage may throw away, and this data cannot be fetched again.
///
/// Rules:
/// * nothing here is ever dropped by an index schema change, an index
///   rebuild or index damage;
/// * a change to this file's layout is an in-place step in
///   [feedUserMigrations] plus a bump of [feedUserSchemaVersion], never a
///   drop;
/// * a damaged user file is kept as one `.damaged` copy, never only
///   deleted.
///
/// Upgrade from an index-only install: the first open copies the index's
/// legacy `state` rows into a temporary file and renames it into place
/// ([importLegacyFeedState]); the rename is the commit, so a crash at any
/// point either leaves no user file (the copy runs again from the intact
/// index) or a complete one (the copy never runs again, so it can never
/// overwrite newer data). The index drops its legacy table only once the
/// user file exists.
///
/// Memory and IO: one row of tens of KB (the state JSON) read or written
/// per call; the one-time copy reads the same row from the index.
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../../core/logging.dart';
import '../engine/feed_engine.dart' show FeedConstants;
import 'feed_index_database.dart';
import 'feed_index_schema.dart' show feedLegacyStateTable;

/// Layout version of the user file (`user_meta.schema_version`).
///
/// RULE: bumping it requires a step in [feedUserMigrations] for every
/// version in between (in place: ADD a table or column, or rewrite rows;
/// never DROP or DELETE user data) and an upgrade test that opens a file
/// of the previous version and finds the user's state unchanged.
const int feedUserSchemaVersion = 1;

/// In-place upgrade steps: the key is the version a step upgrades FROM
/// (`n` → `n + 1`). Run in one transaction with the version write, so a
/// crash mid-upgrade leaves the old version and its data as they were.
const Map<int, List<String>> feedUserMigrations = <int, List<String>>{};

/// `user_meta` keys.
abstract final class FeedUserMetaKeys {
  static const String schemaVersion = 'schema_version';

  /// Where the first contents came from: `index` (copied from an index
  /// file of the old layout) or `none` (a fresh store).
  static const String importedFrom = 'imported_from';
}

/// The user file's tables (`IF NOT EXISTS`).
const List<String> feedUserTableStatements = <String>[
  'CREATE TABLE IF NOT EXISTS user_state '
      '(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
  'CREATE TABLE IF NOT EXISTS user_meta '
      '(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
];

/// The user file's database (plain SQL, no generated tables).
class FeedUserDatabase extends GeneratedDatabase {
  FeedUserDatabase(super.executor);

  /// A private in-memory store (tests, and an index opened without one).
  factory FeedUserDatabase.memory() =>
      FeedUserDatabase(NativeDatabase.memory());

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      const <TableInfo<Table, Object?>>[];

  /// Drift's own version stays 1 forever: the layout version lives in
  /// `user_meta` ([feedUserSchemaVersion]). Bumping this number makes drift
  /// run a migration with no strategy and the Feed could never open (pinned
  /// by test/architecture/feed_db_schema_version_test.dart).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {},
    beforeOpen: (OpeningDetails details) => prepareUserSchema(),
  );

  /// Creates the tables on a new file and upgrades an older one in place.
  /// A current file is only read. A file from a newer app version is left
  /// as it is (its data is never rewritten by older code).
  Future<void> prepareUserSchema() async {
    final int? stored = await storedUserVersion();
    if (stored != null && stored >= feedUserSchemaVersion) return;
    // One SQLite transaction (plain BEGIN / COMMIT: this runs while drift
    // is still opening the connection, where its own transaction() is not
    // used), so a crash mid-upgrade leaves the old version and its data.
    await customStatement('BEGIN IMMEDIATE');
    try {
      for (final String s in feedUserTableStatements) {
        await customStatement(s);
      }
      for (
        int v = stored ?? feedUserSchemaVersion;
        v < feedUserSchemaVersion;
        v++
      ) {
        for (final String s in feedUserMigrations[v] ?? const <String>[]) {
          await customStatement(s);
        }
      }
      await customStatement(
        'INSERT OR REPLACE INTO user_meta (key, value) VALUES (?, ?)',
        <Object>[FeedUserMetaKeys.schemaVersion, '$feedUserSchemaVersion'],
      );
      await customStatement('COMMIT');
    } catch (_) {
      try {
        await customStatement('ROLLBACK');
      } catch (_) {
        // The failed statement already ended the transaction.
      }
      rethrow;
    }
  }

  /// The stored layout version; null on a new file.
  Future<int?> storedUserVersion() async {
    final List<QueryRow> t = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name = 'user_meta'",
    ).get();
    if (t.isEmpty) return null;
    final List<QueryRow> v = await customSelect(
      'SELECT value FROM user_meta WHERE key = ?',
      variables: <Variable<Object>>[
        Variable<String>(FeedUserMetaKeys.schemaVersion),
      ],
    ).get();
    return v.isEmpty ? null : int.tryParse('${v.first.data['value']}');
  }
}

/// The user's Feed data of one server.
class FeedUserStore {
  FeedUserStore(this.db, {Future<FeedUserDatabase> Function()? reopen})
    // ignore: prefer_initializing_formals
    : _reopen = reopen;

  /// A private in-memory store. TESTS ONLY: it forgets everything on close.
  /// Production code gets a store from [openFeedUserStore] or, for index-only
  /// work, [FeedUserStore.none].
  factory FeedUserStore.memory() => FeedUserStore(FeedUserDatabase.memory());

  /// A store that has no user data (the background index work, which never
  /// reads or saves it). [loadState] and [saveState] THROW: using it for
  /// state is a programming error and must never lose data silently.
  factory FeedUserStore.none() => FeedUserStore(_NoUserDatabase());

  /// The open database; replaced by [recover].
  FeedUserDatabase db;
  final Future<FeedUserDatabase> Function()? _reopen;
  Future<bool>? _recovering;

  /// True after a [loadState] failed and until a later one succeeds (or
  /// [recover] reopens the file on purpose). The stored state may still be
  /// intact but unread, so [saveState] refuses to write over it.
  bool _readFailed = false;
  bool get readFailed => _readFailed;

  /// Saved engine state JSON (`state.algorithmState`); null when none.
  Future<String?> loadState() async {
    try {
      final List<QueryRow> r = await db
          .customSelect(
            'SELECT value FROM user_state WHERE key = ?',
            variables: <Variable<Object>>[
              Variable<String>(FeedConstants.stateKey),
            ],
          )
          .get();
      _readFailed = false;
      return r.isEmpty ? null : r.first.data['value'] as String?;
    } catch (_) {
      _readFailed = true;
      rethrow;
    }
  }

  /// Replaces the saved engine state JSON. THROWS [FeedStateUnreadError]
  /// while the last read failed: a writer that works from a state it could
  /// not read (defaults) must never replace the user's real one. Writers
  /// that read first clear the flag with their own successful read.
  Future<void> saveState(String json) async {
    if (_readFailed) throw const FeedStateUnreadError();
    await db.customStatement(
      'INSERT OR REPLACE INTO user_state (key, value) VALUES (?, ?)',
      <Object>[FeedConstants.stateKey, json],
    );
  }

  /// Damage found while the app runs (a read failed with a corruption
  /// message): keeps one `.damaged` copy, starts again from the old index's
  /// state when that is still there, else empty. False when this store
  /// cannot reopen (memory / none) or the reopen failed. Calls overlap safely.
  Future<bool> recover() => _recovering ??= _recoverOnce().whenComplete(() {
    _recovering = null;
  });

  Future<bool> _recoverOnce() async {
    final Future<FeedUserDatabase> Function()? reopen = _reopen;
    if (reopen == null) return false;
    await closeFeedDatabaseQuietly(db);
    try {
      db = await reopen();
      _readFailed = false; // the reset is on purpose (corruption)
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> close() => db.close();
}

/// [FeedUserStore.saveState] refused: the stored state could not be read.
class FeedStateUnreadError implements Exception {
  const FeedStateUnreadError();

  @override
  String toString() => 'the saved Feed state was not read; not overwriting it';
}

/// Backs [FeedUserStore.none]: any use of the state throws.
class _NoUserDatabase extends FeedUserDatabase {
  _NoUserDatabase() : super(NativeDatabase.memory());

  @override
  Selectable<QueryRow> customSelect(
    String query, {
    List<Variable<Object>> variables = const <Variable<Object>>[],
    Set<ResultSetImplementation<dynamic, dynamic>> readsFrom =
        const <ResultSetImplementation<dynamic, dynamic>>{},
  }) => throw StateError('index-only store has no user data');

  @override
  Future<int> customStatement(String statement, [List<dynamic>? args]) =>
      throw StateError('index-only store has no user data');
}

FeedUserDatabase _openUserFile(File file, {bool wal = true}) =>
    FeedUserDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (dynamic raw) {
          // busy_timeout first: switching to WAL takes a lock, and racing
          // first opens must wait for it instead of failing at once.
          raw.execute('PRAGMA busy_timeout=$feedBusyTimeoutMs');
          if (wal) _switchToWal(raw);
          raw.execute('PRAGMA synchronous=FULL');
        },
      ),
    );

/// SQLite can answer a racing journal-mode switch with "locked" at once,
/// without waiting through busy_timeout, so the switch is retried: up to 60
/// tries 50 ms apart (about 3 s) on this background isolate. Other errors and
/// the last failure are rethrown.
void _switchToWal(dynamic raw) {
  for (var attempt = 1; ; attempt++) {
    try {
      raw.execute('PRAGMA journal_mode=WAL');
      return;
    } on Object catch (e) {
      if (attempt >= 60 || !_isLockError(e)) rethrow;
      sleep(const Duration(milliseconds: 50));
    }
  }
}

bool _isLockError(Object e) {
  try {
    final int code = ((e as dynamic).resultCode as int) & 0xff;
    return code == 5 || code == 6; // SQLITE_BUSY, SQLITE_LOCKED
  } on Object {
    return false;
  }
}

/// Opens [serverId]'s user store in the Feed folder (or [directory]) on a
/// background isolate, first copying an old index's state into it when the
/// file does not exist yet ([importLegacyFeedState]). A damaged user file
/// is kept as one `.damaged` copy and a new store is started (from the old
/// index's state when that is still there, else empty).
///
/// Throws when the old index cannot be read for a reason other than damage
/// (for example a lock held past the busy timeout): no store is opened, so
/// nothing new is saved over state that has not been copied yet; the next
/// open tries again.
Future<FeedUserStore> openFeedUserStore(
  String serverId, {
  Directory? directory,
  RedactingLogger? log,
}) async {
  final Directory dir = await feedFilesFolder(directory);
  final File file = feedUserFile(dir, serverId);
  Future<FeedUserDatabase> open() async {
    await importLegacyFeedState(dir, serverId, log: log);
    final FeedUserDatabase db = _openUserFile(file);
    try {
      await db.customSelect('SELECT 1').get(); // runs the schema
      // Damage in a middle page passes the open but fails every read.
      // quick_check reads the whole file (about 70 KB: ~17 pages, a few ms,
      // once per open) and reports anything other than the single row 'ok'.
      final List<QueryRow> check = await db
          .customSelect('PRAGMA quick_check')
          .get();
      if (check.length != 1 || check.first.data.values.first != 'ok') {
        throw const _FeedUserDamage();
      }
    } catch (_) {
      await closeFeedDatabaseQuietly(db);
      rethrow;
    }
    return db;
  }

  Future<FeedUserDatabase> startAnew() async {
    (log ?? logger).warn('Feed user data damaged; kept a copy, starting anew');
    await copyDamagedFeedFile(file);
    await deleteFeedIndexFiles(file);
    return open();
  }

  FeedUserDatabase db;
  try {
    db = await open();
  } catch (e) {
    if (!isFeedCorruption(e)) rethrow;
    db = await startAnew();
  }
  // reopen: damage found later, while the app runs (FeedUserStore.recover).
  return FeedUserStore(db, reopen: startAnew);
}

/// `PRAGMA quick_check` found damage; the text is a [feedCorruptionMessages]
/// entry so the recovery path treats it like any other corruption.
class _FeedUserDamage implements Exception {
  const _FeedUserDamage();

  @override
  String toString() => 'database disk image is malformed (quick_check)';
}

/// [serverId]'s user store file in [dir].
File feedUserFile(Directory dir, String serverId) =>
    File('${dir.path}${Platform.pathSeparator}${feedUserFileName(serverId)}');

/// Suffix of the user file while the one-time copy builds it.
const String feedUserImportSuffix = '.importing';

final Map<String, Future<void>> _imports = <String, Future<void>>{};

/// Creates [serverId]'s user file when it does not exist, holding the
/// state rows of the old index file (if any). Once, idempotent and
/// crash-safe: the rows go into `<user file>.importing` (rollback journal,
/// full sync), which is renamed to the user file only after it is complete
/// and closed. An existing user file is never touched. Concurrent calls
/// for one file share one run. A damaged old index yields no rows, after
/// keeping one copy of it ([copyDamagedFeedFile]).
Future<void> importLegacyFeedState(
  Directory dir,
  String serverId, {
  RedactingLogger? log,
}) {
  final File target = feedUserFile(dir, serverId);
  return _imports[target.path] ??= _import(dir, serverId, target, log ?? logger)
      .whenComplete(() {
        // A block body: `=> _imports.remove(...)` would hand whenComplete this
        // very future to wait for, and it would never complete.
        _imports.remove(target.path);
      });
}

Future<void> _import(
  Directory dir,
  String serverId,
  File target,
  RedactingLogger log,
) async {
  if (await target.exists()) return;
  final File index = File(
    '${dir.path}${Platform.pathSeparator}${feedIndexFileName(serverId)}',
  );
  final List<(String, String)> rows = await _legacyRows(index, log);
  final File tmp = File('${target.path}$feedUserImportSuffix');
  await deleteFeedIndexFiles(tmp); // a crashed earlier attempt
  final FeedUserDatabase db = _openUserFile(tmp, wal: false);
  try {
    await db.transaction(() async {
      for (final (String key, String value) in rows) {
        await db.customStatement(
          'INSERT OR REPLACE INTO user_state (key, value) VALUES (?, ?)',
          <Object>[key, value],
        );
      }
      await db.customStatement(
        'INSERT OR REPLACE INTO user_meta (key, value) VALUES (?, ?)',
        <Object>[
          FeedUserMetaKeys.importedFrom,
          rows.isEmpty ? 'none' : 'index',
        ],
      );
    });
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
  // The commit point: before it there is no user file, after it a full one.
  for (int attempt = 1; ; attempt++) {
    try {
      await tmp.rename(target.path);
      break;
    } on FileSystemException {
      if (attempt >= 5) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 200 * attempt));
    }
  }
  if (rows.isNotEmpty) log.info('Feed user data moved to its own file');
}

/// The legacy `state` rows of [index]; none when the file or table does
/// not exist, or the file is damaged (a copy is kept). Other errors throw.
/// When the live index has no such table (missing, or thrown away by the
/// background worker after damage, which keeps `<index>.damaged`), the
/// kept copy is read too: its state page is often intact.
Future<List<(String, String)>> _legacyRows(
  File index,
  RedactingLogger log,
) async {
  if (await index.exists()) {
    final (List<(String, String)>?, bool) live = await _readLegacy(index, log);
    if (live.$1 != null) return live.$1!;
    if (live.$2) return const <(String, String)>[]; // damaged just now
  }
  return _rowsFromDamagedCopy(index, log);
}

/// Reads the rows of the kept damaged copy through a scratch copy of it
/// (the kept files are never opened for writing). Best effort: any failure
/// gives no rows.
Future<List<(String, String)>> _rowsFromDamagedCopy(
  File index,
  RedactingLogger log,
) async {
  final File kept = File('${index.path}$feedDamagedSuffix');
  if (!await kept.exists()) return const <(String, String)>[];
  final File scratch = File('${index.path}.legacyread');
  try {
    await deleteFeedIndexFiles(scratch);
    await kept.copy(scratch.path);
    final File keptWal = File('${kept.path}-wal');
    if (await keptWal.exists()) await keptWal.copy('${scratch.path}-wal');
    final (List<(String, String)>?, bool) r = await _readLegacy(
      scratch,
      log,
      keepCopyOnDamage: false,
    );
    final List<(String, String)> rows = r.$1 ?? const <(String, String)>[];
    if (rows.isNotEmpty) log.info('Feed state recovered from a kept copy');
    return rows;
  } catch (_) {
    return const <(String, String)>[];
  } finally {
    await deleteFeedIndexFiles(scratch);
  }
}

/// (rows, damaged): rows is null when the file has no legacy table or is
/// damaged. Other errors throw.
Future<(List<(String, String)>?, bool)> _readLegacy(
  File file,
  RedactingLogger log, {
  bool keepCopyOnDamage = true,
}) async {
  final _LegacyIndexReader db = _LegacyIndexReader(
    NativeDatabase.createInBackground(
      file,
      setup: (dynamic raw) =>
          raw.execute('PRAGMA busy_timeout=$feedBusyTimeoutMs'),
    ),
  );
  try {
    final List<QueryRow> table = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
          variables: <Variable<Object>>[Variable<String>(feedLegacyStateTable)],
        )
        .get();
    if (table.isEmpty) return (null, false);
    return (
      <(String, String)>[
        for (final QueryRow r
            in await db
                .customSelect('SELECT key, value FROM $feedLegacyStateTable')
                .get())
          if (r.data['key'] is String && r.data['value'] is String)
            (r.data['key'] as String, r.data['value'] as String),
      ],
      false,
    );
  } catch (e) {
    if (!isFeedCorruption(e)) rethrow;
    if (keepCopyOnDamage) {
      log.warn(
        'Feed index damaged before its saved state was moved; kept a copy',
      );
      await closeFeedDatabaseQuietly(db);
      await copyDamagedFeedFile(file);
    }
    return (null, true);
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
}

/// Reads an index file as it is: no schema work, no writes (the file's
/// `user_version` is already 1, so drift's open changes nothing).
class _LegacyIndexReader extends GeneratedDatabase {
  _LegacyIndexReader(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      const <TableInfo<Table, Object?>>[];

  /// Must equal the `user_version` drift wrote into existing index files
  /// (1, which FeedIndexDatabase.schemaVersion keeps forever; pinned by
  /// test/architecture/feed_db_schema_version_test.dart), so this read-only
  /// open never runs a migration.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (Migrator m) async {});
}
