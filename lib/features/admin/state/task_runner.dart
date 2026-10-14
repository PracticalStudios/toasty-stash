import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../data/connection/server_setup_models.dart' show ServerDirectory;
import '../../../data/graphql/schema_snapshot.dart';
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../data/repos/admin_repository.dart';
import '../../../data/repos/server_tasks_repository.dart';
import '../domain/clean_findings.dart';
import '../domain/task_input.dart';

part 'task_clean_check.dart';
part 'task_consent.dart';
part 'task_guards.dart';

/// Sends a request through the session (offline tracking, closed-session
/// guard); `ServerSession.run`.
typedef TaskSend = Future<Result<T>> Function<T>(
  Future<Result<T>> Function() request,
);

/// Shows the "Are you sure?" for [request]; true = the user confirmed.
typedef TaskConfirm = Future<bool> Function(TaskConfirmRequest request);

/// What a confirm names: the task, its scope, and for Clean how many
/// entries the check found.
class TaskConfirmRequest {
  const TaskConfirmRequest({
    required this.kind,
    required this.scope,
    required this.libraryFolders,
    this.entries,
    this.afterScan = false,
    this.widerFolders = const <String>[],
    this.reachUnknown = false,
  });

  final ServerTaskKind kind;
  final TaskScope scope;

  /// The server's library folders (named for "Whole library").
  final List<String> libraryFolders;
  final int? entries;

  /// Auto tag queued behind a scan of the same scope (D113.3).
  final bool afterScan;

  /// D105 r4 P3-1 (Generate's warning): chosen folders whose Stash path
  /// filter also reaches look-alike folders.
  final List<String> widerFolders;

  /// D105 r4 P3-1: that reach could not be read.
  final bool reachUnknown;
}

/// A task this app queued (jobs list "From this phone", the toast when it
/// ends).
class TaskLaunch {
  const TaskLaunch({
    required this.jobId,
    required this.kind,
    required this.scope,
    required this.at,
    this.check = false,
    this.after,
    this.serverAddTime,
  });

  final String jobId;
  final ServerTaskKind kind;
  final TaskScope scope;
  final DateTime at;

  /// D105 r6 P2-2: the server's own `addTime` of [jobId], from the first
  /// poll that saw it. Stash numbers jobs from 1 again after it restarts,
  /// so a job id alone may later name someone else's job; a job whose
  /// `addTime` differs is not this launch. Null until first seen.
  final DateTime? serverAddTime;

  /// This launch with the server's [addTime] recorded.
  TaskLaunch withServerAddTime(DateTime addTime) => TaskLaunch(
    jobId: jobId,
    kind: kind,
    scope: scope,
    at: at,
    check: check,
    after: after,
    serverAddTime: addTime,
  );

  /// Whether [job] is this launch (same id and, once known, same
  /// `addTime`).
  bool isJob(ServerJob job) {
    if (job.id != jobId) return false;
    final DateTime? t = serverAddTime;
    return t == null || job.addTime.isAtSameMomentAs(t);
  }

  /// The Clean check (a dry run); no toast when it ends.
  final bool check;

  /// The job this one was queued behind (D113.3: the scan an Auto tag
  /// follows). Stopping that job in this app stops this one too, and when
  /// it ends stopped or failed, this app stops this one (while it runs).
  final String? after;
}

/// Why the runner did not send a task.
enum TaskRefusal {
  /// The server has no such task.
  notOffered,

  /// The server's task input has no `paths` (only the whole library).
  noFolderSupport,

  /// The check did not allow a real clean (dry run only, nothing found,
  /// library folder missing, or already used).
  checkNotUsable,

  /// A library folder in the scope is missing or could not be confirmed.
  libraryFolderMissing,

  /// The check is out of date: older than [TaskRunner.checkTtl], a task
  /// is queued now, or the server connection was renewed (the page also
  /// counts a job it saw start after the check). Check again.
  checkStale,

  /// D107: a chosen folder is not a library folder or inside one.
  outsideLibrary,

  /// D105 r4 B1: Stash's own path filter for a chosen folder also reaches
  /// items in folders that were not chosen (look-alike names: `_` and `%`
  /// are SQL wildcards, and case is ignored). [TaskRefused.folders] names
  /// the chosen folders.
  widerThanChosen,

  /// D105 r4 B1: what Stash's path filter reaches could not be read.
  reachUnknown,

