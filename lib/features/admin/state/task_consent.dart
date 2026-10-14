part of 'task_runner.dart';

// D134: Scan + Auto tag (and Auto tag alone) in the new order: the Auto tag
// confirm opens at once (no server reads before it), and the safety checks
// run once afterwards, in the background, right before the tasks are sent.
// Every D105/D113 guard of [TaskRunner.scanThenAutoTag] stays: the same
// refusals, the same look-alike and queue checks, the queue read last.

/// The user's yes to an Auto tag on exactly [scope] (alone, or right behind
/// a scan of the same scope when [afterScan]). Only
/// [TaskRunnerConsent.askAutoTag] makes one, after [TaskConfirm] said yes,
/// so an Auto tag still never reaches the server without its confirm
/// (D105). Used once: it is spent when the tasks are sent.
class AutoTagConsent {
  AutoTagConsent._(this.scope, this.libraryFolders, {required this.afterScan});

  final TaskScope scope;

  /// The server's library folders when the user confirmed.
  final List<String> libraryFolders;

  /// A scan of the same [scope] is queued first (D113.3).
  final bool afterScan;

  bool _spent = false;
  bool _cancelled = false;

  /// The tasks were sent with this consent (it cannot be used again).
  bool get spent => _spent;

  /// D139.2: the user cancelled the send before anything reached Stash.
  bool get cancelled => _cancelled;

  /// D139.2: withdraws this consent if nothing was sent with it yet.
  /// Returns false when the send already started ([spent]); then nothing
  /// changes. Dart runs one thing at a time, and [TaskRunnerConsent.
  /// sendConsented] checks [cancelled] and marks the consent [spent] in one
  /// step right before the first send, so exactly one of the two wins: the
  /// tasks are sent, or the send is cancelled, never both.
  bool cancel() {
    if (_spent) return false;
    _cancelled = true;
    return true;
  }
}

/// What [TaskRunnerConsent.askAutoTag] got: a [consent], or why there is
/// none ([TaskRefused] before the confirm, [TaskDeclined] for Cancel).
typedef AutoTagAsk = ({AutoTagConsent? consent, TaskStartOutcome? outcome});

/// What [TaskRunnerConsent.sendConsented] did.
class ConsentedOutcome {
  const ConsentedOutcome({
    this.refused,
    this.scan,
    this.autoTag,
    this.cancelled = false,
  });

  /// The checks refused: nothing was sent.
  final TaskRefused? refused;

  /// The scan's outcome (null for Auto tag alone, or when refused).
  final TaskStartOutcome? scan;

  /// The Auto tag's outcome; null when it was not sent (refused, or the
  /// scan in front of it was not queued).
  final TaskStartOutcome? autoTag;

  /// D139.2: the consent was cancelled before the send; nothing was sent.
  final bool cancelled;

  /// Nothing reached the server.
  bool get nothingSent => scan is! TaskStarted && autoTag is! TaskStarted;

  /// Stash's queue was busy (D105 r5 P2-A): the caller may wait for it to
  /// empty and send again (D134.4).
  bool get queueBusy => refused?.reason == TaskRefusal.queueBusy;
}

extension TaskRunnerConsent on TaskRunner {
  /// D134.1: asks [confirm] for an Auto tag on [scope] at once. Only the
  /// local refusals run before it (the task is offered, a chosen-folders
  /// scope can be sent with `paths`, D107 inside the library); they read
  /// nothing from the server. The safety checks run later, once, in
  /// [sendConsented].
  Future<AutoTagAsk> askAutoTag(
    TaskScope scope, {
    required List<String> libraryFolders,
    required TaskConfirm confirm,
    bool afterScan = false,
  }) async {
    final TaskRefused? no =
        (afterScan
            ? _refusal(ServerTaskKind.scan, scope, libraryFolders)
            : null) ??
        _refusal(ServerTaskKind.autoTag, scope, libraryFolders);
    if (no != null) return (consent: null, outcome: no);
    final bool yes = await confirm(
      TaskConfirmRequest(
        kind: ServerTaskKind.autoTag,
        scope: scope,
        libraryFolders: libraryFolders,
        afterScan: afterScan,
      ),
    );
    if (!yes) return (consent: null, outcome: const TaskDeclined());
    return (
      consent: AutoTagConsent._(
        scope,
        List<String>.unmodifiable(libraryFolders),
        afterScan: afterScan,
      ),
      outcome: null,
    );
  }

