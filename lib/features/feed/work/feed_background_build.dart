/// The For you database built in the background (D58.3): one coordinator
/// per connected server that builds the Feed index right after connect
/// (any screen), keeps it fresh, and tells readers how much of it is
/// ready. Readers (Home For you, Feed, Reels, Up next) never wait for it
/// and never see it: they rank from whatever is there.
///
/// * **Single flight.** One run at a time; every request made while a run
///   is going coalesces into ONE queued follow-up (a burst of N requests
///   costs at most 2 runs). Across isolates (the WorkManager worker has
///   its own engine) the index's build lease keeps a second writer out.
/// * **Chunks.** Pages of [feedBackgroundPageSize] items; the SQL runs on
///   the writer connection's own isolate (drift `createInBackground`),
///   the UI isolate only maps one page of 100 and yields between
///   pages. No widget listens to the build: it
///   schedules no frames.
/// * **Cancel.** Server switch, app backgrounded or disposal set a flag
///   read before each page is read and before it is written, and drop
///   the server page in flight (build, update and verify alike): the run
///   stops within one chunk; its pages and checkpoint stay (B2-2).
/// * **Lease (repair r1).** Every chunk renews the build lease in the
///   chunk's own write transaction; a run that finds it taken writes
///   nothing more and waits ([FeedBuildPhase.handedOver]). Another
///   writer's lease is taken over only after it stood still for
///   [feedLeaseTtl] on this isolate's monotonic clock (no wall clock).
/// * **Silent.** A failed or lock-busy run is retried later
///   ([feedBuildRetryDelays]); nothing is shown (D57.7-8).
/// * **No metered gate (D61).** The app talks to a local server only, so
///   the build runs on any network; its download is measured below
///   ([feedBytesPerScene]) for the record, not for throttling.
library;

import 'dart:async';
import 'dart:math' as math;

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../index/feed_index_lease.dart';
import '../index/feed_index_store.dart';
import '../index/feed_index_sync.dart';
import 'feed_index_worker.dart';

/// Wait after a session connects before the first run: the first screen's
/// own reads (Home's first page, thumbnails) go first.
const Duration feedBackgroundStartDelay = Duration(seconds: 2);

/// Items per build chunk (one server request, one write transaction).
/// 100 scenes ≈ 60 KB of JSON on the fixture server (601 B/scene).
/// Repair r2 (P2-4): cut from 250 so the UI isolate's share of a chunk
/// (graphql's result handling, the generated `fromJson`, the row mapping,
/// the drift call) is ≈ 2.5× shorter; the WorkManager worker keeps 1000
/// (no UI there). Device frame numbers: `BACKGROUND-BUILD.md`, Repair r2.
const int feedBackgroundPageSize = 100;

/// Items (scenes + galleries) a partial index needs before readers mix
/// it in (two chunks): fewer ranks worse than the server's own random
/// order over the whole library.
const int feedIndexMinItems = 200;

/// Download per index row: measured 601 B/scene and 422 B/gallery
/// (fixture v0.31.1, uncompressed JSON of the index queries), rounded up
/// for tag-heavy libraries. Informational (D61: no metered gate).
const int feedBytesPerScene = 1024;
const int feedBytesPerGallery = 640;

/// Retry delays after a failed run (then the last one, while connected).
const List<Duration> feedBuildRetryDelays = <Duration>[
  Duration(seconds: 30),
  Duration(minutes: 2),
  Duration(minutes: 10),
];

/// Longest the Feed waits for the first chunk before ranking from the
/// server's own order (never a build screen).
const Duration feedFirstChunkWait = Duration(seconds: 1);

/// Incremental updates closer together than this are skipped unless a
/// refresh asks (the index's own cooldown, spec §4).
const Duration feedIncrementalCooldown = Duration(minutes: 2);

/// Why a run was asked for.
enum FeedBuildTrigger {
  connect,
  feedOpened,
  refresh,

  /// A For you list started over (a new session, Reels opened, a filter
  /// or sort change): an update like any other, within the index's own
  /// cooldown ([feedIncrementalCooldown]); only [refresh] (the user's
  /// pull to refresh) skips it (D129).
  listRestarted,
  reconnect,
  resumed,
  retry,

