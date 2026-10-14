import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/nav_intents.dart';
import '../../app/session/server_session.dart';
import '../../app/session/session_providers.dart';
import '../../app/shell/window_class.dart';
import '../../app/theme/tokens.dart';
import '../../core/result.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import '../search/search_routes.dart';
import 'browse_routes.dart';
import 'data/browse_source.dart';
import 'domain/saved_filter.dart';
import 'hub/hub_module_views.dart';
import 'hub/hub_queries.dart';
import 'hub/hub_saved_top.dart';
import 'model/browse_kind.dart';
import 'state/browse_controller.dart';
import 'state/library_counts.dart';
import 'ui/library_count_widgets.dart';
import 'thumbs/card_preview_scope.dart';
import 'state/browse_restoration.dart';
import '../playlists/state/playlist_state.dart' show playlistLayoutProvider;
import '../playlists/ui/saved_screen.dart' show playlistCoverProvider;
import 'ui/browse_sheet.dart';
import 'ui/browse_strings.dart';
import '../connection/auth_recovery.dart';
import '../../app/shell/auto_hide_bars.dart';

/// Root of the Browse destination: the hub (prototype `App.screens.browse`,
/// tablet NOTES §3 "Browse root is the hub"). The saved-filters chip row
/// (D114), eight entity tiles with their counts (tap opens the list, long
/// press offers shortcuts), the Saved playlists shelf, then the user's own
/// modules (D72.3, [HubModulesSliver]).
class BrowseRootScreen extends ConsumerWidget {
  const BrowseRootScreen({super.key});

  static IconData iconFor(BrowseKind k) => switch (k) {
    BrowseKind.scene => Icons.play_circle_outline_rounded,
    BrowseKind.gallery => Icons.photo_library_outlined,
    BrowseKind.image => Icons.image_outlined,
    BrowseKind.performer => Icons.person_outline_rounded,
    BrowseKind.studio => Icons.business_outlined,
    BrowseKind.tag => Icons.sell_outlined,
    BrowseKind.group => Icons.movie_outlined,
    BrowseKind.marker => Icons.bookmark_border_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseSource? source = ref.watch(browseSourceProvider);
    final Widget body;
    if (source == null) {
      final AsyncValue<ServerSession?> session = ref.watch(
        serverSessionProvider,
      );
      // D172 Q4 C: the session spinner waits 0.3 s, then stays 0.5 s.
      body = SpinnerGate(
        loading: session.isLoading,
        swap: true,
        spinner: Center(
          child: Semantics(
            label: l.browseSessionLoading,
            child: const StashSpinner(),
          ),
        ),
        builder: (BuildContext context) => StateBlock(
          kind: StateBlockKind.empty,
          icon: Icons.dns_outlined,
          title: l.browseNoServerTitle,
          message: l.browseNoServerBody,
        ),
      );
    } else {
      body = const LibraryCountsVisit(child: _Hub());
    }
    // D39: the bottom bar auto-hides here too.
    return AutoHideBarsRegion(
      reserveBar: true,
      child: BrowseRestorationHost(
        child: Scaffold(
          appBar: AppBar(
            actions: <Widget>[
              // Global search (P4.2).
              StashIconButton(
                key: const ValueKey<String>('browse-global-search'),
                icon: Icons.search_rounded,
                semanticLabel: l.searchTitle,
                onPressed: source == null
                    ? null
                    : () => ref
                          .read(navIntentsProvider)
                          .push(SearchRoutes.location(SearchOrigin.browse)),
              ),
              const SizedBox(width: StashTokens.space2),
            ],
          ),
          // D182 Q2 A: "no server" and the hub crossfade.
          body: StashStateSwap(
            phase: source == null ? 'browse-no-source' : 'browse-hub',
            child: body,
          ),
        ),
      ),
    );
  }
}

