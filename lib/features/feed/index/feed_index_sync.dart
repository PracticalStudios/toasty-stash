/// Keeps the Feed index in step with the server (FEED-PORT-SPEC §3-§5):
/// the first full build (keyset pages into staging, one swap), the
/// routine incremental update (items changed after the cursor), the prune
/// of ids the server no longer has, and the weekly deep verify.
///
/// Streaming: every step holds one server page (≤ 1000 items) at a time.
/// For a 50,000-scene library the build is 50 scene pages + the gallery
/// pages, O(page) memory and O(S + G + E) disk; the deep verify walks the
/// server's and the index's ids side by side in ascending order, so it
/// also holds one page of each, never the full id sets.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import '../../../core/offline/connectivity.dart' show isConnectivityFailure;
import '../../../core/result.dart';
import '../../../data/models/feed_index_records.dart';
import 'feed_index_lease.dart';
import 'feed_index_rows.dart';
import 'feed_index_schema.dart';
import 'feed_index_store.dart';

part 'feed_index_names.dart';
part 'feed_index_plays.dart';
part 'feed_index_verify.dart';

/// Asked between pages; true stops the walk before the next page is read
/// or written (D58.3: cancellation within one chunk).
typedef FeedCancelled = bool Function();

/// Server reads the index needs (the session's `FeedRepository` in the
/// app, a fake in tests).
abstract interface class FeedIndexRemote {
  Future<Result<List<FeedServerScene>>> scenesAfterId(int lastId, int perPage);
  Future<Result<List<FeedServerGallery>>> galleriesAfterId(
    int lastId,
    int perPage,
  );
  Future<Result<List<FeedServerScene>>> scenesChangedAfter(
    String cursor,
    int page,
    int perPage,
  );
  Future<Result<List<FeedServerGallery>>> galleriesChangedAfter(
    String cursor,
    int page,
    int perPage,
  );
  Future<Result<List<FeedServerScene>>> scenesByIds(List<String> ids);
  Future<Result<List<FeedServerGallery>>> galleriesByIds(List<String> ids);
  Future<Result<FeedServerMaxUpdated>> maxUpdated();
  Future<Result<List<String>>> sceneIdsAfter(int lastId, int perPage);
  Future<Result<List<String>>> galleryIdsAfter(int lastId, int perPage);
  Future<FeedIdCheck> checkIds(List<String> ids, {bool galleries = false});
}

/// What a build reports while it runs: the kind being read and how many
/// of it are done.
class FeedBuildProgress {
  const FeedBuildProgress(this.galleries, this.done);

  /// False while scenes are read, true for galleries.
  final bool galleries;
  final int done;
}

/// Result of an incremental update.
class FeedIncrementalResult {
  const FeedIncrementalResult({
    required this.scenes,
    required this.galleries,
    this.needsBuild = false,
    this.skipped = false,
    this.failed = false,
    this.plays = 0,
    this.playsFailed = false,
  });

  final int scenes;
  final int galleries;

  /// Scenes whose play data the play sync changed (D231), and whether it
  /// stopped before the end (run again by the next update; not [failed]).
  final int plays;
  final bool playsFailed;

  /// No cursor yet: the index needs a full build (never built inline).
  final bool needsBuild;

  /// Not run (cooldown, or another update running).
  final bool skipped;

  /// Stopped before the end (a failed page, a cancel, a lost lease): the
  /// cursor did not move (P3-3).
  final bool failed;
}

/// Where a full build stands (B2-2): the kind being walked, the last id
/// written, pages done per kind, and the anchors the build started from.
/// Stored with every staging page; O(1).
class FeedBuildCheckpoint {
  const FeedBuildCheckpoint({
    required this.anchors,
    this.galleries = false,
    this.lastId = 0,
    this.scenes = 0,
    this.galleriesDone = 0,
    this.live = false,
  });

  final FeedServerMaxUpdated anchors;

  /// A first build writing straight into the live tables (D58.3).
  final bool live;

  /// Scenes are done; galleries are being walked.
  final bool galleries;
  final int lastId;
  final int scenes;
  final int galleriesDone;

