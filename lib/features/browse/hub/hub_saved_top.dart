/// The top of the Browse hub (D114, browse-redesign Q1 A / Q2 A): the saved
/// filters as one horizontal chip row, and Saved (Watch later and the
/// playlists) as a horizontal cover shelf like the hub's other shelves.
///
/// Both replace the two 52 dp full-width rows. The chip row reads the
/// server's saved filters (already read for the hub); the shelf reads the
/// playlist layout plus one cover read per playlist built near the screen
/// (the same read the Saved screen makes), and the plates stacked behind a
/// front cover are plain colour: no extra reads, no progress bar.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart' show SessionImageLoader;
import '../../../data/repos/entities/playlist_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../home/ui/home_chip_bar.dart' show HomeChipBar;
import '../../playlists/state/playlist_state.dart';
import '../../playlists/ui/save_flow.dart' show playlistDisplayName;
import '../browse_routes.dart';
import '../domain/saved_filter.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart' show browseSavedFiltersProvider;
import '../ui/browse_strings.dart';
import 'hub_module_views.dart' show HubModuleHeader, HubQuietLine, hubGutter;

/// Keys of the hub's top blocks.
abstract final class HubTopKeys {
  /// The leading "Saved filters N" chip (opens every saved filter).
  static const Key allSaved = ValueKey<String>('hub-saved');
  static const Key chipRow = ValueKey<String>('hub-saved-chips');
  static Key filterChip(String id) => ValueKey<String>('hub-saved-chip-$id');
  static const Key playlistShelf = ValueKey<String>('hub-playlists-shelf');
  static const Key playlistsHeader = ValueKey<String>('hub-header-playlists');
  static const Key playlistsSeeAll = ValueKey<String>('hub-see-all-playlists');
  static Key playlistCard(String id) =>
      ValueKey<String>('hub-playlist-card-$id');
  static Key playlistPlates(String id) =>
      ValueKey<String>('hub-playlist-plates-$id');
}

/// The chip row: "Saved filters N" first (opens [onAllSaved]), then one
/// chip per saved filter; a tap opens that kind's list with it applied.
class HubSavedChips extends ConsumerWidget {
  const HubSavedChips({super.key, required this.onAllSaved});

  final VoidCallback onAllSaved;

