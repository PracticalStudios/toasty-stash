part of 'task_runner.dart';

// The Clean check (D105.5): its run, its states and the single-use
// token that is the only way to the real Clean. A part of
// task_runner.dart so the token's constructor stays private to the
// runner's library.

/// A finished Clean check: the only way to the real Clean
/// ([TaskRunner.clean]). Made only by [TaskRunner.check]; used once;
/// expires after [TaskRunner.checkTtl].
final class CleanCheck {
  CleanCheck._(
    this._runner, {
    required this.scope,
    required this.ignoreZipFileContents,
    required this.dryRunOnly,
    required this.entryList,
    required this.emptyGalleries,
    required this.scopeFolders,
    required this.allLibraryFolders,
    required this.missing,
    required this.outsideScope,
    required this.jobId,
    required this.finishedAt,
    this.narrow = const <String>[],
    this.presence = const <String, FolderPresence>{},
    this.presenceTruncated = false,
    this.wider = const <String>[],
  });

  final TaskRunner _runner;
  final TaskScope scope;
  final bool ignoreZipFileContents;

  /// "Only perform a dry run" was on: the check is the whole task.
  final bool dryRunOnly;

  /// Files and folders the dry run would remove, in log order.
  final List<CleanEntry> entryList;

  /// Galleries with no images it would remove (named, not paths).
  final int emptyGalleries;

  /// Folders that must stay connected: the library folders the scope
  /// touches and the chosen folders (re-checked before the Clean).
  final List<String> scopeFolders;
  final List<String> allLibraryFolders;

  /// Folders found disconnected (-> entries inside), empty when all are
  /// there.
  final Map<String, int> missing;

  /// r3-P2-2: folders of entries outside the chosen folders (Stash's own
  /// path filter reaches look-alike folders); a Clean is refused while
  /// any exist.
  final List<String> outsideScope;

  /// D105 r4 P3-2: chosen folders Stash's Clean cannot see inside (its
  /// filter reaches fewer files there than the folder holds: a trailing
  /// separator, a drive root, forward slashes on Windows). The check's
  /// "nothing found" would not be honest there, so no Clean is offered.
  final List<String> narrow;

  /// D105 r4 P1-1: how the check's folders looked when it finished,
  /// compared again before and after the confirm.
  final Map<String, FolderPresence> presence;

  /// r5 P2-C: the presence probe ran out of its [TaskRunner.maxProbes]
  /// budget; folders deeper down were not probed (the check says so).
  final bool presenceTruncated;

  /// r5 P1-B: chosen folders whose Stash Clean filter also reaches files
  /// in look-alike folders that were not chosen (none missing yet). No
  /// Clean is offered.
  final List<String> wider;
  final String jobId;
  final DateTime finishedAt;
  bool _used = false;

  /// Paths of [entryList].
  List<String> get entries => <String>[
    for (final CleanEntry e in entryList) e.path,
  ];

  /// Everything the check counted (entries plus empty galleries).
  int get total => entryList.length + emptyGalleries;

  bool get used => _used;

  /// Made by [runner] (a renewed connection makes a new runner, and the
  /// check must be run again).
  bool isFrom(TaskRunner runner) => identical(_runner, runner);

  /// Whether the check is past [TaskRunner.checkTtl] at [now].
  bool expiredAt(DateTime now) => now.difference(finishedAt) > _runner.checkTtl;

  /// A real Clean may follow (D105.5: never while a folder looks
  /// disconnected).
  bool get canClean =>
      !dryRunOnly &&
      total > 0 &&
      missing.isEmpty &&
      outsideScope.isEmpty &&
      narrow.isEmpty &&
      wider.isEmpty &&
      !_used;
}

/// D105 r4 P1-1: one folder as the server showed it.
class FolderPresence {
  const FolderPresence({required this.listed, required this.children});

  /// Its parent's listing named it (always true for a root).
  final bool listed;

  /// Its sub-folders; null when its own listing failed.
  final List<String>? children;