  FeedBuildCheckpoint copyWith({
    bool? galleries,
    int? lastId,
    int? scenes,
    int? galleriesDone,
  }) => FeedBuildCheckpoint(
    anchors: anchors,
    galleries: galleries ?? this.galleries,
    lastId: lastId ?? this.lastId,
    scenes: scenes ?? this.scenes,
    galleriesDone: galleriesDone ?? this.galleriesDone,
    live: live,
  );

  String encode() => jsonEncode(<String, Object?>{
    'kind': galleries ? 'galleries' : 'scenes',
    'lastId': lastId,
    'scenes': scenes,
    'galleries': galleriesDone,
    'anchorScene': anchors.scene?.toUtc().toIso8601String(),
    'anchorGallery': anchors.gallery?.toUtc().toIso8601String(),
    'sceneOffset': anchors.sceneOffset?.inMinutes,
    'galleryOffset': anchors.galleryOffset?.inMinutes,
    'live': live,
  });

  /// Null for no checkpoint or an unreadable one (then the build starts
  /// over).
  static FeedBuildCheckpoint? tryParse(String? json) {
    if (json == null) return null;
    try {
      final Object? m = jsonDecode(json);
      if (m is! Map) return null;
      DateTime? at(Object? v) => v is String ? DateTime.tryParse(v) : null;
      Duration? off(Object? v) =>
          v is num ? Duration(minutes: v.toInt()) : null;
      return FeedBuildCheckpoint(
        anchors: FeedServerMaxUpdated(
          scene: at(m['anchorScene']),
          gallery: at(m['anchorGallery']),
          sceneOffset: off(m['sceneOffset']),
          galleryOffset: off(m['galleryOffset']),
        ),
        galleries: m['kind'] == 'galleries',
        lastId: (m['lastId'] as num).toInt(),
        scenes: (m['scenes'] as num?)?.toInt() ?? 0,
        galleriesDone: (m['galleries'] as num?)?.toInt() ?? 0,
        live: m['live'] == true,
      );
    } on Object {
      return null;
    }
  }
}

/// Build / update / prune / verify for one server's index.
class FeedIndexSync {
  FeedIndexSync({
    required this.store,
    required this.remote,
    DateTime Function()? clock,
    this.pageSize = feedIndexPageSize,
    this.pageTimeout = const Duration(seconds: 60),
    this.incrementalCooldown = const Duration(minutes: 2),
    this.verifyCooldown = const Duration(days: 7),
    int? maxPages,
    this.yieldBetweenPages,
    this.leaseOwner,
    this.stillWanted,
  }) : _clock = clock ?? DateTime.now,
       maxPages = maxPages ?? feedIndexMaxItems ~/ pageSize;

  /// The build lease this sync writes under (the background build and the
  /// worker; null for the Feed's own small writes). Every write checks and
  /// renews it in its own transaction, every server page of an update or
  /// a verify renews it; a lost lease stops the run (P1-1, P1-2).
  String? leaseOwner;

  /// Set once the lease was found taken: nothing more is written.
  bool leaseLost = false;

  /// D221 (background Feed work): false once the server was deleted or
  /// listed as wiped. Asked before every leased write and heartbeat; false
  /// (or a throw) ends the run like a lost lease.
  final Future<bool> Function()? stillWanted;

  Future<bool> _wanted() async {
    try {
      return await (stillWanted?.call() ?? Future<bool>.value(true));
    } catch (_) {
      return false;
    }
  }

  /// Set by [stop]: nothing more is read or written.
  bool _stopped = false;

  /// The server pages in flight race these; [stop] completes them. One
  /// per page, dropped when the page ends (repair r2, P1-N1: nothing
  /// outlives the page, so a finished page is collectable at once).
  final Set<Completer<void>> _aborts = <Completer<void>>{};

  /// Stops the run at once (dispose, background; P2-2): the server page
  /// in flight is abandoned instead of waited for, and nothing more is
  /// read or written. The coordinator calls it on the run going now; the
  /// sync holds no listener on anything longer-lived than one page.
  void stop() {
    _stopped = true;
    final List<Completer<void>> inFlight = _aborts.toList();
    _aborts.clear();
    for (final Completer<void> a in inFlight) {
      if (!a.isCompleted) a.complete();
    }
  }

  /// Whether [stop] was called.
  bool get stopped => _stopped;