  /// The Feed's "Verify index" ([FeedIndexBackground.verify]).
  verify,
}

/// What the coordinator is doing.
enum FeedBuildPhase {
  idle,
  building,
  updating,

  /// The app is in the background (the worker has it) or another isolate
  /// holds the lease.
  handedOver,
  retrying,
}

/// How much of the index readers can use.
class FeedIndexProgress {
  const FeedIndexProgress({
    this.indexed = 0,
    this.total,
    this.complete = false,
    this.phase = FeedBuildPhase.idle,
    this.pass,
    this.library,
  });

  /// Scenes + galleries in the live tables.
  final int indexed;

  /// Scenes + galleries on the server (null until counted).
  final int? total;

  /// A full build has finished (cursor written).
  final bool complete;
  final FeedBuildPhase phase;

  /// The running build's kind and items done in it (D195's first-load
  /// line); null before its first page.
  final FeedBuildProgress? pass;

  /// Scenes and galleries on the server, apart (null until counted).
  final FeedLibrarySize? library;

  /// Share of a ranked page's candidates taken from the index: 1 when
  /// complete, 0 below [feedIndexMinItems], else the built fraction
  /// (≤ 0.95: the rest comes from the server's order over the whole
  /// library, which the id-ordered partial index does not cover yet).
  ///
  /// 0 while [total] is unknown (a size read in flight, or one that came
  /// back empty): never guess 0.5, which would take half a ranked page's
  /// candidates from an id-ordered index that may cover a few percent of
  /// the library (repair r4, R4-N2). Readers fall back to the server's own
  /// order until a real fraction is known.
  double get share {
    if (complete) return 1;
    if (indexed < feedIndexMinItems) return 0;
    final int? t = total;
    if (t == null || t <= 0) return 0;
    return math.min(0.95, indexed / t);
  }

  bool get usable => share > 0;

  FeedIndexProgress copyWith({
    int? indexed,
    int? total,
    bool? complete,
    FeedBuildPhase? phase,
    FeedBuildProgress? pass,
    FeedLibrarySize? library,
  }) => FeedIndexProgress(
    indexed: indexed ?? this.indexed,
    total: total ?? this.total,
    complete: complete ?? this.complete,
    phase: phase ?? this.phase,
    pass: pass ?? this.pass,
    library: library ?? this.library,
  );
}

/// Library size on the server.
class FeedLibrarySize {
  const FeedLibrarySize(this.scenes, this.galleries);
  final int scenes;
  final int galleries;
}

/// The connection a run writes with, and how to let it go.
class FeedIndexWriter {
  const FeedIndexWriter(this.store, {required this.close});
  final FeedIndexStore store;
  final Future<void> Function() close;
}

class FeedIndexBackground {
  FeedIndexBackground({
    required this.serverId,
    required this.readers,
    required this.openWriter,
    required this.remote,
    required this.work,
    this.librarySize,
    DateTime Function()? clock,
    Duration Function()? monotonic,
    Future<void> Function(FeedCancelled stopped)? yieldToUi,
    this.pageSize = feedBackgroundPageSize,
    this.retryDelays = feedBuildRetryDelays,
    String? owner,
  }) : _clock = clock ?? DateTime.now,
       _watch = FeedLeaseWatch(elapsed: monotonic),
       _yield =
           yieldToUi ??
           ((FeedCancelled _) => Future<void>.delayed(Duration.zero)),
       owner =
           owner ??
           'app-$feedLeaseProcessTag-${_ownerSeq++}-'
               '${DateTime.now().microsecondsSinceEpoch}' {
    _status = _readStatus();
  }

  static int _ownerSeq = 0;

  final String serverId;
  final FeedIndexRemote remote;
  final FeedWorkScheduler work;
  final int pageSize;
  final List<Duration> retryDelays;

  /// Lease owner name of this coordinator.
  final String owner;

  /// The readers' store (status reads only).
  final Future<FeedIndexStore?> Function() readers;

  /// The connection a run writes with (opened per run, closed after).
  final Future<FeedIndexWriter?> Function() openWriter;

  /// Library size on the server (the built share while partial).
  final Future<FeedLibrarySize?> Function()? librarySize;
  final DateTime Function() _clock;

