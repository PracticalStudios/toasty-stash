import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/graphql/graphql_ws_client.dart';
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/server_info.dart';
import '../../../data/repos/admin_repository.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/library_counts.dart';
import '../domain/job_board.dart';
import '../domain/live_feed.dart';
import '../domain/log_buffer.dart';

/// Builds the admin repository for a session; override in tests. The
/// WebSocket client reads the session's key from secure storage when a
/// socket opens and only ever sends it to the session origin.
final Provider<AdminRepository Function(ServerSession session)>
adminRepositoryFactoryProvider =
    Provider<AdminRepository Function(ServerSession session)>(
      (Ref ref) =>
          (ServerSession s) => AdminRepository(
            s.client,
            log: s.log,
            live: GraphqlWsClient(
              address: s.server.address,
              trustedCertSha256: s.server.trustedCertSha256,
              proxyHeaders: s.proxyHeaders,
              // B2-14: subscriptions adapt to the server's schema too.
              compat: () async =>
                  (await s.schemaProbe.ensure()).valueOrNull?.compat,
              apiKey: () async => s.keyWithheld
                  ? null
                  : (await ref
                            .read(credentialStoreProvider)
                            .readApiKey(s.server.id))
                        .valueOrNull,
            ),
          ),
    );

/// Poll timing for live views (GRAPHQL-OPERATIONS-MATRIX: poll every 5 s).
class LiveFeedTiming {
  const LiveFeedTiming({
    this.pollEvery = const Duration(seconds: 5),
    this.retryLiveAfter = const Duration(seconds: 30),
    this.timerFactory,
  });

  final Duration pollEvery;
  final Duration retryLiveAfter;

  /// Null = real timers.
  final PeriodicTimerFactory? timerFactory;
}

final Provider<LiveFeedTiming> liveFeedTimingProvider =
    Provider<LiveFeedTiming>((Ref ref) => const LiveFeedTiming());

/// Whether the active session can run subscriptions (WebSocket reachable,
/// ADR-10 capabilities). False when capabilities failed to load.
final FutureProvider<bool> liveUpdatesAvailableProvider = FutureProvider<bool>((
  Ref ref,
) async {
  final Result<ServerCapabilities>? caps = await ref.watch(
    capabilitiesProvider.future,
  );
  return caps?.valueOrNull?.subscriptionTransport ==
      SubscriptionTransport.webSocket;
});

/// Common shape of a live view's state.
enum AdminAvailability {
  /// Waiting for the session or its capabilities.
  starting,

  /// No server chosen.
  noServer,

  /// Running (see [LiveStatus] for health).
  ready,
}

// ---------------------------------------------------------------------------
// Jobs (H2).
// ---------------------------------------------------------------------------

class JobsState {
  const JobsState({
    this.availability = AdminAvailability.starting,
    this.jobs = const <ServerJob>[],
    this.status = const LiveStatus(),
  });

  final AdminAvailability availability;

  /// Running first, then waiting, then ended (newest first).
  final List<ServerJob> jobs;
  final LiveStatus status;

  ServerJob? byId(String? id) {
    if (id == null) return null;
    for (final ServerJob j in jobs) {
      if (j.id == id) return j;
    }
    return null;
  }
}

/// The server's jobs, live when the server offers `jobsSubscribe`, else
/// polled (`jobQueue` every 5 s plus `findJob` for jobs that left the
/// queue). View only: no start, stop or cancel (D3, H5).
class JobsController extends Notifier<JobsState> {
  LiveFeed<JobsSnapshot, JobUpdate>? _feed;

