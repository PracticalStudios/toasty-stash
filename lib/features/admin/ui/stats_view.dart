import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/models/server_info.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/state/library_counts.dart';
import '../../browse/ui/library_count_widgets.dart' show CountFade;
import '../../connection/auth_recovery.dart';
import '../domain/admin_format.dart';
import '../state/admin_providers.dart';
import 'admin_parts.dart';

/// Target width of one statistic card; the column count follows the pane
/// width (2 on phones, up to 4).
const double _cardTargetWidth = 170;

/// Library statistics (H11, `stats`) as cards: counts, sizes, durations.
/// While the server is unreachable the last loaded numbers stay, with a
/// note (O10).
class StatsView extends ConsumerStatefulWidget {
  const StatsView({super.key});

  @override
  ConsumerState<StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends ConsumerState<StatsView> {
  /// The book's server when the provider last held an answered value: a
  /// reload on the same server keeps showing that value (never another
  /// server's).
  String? _answeredServer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<LibraryStats>?> async = ref.watch(
      libraryStatsProvider,
    );
    Future<void> reload() => ref.refresh(libraryStatsProvider.future);
    // The last numbers seen on this server (library book): shown at once
    // instead of the skeleton, and kept when a refresh fails (D150).
    final LibraryStats? kept = ref.watch(
      libraryCountsProvider.select(libraryStatsFromBook),
    );
    // D182 Q2 A: the states crossfade; each state carries its own key.
    // A10: a server switch is a fresh swap (keyed by the book's server), so
    // the previous server's state never fades out over the new one.
    final String server = ref.watch(
      libraryCountsProvider.select((LibraryBook b) => b.serverId),
    );
    // No library pass from here: the stats call below records the book's
    // numbers itself.
    final Result<LibraryStats>? answered = async.isLoading ? null : async.value;
    if (answered is Ok<LibraryStats>) _answeredServer = server;
    final LibraryStats? previous =
        async.isLoading &&
            _answeredServer == server &&
            async.value is Ok<LibraryStats>
        ? (async.value! as Ok<LibraryStats>).value
        : null;
    return StashStateSwap(
      key: ValueKey<String>('admin-stats-server-$server'),
      child: _state(context, ref, l, async, reload, kept, previous),
    );
  }

  Widget _content(
    LibraryStats stats,
    Future<void> Function() reload, {
    required bool refreshing,
  }) => RefreshIndicator(
    key: const ValueKey<String>('admin-stats-content'),
    onRefresh: reload,
    child: _StatsContent(stats: stats, refreshing: refreshing),
  );