  /// Awaited after each written page (the app's background build: lets
  /// frames and readers in between chunks, D58.3). It receives the run's
  /// stop predicate so a disposed / backgrounded run does not sit in the
  /// yield (repair r3, R3-N2).
  final Future<void> Function(FeedCancelled stopped)? yieldBetweenPages;

  /// Longest synchronous row mapping of one page so far, µs (the build's
  /// share of UI-isolate time per chunk; diagnostics and the jank test).
  int maxPageMapMicros = 0;

  /// Every page's synchronous row mapping, µs, in build order (the jank
  /// test reads the distribution; [maxPageMapMicros] is its max).
  final List<int> pageMapMicros = <int>[];

  final FeedIndexStore store;
  final FeedIndexRemote remote;
  final DateTime Function() _clock;
  final int pageSize;

  /// One server page may take this long; it is retried once
  /// (`AO:feed-backend.py:1211-1232`).
  final Duration pageTimeout;
  final Duration incrementalCooldown;
  final Duration verifyCooldown;

  /// Safety stop for a keyset walk (`KT:feed/index/FeedIndexBuilder.kt`)
  /// and the page-numbered loops: by default [feedIndexMaxItems] items
  /// (first-load fix: the old 1000 pages stopped a 100-item build at
  /// 100,000 scenes and called the index complete).
  final int maxPages;

  Future<Result<void>>? _building;
  Future<FeedIncrementalResult>? _incremental;
  DateTime? _lastIncremental;
  Future<Result<FeedVerifyResult>>? _verifying;

  /// Whether a build is running.
  bool get building => _building != null;

  /// Server page with the timeout and one retry. [beat] renews the lease
  /// first (reads with no write after them: update and verify pages).
  /// A stop signal abandons the page in flight.
  Future<Result<T>> _page<T>(
    Future<Result<T>> Function() read, {
    bool beat = false,
  }) async {
    if (beat && !await _alive()) return const Err(_lost);
    for (int attempt = 0; attempt < 2; attempt++) {
      if (_stopped) return const Err(CancelledFailure());
      final Completer<void> abort = Completer<void>();
      _aborts.add(abort);
      try {
        final Result<T> r = await Future.any(<Future<Result<T>>>[
          read().timeout(pageTimeout),
          abort.future.then((_) => Err<T>(const CancelledFailure())),
        ]);
        if (r.isOk || attempt == 1 || _stopped) return r;
      } on TimeoutException {
        if (attempt == 1) {
          return const Err(TimeoutFailure('Feed index page timed out'));
        }
      } finally {
        _aborts.remove(abort);
      }
    }
    return const Err(TimeoutFailure('Feed index page timed out'));
  }

  static const CancelledFailure _lost = CancelledFailure('Feed lease lost');

  /// Heartbeat: false (and [leaseLost]) once the lease is someone else's.
  Future<bool> _alive() async {
    final String? owner = leaseOwner;
    if (owner == null) return !leaseLost;
    if (leaseLost) return false;
    if (!await _wanted()) {
      leaseLost = true;
      return false;
    }
    try {
      if (await store.renewBuildLease(owner, _clock())) return true;
    } catch (e) {
      if (!isFeedLockError(e)) rethrow;
      return true; // Busy now; the next write checks again.
    }
    leaseLost = true;
    return false;
  }

  /// [write] under the lease (one transaction with the heartbeat), or as
  /// is without one. Throws [FeedLeaseLost] when the lease is gone.
  /// After [stop] nothing is written ([_StoppedFailure]) unless the caller
  /// explicitly allows it — the `pauseBuild` checkpoint write keeps the
  /// pages already written resumable (repair r3, R3-N1).
  Future<T> _write<T>(
    Future<T> Function() write, {
    bool allowStopped = false,
  }) async {
    if (_stopped && !allowStopped) throw const _StoppedFailure();
    final String? owner = leaseOwner;
    if (owner == null) return write();
    // First-load fix: a screen's write waiting for the lock goes first.
    // A write after a stop (the pauseBuild checkpoint) skips the hold.
    for (int i = 0; !_stopped && feedReaderWritesWaiting > 0 && i < 25; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      if (_stopped && !allowStopped) throw const _StoppedFailure();
    }
    if (leaseLost) throw FeedLeaseLost(owner);
    if (!await _wanted()) {
      leaseLost = true;
      throw FeedLeaseLost(owner);
    }
    try {
      return await store.leasedWrite(owner, _clock(), write);
    } on FeedLeaseLost {
      leaseLost = true;
      rethrow;
    }
  }