  @override
  JobsState build() {
    final AsyncValue<ServerSession?> sessionValue = ref.watch(
      serverSessionProvider,
    );
    final ServerSession? session = sessionValue.value;
    if (session == null) {
      return JobsState(
        availability: sessionValue.isLoading
            ? AdminAvailability.starting
            : AdminAvailability.noServer,
      );
    }
    final AsyncValue<bool> live = ref.watch(liveUpdatesAvailableProvider);
    if (live.isLoading) return const JobsState();
    final AdminRepository repo = ref.read(adminRepositoryFactoryProvider)(
      session,
    );
    final LiveFeedTiming timing = ref.read(liveFeedTimingProvider);
    final JobBoard board = JobBoard();

    void publish() {
      final LiveFeed<JobsSnapshot, JobUpdate>? f = _feed;
      if (!ref.mounted || f == null) return;
      final List<ServerJob> jobs = board.ordered();
      // R32: an unchanged poll publishes nothing (no rebuild every 5 s).
      final JobsState now = state;
      if (now.availability == AdminAvailability.ready &&
          _sameStatus(now.status, f.status) &&
          now.jobs.length == jobs.length &&
          <int>[for (int i = 0; i < jobs.length; i++) i]
              .every((int i) => _sameJob(now.jobs[i], jobs[i]))) {
        return;
      }
      state = JobsState(
        availability: AdminAvailability.ready,
        jobs: jobs,
        status: f.status,
      );
    }

    final LiveFeed<JobsSnapshot, JobUpdate> feed =
        LiveFeed<JobsSnapshot, JobUpdate>(
          fetch: () => session.run(() => _snapshot(repo, board)),
          subscribe: live.value == true ? repo.jobUpdates : null,
          onSnapshot: (JobsSnapshot s) {
            board.applySnapshot(s);
            publish();
          },
          onUpdate: (JobUpdate u) {
            board.applyUpdate(u);
            publish();
          },
          onStatus: (_) => publish(),
          pollEvery: timing.pollEvery,
          retryLiveAfter: timing.retryLiveAfter,
          timerFactory: timing.timerFactory,
        );
    _feed = feed;
    ref.onDispose(() {
      feed.dispose();
      if (identical(_feed, feed)) _feed = null;
    });
    scheduleMicrotask(() {
      if (ref.mounted && identical(_feed, feed)) unawaited(feed.start());
    });
    return const JobsState(availability: AdminAvailability.ready);
  }

  /// One poll answer: the queue, plus final states of jobs that left it
  /// since the last answer. O(Q + D) requests' worth of work, D = jobs
  /// that left (usually 0 or 1).
  static Future<Result<JobsSnapshot>> _snapshot(
    AdminRepository repo,
    JobBoard board,
  ) async {
    final Result<List<ServerJob>> q = await repo.jobQueue();
    final List<ServerJob> queue;
    switch (q) {
      case Ok<List<ServerJob>>(:final List<ServerJob> value):
        queue = value;
      case Err<List<ServerJob>>(:final Failure failure):
        return Err<JobsSnapshot>(failure);
    }
    final Set<String> inQueue = <String>{for (final ServerJob j in queue) j.id};
    final List<ServerJob> departed = <ServerJob>[];
    for (final String id in board.activeIds.toList()) {
      if (inQueue.contains(id)) continue;
      final ServerJob? last = (await repo.findJob(id)).valueOrNull;
      if (last != null) departed.add(last);
    }
    return Ok<JobsSnapshot>(JobsSnapshot(queue, departed: departed));
  }

  Future<void> refresh() async => _feed?.refresh();

  /// App in background: stop asking the server.
  void pause() => _feed?.pause();
  void resume() => _feed?.resume();
}

final NotifierProvider<JobsController, JobsState> jobsControllerProvider =
    NotifierProvider.autoDispose<JobsController, JobsState>(JobsController.new);

// ---------------------------------------------------------------------------
// Logs (H2).
// ---------------------------------------------------------------------------

class LogsState {
  const LogsState({
    this.availability = AdminAvailability.starting,
    this.records = const <LogRecord>[],
    this.status = const LiveStatus(),
    this.lastSeq = -1,
  });

  final AdminAvailability availability;

  /// Kept lines, oldest first (at most [LogBuffer.defaultCapacity]).
  final List<LogRecord> records;
  final LiveStatus status;

  /// Sequence number of the newest line ever kept (-1 = none).
  final int lastSeq;
}

/// The server log, live when the server offers `loggingSubscribe`, else
/// polled (`logs` every 5 s, merged without duplicates). Lines live in a
/// [LogBuffer] capped at 1,000 lines.
class LogsController extends Notifier<LogsState> {
  LiveFeed<List<ServerLogLine>, List<ServerLogLine>>? _feed;
  LogBuffer? _buffer;

