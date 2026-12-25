import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/theme_math.dart';
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/admin_format.dart';
import '../domain/log_buffer.dart';
import '../state/admin_providers.dart';
import '../state/task_providers.dart';
import '../state/task_runner.dart';
import '../state/task_send_queue.dart';
import 'admin_parts.dart';
import 'job_cancel.dart';
import 'jobs_pending.dart';
import 'task_window.dart';

/// Localized job status.
String jobStatusLabel(AppLocalizations l, ServerJobStatus s) => switch (s) {
  ServerJobStatus.ready => l.adminJobStatusReady,
  ServerJobStatus.running => l.adminJobStatusRunning,
  ServerJobStatus.finished => l.adminJobStatusFinished,
  ServerJobStatus.stopping => l.adminJobStatusStopping,
  ServerJobStatus.cancelled => l.adminJobStatusCancelled,
  ServerJobStatus.failed => l.adminJobStatusFailed,
  ServerJobStatus.unknown => l.adminJobStatusUnknown,
};

/// The job queue (H2): status, progress, description and times; list with
/// detail beside it on wide panes, detail in place with a back link on
/// narrow ones (tablet mockup §13). "Run a task" above the jobs and Cancel
/// on running and waiting jobs (D94.2, D94.6, D105, D151): jobs started in the
/// web UI show here and jobs started here show in the web UI.
class JobsView extends ConsumerWidget {
  const JobsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final JobsState state = ref.watch(jobsControllerProvider);
    final JobsController ctrl = ref.read(jobsControllerProvider.notifier);
    final int pollSeconds = ref
        .watch(liveFeedTimingProvider)
        .pollEvery
        .inSeconds;
    if (state.availability == AdminAvailability.noServer) {
      return const AdminNoServer();
    }
    if (state.availability == AdminAvailability.starting) {
      return const AdminListSkeleton();
    }
    // D134: this phone's sends that have not reached Stash yet.
    final TaskSendQueueState sends = ref.watch(taskSendQueueProvider);
    final Widget? blocking = liveBlockingState(
      context,
      state.status,
      onRetry: ctrl.refresh,
      loading: const AdminListSkeleton(),
    );
    return LiveLifecycle(
      onPause: ctrl.pause,
      onResume: ctrl.resume,
      child: Column(
        key: const ValueKey<String>('admin-jobs'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LiveStatusStrip(
            status: state.status,
            pollSeconds: pollSeconds,
            onRefresh: ctrl.refresh,
          ),
          const Divider(height: 1),
          // Landscape phones: the bar scrolls with the jobs so they keep
          // their room.
          if (!_scrollsBar(context, state)) const _RunTaskBar(),
          Expanded(
            // D182 Q2 A: loading, error, empty and the jobs crossfade.
            child: StashStateSwap(
              phase: blocking != null
                  ? blocking.key ?? 'jobs-loading'
                  : state.jobs.isEmpty && !hasPendingSendRows(sends)
                  ? 'jobs-empty'
                  : 'jobs-content',
              child: blocking ?? _JobsBody(state: state, sends: sends),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether "Run a task" is the first row of the job list instead of a
/// fixed bar (short windows with jobs).
bool _scrollsBar(BuildContext context, JobsState state) =>
    MediaQuery.sizeOf(context).height < 480 && state.jobs.isNotEmpty;

class _JobsBody extends ConsumerWidget {
  const _JobsBody({required this.state, required this.sends});
  final JobsState state;

  /// D134: this phone's sends that have not reached Stash, above the jobs.
  final TaskSendQueueState sends;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? selectedId = ref.watch(selectedJobProvider);
    final ServerJob? selected = state.byId(selectedId);
    void select(String? id) =>
        ref.read(selectedJobProvider.notifier).select(id);

    if (state.jobs.isEmpty && !hasPendingSendRows(sends)) {
      return StateBlock(
        key: const ValueKey<String>('admin-jobs-empty'),
        kind: StateBlockKind.empty,
        icon: Icons.schedule,
        title: l.adminJobsEmptyTitle,
        message: l.adminJobsEmptyBody,
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool split = c.maxWidth >= adminSplitWidth;
        if (split) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: adminJobListWidth,
                child: _JobList(
                  jobs: state.jobs,
                  sends: sends,
                  selectedId: selected?.id,
                  onSelect: select,
                  withBar: _scrollsBar(context, state),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: selected == null
                    ? Center(
                        key: const ValueKey<String>('admin-job-hint'),
                        child: Padding(
                          padding: const EdgeInsets.all(StashTokens.space5),
                          child: Text(
                            l.adminJobSelectHint,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : JobDetail(job: selected),
              ),
            ],
          );
        }
        if (selected != null) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, Object? _) {
              if (!didPop) select(null);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AdminBackLink(
                  label: l.adminBackToJobs,
                  onTap: () => select(null),
                ),
                Expanded(child: JobDetail(job: selected)),
              ],
            ),
          );
        }
        return _JobList(
          jobs: state.jobs,
          sends: sends,
          selectedId: null,
          onSelect: select,
          withBar: _scrollsBar(context, state),
        );
      },
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({
    required this.jobs,
    required this.selectedId,
    required this.onSelect,
    required this.sends,
    this.withBar = false,
  });

  final List<ServerJob> jobs;

  /// D134: rows of sends that have not reached Stash, above the jobs.
  final TaskSendQueueState sends;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  /// "Run a task" after the last job (the list's footer).
  final bool withBar;

  @override
  Widget build(BuildContext context) {
    return StashAnimatedRows<Object>(
      key: const PageStorageKey<String>('admin-job-list'),
      padding: const EdgeInsets.only(bottom: StashTokens.space4),
      // D134: this phone's sends that have not reached Stash come first.
      items: <Object>[...pendingSendItems(sends), ...jobs],
      keyOf: (Object o) => o is ServerJob ? o.id : pendingSendKey(o),
      // Each row closes with its divider, so the last one keeps the
      // closing line the list always had.
      rowBuilder: (BuildContext context, Object o) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (o is ServerJob)
            JobRow(
              job: o,
              selected: o.id == selectedId,
              onTap: () => onSelect(o.id),
              showStop: true,
            )
          else
            pendingSendRow(o),
          const Divider(height: 1),
        ],
      ),
      // "Run a task" on short windows (the jobs keep the little room there
      // is).
      footer: withBar ? const _RunTaskBar() : null,
    );
  }
}

/// Minutes left for a running job, from its progress so far; null when it
/// cannot be told yet.
int? jobMinutesLeft(ServerJob job, DateTime now) {
  final double? p = job.progress;
  final DateTime? s = job.startTime;
  if (job.status != ServerJobStatus.running || p == null || s == null) {
    return null;
  }
  if (p < 0.01 || p >= 1) return null;
  final int ran = now.difference(s).inSeconds;
  if (ran <= 0) return null;
  final double left = ran * (1 - p) / p;
  return (left / 60).ceil().clamp(1, 100000);
}

/// "From this phone · 1 folder" for a job this phone started, else null.
String? jobOriginLine(AppLocalizations l, TaskLaunch? launch) {
  if (launch == null) return null;
  final String scope = switch (launch.scope) {
    WholeLibraryScope() => l.tasksWholeLibrary,
    ChosenFoldersScope(:final List<String> folders) => l.tasksFolderCount(
      folders.length,
    ),
  };
  if (launch.check) return '${l.tasksFromPhone} · ${l.tasksCheckMark} · $scope';
  // D113.3: the Auto tag queued behind its scan.
  if (launch.after != null) {
    return '${l.tasksFromPhone} · $scope · ${l.tasksAfterScanMark}';
  }
  return '${l.tasksFromPhone} · $scope';
}

/// One job in a list: description, status, progress bar and times; D151:
/// Cancel on running and waiting jobs when [showStop], which asks first
/// and then stops the job on Stash ([confirmStopJob]).
class JobRow extends ConsumerWidget {
  const JobRow({
    super.key,
    required this.job,
    this.selected = false,
    this.onTap,
    this.dense = false,
    this.showStop = false,
  });