  bool _halt(FeedCancelled cancelled) => leaseLost || _stopped || cancelled();

  // ------------------------------------------------------------- build

  /// Full build (spec §3). Single-flight: a second call joins the running
  /// one. [onProgress] reports each page written; [cancelled] true stops
  /// it before the next page (kept, resumable: B2-2).
  ///
  /// D58.3: with no finished index (no cursor) the build is *live*: pages
  /// go straight into the tables, so readers use them at once. A rebuild
  /// over a finished index still stages and swaps.
  Future<Result<void>> build({
    void Function(FeedBuildProgress)? onProgress,
    FeedCancelled? cancelled,
  }) => _building ??= _build(
    onProgress,
    cancelled ?? () => false,
  ).whenComplete(() => _building = null);

  Future<Result<void>> _build(
    void Function(FeedBuildProgress)? onProgress,
    FeedCancelled cancelled,
  ) async {
    bool live = false;
    try {
      // B2-2: an interrupted build (app killed, network gone) resumes
      // after the last page it wrote, with the anchors it started from.
      final FeedBuildCheckpoint? resumed = FeedBuildCheckpoint.tryParse(
        await store.resumableBuild(),
      );
      final FeedServerMaxUpdated anchors;
      if (resumed != null) {
        anchors = resumed.anchors;
        await _write(
          () => store.setMeta(FeedMetaKeys.buildStartedAt, feedUtc(_clock())),
        );
      } else {
        // Anchor before fetching; failure → no anchor (`:1194-1208`).
        // Through `_page` (repair r3, R3-N1): a stop drops it in flight
        // and it has the page timeout, like every other server read.
        final Result<FeedServerMaxUpdated> anchor = await _page(
          () => remote.maxUpdated(),
          beat: true,
        );
        anchors = anchor.valueOrNull ?? const FeedServerMaxUpdated();
      }
      live = resumed?.live ?? !(await store.isComplete());
      if (resumed == null) {
        final DateTime now = _clock();
        await _write(
          () => live ? store.beginLiveBuild(now) : store.beginBuild(now),
        );
        if (live) await _markPlaysAtBuildStart();
      }
      FeedBuildCheckpoint at =
          resumed ?? FeedBuildCheckpoint(anchors: anchors, live: live);
      // D195: a resumed build says where it stands before its next page.
      if (resumed != null) {
        onProgress?.call(
          FeedBuildProgress(
            at.galleries,
            at.galleries ? at.galleriesDone : at.scenes,
          ),
        );
      }
      // One page, its checkpoint and the lease heartbeat in ONE
      // transaction: a writer that lost the lease writes nothing (P1-2).
      Future<void> writePage({
        List<FeedIndexSceneRow> scenes = const <FeedIndexSceneRow>[],
        List<FeedIndexGalleryRow> galleries = const <FeedIndexGalleryRow>[],
        required FeedIndexLookups lookups,
        required String checkpoint,
      }) => _write(
        () => live
            ? store.upsertChanged(
                scenes: scenes,
                galleries: galleries,
                lookups: lookups,
                checkpoint: checkpoint,
              )
            : store.writeStagingPage(
                scenes: scenes,
                galleries: galleries,
                lookups: lookups,
                checkpoint: checkpoint,
              ),
      );
      // Names first (ids only in the rows): a fresh build reads them all;
      // a resumed one only when it had not written a row yet.
      final Object namesRemote = remote;
      if (namesRemote is FeedNamesRemote &&
          (resumed == null ||
              (at.scenes == 0 && !at.galleries && at.galleriesDone == 0))) {
        final Failure? nf = await _sweepNames(
          cancelled: cancelled,
          reads: <Future<Result<List<FeedServerRef>>> Function(int)>[
            (int p) => namesRemote.tagNames(p, pageSize),
            (int p) => namesRemote.performerNames(p, pageSize),
          ],
          write: (FeedIndexLookups l) =>
              writePage(lookups: l, checkpoint: at.encode()),
          into: <Map<int, String> Function(FeedIndexLookups)>[
            (FeedIndexLookups l) => l.tags,
            (FeedIndexLookups l) => l.performers,
          ],
        );
        if (nf != null) throw _BuildFailed(nf);
      }
      if (!at.galleries) {
        final Failure? sf = await _walk<FeedServerScene>(
          from: at.lastId,
          cancelled: cancelled,
          read: (int last) => remote.scenesAfterId(last, pageSize),
          idOf: (FeedServerScene s) => int.tryParse(s.id),
          write: (List<FeedServerScene> page, int last) async {
            final FeedIndexLookups l = FeedIndexLookups();
            final FeedBuildCheckpoint next = at.copyWith(
              lastId: last,
              scenes: at.scenes + page.length,
            );
            final Stopwatch sw = Stopwatch()..start();
            final List<FeedIndexSceneRow> rows = <FeedIndexSceneRow>[
              for (final FeedServerScene s in page) ?feedSceneRow(s, l),
            ];
            _mapped(sw);
            await writePage(
              scenes: rows,
              lookups: l,
              checkpoint: next.encode(),
            );
            at = next;
            onProgress?.call(FeedBuildProgress(false, at.scenes));
          },
        );
        if (sf != null) throw _BuildFailed(sf);
        at = at.copyWith(galleries: true, lastId: 0);
      }
      final Failure? gf = await _walk<FeedServerGallery>(
        from: at.lastId,
        cancelled: cancelled,
        read: (int last) => remote.galleriesAfterId(last, pageSize),
        idOf: (FeedServerGallery g) => int.tryParse(g.id),
        write: (List<FeedServerGallery> page, int last) async {
          final FeedIndexLookups l = FeedIndexLookups();
          final FeedBuildCheckpoint next = at.copyWith(
            lastId: last,
            galleriesDone: at.galleriesDone + page.length,
          );
          final Stopwatch sw = Stopwatch()..start();
          final List<FeedIndexGalleryRow> rows = <FeedIndexGalleryRow>[
            for (final FeedServerGallery g in page) ?feedGalleryRow(g, l),
          ];
          _mapped(sw);
          await writePage(
            galleries: rows,
            lookups: l,
            checkpoint: next.encode(),
          );
          at = next;
          onProgress?.call(FeedBuildProgress(true, at.galleriesDone));
        },
      );
      if (gf != null) throw _BuildFailed(gf);
      final String cursor = buildCursor(anchors);
      final DateTime now = _clock();
      await _write(() async {
        await (live ? store.finishLiveBuild : store.finishBuild)(cursor);
        // A full build is a deep verify (P2-2): the weekly one counts
        // from here, not from never.
        await store.setMeta(FeedMetaKeys.lastVerifyAt, feedUtc(now));
      });
      return const Ok<void>(null);
    } catch (e) {
      final Failure f = e is _BuildFailed
          ? e.failure
          : e is _StoppedFailure
          ? const CancelledFailure()
          : e is FeedLeaseLost
          ? _lost
          : isFeedLockError(e)
          ? CancelledFailure('Feed index busy: $e')
          : UnknownFailure('Feed index build failed', e);
      // Someone else owns the index now: its build, its meta (P1-2).
      if (leaseLost) return Err<void>(f);
      // Live pages already written stay (they are valid rows).
      try {
        if (isConnectivityFailure(f) || f is CancelledFailure || live) {
          // Resumable: keep the pages written so far. This one write runs
          // even after the stop (repair r3, R3-N1).
          await _write(() => store.pauseBuild(f.message), allowStopped: true);
        } else {
          await _write(() => store.failBuild(f.message));
        }
      } catch (_) {
        // Lost or busy: the checkpoint stays as it is.
      }
      return Err<void>(f);
    }
  }

