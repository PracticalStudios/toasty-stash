/// Cross-isolate build ownership and the live first build of the Feed
/// index (D58.3). Kept out of `feed_index_store.dart` (size rule).
///
/// **Lease.** The app's background build and the WorkManager worker (its
/// own Flutter engine, so its own isolate and its own SQLite connection)
/// may both want to write one server's index. Whoever writes first takes
/// the lease: one `meta` row `build_lease = "<owner>|<beat>|<UTC time>"`.
/// The owner changes `<beat>` with every page it writes (in the page's own
/// transaction, [leasedWrite]) and with every server page an update or a
/// verify reads ([renewBuildLease]); a write that finds the lease gone or
/// taken throws [FeedLeaseLost] and writes nothing.
///
/// **Expiry uses no wall clock** (repair r1, P2-1). Another writer may
/// take a held lease only after IT has watched the row stay unchanged for
/// [feedLeaseTtl] on its own monotonic [Stopwatch] ([FeedLeaseWatch]). A
/// clock set back (a lease stamped hours ahead) or forward (a live lease
/// that looks old) changes nothing: the time in the row is for people
/// reading the database only. O(1) per call.
///
/// **Live first build.** With no finished index there is nothing a
/// staging swap would protect, so the first build writes each page
/// straight into the live tables (counts and `agg_version` with it):
/// readers see the index grow page by page.
library;

import 'dart:io' show Directory, pid;

import 'package:drift/drift.dart' show Variable;

import 'feed_index_database.dart' show feedBusyTimeoutMs;
import 'feed_index_rows.dart';
import 'feed_index_schema.dart';
import 'feed_index_store.dart';

/// `meta` key of the build lease.
const String feedLeaseKey = 'build_lease';

/// A lease whose row did not change for this long, as watched by the one
/// who wants it, is free again. The owner beats with every page (one page
/// ≤ 60 s timeout × 2 tries), so a live owner beats well inside it.
const Duration feedLeaseTtl = Duration(minutes: 3);

/// A write or a heartbeat found the lease taken by someone else (or
/// gone): the writer stops and writes nothing more (P1-2).
class FeedLeaseLost implements Exception {
  const FeedLeaseLost(this.owner);
  final String owner;

  @override
  String toString() => 'Feed index lease lost by $owner';
}

/// How one would-be owner watches someone else's lease: the row it saw
/// last and since when (on a monotonic clock, never the wall clock).
class FeedLeaseWatch {
  FeedLeaseWatch({Duration Function()? elapsed})
    : _elapsed = elapsed ?? _monotonic;

  static final Stopwatch _clock = Stopwatch()..start();
  static Duration _monotonic() => _clock.elapsed;

  final Duration Function() _elapsed;
  String? _seen;
  Duration _since = Duration.zero;

  /// Whether [value] has stayed the same for [ttl] of this watcher's own
  /// time. A new value starts the watch over.
  bool expired(String value, Duration ttl) {
    final Duration now = _elapsed();
    if (value != _seen) {
      _seen = value;
      _since = now;
      return false;
    }
    return now - _since >= ttl;
  }
}

int _beats = 0;

/// Lease owner names carry the process id (repair r2, P3-N3):
/// `app-p<pid>-…` (the app's coordinator) and `work-p<pid>-…` (the
/// WorkManager run, which executes in the app's own process).
final RegExp _ownerPid = RegExp(r'^(?:app|work)-p(\d+)-');

/// This process's tag for lease owner names.
String get feedLeaseProcessTag => 'p$pid';

/// Whether the process that wrote [held] is gone: its owner names another
/// process id, and that process no longer exists. Then the lease is free
/// at once, without the TTL watch (an app killed mid-build no longer
/// blocks the next process for 3 min). Owners without a process id, this
/// process's own, or a platform where liveness cannot be read (no
/// `/proc`) → false: the TTL watch decides as before. O(1): one `stat`.
bool feedLeaseOwnerGone(String held, {int? self, bool Function(int)? alive}) {
  final Match? m = _ownerPid.firstMatch(held);
  final int? owner = m == null ? null : int.tryParse(m.group(1)!);
  if (owner == null || owner == (self ?? pid)) return false;
  return !(alive ?? _processAlive)(owner);
}

/// Linux / Android: `/proc/<pid>` exists while the process lives (same
/// app, same user: visible under `hidepid`). Elsewhere: unknown → alive.
bool _processAlive(int id) {
  try {
    if (!Directory('/proc/self').existsSync()) return true;
    return Directory('/proc/$id').existsSync();
  } catch (_) {
    return true;
  }
}

String _prefix(String owner) => '$owner|';