  /// Awaited between chunks; receives the run's stop predicate so a stop
  /// cuts the yield short (repair r3, R3-N2).
  final Future<void> Function(FeedCancelled stopped) _yield;

  /// Watches another writer's lease on this isolate's monotonic clock
  /// (P2-1): it is taken over only after it stood still for the TTL.
  final FeedLeaseWatch _watch;

  FeedIndexProgress _progress = const FeedIndexProgress();
  final StreamController<FeedIndexProgress> _changes =
      StreamController<FeedIndexProgress>.broadcast();
  late Future<void> _status;

  Future<void>? _loop;
  bool _queued = false;
  bool _forceUpdate = false;
  Completer<void>? _next;
  bool _disposed = false;
  bool _background = false;
  bool _resumeWanted = false;
  Timer? _retry;
  int _failures = 0;
  DateTime? _lastUpdate;

  /// The sync of the run going now: dispose / background call its
  /// [FeedIndexSync.stop] (the server page in flight is abandoned, P2-2).
  /// Held for the run only (repair r2, P1-N1: no listener outlives it).
  FeedIndexSync? _current;

  /// The Feed's "Verify index" waits on this (P2-3).
  Completer<Result<FeedVerifyResult>>? _verify;

  /// Runs started so far (tests, diagnostics).
  int runs = 0;

  /// The sync of the run going now (tests read its chunk timing).
  FeedIndexSync? lastSync;

  /// What readers can use now (O(1), no I/O).
  FeedIndexProgress get progress => _progress;

  /// Every change of [progress] (one per written chunk at most).
  Stream<FeedIndexProgress> get changes => _changes.stream;

  /// Whether a run is going.
  bool get running => _loop != null;

  bool get _cancelled => _disposed || _background;

  void _set(FeedIndexProgress p) {
    _progress = p;
    if (!_changes.isClosed) _changes.add(p);
  }

  /// P3-4: the store belongs to this coordinator's server (a store opened
  /// for the next server during a switch is never touched).
  bool _ours(FeedIndexStore s) => s.serverId == null || s.serverId == serverId;

  Future<void> _readStatus() async {
    try {
      final FeedIndexStore? s = await readers();
      if (s == null || !_ours(s)) return;
      final FeedIndexCounts c = await s.counts();
      final bool complete = await s.isComplete() && !c.isEmpty;
      _set(
        _progress.copyWith(indexed: c.scenes + c.galleries, complete: complete),
      );
    } catch (_) {
      // Unknown until a run reads it.
    }
  }

  // ----------------------------------------------------------- requests

  /// Asks for a build (no finished index) or an update (finished index).
  /// Single flight: while a run is going, this joins the ONE queued
  /// follow-up. Completes when the run covering it has finished; never
  /// throws.
  Future<void> request(FeedBuildTrigger trigger) {
    if (_disposed) return Future<void>.value();
    // D129: a list restarted before the first run (the app's first Home
    // page) leaves the update to the connect run [feedBackgroundStartDelay]
    // later, so it never competes with the first screen's reads.
    if (trigger == FeedBuildTrigger.listRestarted &&
        runs == 0 &&
        _loop == null) {
      return Future<void>.value();
    }
    if (trigger == FeedBuildTrigger.refresh) _forceUpdate = true;
    if (_background) {
      _resumeWanted = true;
      return Future<void>.value();
    }
    _retry?.cancel();
    _retry = null;
    _queued = true;
    final Completer<void> done = _next ??= Completer<void>();
    _loop ??= _drain();
    return done.future;
  }

  /// The Feed's "Verify index" (P2-3): a forced deep verify run by this
  /// coordinator (single flight with builds, under the lease, on the
  /// writer connection). While the index is still being built it only
  /// asks for the normal run (the build itself fetches everything) and
  /// answers an empty result.
  Future<Result<FeedVerifyResult>> verify() {
    if (_disposed || _background) {
      return Future<Result<FeedVerifyResult>>.value(
        const Err<FeedVerifyResult>(CancelledFailure()),
      );
    }
    final Completer<Result<FeedVerifyResult>> c = _verify ??=
        Completer<Result<FeedVerifyResult>>();
    unawaited(request(FeedBuildTrigger.verify));
    return c.future;
  }