  /// Keyset walk from id [from]: pages of ids > last until a short or
  /// empty page, a page that does not move forward, or [maxPages].
  /// [write] gets each page and the last id in it.
  Future<Failure?> _walk<T>({
    required int from,
    required Future<Result<List<T>>> Function(int lastId) read,
    required int? Function(T item) idOf,
    required Future<void> Function(List<T> page, int lastId) write,
    required FeedCancelled cancelled,
  }) async {
    int lastId = from;
    for (int n = 0; n < maxPages; n++) {
      if (_halt(cancelled)) return leaseLost ? _lost : const CancelledFailure();
      final Result<List<T>> r = await _page(() => read(lastId));
      if (r case Err<List<T>>(:final Failure failure)) return failure;
      // Cancelled while the page was in flight: it is not written.
      if (_halt(cancelled)) return leaseLost ? _lost : const CancelledFailure();
      final List<T> page = r.valueOrNull!;
      if (page.isEmpty) return null;
      final int? next = idOf(page.last);
      await write(page, next ?? lastId);
      // The yield is told how to see the stop so it returns at the next
      // poll instead of running to its cap (repair r3, R3-N2).
      await yieldBetweenPages?.call(() => _halt(cancelled));
      if (page.length < pageSize) return null;
      if (next == null || next <= lastId) return null;
      lastId = next;
    }
    // The cap is a safety stop, not the end of the library: never report
    // the walk done (a live build pauses and resumes from its checkpoint).
    return const UnknownFailure('Feed index walk reached its page cap');
  }