  /// D105 r5 P2-A: Auto tag on chosen folders waits for an empty queue (a
  /// job ahead of it could add items to a look-alike folder first); r7
  /// P3-3: the real Clean too (other jobs are queued or running).
  queueBusy,

  /// D105 r7 P3-3: the server's job queue could not be read.
  queueUnknown,
}

sealed class TaskStartOutcome {
  const TaskStartOutcome();
}

final class TaskStarted extends TaskStartOutcome {
  const TaskStarted(this.jobId);
  final String jobId;
}

/// The user said Cancel in the confirm.
final class TaskDeclined extends TaskStartOutcome {
  const TaskDeclined();
}

final class TaskRefused extends TaskStartOutcome {
  const TaskRefused(
    this.reason, {
    this.missing = const <String, int>{},
    this.folders = const <String>[],
  });
  final TaskRefusal reason;

  /// For [TaskRefusal.libraryFolderMissing]: folder -> entries inside, or
  /// [notSeenNow] for a folder the server no longer shows (P1-1), or
  /// [notSeenAtCheck] for a scope folder the check itself could not see
  /// (r5 P3-3).
  final Map<String, int> missing;

  /// For [TaskRefusal.widerThanChosen]: the chosen folders concerned.
  final List<String> folders;

  /// A [missing] value: the folder was there at the check and the server
  /// does not show it now (or its sub-folders went away).
  static const int notSeenNow = -1;

  /// A [missing] value: a scope folder whose listing failed, or whose
  /// parent did not name it, when the check finished (r5 P3-3).
  static const int notSeenAtCheck = -2;
}

final class TaskFailed extends TaskStartOutcome {
  const TaskFailed(this.failure);
  final Failure failure;
}

/// What [TaskRunner.scanThenAutoTag] did.
class ScanThenAutoTagOutcome {
  const ScanThenAutoTagOutcome(this.scan, [this.autoTag]);

  /// The scan's outcome; a refusal of either task and a Cancel in the
  /// confirm are reported here, and then nothing was sent.
  final TaskStartOutcome scan;

  /// The Auto tag's outcome; null when it was not sent (the scan was not
  /// queued).
  final TaskStartOutcome? autoTag;
}

/// The one way the app starts, checks and stops server tasks (D105).
///
/// Guarantees, all enforced here (the repository re-checks the scope):
/// * every task names its [TaskScope]; there is no default scope and an
///   empty folder list cannot be built ([ChosenFoldersScope] throws);
/// * a chosen-folders task is refused when the server's input has no
///   `paths` (it would run on the whole library);
/// * Auto tag and the real Clean always go through [TaskConfirm], also
///   the Auto tag queued behind a scan ([scanThenAutoTag]; D134's
///   [TaskRunnerConsent.sendConsented] sends only with the
///   [AutoTagConsent] a confirm produced);
/// * Auto tag on chosen folders is refused, before and after its confirm,
///   when Stash's own path filter (a SQL `LIKE`) also reaches items in
///   folders that were not chosen (D105 r4 B1); Generate warns instead;
/// * the real Clean is only reachable with a [CleanCheck] this runner
///   produced from a finished dry run: same scope, same zip switch, used
///   once, at most [checkTtl] old, no task queued since, nothing missing,
///   and, before and after the confirm, every folder the check probed
///   (count targets, then everything below them breadth-first up to
///   [maxProbes] folders; the check says when that budget ran out)
///   re-checked for a dropped drive.
class TaskRunner {
  TaskRunner({
    required this.tasks,
    required this.admin,
    required this.send,
    this.schema,
    this.onLaunched,
    DateTime Function()? clock,
    this.checkPoll = const Duration(seconds: 1),
    this.logGrace = const Duration(seconds: 3),
    this.liveReadyTimeout = const Duration(seconds: 10),
    this.liveSettle = const Duration(milliseconds: 1500),
    this.checkTtl = const Duration(minutes: 3),
    this.maxProbes = 300,
    this.maxLogLag = const Duration(seconds: 60),
    this.probeConcurrency = 4,
  }) : _clock = clock ?? DateTime.now;

  final ServerTasksRepository tasks;
  final AdminRepository admin;
  final TaskSend send;

  /// The server's probed schema; null = unknown (everything offered; the
  /// server then refuses what it lacks, and nothing is pruned on the way).
  final SchemaSnapshot? schema;
  final void Function(TaskLaunch launch)? onLaunched;
  final DateTime Function() _clock;

  /// How often the check asks for its job.
  final Duration checkPoll;