  void _answerVerify(Result<FeedVerifyResult> r) {
    final Completer<Result<FeedVerifyResult>>? c = _verify;
    _verify = null;
    if (c != null && !c.isCompleted) c.complete(r);
  }

  /// Completes once the index is usable, the running build ended, or
  /// [timeout] passed; right away when no build is running. [timeout]
  /// bounds the whole wait, the first status read included (P3-2).
  Future<void> ready({Duration timeout = feedFirstChunkWait}) async {
    final Completer<void> c = Completer<void>();
    void done() {
      if (!c.isCompleted) c.complete();
    }

    final Timer limit = Timer(timeout, done);
    StreamSubscription<FeedIndexProgress>? sub;
    unawaited(() async {
      await _status;
      final Future<void>? loop = _loop;
      if (_progress.usable || loop == null || c.isCompleted) return done();
      sub = changes.listen((FeedIndexProgress p) {
        if (p.usable) done();
      });
      unawaited(loop.whenComplete(done));
    }());
    await c.future;
    limit.cancel();
    // Not awaited: a broadcast cancel can wait for the stream's end.
    unawaited(sub?.cancel());
  }

  Future<void> _drain() async {
    FeedIndexWriter? writer;
    try {
      await _status;
      while (_queued && !_cancelled) {
        _queued = false;
        final Completer<void>? done = _next;
        _next = null;
        try {
          writer ??= await openWriter();
          final FeedIndexWriter? w = writer;
          if (w != null && _ours(w.store) && !_cancelled) await _once(w);
        } catch (e) {
          _failed();
        } finally {
          done?.complete();
        }
      }
    } finally {
      _loop = null;
      final Completer<void>? left = _next;
      _next = null;
      left?.complete();
      _queued = false;
      _answerVerify(const Err<FeedVerifyResult>(CancelledFailure()));
      try {
        await writer?.close();
      } catch (_) {}
    }
  }

  Future<void> _once(FeedIndexWriter w) async {
    runs++;
    final FeedIndexStore store = w.store;
    if (!await store.claimBuildLease(owner, _clock().toUtc(), watch: _watch)) {
      // Another isolate (the worker) is writing: try again after the TTL
      // (taken over only if its lease stood still that long, P2-1).
      _handedOver();
      _answerVerify(const Err<FeedVerifyResult>(CancelledFailure()));
      return;
    }
    final FeedIndexSync sync = lastSync = FeedIndexSync(
      store: store,
      remote: remote,
      clock: () => _clock().toUtc(),
      pageSize: pageSize,
      yieldBetweenPages: _yield,
      leaseOwner: owner,
    );
    _current = sync;
    if (_cancelled) sync.stop();
    bool built = false;
    try {
      if (await store.isComplete()) {
        await _update(sync);
        await _aggregates(sync);
      } else {
        built = await _build(store, sync);
        // A finished build is itself a full verify: nothing to re-fetch
        // (P2-3). One that failed, was stopped or lost the lease verified
        // nothing (repair r2, P3-N6).
        _answerVerify(
          built
              ? const Ok<FeedVerifyResult>(FeedVerifyResult())
              : const Err<FeedVerifyResult>(CancelledFailure()),
        );
      }
      if (sync.leaseLost) _handedOver();
    } finally {
      _current = null;
      try {
        await store.releaseBuildLease(owner);
      } catch (_) {}
    }
    // P3-8: the build's WAL folded back and truncated (after the release,
    // the last write of the run).
    if (built) await store.truncateWal();
  }

  /// R81 (foryou-slow-load-r1 F2): the For you aggregates recomputed on
  /// this writer connection when the index moved on since they were
  /// stored (a cheap version check otherwise). Readers keep ranking with
  /// the previous copy meanwhile and never compute or write them.
  Future<void> _aggregates(FeedIndexSync sync) async {
    if (_cancelled || sync.leaseLost) return;
    await sync.refreshAggregates();
  }

  /// Someone else holds (or took) the lease: wait, silently.
  void _handedOver() {
    _set(_progress.copyWith(phase: FeedBuildPhase.handedOver));
    _scheduleRetry(feedLeaseTtl + const Duration(seconds: 5));
  }

