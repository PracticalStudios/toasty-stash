import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appBuildName;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/app_update.dart';
import '../state/whats_new_tag.dart';
import 'admin_parts.dart';

/// One release of this app and its notes.
class AppRelease {
  const AppRelease(this.version, this.notes);
  final String version;
  final List<String Function(AppLocalizations l)> notes;

  /// True while the running app is older than this release or a pre-release
  /// of it (1.0.0-beta.5 for the 1.0.0 card). False for the release itself,
  /// newer builds, and when the running version is unknown.
  bool isInDevelopment(String? runningVersion) {
    final AppVersion? running = AppVersion.tryParse(runningVersion);
    final AppVersion? card = AppVersion.tryParse(version);
    if (running == null || card == null) return false;
    return running.compareTo(card) < 0;
  }
}

/// This app's own release notes, newest first. Add a release at the top
/// when a version ships; note text lives in `app_en.arb`.
final List<AppRelease> appReleases = <AppRelease>[
  AppRelease('1.1.0', <String Function(AppLocalizations)>[
    (AppLocalizations l) => l.adminChangelog110PlayAll,
    (AppLocalizations l) => l.adminChangelog110Slideshow,
    (AppLocalizations l) => l.adminChangelog110ReelsControls,
    (AppLocalizations l) => l.adminChangelog110ReelsReload,
    (AppLocalizations l) => l.adminChangelog110Background,
    (AppLocalizations l) => l.adminChangelog110HomeChips,
    (AppLocalizations l) => l.adminChangelog110Stash032,
  ]),
  AppRelease('1.0.1', <String Function(AppLocalizations)>[
    (AppLocalizations l) => l.adminChangelog101Servers,
    (AppLocalizations l) => l.adminChangelog101OlderServers,
  ]),
  AppRelease('1.0.0', <String Function(AppLocalizations)>[
    (AppLocalizations l) => l.adminChangelog100Connect,
    (AppLocalizations l) => l.adminChangelog100Home,
    (AppLocalizations l) => l.adminChangelog100Browse,
    (AppLocalizations l) => l.adminChangelog100Player,
    (AppLocalizations l) => l.adminChangelog100Gallery,
    (AppLocalizations l) => l.adminChangelog100Feed,
    (AppLocalizations l) => l.adminChangelog100Edit,
    (AppLocalizations l) => l.adminChangelog100Create,
    (AppLocalizations l) => l.adminChangelog100Settings,
    (AppLocalizations l) => l.adminChangelog100Offline,
  ]),
];

/// Changelog: one card per release (prototype `tools-ver`). Opening it
/// clears the "New" tag on the About row (D103 Q6 B).
class ChangelogView extends ConsumerStatefulWidget {
  const ChangelogView({super.key});

  @override
  ConsumerState<ChangelogView> createState() => _ChangelogViewState();
}

class _ChangelogViewState extends ConsumerState<ChangelogView> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(whatsNewTagProvider.notifier).markSeen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return ListView(
      key: const ValueKey<String>('admin-changelog'),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space3,
      ),
      children: <Widget>[
        for (final AppRelease r in appReleases)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: adminMaxWidth),
              child: Padding(
                padding: const EdgeInsets.only(bottom: StashTokens.space4),
                child: DecoratedBox(
                  key: ValueKey<String>('admin-release-${r.version}'),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(StashTokens.radiusMd),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(StashTokens.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: StashTokens.space2,
                          runSpacing: StashTokens.space1,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                l.adminChangelogVersion(r.version),
                                style: t.titleMedium,
                              ),
                            ),
                            if (r.isInDevelopment(appBuildName))
                              StashChip(
                                label: l.adminChangelogInDevelopment,
                                small: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: StashTokens.space3),
                        for (final String Function(AppLocalizations) n
                            in r.notes)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: StashTokens.space2,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // The bullet is only a mark (D240 Q1 A): speech skips it.
                                ExcludeSemantics(
                                  child: Text('•  ', style: t.bodyMedium),
                                ),
                                Expanded(
                                  child: Text(n(l), style: t.bodyMedium),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
