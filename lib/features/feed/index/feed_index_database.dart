/// The Feed index's SQLite database (FEED-PORT-SPEC §1.2): one file per
/// server, opened on a background isolate so no query runs on the UI
/// isolate (matrix F2), in WAL mode with the add-on's connection tuning
/// (`AO:feed-backend.py:346-363`). Queries are plain SQL (the schema is
/// the add-on's DDL verbatim), so there are no generated table classes.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/logging.dart';
import 'feed_index_schema.dart';

/// SQLite errors that mean the file is damaged; only these delete the
/// database ("database is locked" never does, `AO:feed-backend.py:414-427`).
const List<String> feedCorruptionMessages = <String>[
  'database disk image is malformed',
  'file is not a database',
  'malformed database schema',
];

/// Whether [error] is one of [feedCorruptionMessages].
bool isFeedCorruption(Object error) {
  final String text = error.toString().toLowerCase();
  return feedCorruptionMessages.any(text.contains);
}

/// The database. Every statement is plain SQL through drift's custom
/// query API.
class FeedIndexDatabase extends GeneratedDatabase {
  FeedIndexDatabase(super.executor, {this.dropLegacyState = false});

  /// Whether the legacy `state` table (user state from before the user
  /// store) may be dropped: only once the server's user store file exists,
  /// which means the one-time copy out of this file has committed
  /// (`importLegacyFeedState`). False for in-memory databases.
  final bool dropLegacyState;

  /// A private in-memory database (tests, and a fallback when no file can
  /// be opened).
  factory FeedIndexDatabase.memory() =>
      FeedIndexDatabase(NativeDatabase.memory());

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      const <TableInfo<Table, Object?>>[];

  /// Drift's own version stays 1 forever: the index layout version lives in
  /// `meta` ([feedIndexSchemaVersion]). The user file's first-open import
  /// reads old index files through a drift database that expects 1, so
  /// bumping this would leave the Feed unable to open (pinned by
  /// test/architecture/feed_db_schema_version_test.dart).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {},
    beforeOpen: (OpeningDetails details) => prepareSchema(),
  );

  /// Runs every `CREATE … IF NOT EXISTS` (on each open, like the Kotlin
  /// port), migrates tables from before `shuffle_order`, and drops the
  /// rebuildable tables when the stored schema version differs
  /// (`AO:feed-backend.py:366-401`). User state is never dropped here: it
  /// lives in the user store; the legacy `state` table goes only when
  /// [dropLegacyState] says it has been copied out.
  Future<void> prepareSchema() async {
    // R81 (foryou-slow-load-r1 F3): a current schema is only checked, not
    // written, so opening the readers' connection never waits (up to the
    // 15 s busy timeout) for the background build's write lock.
    if (await _schemaCurrent()) {
      await customStatement(feedExcludedDdl); // TEMP: no main-file lock
      return;
    }
    final List<QueryRow> version = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'meta'",
    ).get();
    if (version.isNotEmpty) {
      final List<QueryRow> v = await customSelect(
        'SELECT value FROM meta WHERE key = ?',
        variables: <Variable<Object>>[
          Variable<String>(FeedMetaKeys.schemaVersion),
        ],
      ).get();
      final String? stored = v.isEmpty
          ? null
          : v.first.data['value'] as String?;
      if (stored != null && stored != '$feedIndexSchemaVersion') {
        for (final String t in feedRebuildableTables) {
          await customStatement('DROP TABLE IF EXISTS $t');
        }
      }
    }
    if (dropLegacyState) {
      await customStatement('DROP TABLE IF EXISTS $feedLegacyStateTable');
    }
    await _addShuffleColumn('scenes');
    await _addShuffleColumn('galleries');
    for (final String s in feedTableStatements) {
      await customStatement(s);
    }
    for (final String s in feedIndexStatements) {
      await customStatement(s);
    }
    await customStatement(feedExcludedDdl);
    await customStatement(
      'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)',
      <Object>[FeedMetaKeys.schemaVersion, '$feedIndexSchemaVersion'],
    );
  }

  /// Every table and index exists, `shuffle_order` too, and the stored
  /// schema version is this one: nothing for [prepareSchema] to write.
  /// Reads only (sqlite_master, meta, two `table_info`s).
  Future<bool> _schemaCurrent() async {
    final Set<String> have = <String>{
      for (final QueryRow r in await customSelect(
        "SELECT name FROM sqlite_master WHERE type IN ('table', 'index')",
      ).get())
        r.data['name'] as String,
    };
    if (!feedAllTables.every(have.contains)) return false;
    if (dropLegacyState && have.contains(feedLegacyStateTable)) return false;
    final RegExp name = RegExp(r'IF NOT EXISTS (\w+) ON');
    for (final String s in feedIndexStatements) {
      final String? n = name.firstMatch(s)?.group(1);
      if (n == null || !have.contains(n)) return false;
    }
    final List<QueryRow> v = await customSelect(
      'SELECT value FROM meta WHERE key = ?',
      variables: <Variable<Object>>[
        Variable<String>(FeedMetaKeys.schemaVersion),
      ],
    ).get();
    if (v.isEmpty || v.first.data['value'] != '$feedIndexSchemaVersion') {
      return false;
    }
    for (final String t in <String>['scenes', 'galleries']) {
      final List<QueryRow> cols = await customSelect('PRAGMA table_info($t)')
          .get();
      if (!cols.any((QueryRow r) => r.data['name'] == 'shuffle_order')) {
        return false;
      }
    }
    return true;
  }

  /// A table made before `shuffle_order` existed gets the column and a
  /// random number per row (`AO:feed-backend.py:366-383`).
  Future<void> _addShuffleColumn(String table) async {
    final List<QueryRow> exists = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: <Variable<Object>>[Variable<String>(table)],
    ).get();
    if (exists.isEmpty) return;
    final List<QueryRow> cols = await customSelect('PRAGMA table_info($table)')
        .get();
    if (cols.any((QueryRow r) => r.data['name'] == 'shuffle_order')) return;
    await customStatement(
      'ALTER TABLE $table ADD COLUMN shuffle_order INTEGER',
    );
    await customStatement(
      'UPDATE $table SET shuffle_order = ABS(random()) % 2147483647',
    );
  }
}