  /// True when the build finished.
  Future<bool> _build(FeedIndexStore store, FeedIndexSync sync) async {
    // A backup in case the process dies mid-build (B2-2); replaced by an
    // immediate one when the app goes to the background.
    unawaited(work.enqueueBuild(serverId, delay: feedBuildHandOverDelay));
    // D195: the line knows the pass from the first frame (a build resumed
    // in the galleries pass never says videos first).
    _set(
      _progress.copyWith(
        phase: FeedBuildPhase.building,
        pass: await _startPass(store),
      ),
    );
    // D195: the first-load line counts against the library size from the
    // start (the same one read the share needs later, made earlier).
    unawaited(_size());
    feedBuildsInProcess.add(serverId);
    Future<void> pages = Future<void>.value();
    final Result<void> r;
    try {
      r = await sync.build(
        cancelled: () => _cancelled,
        onProgress: (FeedBuildProgress p) {
          pages = pages.then((_) => _afterPage(store, p));
        },
      );
      await pages;
    } finally {
      feedBuildsInProcess.remove(serverId);
    }
    if (r.isOk) {
      _failures = 0;
      // Stored before readers are told the index is complete (they switch
      // to it on that news and read the stored aggregates).
      await _aggregates(sync);
      await _counted(store, complete: true);
      unawaited(work.schedulePeriodicUpdate(serverId));
    } else if (!_cancelled && !sync.leaseLost) {
      _failed();
    }
    return r.isOk;
  }

  /// Where a build starts: its checkpoint's pass and count when it
  /// resumes, else the videos pass at 0. One meta read.
  Future<FeedBuildProgress> _startPass(FeedIndexStore store) async {
    try {
      final FeedBuildCheckpoint? at = FeedBuildCheckpoint.tryParse(
        await store.resumableBuild(),
      );
      if (at != null) {
        return FeedBuildProgress(
          at.galleries,
          at.galleries ? at.galleriesDone : at.scenes,
        );
      }
    } catch (_) {}
    return const FeedBuildProgress(false, 0);
  }

  /// After each chunk (the lease was renewed in the chunk's own write):
  /// counts read (a meta read), readers told. O(1).
  Future<void> _afterPage(FeedIndexStore store, FeedBuildProgress p) async {
    try {
      await _counted(store, pass: p);
    } catch (_) {}
  }

  Future<void> _counted(
    FeedIndexStore store, {
    bool complete = false,
    FeedBuildProgress? pass,
  }) async {
    final FeedIndexCounts c = await store.counts();
    // The share needs the library size once a partial index is mixed in;
    // a build asks for it at its start already (D195); this asks again
    // when that read failed (one successful read per coordinator).
    if (!complete &&
        _progress.total == null &&
        c.scenes + c.galleries >= feedIndexMinItems) {
      // Fire-and-forget (repair r3, R3-N1): it only fills `total`, so a
      // stop must not wait on the server read.
      unawaited(_size());
    }
    _set(
      _progress.copyWith(
        indexed: c.scenes + c.galleries,
        complete: complete || _progress.complete,
        phase: complete ? FeedBuildPhase.idle : null,
        pass: pass,
      ),
    );
  }