  final ServerJob job;
  final bool selected;
  final VoidCallback? onTap;

  /// Compact form for the help pane.
  final bool dense;

  /// Offer Stop (running and waiting jobs only).
  final bool showStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).toString();
    final String moment = switch (job) {
      ServerJob(endTime: final DateTime e) => l.adminJobEndedAt(
        formatMoment(locale, e),
      ),
      ServerJob(startTime: final DateTime s) => l.adminJobStartedAt(
        formatMoment(locale, s),
      ),
      _ => l.adminJobWaiting,
    };
    // D212: a running job with no percent yet shows the moving bar alone
    // (JobProgressBar carries "Working" as its screen-reader label).
    final String? percent = job.progress == null
        ? null
        : l.adminJobPercent((job.progress! * 100).round());
    final int? left = jobMinutesLeft(job, DateTime.now());
    final String? origin = jobOriginLine(
      l,
      ref.watch(
        taskLaunchesProvider.select(
          (TaskLaunchesState s) => s.launches[job.id],
        ),
      ),
    );
    final bool stoppable =
        showStop &&
        (job.status == ServerJobStatus.running ||
            job.status == ServerJobStatus.ready) &&
        (ref.watch(taskRunnerProvider)?.canStop ?? false);
    final bool stopping = ref.watch(
      pendingStopsProvider.select((Set<String> s) => s.contains(job.id)),
    );
    return Material(
      color: selected ? p.actionSoft : Colors.transparent,
      child: InkWell(
        key: ValueKey<String>(
          dense ? 'admin-running-job-${job.id}' : 'admin-job-${job.id}',
        ),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: dense ? StashTokens.space2 : StashTokens.space3,
            ),
            child: LayoutBuilder(
              builder: (BuildContext _, BoxConstraints c) {
                final bool narrow = c.maxWidth < 360;
                final Widget info = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: StashTokens.space2,
                      runSpacing: StashTokens.space1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          job.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall,
                        ),
                        JobStatusPill(status: job.status),
                      ],
                    ),
                    if (job.status.isActive) ...<Widget>[
                      const SizedBox(height: StashTokens.space2),
                      JobProgressBar(job: job),
                    ],
                    const SizedBox(height: StashTokens.space1),
                    Text(
                      <String>[
                        moment,
                        ?percent,
                        // Narrow rows leave it to the details.
                        if (left != null && !narrow) l.tasksMinutesLeft(left),
                      ].join(' · '),
                      style: t.bodySmall?.copyWith(color: p.textMuted),
                    ),
                    if (origin != null)
                      Text(
                        origin,
                        style: t.bodySmall?.copyWith(color: p.textMuted),
                      ),
                  ],
                );
                if (!stoppable) return info;
                final Widget stop = StashButton(
                  key: ValueKey<String>('admin-job-stop-${job.id}'),
                  label: l.tasksCancelSend,
                  semanticLabel: l.tasksCancelSendLabel(
                    jobTaskName(l, ref, job) ?? job.description,
                  ),
                  variant: StashButtonVariant.outline,
                  size: StashButtonSize.small,
                  loading: stopping,
                  onPressed: stopping
                      ? null
                      : () => confirmStopJob(context, ref, job),
                );
                // Narrow rows (a tablet's job column at large text): Stop
                // under the text so the row stays short.
                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      info,
                      const SizedBox(height: StashTokens.space2),
                      stop,
                    ],
                  );
                }
                return Row(
                  children: <Widget>[
                    Expanded(child: info),
                    const SizedBox(width: StashTokens.space2),
                    stop,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Status chip; the color follows the state and the text names it.
class JobStatusPill extends StatelessWidget {
  const JobStatusPill({super.key, required this.status});
  final ServerJobStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color ink = switch (status) {
      ServerJobStatus.running || ServerJobStatus.stopping => p.action,
      ServerJobStatus.ready => p.queued,
      ServerJobStatus.finished => p.success,
      ServerJobStatus.failed => p.dangerInk,
      ServerJobStatus.cancelled || ServerJobStatus.unknown => p.textMuted,
    };
    // APPU-4: the border keeps the state color; the word takes the primary
    // text tone only where that color is under 4.5:1 on the card.
    final Color words = contrast(ink, p.card) >= 4.5 ? ink : p.textPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(StashTokens.radiusSm),
        border: Border.all(color: ink),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space2,
          vertical: 2,
        ),
        child: Text(
          jobStatusLabel(l, status),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: words),
        ),
      ),
    );
  }
}