/// File name of [serverId]'s index: the first 8 bytes of SHA-256 of the
/// id as hex (`KT:feed/index/FeedIndexStore.kt:37-41`, keyed by the
/// server's id so a re-added server starts fresh).
String feedIndexFileName(String serverId) {
  final List<int> digest = sha256.convert(serverId.codeUnits).bytes;
  final String hex = digest
      .take(8)
      .map((int b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return 'feed-index-$hex.sqlite';
}

/// File name of [serverId]'s user store (likes, For you learning, Feed
/// settings, More / Less): same hash as [feedIndexFileName], so the two
/// files of one server sit side by side (`feed_user_store.dart`).
String feedUserFileName(String serverId) =>
    feedIndexFileName(serverId).replaceFirst('feed-index-', 'feed-user-');

/// Suffix of the one kept copy of a damaged file (the next copy replaces
/// it).
const String feedDamagedSuffix = '.damaged';

/// The folder the Feed files live in: `feed/` under the app support folder
/// (or [directory] when given), created if missing.
Future<Directory> feedFilesFolder([Directory? directory]) async {
  final Directory dir =
      directory ??
      Directory(
        '${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}feed',
      );
  await dir.create(recursive: true);
  return dir;
}

/// How long a connection waits for another one's write lock
/// (`PRAGMA busy_timeout`) before `database is locked`.
const int feedBusyTimeoutMs = 15000;

/// Opens [serverId]'s index file in the app support folder on a
/// background isolate. A damaged file (corruption messages only) is
/// deleted with its `-wal` / `-shm` companions and opened empty: the index
/// holds nothing that cannot be fetched again. The one exception is a file
/// from before the user store whose state has not been copied out yet
/// (no user store file): then one copy of the damaged file is kept first
/// ([copyDamagedFeedFile]).
Future<FeedIndexDatabase> openFeedIndexDatabase(
  String serverId, {
  Directory? directory,
  RedactingLogger? log,
}) async {
  final Directory dir = await feedFilesFolder(directory);
  final File file = File(
    '${dir.path}${Platform.pathSeparator}${feedIndexFileName(serverId)}',
  );
  // The user store file appears (by an atomic rename) only after the
  // legacy state was copied into it, so its existence means "copied".
  // Dropping the legacy `state` table below is safe against power loss: the
  // provider opens the user file first, and that first open switches it to
  // WAL and forces the journal mode change (and the renamed file) to disk,
  // so a power cut can never leave "table dropped but user file not
  // renamed". The only window left is the background worker opening the
  // index in the few milliseconds between the rename and that first open.
  final bool userStateCopied = await File(
    '${dir.path}${Platform.pathSeparator}${feedUserFileName(serverId)}',
  ).exists();
  Future<FeedIndexDatabase> open() async {
    final FeedIndexDatabase db = FeedIndexDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (dynamic raw) {
          // Add-on connection tuning (`AO:feed-backend.py:357-362`).
          raw.execute('PRAGMA journal_mode=WAL');
          raw.execute('PRAGMA synchronous=NORMAL');
          raw.execute('PRAGMA busy_timeout=$feedBusyTimeoutMs');
          raw.execute('PRAGMA cache_size=-16384');
          raw.execute('PRAGMA temp_store=MEMORY');
        },
      ),
      dropLegacyState: userStateCopied,
    );
    // Opening runs the schema; a damaged file fails here.
    try {
      await db.customSelect('SELECT 1').get();
    } catch (_) {
      await closeFeedDatabaseQuietly(db); // let go of the file first
      rethrow;
    }
    return db;
  }

  try {
    return await open();
  } catch (e) {
    if (!isFeedCorruption(e)) rethrow;
    (log ?? logger).warn('Feed index damaged; starting a new one');
    if (!userStateCopied) await copyDamagedFeedFile(file);
    await deleteFeedIndexFiles(file);
    return open();
  }
}