  Widget _state(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    AsyncValue<Result<LibraryStats>?> async,
    Future<void> Function() reload,
    LibraryStats? kept,
    LibraryStats? previous,
  ) {
    // While reloading, Riverpod still holds the previous answer, which may
    // be another server's after a switch: only the book (tagged with the
    // active server) is shown then.
    final Result<LibraryStats>? result = async.isLoading ? null : async.value;
    if (result == null) {
      if (async.isLoading && kept != null) {
        return _content(kept, reload, refreshing: true);
      }
      // The book cannot fill every card: a reload on the same server keeps
      // the previous answer on screen instead of the skeleton.
      if (async.isLoading && previous != null) {
        return _content(previous, reload, refreshing: true);
      }
      if (async.isLoading) {
        return const _StatsSkeleton(
          key: ValueKey<String>('admin-stats-loading'),
        );
      }
      return const AdminNoServer();
    }
    switch (result) {
      case Err<LibraryStats>(:final Failure failure):
        if (isAuthRecoveryFailure(failure)) {
          return AuthRecoveryBlock(
            key: const ValueKey<String>('admin-auth'),
            failure: failure,
          );
        }
        if (isConnectivityFailure(failure)) {
          // D57.7–8: quiet; the numbers load when the server answers.
          ref.listen<int>(serverBackCountProvider, (_, _) => reload());
          if (kept != null) return _content(kept, reload, refreshing: false);
          return QuietPlaceholder(
            key: const ValueKey<String>('admin-quiet'),
            onRefresh: reload,
          );
        }
        // D150: a failed refresh keeps the last numbers, no failure UI.
        if (kept != null) return _content(kept, reload, refreshing: false);
        return StateBlock(
          key: const ValueKey<String>('admin-error'),
          kind: StateBlockKind.error,
          title: l.adminLoadFailedTitle,
          message: l.adminLoadFailedBody,
          actionLabel: l.settingsRetry,
          onAction: reload,
          actionLoading: async.isLoading,
          actionLoadingSemanticLabel: l.adminLoading,
        );
      case Ok<LibraryStats>(:final LibraryStats value):
        return _content(value, reload, refreshing: false);
    }
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats, required this.refreshing});

  final LibraryStats stats;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    String count(int v) => formatCount(locale, v);
    String size(double v) => formatSize(locale, v);
    final LibraryStats s = stats;
    return ListView(
      key: const ValueKey<String>('admin-stats'),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space3,
      ),
      children: <Widget>[
        if (refreshing) const LinearProgressIndicator(),
        _CardGroup(
          title: l.adminStatsLibrary,
          cards: <(String, String, IconData)>[
            (l.adminStatScenes, count(s.sceneCount), Icons.movie_outlined),
            (l.adminStatImages, count(s.imageCount), Icons.image_outlined),
            (
              l.adminStatGalleries,
              count(s.galleryCount),
              Icons.photo_library_outlined,
            ),
            (
              l.adminStatPerformers,
              count(s.performerCount),
              Icons.person_outline,
            ),
            (l.adminStatStudios, count(s.studioCount), Icons.business_outlined),
            (
              l.adminStatGroups,
              count(s.groupCount),
              Icons.video_library_outlined,
            ),
            (l.adminStatTags, count(s.tagCount), Icons.sell_outlined),
          ],
        ),
        _CardGroup(
          title: l.adminStatsStorage,
          cards: <(String, String, IconData)>[
            (
              l.adminStatTotalSize,
              size(s.scenesSizeBytes + s.imagesSizeBytes),
              Icons.storage_outlined,
            ),
            (
              l.adminStatScenesSize,
              size(s.scenesSizeBytes),
              Icons.movie_outlined,
            ),
            (
              l.adminStatImagesSize,
              size(s.imagesSizeBytes),
              Icons.image_outlined,
            ),
            (
              l.adminStatScenesDuration,
              formatSpan(l, s.scenesDurationSeconds),
              Icons.schedule,
            ),
          ],
        ),
        _CardGroup(
          title: l.adminStatsWatching,
          cards: <(String, String, IconData)>[
            (
              l.adminStatPlays,
              count(s.totalPlayCount),
              Icons.play_circle_outline,
            ),
            (
              l.adminStatScenesPlayed,
              count(s.scenesPlayed),
              Icons.done_all_rounded,
            ),
            (
              l.adminStatPlayTime,
              formatSpan(l, s.totalPlayDurationSeconds),
              Icons.timelapse_rounded,
            ),
            (l.adminStatOCount, count(s.totalOCount), Icons.favorite_border),
          ],
        ),
      ],
    );
  }
}

class _CardGroup extends StatelessWidget {
  const _CardGroup({required this.title, required this.cards});
  final String title;
  final List<(String, String, IconData)> cards;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: StashTokens.space2),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: t.titleSmall?.copyWith(color: p.textMuted),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              const double gap = StashTokens.space3;
              final int columns = (c.maxWidth / _cardTargetWidth).floor().clamp(
                2,
                4,
              );
              final double w = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: <Widget>[
                  for (final (String label, String value, IconData icon)
                      in cards)
                    SizedBox(
                      width: w,
                      child: _StatCard(label: label, value: value, icon: icon),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: DecoratedBox(
        key: ValueKey<String>('admin-stat-$label'),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(StashTokens.radiusMd),
        ),
        child: Padding(
          padding: const EdgeInsets.all(StashTokens.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: StashTokens.iconSm, color: p.textMuted),
              const SizedBox(height: StashTokens.space2),
              CountFade(
                text: value,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: StashTokens.space1),
              Text(label, style: t.bodySmall?.copyWith(color: p.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SkeletonRegion(
      key: const ValueKey<String>('admin-loading'),
      semanticLabel: l.adminLoading,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          const double gap = StashTokens.space3;
          final double inner = c.maxWidth - StashTokens.space4 * 2;
          final int columns = (inner / _cardTargetWidth).floor().clamp(2, 4);
          final double w = (inner - gap * (columns - 1)) / columns;
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (int i = 0; i < 8; i++)
                  SkeletonBox(
                    width: w,
                    height: 96,
                    radius: StashTokens.radiusMd,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
