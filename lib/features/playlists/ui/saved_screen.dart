/// The Saved screen (D104 4 A, D114 Q1 A): Watch later first, then the
/// playlists, newest structure as the server has it (the Playlists
/// group's own order). Each playlist is a
/// Library-shaped card: a full-width 16:9 stacked cover (the covers
/// behind the front one are plain plates, no extra reads), then the name
/// and the video count. Phones show one card per row, tablets two.
/// Reading them changes nothing on the server; a playlist that does not
/// exist yet shows as an empty Watch later.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/shell/auto_hide_bars.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/browse_routes.dart';
import '../../connection/auth_recovery.dart';
import '../data/playlist_source.dart';
import '../state/playlist_state.dart';
import 'save_flow.dart';
import 'delete_playlist_flow.dart';

// The cover read moved to the state layer (every playlist write refreshes
// it); the Saved and playlist pages and the Browse hub still find it here.
export '../state/playlist_state.dart' show playlistCoverProvider;

/// Keys of the Saved screen.
abstract final class SavedKeys {
  static const Key screen = ValueKey<String>('saved-screen');
  static const Key newPlaylist = ValueKey<String>('saved-new-playlist');
  static const Key restore = ValueKey<String>('saved-restore-playlists');
  static Key playlist(String id) => ValueKey<String>('saved-playlist-$id');
}

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  bool _menuBusy = false;

  /// Layout reads running (the first look, pull to refresh): what they bring
  /// in (web UI edits) is a page load and is drawn at once (D182 Q1); only
  /// the user's own removals and additions move.
  int _reading = 0;

  Future<void> _read(Future<Object?> Function() read) async {
    _reading++;
    try {
      await read();
      // The new layout lands through the provider; wait for it, then for the
      // frame that draws it, before animations are on again.
      await ref.read(playlistLayoutProvider.future);
    } catch (_) {
      // A failed read changes nothing.
    } finally {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _reading--);
        WidgetsBinding.instance.ensureVisualUpdate();
      } else {
        _reading--;
      }
    }
  }

  Future<void> _playlistMenu(PlaylistInfo info, BuildContext card) async {
    if (_menuBusy) return;
    _menuBusy = true;
    try {
      await showDeletePlaylistFlow(
        context,
        ref,
        info,
        onDeleted: () {},
        anchor: card,
      );
    } finally {
      _menuBusy = false;
    }
  }

  @override
  void initState() {
    super.initState();
    // Web UI edits since the last look (renames, a deleted group).
    unawaited(
      Future<void>.microtask(
        () => _read(() => ref.read(playlistActionsProvider).freshLayout()),
      ),
    );
  }

  void _open(PlaylistInfo p) {
    if (p.isVirtual) return;
    ref
        .read(navIntentsProvider)
        .push(BrowseRoutes.playlist(p.id, title: p.name));
  }

  Future<void> _restore() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Result<void> r = await ref.read(playlistActionsProvider).restore();
    if (!mounted) return;
    if (r case Err<void>(:final Failure failure)) {
      ref.read(authRecoveryProvider.notifier).report(failure);
      showStashToast(context, message: l.playlistChangeFailed);
    }
  }

  Future<void> _create() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? name = await showPlaylistNameDialog(context);
    if (name == null || !mounted) return;
    final Result<PlaylistInfo> r = await ref
        .read(playlistActionsProvider)
        .createPlaylist(name);
    if (!mounted) return;
    if (r case Err<PlaylistInfo>(:final Failure failure)) {
      ref.read(authRecoveryProvider.notifier).report(failure);
      showStashToast(context, message: l.playlistSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) =>
      AutoHideBarsRegion(reserveBar: true, child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<PlaylistLayout>> async = ref.watch(
      playlistLayoutProvider,
    );
    final Failure? failure = async.value?.failureOrNull;
    final PlaylistLayout layout = ref.watch(playlistsNowProvider);
    final PlaylistInfo watch =
        layout.watchLater ?? const PlaylistInfo.virtualWatchLater();
    final List<PlaylistInfo> others = <PlaylistInfo>[
      for (final PlaylistInfo p in layout.playlists)
        if (!p.isWatchLater) p,
    ];
    // D172: no spinner while the layout loads; skeleton cards in the
    // page's own shape hold its place, and the page fades in as a unit
    // once the visible covers are in (at most 0.5 s after the data).
    final Widget? body;
    if (async.isLoading && !async.hasValue) {
      body = null;
    } else if (failure != null && isAuthRecoveryFailure(failure)) {
      body = AuthRecoveryBlock(failure: failure);
    } else if (failure != null) {
      body = StateBlock(
        kind: StateBlockKind.error,
        title: l.playlistLoadFailed,
        actionLabel: l.browseRetry,
        onAction: () =>
            unawaited(ref.read(playlistActionsProvider).freshLayout()),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () {
          // Web UI edits change covers too, not only names and counts.
          ref.invalidate(playlistCoverProvider);
          return _read(() => ref.read(playlistActionsProvider).freshLayout());
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // Two cards per row once the column is wide enough (tablets);
            // phones keep one full-width card per row (D114 Q1 A).
            final bool wide = constraints.maxWidth >= WindowBreakpoints.medium;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                // The Playlists group was deleted in the web UI but the
                // tagged playlists are still there: link them back (D104,
                // research 5.3).
                if (layout.canRestore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(StashTokens.space4),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StashButton(
                          key: SavedKeys.restore,
                          label: l.playlistRestore,
                          icon: Icons.restore_rounded,
                          variant: StashButtonVariant.tonal,
                          onPressed: () => unawaited(_restore()),
                        ),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      StashTokens.space4,
                      StashTokens.space2,
                      StashTokens.space4,
                      StashTokens.space4,
                    ),
                    child: _PlaylistCard(
                      info: watch,
                      onTap: () => _open(watch),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      StashTokens.space4,
                      StashTokens.space2,
                      StashTokens.space4,
                      StashTokens.space2,
                    ),
                    child: Text(
                      l.playlistsHeading,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                if (wide)
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      StashTokens.space4,
                      StashTokens.space2,
                      StashTokens.space4,
                      StashTokens.space2,
                    ),
                    // D182 Q1 A: a playlist added or removed fades and
                    // scales in or out; the other cards move at once.
                    sliver: StashAnimatedCellsSliver<PlaylistInfo>(
                      animate: _reading == 0,
                      items: others,
                      keyOf: (PlaylistInfo i) => i.id,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: StashTokens.space4,
                        // Cover (16:9 of half the column) plus two text
                        // lines; the slot grows by what the text scale adds
                        // to those lines, so a large text size never
                        // overflows the card.
                        mainAxisExtent: _tabletCardExtent(context),
                      ),
                      cellBuilder: (BuildContext c, PlaylistInfo i) =>
                          _PlaylistCard(
                            info: i,
                            onTap: () => _open(i),
                            onLongPress: (BuildContext card) =>
                                unawaited(_playlistMenu(i, card)),
                          ),
                    ),
                  )
                else
                  // D182 Q1 A: a playlist added or removed opens or closes
                  // with size and fade (the first list is drawn at once).
                  StashAnimatedRowsSliver<PlaylistInfo>(
                    animate: _reading == 0,
                    items: others,
                    keyOf: (PlaylistInfo i) => i.id,
                    rowBuilder: (BuildContext c, PlaylistInfo i) => Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        StashTokens.space4,
                        StashTokens.space2,
                        StashTokens.space4,
                        StashTokens.space4,
                      ),
                      child: _PlaylistCard(
                        info: i,
                        onTap: () => _open(i),
                        onLongPress: (BuildContext card) =>
                            unawaited(_playlistMenu(i, card)),
                      ),
                    ),
                  ),
                // The last playlist closes like any other; the empty text
                // appears at once under it, while it is still closing.
                if (others.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: StashTokens.space4,
                        vertical: StashTokens.space2,
                      ),
                      child: Text(
                        l.playlistsEmptyBody,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: StashPalette.of(context).textMuted,
                        ),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(StashTokens.space4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StashButton(
                        key: SavedKeys.newPlaylist,
                        label: l.playlistNewPlaylist,
                        icon: Icons.add_rounded,
                        variant: StashButtonVariant.tonal,
                        onPressed: () => unawaited(_create()),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: StashTokens.space6),
                ),
              ],
            );
          },
        ),
      );
    }
    return Scaffold(
      key: SavedKeys.screen,
      appBar: AppBar(title: Text(l.playlistSavedTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: LoadReveal(
            placeholder: SkeletonRegion(
              semanticLabel: l.playlistSavedTitle,
              child: const _SavedSkeleton(),
            ),
            // D182 Q2 A: the error and the page crossfade; the arrival from
            // the skeleton is the reveal's.
            child: body == null
                ? null
                : StashStateSwap(
                    phase: failure != null ? 'error' : 'content',
                    child: body,
                  ),
          ),
        ),
      ),
    );
  }
}