class _Hub extends ConsumerWidget {
  const _Hub();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double gutter =
        MediaQuery.sizeOf(context).width >= WindowBreakpoints.medium
        ? StashTokens.gutterRoomy
        : StashTokens.gutterCompact;
    final bool expanded = windowClassOf(context) == WindowClass.expanded;
    return RefreshIndicator(
      onRefresh: () async {
        StashHaptics.light();
        ref.read(browseSourceProvider)?.invalidateCounts();
        ref.invalidate(browseTotalProvider);
        ref.invalidate(browseSavedFiltersProvider);
        ref.invalidate(hubShelfProvider);
        ref.invalidate(hubSavedCoverProvider);
        ref.invalidate(playlistLayoutProvider);
        ref.invalidate(playlistCoverProvider);
        ref.invalidate(hubStatsProvider);
        // D210: the pull is the library book's pass (its readers record).
        unawaited(
          ref
              .read(libraryCountsProvider.notifier)
              .refresh(dropCounts: false, reread: false),
        );
      },
      // D68.3 / D84.7: a long press plays a scene card's preview in the
      // hub's shelves (no autoplay).
      child: CardPreviewScope(
        autoplay: false,
        child: CustomScrollView(
          key: const PageStorageKey<String>('browse-hub'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            // D114 (browse-redesign Q1 A, Q3 A): the saved filters as one
            // chip row on top, then the library tiles, then the Saved shelf.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: StashTokens.space1),
                child: HubSavedChips(onAllSaved: () => _showAllSaved(context)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: gutter,
                  vertical: StashTokens.space1,
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) =>
                      HubTileGrid(
                        columns: HubTileGrid.columnsFor(box.maxWidth, expanded),
                      ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: StashTokens.space2),
                child: HubPlaylistShelf(),
              ),
            ),
            HubModulesSliver(onAllSaved: () => _showAllSaved(context)),
          ],
        ),
      ),
    );
  }
}

/// The eight entity tiles in equal-width columns that fill the row
/// (prototype `.hub-tiles`: `repeat(4, 1fr)`, gap 10; owner finding O-F1).
/// Every tile has the same width, and the same height because each holds
/// one icon, one single-line label and one single-line count.
@visibleForTesting
class HubTileGrid extends StatelessWidget {
  const HubTileGrid({super.key, required this.columns});

  final int columns;

