import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../data/repos/admin_repository.dart';
import '../../../data/repos/server_tasks_repository.dart';
import '../../../app/session/snapshot_providers.dart'
    show jsonSnapshotStoreProvider;
import '../../../data/local/json_snapshot_store.dart';
import 'admin_providers.dart';
import 'task_runner.dart';

/// Builds the task repository for a session; override in tests.
final Provider<ServerTasksRepository Function(ServerSession session)>
serverTasksRepositoryFactoryProvider =
    Provider<ServerTasksRepository Function(ServerSession session)>(
      (Ref ref) =>
          (ServerSession s) => ServerTasksRepository(s.client, log: s.log),
    );

/// The session's [TaskRunner] (the only sender of task mutations), or
/// null without a server.
final Provider<TaskRunner?> taskRunnerProvider =
    Provider.autoDispose<TaskRunner?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      if (session == null) return null;
      final ServerCapabilities? caps = ref
          .watch(capabilitiesProvider)
          .value
          ?.valueOrNull;
      final TaskLaunchesController launches = ref.read(
        taskLaunchesProvider.notifier,
      );
      return TaskRunner(
        tasks: ref.read(serverTasksRepositoryFactoryProvider)(session),
        admin: ref.read(adminRepositoryFactoryProvider)(session),
        send: session.run,
        schema: caps?.schema,
        onLaunched: launches.add,
      );
    });

/// Library folders, preview settings and saved defaults, read fresh each
/// time a task page opens (the web UI may have changed them).
final FutureProvider<Result<TaskServerConfig>?> taskConfigProvider =
    FutureProvider.autoDispose<Result<TaskServerConfig>?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return null;
      final ServerTasksRepository repo = ref.read(
        serverTasksRepositoryFactoryProvider,
      )(session);
      return session.run(repo.configuration);
    });

// ---------------------------------------------------------------------------
// Jobs this phone started (D105 screens 7-8, D56.2).
// ---------------------------------------------------------------------------

/// How a task this phone started ended.
class TaskOutcome {
  const TaskOutcome(this.launch, this.status);
  final TaskLaunch launch;

  /// finished, failed or cancelled.
  final ServerJobStatus status;
}

class TaskLaunchesState {
  const TaskLaunchesState({
    this.launches = const <String, TaskLaunch>{},
    this.outcomes = const <TaskOutcome>[],
  });

  /// Job id -> what this phone started.
  final Map<String, TaskLaunch> launches;

  /// Ended tasks not announced yet (oldest first).
  final List<TaskOutcome> outcomes;
}

/// Remembers the tasks this phone started (per server session, in memory)
/// and notices when they end: every [pollEvery] while the app is in front
/// and something is pending, and at once when the app comes back. No
/// notifications (D56.2): the ending is announced by a toast in the app.
///
/// Cost: one `findJob` per pending task per poll (usually 0 or 1).
///
/// A job queued behind another ([TaskLaunch.after], D113.3: the Auto tag
/// behind its scan) is stopped with it: at once when the user stops the
/// scan in this app ([stopFollowers]), and when a poll sees the scan ended
/// stopped or failed (stopped elsewhere, or a server error). The poll only
/// runs while the app is open, so that second case can come a few seconds
/// late, after the Auto tag started; it is then stopped part way.
///
/// r5 P3-6: such a pair (both launches) is kept per server on disk
/// ([pairsSnapshotName]) until both have ended, so the pairing survives an
/// app restart; the poll picks the pair up again when the app opens.
///
/// r6 P2-2: Stash numbers jobs from 1 again after it restarts, so a job id
/// is matched together with the server's `addTime` recorded by the first
/// poll ([TaskLaunch.serverAddTime]). A launch whose job now has another
/// `addTime` is someone else's: it is dropped without a toast and without
/// any Stop. A saved launch that was never seen by a poll cannot be
/// verified and is not restored; a follower is re-read and verified right
/// before a Stop is sent for it.
class TaskLaunchesController extends Notifier<TaskLaunchesState> {
  /// Per-server [JsonSnapshotStore] entry of the paired launches.
  static const String pairsSnapshotName = taskPairsSnapshotName;

  static const Duration pollEvery = Duration(seconds: 5);

  Timer? _timer;
  AppLifecycleListener? _life;
  bool _resumed = true;
  bool _polling = false;
  final Set<String> _ended = <String>{};