  /// Whether the folder went away since this look: no longer listed by
  /// its parent, its own listing now fails, or it lost sub-folders (a
  /// dropped drive, share or mount). Unknown ([now] null) counts as gone.
  bool goneIn(FolderPresence? now) {
    if (now == null) return true;
    if (listed && !now.listed) return true;
    final List<String>? before = children;
    if (before == null) return false;
    final List<String>? after = now.children;
    return after == null || after.length < before.length;
  }
}

/// Where a Clean check is.
sealed class CleanCheckState {
  const CleanCheckState();
}

final class CheckStarting extends CleanCheckState {
  const CheckStarting();
}

final class CheckRunning extends CleanCheckState {
  const CheckRunning({required this.jobId, this.progress, this.waiting});
  final String jobId;
  final double? progress;

  /// Queued behind another job.
  final bool? waiting;
}

final class CheckDone extends CleanCheckState {
  const CheckDone(this.check);
  final CleanCheck check;
}

/// Why a check cannot be trusted ("Couldn't check"): no Clean offered.
enum CheckProblem {
  /// The server does not log Info lines.
  logLevel,

  /// The live log could not be opened.
  noLiveLog,

  /// The live log ended while the check ran.
  liveLogDropped,

  /// The job could not be followed.
  jobLost,

  /// A library folder could not be confirmed (server did not answer).
  foldersUnknown,

  /// The log did not show the whole dry run (its first or last line is
  /// missing), so entries may be missing from the count.
  logIncomplete,

  /// D105 r8 P2-A: the server has no `findFiles` (Stash before v0.29.0),
  /// so the check cannot count tracked files; refused before the dry run.
  serverTooOld,
}

final class CheckUnavailable extends CleanCheckState {
  const CheckUnavailable(this.problem);
  final CheckProblem problem;
}

final class CheckFailed extends CleanCheckState {
  const CheckFailed({this.failure, this.message});
  final Failure? failure;

  /// The job's own error text.
  final String? message;
}

final class CheckStopped extends CleanCheckState {
  const CheckStopped();
}

/// One running Clean check. [dispose] stops following it (the dry run
/// itself removes nothing and may finish on the server).
class CleanCheckRun {
  CleanCheckRun._(this._runner);

  final TaskRunner _runner;
  final ValueNotifier<CleanCheckState> state = ValueNotifier<CleanCheckState>(
    const CheckStarting(),
  );
  StreamSubscription<LiveEvent<List<ServerLogLine>>>? _log;
  String? _jobId;
  bool _disposed = false;
  bool _dropped = false;

  /// The dry run's job id once queued.
  String? get jobId => _jobId;

  void _set(CleanCheckState s) {
    if (!_disposed) state.value = s;
  }

  /// Stops the dry run's job.
  Future<Result<bool>> stop() {
    final String? id = _jobId;
    if (id == null) return Future<Result<bool>>.value(const Ok<bool>(false));
    return _runner.stop(id);
  }

  void dispose() {
    _disposed = true;
    unawaited(_log?.cancel());
    state.dispose();
  }