  /// Widest a filter chip grows (long names end in an ellipsis).
  static const double maxChipWidth = 240;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Result<List<SavedFilter>>? r = ref
        .watch(browseSavedFiltersProvider(null))
        .value;
    final List<SavedFilter> filters = <SavedFilter>[
      if (r case Ok<List<SavedFilter>>(:final List<SavedFilter> value))
        for (final SavedFilter f in value)
          if (f.id != null && BrowseKind.fromModeWire(f.modeWire) != null) f,
    ];
    final int? count = r is Ok<List<SavedFilter>> ? filters.length : null;
    final double gutter = hubGutter(MediaQuery.sizeOf(context).width);
    final String lead = count == null
        ? l.browseHubSavedRow
        : '${l.browseHubSavedRow} ${BrowseStrings.number(l, count)}';
    return SizedBox(
      height: HomeChipBar.heightOf(context),
      child: ListView.separated(
        key: HubTopKeys.chipRow,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: gutter),
        itemCount: filters.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: StashTokens.space2),
        itemBuilder: (BuildContext c, int i) {
          if (i == 0) {
            return Center(
              child: StashChip(
                key: HubTopKeys.allSaved,
                label: lead,
                icon: Icons.bookmark_outline_rounded,
                savedIcon: true,
                semanticLabel: count == null
                    ? l.browseHubSavedRow
                    : '${l.browseHubSavedRow}, ${l.browseSavedCount(count)}',
                onSelected: (_) => onAllSaved(),
              ),
            );
          }
          final SavedFilter f = filters[i - 1];
          final BrowseKind kind = BrowseKind.fromModeWire(f.modeWire)!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxChipWidth),
              child: StashChip(
                key: HubTopKeys.filterChip(f.id!),
                label: f.name,
                semanticLabel:
                    '${f.name}, ${BrowseStrings.kindPlural(l, kind)}',
                onSelected: (_) => ref
                    .read(navIntentsProvider)
                    .push(BrowseRoutes.grid(kind, savedFilterId: f.id)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The Saved shelf: Watch later first, then the playlists, 16:9 covers with
/// the video count; "See all" opens the Saved screen.
class HubPlaylistShelf extends ConsumerWidget {
  const HubPlaylistShelf({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<PlaylistLayout>> async = ref.watch(
      playlistLayoutProvider,
    );
    final PlaylistLayout layout = ref.watch(playlistsNowProvider);
    final PlaylistInfo watch =
        layout.watchLater ?? const PlaylistInfo.virtualWatchLater();
    final List<PlaylistInfo> cards = <PlaylistInfo>[
      watch,
      for (final PlaylistInfo p in layout.playlists)
        if (!p.isWatchLater) p,
    ];
    void openSaved() => ref.read(navIntentsProvider).push(BrowseRoutes.saved());
    final bool failed = async.value?.failureOrNull != null;
    // D172: while the layout loads, skeleton cards hold the row's real
    // height (no jump when it lands); the row then appears as a unit.
    final Widget? body = failed
        ? HubQuietLine(
            key: const ValueKey<String>('hub-playlists-failed'),
            text: l.playlistLoadFailed,
            onRetry: () => ref.invalidate(playlistLayoutProvider),
          )
        : (async.isLoading && !async.hasValue)
        ? null
        : _Row(cards: cards, onOpenSaved: openSaved);
    return Column(
      key: HubTopKeys.playlistShelf,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HubModuleHeader(
          id: 'playlists',
          title: l.playlistSavedTitle,
          onSeeAll: openSaved,
        ),
        LoadReveal(
          placeholder: SkeletonRegion(
            semanticLabel: l.playlistSavedTitle,
            child: _Row(cards: null, onOpenSaved: openSaved),
          ),
          child: body,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.cards, required this.onOpenSaved});

  /// Null: the loading look, skeleton cards in the same geometry.
  final List<PlaylistInfo>? cards;

  /// Skeleton cards drawn while loading (enough to fill the row).
  static const int skeletonCards = 4;
  final VoidCallback onOpenSaved;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double gutter = hubGutter(c.maxWidth);
      final double cardW = c.maxWidth < 600
          ? (c.maxWidth - 2 * gutter - 2 * StashTokens.cardGap) / 2.4
          : 200;
      final TextScaler scale = MediaQuery.textScalerOf(context);
      final double textH =
          scale.scale(_PlaylistCard.nameSize * _PlaylistCard.lineHeight) * 2 +
          scale.scale(_PlaylistCard.countSize * _PlaylistCard.lineHeight) +
          StashTokens.space1;
      final double height =
          _PlaylistCard.plateReserve +
          cardW / StashTokens.aspectLandscape +
          _PlaylistCard.gap +
          textH;
      final List<PlaylistInfo>? list = cards;
      if (list == null) {
        return SizedBox(
          key: const ValueKey<String>('hub-playlists-loading'),
          height: height,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemExtent: cardW + StashTokens.cardGap,
            itemCount: skeletonCards,
            itemBuilder: (BuildContext c, int i) => Padding(
              padding: const EdgeInsetsDirectional.only(
                end: StashTokens.cardGap,
              ),
              child: _PlaylistCard.skeleton(c),
            ),
          ),
        );
      }
      return SizedBox(
        height: height,
        child: ListView.builder(
          key: const PageStorageKey<String>('hub-playlists-row'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          itemExtent: cardW + StashTokens.cardGap,
          itemCount: list.length,
          itemBuilder: (BuildContext c, int i) => Padding(
            padding: const EdgeInsetsDirectional.only(end: StashTokens.cardGap),
            child: _PlaylistCard(info: list[i], onOpenSaved: onOpenSaved),
          ),
        ),
      );
    },
  );
}

class _PlaylistCard extends ConsumerWidget {
  const _PlaylistCard({required this.info, required this.onOpenSaved});

  final PlaylistInfo info;
  final VoidCallback onOpenSaved;

  static const double nameSize = 14;
  static const double countSize = 12;
  static const double lineHeight = 1.3;
  static const double gap = 6;

  /// Room above the cover for the plates stacked behind it (always kept, so
  /// every card in the row has the same height).
  static const double plateReserve = 8;

  /// The card's loading look (D172): the plate room, the 16:9 cover, a
  /// name line and the count line, at the card's own sizes.
  static Widget skeleton(BuildContext context) {
    final TextScaler scale = MediaQuery.textScalerOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: plateReserve),
        const SkeletonBox(
          aspectRatio: StashTokens.aspectLandscape,
          radius: StashTokens.radiusThumb,
        ),
        const SizedBox(height: gap),
        SizedBox(
          height: scale.scale(nameSize * lineHeight),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SkeletonBox(height: scale.scale(nameSize)),
          ),
        ),
        SizedBox(
          height: scale.scale(countSize * lineHeight),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: 0.4,
              child: SkeletonBox(height: scale.scale(countSize)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    // One small read per playlist built near the screen (none for the
    // virtual Watch later, which has no group yet).
    final String? cover = info.isVirtual
        ? null
        : ref.watch(playlistCoverProvider(info.id)).value;
    final String name = playlistDisplayName(l, info);
    final String count = l.playlistVideoCount(info.sceneCount);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusThumb),
    );
    final bool stacked = info.sceneCount > 1;
    return StashPressable(
      key: HubTopKeys.playlistCard(info.id),
      onTap: () => info.isVirtual
          ? onOpenSaved()
          : ref
                .read(navIntentsProvider)
                .push(BrowseRoutes.playlist(info.id, title: name)),
      semanticLabel: name,
      semanticValue: count,
      pressScale: StashTokens.pressScaleCard,
      borderRadius: radius,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: plateReserve,
            child: stacked
                ? Stack(
                    key: HubTopKeys.playlistPlates(info.id),
                    children: <Widget>[
                      _plate(p.fillStrong, StashTokens.space3, 0),
                      _plate(p.fill, StashTokens.space2, plateReserve / 2),
                    ],
                  )
                : null,
          ),
          AspectRatio(
            aspectRatio: StashTokens.aspectLandscape,
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  MediaImage(
                    image: images?.provider(cover),
                    placeholderSeed: 'playlist-${info.id}',
                  ),
                  if (info.sceneCount > 0)
                    PositionedDirectional(
                      end: StashTokens.space2,
                      bottom: StashTokens.space2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.mediaPill,
                          borderRadius: BorderRadius.circular(
                            StashTokens.space1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            BrowseStrings.number(l, info.sceneCount),
                            style: t.labelSmall?.copyWith(
                              color: p.mediaInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: gap),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (t.bodyMedium ?? const TextStyle()).copyWith(
              fontSize: nameSize,
              height: lineHeight,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            count,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (t.bodySmall ?? const TextStyle()).copyWith(
              fontSize: countSize,
              height: lineHeight,
              color: p.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  /// A plain plate peeking above the cover: [inset] from each side, its top
  /// at [top] (a solid colour, no picture).
  Widget _plate(Color color, double inset, double top) => PositionedDirectional(
    start: inset,
    end: inset,
    top: top,
    height: plateReserve - top,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(StashTokens.space2),
        ),
      ),
    ),
  );
}