  /// How long the check keeps reading the log after its job ended (the
  /// server sends log lines in batches).
  final Duration logGrace;

  /// How long the check waits for the live log to open.
  final Duration liveReadyTimeout;

  /// Pause between the live log opening and the dry run starting (the
  /// server registers the subscription a moment after it is sent). The
  /// check's own start line still has to arrive, or it is not trusted.
  final Duration liveSettle;

  /// How long a finished check may be used for the real Clean.
  final Duration checkTtl;

  /// Most folders one check may probe; beyond that it cannot be told.
  final int maxProbes;

  /// D105 r4 P2-2: how far the live log may fall behind the server while a
  /// check runs. Stash drops log batches for a reader more than ~200
  /// batches (at most one a second) behind; a check that fell further
  /// behind than this is not trusted.
  final Duration maxLogLag;

  /// Server reads the guards run at once (counts, folder listings).
  final int probeConcurrency;

  /// D105 r4 P3-3: the server's kind, from its library folders.
  static bool windowsFor(List<String> libraryFolders) =>
      serverIsWindows(libraryFolders);

  /// Whether the server has task [kind] (hidden otherwise).
  bool offers(ServerTaskKind kind) => _hasMutation(kind.mutation);

  /// Whether the server can stop jobs.
  bool get canStop => _hasMutation('stopJob');

  /// D105 r7 P2-A: whether the server has `findFolders` (Stash v0.29.0 and
  /// newer), so Clean's folder pass can be counted; a server with
  /// `findFiles` but not this (a development build between the two) counts
  /// files only (the loss: an empty folder-based gallery's metadata). An
  /// unknown schema is assumed to have it (a server without it then fails
  /// the check closed).
  bool get countsFolders => _hasQuery('findFolders');

  /// D105 r8 P2-A: whether the server has `findFiles` (added with
  /// `findFolders` in Stash v0.29.0). Every Clean check counts tracked files
  /// with it (the disconnected-drive guard, a chosen folder's reach), so
  /// without it (v0.27, v0.28) the check is refused before the dry run, with
  /// a true reason; Stash's web page can still clean. An unknown schema is
  /// assumed to have it (a server without it then fails the check closed).
  bool get countsFiles => _hasQuery('findFiles');

  bool _hasQuery(String name) {
    final SchemaSnapshot? s = schema;
    if (s == null || s.fieldsOf(s.queryType).isEmpty) return true;
    return s.hasRootField(s.queryType, name);
  }

  /// Whether switches can be saved the way the web UI saves them.
  bool get canSaveDefaults => _hasMutation('configureUI', arg: 'partial');

  /// Input fields of [kind] on this server, null when unknown.
  Set<String>? inputKeys(ServerTaskKind kind) {
    final SchemaSnapshot? s = schema;
    if (s == null || !s.hasType(kind.inputType)) return null;
    return s.inputFieldsOf(kind.inputType)?.keys.toSet();
  }

  /// Whether [kind] can run on chosen folders here.
  bool supportsFolders(ServerTaskKind kind) =>
      inputKeys(kind)?.contains('paths') ?? true;

  /// Switches of [kind] this server has, in the web UI's order.
  List<TaskSwitchDef> switchesFor(ServerTaskKind kind) {
    final Set<String>? keys = inputKeys(kind);
    return <TaskSwitchDef>[
      for (final TaskSwitchDef d in taskSwitchCatalog[kind]!)
        if (keys == null || keys.contains(d.key)) d,
    ];
  }

  TaskRefused? _refusal(
    ServerTaskKind kind,
    TaskScope scope,
    List<String> libraryFolders,
  ) {
    if (!offers(kind)) return const TaskRefused(TaskRefusal.notOffered);
    if (scope case ChosenFoldersScope(:final List<String> folders)) {
      if (!supportsFolders(kind)) {
        return const TaskRefused(TaskRefusal.noFolderSupport);
      }
      // D107: only library folders or folders inside them.
      if (folders.any((String f) => !isInsideLibrary(f, libraryFolders))) {
        return const TaskRefused(TaskRefusal.outsideLibrary);
      }
    }
    return null;
  }