  void _mapped(Stopwatch sw) {
    final int us = sw.elapsedMicroseconds;
    pageMapMicros.add(us);
    if (us > maxPageMapMicros) maxPageMapMicros = us;
  }

  /// `min(anchors that exist) − 1 s`; none → epoch (`:1369-1400`).
  /// R81 (F4): in the server's own offset ([feedServerTime]).
  static String buildCursor(FeedServerMaxUpdated anchors) {
    final List<(DateTime, Duration?)> a = <(DateTime, Duration?)>[
      if (anchors.scene case final DateTime s) (s, anchors.sceneOffset),
      if (anchors.gallery case final DateTime g) (g, anchors.galleryOffset),
    ];
    if (a.isEmpty) return feedEpochCursor;
    a.sort(
      ((DateTime, Duration?) x, (DateTime, Duration?) y) =>
          x.$1.compareTo(y.$1),
    );
    return feedServerTime(
      a.first.$1.subtract(const Duration(seconds: 1)),
      a.first.$2,
    );
  }

  /// F2 (R81): the stored aggregates recomputed when the index moved on
  /// since they were stored, on this (the background writer's)
  /// connection, the store written under the lease. Readers keep using
  /// the previous copy until this one lands. True when anything was
  /// stored; never throws (a busy or lost write is redone next run).
  Future<bool> refreshAggregates() async {
    if (_stopped || leaseLost) return false;
    try {
      return await store.refreshAggregates(
        _clock(),
        write: (Future<void> Function() w) => _write(w),
      );
    } catch (_) {
      return false;
    }
  }

  // ------------------------------------------------------- incremental

  /// Incremental update (spec §4). Skipped during the cooldown and while
  /// another update or a build runs; no cursor → needs a build. Each page
  /// of changes is written as it arrives (O(page) memory); the cursor
  /// moves only after the last page, so an interrupted update reads the
  /// same changes again next time.
  Future<FeedIncrementalResult> incremental({
    bool force = false,
    FeedCancelled? cancelled,
  }) {
    final Future<FeedIncrementalResult>? running = _incremental;
    if (running != null) return running;
    final DateTime? last = _lastIncremental;
    if (_building != null ||
        (!force &&
            last != null &&
            _clock().difference(last) < incrementalCooldown)) {
      return Future<FeedIncrementalResult>.value(
        const FeedIncrementalResult(scenes: 0, galleries: 0, skipped: true),
      );
    }
    return _incremental = _incrementalWithPlays(cancelled ?? () => false)
        .whenComplete(() {
          _incremental = null;
          _lastIncremental = _clock();
        });
  }