  Future<void> _update(FeedIndexSync sync) async {
    await _counted(sync.store, complete: true);
    unawaited(work.schedulePeriodicUpdate(serverId));
    final DateTime now = _clock();
    final DateTime? last = _lastUpdate;
    // The Feed's verify asked before this run started is answered by it;
    // one asked while it runs gets the queued run.
    final Completer<Result<FeedVerifyResult>>? asked = _verify;
    _verify = null;
    final bool verifyNow = asked != null;
    final bool force = _forceUpdate || verifyNow;
    _forceUpdate = false;
    if (!force &&
        last != null &&
        now.difference(last) < feedIncrementalCooldown) {
      return;
    }
    final Result<FeedVerifyResult> v;
    final FeedIncrementalResult inc;
    try {
      _set(_progress.copyWith(phase: FeedBuildPhase.updating));
      inc = await sync.incremental(force: true, cancelled: () => _cancelled);
      if (inc.playsFailed) logger.warn('Feed play sync did not finish');
      // Weekly deep verify (its own 7-day cooldown), or the Feed's forced
      // one; cancellable per page, under the lease (P2-2).
      v = inc.failed || _cancelled
          ? const Err<FeedVerifyResult>(CancelledFailure())
          : await sync.verify(force: verifyNow, cancelled: () => _cancelled);
      if (asked != null && !asked.isCompleted) asked.complete(v);
    } finally {
      // Repair r2 (P2-N2): the Feed's "Verify index" is always answered,
      // also when the update or the verify threw (a database error).
      if (asked != null && !asked.isCompleted) {
        asked.complete(
          const Err<FeedVerifyResult>(
            UnknownFailure('Feed index update did not finish'),
          ),
        );
      }
    }
    if (_cancelled || sync.leaseLost) return;
    if (inc.failed || !v.isOk) {
      // P3-3: a failed update is retried like a failed build, and the
      // cooldown does not start.
      _failed();
      return;
    }
    _lastUpdate = now;
    _failures = 0;
    await _counted(sync.store, complete: true);
  }

  /// Library size, read at most once per coordinator (two one-item
  /// reads); [FeedIndexProgress.total] is set from it. The call returns
  /// at once (repair r3, R3-N1): the server read is a fire-and-forget
  /// side channel that only fills `total`, deduped to one in flight, and
  /// nothing is kept when the run was stopped meanwhile.
  Future<FeedLibrarySize?> _size() =>
      _sizeFlight ??= _readSize().whenComplete(() => _sizeFlight = null);

  Future<FeedLibrarySize?>? _sizeFlight;

  Future<FeedLibrarySize?> _readSize() async {
    final FeedLibrarySize? known = _librarySize;
    if (known != null) return known;
    try {
      if (_cancelled) return null;
      final FeedLibrarySize? size = await librarySize?.call();
      if (size != null && !_cancelled) {
        _librarySize = size;
        _set(
          _progress.copyWith(
            total: size.scenes + size.galleries,
            library: size,
          ),
        );
      }
      return size;
    } catch (_) {
      return null;
    }
  }

  FeedLibrarySize? _librarySize;

  void _failed() {
    if (_cancelled) return;
    final Duration d = retryDelays[math.min(_failures, retryDelays.length - 1)];
    _failures++;
    _set(_progress.copyWith(phase: FeedBuildPhase.retrying));
    _scheduleRetry(d);
  }

  void _scheduleRetry(Duration d) {
    if (_disposed) return;
    _retry?.cancel();
    _retry = Timer(d, () {
      _retry = null;
      unawaited(request(FeedBuildTrigger.retry));
    });
  }

  // ---------------------------------------------------------- lifecycle

  /// The app went to the background: a running build is handed to the
  /// worker at once (it resumes from the checkpoint) and stops here at
  /// once (the page in flight is dropped); requests wait for
  /// [appResumed]. A run asked for before (a refresh queued behind the
  /// running one) is kept for the resume (P3-7).
  void appBackgrounded() {
    if (_disposed || _background) return;
    _background = true;
    _current?.stop();
    if (running && (_queued || !_progress.complete)) _resumeWanted = true;
    if (running && !_progress.complete) {
      unawaited(work.enqueueBuild(serverId));
      _set(_progress.copyWith(phase: FeedBuildPhase.handedOver));
    }
  }

  /// Back in the foreground: an unfinished build carries on here (the
  /// lease keeps it out while the worker still writes).
  void appResumed() {
    if (_disposed || !_background) return;
    _background = false;
    if (_resumeWanted || !_progress.complete) {
      _resumeWanted = false;
      unawaited(request(FeedBuildTrigger.resumed));
    }
  }

  /// Server switch / sign-out: the run stops at once (the server page in
  /// flight is dropped), the writer is closed after it, nothing else
  /// starts. Completes when stopped.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _current?.stop();
    _retry?.cancel();
    _retry = null;
    final Future<void>? loop = _loop;
    if (loop != null) await loop;
    _answerVerify(const Err<FeedVerifyResult>(CancelledFailure()));
    unawaited(_changes.close());
  }
}