  Future<TaskStartOutcome> _send(
    ServerTaskKind kind,
    TaskScope scope,
    Map<String, Object> input, {
    required List<String> libraryFolders,
    bool check = false,
    String? after,
  }) async {
    final Result<String> r = await send<String>(
      () => tasks.start(kind, scope, input, libraryFolders: libraryFolders),
    );
    switch (r) {
      case Ok<String>(:final String value):
        onLaunched?.call(
          TaskLaunch(
            jobId: value,
            kind: kind,
            scope: scope,
            at: _clock(),
            check: check,
            after: after,
          ),
        );
        return TaskStarted(value);
      case Err<String>(:final Failure failure):
        return TaskFailed(failure);
    }
  }

  /// Queues Scan on [scope] with [switches] (no confirm, as the web UI).
  Future<TaskStartOutcome> scan(
    TaskScope scope,
    Map<String, bool> switches, {
    required List<String> libraryFolders,
  }) {
    final TaskRefused? no = _refusal(
      ServerTaskKind.scan,
      scope,
      libraryFolders,
    );
    if (no != null) return Future<TaskStartOutcome>.value(no);
    return _send(
      ServerTaskKind.scan,
      scope,
      buildTaskInput(
        ServerTaskKind.scan,
        scope,
        switches,
        serverKeys: inputKeys(ServerTaskKind.scan),
      ),
      libraryFolders: libraryFolders,
    );
  }

  /// Queues Generate on [scope]; [preview] is the server's own preview
  /// settings, read when the task starts (no confirm, as the web UI).
  ///
  /// D105 r4 P3-1: when Stash's path filter for a chosen folder also
  /// reaches look-alike folders (or that cannot be read), [confirm] is
  /// asked first with the folders named (a warning: Generate removes no
  /// library data); without [confirm] it is refused.
  Future<TaskStartOutcome> generate(
    TaskScope scope,
    Map<String, bool> switches, {
    required PreviewSettings preview,
    required List<String> libraryFolders,
    TaskConfirm? confirm,
  }) async {
    final TaskRefused? no = _refusal(
      ServerTaskKind.generate,
      scope,
      libraryFolders,
    );
    if (no != null) return no;
    final TaskRefused? wider = await _wider(
      ServerTaskKind.generate,
      scope,
      libraryFolders,
    );
    if (wider != null) {
      if (confirm == null) return wider;
      final bool yes = await confirm(
        TaskConfirmRequest(
          kind: ServerTaskKind.generate,
          scope: scope,
          libraryFolders: libraryFolders,
          widerFolders: wider.folders,
          reachUnknown: wider.reason == TaskRefusal.reachUnknown,
        ),
      );
      if (!yes) return const TaskDeclined();
    }
    return _send(
      ServerTaskKind.generate,
      scope,
      buildTaskInput(
        ServerTaskKind.generate,
        scope,
        switches,
        preview: preview,
        serverKeys: inputKeys(ServerTaskKind.generate),
      ),
      libraryFolders: libraryFolders,
    );
  }

  /// Asks [confirm], then queues Auto tag on [scope].
  Future<TaskStartOutcome> autoTag(
    TaskScope scope,
    Map<String, bool> switches, {
    required List<String> libraryFolders,
    required TaskConfirm confirm,
  }) async {
    final TaskRefused? no =
        _refusal(ServerTaskKind.autoTag, scope, libraryFolders) ??
        await _autoTagGuards(scope, libraryFolders);
    if (no != null) return no;
    final bool yes = await confirm(
      TaskConfirmRequest(
        kind: ServerTaskKind.autoTag,
        scope: scope,
        libraryFolders: libraryFolders,
      ),
    );
    if (!yes) return const TaskDeclined();
    // Again after the confirm: files may have been added meanwhile, or a
    // job queued ahead of it (r5 P2-A).
    final TaskRefused? after = await _autoTagGuards(scope, libraryFolders);
    if (after != null) return after;
    return _send(
      ServerTaskKind.autoTag,
      scope,
      buildTaskInput(
        ServerTaskKind.autoTag,
        scope,
        switches,
        serverKeys: inputKeys(ServerTaskKind.autoTag),
      ),
      libraryFolders: libraryFolders,
    );
  }

