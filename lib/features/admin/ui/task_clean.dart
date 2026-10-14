import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/models/admin/server_tasks.dart' show serverIsWindows;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/clean_findings.dart';
import '../state/task_runner.dart';
import 'task_dialogs.dart' show taskFailureText;
import 'task_parts.dart';
import 'task_window.dart';

/// Paths shown on the card before "Show all".
const int _shown = 5;

/// The Clean check on the Clean page (D105 screen 6): progress while
/// Stash's dry run runs, then what it would remove, read from the server
/// log, or why it could not be checked.
class CleanCheckCard extends StatelessWidget {
  const CleanCheckCard({
    super.key,
    required this.state,
    required this.libraryFolders,
    this.lateMissing = const <String, int>{},
    this.stale = false,
  });

  final CleanCheckState state;
  final List<String> libraryFolders;

  /// Library folders found missing when the real Clean re-checked them
  /// (key '' = could not be confirmed).
  final Map<String, int> lateMissing;

  /// The check is out of date (too old, a task ran since, or the
  /// connection was renewed): no Clean until it runs again.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    Widget box(List<Widget> children) => TaskCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            14,
            StashTokens.space4,
            StashTokens.space3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
    Widget headline(String s) =>
        Text(s, style: t.titleMedium?.copyWith(color: p.textPrimary));
    Widget detail(String s) => Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(s, style: t.bodyMedium?.copyWith(color: p.textMuted)),
    );

    switch (state) {
      case CheckStarting():
      case CheckRunning():
        final CheckRunning? r = state is CheckRunning
            ? state as CheckRunning
            : null;
        final double? progress = r?.progress;
        return Column(
          key: const ValueKey<String>('tasks-check-running'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TaskSectionLabel(l.tasksCheckHeading),
            box(<Widget>[
              // D212: the progress bar alone (no headline, no percent); the
              // words stay as its screen-reader label.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    value:
                        progress ??
                        (MediaQuery.disableAnimationsOf(context) ? 0 : null),
                    semanticsLabel: progress == null
                        ? l.tasksCheckingButton
                        : l.tasksCheckingPercent((progress * 100).round()),
                    backgroundColor: p.fill,
                    color: p.action,
                  ),
                ),
              ),
              detail(l.tasksCheckDryRunNote),
            ]),
          ],
        );
      case CheckDone(:final CleanCheck check):
        final int n = check.total;
        final List<String> paths = check.entries;
        final Map<String, int> missing = <String, int>{
          ...check.missing,
          ...lateMissing,
        };
        return Column(
          key: const ValueKey<String>('tasks-check-done'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TaskSectionLabel(l.tasksCheckResultHeading),
            box(<Widget>[
              // D105 r4 P3-2: "nothing found" is not said where Stash's
              // Clean cannot see inside a chosen folder.
              if (n == 0 && check.narrow.isEmpty) ...<Widget>[
                headline(l.tasksCheckNothing),
                detail(l.tasksCheckNothingDetail),
              ] else if (n > 0) ...<Widget>[
                headline(l.tasksCheckFound(n)),
                detail(l.tasksCheckFoundDetail),
                const SizedBox(height: StashTokens.space2),
                for (final String path in paths.take(_shown))
                  _PathLine(path: path, library: _isLibrary(path)),
                if (check.emptyGalleries > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      l.tasksCheckEmptyGalleries(check.emptyGalleries),
                      style: t.bodySmall,
                    ),
                  ),
                if (paths.length > _shown)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StashButton(
                      key: const ValueKey<String>('tasks-check-show-all'),
                      label: l.tasksCheckShowAll(paths.length),
                      variant: StashButtonVariant.text,
                      size: StashButtonSize.small,
                      onPressed: () => TaskFlow.push<void>(
                        context,
                        CleanPathsPage(
                          paths: paths,
                          libraryFolders: libraryFolders,
                        ),
                      ),
                    ),
                  ),
              ],
              if (check.dryRunOnly)
                Padding(
                  padding: const EdgeInsets.only(top: StashTokens.space2),
                  child: Text(
                    l.tasksCheckDryRunOnly,
                    style: t.bodyMedium?.copyWith(color: p.textPrimary),
                  ),
                ),
              // D122: the probe's budget is a limit of the check, not a
              // fault; it is kept in code (CleanCheck.presenceTruncated) and
              // help, not shown on the card.
            ]),
            if (check.narrow.isNotEmpty)
              TaskDangerBox(
                key: const ValueKey<String>('tasks-check-narrow'),
                text: l.tasksCheckNarrow(check.narrow.join(', ')),
              ),
            // r5 P1-B: Stash's Clean filter reaches look-alike folders.
            if (check.wider.isNotEmpty)
              TaskDangerBox(
                key: const ValueKey<String>('tasks-check-wider'),
                text: l.tasksWiderThanChosen(check.wider.join(', ')),
              ),
            if (check.outsideScope.isNotEmpty)
              TaskDangerBox(
                key: const ValueKey<String>('tasks-check-outside'),
                text: l.tasksCheckOutsideScope(check.outsideScope.join(', ')),
              ),
            if (stale)
              TaskDangerBox(
                key: const ValueKey<String>('tasks-check-stale'),
                text: l.tasksCheckStale,
              ),
            for (final MapEntry<String, int> m in missing.entries)
              TaskDangerBox(
                key: ValueKey<String>('tasks-check-missing:${m.key}'),
                text: m.key.isEmpty
                    ? l.tasksCheckFoldersUnknown
                    : m.value == TaskRefused.notSeenNow
                    ? l.tasksCheckGoneNow(m.key)
                    : m.value == TaskRefused.notSeenAtCheck
                    ? l.tasksCheckNotSeen(m.key)
                    : l.tasksCheckMissing(m.key, m.value),
              ),
          ],
        );
      case CheckUnavailable(:final CheckProblem problem):
        return Column(
          key: const ValueKey<String>('tasks-check-unavailable'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TaskSectionLabel(l.tasksCheckHeading),
            box(<Widget>[
              headline(l.tasksCheckUnavailable),
              detail(switch (problem) {
                CheckProblem.logLevel => l.tasksCheckLogLevel,
                CheckProblem.noLiveLog => l.tasksCheckNoLiveLog,
                CheckProblem.liveLogDropped => l.tasksCheckLiveLogDropped,
                CheckProblem.jobLost => l.tasksCheckJobLost,
                CheckProblem.foldersUnknown => l.tasksCheckFoldersUnknown,
                CheckProblem.logIncomplete => l.tasksCheckLogIncomplete,
                CheckProblem.serverTooOld => l.tasksCheckServerTooOld,
              }),
            ]),
          ],
        );
      case CheckFailed(:final failure, :final message):
        return Column(
          key: const ValueKey<String>('tasks-check-failed'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TaskSectionLabel(l.tasksCheckHeading),
            box(<Widget>[
              headline(l.tasksCheckFailedHeadline),
              if (message != null && message.isNotEmpty)
                detail(message)
              else if (failure != null)
                detail(taskFailureText(l, failure)),
            ]),
          ],
        );
      case CheckStopped():
        return Column(
          key: const ValueKey<String>('tasks-check-stopped'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TaskSectionLabel(l.tasksCheckHeading),
            box(<Widget>[headline(l.tasksCheckStopped)]),
          ],
        );
    }
  }

  bool _isLibrary(String path) => libraryFolders.any(
    (String f) =>
        sameServerPath(f, path, windows: serverIsWindows(libraryFolders)),
  );
}

class _PathLine extends StatelessWidget {
  const _PathLine({required this.path, required this.library});
  final String path;
  final bool library;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        library ? '$path  ${l.tasksLibraryFolderMark}' : path,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: t.bodySmall?.copyWith(fontFamily: 'monospace'),
      ),
    );
  }
}

/// Every entry the check found ("Show all").
class CleanPathsPage extends StatelessWidget {
  const CleanPathsPage({
    super.key,
    required this.paths,
    required this.libraryFolders,
  });

  final List<String> paths;
  final List<String> libraryFolders;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return TaskPageFrame(
      title: l.tasksCheckFound(paths.length),
      body: ListView.builder(
        key: const ValueKey<String>('tasks-check-all'),
        padding: const EdgeInsets.fromLTRB(
          StashTokens.space4,
          StashTokens.space2,
          StashTokens.space4,
          StashTokens.space5,
        ),
        itemCount: paths.length,
        itemBuilder: (BuildContext _, int i) => _PathLine(
          path: paths[i],
          library: libraryFolders.any(
            (String f) => sameServerPath(
              f,
              paths[i],
              windows: serverIsWindows(libraryFolders),
            ),
          ),
        ),
      ),
    );
  }
}
