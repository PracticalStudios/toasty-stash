import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../state/task_runner.dart';
import '../state/task_providers.dart';
import 'task_page.dart';
import 'task_parts.dart';
import 'task_words.dart';

/// Opens "Run a task" (D94.2, D105 screen 1): a full page on phones, the
/// 420 dp side panel on tablets. The task pages and the folder browser
/// open inside it (the panel keeps its place; pages fade in).
Future<void> openRunTaskWindow(BuildContext context) => showStashWindow<void>(
  context,
  kind: StashWindowKind.page,
  label: AppLocalizations.of(context).tasksRunTask,
  builder: (BuildContext _) => TaskFlowHost(host: context),
);

/// What the pages inside the "Run a task" window share.
class TaskFlow extends InheritedWidget {
  const TaskFlow({
    super.key,
    required this.host,
    required this.panel,
    required this.close,
    required super.child,
    this.front,
  });

  /// The page that opened the window (for the toast after it closes).
  final BuildContext host;

  /// Opened as the tablet side panel.
  final bool panel;

  /// Closes the whole window.
  final VoidCallback close;

  /// D134.1: whether the window is still open and on top (nothing covers
  /// it: the user is still in Settings). Null = assumed so.
  final bool Function()? front;

  /// Whether a popup may be shown from this window now.
  bool get inFront => front?.call() ?? true;

  static TaskFlow of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TaskFlow>()!;

  /// Opens [page] inside the window.
  static Future<T?> push<T>(BuildContext context, Widget page) {
    final bool panel = of(context).panel;
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        transitionDuration: still
            ? Duration.zero
            : Duration(milliseconds: panel ? 240 : 280),
        reverseTransitionDuration: still
            ? Duration.zero
            : Duration(milliseconds: panel ? 200 : 240),
        pageBuilder: (
          BuildContext _,
          Animation<double> _,
          Animation<double> _,
        ) => page,
        transitionsBuilder:
            (
              BuildContext _,
              Animation<double> a,
              Animation<double> _,
              Widget child,
            ) {
              final Animation<double> eased = CurvedAnimation(
                parent: a,
                curve: StashTokens.easeSheet,
              );
              // Phone: fade and rise 6 %; tablet: fade inside the panel.
              return FadeTransition(
                opacity: eased,
                child: panel
                    ? child
                    : SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.06),
                          end: Offset.zero,
                        ).animate(eased),
                        child: child,
                      ),
              );
            },
      ),
    );
  }

  @override
  bool updateShouldNotify(TaskFlow old) => old.panel != panel;
}

/// The window's own navigator; system back walks back through its pages.
class TaskFlowHost extends StatefulWidget {
  const TaskFlowHost({super.key, required this.host});
  final BuildContext host;

  @override
  State<TaskFlowHost> createState() => _TaskFlowHostState();
}

class _TaskFlowHostState extends State<TaskFlowHost> {
  final GlobalKey<NavigatorState> _nav = GlobalKey<NavigatorState>(
    debugLabel: 'tasks',
  );

  @override
  Widget build(BuildContext context) {
    final bool panel = StashWindow.placeOf(context) == StashWindowPlace.panel;
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    return TaskFlow(
      host: widget.host,
      panel: panel,
      front: () => mounted && (route?.isCurrent ?? true),
      close: () => Navigator.of(context).pop(),
      child: NavigatorPopHandler<Object?>(
        onPopWithResult: (Object? _) => _nav.currentState?.maybePop(),
        child: Navigator(
          key: _nav,
          onGenerateInitialRoutes: (NavigatorState _, String _) =>
              <Route<void>>[
                PageRouteBuilder<void>(
                  pageBuilder: (
                    BuildContext _,
                    Animation<double> _,
                    Animation<double> _,
                  ) => const RunTaskListPage(),
                ),
              ],
        ),
      ),
    );
  }
}

/// A page inside the window: header (close on the first page, back after),
/// scrolling body, optional bottom bar (73 dp, top border), and an
/// optional header action (the folder picker's Refresh).
class TaskPageFrame extends StatelessWidget {
  const TaskPageFrame({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.action,
    this.first = false,
  });

  final String title;
  final Widget body;
  final Widget? bottom;

  /// Shown at the end of the header row; null = no action.
  final Widget? action;

  /// The window's first page: its button closes the window.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TaskFlow flow = TaskFlow.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final bool closes = first && flow.panel;
    return Material(
      color: flow.panel ? p.raised : p.wall,
      child: SafeArea(
        left: false,
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: 56,
              child: Row(
                children: <Widget>[
                  const SizedBox(width: StashTokens.space1),
                  StashIconButton(
                    key: const ValueKey<String>('tasks-page-lead'),
                    icon: closes
                        ? Icons.close_rounded
                        : Icons.arrow_back_rounded,
                    semanticLabel: closes
                        ? MaterialLocalizations.of(context).closeButtonTooltip
                        : MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: first
                        ? flow.close
                        : () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: StashTokens.space1),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: flow.panel ? t.titleMedium : t.titleLarge,
                      ),
                    ),
                  ),
                  if (action case final Widget a) ...<Widget>[
                    a,
                    const SizedBox(width: StashTokens.space2),
                  ],
                  const SizedBox(width: StashTokens.space4),
                ],
              ),
            ),
            Expanded(child: body),
            if (bottom case final Widget b)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.outlineVariant)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    StashTokens.space3,
                    StashTokens.space3,
                    StashTokens.space3,
                    StashTokens.space3,
                  ),
                  child: b,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Run a task": the four tasks in the web UI's order (hidden when the
/// server lacks one), and where the other tasks live.
class RunTaskListPage extends ConsumerWidget {
  const RunTaskListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TaskRunner? runner = ref.watch(taskRunnerProvider);
    final List<ServerTaskKind> offered = <ServerTaskKind>[
      for (final ServerTaskKind k in ServerTaskKind.values)
        if (runner?.offers(k) ?? false) k,
    ];
    return TaskPageFrame(
      first: true,
      title: l.tasksRunTask,
      body: ListView(
        key: const ValueKey<String>('tasks-list'),
        padding: const EdgeInsets.only(
          top: StashTokens.space2,
          bottom: StashTokens.space5,
        ),
        children: <Widget>[
          if (offered.isEmpty)
            TaskInfoBox(text: l.tasksNoneOffered)
          else
            TaskCard(
              children: <Widget>[
                for (final ServerTaskKind k in offered)
                  TaskRow(
                    key: ValueKey<String>('tasks-open-${k.name}'),
                    leading: Icon(
                      taskIcon(k),
                      color: k == ServerTaskKind.clean
                          ? p.dangerInk
                          : p.textMuted,
                    ),
                    title: TaskWords.name(l, k),
                    subtitle: TaskWords.about(l, k),
                    // D122: no standing note in the task list.
                    trailing: Icon(Icons.chevron_right, color: p.textMuted),
                    onTap: () =>
                        TaskFlow.push<void>(context, TaskPage(kind: k)),
                  ),
              ],
            ),
          const SizedBox(height: StashTokens.space3),
          TaskCard(
            children: <Widget>[
              TaskRow(
                leading: Icon(Icons.language, color: p.textMuted),
                title: l.tasksWebOnlyNote,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