extension FeedIndexLease on FeedIndexStore {
  /// Takes the lease for [owner] when it is free, already [owner]'s,
  /// left by a process that is gone ([ownerGone], P3-N3), or [watch] has
  /// seen it unchanged for [ttl]. True when [owner] holds it afterwards.
  /// [now] is only written for people reading the row.
  Future<bool> claimBuildLease(
    String owner,
    DateTime now, {
    FeedLeaseWatch? watch,
    Duration ttl = feedLeaseTtl,
    bool Function(String held) ownerGone = feedLeaseOwnerGone,
  }) => db.transaction(() async {
    final String? held = await meta(feedLeaseKey);
    final bool take =
        held == null ||
        held.startsWith(_prefix(owner)) ||
        ownerGone(held) ||
        (watch?.expired(held, ttl) ?? false);
    if (!take) return false;
    await setMeta(feedLeaseKey, '$owner|${++_beats}|${feedUtc(now)}');
    return true;
  });

  /// The lease row now (tests, the worker's watch).
  Future<String?> buildLease() => meta(feedLeaseKey);

  /// [owner]'s heartbeat: true while it still holds the lease, false when
  /// it lost it (then it must stop writing).
  Future<bool> renewBuildLease(String owner, DateTime now) async =>
      await db.customUpdate(
        'UPDATE meta SET value = ? WHERE key = ? AND substr(value, 1, ?) = ?',
        variables: <Variable<Object>>[
          Variable<String>('$owner|${++_beats}|${feedUtc(now)}'),
          Variable<String>(feedLeaseKey),
          Variable<int>(_prefix(owner).length),
          Variable<String>(_prefix(owner)),
        ],
      ) ==
      1;

  /// [write] in ONE transaction with [owner]'s heartbeat: when the lease
  /// is no longer [owner]'s, nothing is written and [FeedLeaseLost] is
  /// thrown (P1-2: the ownership check sits inside the write lock).
  Future<T> leasedWrite<T>(
    String owner,
    DateTime now,
    Future<T> Function() write,
  ) => db.transaction(() async {
    if (!await renewBuildLease(owner, now)) throw FeedLeaseLost(owner);
    return write();
  });

  /// Gives [owner]'s lease back.
  Future<void> releaseBuildLease(String owner) => db.customStatement(
    'DELETE FROM meta WHERE key = ? AND substr(value, 1, ?) = ?',
    <Object>[feedLeaseKey, _prefix(owner).length, _prefix(owner)],
  );

  /// Start of a live first build: heartbeat on, error and checkpoint
  /// cleared, leftover staging of an older build dropped.
  Future<void> beginLiveBuild(DateTime now) => db.transaction(() async {
    await setMeta(FeedMetaKeys.buildStartedAt, feedUtc(now));
    await deleteMeta(FeedMetaKeys.buildError);
    await deleteMeta(FeedMetaKeys.buildCheckpoint);
    for (final String t in feedStagedTables) {
      await db.customStatement('DROP TABLE IF EXISTS ${t}_new');
    }
  });

  /// End of a live first build, in one transaction: cursor, counts and
  /// version written, checkpoint and heartbeat cleared.
  Future<void> finishLiveBuild(String cursor) => db.transaction(() async {
    await setMeta(FeedMetaKeys.lastUpdated, cursor);
    await db.customStatement(
      "INSERT OR REPLACE INTO meta (key, value) VALUES ('scene_count', "
      "CAST((SELECT COUNT(*) FROM scenes) AS TEXT)), ('gallery_count', "
      "CAST((SELECT COUNT(*) FROM galleries) AS TEXT))",
    );
    await db.customStatement(
      "INSERT INTO meta (key, value) VALUES ('agg_version', '1') "
      'ON CONFLICT(key) DO UPDATE SET '
      'value = CAST(CAST(value AS INTEGER) + 1 AS TEXT)',
    );
    await deleteMeta(FeedMetaKeys.buildStartedAt);
    await deleteMeta(FeedMetaKeys.buildCheckpoint);
  });

  /// Whether a full build has finished (the incremental cursor exists).
  Future<bool> isComplete() async => await cursor() != null;

  /// P3-8: folds the WAL back into the database file and truncates it
  /// (after a build, the `-wal` file would otherwise keep its peak size).
  ///
  /// Never blocks (repair r2, P3-N4): a `PASSIVE` checkpoint first (copies
  /// what it can, takes no lock other writers or readers wait on), then a
  /// `TRUNCATE` with `busy_timeout = 0` on this connection, so it runs only
  /// when the database is idle (no reader in the WAL, no writer) and is
  /// skipped at once otherwise; the next build's checkpoint catches up.
  /// Best effort.
  Future<void> truncateWal() async {
    try {
      await db.customSelect('PRAGMA wal_checkpoint(PASSIVE)').get();
      await db.customStatement('PRAGMA busy_timeout = 0');
      try {
        await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
      } finally {
        await db.customStatement('PRAGMA busy_timeout = $feedBusyTimeoutMs');
      }
    } catch (_) {}
  }
}

/// Whether [error] is SQLite's "database is locked" / "busy": another
/// connection held the write lock past `busy_timeout`. Transient: the
/// work is paused and tried again, never shown (D58.3).
bool isFeedLockError(Object error) {
  final String t = error.toString().toLowerCase();
  return t.contains('database is locked') ||
      t.contains('sqlite_busy') ||
      t.contains('database table is locked');
}