  /// Four columns (prototype), or all eight in one row on an expanded
  /// window when each tile stays at least
  /// [StashTokens.hubTileMinWidthOneRow] wide.
  static int columnsFor(double width, bool expanded) {
    final int all = BrowseKind.values.length;
    if (expanded) {
      final double tile = (width - StashTokens.hubTileGap * (all - 1)) / all;
      if (tile >= StashTokens.hubTileMinWidthOneRow) return all;
    }
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    const List<BrowseKind> kinds = BrowseKind.values;
    final int rows = (kinds.length / columns).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int r = 0; r < rows; r++) ...<Widget>[
          if (r > 0) const SizedBox(height: StashTokens.hubTileGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int c = 0; c < columns; c++) ...<Widget>[
                if (c > 0) const SizedBox(width: StashTokens.hubTileGap),
                Expanded(
                  child: r * columns + c < kinds.length
                      ? _Tile(kind: kinds[r * columns + c])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Tile extends ConsumerWidget {
  const _Tile({required this.kind});
  final BrowseKind kind;

  void _open(WidgetRef ref, {BrowsePreset? preset}) => ref
      .read(navIntentsProvider)
      .push(BrowseRoutes.grid(kind, preset: preset));

  Future<void> _menu(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String label = BrowseStrings.kindPlural(l, kind);
    return showBrowseSheet<void>(
      context,
      title: l.browseTileMenuLabel(label),
      body: (BuildContext c) => ListView(
        shrinkWrap: true,
        children: <Widget>[
          BrowseOptionRow(
            key: const ValueKey<String>('tile-menu-all'),
            icon: Icons.grid_view_rounded,
            label: l.browseTileMenuAll,
            selected: false,
            onTap: () {
              Navigator.of(c).pop();
              _open(ref);
            },
          ),
          BrowseOptionRow(
            key: const ValueKey<String>('tile-menu-recent'),
            icon: Icons.schedule_rounded,
            label: l.browseTileMenuRecent,
            selected: false,
            onTap: () {
              Navigator.of(c).pop();
              _open(ref, preset: BrowsePreset.recent);
            },
          ),
          BrowseOptionRow(
            key: const ValueKey<String>('tile-menu-top'),
            icon: Icons.star_outline_rounded,
            label: l.browseTileMenuTop,
            selected: false,
            onTap: () {
              Navigator.of(c).pop();
              _open(ref, preset: BrowsePreset.top);
            },
          ),
          if (kind.hasFavorite)
            BrowseOptionRow(
              key: const ValueKey<String>('tile-menu-favorites'),
              icon: Icons.favorite_border_rounded,
              label: l.browseTileMenuFavorites,
              selected: false,
              onTap: () {
                Navigator.of(c).pop();
                _open(ref, preset: BrowsePreset.favorites);
              },
            ),
          const SizedBox(height: StashTokens.space4),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String label = BrowseStrings.kindPlural(l, kind);
    // The last known total on this server at once; the live read replaces
    // it in place (library book).
    final int? count = watchLibraryKindTotal(ref, kind);
    final String countText = count == null
        ? ''
        : BrowseStrings.number(l, count);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusLg),
    );
    return StashPressable(
      key: ValueKey<String>('tile-${kind.segment}'),
      onTap: () => _open(ref),
      onLongPress: () => _menu(context, ref),
      semanticLabel: count == null
          ? label
          : l.browseTileSemantic(label, countText),
      semanticHint: l.browseTileHint,
      borderRadius: radius,
      pressScale: StashTokens.pressScaleCard,
      releaseDuration: StashTokens.durPressReleaseTile,
      // Fill the grid column (the pressable would center a smaller child).
      child: SizedBox(
        key: ValueKey<String>('tile-box-${kind.segment}'),
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(color: p.card, borderRadius: radius),
          child: Padding(
            padding: StashTokens.hubTilePadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  BrowseRootScreen.iconFor(kind),
                  size: StashTokens.hubTileIcon,
                  color: p.action,
                ),
                const SizedBox(height: StashTokens.hubTileInnerGap),
                Text(
                  label,
                  key: ValueKey<String>('tile-label-${kind.segment}'),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: t.labelMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: StashTokens.hubTileInnerGap),
                CountFade(
                  text: countText,
                  child: Text(
                    countText,
                    key: ValueKey<String>('tile-count-${kind.segment}'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: t.labelSmall?.copyWith(color: p.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens every saved filter (the Saved filters chip, and the Saved filters
/// module's "See all").
Future<void> _showAllSaved(BuildContext context) => showBrowseSheet<void>(
  context,
  title: AppLocalizations.of(context).browseSavedTitle,
  tall: true,
  body: (BuildContext c) => const _AllSavedBody(),
);

/// Every saved filter, grouped by kind; tapping one opens that kind's list
/// with the filter applied.
class _AllSavedBody extends ConsumerWidget {
  const _AllSavedBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<List<SavedFilter>>> saved = ref.watch(
      browseSavedFiltersProvider(null),
    );
    final List<Widget> rows = <Widget>[];
    switch (saved) {
      case AsyncData<Result<List<SavedFilter>>>(
        value: Ok<List<SavedFilter>>(:final List<SavedFilter> value),
      ):
        if (value.isEmpty) {
          rows.add(
            Padding(
              padding: const EdgeInsets.all(StashTokens.space4),
              child: Text(l.browseSavedEmpty),
            ),
          );
        }
        for (final BrowseKind k in BrowseKind.values) {
          final List<SavedFilter> group = <SavedFilter>[
            for (final SavedFilter f in value)
              if (BrowseKind.fromModeWire(f.modeWire) == k) f,
          ];
          if (group.isEmpty) continue;
          rows.add(BrowseSectionLabel(BrowseStrings.kindPlural(l, k)));
          for (final SavedFilter f in group) {
            rows.add(
              BrowseOptionRow(
                key: ValueKey<String>('hub-saved-${f.id}'),
                label: f.name,
                icon: Icons.bookmark_outline_rounded,
                savedIcon: true,
                selected: false,
                onTap: () {
                  Navigator.of(context).pop();
                  ref
                      .read(navIntentsProvider)
                      .push(BrowseRoutes.grid(k, savedFilterId: f.id));
                },
              ),
            );
          }
        }
      case AsyncData<Result<List<SavedFilter>>>(
            value: Err<List<SavedFilter>>(:final Failure failure),
          )
          when isAuthRecoveryFailure(failure):
        rows.add(AuthRecoveryBlock(failure: failure, compact: true));
      case AsyncData<Result<List<SavedFilter>>>(
        value: Err<List<SavedFilter>>(),
      ):
      case AsyncError<Result<List<SavedFilter>>>():
        rows.add(
          StateBlock(
            kind: StateBlockKind.error,
            title: l.browseSavedLoadError,
            compact: true,
            actionLabel: l.browseRetry,
            onAction: () => ref.invalidate(browseSavedFiltersProvider(null)),
          ),
        );
      default:
        break;
    }
    rows.add(const SizedBox(height: StashTokens.space4));
    // D172 Q4 C: the list's spinner waits 0.3 s, then stays 0.5 s.
    return SpinnerGate(
      loading: saved is! AsyncData && saved is! AsyncError,
      swap: true,
      spinner: const Padding(
        padding: EdgeInsets.all(StashTokens.space4),
        child: Center(child: StashSpinner()),
      ),
      waiting: const SizedBox(height: StashTokens.minTouchTarget),
      builder: (BuildContext context) =>
          ListView(shrinkWrap: true, children: rows),
    );
  }
}