  Future<FeedIncrementalResult> _runIncremental(FeedCancelled cancelled) async {
    final String? cursor = await store.cursor();
    if (cursor == null) {
      return const FeedIncrementalResult(
        scenes: 0,
        galleries: 0,
        needsBuild: true,
      );
    }
    DateTime? newest;
    Duration? offset; // the server's offset in the newest change's text
    void seen(DateTime t, Duration? o) {
      if (newest == null || t.isAfter(newest!)) {
        newest = t;
        offset = o;
      }
    }

    int scenes = 0;
    int galleries = 0;
    // Stopped (cancel, lost lease) or a failed page: the cursor stays,
    // so the next update reads the same changes again (P3-3: reported).
    FeedIncrementalResult stopped() => FeedIncrementalResult(
      scenes: scenes,
      galleries: galleries,
      failed: true,
    );
    try {
      // Names changed since the cursor (the rows carry ids only). A failed
      // page leaves the cursor, so the next update reads them again.
      final Object namesRemote = remote;
      if (namesRemote is FeedNamesRemote) {
        final Failure? nf = await _sweepNames(
          cancelled: cancelled,
          beat: true,
          reads: <Future<Result<List<FeedServerRef>>> Function(int)>[
            (int p) => namesRemote.tagsChangedAfter(cursor, p, pageSize),
            (int p) => namesRemote.performersChangedAfter(cursor, p, pageSize),
          ],
          write: (FeedIndexLookups l) =>
              _write(() => store.upsertChanged(lookups: l)),
          into: <Map<int, String> Function(FeedIndexLookups)>[
            (FeedIndexLookups l) => l.tags,
            (FeedIndexLookups l) => l.performers,
          ],
        );
        if (nf != null) return stopped();
      }
      for (int page = 1; page <= maxPages; page++) {
        if (_halt(cancelled)) return stopped();
        final Result<List<FeedServerScene>> r = await _page(
          () => remote.scenesChangedAfter(cursor, page, pageSize),
          beat: true,
        );
        final List<FeedServerScene>? items = _halt(cancelled)
            ? null
            : r.valueOrNull;
        if (items == null) return stopped();
        if (items.isNotEmpty) {
          final FeedIndexLookups l = FeedIndexLookups();
          final List<FeedIndexSceneRow> rows = <FeedIndexSceneRow>[
            for (final FeedServerScene s in items) ?feedSceneRow(s, l),
          ];
          await _write(() => store.upsertChanged(scenes: rows, lookups: l));
          for (final FeedServerScene s in items) {
            seen(s.updatedAt, s.updatedAtOffset);
          }
          scenes += items.length;
        }
        if (items.length < pageSize) break;
      }
      for (int page = 1; page <= maxPages; page++) {
        if (_halt(cancelled)) return stopped();
        final Result<List<FeedServerGallery>> r = await _page(
          () => remote.galleriesChangedAfter(cursor, page, pageSize),
          beat: true,
        );
        final List<FeedServerGallery>? items = _halt(cancelled)
            ? null
            : r.valueOrNull;
        if (items == null) return stopped();
        if (items.isNotEmpty) {
          final FeedIndexLookups l = FeedIndexLookups();
          final List<FeedIndexGalleryRow> rows = <FeedIndexGalleryRow>[
            for (final FeedServerGallery g in items) ?feedGalleryRow(g, l),
          ];
          await _write(() => store.upsertChanged(galleries: rows, lookups: l));
          for (final FeedServerGallery g in items) {
            seen(g.updatedAt, g.updatedAtOffset);
          }
          galleries += items.length;
        }
        if (items.length < pageSize) break;
      }
      final DateTime? n = newest;
      if (n != null) {
        // Never the wall clock: the newest change seen, minus 1 s (`:1459`),
        // in the server's own offset (R81 F4: Stash reads the clock digits
        // as its local time and ignores a `Z`).
        await _write(
          () => store.setMeta(
            FeedMetaKeys.lastUpdated,
            feedServerTime(n.subtract(const Duration(seconds: 1)), offset),
          ),
        );
      }
    } on FeedLeaseLost {
      return stopped();
    } on _StoppedFailure {
      return stopped();
    } catch (e) {
      if (!isFeedLockError(e)) rethrow;
      return stopped();
    }
    return FeedIncrementalResult(scenes: scenes, galleries: galleries);
  }
}

class _BuildFailed implements Exception {
  const _BuildFailed(this.failure);
  final Failure failure;
}

/// A write was attempted after [FeedIndexSync.stop] (repair r3, R3-N1):
/// nothing is written, the caller sees a cancellation.
class _StoppedFailure implements Exception {
  const _StoppedFailure();
}