  /// The Scan page's "Also run Auto Tag on the same paths" (D113.3): asks
  /// [confirm] for the Auto tag (D105: Auto tag always confirms, also for
  /// the whole library), then queues Scan on [scope] and, only when the scan
  /// was queued, Auto tag on the very same [scope] right behind it (the
  /// server runs one job at a time, in order). Both get identical `paths`
  /// by construction (the repository checks each again).
  ///
  /// Nothing is sent when either task must not run on exactly this scope
  /// (not offered, a chosen-folders scope whose input has no `paths`, D107
  /// outside the library, Stash's path filter reaching look-alike folders
  /// before or after the confirm) or the user says Cancel. The Auto tag is recorded
  /// as queued [TaskLaunch.after] the scan, so stopping the scan in this
  /// app stops it too.
  Future<ScanThenAutoTagOutcome> scanThenAutoTag(
    TaskScope scope,
    Map<String, bool> scanSwitches,
    Map<String, bool> autoTagSwitches, {
    required List<String> libraryFolders,
    required TaskConfirm confirm,
  }) async {
    final TaskRefused? no =
        _refusal(ServerTaskKind.scan, scope, libraryFolders) ??
        _refusal(ServerTaskKind.autoTag, scope, libraryFolders) ??
        await _autoTagGuards(scope, libraryFolders);
    if (no != null) return ScanThenAutoTagOutcome(no);
    final bool yes = await confirm(
      TaskConfirmRequest(
        kind: ServerTaskKind.autoTag,
        scope: scope,
        libraryFolders: libraryFolders,
        afterScan: true,
      ),
    );
    if (!yes) return const ScanThenAutoTagOutcome(TaskDeclined());
    // Again after the confirm (D105 r4 B1, r5 P2-A). The paired scan is
    // queued after this, so the queue must still be empty here.
    final TaskRefused? after = await _autoTagGuards(scope, libraryFolders);
    if (after != null) return ScanThenAutoTagOutcome(after);
    final TaskStartOutcome scanned = await _send(
      ServerTaskKind.scan,
      scope,
      buildTaskInput(
        ServerTaskKind.scan,
        scope,
        scanSwitches,
        serverKeys: inputKeys(ServerTaskKind.scan),
      ),
      libraryFolders: libraryFolders,
    );
    if (scanned is! TaskStarted) return ScanThenAutoTagOutcome(scanned);
    final TaskStartOutcome tagged = await _send(
      ServerTaskKind.autoTag,
      scope,
      buildTaskInput(
        ServerTaskKind.autoTag,
        scope,
        autoTagSwitches,
        serverKeys: inputKeys(ServerTaskKind.autoTag),
      ),
      libraryFolders: libraryFolders,
      after: scanned.jobId,
    );
    return ScanThenAutoTagOutcome(scanned, tagged);
  }

  /// Starts the Clean check (Stash's dry run) on [scope]. The returned run
  /// reports progress and ends in [CheckDone] with a [CleanCheck], or in a
  /// state that offers no Clean.
  CleanCheckRun check(
    TaskScope scope, {
    required bool ignoreZipFileContents,
    required bool dryRunOnly,
    required TaskServerConfig config,
  }) {
    final CleanCheckRun run = CleanCheckRun._(this);
    unawaited(
      run._run(
        scope: scope,
        ignoreZip: ignoreZipFileContents,
        dryRunOnly: dryRunOnly,
        config: config,
      ),
    );
    return run;
  }

  /// The real Clean: repeats [check]'s exact scope and zip switch with
  /// `dryRun: false`, after re-checking the folders and asking [confirm].
  ///
  /// Refused unless [check] came from this runner, found entries, was not
  /// a dry-run-only check, has nothing disconnected, was not used, is at
  /// most [checkTtl] old and no task is queued. Both before the confirm and
  /// after the user says yes, [_recheck] repeats: the expiry, the empty
  /// queue, the folder presence probe (D105 r4 P1-1: a folder the check saw
  /// that the server no longer lists, or whose sub-folders went away, as
  /// when a drive or share dropped after the check) and the tracked-file
  /// counts. The counts alone cannot see a drive that dropped after the
  /// check (unplugging changes no database row); the presence probe can,
  /// except for files lying flat in a mount point with no sub-folders
  /// (the server lists folders only). Unknown = refused.
  Future<TaskStartOutcome> clean(
    CleanCheck check, {
    required TaskConfirm confirm,
  }) async {
    final TaskRefused? no = _refusal(
      ServerTaskKind.clean,
      check.scope,
      check.allLibraryFolders,
    );
    if (no != null) return no;
    if (!check.isFrom(this)) {
      return const TaskRefused(TaskRefusal.checkStale);
    }
    if (!check.canClean) return const TaskRefused(TaskRefusal.checkNotUsable);
    final TaskRefused? before = await _recheck(check);
    if (before != null) return before;
    final bool yes = await confirm(
      TaskConfirmRequest(
        kind: ServerTaskKind.clean,
        scope: check.scope,
        libraryFolders: check.allLibraryFolders,
        entries: check.total,
      ),
    );
    if (!yes) return const TaskDeclined();
    if (check._used) return const TaskRefused(TaskRefusal.checkNotUsable);
    // Again after the confirm: the dialog may have been open for minutes
    // (a drive that dropped meanwhile shows in the presence probe).
    final TaskRefused? after = await _recheck(check);
    if (after != null) return after;
    if (check._used) return const TaskRefused(TaskRefusal.checkNotUsable);
    // Used once, even when sending fails: a lost answer may still have
    // queued it, so another Clean needs a new check.
    check._used = true;
    return _send(
      ServerTaskKind.clean,
      check.scope,
      buildTaskInput(
        ServerTaskKind.clean,
        check.scope,
        <String, bool>{'ignoreZipFileContents': check.ignoreZipFileContents},
        dryRun: false,
        serverKeys: inputKeys(ServerTaskKind.clean),
      ),
      libraryFolders: check.allLibraryFolders,
    );
  }

