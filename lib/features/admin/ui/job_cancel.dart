import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart' show CancelledFailure, Failure;
import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../state/task_providers.dart';
import '../state/task_runner.dart';
import '../state/task_send_queue.dart';
import 'task_dialogs.dart' show taskFailureText;
import 'task_parts.dart' show TaskDangerButton;
import 'task_words.dart';

// ---------------------------------------------------------------------------
// D151: Cancel on every Jobs row, always after a small confirm.
// ---------------------------------------------------------------------------

/// "Scan + Auto tag" for a pair, else "Auto tag".
String sendTaskName(AppLocalizations l, {required bool pair}) {
  final String tag = TaskWords.name(l, ServerTaskKind.autoTag);
  return pair
      ? l.tasksPairName(TaskWords.name(l, ServerTaskKind.scan), tag)
      : tag;
}

/// The small confirm before a Cancel (D151, D122 calm: one line, no
/// warning): [title] ("Cancel this Scan?" / "Stop this Auto tag on the
/// server?"), an optional [detail] line, Keep and [go]. A screen reader
/// says [goLabel] for [go] ("Cancel Scan + Auto tag", "Stop Scan"). True
/// = the user chose [go]; Keep, Back and a tap outside are false.
Future<bool> showJobCancelConfirm(
  BuildContext context, {
  required String title,
  required String go,
  required String goLabel,
  String? detail,
}) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final bool? yes = await showStashWindow<bool>(
    context,
    kind: StashWindowKind.dialog,
    useRootNavigator: true,
    label: title,
    builder: (BuildContext c) => StashWindowFrame(
      key: const ValueKey<String>('jobs-cancel-confirm'),
      title: title,
      body: detail == null
          ? const SizedBox(height: StashTokens.space2)
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                StashTokens.space5,
                StashTokens.space1,
                StashTokens.space5,
                StashTokens.space3,
              ),
              child: Text(
                detail,
                key: const ValueKey<String>('jobs-cancel-detail'),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(c).textTheme.bodyLarge,
              ),
            ),
      // The buttons stack when they do not fit side by side (390 wide at
      // 200 % text), as the task confirm's.
      footer: OverflowBar(
        alignment: MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: StashTokens.space2,
        overflowSpacing: StashTokens.space2,
        children: <Widget>[
          StashButton(
            key: const ValueKey<String>('jobs-cancel-keep'),
            label: l.tasksKeep,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(c).pop(false),
          ),
          TaskDangerButton(
            key: const ValueKey<String>('jobs-cancel-go'),
            label: go,
            semanticLabel: goLabel,
            onPressed: () => Navigator.of(c).pop(true),
          ),
        ],
      ),
    ),
  );
  return yes ?? false;
}

/// D151: the Cancel of a row this phone has not sent yet (or is sending):
/// asks "Cancel this Scan + Auto tag?", then [TaskSendQueue.cancelOrStop].
/// The queue is read before the confirm opens: the row may be gone (sent,
/// or not sent) when the user answers.
Future<void> confirmCancelSend(
  BuildContext context,
  WidgetRef ref,
  PendingSend send,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final TaskSendQueue queue = ref.read(taskSendQueueProvider.notifier);
  final String task = sendTaskName(l, pair: send.pair);
  final bool yes = await showJobCancelConfirm(
    context,
    title: l.tasksCancelConfirmTitle(task),
    go: l.tasksCancelSend,
    goLabel: l.tasksCancelSendLabel(task),
  );
  if (!yes) return;
  await queue.cancelOrStop(send.id);
}

/// D151: the Cancel of a job on Stash (waiting or running): asks "Stop
/// this Scan on the server?" (named by what this phone started, else by
/// the job's own description), then [PendingStops.stop]. The job is checked
/// again there: one that ended while the confirm was open is left alone.
/// A failed request shows the "Couldn’t stop the task" toast with the
/// reason, as Stop always did (D151 changed the confirm, not this).
Future<void> confirmStopJob(
  BuildContext context,
  WidgetRef ref,
  ServerJob job,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final PendingStops stops = ref.read(pendingStopsProvider.notifier);
  final String? task = jobTaskName(l, ref, job);
  final bool yes = await showJobCancelConfirm(
    context,
    title: task == null ? l.tasksStopConfirmAny : l.tasksStopConfirmTitle(task),
    detail: task == null ? job.description : null,
    go: l.tasksStop,
    goLabel: l.tasksStopLabel(task ?? job.description),
  );
  if (!yes) return;
  final JobStop r = await stops.stop(job.id, addTime: job.addTime);
  // Every failed stop toasts (with its reason when there is one); one
  // cut short by a server switch is about a server already left: no toast.
  if (r.result != JobStopResult.failed || r.failure is CancelledFailure) {
    return;
  }
  if (!context.mounted) return;
  showStashToast(context, message: stopFailedText(l, r.failure));
}

/// The toast of a Stop that failed: "Couldn’t stop the task · " and the
/// reason, or without the reason when no request could be made.
String stopFailedText(AppLocalizations l, Failure? failure) => failure == null
    ? l.tasksStopFailed
    : '${l.tasksStopFailed} · ${taskFailureText(l, failure)}';

/// What this phone started as [job] ("Scan + Auto tag" for a scan with
/// the Auto tag queued behind it), or null for a job started elsewhere.
String? jobTaskName(AppLocalizations l, WidgetRef ref, ServerJob job) {
  final TaskLaunchesController launches = ref.read(
    taskLaunchesProvider.notifier,
  );
  final TaskLaunch? launch = launches.launchOf(job.id);
  // A row from before a Stash restart may share the id of this phone's
  // new launch: named only when it is that launch's job.
  if (launch == null || !launch.isJob(job)) return null;
  if (launch.kind == ServerTaskKind.scan &&
      launches.followersOf(job.id).isNotEmpty) {
    return sendTaskName(l, pair: true);
  }
  return TaskWords.name(l, launch.kind);
}
