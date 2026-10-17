import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appBuildName, appBuildNumber;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/app_links.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/empty_value.dart';
import '../../../core/result.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/models/server_info.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../settings/catalog/setting_definitions.dart';
import '../../settings/settings_routes.dart';
import '../../settings/widgets/section_views.dart' show SettingsGroupCard;
import '../../settings/widgets/support_view.dart';
import '../state/admin_providers.dart';
import '../state/app_update_controller.dart';
import '../state/whats_new_tag.dart';
import 'admin_parts.dart';
import 'update_row.dart';

/// Commit the build came from, when the build passes
/// `--dart-define=CHAMP_GIT_SHA=<sha>`.
const String _commit = String.fromEnvironment('CHAMP_GIT_SHA');

/// About: this app's version and build, what's new (the app's release
/// notes, D50), the server's version and system facts, the latest-release
/// check (on request), and the open-source licenses.
class AboutView extends ConsumerWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final bool updatesOn = ref.watch(updatesEnabledProvider);
    final bool whatsNewIsNew = ref.watch(whatsNewTagProvider);
    final AsyncValue<Result<ServerVersionInfo>?> version = ref.watch(
      serverVersionProvider,
    );
    final AsyncValue<Result<SystemStatusInfo>?> system = ref.watch(
      serverSystemProvider,
    );
    final String appVersion = appBuildName ?? l.adminAboutNotRecorded;

    final List<Widget> serverRows = <Widget>[];
    // D109 Q7: the technical facts fold into one "Technical details" row.
    final List<Widget> techRows = <Widget>[];
    final ServerVersionInfo? v = version.value?.valueOrNull;
    final SystemStatusInfo? sys = system.value?.valueOrNull;
    if (version.isLoading && v == null) {
      serverRows.add(
        SkeletonRegion(
          key: const ValueKey<String>('admin-loading'),
          semanticLabel: l.adminLoading,
          child: const Padding(
            padding: EdgeInsets.all(StashTokens.space4),
            child: SkeletonLines(lines: 3),
          ),
        ),
      );
    } else if (version.value == null) {
      serverRows.add(const AdminNoServer());
    } else if (v == null) {
      serverRows.add(
        ListTile(
          key: const ValueKey<String>('admin-about-server-error'),
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(l.adminAboutServerFailed),
          trailing: TextButton(
            onPressed: () {
              ref.invalidate(serverVersionProvider);
              ref.invalidate(serverSystemProvider);
            },
            child: Text(l.settingsRetry),
          ),
        ),
      );
    } else {
      techRows.addAll(<Widget>[
        AdminFact(
          label: l.adminAboutStashHash,
          value: v.hash,
          selectable: true,
        ),
        AdminFact(label: l.adminAboutStashBuildTime, value: v.buildTime),
        if (sys != null) ...<Widget>[
          AdminFact(label: l.adminAboutOs, value: sys.os),
          AdminFact(
            label: l.adminAboutDbSchema,
            value: '${sys.databaseSchema ?? emptyValueText} / ${sys.appSchema}',
          ),
        ],
        AdminFact(
          label: l.adminAboutSupported,
          value: l.connectionSupportedRange(
            kMinimumStashVersion,
            kSupportedStashVersion,
          ),
        ),
      ]);
      serverRows.addAll(<Widget>[
        AdminFact(
          label: l.adminAboutStashVersion,
          value: v.version ?? l.adminAboutNotRecorded,
          valueKey: const ValueKey<String>('admin-about-server-version'),
        ),
        _LatestReleaseRow(current: v.version),
      ]);
    }

    return ListView(
      key: const ValueKey<String>('admin-about'),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space3,
      ),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: adminMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // D132.6 Q5 B / D136: the brand mark heads About.
                Padding(
                  key: const ValueKey<String>('admin-about-brand'),
                  padding: const EdgeInsets.only(bottom: StashTokens.space3),
                  child: Column(
                    children: <Widget>[
                      Image.asset(
                        'assets/brand/logo.png',
                        width: 72,
                        height: 72,
                        excludeFromSemantics: true,
                        filterQuality: FilterQuality.medium,
                      ),
                      const SizedBox(height: StashTokens.space2),
                      Text(
                        l.appTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SettingsGroupCard(
                  title: l.adminAboutApp,
                  children: <Widget>[
                    AdminFact(label: l.adminAboutName, value: l.appTitle),
                    AdminFact(
                      label: l.adminAboutVersion,
                      value: appVersion,
                      valueKey: const ValueKey<String>(
                        'admin-about-app-version',
                      ),
                    ),
                    ExpansionTile(
                      key: const ValueKey<String>('admin-about-technical'),
                      title: Text(l.adminAboutTechnicalDetails),
                      children: <Widget>[
                        AdminFact(
                          label: l.adminAboutBuild,
                          value: appBuildNumber ?? l.adminAboutNotRecorded,
                        ),
                        AdminFact(
                          label: l.adminAboutCommit,
                          value: _commit.isEmpty
                              ? l.adminAboutNotRecorded
                              : _commit,
                          selectable: _commit.isNotEmpty,
                        ),
                        ...techRows,
                      ],
                    ),
                    if (updatesOn) const UpdateRow(),
                    ListTile(
                      key: const ValueKey<String>('admin-about-whats-new'),
                      leading: const Icon(Icons.history),
                      title: Text(l.adminAboutWhatsNew),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (whatsNewIsNew)
                            StashChip(
                              key: const ValueKey<String>(
                                'admin-about-whats-new-tag',
                              ),
                              label: l.updateNewTag,
                              small: true,
                            ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () => SettingsRoutes.open(
                        context,
                        SettingsSectionId.changelog,
                      ),
                    ),
                  ],
                ),
                if (supportLinksConfigured)
                  SettingsGroupCard(
                    title: null,
                    children: <Widget>[
                      ListTile(
                        key: const ValueKey<String>('admin-about-support'),
                        leading: const Icon(Icons.favorite_border),
                        title: Text(l.adminAboutSupport),
                        subtitle: Text(l.adminAboutSupportDesc),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          StashPushRoute<void>(
                            context: context,
                            builder: (_) => const SupportScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                SettingsGroupCard(
                  title: l.adminAboutServer,
                  children: serverRows,
                ),
                SettingsGroupCard(
                  title: l.adminAboutLicenses,
                  children: <Widget>[
                    ListTile(
                      key: const ValueKey<String>('admin-about-licenses'),
                      leading: const Icon(Icons.description_outlined),
                      title: Text(l.adminAboutOpenLicenses),
                      subtitle: Text(l.adminAboutOpenLicensesDesc),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: l.appTitle,
                        applicationVersion: appVersion,
                      ),
                    ),
                  ],
                ),
                // D101 B1: like Support, a row whose address is still the
                // shipped `YOUR-` placeholder stays hidden (no dead or
                // squattable link).
                if (!isPlaceholderLink(sourceCodeUrl) ||
                    !isPlaceholderLink(reportIssueUrl))
                  SettingsGroupCard(
                    title: l.adminAboutLinks,
                    children: <Widget>[
                      if (!isPlaceholderLink(sourceCodeUrl))
                        ListTile(
                          key: const ValueKey<String>(
                            'admin-about-link-source',
                          ),
                          leading: const Icon(Icons.code),
                          title: Text(l.adminAboutLinkSource),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => openExternalLink(context, sourceCodeUrl),
                        ),
                      if (!isPlaceholderLink(reportIssueUrl))
                        ListTile(
                          key: const ValueKey<String>(
                            'admin-about-link-issues',
                          ),
                          leading: const Icon(Icons.bug_report_outlined),
                          title: Text(l.adminAboutLinkIssues),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () =>
                              openExternalLink(context, reportIssueUrl),
                        ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    StashTokens.space4,
                    0,
                    StashTokens.space4,
                    StashTokens.space4,
                  ),
                  child: Row(
                    key: const ValueKey<String>('admin-about-privacy'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.lock_outline, size: 20, color: p.textMuted),
                      const SizedBox(width: StashTokens.space2),
                      Expanded(
                        child: Text(
                          updatesOn
                              ? l.adminAboutPrivacyUpdates
                              : l.adminAboutPrivacy,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: p.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "Latest Stash release" with Check; the server does the lookup.
class _LatestReleaseRow extends ConsumerWidget {
  const _LatestReleaseRow({required this.current});
  final String? current;

  static String _bare(String v) => v.trim().replaceFirst(RegExp('^v'), '');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ReleaseCheck check = ref.watch(releaseCheckProvider);
    final String subtitle = switch (check) {
      ReleaseCheckIdle() || ReleaseCheckRunning() => l.adminAboutLatestHint,
      ReleaseCheckFailed() => l.adminAboutCheckFailed,
      ReleaseCheckDone(:final release)
          when current != null && _bare(release.version) == _bare(current!) =>
        l.adminAboutUpToDate(release.version),
      ReleaseCheckDone(:final release) => l.adminAboutNewer(
        release.version,
        release.releaseDate,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: StashTokens.space3,
        runSpacing: StashTokens.space2,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l.adminAboutLatest,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    subtitle,
                    key: const ValueKey<String>('admin-about-latest'),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: StashPalette.of(context).textMuted),
                  ),
                ),
              ],
            ),
          ),
          StashButton(
            key: const ValueKey<String>('admin-about-check'),
            label: l.adminAboutCheck,
            size: StashButtonSize.small,
            variant: StashButtonVariant.outline,
            loading: check is ReleaseCheckRunning,
            loadingSemanticLabel: l.adminAboutChecking,
            onPressed: ref.read(releaseCheckProvider.notifier).check,
          ),
        ],
      ),
    );
  }
}
