import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../state/task_runner.dart';
import 'task_parts.dart';
import 'task_words.dart';

/// The web UI's "Are you sure?" for Auto tag and Clean (D94.5, D105.6),
/// word for word, with the scope named, plus the owner's clarification
/// that Clean never touches the files (D105.5). True = Confirm / Clean.
Future<bool> showTaskConfirm(
  BuildContext context,
  TaskConfirmRequest request,
) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final bool clean = request.kind == ServerTaskKind.clean;
  final bool generate = request.kind == ServerTaskKind.generate;
  final bool? yes = await showStashWindow<bool>(
    context,
    kind: StashWindowKind.dialog,
    useRootNavigator: true,
    label: TaskWords.name(l, request.kind),
    builder: (BuildContext c) => StashWindowFrame(
      title: TaskWords.name(l, request.kind),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          StashTokens.space5,
          StashTokens.space1,
          StashTokens.space5,
          StashTokens.space3,
        ),
        child: clean
            ? _CleanBody(request: request)
            : generate
            ? _GenerateWiderBody(request: request)
            : _AutoTagBody(request: request),
      ),
      // r5 P2-B: the buttons stack (right-aligned) when they do not fit
      // side by side (a phone at 390 wide, or 200% text).
      footer: OverflowBar(
        alignment: MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: StashTokens.space2,
        overflowSpacing: StashTokens.space2,
        children: <Widget>[
          StashButton(
            key: const ValueKey<String>('tasks-confirm-cancel'),
            label: l.commonCancel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(c).pop(false),
          ),
          TaskDangerButton(
            key: const ValueKey<String>('tasks-confirm-go'),
            label: clean
                ? l.tasksCleanName
                : generate
                ? l.tasksGenerateAnyway
                : l.tasksConfirm,
            onPressed: () => Navigator.of(c).pop(true),
          ),
        ],
      ),
    ),
  );
  return yes ?? false;
}

/// D105 r4 P3-1: Generate's warning when Stash's path filter also reaches
/// look-alike folders (or that could not be read).
class _GenerateWiderBody extends StatelessWidget {
  const _GenerateWiderBody({required this.request});
  final TaskConfirmRequest request;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextStyle? body = Theme.of(context).textTheme.bodyLarge;
    return Column(
      key: const ValueKey<String>('tasks-confirm-generate-wider'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TaskScopeBox(
          scope: request.scope,
          libraryFolders: request.libraryFolders,
        ),
        const SizedBox(height: StashTokens.space3),
        Text(
          request.reachUnknown
              ? l.tasksGenerateReachUnknown
              : l.tasksGenerateWider(request.widerFolders.join(', ')),
          style: body,
        ),
      ],
    );
  }
}

/// D122: how the Clean check works, behind the page's small link (the
/// notes that used to stand on the page).
Future<void> showCleanHow(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context);
  await showStashWindow<void>(
    context,
    kind: StashWindowKind.dialog,
    useRootNavigator: true,
    label: l.tasksCleanHow,
    builder: (BuildContext c) {
      final TextStyle? body = Theme.of(c).textTheme.bodyLarge;
      return StashWindowFrame(
        title: l.tasksCleanHow,
        body: SingleChildScrollView(
          key: const ValueKey<String>('tasks-clean-how-body'),
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space5,
            StashTokens.space1,
            StashTokens.space5,
            StashTokens.space3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final String line in <String>[
                l.tasksCleanFilesSafe,
                l.tasksCleanCheckFirst,
                l.tasksCleanDriveWarning,
                l.tasksCleanOptionsNote,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: StashTokens.space2),
                  child: Text(line, style: body),
                ),
            ],
          ),
        ),
        footer: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: StashButton(
            key: const ValueKey<String>('tasks-clean-how-close'),
            label: MaterialLocalizations.of(c).closeButtonLabel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(c).pop(),
          ),
        ),
      );
    },
  );
}