  @override
  LogsState build() {
    final AsyncValue<ServerSession?> sessionValue = ref.watch(
      serverSessionProvider,
    );
    final ServerSession? session = sessionValue.value;
    if (session == null) {
      return LogsState(
        availability: sessionValue.isLoading
            ? AdminAvailability.starting
            : AdminAvailability.noServer,
      );
    }
    final AsyncValue<bool> live = ref.watch(liveUpdatesAvailableProvider);
    if (live.isLoading) return const LogsState();
    final AdminRepository repo = ref.read(adminRepositoryFactoryProvider)(
      session,
    );
    final LiveFeedTiming timing = ref.read(liveFeedTimingProvider);
    final LogBuffer buffer = LogBuffer();
    _buffer = buffer;

    final LiveFeed<List<ServerLogLine>, List<ServerLogLine>> feed =
        LiveFeed<List<ServerLogLine>, List<ServerLogLine>>(
          fetch: () => session.run(repo.logs),
          subscribe: live.value == true ? repo.logUpdates : null,
          onSnapshot: (List<ServerLogLine> s) {
            buffer.mergeSnapshot(s);
            _publish();
          },
          onUpdate: (List<ServerLogLine> lines) {
            if (buffer.addLive(lines) > 0) _publish();
          },
          onStatus: (_) => _publish(),
          pollEvery: timing.pollEvery,
          retryLiveAfter: timing.retryLiveAfter,
          timerFactory: timing.timerFactory,
        );
    _feed = feed;
    ref.onDispose(() {
      feed.dispose();
      if (identical(_feed, feed)) _feed = null;
    });
    scheduleMicrotask(() {
      if (ref.mounted && identical(_feed, feed)) unawaited(feed.start());
    });
    return const LogsState(availability: AdminAvailability.ready);
  }

  void _publish() {
    final LiveFeed<List<ServerLogLine>, List<ServerLogLine>>? f = _feed;
    final LogBuffer? b = _buffer;
    if (!ref.mounted || f == null || b == null) return;
    // R32: a poll that brought nothing new publishes nothing (it used to
    // copy up to 1,000 lines and rebuild the page twice every 5 s).
    final LogsState now = state;
    if (now.availability == AdminAvailability.ready &&
        now.lastSeq == b.lastSeq &&
        now.records.length == b.length &&
        _sameStatus(now.status, f.status)) {
      return;
    }
    state = LogsState(
      availability: AdminAvailability.ready,
      records: b.records,
      status: f.status,
      lastSeq: b.lastSeq,
    );
  }

  /// Empties the view; later lines still arrive.
  void clear() {
    _buffer?.clear();
    _publish();
  }

  Future<void> refresh() async => _feed?.refresh();
  void pause() => _feed?.pause();
  void resume() => _feed?.resume();
}

final NotifierProvider<LogsController, LogsState> logsControllerProvider =
    NotifierProvider.autoDispose<LogsController, LogsState>(LogsController.new);

/// Log view choices; kept while the app runs so a resize or a switch
/// between the Logs and Jobs-and-logs pages keeps them.
class LogViewSettings {
  const LogViewSettings({
    this.levels = defaultLevels,
    this.query = '',
    this.follow = true,
    this.pausedAtSeq,
  });

  static const Set<ServerLogLevel> defaultLevels = <ServerLogLevel>{
    ServerLogLevel.info,
    ServerLogLevel.warning,
    ServerLogLevel.error,
    ServerLogLevel.unknown,
  };

  final Set<ServerLogLevel> levels;
  final String query;

  /// Scroll to new lines as they arrive.
  final bool follow;

  /// While paused, lines after this sequence number are kept but hidden.
  final int? pausedAtSeq;

  bool get paused => pausedAtSeq != null;

  /// Whether [r] is shown. O(M) for a message of length M.
  bool shows(LogRecord r, String lowerQuery) =>
      levels.contains(r.line.level) &&
      (pausedAtSeq == null || r.seq <= pausedAtSeq!) &&
      (lowerQuery.isEmpty || r.line.message.toLowerCase().contains(lowerQuery));

  LogViewSettings copyWith({
    Set<ServerLogLevel>? levels,
    String? query,
    bool? follow,
    int? pausedAtSeq,
    bool resume = false,
  }) => LogViewSettings(
    levels: levels ?? this.levels,
    query: query ?? this.query,
    follow: follow ?? this.follow,
    pausedAtSeq: resume ? null : (pausedAtSeq ?? this.pausedAtSeq),
  );
}

class LogViewSettingsController extends Notifier<LogViewSettings> {
  @override
  LogViewSettings build() => const LogViewSettings();

  void toggleLevel(ServerLogLevel level) {
    final Set<ServerLogLevel> next = Set<ServerLogLevel>.of(state.levels);
    if (!next.remove(level)) next.add(level);
    state = state.copyWith(levels: next);
  }

  void setQuery(String q) => state = state.copyWith(query: q);
  void setFollow(bool on) => state = state.copyWith(follow: on);
  void pauseAt(int seq) => state = state.copyWith(pausedAtSeq: seq);
  void resume() => state = state.copyWith(resume: true);
}

