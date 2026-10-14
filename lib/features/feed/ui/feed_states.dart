/// Feed states (FEED-PORT-SPEC §13 messages; REVIEW-RUBRICS "States"):
/// skeleton cards while loading, the one-time index build banner, the
/// error / offline / sign-in blocks, the empty result, and the end of the
/// list.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_strings.dart';
import '../../connection/auth_recovery.dart';
import '../index/feed_index_sync.dart';
import '../state/feed_controller.dart';

/// Breathing cards with the real card's anatomy (D172: nothing jumps when
/// the list lands): the header row (picture, title and line, "⋮") above
/// the 16:9 media, then the reaction row, in the same columns and the same
/// alignment as the real list ([columns], D100.1). The first-run build
/// banner is not part of it: it has its own sliver above the reveal
/// ([FeedBuildBannerSliver]), so the skeleton's cards and the real cards
/// share one top in every phase.
class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({super.key, required this.cardWidth, this.columns = 1});

  final double cardWidth;

  /// Columns of the real list (see `feedColumnCount`).
  final int columns;

  /// Cards drawn per column (enough to fill a tall screen).
  static const int cardsPerColumn = 6;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    Widget column() => Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < cardsPerColumn; i++)
          Center(
            child: SizedBox(
              width: cardWidth,
              child: const Padding(
                padding: EdgeInsets.only(bottom: StashTokens.feedCardGap),
                child: _FeedSkeletonCard(),
              ),
            ),
          ),
      ],
    );
    return SkeletonRegion(
      semanticLabel: l.feedLoading,
      child: ListView(
        key: const ValueKey<String>('feed-loading'),
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: StashTokens.space3),
        children: <Widget>[
          if (columns == 1)
            column()
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int c = 0; c < columns; c++) Expanded(child: column()),
              ],
            ),
        ],
      ),
    );
  }
}