  /// Jobs a Stop was already sent for, keyed by [_stopKey] (id and
  /// addTime: Stash reuses ids after a restart).
  final Set<String> _stopSent = <String>{};

  /// The [_stopSent] key of launch [id] ([l] its launch, if any).
  static String _stopKey(String id, TaskLaunch? l) =>
      '$id@${(l?.serverAddTime ?? l?.at)?.toUtc().toIso8601String()}';

  /// Job [id] was asked to stop from its Jobs row ([PendingStops.stop]).
  /// Read only by [stopFollowers]: a later Cancel of the job [id] waits
  /// behind does not send it a second Stop.
  void stopSentFor(String id) => _stopSent.add(_stopKey(id, launchOf(id)));

  /// Job [id] has ended or was forgotten by the server (a poll saw it gone).
  /// An ended job never needs a Stop, and after a Stash restart its id may
  /// already name someone else's job.
  bool hasEnded(String id) => _ended.contains(id);

  String? _serverId;

  @override
  TaskLaunchesState build() {
    final ServerSession? session = ref.watch(serverSessionProvider).value;
    _serverId = session?.server.id;
    _ended.clear();
    _stopSent.clear();
    final String? id = _serverId;
    if (id != null) unawaited(_restore(id));
    _life ??= AppLifecycleListener(
      onResume: () {
        _resumed = true;
        unawaited(poll());
        _arm();
      },
      onHide: () {
        _resumed = false;
        _timer?.cancel();
        _timer = null;
      },
    );
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
      _life?.dispose();
      _life = null;
    });
    return const TaskLaunchesState();
  }

  /// Records a task this phone just queued.
  void add(TaskLaunch launch) {
    // A new job may reuse the id of an ended one (Stash restarted).
    _ended.remove(launch.jobId);
    state = TaskLaunchesState(
      launches: <String, TaskLaunch>{...state.launches, launch.jobId: launch},
      outcomes: state.outcomes,
    );
    if (launch.after != null) _persistPairs();
    // r7 P2-B: read the job at once, so its server addTime is recorded
    // before the app can be hidden.
    unawaited(_verify(launch.jobId));
    _arm();
  }

  /// D105 r7 P2-B: records the server's addTime of launch [id] right after
  /// it was queued. Only records: an unanswered read changes nothing (the
  /// poll and [unverifiedLimit] take it from there).
  Future<void> _verify(String id) async {
    final ServerSession? session = ref.read(serverSessionProvider).value;
    if (session == null) return;
    final AdminRepository admin = ref.read(adminRepositoryFactoryProvider)(
      session,
    );
    final Result<ServerJob?> r = await session.run(() => admin.findJob(id));
    if (!ref.mounted) return;
    final ServerJob? job = r.valueOrNull;
    final TaskLaunch? l = state.launches[id];
    if (job == null || l == null || l.serverAddTime != null || job.id != id) {
      return;
    }
    state = TaskLaunchesState(
      launches: <String, TaskLaunch>{
        ...state.launches,
        id: l.withServerAddTime(job.addTime),
      },
      outcomes: state.outcomes,
    );
    _persistPairs();
  }

  /// D105 r7 P2-B: a launch the server was never seen with may be trusted
  /// by its job id only this long after it was queued; after that (the app
  /// was hidden, the server may have restarted and reused the id) it is
  /// dropped without a toast or a Stop, as a saved one would be
  /// ([stopFollowers] still reports it as not stopped, r8 P3-B).
  static const Duration unverifiedLimit = Duration(minutes: 2);

  static bool _unverifiable(TaskLaunch l) =>
      l.serverAddTime == null &&
      DateTime.now().difference(l.at) > unverifiedLimit;

  /// Launches that belong to a pair (a follower or the job it follows)
  /// and have not ended.
  List<TaskLaunch> get _openPairs {
    final Set<String> leaders = <String>{
      for (final TaskLaunch l in state.launches.values)
        if (l.after != null && !_ended.contains(l.jobId)) l.after!,
    };
    return <TaskLaunch>[
      for (final TaskLaunch l in state.launches.values)
        if (!_ended.contains(l.jobId) &&
            (l.after != null || leaders.contains(l.jobId)))
          l,
    ];
  }

  void _persistPairs() {
    final String? id = _serverId;
    if (id == null) return;
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    final Object json = <String, Object?>{
      'v': 1,
      'launches': <Object?>[for (final TaskLaunch l in _openPairs) _json(l)],
    };
    unawaited(
      queueSnapshotWrite(
        store,
        pairsSnapshotName,
        id,
        () => store.write(pairsSnapshotName, id, json),
      ),
    );
  }

  Future<void> _restore(String id) async {
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    await snapshotWritesDone(store, pairsSnapshotName, id);
    final Object? json = await store.read(pairsSnapshotName, id);
    if (!ref.mounted || _serverId != id) return;
    if (json is! Map || json['v'] != 1 || json['launches'] is! List) return;
    final List<TaskLaunch> back = <TaskLaunch>[
      for (final Object? e in json['launches'] as List<Object?>)
        if (_launchOf(e) case final TaskLaunch l) l,
    ];
    if (back.isEmpty) return;
    state = TaskLaunchesState(
      launches: <String, TaskLaunch>{
        for (final TaskLaunch l in back) l.jobId: l,
        ...state.launches,
      },
      outcomes: state.outcomes,
    );
    // Verify the restored ids against the server at once (r6 P2-2).
    unawaited(poll());
    _arm();
  }

  static Map<String, Object?> _json(TaskLaunch l) => <String, Object?>{
    'job': l.jobId,
    'kind': l.kind.name,
    'folders': l.scope.paths,
    'at': l.at.toUtc().toIso8601String(),
    'after': l.after,
    'added': l.serverAddTime?.toUtc().toIso8601String(),
  };

  static TaskLaunch? _launchOf(Object? e) {
    try {
      if (e is! Map) return null;
      final String job = e['job']! as String;
      final ServerTaskKind kind = ServerTaskKind.values.byName(
        e['kind']! as String,
      );
      final Object? folders = e['folders'];
      return TaskLaunch(
        jobId: job,
        kind: kind,
        scope: folders is List
            ? ChosenFoldersScope(<String>[
                for (final Object? f in folders) f! as String,
              ])
            : const WholeLibraryScope(),
        at: DateTime.parse(e['at']! as String).toLocal(),
        after: e['after'] as String?,
        // r6 P2-2: never restored without the server's addTime.
        serverAddTime: DateTime.parse(e['added']! as String),
      );
    } on Object {
      return null; // a damaged entry is left out
    }
  }

  /// What this phone started as job [jobId], or null.
  TaskLaunch? launchOf(String jobId) => state.launches[jobId];

  /// Jobs this phone queued behind [jobId] that have not ended (as far as
  /// this phone knows).
  List<String> followersOf(String jobId) => <String>[
    for (final TaskLaunch l in state.launches.values)
      if (l.after == jobId && !_ended.contains(l.jobId)) l.jobId,
  ];

  /// Stops every job queued behind [jobId] ([followersOf]); what could not
  /// be stopped is returned (it may be sent again later). [onRequest] is
  /// called before each request to the server is awaited.
  Future<List<Failure>> stopFollowers(
    String jobId, {
    void Function()? onRequest,
  }) async {
    final List<String> ids = followersOf(jobId);
    if (ids.isEmpty) return const <Failure>[];
    final TaskRunner? runner = ref.read(taskRunnerProvider);
    if (runner == null) return const <Failure>[];
    final List<Failure> failed = <Failure>[];
    for (final String id in ids) {
      // r6 P2-2: a follower the server has seen is re-read first; a job
      // with its id but another addTime is someone else's and is never
      // stopped (its launch is dropped).
      final TaskLaunch? l = state.launches[id];
      // A launch dropped mid-loop is never stopped by its id alone.
      if (l == null) continue;
      if (_unverifiable(l)) {
        _drop(id); // r7 P2-B: never seen by the server, too old to trust
        // r8 P3-B: no Stop is sent, so it may still run: reported (the
        // Jobs list says the Stop failed, D113.3), not dropped silently.
        failed.add(
          JobFailure(
            'Job $id behind $jobId could not be confirmed; not stopped',
          ),
        );
        continue;
      }
      if (l.serverAddTime != null) {
        onRequest?.call();
        final Result<ServerJob?> now = await runner.send<ServerJob?>(
          () => runner.admin.findJob(id),
        );
        if (!ref.mounted) return failed;
        if (now case Err<ServerJob?>(:final Failure failure)) {
          // r7 P3-2: reported (the Jobs list says the Stop failed), not
          // skipped silently.
          failed.add(failure);
          continue;
        }
        final ServerJob? job = now.valueOrNull;
        if (job == null || !l.isJob(job)) {
          _drop(id);
          continue;
        }
        // Already ended or being stopped: nothing to send.
        if (!PendingStops._stoppable(job, null)) continue;
      }
      final String key = _stopKey(id, state.launches[id]);
      if (!_stopSent.add(key)) continue;
      onRequest?.call();
      final Result<bool> r = await runner.stop(id);
      if (r case Err<bool>(:final Failure failure)) {
        _stopSent.remove(key);
        failed.add(failure);
      }
    }
    return failed;
  }

  /// Forgets launch [id] (not this phone's job after all, r6 P2-2).
  void _drop(String id) {
    _ended.add(id);
    state = TaskLaunchesState(
      launches: <String, TaskLaunch>{
        for (final MapEntry<String, TaskLaunch> e in state.launches.entries)
          if (e.key != id) e.key: e.value,
      },
      outcomes: state.outcomes,
    );
    _persistPairs();
  }

  /// The toast for [outcome] was shown.
  void announced(TaskOutcome outcome) {
    state = TaskLaunchesState(
      launches: state.launches,
      outcomes: <TaskOutcome>[
        for (final TaskOutcome o in state.outcomes)
          if (!identical(o, outcome)) o,
      ],
    );
  }

  Iterable<TaskLaunch> get _pending => state.launches.values.where(
    (TaskLaunch l) => !l.check && !_ended.contains(l.jobId),
  );

  void _arm() {
    if (!_resumed || _pending.isEmpty) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer.periodic(pollEvery, (_) => unawaited(poll()));
  }

  /// Asks the server about every pending task once.
  Future<void> poll() async {
    if (_polling || !ref.mounted) return;
    final ServerSession? session = ref.read(serverSessionProvider).value;
    if (session == null) return;
    _polling = true;
    try {
      final AdminRepository admin = ref.read(adminRepositoryFactoryProvider)(
        session,
      );
      for (final TaskLaunch seen in _pending.toList()) {
        // r7 P2-B: never seen by the server and too old to trust.
        if (_unverifiable(seen)) {
          _drop(seen.jobId);
          continue;
        }
        final Result<ServerJob?> r = await session.run(
          () => admin.findJob(seen.jobId),
        );
        if (!ref.mounted) return;
        final ServerJob? job = r.valueOrNull;
        if (r is Err<ServerJob?>) continue;
        if (job == null) {
          _ended.add(seen.jobId); // forgotten by the server: nothing to say
          _persistPairs();
          continue;
        }
        // r6 P2-2: the same id on a restarted server is another job.
        if (!seen.isJob(job)) {
          _drop(seen.jobId);
          continue;
        }
        TaskLaunch l = seen;
        if (l.serverAddTime == null) {
          l = l.withServerAddTime(job.addTime);
          state = TaskLaunchesState(
            launches: <String, TaskLaunch>{...state.launches, l.jobId: l},
            outcomes: state.outcomes,
          );
          _persistPairs();
        }
        if (job.status.isActive) continue;
        _ended.add(l.jobId);
        _persistPairs();
        // The job it was queued behind was stopped or failed: stop it too.
        if (job.status != ServerJobStatus.finished) {
          await stopFollowers(l.jobId);
          if (!ref.mounted) return;
        }
        state = TaskLaunchesState(
          launches: state.launches,
          outcomes: <TaskOutcome>[
            ...state.outcomes,
            TaskOutcome(l, job.status),
          ],
        );
      }
    } finally {
      _polling = false;
      if (ref.mounted) _arm();
    }
  }
}