/// Determinate when the server reports progress, moving otherwise.
class JobProgressBar extends StatelessWidget {
  const JobProgressBar({super.key, required this.job});
  final ServerJob job;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final bool waiting = job.status == ServerJobStatus.ready;
    return ClipRRect(
      borderRadius: BorderRadius.circular(StashTokens.radiusSm),
      child: LinearProgressIndicator(
        minHeight: StashTokens.space1,
        value: waiting
            ? 0
            : (job.progress ??
                  (MediaQuery.disableAnimationsOf(context) ? 0 : null)),
        // D212: "Working" is announced for a running job with no percent yet.
        semanticsLabel:
            job.progress == null && job.status == ServerJobStatus.running
            ? l.adminJobWorking
            : null,
        backgroundColor: p.fill,
        color: waiting ? p.queued : p.action,
      ),
    );
  }
}

/// All of a job: status, progress, times, current steps, error, log lines
/// from its run, and the view-only note.
class JobDetail extends ConsumerWidget {
  const JobDetail({super.key, required this.job});
  final ServerJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).toString();
    final List<LogRecord> logs = ref.watch(
      logsControllerProvider.select((LogsState s) => s.records),
    );
    final DateTime from = job.startTime ?? job.addTime;
    final DateTime until = job.endTime ?? DateTime.now();
    final List<LogRecord> related = <LogRecord>[
      for (final LogRecord r in logs.reversed)
        if (!r.line.time.isBefore(from) && !r.line.time.isAfter(until)) r,
    ].take(20).toList().reversed.toList();

    final Duration? ran = job.startTime == null
        ? null
        : (job.endTime ?? DateTime.now()).difference(job.startTime!);
    final TaskLaunch? launch = ref.watch(
      taskLaunchesProvider.select((TaskLaunchesState s) => s.launches[job.id]),
    );
    final int? left = jobMinutesLeft(job, DateTime.now());
    final bool stoppable =
        (job.status == ServerJobStatus.running ||
            job.status == ServerJobStatus.ready) &&
        (ref.watch(taskRunnerProvider)?.canStop ?? false);
    final bool stopping = ref.watch(
      pendingStopsProvider.select((Set<String> s) => s.contains(job.id)),
    );

    return ListView(
      key: ValueKey<String>('admin-job-detail-${job.id}'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space3,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: Semantics(
            header: true,
            child: SelectableText(job.description, style: t.titleMedium),
          ),
        ),
        if (job.status.isActive)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: JobProgressBar(job: job),
          ),
        if (stoppable)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space2,
              StashTokens.space4,
              StashTokens.space2,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StashButton(
                key: ValueKey<String>('admin-job-detail-stop-${job.id}'),
                // r1 N4: D151's Cancel, as on the job's row.
                label: l.tasksCancelSend,
                semanticLabel: l.tasksCancelSendLabel(
                  jobTaskName(l, ref, job) ?? job.description,
                ),
                icon: Icons.stop_rounded,
                variant: StashButtonVariant.danger,
                loading: stopping,
                onPressed: stopping
                    ? null
                    : () => confirmStopJob(context, ref, job),
              ),
            ),
          ),
        AdminFact(
          label: l.adminJobStatus,
          value: jobStatusLabel(l, job.status),
        ),
        if (launch != null)
          AdminFact(label: l.tasksStartedFrom, value: l.tasksThisPhone),
        if (left != null)
          AdminFact(label: l.tasksTimeLeft, value: l.tasksAboutMinutes(left)),
        if (job.progress != null)
          AdminFact(
            label: l.adminJobProgress,
            value: l.adminJobPercent((job.progress! * 100).round()),
          ),
        AdminFact(
          label: l.adminJobAdded,
          value: formatDateTime(locale, job.addTime),
        ),
        if (job.startTime != null)
          AdminFact(
            label: l.adminJobStarted,
            value: formatDateTime(locale, job.startTime!),
          ),
        if (job.endTime != null)
          AdminFact(
            label: l.adminJobEnded,
            value: formatDateTime(locale, job.endTime!),
          ),
        if (ran != null)
          AdminFact(
            label: l.adminJobDuration,
            value: formatSpan(l, ran.inSeconds),
          ),
        if (job.subTasks.isNotEmpty) ...<Widget>[
          _Heading(l.adminJobSubTasks),
          for (final String s in job.subTasks)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: StashTokens.space1,
              ),
              child: Text(s, style: t.bodyMedium),
            ),
        ],
        if (job.error != null && job.error!.isNotEmpty) ...<Widget>[
          _Heading(l.adminJobError),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
            child: SelectableText(
              job.error!,
              style: t.bodyMedium?.copyWith(color: p.dangerInk),
            ),
          ),
        ],
        _Heading(l.adminJobRelatedLogs),
        if (related.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
            child: Text(
              l.adminJobNoRelatedLogs,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
          )
        else
          for (final LogRecord r in related)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: 2,
              ),
              child: Text(
                '${formatClockTime(locale, r.line.time)}  ${r.line.message}',
                style: t.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
      ],
    );
  }
}

