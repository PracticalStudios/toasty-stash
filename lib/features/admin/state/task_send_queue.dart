import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart'
    show jsonSnapshotStoreProvider;
import '../../../core/result.dart' show CancelledFailure, Failure;
import '../../../data/local/json_snapshot_store.dart';
import '../../../data/models/admin/server_tasks.dart';
import 'admin_providers.dart' show jobsControllerProvider;
import 'task_providers.dart';
import 'task_runner.dart';

// ---------------------------------------------------------------------------
// D134: Auto tag sends that wait in the app ("Sending…" / "Waiting…" rows).
// ---------------------------------------------------------------------------

/// Where a [PendingSend] is.
enum PendingStage {
  /// The safety checks run (the row reads "Sending…").
  checking,

  /// Stash's queue is busy; the checks run again once it is empty (D134.4).
  waiting,

  /// The checks passed and the tasks are being sent: past the point of no
  /// return. D151: the row still offers Cancel; it then stops on Stash
  /// what was sent ([TaskSendQueue.cancelOrStop]).
  sending,
}

/// An Auto tag (alone, or behind its scan) the user confirmed that has not
/// been sent yet.
class PendingSend {
  const PendingSend({
    required this.id,
    required this.serverId,
    required this.consent,
    required this.scanSwitches,
    required this.autoTagSwitches,
    required this.at,
    this.stage = PendingStage.checking,
  });

  final int id;
  final String serverId;
  final AutoTagConsent consent;

  /// Null = Auto tag alone.
  final Map<String, bool>? scanSwitches;
  final Map<String, bool> autoTagSwitches;
  final DateTime at;
  final PendingStage stage;

  /// D139.2: nothing has reached Stash yet, so a Cancel sends nothing.
  /// D151: the row offers Cancel either way ([TaskSendQueue.cancelOrStop]).
  bool get cancellable => stage != PendingStage.sending && !consent.spent;

  bool get pair => scanSwitches != null;
  TaskScope get scope => consent.scope;

  PendingSend withStage(PendingStage s) => PendingSend(
    id: id,
    serverId: serverId,
    consent: consent,
    scanSwitches: scanSwitches,
    autoTagSwitches: autoTagSwitches,
    at: at,
    stage: s,
  );
}

/// A send that ended without reaching the server (the Jobs row "Not
/// sent"), or the Auto tag behind a scan that was queued.
class NotSent {
  const NotSent({
    required this.id,
    required this.pair,
    required this.scope,
    required this.why,
    required this.nothingSent,
    this.cancelled = false,
  });

  final int id;

  /// Named "Scan + Auto tag" (else "Auto tag").
  final bool pair;
  final TaskScope scope;

  /// A [TaskRefused] or [TaskFailed]; null = the server connection changed
  /// before the checks could run.
  final TaskStartOutcome? why;

  /// Nothing reached the server ("Nothing was changed.").
  final bool nothingSent;

  /// D139.2: the user cancelled it before it was sent ([why] is null).
  final bool cancelled;
}

/// What [TaskSendQueue.cancelOrStop] did (D151).
enum CancelOrStop {
  /// Nothing had gone out: nothing was sent ("Not sent — cancelled").
  cancelled,

  /// It is going out now; what it queues is stopped when the send ends.
  stopWhenSent,

  /// It had reached Stash: Stash was asked to stop it.
  stopped,

  /// It had reached Stash, but nothing was sent: the job had ended or is
  /// being stopped, or it may not be this phone's job any more (another
  /// server now, or Stash restarted and gave its id to another job).
  skipped,

  /// It had reached Stash and the stop failed: the "Couldn’t stop the
  /// task" toast ([StopFailedNotice]).
  stopFailed,

  /// It had ended without reaching Stash: nothing to do.
  nothing,
}

/// Something a toast announces (shown by the shell, wherever the user is).
sealed class SendNotice {
  const SendNotice();
}

/// Sent: the scan and its Auto tag, or the Auto tag alone.
final class SentNotice extends SendNotice {
  const SentNotice({required this.pair});
  final bool pair;
}

/// The scan was queued, its Auto tag was not.
final class TagNotSentNotice extends SendNotice {
  const TagNotSentNotice(this.why);
  final TaskStartOutcome why;
}