class _AutoTagBody extends StatelessWidget {
  const _AutoTagBody({required this.request});
  final TaskConfirmRequest request;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextStyle? body = Theme.of(context).textTheme.bodyLarge;
    return Column(
      key: const ValueKey<String>('tasks-confirm-autotag'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TaskScopeBox(
          scope: request.scope,
          libraryFolders: request.libraryFolders,
        ),
        const SizedBox(height: StashTokens.space3),
        if (request.afterScan) ...<Widget>[
          Text(
            l.tasksAutoTagAfterScanConfirm,
            key: const ValueKey<String>('tasks-confirm-after-scan'),
            style: body,
          ),
          const SizedBox(height: StashTokens.space2),
        ],
        Text(l.tasksAutoTagAbout, style: body),
        const SizedBox(height: StashTokens.space2),
        Text(l.tasksAutoTagConfirmMatch, style: body),
        const SizedBox(height: StashTokens.space2),
        _Caution(l.tasksAutoTagConfirmWarn),
      ],
    );
  }
}

class _CleanBody extends StatelessWidget {
  const _CleanBody({required this.request});
  final TaskConfirmRequest request;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextStyle? body = Theme.of(context).textTheme.bodyLarge;
    return Column(
      key: const ValueKey<String>('tasks-confirm-clean'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TaskScopeBox(
          scope: request.scope,
          libraryFolders: request.libraryFolders,
          extra: l.tasksCheckFoundCount(request.entries ?? 0),
        ),
        const SizedBox(height: StashTokens.space3),
        // The web UI's text, word for word (split only for length).
        Text(
          '${l.tasksCleanConfirmAsk} ${l.tasksCleanConfirmBody1} '
          '${l.tasksCleanConfirmBody2}',
          style: body,
        ),
        const SizedBox(height: StashTokens.space3),
        // D105.5 owner note: never let Clean read as deleting files.
        Text(
          l.tasksCleanFilesSafe,
          key: const ValueKey<String>('tasks-confirm-files-safe'),
          style: body?.copyWith(
            color: p.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Caution extends StatelessWidget {
  const _Caution(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Icon(
        Icons.warning_amber_rounded,
        size: 20,
        color: StashPalette.of(context).star,
      ),
      const SizedBox(width: StashTokens.space2),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
    ],
  );
}

/// Why a task was refused, as the one plain sentence the page's toast and
/// the Jobs "Not sent" row show (D122).
String taskRefusalText(AppLocalizations l, TaskRefused r) => switch (r.reason) {
  TaskRefusal.noFolderSupport => l.tasksWholeLibraryOnly,
  TaskRefusal.outsideLibrary => l.tasksOutsideLibrary,
  // D105 r4 B1; r5 P3-4: the text names the folders.
  TaskRefusal.widerThanChosen => l.tasksWiderThanChosen(r.folders.join(', ')),
  TaskRefusal.reachUnknown => l.tasksReachUnknown,
  TaskRefusal.queueBusy => l.tasksQueueBusy,
  TaskRefusal.queueUnknown => l.tasksQueueUnknown,
  _ => l.tasksStartFailedGeneric,
};

/// D134: why a confirmed send did not reach the server; null = the server
/// connection changed first.
String taskNotSentText(AppLocalizations l, TaskStartOutcome? why) =>
    switch (why) {
      TaskRefused() => taskRefusalText(l, why),
      TaskFailed(:final Failure failure) => taskFailureText(l, failure),
      _ => l.tasksStartFailedGeneric,
    };

/// A failed start or stop, as short text: the server's own words when it
/// answered, else that it could not be reached.
String taskFailureText(AppLocalizations l, Failure f) => switch (f) {
  StashBlockedFailure(block: StashBlock.publicAccess) =>
    l.stashPublicBlockedBody,
  StashBlockedFailure() => l.stashUntrustedProxyBody,
  GraphQLValidationFailure(:final String message) ||
  PartialDataFailure(:final String message) ||
  ForbiddenFailure(:final String message) => l.tasksServerSaid(message),
  _ => l.tasksStartFailedGeneric,
};
