import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/task_input.dart';
import '../data/folder_tree_cache.dart';
import '../state/admin_providers.dart';
import '../state/folder_tree_providers.dart';
import '../state/task_providers.dart';
import '../state/task_runner.dart';
import '../state/task_send_queue.dart';
import 'jobs_view.dart' show jobStatusLabel;
import 'task_clean.dart';
import 'task_dialogs.dart';
import 'task_folder_picker.dart';
import 'task_parts.dart';
import 'task_window.dart';
import 'task_words.dart';

enum _Choice { folders, whole }

/// One task (D105 screens 2-6): where it runs (chosen folders or the whole
/// library, nothing picked at first), every switch the web UI has, and
/// Start naming the scope. Clean runs its check first.
class TaskPage extends ConsumerStatefulWidget {
  const TaskPage({super.key, required this.kind});
  final ServerTaskKind kind;

  @override
  ConsumerState<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends ConsumerState<TaskPage> {
  _Choice? _choice;
  List<String> _chosen = const <String>[];
  Map<String, bool>? _switches;
  TaskDefaultsSaver? _saver;
  CleanCheckRun? _run;
  CleanCheckState? _check;

  /// Library folders the real Clean found missing just before its confirm.
  Map<String, int> _lateMissing = const <String, int>{};

  /// The runner said the finished check is out of date.
  bool _staleFlag = false;

  /// Scan only: "Also run Auto Tag on the same paths" (owner task 3), off
  /// until the user checks it; never saved anywhere.
  bool _autoTagAfterScan = false;

  /// Re-draws a finished check so it shows when it expires.
  Timer? _tick;

  /// D118.3: the folder-tree cache this page holds while it is open, so the
  /// whole tree is fetched in the background before the picker opens.
  FolderTreeCache? _tree;

  /// A start (or the real Clean's re-check and confirm) is running: the
  /// page is locked.
  bool _busy = false;

  ServerTaskKind get kind => widget.kind;

  @override
  void dispose() {
    _tree?.release();
    _tick?.cancel();
    unawaited(_saver?.flush());
    _dropCheck();
    super.dispose();
  }

  /// The scope the user picked, or null while it is incomplete.
  TaskScope? get _scope => switch (_choice) {
    _Choice.whole => const WholeLibraryScope(),
    _Choice.folders when _chosen.isNotEmpty => ChosenFoldersScope(_chosen),
    _ => null,
  };

  void _dropCheck() {
    final CleanCheckRun? r = _run;
    _run = null;
    r?.state.removeListener(_onCheck);
    r?.dispose();
    _check = null;
    _lateMissing = const <String, int>{};
    _staleFlag = false;
    _tick?.cancel();
    _tick = null;
  }

  /// Any change to the scope or switches voids a Clean check.
  void _changed(VoidCallback f) => setState(() {
    f();
    if (kind == ServerTaskKind.clean) _dropCheck();
  });

  void _onCheck() {
    final CleanCheckRun? r = _run;
    if (r != null && mounted) setState(() => _check = r.state.value);
    if (_check is CheckDone) {
      _tick ??= Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  /// The finished check may no longer be used: the runner said so, it came
  /// from an older connection, it is too old, or another task started
  /// after it (the library may have changed).
  bool _stale(TaskRunner runner) {
    final CleanCheckState? c = _check;
    if (c is! CheckDone) return false;
    final CleanCheck k = c.check;
    if (_staleFlag || !k.isFrom(runner) || k.expiredAt(DateTime.now())) {
      return true;
    }
    return ref
        .read(jobsControllerProvider)
        .jobs
        .any(
          (ServerJob j) =>
              j.id != k.jobId &&
              (j.startTime ?? j.addTime).isAfter(k.finishedAt),
        );
  }

  void _flip(TaskRunner runner, String key, bool on) {
    _changed(() => _switches = <String, bool>{..._switches!, key: on});
    _saver ??= TaskDefaultsSaver(
      kind: kind,
      save: (Map<String, bool> v) => runner.saveDefaults(kind, v),
      onFailed: (Failure _) {
        if (mounted) {
          showStashToast(
            context,
            message: AppLocalizations.of(context).tasksDefaultsFailed,
          );
        }
      },
    );
    _saver!.changed(_switches!);
  }

  Future<void> _addFolders(List<String> library) async {
    final List<String>? picked = await TaskFlow.push<List<String>>(
      context,
      TaskFolderPicker(libraryFolders: library, initial: _chosen),
    );
    if (picked == null || !mounted) return;
    _changed(() {
      _chosen = picked;
      if (picked.isNotEmpty) _choice = _Choice.folders;
    });
  }

  Future<void> _start(TaskRunner runner, TaskServerConfig config) async {
    final TaskScope? scope = _scope;
    if (scope == null || _busy) return;
    final Map<String, bool> sw = _switches!;
    setState(() => _busy = true);
    // D134.1: the Auto tag confirm opens at once; a pending switch save is
    // sent after it (in [_askAndQueue]), never before.
    final bool asksFirst =
        kind == ServerTaskKind.autoTag ||
        (kind == ServerTaskKind.scan && _autoTagRuns(runner, scope));
    if (!asksFirst) await _saver?.flush();
    TaskStartOutcome? out;
    try {
      switch (kind) {
        case ServerTaskKind.scan when asksFirst:
          await _askAndQueue(runner, config, scope, scanSwitches: sw);
        case ServerTaskKind.scan:
          out = await runner.scan(
            scope,
            sw,
            libraryFolders: config.libraryFolders,
          );
        case ServerTaskKind.generate:
          // Preview settings as the server has them now (web UI).
          final Result<TaskServerConfig> fresh = await runner.send(
            runner.tasks.configuration,
          );
          final PreviewSettings? preview = fresh.valueOrNull?.preview;
          out = preview == null
              ? TaskFailed((fresh as Err<TaskServerConfig>).failure)
              : await runner.generate(
                  scope,
                  sw,
                  preview: preview,
                  libraryFolders: config.libraryFolders,
                  // D105 r4 P3-1: the look-alike warning.
                  confirm: (TaskConfirmRequest r) =>
                      showTaskConfirm(context, r),
                );
        case ServerTaskKind.autoTag:
          await _askAndQueue(runner, config, scope, autoTagSwitches: sw);
        case ServerTaskKind.clean:
          final CleanCheckState? c = _check;
          if (c is CheckDone &&
              c.check.canClean &&
              _lateMissing.isEmpty &&
              !_stale(runner)) {
            out = await runner.clean(
              c.check,
              confirm: (TaskConfirmRequest r) => showTaskConfirm(context, r),
            );
          } else {
            _startCheck(runner, scope, config, sw);
          }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (out != null && mounted) _outcome(out);
  }

  /// D134: Auto tag, alone or behind a Scan with "Also run Auto Tag on
  /// the same paths" on. The Auto tag confirm opens at once (only the
  /// local refusals before it, no server reads). Run: the window closes
  /// and the send joins [taskSendQueueProvider] (the Jobs row "Sending…";
  /// the safety checks run once there, then both tasks are sent). Back,
  /// outside tap or Cancel sends nothing ("Scan and Auto tag not sent.").
  Future<void> _askAndQueue(
    TaskRunner runner,
    TaskServerConfig config,
    TaskScope scope, {
    Map<String, bool>? scanSwitches,
    Map<String, bool>? autoTagSwitches,
  }) async {
    final bool pair = scanSwitches != null;
    final AutoTagAsk ask = await runner.askAutoTag(
      scope,
      libraryFolders: config.libraryFolders,
      afterScan: pair,
      confirm: _confirmHere,
    );
    unawaited(_saver?.flush());
    if (!mounted) return; // the page closed: nothing is sent
    final AppLocalizations l = AppLocalizations.of(context);
    final AutoTagConsent? consent = ask.consent;
    if (consent == null) {
      final TaskStartOutcome no = ask.outcome!;
      if (no is TaskDeclined && pair) {
        showStashToast(
          context,
          message: l.tasksNotSentPair(
            TaskWords.name(l, ServerTaskKind.scan),
            TaskWords.name(l, ServerTaskKind.autoTag),
          ),
        );
      } else {
        _outcome(no); // a local refusal; Cancel on Auto tag alone is quiet
      }
      return;
    }
    unawaited(
      ref
          .read(taskSendQueueProvider.notifier)
          .add(
            consent,
            scanSwitches: scanSwitches,
            autoTagSwitches:
                autoTagSwitches ??
                resolveTaskSwitches(ServerTaskKind.autoTag, config),
          ),
    );
    TaskFlow.of(context).close();
  }

  /// D134.1: the confirm shows only while this page is on top of the open
  /// task window with the app in front (the user is still in Settings);
  /// otherwise it counts as Cancel.
  Future<bool> _confirmHere(TaskConfirmRequest r) async {
    final AppLifecycleState? life = WidgetsBinding.instance.lifecycleState;
    if (!mounted ||
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        !TaskFlow.of(context).inFront ||
        (life != null && life != AppLifecycleState.resumed)) {
      return false;
    }
    return showTaskConfirm(context, r);
  }

  /// D118.3: holds the folder-tree cache and starts its background crawl
  /// once, for a task that can run on chosen folders.
  void _prefetchTree(TaskRunner runner, TaskServerConfig config) {
    if (_tree != null ||
        !runner.supportsFolders(kind) ||
        !ref.read(folderTreeCrawlProvider)) {
      return;
    }
    final FolderTreeCache cache = ref.read(folderTreeCacheProvider)..hold();
    _tree = cache;
    final List<String> roots = config.libraryFolders;
    unawaited(
      cache.hydrate(roots).then((_) {
        if (!mounted) return null;
        return cache.crawl(runner.directory, libraryRoots: roots);
      }),
    );
  }

  void _startCheck(
    TaskRunner runner,
    TaskScope scope,
    TaskServerConfig config,
    Map<String, bool> sw,
  ) {
    _dropCheck();
    final CleanCheckRun run = runner.check(
      scope,
      ignoreZipFileContents: sw['ignoreZipFileContents'] ?? false,
      dryRunOnly: sw['dryRun'] ?? false,
      config: config,
    );
    run.state.addListener(_onCheck);
    setState(() {
      _run = run;
      _check = run.state.value;
    });
  }

  void _outcome(TaskStartOutcome out) {
    final AppLocalizations l = AppLocalizations.of(context);
    switch (out) {
      case TaskStarted():
        final TaskFlow flow = TaskFlow.of(context);
        final BuildContext host = flow.host;
        flow.close();
        if (host.mounted) {
          showStashToast(host, message: l.tasksQueued(TaskWords.name(l, kind)));
        }
      case TaskDeclined():
        break;
      case TaskRefused(
        :final TaskRefusal reason,
        :final Map<String, int> missing,
      ):
        if (reason == TaskRefusal.checkStale) {
          setState(() => _staleFlag = true);
        } else if (reason == TaskRefusal.libraryFolderMissing) {
          setState(
            () => _lateMissing = missing.isEmpty
                ? const <String, int>{'': 0}
                : missing,
          );
        } else {
          // D105 r4 B1, r5 P3-4 (names the folders), r7 P3-3.
          showStashToast(context, message: taskRefusalText(l, out));
        }
      case TaskFailed(:final Failure failure):
        showStashToast(context, message: taskFailureText(l, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TaskRunner? runner = ref.watch(taskRunnerProvider);
    final AsyncValue<Result<TaskServerConfig>?> cfg = ref.watch(
      taskConfigProvider,
    );
    final TaskServerConfig? config = cfg.value?.valueOrNull;
    if (config != null && _switches == null) {
      _switches = resolveTaskSwitches(kind, config);
    }
    if (runner != null && config != null) _prefetchTree(runner, config);
    final Widget body;
    if (runner == null || config == null || _switches == null) {
      body = cfg.isLoading
          ? const Center(child: StashSpinner())
          : StateBlock(
              kind: StateBlockKind.error,
              icon: Icons.cloud_off_outlined,
              title: l.tasksLoadFailed,
              message: l.tasksLoadFailedDetail,
              actionLabel: l.tasksRetry,
              onAction: () => ref.invalidate(taskConfigProvider),
            );
      return TaskPageFrame(
        title: TaskWords.name(l, kind),
        // D182 Q2 A: loading, error and the options crossfade.
        body: StashStateSwap(
          phase: cfg.isLoading ? 'tasks-loading' : 'tasks-error',
          child: body,
        ),
      );
    }
    return TaskPageFrame(
      title: TaskWords.name(l, kind),
      body: StashStateSwap(
        phase: 'tasks-content',
        child: ListView(
          key: ValueKey<String>('tasks-page-${kind.name}'),
          padding: const EdgeInsets.only(bottom: StashTokens.space5),
          children: <Widget>[
            _lead(l),
            if (kind == ServerTaskKind.clean && _check != null)
              CleanCheckCard(
                state: _check!,
                libraryFolders: config.libraryFolders,
                lateMissing: _lateMissing,
                stale: _stale(runner),
              ),
            ..._where(l, runner, config),
            ..._autoTagOption(l, runner),
            ..._options(l, runner, config),
          ],
        ),
      ),
      bottom: _bottom(l, runner, config),
    );
  }

  Widget _lead(AppLocalizations l) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space1,
        StashTokens.space4,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            TaskWords.about(l, kind),
            style: t.bodyMedium?.copyWith(color: p.textMuted),
          ),
          // D122 (calm by default): no standing notes on the page; how the
          // check works, that media files are never deleted and the drive
          // caveat sit behind one small link (the confirm still says the
          // files are safe, D105.5).
          if (kind == ServerTaskKind.clean)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StashButton(
                key: const ValueKey<String>('tasks-clean-how'),
                label: l.tasksCleanHow,
                variant: StashButtonVariant.text,
                size: StashButtonSize.small,
                onPressed: () => showCleanHow(context),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _where(
    AppLocalizations l,
    TaskRunner runner,
    TaskServerConfig config,
  ) {
    final StashPalette p = StashPalette.of(context);
    final bool folders = runner.supportsFolders(kind);
    final List<String> lib = config.libraryFolders;
    return <Widget>[
      TaskSectionLabel(TaskWords.where(l, kind)),
      TaskCard(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TaskRadioRow(
                key: const ValueKey<String>('tasks-scope-folders'),
                title: l.tasksChosenFolders,
                subtitle: !folders
                    ? l.tasksWholeLibraryOnly
                    : (_chosen.isEmpty ? l.tasksChosenFoldersHint : null),
                selected: _choice == _Choice.folders,
                enabled: folders && !_busy,
                onTap: () => _changed(() => _choice = _Choice.folders),
              ),
              if (_chosen.isNotEmpty && folders)
                TaskChips(
                  paths: _chosen,
                  onRemove: (String f) {
                    if (_busy) return; // locked while starting
                    _changed(
                      () => _chosen = <String>[
                        for (final String c in _chosen)
                          if (c != f) c,
                      ],
                    );
                  },
                ),
            ],
          ),
          TaskRow(
            key: const ValueKey<String>('tasks-add-folders'),
            title: l.tasksAddFolders,
            accent: true,
            indent: true,
            enabled: folders && !_busy,
            leading: Icon(Icons.add, size: 20, color: p.action),
            onTap: () => _addFolders(lib),
          ),
          TaskRadioRow(
            key: const ValueKey<String>('tasks-scope-whole'),
            title: l.tasksWholeLibrary,
            subtitle: l.tasksWholeLibraryDetail(lib.length, lib.join(', ')),
            selected: _choice == _Choice.whole,
            enabled: !_busy,
            onTap: () => _changed(() => _choice = _Choice.whole),
          ),
        ],
      ),
    ];
  }

  /// Whether the Auto tag follow-up would run on exactly [scope] with the
  /// option on: the server offers it, and a chosen-folders scope is only
  /// used when its input has `paths` (never widen to the whole library).
  bool _autoTagRuns(TaskRunner runner, TaskScope? scope) {
    if (!_autoTagAfterScan || !runner.offers(ServerTaskKind.autoTag)) {
      return false;
    }
    return scope is! ChosenFoldersScope ||
        runner.supportsFolders(ServerTaskKind.autoTag);
  }

  /// The Scan page's "Also run Auto Tag on the same paths" option (owner
  /// task 3): only Scan has it, and it is hidden when the server has no
  /// Auto tag. Disabled while the chosen scope cannot carry Auto tag.
  List<Widget> _autoTagOption(AppLocalizations l, TaskRunner runner) {
    if (kind != ServerTaskKind.scan || !runner.offers(ServerTaskKind.autoTag)) {
      return const <Widget>[];
    }
    final bool fits =
        _scope is! ChosenFoldersScope ||
        runner.supportsFolders(ServerTaskKind.autoTag);
    return <Widget>[
      TaskCard(
        children: <Widget>[
          TaskSwitchRow(
            key: const ValueKey<String>('tasks-opt-autoTagAfterScan'),
            title: l.tasksScanAutoTag,
            subtitle: fits ? null : l.tasksWholeLibraryOnly,
            // Shown off while it cannot run on this scope (r1 P3-1); the
            // choice comes back when the scope fits again.
            value: _autoTagAfterScan && fits,
            enabled: !_busy && fits,
            onChanged: (bool on) => setState(() => _autoTagAfterScan = on),
          ),
        ],
      ),
      // D122: no standing caveat under the switch (the Stop pairing is
      // documented in code and help).
    ];
  }

  List<Widget> _options(
    AppLocalizations l,
    TaskRunner runner,
    TaskServerConfig config,
  ) {
    final Map<String, bool> v = _switches!;
    final bool locked =
        kind == ServerTaskKind.clean &&
        _run != null &&
        (_check is CheckStarting || _check is CheckRunning);
    return <Widget>[
      TaskSectionLabel(l.tasksOptions),
      TaskCard(
        children: <Widget>[
          for (final TaskSwitchDef d in runner.switchesFor(kind))
            TaskSwitchRow(
              key: ValueKey<String>('tasks-opt-${d.key}'),
              title: TaskWords.option(l, d.key),
              subtitle: TaskWords.help(l, d.key),
              value: v[d.key] ?? false,
              indent: d.parent != null,
              enabled:
                  !locked &&
                  !_busy &&
                  (d.parent == null || (v[d.parent] ?? false)),
              onChanged: (bool on) => _flip(runner, d.key, on),
            ),
        ],
      ),
      // D122: Clean's "not saved" note moved behind "How Clean works".
      if (kind != ServerTaskKind.clean) TaskNote(l.tasksSavedShared),
      if (kind == ServerTaskKind.generate)
        TaskNote(
          config.preview.excludesNothing
              ? l.tasksPreviewNote(
                  config.preview.segments,
                  config.preview.segmentDuration.toString(),
                  config.preview.preset,
                )
              : l.tasksPreviewNoteExcluding(
                  config.preview.segments,
                  config.preview.segmentDuration.toString(),
                  config.preview.preset,
                  config.preview.excludeStart,
                  config.preview.excludeEnd,
                ),
        ),
    ];
  }

  Widget _bottom(
    AppLocalizations l,
    TaskRunner runner,
    TaskServerConfig config,
  ) {
    final TaskScope? scope = _scope;
    final String? after = _startsAfter(l);
    final CleanCheckState? c = _check;
    final String startLabel = scope == null
        ? TaskWords.choose(l, kind)
        : TaskWords.start(l, kind, scope.folderCount);
    final Widget button;
    if (kind == ServerTaskKind.clean &&
        (c is CheckStarting || c is CheckRunning)) {
      // D212: the normal label with a spinner in place of the icon; "Checking…"
      // is the spinner's screen-reader label.
      button = Row(
        children: <Widget>[
          Expanded(
            child: StashButton(
              key: const ValueKey<String>('tasks-checking'),
              label: startLabel,
              icon: Icons.search,
              variant: StashButtonVariant.filled,
              loading: true,
              loadingSemanticLabel: l.tasksCheckingButton,
              onPressed: null,
              expand: true,
            ),
          ),
          const SizedBox(width: StashTokens.space2),
          StashButton(
            key: const ValueKey<String>('tasks-check-stop'),
            label: l.tasksStop,
            variant: StashButtonVariant.outline,
            onPressed: _run?.jobId == null ? null : () => _run?.stop(),
          ),
        ],
      );
    } else if (kind == ServerTaskKind.clean &&
        c is CheckDone &&
        (c.check.missing.isNotEmpty ||
            c.check.outsideScope.isNotEmpty ||
            c.check.narrow.isNotEmpty ||
            c.check.wider.isNotEmpty ||
            _lateMissing.isNotEmpty)) {
      // r2-P2-4: not a dead end; a reconnected drive can be checked again.
      button = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StashButton(
            key: const ValueKey<String>('tasks-clean-refused'),
            label: c.check.missing.isNotEmpty || _lateMissing.isNotEmpty
                ? l.tasksCantCleanMissing
                : c.check.outsideScope.isNotEmpty || c.check.wider.isNotEmpty
                ? l.tasksCantCleanOutside
                : l.tasksCantCleanNarrow,
            icon: Icons.cleaning_services_outlined,
            variant: StashButtonVariant.filled,
            onPressed: null,
            expand: true,
          ),
          const SizedBox(height: StashTokens.space2),
          StashButton(
            key: const ValueKey<String>('tasks-check-again'),
            label: l.tasksCheckAgain,
            icon: Icons.search,
            variant: StashButtonVariant.outline,
            expand: true,
            onPressed: _busy || scope == null
                ? null
                : () => _startCheck(runner, scope, config, _switches!),
          ),
        ],
      );
    } else if (kind == ServerTaskKind.clean &&
        c is CheckDone &&
        c.check.canClean &&
        !_stale(runner)) {
      button = SizedBox(
        width: double.infinity,
        child: TaskDangerButton(
          key: const ValueKey<String>('tasks-clean-real'),
          label: l.tasksCleanEntries(c.check.total),
          icon: Icons.cleaning_services_outlined,
          onPressed: _busy ? null : () => _start(runner, config),
        ),
      );
    } else {
      button = StashButton(
        key: const ValueKey<String>('tasks-start'),
        label: startLabel,
        icon: kind == ServerTaskKind.clean ? Icons.search : Icons.play_arrow,
        variant: StashButtonVariant.filled,
        loading: _busy,
        onPressed: scope == null || _busy ? null : () => _start(runner, config),
        expand: true,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (after != null)
          Padding(
            padding: const EdgeInsets.only(bottom: StashTokens.space2),
            child: Text(
              after,
              key: const ValueKey<String>('tasks-starts-after'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ),
        button,
      ],
    );
  }

  /// "Starts after the current task (…)" while the server is busy (it runs
  /// one job at a time).
  String? _startsAfter(AppLocalizations l) {
    final List<ServerJob> jobs = ref.watch(
      jobsControllerProvider.select((JobsState s) => s.jobs),
    );
    ServerJob? busy;
    for (final ServerJob j in jobs) {
      if (j.status == ServerJobStatus.running ||
          j.status == ServerJobStatus.stopping) {
        busy = j;
        break;
      }
      if (j.status == ServerJobStatus.ready) busy ??= j;
    }
    if (busy == null || _check is CheckRunning) return null;
    final String name = busy.description.isNotEmpty
        ? busy.description
        : jobStatusLabel(l, busy.status);
    return busy.progress == null
        ? l.tasksStartsAfter(name)
        : l.tasksStartsAfterPercent(name, (busy.progress! * 100).round());
  }
}