/// Closes [db], ignoring errors (a database that failed to open).
Future<void> closeFeedDatabaseQuietly(GeneratedDatabase db) async {
  try {
    await db.close();
  } catch (_) {
    // Nothing more to release.
  }
}

/// Keeps one copy of a damaged [file] (and its `-wal`, which may hold
/// committed pages) as `<file>.damaged` / `<file>.damaged-wal`, replacing
/// an older copy, so a damaged file that may hold user data is never just
/// deleted. Disk: at most one copy of the file per server and file kind.
/// Never throws.
Future<void> copyDamagedFeedFile(File file) async {
  final String kept = '${file.path}$feedDamagedSuffix';
  await deleteFeedIndexFiles(File(kept));
  for (final String suffix in <String>['', '-wal']) {
    try {
      final File f = File('${file.path}$suffix');
      if (await f.exists()) await f.copy('$kept$suffix');
    } on FileSystemException {
      // Best effort: the caller goes on to start an empty file.
    }
  }
}

/// A Feed database file itself and its SQLite companions (WAL, shared
/// memory, rollback journal), as suffixes of its path.
const List<String> feedFileCompanionSuffixes = <String>[
  '',
  '-wal',
  '-shm',
  '-journal',
];

/// Deletes [file] and its WAL (and rollback journal) companions, retrying
/// briefly while another handle lets go (`AO:feed-backend.py:430-449`:
/// 5 attempts, 0.2 s × n).
Future<void> deleteFeedIndexFiles(File file) async {
  for (final String suffix in feedFileCompanionSuffixes) {
    final File f = File('${file.path}$suffix');
    for (int attempt = 1; attempt <= 5; attempt++) {
      try {
        if (await f.exists()) await f.delete();
        break;
      } on FileSystemException {
        await Future<void>.delayed(Duration(milliseconds: 200 * attempt));
      }
    }
  }
}