  Future<void> _run({
    required TaskScope scope,
    required bool ignoreZip,
    required bool dryRunOnly,
    required TaskServerConfig config,
  }) async {
    final TaskRunner r = _runner;
    final TaskRefused? no = r._refusal(
      ServerTaskKind.clean,
      scope,
      config.libraryFolders,
    );
    if (no != null) return _set(const CheckFailed());
    // r8 P2-A: without `findFiles` no count below could be read; say so at
    // once instead of after a dry run whose "Try again" could never work.
    if (!r.countsFiles) {
      return _set(const CheckUnavailable(CheckProblem.serverTooOld));
    }
    if (!config.logsInfo) {
      return _set(const CheckUnavailable(CheckProblem.logLevel));
    }
    // The log must be open before the dry run starts, or its first lines
    // are lost.
    final List<ServerLogLine> lines = <ServerLogLine>[];
    // D105 r4 P2-2: how far behind the server each batch arrives (client
    // clock minus line time; the clocks' offset cancels out in the spread).
    Duration? lagMin;
    Duration? lagMax;
    final Completer<bool> ready = Completer<bool>();
    _log = r.admin.logUpdates().listen(
      (LiveEvent<List<ServerLogLine>> e) {
        switch (e) {
          case LiveReady<List<ServerLogLine>>():
            if (!ready.isCompleted) ready.complete(true);
          case LiveData<List<ServerLogLine>>(:final List<ServerLogLine> value):
            lines.addAll(value);
            final DateTime got = r._clock();
            for (final ServerLogLine l in value) {
              final Duration lag = got.difference(l.time);
              if (lagMin == null || lag < lagMin!) lagMin = lag;
              if (lagMax == null || lag > lagMax!) lagMax = lag;
            }
          case LiveFailed<List<ServerLogLine>>():
            if (!ready.isCompleted) ready.complete(false);
            _dropped = true;
        }
      },
      onDone: () {
        if (!ready.isCompleted) ready.complete(false);
        _dropped = true;
      },
    );
    final bool open = await ready.future.timeout(
      r.liveReadyTimeout,
      onTimeout: () => false,
    );
    if (_disposed) return;
    if (!open) {
      unawaited(_log?.cancel());
      return _set(const CheckUnavailable(CheckProblem.noLiveLog));
    }
    // The subscription is sent, not yet registered by the server: give it
    // a moment. The run's own "Starting cleaning" line must still arrive.
    await Future<void>.delayed(r.liveSettle);
    if (_disposed) return;
    if (_dropped) {
      unawaited(_log?.cancel());
      return _set(const CheckUnavailable(CheckProblem.noLiveLog));
    }
    final TaskStartOutcome sent = await r._send(
      ServerTaskKind.clean,
      scope,
      buildTaskInput(
        ServerTaskKind.clean,
        scope,
        <String, bool>{'ignoreZipFileContents': ignoreZip},
        dryRun: true,
        serverKeys: r.inputKeys(ServerTaskKind.clean),
      ),
      libraryFolders: config.libraryFolders,
      check: true,
    );
    if (sent is! TaskStarted) {
      unawaited(_log?.cancel());
      return _set(
        CheckFailed(failure: sent is TaskFailed ? sent.failure : null),
      );
    }
    _jobId = sent.jobId;
    _set(CheckRunning(jobId: sent.jobId, waiting: true));
    final ServerJob? job = await _follow(sent.jobId);
    if (_disposed || job == null) return;
    await Future<void>.delayed(r.logGrace);
    if (_disposed) return;
    unawaited(_log?.cancel());
    if (_dropped) {
      return _set(const CheckUnavailable(CheckProblem.liveLogDropped));
    }
    final CleanLog log = readCleanLog(
      lines,
      start: job.startTime ?? job.addTime,
      end: job.endTime ?? r._clock(),
    );
    // Both the first and the last line of the run must have arrived, or
    // entries may be missing from the count.
    if (!log.complete) {
      return _set(const CheckUnavailable(CheckProblem.logIncomplete));
    }
    // D105 r4 P2-2: Stash drops batches without a word for a reader that
    // falls ~200 batches behind; a middle batch lost keeps the first and
    // last lines, so a reader that fell far behind is not trusted either.
    final Duration? lo = lagMin;
    final Duration? hi = lagMax;
    if (lo != null && hi != null && hi - lo > r.maxLogLag) {
      return _set(const CheckUnavailable(CheckProblem.logIncomplete));
    }
    final bool windows = TaskRunner.windowsFor(config.libraryFolders);
    final List<String> folders = scopeFoldersOf(scope, config.libraryFolders);
    final Map<String, int>? missing = await r._disconnected(
      folders,
      log.entries,
      windows: windows,
    );
    if (_disposed) return;
    if (missing == null) {
      return _set(const CheckUnavailable(CheckProblem.foldersUnknown));
    }
    // D105 r4 P3-2: a chosen folder Stash's Clean cannot see inside; r5
    // P1-B: one whose Clean filter also reaches look-alike folders.
    final List<String> narrow = <String>[];
    final List<String> wider = <String>[];
    if (scope case ChosenFoldersScope(folders: final List<String> chosen)) {
      for (final String f in chosen) {
        final Result<FileReach> n = await r.send<FileReach>(
          () => r.tasks.reachFiles(
            f,
            windows: windows,
            withFolders: r.countsFolders,
          ),
        );
        if (_disposed) return;
        switch (n) {
          case Err<FileReach>():
            return _set(const CheckUnavailable(CheckProblem.foldersUnknown));
          case Ok<FileReach>(:final FileReach value):
            if (value.reached < value.exact) narrow.add(f);
            if (fileReachWider(value)) wider.add(f);
        }
      }
    }
    final ({Map<String, FolderPresence> presence, bool truncated}) probe =
        await r._checkPresence(folders, log.entries, windows: windows);
    if (_disposed) return;
    // r5 P3-3: a scope folder the check itself could not see is refused
    // (a later look could not tell it went away).
    final Map<String, int> unseen = <String, int>{
      for (final String f in folders)
        if (probe.presence[f] case final FolderPresence p
            when !p.listed || p.children == null)
          f: TaskRefused.notSeenAtCheck,
    };
    _set(
      CheckDone(
        CleanCheck._(
          r,
          scope: scope,
          ignoreZipFileContents: ignoreZip,
          dryRunOnly: dryRunOnly,
          entryList: List<CleanEntry>.unmodifiable(log.entries),
          emptyGalleries: log.emptyGalleries,
          scopeFolders: List<String>.unmodifiable(folders),
          allLibraryFolders: List<String>.unmodifiable(config.libraryFolders),
          missing: Map<String, int>.unmodifiable(<String, int>{
            ...unseen,
            ...missing,
          }),
          outsideScope: List<String>.unmodifiable(
            entriesOutsideScope(scope, log.entries, windows: windows),
          ),
          narrow: List<String>.unmodifiable(narrow),
          wider: List<String>.unmodifiable(wider),
          presence: Map<String, FolderPresence>.unmodifiable(probe.presence),
          presenceTruncated: probe.truncated,
          jobId: sent.jobId,
          finishedAt: r._clock(),
        ),
      ),
    );
  }