  /// D134.1/4: runs every check [scanThenAutoTag] runs (the local
  /// refusals, look-alike folders, Stash's path filter reach, the queue
  /// empty for chosen folders, read last) ONCE, then sends: the scan with
  /// [scanSwitches] and, only when it was queued, the Auto tag right behind
  /// it ([TaskLaunch.after]); or the Auto tag alone ([scanSwitches] null).
  ///
  /// A refusal sends nothing and leaves [consent] unspent, so the caller
  /// may run this again (D134.4: after Stash's queue emptied). [consent]
  /// is spent right before the first send, even when that send fails (a
  /// lost answer may still have queued it). [beforeSend] runs (awaited)
  /// after the checks passed and right before the first send.
  ///
  /// D139.2: a [consent] cancelled ([AutoTagConsent.cancel]) before the
  /// send sends nothing ([ConsentedOutcome.cancelled]); the check for it
  /// and the step that spends the consent run together, with no wait in
  /// between, so a cancel and a send never both happen.
  Future<ConsentedOutcome> sendConsented(
    AutoTagConsent consent, {
    Map<String, bool>? scanSwitches,
    required Map<String, bool> autoTagSwitches,
    Future<void> Function()? beforeSend,
  }) async {
    if (consent.afterScan != (scanSwitches != null)) {
      throw ArgumentError('scanSwitches must be given exactly with afterScan');
    }
    if (consent._cancelled) return const ConsentedOutcome(cancelled: true);
    if (consent._spent) {
      return const ConsentedOutcome(
        refused: TaskRefused(TaskRefusal.checkNotUsable),
      );
    }
    final TaskScope scope = consent.scope;
    final List<String> lib = consent.libraryFolders;
    final TaskRefused? no =
        (consent.afterScan
            ? _refusal(ServerTaskKind.scan, scope, lib)
            : null) ??
        _refusal(ServerTaskKind.autoTag, scope, lib) ??
        await _autoTagGuards(scope, lib);
    // From here to `_spent = true`: no wait (D139.2, see AutoTagConsent.cancel).
    if (consent._cancelled) return const ConsentedOutcome(cancelled: true);
    if (no != null) return ConsentedOutcome(refused: no);
    if (consent._spent) {
      return const ConsentedOutcome(
        refused: TaskRefused(TaskRefusal.checkNotUsable),
      );
    }
    consent._spent = true;
    await beforeSend?.call();
    String? after;
    TaskStartOutcome? scanned;
    if (scanSwitches != null) {
      scanned = await _send(
        ServerTaskKind.scan,
        scope,
        buildTaskInput(
          ServerTaskKind.scan,
          scope,
          scanSwitches,
          serverKeys: inputKeys(ServerTaskKind.scan),
        ),
        libraryFolders: lib,
      );
      if (scanned is! TaskStarted) return ConsentedOutcome(scan: scanned);
      after = scanned.jobId;
    }
    final TaskStartOutcome tagged = await _send(
      ServerTaskKind.autoTag,
      scope,
      buildTaskInput(
        ServerTaskKind.autoTag,
        scope,
        autoTagSwitches,
        serverKeys: inputKeys(ServerTaskKind.autoTag),
      ),
      libraryFolders: lib,
      after: after,
    );
    return ConsentedOutcome(scan: scanned, autoTag: tagged);
  }

  /// D134.4: whether Stash's job queue is empty now (nothing waiting or
  /// running); null when it could not be read. One `jobQueue` read.
  Future<bool?> stashQueueIdle() async {
    final Result<List<ServerJob>> queue = await send<List<ServerJob>>(
      admin.jobQueue,
    );
    return switch (queue) {
      Err<List<ServerJob>>() => null,
      Ok<List<ServerJob>>(:final List<ServerJob> value) => !value.any(
        (ServerJob j) => j.status.isActive,
      ),
    };
  }
}