/// One loading card: the same blocks as `FeedSceneCard` (header row at
/// least 48 dp tall, media, reaction row). The title and the line under
/// it are each one measured line of the real card's styles at the current
/// text scale ([SkeletonTextLine]), so the media sits where the real
/// card's does at any text size (a title that wraps is the known limit:
/// its length is unknown until the data lands).
class _FeedSkeletonCard extends StatelessWidget {
  const _FeedSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: StashTokens.cardMetaGap,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: StashTokens.minTouchTarget,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SkeletonBox(
                    width: StashTokens.cardAvatar,
                    height: StashTokens.cardAvatar,
                    shape: BoxShape.circle,
                  ),
                  const SizedBox(width: StashTokens.cardMetaGap),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SkeletonTextLine(
                          style: MediaCardMetrics.titleStyle(context),
                        ),
                        const SizedBox(height: StashTokens.cardLineGap),
                        SkeletonTextLine(
                          style: MediaCardMetrics.lineStyle(context),
                          widthFactor: 0.6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SkeletonBox(
            aspectRatio: MediaCardMetrics.aspect,
            radius: StashTokens.radiusThumb,
          ),
          const Padding(
            padding: EdgeInsets.only(top: StashTokens.space1),
            child: SizedBox(
              height: StashTokens.minTouchTarget,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SkeletonBox(
                  width: StashTokens.space6 * 3,
                  height: StashTokens.chipHeightSm,
                  radius: StashTokens.radiusMd,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The first-run build banner's own sliver, above the Feed's reveal
/// (review r1 of D172): a status message, not part of the card layout.
///
/// * D172 Q4 C: it carries a spinner, so it shows only once [building]
///   has lasted 0.3 s, and once shown it stays at least 0.5 s
///   ([SpinnerGate]).
/// * It arrives and leaves with size + fade (D182 Q1 A timing:
///   [StashTokens.durMicro], size on [StashTokens.easeSheet], linear fade;
///   instant under reduced motion), so the skeleton below (and the real
///   list after it, which shares the skeleton's top) moves only through
///   that animation, never in a jump.
/// * Fully hidden, it builds nothing (no banner, no live region).
class FeedBuildBannerSliver extends StatelessWidget {
  const FeedBuildBannerSliver({
    super.key,
    required this.building,
    this.progress,
  });

  /// The index is being built (FeedPhase.building).
  final bool building;
  final FeedBuildProgress? progress;

  @override
  Widget build(BuildContext context) {
    final Widget banner = FeedBuildBanner(progress: progress);
    return SliverToBoxAdapter(
      child: SpinnerGate(
        loading: building,
        spinner: _SizeFade(shown: true, child: banner),
        waiting: _SizeFade(shown: false, child: banner),
        builder: (BuildContext context) =>
            _SizeFade(shown: false, child: banner),
      ),
    );
  }
}

/// Grows and fades [child] in while [shown], shrinks and fades it out
/// otherwise; nothing at all once fully hidden.
class _SizeFade extends StatefulWidget {
  const _SizeFade({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  State<_SizeFade> createState() => _SizeFadeState();
}

class _SizeFadeState extends State<_SizeFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: StashTokens.durMicro,
  )..addStatusListener(_status);
  late final CurvedAnimation _size = CurvedAnimation(
    parent: _c,
    curve: StashTokens.easeSheet,
  );

  /// Fully hidden: rebuild to nothing.
  void _status(AnimationStatus s) {
    if (s.isDismissed && mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = StashMotion.of(context, StashTokens.durMicro);
    if (_c.isDismissed && widget.shown) _c.forward();
  }

  @override
  void didUpdateWidget(_SizeFade old) {
    super.didUpdateWidget(old);
    if (widget.shown != old.shown) {
      widget.shown ? _c.forward() : _c.reverse();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c.isDismissed && !widget.shown) return const SizedBox.shrink();
    return SizeTransition(
      sizeFactor: _size,
      alignment: Alignment.topCenter,
      child: FadeTransition(opacity: _c, child: widget.child),
    );
  }
}

/// First run: "Building feed index" with how far it got.
class FeedBuildBanner extends StatelessWidget {
  const FeedBuildBanner({super.key, this.progress});

  final FeedBuildProgress? progress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final FeedBuildProgress? pr = progress;
    final String? done = pr == null
        ? null
        : (pr.galleries
              ? l.feedBuildGalleries(BrowseStrings.number(l, pr.done))
              : l.feedBuildScenes(BrowseStrings.number(l, pr.done)));
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const ValueKey<String>('feed-building'),
        margin: const EdgeInsets.all(StashTokens.space4),
        padding: const EdgeInsets.all(StashTokens.space4),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusMd),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: StashTokens.space1),
              child: StashSpinner(),
            ),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l.feedBuildingTitle, style: t.titleSmall),
                  const SizedBox(height: StashTokens.space1),
                  Text(
                    l.feedBuildingBody,
                    style: t.bodySmall?.copyWith(color: p.textMuted),
                  ),
                  if (done != null) ...<Widget>[
                    const SizedBox(height: StashTokens.space1),
                    Text(
                      done,
                      key: const ValueKey<String>('feed-build-progress'),
                      style: t.labelMedium,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The first page (or the build) failed. Unreachable: the quiet
/// placeholder, loaded again when the server answers (D57.7–8).
class FeedErrorBlock extends ConsumerWidget {
  const FeedErrorBlock({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    void retry() => ref.read(feedControllerProvider.notifier).retry();
    final Widget block;
    if (isAuthRecoveryFailure(failure)) {
      block = AuthRecoveryBlock(failure: failure);
    } else if (isConnectivityFailure(failure)) {
      ref.listen<ConnectivityState>(connectivityProvider, (
        ConnectivityState? before,
        ConnectivityState now,
      ) {
        if (serverCameBack(before, now)) retry();
      });
      return QuietPlaceholder(
        key: const ValueKey<String>('feed-quiet'),
        onRefresh: retry,
      );
    } else {
      block = StateBlock(
        key: const ValueKey<String>('feed-error'),
        kind: StateBlockKind.error,
        title: l.feedErrorTitle,
        message: l.feedErrorBody,
        actionLabel: l.feedReload,
        onAction: retry,
      );
    }
    return Center(child: SingleChildScrollView(child: block));
  }
}

/// Nothing to show: with search or filters, a way to clear them.
class FeedEmptyBlock extends StatelessWidget {
  const FeedEmptyBlock({super.key, required this.constrained, this.onClear});

  final bool constrained;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        child: StateBlock(
          key: const ValueKey<String>('feed-empty'),
          kind: StateBlockKind.empty,
          icon: constrained
              ? Icons.filter_alt_off_outlined
              : Icons.dynamic_feed_outlined,
          title: constrained ? l.feedNoMatches : l.feedEmptyTitle,
          message: constrained ? l.feedNoMatchesBody : l.feedEmptyBody,
          actionLabel: constrained ? l.feedClearFilters : null,
          onAction: constrained ? onClear : null,
        ),
      ),
    );
  }
}

/// End of the list: loading spinner, a failed next page (retry), or the
/// end cap.
class FeedListEnd extends ConsumerWidget {
  const FeedListEnd({
    super.key,
    required this.loading,
    required this.failure,
    required this.exhausted,
    required this.constrained,
  });

  final bool loading;
  final Failure? failure;
  final bool exhausted;
  final bool constrained;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    // D172 Q4 C: the next page's spinner waits 0.3 s, then stays at
    // least 0.5 s (the shared spinner rule); the end look follows it.
    // Built here, not in the gate's builder: it may listen (ref.listen
    // belongs to this widget's build).
    final Widget? end = loading ? null : _end(context, ref, l, p);
    return SpinnerGate(
      loading: loading,
      spinner: _pad(
        StashSpinner(
          key: const ValueKey<String>('feed-more-loading'),
          semanticLabel: l.feedLoadingMore,
        ),
      ),
      waiting: _pad(const SizedBox(height: StashTokens.space5)),
      builder: (BuildContext context) =>
          _pad(end ?? const SizedBox(height: StashTokens.space5)),
    );
  }

  static Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.fromLTRB(
      StashTokens.space4,
      StashTokens.space3,
      StashTokens.space4,
      StashTokens.space6,
    ),
    child: Center(child: child),
  );

  Widget _end(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    StashPalette p,
  ) {
    final Widget child;
    if (failure != null && isConnectivityFailure(failure!)) {
      // D57.7–8: no note; the next page loads when the server answers.
      ref.listen<ConnectivityState>(connectivityProvider, (
        ConnectivityState? before,
        ConnectivityState now,
      ) {
        if (serverCameBack(before, now)) {
          ref.read(feedControllerProvider.notifier).loadMore();
        }
      });
      child = const QuietPlaceholder(
        key: ValueKey<String>('feed-more-quiet'),
        compact: true,
      );
    } else if (failure != null) {
      child = StateBlock(
        key: const ValueKey<String>('feed-more-failed'),
        kind: StateBlockKind.error,
        title: l.feedMoreFailed,
        actionLabel: l.browseRetry,
        onAction: () => ref.read(feedControllerProvider.notifier).loadMore(),
        compact: true,
      );
    } else if (exhausted) {
      child = Text(
        constrained ? l.feedEndFiltered : l.feedEnd,
        key: const ValueKey<String>('feed-end'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: p.textMuted),
      );
    } else {
      child = const SizedBox(height: StashTokens.space5);
    }
    return child;
  }
}