final NotifierProvider<TaskLaunchesController, TaskLaunchesState>
taskLaunchesProvider =
    NotifierProvider<TaskLaunchesController, TaskLaunchesState>(
      TaskLaunchesController.new,
    );

/// What [PendingStops.stop] did.
enum JobStopResult {
  /// Stash was asked to stop the job (and the jobs queued behind it).
  sent,

  /// Nothing was sent: the job already ended, is being stopped, is someone
  /// else's (another `addTime`), or is not known.
  skipped,

  /// A request failed, or no request could be made (no server, no
  /// `stopJob`); the row stays as it was.
  failed,
}

/// What [PendingStops.stop] did, with the [failure] of a failed request
/// (the "Couldn’t stop the task" toast names it); null when nothing failed
/// or when no request could be made.
typedef JobStop = ({JobStopResult result, Failure? failure});

const JobStop _stopSkipped = (result: JobStopResult.skipped, failure: null);
const JobStop _stopNotAsked = (result: JobStopResult.failed, failure: null);

/// Jobs a Stop was sent for and not answered yet (the button waits), and
/// the one way a Jobs row stops a job on Stash ([stop], D151).
class PendingStops extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void add(String id) => state = <String>{...state, id};
  void remove(String id) => state = <String>{
    for (final String s in state)
      if (s != id) s,
  };

  /// D151: asks Stash to stop job [jobId] after the user confirmed. A job
  /// this phone queued behind it (D113.3: the Auto tag behind its scan) is
  /// stopped first, so Stash never starts it when [jobId] ends.
  ///
  /// The confirm may have stayed open a while, so the job is checked
  /// again first: it is re-read (`findJob`) whenever its `addTime` is known
  /// ([addTime], else this phone's launch's; the Jobs list's only when this
  /// phone has no launch for [jobId] — a launch whose `addTime` the server
  /// has not answered yet takes the unknown path and the list is ignored)
  /// and nothing is sent when it already ended, is being stopped, or no longer
  /// has that `addTime` (Stash numbers jobs from 1 again after a restart,
  /// so a stale list's id may now be someone else's job, r6 P2-2). A failed
  /// read sends nothing and reports the failure. Without a known `addTime`
  /// only this phone's recent launch is trusted by its id, as
  /// [TaskLaunchesController.stopFollowers] does.
  ///
  /// Stash's `stopJob` answers true even for a job that already ended (it
  /// then does nothing): a waiting job leaves the queue as cancelled, a
  /// running one becomes "stopping" until its work notices. A failed
  /// request leaves the row as it was; the caller shows the "Couldn’t stop
  /// the task" toast (as before D151) with [JobStop.failure].
  ///
  /// Cost: one `stopJob` per job stopped; at most one `findJob` per job,
  /// plus one more for [jobId] when a follower request was awaited first
  /// (none when no follower needed a request).
  Future<JobStop> stop(String jobId, {DateTime? addTime}) async {
    if (state.contains(jobId)) return _stopSkipped;
    // Pending from here (the re-read included): the Cancel buttons wait and
    // a second confirm sends nothing.
    add(jobId);
    try {
      return await _checkAndStop(jobId, addTime);
    } finally {
      if (ref.mounted) remove(jobId);
    }
  }

  Future<JobStop> _checkAndStop(String jobId, DateTime? addTime) async {
    final TaskRunner? runner = ref.read(taskRunnerProvider);
    if (runner == null || !runner.canStop) return _stopNotAsked;
    final ServerJob? listed = ref.exists(jobsControllerProvider)
        ? ref.read(jobsControllerProvider).byId(jobId)
        : null;
    final TaskLaunchesController launches = ref.read(
      taskLaunchesProvider.notifier,
    );
    final TaskLaunch? l = launches.launchOf(jobId);
    // This phone's launch is the authority on its job's addTime; the Jobs
    // list may be from before a Stash restart (ids start from 1 again), so
    // it is used only for a job this phone did not launch.
    final DateTime? known =
        addTime ?? (l != null ? l.serverAddTime : listed?.addTime);
    // The list answers alone only about the same job (same addTime);
    // otherwise the job is re-read.
    if (listed != null &&
        known != null &&
        listed.addTime.isAtSameMomentAs(known) &&
        !_stoppable(listed, known)) {
      return _stopSkipped;
    }
    if (known == null) {
      if (l == null ||
          TaskLaunchesController._unverifiable(l) ||
          launches.hasEnded(jobId)) {
        return _stopSkipped;
      }
    } else {
      final Result<ServerJob?> now = await runner.send<ServerJob?>(
        () => runner.admin.findJob(jobId),
      );
      if (!ref.mounted) return _stopNotAsked;
      if (now case Err<ServerJob?>(:final Failure failure)) {
        return (result: JobStopResult.failed, failure: failure);
      }
      final ServerJob? job = now.valueOrNull;
      if (job == null ||
          (l != null && !l.isJob(job)) ||
          !_stoppable(job, known)) {
        if (job != null && !job.addTime.isAtSameMomentAs(known)) {
          _refreshJobs(); // a stale row loses its Cancel
        }
        return _stopSkipped;
      }
    }
    return _sendStop(runner, launches, jobId, l, known);
  }

  /// Stops job [jobId], already checked (and marked pending) by [stop],
  /// and the jobs queued behind it.
  Future<JobStop> _sendStop(
    TaskRunner runner,
    TaskLaunchesController launches,
    String jobId,
    TaskLaunch? l,
    DateTime? known,
  ) async {
    bool awaited = false;
    final List<Failure> followers = await launches.stopFollowers(
      jobId,
      onRequest: () => awaited = true,
    );
    if (!ref.mounted) return _stopNotAsked;
    // A follower's failed stop is reported even when [jobId] itself is not
    // stopped (D113.3: the Auto tag keeps running).
    final JobStop skipped = followers.isEmpty
        ? _stopSkipped
        : (result: JobStopResult.failed, failure: followers.first);
    // The followers' stops awaited the server, so Stash may have restarted
    // since [jobId] was checked (ids start from 1 again, r6 P2-2): it is
    // re-read once more and nothing is sent unless it is still that job.
    if (awaited && known != null) {
      final Result<ServerJob?> now = await runner.send<ServerJob?>(
        () => runner.admin.findJob(jobId),
      );
      if (!ref.mounted) return _stopNotAsked;
      if (now case Err<ServerJob?>(:final Failure failure)) {
        return (result: JobStopResult.failed, failure: failure);
      }
      final ServerJob? job = now.valueOrNull;
      if (job == null ||
          (l != null && !l.isJob(job)) ||
          !_stoppable(job, known)) {
        if (job != null && !job.addTime.isAtSameMomentAs(known)) {
          _refreshJobs(); // a stale row loses its Cancel
        }
        return skipped;
      }
    } else if (awaited && known == null) {
      // No addTime to re-read by: only the same launch, still trusted, is
      // stopped by its id (no extra request).
      final TaskLaunch? still = launches.launchOf(jobId);
      if (still == null ||
          l == null ||
          !still.at.isAtSameMomentAs(l.at) ||
          still.kind != l.kind ||
          TaskLaunchesController._unverifiable(still) ||
          launches.hasEnded(jobId)) {
        return skipped;
      }
    }
    final Result<bool> r = await runner.stop(jobId);
    if (!ref.mounted) return _stopNotAsked;
    if (r is Ok<bool>) launches.stopSentFor(jobId);
    _refreshJobs();
    final Failure? failure = switch (r) {
      Err<bool>(:final Failure failure) => failure,
      Ok<bool>() => followers.isEmpty ? null : followers.first,
    };
    return failure == null
        ? (result: JobStopResult.sent, failure: null)
        : (result: JobStopResult.failed, failure: failure);
  }

  void _refreshJobs() {
    if (ref.exists(jobsControllerProvider)) {
      unawaited(ref.read(jobsControllerProvider.notifier).refresh());
    }
  }

  static bool _stoppable(ServerJob job, DateTime? addTime) =>
      (job.status == ServerJobStatus.running ||
          job.status == ServerJobStatus.ready) &&
      (addTime == null || job.addTime.isAtSameMomentAs(addTime));
}