final NotifierProvider<LogViewSettingsController, LogViewSettings>
logViewSettingsProvider =
    NotifierProvider<LogViewSettingsController, LogViewSettings>(
      LogViewSettingsController.new,
    );

// ---------------------------------------------------------------------------
// Selection and mode (kept across resizes; ADAPTIVE-LAYOUT-SPEC).
// ---------------------------------------------------------------------------

/// One selected item (or none).
class AdminSelection<T> extends Notifier<T?> {
  @override
  T? build() => null;

  void select(T? value) => state = value;
}

/// The job whose details show (list/detail).
final NotifierProvider<AdminSelection<String>, String?> selectedJobProvider =
    NotifierProvider<AdminSelection<String>, String?>(
      AdminSelection<String>.new,
    );

/// The log line (by sequence number) whose details show.
final NotifierProvider<AdminSelection<int>, int?> selectedLogProvider =
    NotifierProvider<AdminSelection<int>, int?>(AdminSelection<int>.new);

enum ActivityMode { jobs, logs }

class ActivityModeController extends Notifier<ActivityMode> {
  @override
  ActivityMode build() => ActivityMode.jobs;

  void set(ActivityMode m) => state = m;
}

/// Jobs or Logs on the "Jobs and logs" page.
final NotifierProvider<ActivityModeController, ActivityMode>
activityModeProvider = NotifierProvider<ActivityModeController, ActivityMode>(
  ActivityModeController.new,
);

// ---------------------------------------------------------------------------
// Statistics (H11) and About.
// ---------------------------------------------------------------------------

/// Library totals (`stats`); the last answer is shown while the server is
/// unreachable (O10). Null when no server is open.
///
/// The Statistics cards may mix ages: the `lib.*` numbers are also
/// refreshed by the library passes (Browse, jobs, server back), the `stats.*`
/// ones only by this call.
final FutureProvider<Result<LibraryStats>?> libraryStatsProvider =
    FutureProvider.autoDispose<Result<LibraryStats>?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return null;
      final Result<LibraryStats> r = await session.runCached<LibraryStats>(
        'admin.stats',
        session.system.stats,
      );
      if (r case Ok<LibraryStats>(:final LibraryStats value) when ref.mounted) {
        ref
            .read(libraryCountsProvider.notifier)
            .record(session.server.id, libraryStatsToBook(value));
      }
      return r;
    });

/// Book keys of Settings > Statistics (`stats.*`; the counts it shares
/// with Browse use the same `lib.*` keys).
Map<String, num> libraryStatsToBook(LibraryStats s) => <String, num>{
  libraryKindKey(BrowseKind.scene): s.sceneCount,
  'stats.scenesSizeBytes': s.scenesSizeBytes,
  'stats.scenesDurationSeconds': s.scenesDurationSeconds,
  libraryKindKey(BrowseKind.image): s.imageCount,
  'stats.imagesSizeBytes': s.imagesSizeBytes,
  libraryKindKey(BrowseKind.gallery): s.galleryCount,
  libraryKindKey(BrowseKind.performer): s.performerCount,
  libraryKindKey(BrowseKind.studio): s.studioCount,
  libraryKindKey(BrowseKind.group): s.groupCount,
  libraryKindKey(BrowseKind.tag): s.tagCount,
  'stats.totalOCount': s.totalOCount,
  'stats.totalPlayDurationSeconds': s.totalPlayDurationSeconds,
  'stats.totalPlayCount': s.totalPlayCount,
  'stats.scenesPlayed': s.scenesPlayed,
};

/// Settings > Statistics from the library book, or null unless every
/// number was answered on this server before (no number is made up).
LibraryStats? libraryStatsFromBook(LibraryBook b) {
  num? v(String k) => b.value(k);
  final List<num?> all = <num?>[
    for (final String k in libraryStatsToBook(_zeroStats).keys) v(k),
  ];
  if (all.contains(null)) return null;
  return LibraryStats(
    sceneCount: v(libraryKindKey(BrowseKind.scene))!.toInt(),
    scenesSizeBytes: v('stats.scenesSizeBytes')!.toDouble(),
    scenesDurationSeconds: v('stats.scenesDurationSeconds')!.toDouble(),
    imageCount: v(libraryKindKey(BrowseKind.image))!.toInt(),
    imagesSizeBytes: v('stats.imagesSizeBytes')!.toDouble(),
    galleryCount: v(libraryKindKey(BrowseKind.gallery))!.toInt(),
    performerCount: v(libraryKindKey(BrowseKind.performer))!.toInt(),
    studioCount: v(libraryKindKey(BrowseKind.studio))!.toInt(),
    groupCount: v(libraryKindKey(BrowseKind.group))!.toInt(),
    tagCount: v(libraryKindKey(BrowseKind.tag))!.toInt(),
    totalOCount: v('stats.totalOCount')!.toInt(),
    totalPlayDurationSeconds: v('stats.totalPlayDurationSeconds')!.toDouble(),
    totalPlayCount: v('stats.totalPlayCount')!.toInt(),
    scenesPlayed: v('stats.scenesPlayed')!.toInt(),
  );
}

