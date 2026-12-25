/// Which Feed index a merged server keeps (multi-address, A9). Both files
/// are copies of the same Stash library with the same item ids, so rows are
/// never merged (a row merge adds risk and gives nothing): the fresher file
/// is kept and the next incremental sync closes any gap.
///
/// Fresher = the larger `meta.last_updated` (the sync cursor); a file with
/// no cursor is an unfinished build and loses to one with a cursor; a tie
/// goes to the larger `meta.scene_count`; a full tie keeps the survivor's
/// file. When the merged server's file wins it is copied over the
/// survivor's file name (checkpointed, copied to `<file>.merging`, its
/// `build_lease` row dropped so a dead owner's lease does not hold the
/// survivor's builds for three minutes, then renamed over). The merged
/// server's file itself is not deleted here (the caller wipes it later).
///
/// Idempotent: after the copy both files tie, so a second run keeps the
/// survivor's (now identical) file.
///
/// Cost: reads two `meta` rows per file; a copy costs one sequential copy
/// of the index file (tens to hundreds of MB for a large library).
///
/// Neither index may be open (a running Feed or background build): the
/// caller closes both servers' Feeds first.
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../../core/logging.dart';
import 'feed_index_database.dart';
import 'feed_index_schema.dart' show FeedMetaKeys;

/// Suffix of the survivor's index while the merged server's file is
/// copied beside it.
const String feedIndexMergeSuffix = '.merging';

/// The two `meta` facts the pick compares.
class FeedIndexFacts {
  const FeedIndexFacts({
    this.exists = false,
    this.lastUpdated,
    this.sceneCount = 0,
  });

  /// No file.
  static const FeedIndexFacts missing = FeedIndexFacts();

  final bool exists;

  /// `meta.last_updated`; null on an unfinished or unreadable index.
  final String? lastUpdated;
  final int sceneCount;

  @override
  String toString() =>
      'FeedIndexFacts($exists, $lastUpdated, $sceneCount)';
}

/// What [pickFeedIndex] decided.
enum FeedIndexChoice {
  /// The survivor's file stays as it is (the merged server has none, or
  /// the survivor's is fresher or ties).
  keepSurvivor,

  /// The merged server's file replaced the survivor's.
  tookMerged,
}

/// Whether the merged server's index [merged] beats the survivor's
/// [survivor] (pure; see the library comment).
bool mergedIndexIsFresher(FeedIndexFacts survivor, FeedIndexFacts merged) {
  if (!merged.exists) return false;
  if (!survivor.exists) return true;
  final String? sl = survivor.lastUpdated;
  final String? ml = merged.lastUpdated;
  if (sl == null && ml == null) return merged.sceneCount > survivor.sceneCount;
  if (ml == null) return false;
  if (sl == null) return true;
  final int c = _compareCursor(ml, sl);
  if (c != 0) return c > 0;
  return merged.sceneCount > survivor.sceneCount;
}

/// Orders two cursors: by instant when both parse, else as text.
int _compareCursor(String a, String b) {
  final DateTime? da = DateTime.tryParse(a.replaceFirst(' ', 'T'));
  final DateTime? db = DateTime.tryParse(b.replaceFirst(' ', 'T'));
  if (da != null && db != null) return da.compareTo(db);
  return a.compareTo(b);
}