/// Nothing was sent (the Jobs row says why).
final class NotSentNotice extends SendNotice {
  const NotSentNotice({required this.pair});
  final bool pair;
}

/// D134.3: the app closed while sends were pending; nothing was sent.
final class AppClosedNotice extends SendNotice {
  const AppClosedNotice({required this.pair});
  final bool pair;
}

/// A Cancel of a send that had gone out could not stop it on Stash (the
/// toast a failed Stop always had); [failure] is null when no request
/// could be made (no server, or a server without `stopJob`).
final class StopFailedNotice extends SendNotice {
  const StopFailedNotice(this.failure);
  final Failure? failure;
}

class TaskSendQueueState {
  const TaskSendQueueState({
    this.pending = const <PendingSend>[],
    this.notSent = const <NotSent>[],
    this.notices = const <SendNotice>[],
  });

  /// In order; only the first one is being worked on.
  final List<PendingSend> pending;

  /// Newest first, at most [TaskSendQueue.keepNotSent].
  final List<NotSent> notSent;

  /// Not announced yet (oldest first).
  final List<SendNotice> notices;

  TaskSendQueueState copyWith({
    List<PendingSend>? pending,
    List<NotSent>? notSent,
    List<SendNotice>? notices,
  }) => TaskSendQueueState(
    pending: pending ?? this.pending,
    notSent: notSent ?? this.notSent,
    notices: notices ?? this.notices,
  );
}

/// D134: the Auto tag sends the user confirmed, worked on one at a time,
/// in order. For each: the safety checks run once
/// ([TaskRunnerConsent.sendConsented]); when Stash's queue is busy (the
/// D105 r5 P2-A rule for Auto tag on chosen folders) the send waits here,
/// reading the queue every [pollEvery], and when the queue is empty the
/// checks run again and the tasks are sent. Scan, Generate and Clean never
/// come here: they go straight into Stash's own queue.
///
/// D134.3: the pending sends are noted on disk ([snapshotName], per server)
/// before their checks start; when the app is closed before they end, the
/// next start finds the note and says nothing was sent. The note is cleared
/// right before the first send, so a kill between the scan and its Auto
/// tag (two quick requests) is not reported; the scan is then in Jobs.
///
/// D139.2: a send can be cancelled ([cancel]) until its tasks start to
/// go out; it then ends as a "Not sent" row, with no toast (the user is
/// looking at the row), and the Auto tag behind a cancelled scan goes with
/// it (they are one send). [AutoTagConsent.cancel] decides the race with
/// a send that starts at the same moment: exactly one of them happens.
///
/// D151: the row's Cancel (after a confirm) goes to [cancelOrStop]: a send
/// that has not gone out is cancelled as above; one that went out in the
/// meantime (the confirm was open) is stopped on Stash through
/// [PendingStops.stop], the Auto tag behind its scan first, with no "sent"
/// toast after the user asked to cancel. A stop that fails is toasted
/// ([StopFailedNotice]), as a failed Stop always was.
///
/// Cost: while one waits, one `jobQueue` read per [pollEvery]; the checks
/// are those of [TaskRunner.scanThenAutoTag], once per try.
class TaskSendQueue extends Notifier<TaskSendQueueState> {
  static const String snapshotName = taskSendsSnapshotName;
  static const Duration pollEvery = Duration(seconds: 5);
  static const int keepNotSent = 5;

  /// Tells this run's own notes from a closed run's.
  static final String _run = DateTime.now().microsecondsSinceEpoch.toString();

  int _next = 0;
  bool _working = false;
  String? _serverId;
  final Set<String> _restored = <String>{};
  Timer? _wait;
  Completer<void>? _waited;

  /// Sends past their checks: left out of the note (D134.3).
  final Set<int> _sending = <int>{};

  /// D151: sends the user cancelled while they were going out; what they
  /// queued is stopped when the send ends.
  final Set<int> _stopWhenSent = <int>{};

  /// D151: the job to stop for a send that reached Stash (its scan, or
  /// its Auto tag alone), for a Cancel confirmed after it went out, with
  /// its server and launch (r1 B1). The last [_keepSent] only.
  final Map<int, _SentJob> _sentJob = <int, _SentJob>{};
  static const int _keepSent = 10;