  /// The checks a Clean repeats right before sending, in this order: [check]
  /// not expired; Stash's Clean filter not reaching look-alike folders;
  /// nothing looking like a disconnected drive by the tracked-file counts
  /// (slow); every folder the check saw still there as it was
  /// ([_presence], quick); the job queue empty (a read failure refuses),
  /// read last (r6 P3-1). Null = go ahead.
  Future<TaskRefused?> _recheck(CleanCheck check) async {
    if (check.expiredAt(_clock())) {
      return const TaskRefused(TaskRefusal.checkStale);
    }
    final bool windows = windowsFor(check.allLibraryFolders);
    // r5 P1-B: Stash's Clean filter must not reach look-alike folders.
    final TaskRefused? wider = await _cleanWider(
      check.scope,
      check.allLibraryFolders,
    );
    if (wider != null) return wider;
    // The slow counts first, the quick presence probe last, right before
    // the send (r5 P3-2): a drive that drops during the counts is still
    // seen.
    final Map<String, int>? missing = await _disconnected(
      check.scopeFolders,
      check.entryList,
      windows: windows,
    );
    if (missing == null || missing.isNotEmpty) {
      return TaskRefused(
        TaskRefusal.libraryFolderMissing,
        missing: missing ?? const <String, int>{},
      );
    }
    final Map<String, FolderPresence> now = await _presence(
      check.presence.keys.toList(),
      windows: windows,
    );
    final Map<String, int> gone = <String, int>{
      for (final MapEntry<String, FolderPresence> e in check.presence.entries)
        if (e.value.goneIn(now[e.key])) e.key: TaskRefused.notSeenNow,
    };
    if (gone.isNotEmpty) {
      return TaskRefused(TaskRefusal.libraryFolderMissing, missing: gone);
    }
    // r6 P3-1: the queue last, right before the send (a job queued during
    // the counts is seen).
    final Result<List<ServerJob>> queue = await send<List<ServerJob>>(
      admin.jobQueue,
    );
    // r7 P3-3: each refusal names its real cause.
    switch (queue) {
      case Err<List<ServerJob>>():
        return const TaskRefused(TaskRefusal.queueUnknown);
      case Ok<List<ServerJob>>(:final List<ServerJob> value):
        if (value.isNotEmpty) return const TaskRefused(TaskRefusal.queueBusy);
    }
    if (check.expiredAt(_clock())) {
      return const TaskRefused(TaskRefusal.checkStale);
    }
    return null;
  }

  /// Stops job [jobId] (no confirm, as the web UI).
  Future<Result<bool>> stop(String jobId) =>
      send<bool>(() => tasks.stopJob(jobId));

  /// Saves [switches] of [kind] as the shared default (the web UI's
  /// `ui.taskDefaults`). Clean is never saved.
  Future<Result<void>> saveDefaults(
    ServerTaskKind kind,
    Map<String, bool> switches,
  ) {
    final Map<String, Object>? payload = taskDefaultsPayload(
      kind,
      switches,
      serverKeys: inputKeys(kind),
    );
    if (payload == null || !canSaveDefaults) {
      return Future<Result<void>>.value(const Ok<void>(null));
    }
    return send<void>(() => tasks.saveTaskDefaults(kind.defaultsKey!, payload));
  }

  /// One folder on the server (the folder browser).
  Future<Result<ServerDirectory>> directory(String? path) =>
      send<ServerDirectory>(() => tasks.directory(path));
}