final NotifierProvider<PendingStops, Set<String>> pendingStopsProvider =
    NotifierProvider<PendingStops, Set<String>>(PendingStops.new);

// ---------------------------------------------------------------------------
// Shared defaults (D105.7).
// ---------------------------------------------------------------------------

/// Saves a task's switches as the shared default half a second after the
/// last flip (D105.7, as the web UI's `Settings/context.tsx`), and at once
/// on [flush]. Clean is never saved.
class TaskDefaultsSaver {
  TaskDefaultsSaver({
    required this.kind,
    required this.save,
    this.onFailed,
    this.delay = const Duration(milliseconds: 500),
  });

  final ServerTaskKind kind;
  final Future<Result<void>> Function(Map<String, bool> switches) save;
  final void Function(Failure failure)? onFailed;
  final Duration delay;

  Timer? _timer;
  Map<String, bool>? _latest;

  /// Schedules saving [switches] (replacing a save not sent yet).
  void changed(Map<String, bool> switches) {
    if (kind.defaultsKey == null) return;
    _latest = Map<String, bool>.of(switches);
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(flush()));
  }

  /// Sends a pending save now.
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final Map<String, bool>? v = _latest;
    _latest = null;
    if (v == null) return;
    final Result<void> r = await save(v);
    if (r case Err<void>(:final Failure failure)) onFailed?.call(failure);
  }
}