/// The Saved page's loading look (D172): the Watch later card, the
/// Playlists heading and two playlist cards, in the page's own paddings
/// and card geometry (the stacked 16:9 cover, the title line, the count
/// line), so nothing moves when the page lands.
class _SavedSkeleton extends StatelessWidget {
  const _SavedSkeleton();

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    // One measured line of the real text's style (D172 r1).
    Widget bar(TextStyle? style, double widthFactor) =>
        SkeletonTextLine(style: style, widthFactor: widthFactor);
    Widget card() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext c, BoxConstraints box) => SizedBox(
            height: box.maxWidth * 9 / 16,
            child: const Padding(
              padding: EdgeInsetsDirectional.only(
                end: StackedPlaylistCover.peek,
              ),
              child: SkeletonBox(radius: StashTokens.radiusMd),
            ),
          ),
        ),
        const SizedBox(height: StashTokens.space3),
        bar(t.titleMedium, 0.6),
        bar(t.bodySmall, 0.3),
      ],
    );
    const EdgeInsetsDirectional cardPad = EdgeInsetsDirectional.fromSTEB(
      StashTokens.space4,
      StashTokens.space2,
      StashTokens.space4,
      StashTokens.space4,
    );
    return ListView(
      key: const ValueKey<String>('saved-loading'),
      physics: const NeverScrollableScrollPhysics(),
      children: <Widget>[
        Padding(padding: cardPad, child: card()),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: bar(t.titleMedium, 0.3),
        ),
        for (int i = 0; i < 2; i++) Padding(padding: cardPad, child: card()),
      ],
    );
  }
}

