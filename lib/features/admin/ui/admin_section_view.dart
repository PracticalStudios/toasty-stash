import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../state/admin_providers.dart';
import 'about_view.dart';
import 'admin_parts.dart';
import 'changelog_view.dart';
import 'jobs_view.dart';
import 'logs_view.dart';
import 'stats_view.dart';

/// Which admin page a settings section shows.
enum AdminPage { jobsAndLogs, logs, statistics, about, changelog }

/// Body of the read-only settings sections (P5.2, P5.3).
class AdminSectionView extends StatelessWidget {
  const AdminSectionView({super.key, required this.page});
  final AdminPage page;

  @override
  Widget build(BuildContext context) => switch (page) {
    AdminPage.jobsAndLogs => const JobsAndLogsView(),
    AdminPage.logs => const LogsView(),
    AdminPage.statistics => const StatsView(),
    AdminPage.about => const AboutView(),
    AdminPage.changelog => const ChangelogView(),
  };
}

/// "Jobs and logs" (tablet mockup §13): Jobs / Logs switch; the log is
/// marked view only.
class JobsAndLogsView extends ConsumerWidget {
  const JobsAndLogsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ActivityMode mode = ref.watch(activityModeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            StashTokens.space1,
          ),
          child: Wrap(
            spacing: StashTokens.space3,
            runSpacing: StashTokens.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              StashSegmented<ActivityMode>(
                key: const ValueKey<String>('admin-mode'),
                segments: <StashSegment<ActivityMode>>[
                  StashSegment<ActivityMode>(
                    value: ActivityMode.jobs,
                    label: l.adminModeJobs,
                    icon: Icons.schedule,
                  ),
                  StashSegment<ActivityMode>(
                    value: ActivityMode.logs,
                    label: l.adminModeLogs,
                    icon: Icons.receipt_long_outlined,
                  ),
                ],
                selected: mode,
                onChanged: ref.read(activityModeProvider.notifier).set,
              ),
              // D105: Jobs can run and stop tasks now; the log stays
              // view only.
              if (mode == ActivityMode.logs)
                IntrinsicWidth(child: ViewOnlyNote(text: l.adminViewOnly)),
            ],
          ),
        ),
        Expanded(
          // D91.P7: the pane changes with the same 150 ms crossfade as the
          // Settings panes and the scene tabs.
          child: StashPaneCrossfade(
            contentKey: mode,
            expand: true,
            child: switch (mode) {
              ActivityMode.jobs => const JobsView(),
              ActivityMode.logs => const LogsView(),
            },
          ),
        ),
      ],
    );
  }
}