  @override
  TaskSendQueueState build() {
    ref.listen<AsyncValue<ServerSession?>>(serverSessionProvider, (
      AsyncValue<ServerSession?>? _,
      AsyncValue<ServerSession?> now,
    ) {
      final String? id = now.value?.server.id;
      _serverId = id;
      if (id != null && _restored.add(id)) unawaited(_restore(id));
      // Another server: a waiting send wakes up and is ended by [_work].
      _wake();
    }, fireImmediately: true);
    ref.onDispose(() {
      _wait?.cancel();
      _wait = null;
      _wake();
    });
    return const TaskSendQueueState();
  }

  /// Adds a confirmed send and starts working on the queue. [scanSwitches]
  /// is given exactly when [consent] is for an Auto tag after a scan.
  Future<void> add(
    AutoTagConsent consent, {
    Map<String, bool>? scanSwitches,
    required Map<String, bool> autoTagSwitches,
  }) async {
    final String? server = _serverId;
    final PendingSend p = PendingSend(
      id: _next++,
      serverId: server ?? '',
      consent: consent,
      scanSwitches: scanSwitches == null
          ? null
          : Map<String, bool>.unmodifiable(scanSwitches),
      autoTagSwitches: Map<String, bool>.unmodifiable(autoTagSwitches),
      at: DateTime.now(),
    );
    state = state.copyWith(pending: <PendingSend>[...state.pending, p]);
    // The note is on disk before any check runs (D134.3).
    await _persist(p.serverId);
    if (!ref.mounted) return;
    unawaited(_work());
  }

  /// D139.2: cancels the pending send [id] if nothing of it reached Stash
  /// yet; it becomes a "Not sent — cancelled" row. Returns false (and
  /// changes nothing) when it is already being sent or is gone.
  bool cancel(int id) {
    PendingSend? p;
    for (final PendingSend q in state.pending) {
      if (q.id == id) p = q;
    }
    if (p == null || !p.consent.cancel()) return false;
    final bool first = identical(p, state.pending.first);
    _remove(p, null);
    _row(p, null, pair: p.pair, nothingSent: true, cancelled: true);
    // The first one's wait for Stash's queue ends now; [_work] moves on.
    if (first) _wake();
    return true;
  }

  /// D151: the row's Cancel, after the user confirmed. A send that has
  /// not gone out is cancelled ([cancel]: nothing is sent, no toast). One
  /// being sent right now is stopped on Stash once its tasks are queued;
  /// one already sent (the confirm was open meanwhile) is stopped now: its
  /// scan and the Auto tag behind it, or the Auto tag alone. A send that
  /// ended without reaching Stash needs nothing.
  ///
  /// r1 B1: the job is stopped only on the server it was sent to, and only
  /// while it is still this phone's launch there (the same launch, and
  /// Stash's `addTime` once known): Stash numbers jobs from 1 again after
  /// a restart, so the id alone may name someone else's job. Otherwise
  /// nothing is sent ([CancelOrStop.skipped]). A failed stop is toasted
  /// ([StopFailedNotice]).
  Future<CancelOrStop> cancelOrStop(int id) async {
    if (cancel(id)) return CancelOrStop.cancelled;
    if (_isPending(id)) {
      _stopWhenSent.add(id);
      return CancelOrStop.stopWhenSent;
    }
    final _SentJob? sent = _sentJob.remove(id);
    if (sent == null) return CancelOrStop.nothing;
    if (sent.serverId != _serverId) return CancelOrStop.skipped;
    final TaskLaunch? launch = ref
        .read(taskLaunchesProvider.notifier)
        .launchOf(sent.jobId);
    final DateTime? at = sent.launchAt;
    if (launch == null || at == null || !launch.at.isAtSameMomentAs(at)) {
      return CancelOrStop.skipped;
    }
    final JobStop r = await ref
        .read(pendingStopsProvider.notifier)
        .stop(sent.jobId, addTime: launch.serverAddTime);
    switch (r.result) {
      case JobStopResult.sent:
        return CancelOrStop.stopped;
      case JobStopResult.skipped:
        return CancelOrStop.skipped;
      case JobStopResult.failed:
        // Cut short by a server switch: about a server already left, no
        // toast (as confirmStopJob).
        if (ref.mounted && r.failure is! CancelledFailure) {
          _notify(StopFailedNotice(r.failure));
        }
        return CancelOrStop.stopFailed;
    }
  }