/// Reads [file]'s facts; an unreadable or damaged file reads as an index
/// with no cursor and no scenes. A missing file is [FeedIndexFacts.missing]
/// (and is never created by this call).
Future<FeedIndexFacts> readFeedIndexFacts(File file) async {
  if (!await file.exists()) return FeedIndexFacts.missing;
  final _MetaReader db = _MetaReader(_open(file));
  try {
    Future<String?> meta(String key) async {
      final List<QueryRow> r = await db
          .customSelect(
            'SELECT value FROM meta WHERE key = ?',
            variables: <Variable<Object>>[Variable<String>(key)],
          )
          .get();
      return r.isEmpty ? null : r.first.data['value'] as String?;
    }

    final String? cursor = await meta(FeedMetaKeys.lastUpdated);
    final String? count = await meta(FeedMetaKeys.sceneCount);
    return FeedIndexFacts(
      exists: true,
      lastUpdated: cursor == null || cursor.isEmpty ? null : cursor,
      sceneCount: int.tryParse(count ?? '') ?? 0,
    );
  } catch (e) {
    // A damaged file, or one with no meta table yet: an unfinished index.
    if (isFeedCorruption(e) || '$e'.contains('no such table')) {
      return const FeedIndexFacts(exists: true);
    }
    rethrow;
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
}

/// Keeps the fresher of the two indexes under [survivorId]'s file name.
/// Throws (leaving the survivor's file as it was) when the copy fails or
/// does not read back; the merged server's file is never changed.
Future<FeedIndexChoice> pickFeedIndex(
  String survivorId,
  String mergedId, {
  Directory? directory,
  RedactingLogger? log,
  FutureOr<void> Function(String point)? fault,
}) async {
  final Directory dir = await feedFilesFolder(directory);
  final File into = _indexFile(dir, survivorId);
  final File from = _indexFile(dir, mergedId);
  final FeedIndexFacts s = await readFeedIndexFacts(into);
  final FeedIndexFacts l = await readFeedIndexFacts(from);
  if (!mergedIndexIsFresher(s, l)) return FeedIndexChoice.keepSurvivor;

  final File tmp = File('${into.path}$feedIndexMergeSuffix');
  await deleteFeedIndexFiles(tmp); // a crashed earlier attempt
  // Folds the file's WAL into the main file (closing the last connection
  // checkpoints it), so one plain copy holds everything.
  await _checkpoint(from);
  await from.copy(tmp.path);
  await _dropLease(tmp);
  await fault?.call('copied');
  final FeedIndexFacts check = await readFeedIndexFacts(tmp);
  if (check.lastUpdated != l.lastUpdated || check.sceneCount != l.sceneCount) {
    await deleteFeedIndexFiles(tmp);
    throw const FileSystemException('Copied Feed index did not read back');
  }
  // A stale WAL of the survivor's file would be applied to the new one.
  for (final String suffix in feedFileCompanionSuffixes.skip(1)) {
    final File f = File('${into.path}$suffix');
    if (await f.exists()) await f.delete();
  }
  await fault?.call('companionsGone');
  for (int attempt = 1; ; attempt++) {
    try {
      await tmp.rename(into.path);
      break;
    } on FileSystemException {
      if (attempt >= 5) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 200 * attempt));
    }
  }
  (log ?? logger).info('Feed index of a merged server kept (it was fresher)');
  return FeedIndexChoice.tookMerged;
}

File _indexFile(Directory dir, String serverId) =>
    File('${dir.path}${Platform.pathSeparator}${feedIndexFileName(serverId)}');

Future<void> _checkpoint(File file) async {
  final _MetaReader db = _MetaReader(_open(file));
  try {
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
}

Future<void> _dropLease(File file) async {
  final _MetaReader db = _MetaReader(_open(file));
  try {
    await db.customStatement(
      'DELETE FROM meta WHERE key = ?',
      <Object>['build_lease'],
    );
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  } catch (_) {
    // No meta table: nothing to drop.
  } finally {
    await closeFeedDatabaseQuietly(db);
  }
}

QueryExecutor _open(File file) => NativeDatabase.createInBackground(
  file,
  setup: (dynamic raw) =>
      raw.execute('PRAGMA busy_timeout=$feedBusyTimeoutMs'),
);

/// Reads an index file as it is: no schema work (the file's `user_version`
/// is already 1, so drift's open changes nothing; pinned by
/// test/architecture/feed_db_schema_version_test.dart).
class _MetaReader extends GeneratedDatabase {
  _MetaReader(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      const <TableInfo<Table, Object?>>[];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (Migrator m) async {});
}