/// Height of one tablet grid card: 320 dp at 100 % text (the D114 look),
/// plus whatever the text scale adds to the two-line name and the count
/// (about 64 dp of text at 100 %).
double _tabletCardExtent(BuildContext context) {
  const double textAt1x = 64;
  final double extra =
      MediaQuery.textScalerOf(context).scale(textAt1x) - textAt1x;
  return 320 + (extra > 0 ? extra : 0);
}

/// A playlist's Library-shaped card (D114 Q1 A): a full-width 16:9
/// stacked cover, then the name and the video count. The two covers
/// behind the front one are plain plates (no extra reads); the card has
/// no progress bar.
class _PlaylistCard extends ConsumerWidget {
  const _PlaylistCard({
    required this.info,
    required this.onTap,
    this.onLongPress,
  });

  final PlaylistInfo info;
  final VoidCallback onTap;
  final void Function(BuildContext card)? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final AsyncValue<String?> coverRead = ref.watch(
      playlistCoverProvider(info.id),
    );
    final String? cover = coverRead.value;
    // D172 / D150: while the cover's address is still being read (or the
    // read failed), the cover keeps the loading look, never the "no
    // picture" name; the page's reveal waits for it (within its cap).
    final bool coverLoading = !info.isVirtual && !coverRead.hasValue;
    final String title = playlistDisplayName(l, info);
    final String count = l.playlistVideoCount(info.sceneCount);
    final TextTheme texts = Theme.of(context).textTheme;
    return StashPressable(
      key: SavedKeys.playlist(info.id),
      onTap: info.isVirtual ? null : onTap,
      onLongPress:
          info.isWatchLater ||
              info.isVirtual ||
              !info.hasTag ||
              onLongPress == null
          ? null
          : () => onLongPress!(context),
      semanticLabel: title,
      semanticValue: count,
      pressScale: StashTokens.pressScaleCard,
      releaseDuration: StashTokens.durPressReleaseTile,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ExcludeSemantics(
            child: RevealWait(
              waiting: coverLoading,
              child: StackedPlaylistCover(
                image: images?.provider(cover),
                placeholderSeed: 'playlist-${info.id}',
                placeholderLabel: title,
                loading: coverLoading,
              ),
            ),
          ),
          const SizedBox(height: StashTokens.space3),
          ExcludeSemantics(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: texts.titleMedium,
            ),
          ),
          ExcludeSemantics(
            child: Text(
              count,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: texts.bodySmall?.copyWith(
                color: StashPalette.of(context).textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The stacked-edge playlist cover (D114): the front cover full size,
/// plus two plain plates peeking at the right with a small vertical
/// inset. Only the front cover is read; the plates are theme fills.
class StackedPlaylistCover extends StatelessWidget {
  const StackedPlaylistCover({
    super.key,
    required this.image,
    required this.placeholderSeed,
    required this.placeholderLabel,
    this.radius = StashTokens.radiusMd,
    this.bestFit = false,
    this.loading = false,
  });

  final ImageProvider<Object>? image;

  /// The cover's address is still loading: the front shows the loading
  /// look (D172, D150), not the "no picture" name.
  final bool loading;
  final String placeholderSeed;
  final String placeholderLabel;
  final double radius;

  /// The front picture is shown whole (D28.5 best fit; the letterbox is
  /// the surface colour, D51.4, which the playlist page sets to the dark
  /// media backdrop, D169) instead of filling its box: the playlist page's
  /// big header cover, whose box is not 16:9 (the plates take its right edge,
  /// and large text makes it taller), so a filling picture lost its sides
  /// (owner bug 2026-10-02, "the big cover is clipped").
  final bool bestFit;

  /// How far the plates peek at the right (mockup ~13 dp total).
  static const double peek = 13;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final BorderRadius r = BorderRadius.all(Radius.circular(radius));
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final double height = width * 9 / 16;
        return SizedBox(
          width: double.infinity,
          height: height,
          child: Stack(
            children: <Widget>[
              Positioned(
                left: peek + 1,
                right: 0,
                top: height * 0.07,
                bottom: height * 0.07,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.fillStrong,
                    borderRadius: r,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                left: 2,
                right: 6,
                top: height * 0.035,
                bottom: height * 0.035,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: p.fill, borderRadius: r),
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                left: 0,
                right: peek,
                top: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: r,
                  child: loading && image == null
                      ? const MediaPlaceholder(
                          key: ValueKey<String>('playlist-cover-loading'),
                        )
                      : MediaImage(
                          image: image,
                          placeholderSeed: placeholderSeed,
                          placeholderLabel: placeholderLabel,
                          bestFit: bestFit,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