  void _notify(SendNotice n) =>
      state = state.copyWith(notices: <SendNotice>[...state.notices, n]);

  bool _isPending(int id) => state.pending.any((PendingSend q) => q.id == id);

  /// The toast for [notice] was shown.
  void announced(SendNotice notice) => state = state.copyWith(
    notices: <SendNotice>[
      for (final SendNotice n in state.notices)
        if (!identical(n, notice)) n,
    ],
  );

  /// Removes the "Not sent" row [id].
  void dismiss(int id) => state = state.copyWith(
    notSent: <NotSent>[
      for (final NotSent n in state.notSent)
        if (n.id != id) n,
    ],
  );

  Future<void> _work() async {
    if (_working) return;
    _working = true;
    try {
      while (ref.mounted && state.pending.isNotEmpty) {
        final PendingSend head = state.pending.first;
        final TaskRunner? runner = ref.read(taskRunnerProvider);
        if (runner == null || head.serverId != _serverId) {
          _end(head, null, nothingSent: true);
          continue;
        }
        _stage(head, PendingStage.checking);
        final ConsentedOutcome out = await runner.sendConsented(
          head.consent,
          scanSwitches: head.scanSwitches,
          autoTagSwitches: head.autoTagSwitches,
          beforeSend: () {
            // Runs in the same step that spent the consent: Cancel is gone
            // from the row before anything is sent (D139.2).
            _sending.add(head.id);
            _stage(head, PendingStage.sending);
            return _persist(head.serverId);
          },
        );
        if (!ref.mounted) return;
        // Cancelled during the checks: its row is already there.
        if (out.cancelled || !_isPending(head.id)) continue;
        if (out.queueBusy) {
          _stage(head, PendingStage.waiting);
          await _untilIdle(head);
          continue; // the checks run again (unless it was cancelled)
        }
        _finish(head, out);
      }
    } finally {
      _working = false;
    }
  }

  /// Waits until Stash's queue reads empty (a failed read keeps waiting),
  /// the server changed, or [p] was cancelled (D139.2). The runner is read
  /// fresh each time (a renewed connection has a new one).
  Future<void> _untilIdle(PendingSend p) async {
    final String serverId = p.serverId;
    bool waits() => ref.mounted && _serverId == serverId && _isPending(p.id);
    while (waits()) {
      final Completer<void> c = Completer<void>();
      _waited = c;
      _wait = Timer(pollEvery, _wake);
      await c.future;
      if (!waits()) return;
      final TaskRunner? runner = ref.read(taskRunnerProvider);
      if (await runner?.stashQueueIdle() ?? false) return;
    }
  }

  void _wake() {
    _wait?.cancel();
    _wait = null;
    final Completer<void>? c = _waited;
    _waited = null;
    if (c != null && !c.isCompleted) c.complete();
  }

  void _stage(PendingSend p, PendingStage s) {
    if (p.stage == s) return;
    state = state.copyWith(
      pending: <PendingSend>[
        for (final PendingSend q in state.pending)
          q.id == p.id ? q.withStage(s) : q,
      ],
    );
  }