  /// Follows the dry run until it ends; the finished job, or null when it
  /// failed, stopped or was lost (the state says which).
  Future<ServerJob?> _follow(String id) async {
    int misses = 0;
    while (!_disposed) {
      await Future<void>.delayed(_runner.checkPoll);
      if (_disposed) return null;
      if (_dropped) {
        unawaited(_log?.cancel());
        _set(const CheckUnavailable(CheckProblem.liveLogDropped));
        return null;
      }
      final Result<ServerJob?> r = await _runner.send<ServerJob?>(
        () => _runner.admin.findJob(id),
      );
      if (_disposed) return null;
      final ServerJob? job = r.valueOrNull;
      if (r is Err<ServerJob?>) {
        if (++misses < 30) continue;
      }
      if (job == null) {
        unawaited(_log?.cancel());
        _set(const CheckUnavailable(CheckProblem.jobLost));
        return null;
      }
      misses = 0;
      switch (job.status) {
        case ServerJobStatus.ready:
          _set(CheckRunning(jobId: id, waiting: true));
        case ServerJobStatus.running || ServerJobStatus.stopping:
          _set(CheckRunning(jobId: id, progress: job.progress));
        case ServerJobStatus.finished:
          return job;
        case ServerJobStatus.cancelled:
          unawaited(_log?.cancel());
          _set(const CheckStopped());
          return null;
        case ServerJobStatus.failed || ServerJobStatus.unknown:
          unawaited(_log?.cancel());
          _set(CheckFailed(message: job.error));
          return null;
      }
    }
    return null;
  }
}