/// "Run a task" above the jobs (D94.2); off without a server.
class _RunTaskBar extends ConsumerWidget {
  const _RunTaskBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TaskRunner? runner = ref.watch(taskRunnerProvider);
    final bool any = ServerTaskKind.values.any(
      (ServerTaskKind k) => runner?.offers(k) ?? false,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(StashTokens.space4),
          child: StashButton(
            key: const ValueKey<String>('admin-run-task'),
            label: l.tasksRunTask,
            icon: Icons.play_arrow,
            variant: StashButtonVariant.filled,
            expand: true,
            onPressed: any ? () => openRunTaskWindow(context) : null,
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      StashTokens.space4,
      StashTokens.space4,
      StashTokens.space4,
      StashTokens.space2,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: StashPalette.of(context).textMuted),
      ),
    ),
  );
}

/// Expanded settings help pane: running jobs and a link to the full view
/// (tablet mockup §12).
class RunningJobsPanel extends ConsumerWidget {
  const RunningJobsPanel({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final JobsState s = ref.watch(jobsControllerProvider);
    final List<ServerJob> active = s.jobs
        .where((ServerJob j) => j.status.isActive)
        .toList();
    return Column(
      key: const ValueKey<String>('admin-running-jobs'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            l.setSectionJobsLabel,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: StashTokens.space2),
        if (active.isEmpty)
          Text(
            l.adminJobsEmptyTitle,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: StashPalette.of(context).textMuted),
          )
        else
          for (final ServerJob j in active.take(4))
            JobRow(job: j, dense: true, onTap: onOpen),
        const SizedBox(height: StashTokens.space2),
        StashButton(
          key: const ValueKey<String>('admin-open-jobs'),
          label: l.setSectionJobsLabel,
          icon: Icons.schedule,
          variant: StashButtonVariant.outline,
          onPressed: onOpen,
          expand: true,
        ),
      ],
    );
  }
}