  void _finish(PendingSend p, ConsentedOutcome out) {
    // D151: cancelled while it went out and nothing was queued: the
    // cancelled row, no toast.
    if (_stopWhenSent.contains(p.id) &&
        out.scan is! TaskStarted &&
        out.autoTag is! TaskStarted) {
      _remove(p, null);
      _row(p, null, pair: p.pair, nothingSent: true, cancelled: true);
      return;
    }
    if (out.refused case final TaskRefused r) {
      _end(p, r, nothingSent: true);
      return;
    }
    final TaskStartOutcome? scan = out.scan;
    if (scan != null && scan is! TaskStarted) {
      _end(p, scan, nothingSent: true);
      return;
    }
    final TaskStartOutcome? tag = out.autoTag;
    final String? job = switch ((scan, tag)) {
      (TaskStarted(:final String jobId), _) => jobId,
      (_, TaskStarted(:final String jobId)) => jobId,
      _ => null,
    };
    if (job != null) {
      _sentJob[p.id] = _SentJob(
        serverId: p.serverId,
        jobId: job,
        launchAt: ref.read(taskLaunchesProvider.notifier).launchOf(job)?.at,
      );
      while (_sentJob.length > _keepSent) {
        _sentJob.remove(_sentJob.keys.first);
      }
    }
    // Something was sent: an open Jobs list shows it at once, not after its
    // next poll (the row above it is gone now). r1 N3: also when it was
    // cancelled while it went out, so a job whose stop fails is listed,
    // with its Cancel, under the "Couldn’t stop the task" toast.
    if (scan is TaskStarted || tag is TaskStarted) {
      if (ref.exists(jobsControllerProvider)) {
        unawaited(ref.read(jobsControllerProvider.notifier).refresh());
      }
    }
    // D151: cancelled while it went out: stop what it queued, with no
    // "sent" toast; a failed stop is toasted ([cancelOrStop]).
    if (_stopWhenSent.remove(p.id) && job != null) {
      _remove(p, null);
      unawaited(cancelOrStop(p.id));
      return;
    }
    if (tag is TaskStarted) {
      _remove(p, SentNotice(pair: p.pair));
      return;
    }
    if (scan is TaskStarted) {
      // The scan is queued; its Auto tag is not.
      _remove(p, TagNotSentNotice(tag ?? const TaskDeclined()));
      _row(p, tag, pair: false, nothingSent: false);
      return;
    }
    _end(p, tag, nothingSent: true);
  }

  void _end(PendingSend p, TaskStartOutcome? why, {required bool nothingSent}) {
    _remove(p, NotSentNotice(pair: p.pair));
    _row(p, why, pair: p.pair, nothingSent: nothingSent);
  }

  void _row(
    PendingSend p,
    TaskStartOutcome? why, {
    required bool pair,
    required bool nothingSent,
    bool cancelled = false,
  }) {
    state = state.copyWith(
      notSent: <NotSent>[
        NotSent(
          id: p.id,
          pair: pair,
          scope: p.scope,
          why: why,
          nothingSent: nothingSent,
          cancelled: cancelled,
        ),
        ...state.notSent,
      ].take(keepNotSent).toList(),
    );
  }

  /// Removes [p] from the pending sends; [notice] (if any) is toasted.
  void _remove(PendingSend p, SendNotice? notice) {
    state = state.copyWith(
      pending: <PendingSend>[
        for (final PendingSend q in state.pending)
          if (q.id != p.id) q,
      ],
      notices: notice == null ? null : <SendNotice>[...state.notices, notice],
    );
    _sending.remove(p.id);
    unawaited(_persist(p.serverId));
    _stopWhenSent.remove(p.id);
  }

  Future<void> _persist(String serverId) {
    if (serverId.isEmpty) return Future<void>.value();
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    final Object json = <String, Object?>{
      'v': 1,
      'run': _run,
      'sends': <Object?>[
        for (final PendingSend p in state.pending)
          if (p.serverId == serverId && !_sending.contains(p.id))
            <String, Object?>{'pair': p.pair},
      ],
    };
    return queueSnapshotWrite(
      store,
      snapshotName,
      serverId,
      () => store.write(snapshotName, serverId, json),
    );
  }

  /// D134.3: a note left by a run that closed with sends pending.
  Future<void> _restore(String serverId) async {
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    await snapshotWritesDone(store, snapshotName, serverId);
    final Object? json = await store.read(snapshotName, serverId);
    if (!ref.mounted) return;
    if (json is! Map || json['v'] != 1 || json['run'] == _run) return;
    final Object? sends = json['sends'];
    if (sends is! List || sends.isEmpty) return;
    final bool pair = sends.any((Object? s) => s is Map && s['pair'] == true);
    state = state.copyWith(
      notices: <SendNotice>[
        ...state.notices,
        AppClosedNotice(pair: pair),
      ],
    );
    await _persist(serverId); // this run's own (usually empty) list
  }
}

/// r1 B1: a send that reached Stash: its job, the server it went to, and
/// when this phone's launch of it was made (null when none was recorded).
class _SentJob {
  const _SentJob({
    required this.serverId,
    required this.jobId,
    required this.launchAt,
  });

  final String serverId;
  final String jobId;
  final DateTime? launchAt;
}

final NotifierProvider<TaskSendQueue, TaskSendQueueState>
taskSendQueueProvider = NotifierProvider<TaskSendQueue, TaskSendQueueState>(
  TaskSendQueue.new,
);
