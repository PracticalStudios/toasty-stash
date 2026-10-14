import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../state/task_send_queue.dart';
import 'job_cancel.dart';
import 'task_dialogs.dart' show taskNotSentText;

/// D134: the Jobs list items of this phone's Auto tag sends that have not
/// reached Stash yet ("Sending…", "Waiting for the current task to
/// finish"), then the ones that were not sent. Empty when there are none.
/// Each is a [PendingSend] or a [NotSent]; the list animates them like its
/// jobs (D180), told apart by [pendingSendKey].
List<Object> pendingSendItems(TaskSendQueueState s) => <Object>[
  ...s.pending,
  ...s.notSent,
];

/// Whether the Jobs list has rows of this phone's sends.
bool hasPendingSendRows(TaskSendQueueState s) =>
    s.pending.isNotEmpty || s.notSent.isNotEmpty;

/// The list key of an item of [pendingSendItems] (never equal to a job's
/// id, which is a String).
Object pendingSendKey(Object item) => switch (item) {
  PendingSend(:final int id) => ('send', id),
  NotSent(:final int id) => ('not-sent', id),
  _ => throw ArgumentError.value(item, 'item'),
};

/// The row of an item of [pendingSendItems].
Widget pendingSendRow(Object item) => switch (item) {
  PendingSend() => PendingSendRow(send: item),
  NotSent() => NotSentRow(entry: item),
  _ => throw ArgumentError.value(item, 'item'),
};

String _title(AppLocalizations l, {required bool pair}) =>
    sendTaskName(l, pair: pair);

/// "From this phone · 1 folder", as the Jobs rows of sent tasks.
String _origin(AppLocalizations l, TaskScope scope) {
  final String where = switch (scope) {
    WholeLibraryScope() => l.tasksWholeLibrary,
    ChosenFoldersScope(:final List<String> folders) => l.tasksFolderCount(
      folders.length,
    ),
  };
  return '${l.tasksFromPhone} · $where';
}

/// One send being checked or waiting for Stash's queue to empty. D151:
/// a small Cancel at every stage, after a confirm ([confirmCancelSend]):
/// nothing is sent when nothing went out yet (D139.2); a send that went
/// out meanwhile is stopped on Stash.
class PendingSendRow extends ConsumerWidget {
  const PendingSendRow({super.key, required this.send});
  final PendingSend send;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final bool waiting = send.stage == PendingStage.waiting;
    final String status = waiting
        ? l.tasksWaitingCurrent
        : send.stage == PendingStage.checking &&
              send.scope is ChosenFoldersScope
        ? l.tasksSendingChecking
        : l.tasksSending;
    final String title = _title(l, pair: send.pair);
    return _RowFrame(
      key: ValueKey<String>('admin-pending-send-${send.id}'),
      children: <Widget>[
        Text(title, style: t.titleSmall),
        const SizedBox(height: StashTokens.space2),
        ClipRRect(
          borderRadius: BorderRadius.circular(StashTokens.radiusSm),
          child: LinearProgressIndicator(
            minHeight: StashTokens.space1,
            // Waiting: a still bar in the queued color (as a waiting job);
            // checking: moving, still under reduced motion.
            value: waiting || MediaQuery.disableAnimationsOf(context)
                ? 0
                : null,
            backgroundColor: p.fill,
            color: waiting ? p.queued : p.action,
          ),
        ),
        const SizedBox(height: StashTokens.space1),
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            key: ValueKey<String>('admin-pending-status-${send.id}'),
            style: t.bodySmall?.copyWith(color: p.textMuted),
          ),
        ),
        Text(
          _origin(l, send.scope),
          style: t.bodySmall?.copyWith(color: p.textMuted),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StashButton(
            key: ValueKey<String>('admin-pending-cancel-${send.id}'),
            label: l.tasksCancelSend,
            semanticLabel: l.tasksCancelSendLabel(title),
            variant: StashButtonVariant.text,
            size: StashButtonSize.small,
            onPressed: () => confirmCancelSend(context, ref, send),
          ),
        ),
      ],
    );
  }
}

/// A confirmed send that did not reach Stash: why, and Dismiss. D151: one
/// the user cancelled reads "Not sent — cancelled" and nothing more.
class NotSentRow extends ConsumerWidget {
  const NotSentRow({super.key, required this.entry});
  final NotSent entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final TextStyle? muted = t.bodySmall?.copyWith(color: p.textMuted);
    return _RowFrame(
      key: ValueKey<String>('admin-not-sent-${entry.id}'),
      children: <Widget>[
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(_title(l, pair: entry.pair), style: t.titleSmall),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(StashTokens.radiusSm),
                border: Border.all(color: p.textMuted),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StashTokens.space2,
                  vertical: 2,
                ),
                child: Text(
                  entry.cancelled
                      ? l.tasksNotSentCancelledMark
                      : l.tasksNotSentMark,
                  key: ValueKey<String>('admin-not-sent-mark-${entry.id}'),
                  style: t.labelSmall?.copyWith(color: p.textMuted),
                ),
              ),
            ),
          ],
        ),
        if (!entry.cancelled) ...<Widget>[
          const SizedBox(height: StashTokens.space1),
          Text(
            <String>[
              taskNotSentText(l, entry.why),
              if (entry.nothingSent) l.tasksNothingChanged,
            ].join(' '),
            key: ValueKey<String>('admin-not-sent-why-${entry.id}'),
            style: t.bodySmall?.copyWith(color: p.textPrimary),
          ),
        ],
        Text(_origin(l, entry.scope), style: muted),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StashButton(
            key: ValueKey<String>('admin-not-sent-dismiss-${entry.id}'),
            label: l.tasksDismiss,
            variant: StashButtonVariant.text,
            size: StashButtonSize.small,
            onPressed: () =>
                ref.read(taskSendQueueProvider.notifier).dismiss(entry.id),
          ),
        ),
      ],
    );
  }
}

class _RowFrame extends StatelessWidget {
  const _RowFrame({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: StashTokens.minTouchTarget),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}
