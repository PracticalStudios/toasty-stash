import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/result.dart' show Failure;
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/state/library_counts.dart';
import '../../settings/catalog/setting_definitions.dart' show SettingsSectionId;
import '../../settings/settings_routes.dart';
import '../state/admin_providers.dart';
import '../state/task_providers.dart';
import '../state/task_runner.dart' show TaskStartOutcome;
import '../state/task_send_queue.dart';
import 'job_cancel.dart' show stopFailedText;
import 'task_dialogs.dart' show taskNotSentText;
import 'task_words.dart';

/// Announces the end of tasks this phone started with a top toast (D94.7,
/// D56.2: no notifications). The watcher only asks the server while the
/// app is in front, so a task that ended in the background is announced
/// when the user is back. "Details" opens the job in Jobs and logs.
///
/// D134: also what happened to the Auto tag sends that waited in the app
/// ([taskSendQueueProvider]): sent, not sent ("Details" opens Jobs, where
/// the row says why), and on the next start after the app closed while one
/// was pending.
class TaskOutcomeToasts extends ConsumerWidget {
  const TaskOutcomeToasts({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<TaskLaunchesState>(taskLaunchesProvider, (
      TaskLaunchesState? before,
      TaskLaunchesState now,
    ) {
      if (now.outcomes.isEmpty) return;
      final TaskOutcome o = now.outcomes.first;
      ref.read(taskLaunchesProvider.notifier).announced(o);
      // A finished task (a scan, a clean) can change the library's numbers.
      if (o.status == ServerJobStatus.finished) {
        ref.read(libraryCountsProvider.notifier).refresh();
      }
      final AppLocalizations l = AppLocalizations.of(context);
      final String task = TaskWords.name(l, o.launch.kind);
      showStashToast(
        context,
        message: switch (o.status) {
          ServerJobStatus.finished => l.tasksEndedFinished(task),
          ServerJobStatus.cancelled => l.tasksEndedStopped(task),
          _ => l.tasksEndedFailed(task),
        },
        actionLabel: l.tasksDetails,
        onAction: () {
          ref.read(activityModeProvider.notifier).set(ActivityMode.jobs);
          ref.read(selectedJobProvider.notifier).select(o.launch.jobId);
          // Pushed on the tab shown now (cross-tab jump): Back returns.
          SettingsRoutes.openWith(GoRouter.of(context), SettingsSectionId.jobs);
        },
      );
    });
    ref.listen<TaskSendQueueState>(taskSendQueueProvider, (
      TaskSendQueueState? before,
      TaskSendQueueState now,
    ) {
      if (now.notices.isEmpty) return;
      final SendNotice n = now.notices.first;
      ref.read(taskSendQueueProvider.notifier).announced(n);
      final AppLocalizations l = AppLocalizations.of(context);
      final String scan = TaskWords.name(l, ServerTaskKind.scan);
      final String tag = TaskWords.name(l, ServerTaskKind.autoTag);
      void openJobs() {
        ref.read(activityModeProvider.notifier).set(ActivityMode.jobs);
        GoRouter.of(context).go(SettingsRoutes.section(SettingsSectionId.jobs));
      }

      final bool details = n is NotSentNotice || n is TagNotSentNotice;
      showStashToast(
        context,
        message: switch (n) {
          SentNotice(pair: true) => l.tasksSentPair(scan, tag),
          SentNotice() => l.tasksSentOne(tag),
          TagNotSentNotice(:final TaskStartOutcome why) =>
            l.tasksQueuedTagFailed(scan, tag, taskNotSentText(l, why)),
          NotSentNotice(pair: true) => l.tasksNotSentPair(scan, tag),
          NotSentNotice() => l.tasksNotSentOne(tag),
          AppClosedNotice(pair: true) => l.tasksAppClosedPair(scan, tag),
          AppClosedNotice() => l.tasksAppClosedOne(tag),
          StopFailedNotice(:final Failure? failure) => stopFailedText(
            l,
            failure,
          ),
        },
        actionLabel: details ? l.tasksDetails : null,
        onAction: details ? openJobs : null,
      );
    });
    return child;
  }
}
