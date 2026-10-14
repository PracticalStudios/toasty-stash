import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'playlist_screen.dart' show PlaylistKeys;
import 'saved_screen.dart' show StackedPlaylistCover, playlistCoverProvider;

/// The big stacked header cover (D114 Q2 A): the playlist's cover runs
/// full width, the name and the video count sit on a dark gradient over
/// its lower part, and the back arrow and the "⋮" float on the cover.
/// The plates behind the front cover are plain (no extra reads).
class PlaylistHero extends ConsumerWidget {
  const PlaylistHero({
    super.key,
    required this.listId,
    required this.title,
    required this.total,
    required this.showMenu,
    required this.onBack,
    required this.onMenu,
  });

  final String listId;
  final String title;
  final int total;
  final bool showMenu;
  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final String? cover = ref.watch(playlistCoverProvider(listId)).value;
    final String count = l.playlistVideoCount(total);
    final bool wide =
        MediaQuery.sizeOf(context).width >= WindowBreakpoints.medium;
    final double safeTop = MediaQuery.paddingOf(context).top;
    final TextTheme texts = Theme.of(context).textTheme;
    final List<Shadow> shadow = <Shadow>[
      Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
    ];
    // The name starts below the back arrow's row, whatever the text size
    // and the status bar (review r1 P3-2): the text block is in the
    // stack's flow, so a tall one makes the cover taller instead of
    // running under the arrow. Otherwise the cover keeps its 16:9.
    final double arrowRow =
        safeTop + StashTokens.space1 + StashTokens.minTouchTarget;
    return Semantics(
      header: true,
      label: title,
      value: count,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) => ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxWidth * 9 / 16),
          child: Stack(
            alignment: AlignmentDirectional.bottomStart,
            children: <Widget>[
              Positioned.fill(
                child: ExcludeSemantics(
                  // D169 Q1 A: the best-fit picture's empty sides are the
                  // neutral dark media backdrop in every theme (header
                  // only), so the white back arrow and the menu button
                  // always read, even on a portrait cover in a light theme
                  // (review owner-bugs-1002 r1 P2-1).
                  child: StashSurface(
                    color: StashTokens.mediaBackdrop,
                    child: StackedPlaylistCover(
                      image: images?.provider(cover),
                      placeholderSeed: 'playlist-$listId',
                      placeholderLabel: title,
                      radius: wide ? StashTokens.radiusLg : 0,
                      bestFit: true,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: 0.58,
                      widthFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              p.mediaScrim.withAlpha(0),
                              p.mediaScrim,
                            ],
                          ),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  StashTokens.space4,
                  arrowRow,
                  StashTokens.space4,
                  StashTokens.space3,
                ),
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        key: const ValueKey<String>('playlist-title'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: texts.titleLarge?.copyWith(
                          color: p.mediaInk,
                          fontWeight: FontWeight.w700,
                          shadows: shadow,
                        ),
                      ),
                      Text(
                        count,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texts.bodySmall?.copyWith(
                          color: p.mediaInk,
                          shadows: shadow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: safeTop + StashTokens.space1,
                left: StashTokens.space1,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: p.mediaInk,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onBack,
                ),
              ),
              if (showMenu)
                Positioned(
                  top: safeTop + StashTokens.space1,
                  right: StashTokens.space1,
                  child: IconButton(
                    key: PlaylistKeys.menu,
                    icon: const Icon(Icons.more_vert_rounded),
                    color: p.mediaInk,
                    tooltip: l.playlistMenu,
                    onPressed: onMenu,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