const LibraryStats _zeroStats = LibraryStats(
  sceneCount: 0,
  scenesSizeBytes: 0,
  scenesDurationSeconds: 0,
  imageCount: 0,
  imagesSizeBytes: 0,
  galleryCount: 0,
  performerCount: 0,
  studioCount: 0,
  groupCount: 0,
  tagCount: 0,
  totalOCount: 0,
  totalPlayDurationSeconds: 0,
  totalPlayCount: 0,
  scenesPlayed: 0,
);

/// Server build identity (`version`).
final FutureProvider<Result<ServerVersionInfo>?> serverVersionProvider =
    FutureProvider.autoDispose<Result<ServerVersionInfo>?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return null;
      return session.runCached<ServerVersionInfo>(
        'admin.version',
        session.system.version,
      );
    });

/// Server system facts (`systemStatus`: operating system, schema).
final FutureProvider<Result<SystemStatusInfo>?> serverSystemProvider =
    FutureProvider.autoDispose<Result<SystemStatusInfo>?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return null;
      return session.runCached<SystemStatusInfo>(
        'admin.systemStatus',
        session.system.systemStatus,
      );
    });

/// State of the "latest Stash release" check, run only on request.
sealed class ReleaseCheck {
  const ReleaseCheck();
}

final class ReleaseCheckIdle extends ReleaseCheck {
  const ReleaseCheckIdle();
}

final class ReleaseCheckRunning extends ReleaseCheck {
  const ReleaseCheckRunning();
}

final class ReleaseCheckDone extends ReleaseCheck {
  const ReleaseCheckDone(this.release);
  final LatestServerRelease release;
}

final class ReleaseCheckFailed extends ReleaseCheck {
  const ReleaseCheckFailed(this.failure);
  final Failure failure;
}

class ReleaseCheckController extends Notifier<ReleaseCheck> {
  @override
  ReleaseCheck build() {
    ref.watch(serverSessionProvider);
    return const ReleaseCheckIdle();
  }

  Future<void> check() async {
    if (state is ReleaseCheckRunning) return;
    final ServerSession? session = ref.read(serverSessionProvider).value;
    if (session == null) return;
    state = const ReleaseCheckRunning();
    final AdminRepository repo = ref.read(adminRepositoryFactoryProvider)(
      session,
    );
    final Result<LatestServerRelease> r = await session.run(repo.latestRelease);
    if (!ref.mounted) return;
    state = switch (r) {
      Ok<LatestServerRelease>(:final LatestServerRelease value) =>
        ReleaseCheckDone(value),
      Err<LatestServerRelease>(:final Failure failure) => ReleaseCheckFailed(
        failure,
      ),
    };
  }
}

final NotifierProvider<ReleaseCheckController, ReleaseCheck>
releaseCheckProvider =
    NotifierProvider.autoDispose<ReleaseCheckController, ReleaseCheck>(
      ReleaseCheckController.new,
    );

/// Same live status as far as the page shows it (R32).
bool _sameStatus(LiveStatus a, LiveStatus b) =>
    a.source == b.source &&
    a.loaded == b.loaded &&
    a.failure?.id == b.failure?.id &&
    a.failure?.message == b.failure?.message &&
    a.retrying == b.retrying;

/// Same job as far as the page shows it (R32).
bool _sameJob(ServerJob a, ServerJob b) =>
    a.id == b.id &&
    a.status == b.status &&
    a.description == b.description &&
    a.progress == b.progress &&
    a.addTime == b.addTime &&
    a.startTime == b.startTime &&
    a.endTime == b.endTime &&
    a.error == b.error &&
    a.subTasks.length == b.subTasks.length &&
    <int>[for (int i = 0; i < a.subTasks.length; i++) i]
        .every((int i) => a.subTasks[i] == b.subTasks[i]);
