import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../player/service/player_service.dart';
import '../../player/ui/preview_video_cover.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../ui/browse_strings.dart';
import 'wall_layout.dart';
import 'wall_previews.dart';

/// One tile of the wall view (C3): the thumbnail filling a 16:9 frame,
/// nothing under it. Tap opens (a scene or marker plays, O-F7); hover
/// (mouse) or long-press (touch) plays the item's clip muted in place,
/// with its title over a bottom scrim (prototype `.wall-title`, shown on
/// hover). D84.7: a long-press clip keeps playing after the finger lifts;
/// a tap on the tile playing only stops it (the next tap opens), a tap on
/// another tile stops it and opens that one, and it stops when its tile
/// scrolls out of the built range. A scene or marker has a "⋮" button ([onMenu]) for details and
/// the like (D36.6). A gallery tap opens its images in the viewer; its
/// page is on long-press ([onLongPress], used when no clip plays) or "⋮"
/// (O-F24).
///
/// In selection mode (C10) a tap toggles the item and no clip plays.
class BrowseWallTile extends ConsumerWidget {
  const BrowseWallTile({
    super.key,
    required this.item,
    required this.onTap,
    this.onMenu,
    this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
    this.standUrl,
  });

  /// See [BrowseItemCard.standItem].
  final String? standUrl;

  final BrowseItem item;
  final VoidCallback onTap;
  final VoidCallback? onMenu;

  /// Long-press when the tile has no clip to preview (a gallery's page).
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final WallPreviews? previews = selectionMode
        ? null
        : WallPreviewScope.maybeOf(context);
    final String? clip = wallPreviewUrl(item);
    final bool canPreview = previews != null && clip != null;
    final String? duration =
        (item.kind == BrowseKind.scene || item.kind == BrowseKind.marker) &&
            (item.durationSeconds ?? 0) > 0
        ? BrowseStrings.duration(item.durationSeconds!)
        : null;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(WallLayout.radius),
    );

    void preview() {
      if (canPreview) unawaited(previews.start(item.id, clip));
    }

    Widget body(String? playing) {
      final bool live = playing == item.id;
      final PlayerService? player = live ? previews?.playerOf(item.id) : null;
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PreviewVideoCover(
            service: player,
            poster: MediaImage(
              placeholderSeed: '${item.kind.segment}-${item.id}',
              image: images?.provider(item.imageUrl),
              standIn: standUrl == null ? null : images?.provider(standUrl),
              bestFit:
                  item.kind == BrowseKind.image ||
                  item.kind == BrowseKind.gallery,
            ),
            videoBuilder: (PlayerService player, PlayerSnapshot s) =>
                SizedBox.expand(
                  key: ValueKey<String>('wall-preview-${item.id}'),
                  child: ClipRect(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: 16,
                        height: 9,
                        child: player.buildSurface(),
                      ),
                    ),
                  ),
                ),
          ),
          if (live) _Caption(item: item, duration: duration),
          if (live) _StopWhenGone(previews: previews!, id: item.id),
          if (selectionMode)
            PositionedDirectional(
              top: StashTokens.space2,
              start: StashTokens.space2,
              child: _Mark(selected: selected),
            ),
          if (onMenu != null && !selectionMode)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: StashIconButton(
                key: ValueKey<String>('wall-menu-${item.id}'),
                icon: Icons.more_vert_rounded,
                semanticLabel: l.sceneCardMenu(item.title),
                small: true,
                onPressed: onMenu,
              ),
            ),
          if (selected)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: p.action,
                      width: StashTokens.focusRingWidth,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    final Widget tile = StashPressable(
      onTap: () {
        if (!selectionMode && previews != null) {
          // D84.7: the tap on the tile playing only stops it.
          final bool mine = previews.active.value == item.id;
          previews.releaseAll();
          if (mine) return;
        }
        onTap();
      },
      onLongPress: canPreview
          ? preview
          : selectionMode
          ? null
          : onLongPress,
      semanticLabel: <String>[item.title, ?item.subtitle, ?duration].join(', '),
      semanticHint: canPreview ? l.browseWallPreviewHint : null,
      selected: selectionMode ? selected : null,
      pressScale: StashTokens.pressScaleCard,
      borderRadius: radius,
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: StashTokens.mediaBackdrop,
          child: previews == null
              ? body(null)
              : ValueListenableBuilder<String?>(
                  valueListenable: previews.active,
                  builder: (BuildContext c, String? playing, _) =>
                      body(playing),
                ),
        ),
      ),
    );
    if (!canPreview) return tile;
    return MouseRegion(
      onEnter: (_) => preview(),
      onExit: (_) => previews.stop(item.id),
      child: tile,
    );
  }
}

/// Stops the tile's clip when the tile leaves the tree while it plays
/// (scrolled past the list's built range, D84.7). Draws nothing.
class _StopWhenGone extends StatefulWidget {
  const _StopWhenGone({required this.previews, required this.id});

  final WallPreviews previews;
  final String id;

  @override
  State<_StopWhenGone> createState() => _StopWhenGoneState();
}

class _StopWhenGoneState extends State<_StopWhenGone> {
  @override
  void dispose() {
    final WallPreviews w = widget.previews;
    final String id = widget.id;
    // After the tree is torn down: stopping notifies the other tiles.
    scheduleMicrotask(() => w.stop(id));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Title (and duration) over a bottom scrim while the clip plays
/// (prototype `.wall-title`: 18/8/6 padding, fading scrim, text shadow).
class _Caption extends StatelessWidget {
  const _Caption({required this.item, this.duration});

  final BrowseItem item;
  final String? duration;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle? style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: p.textPrimary,
      fontWeight: FontWeight.w600,
      shadows: <Shadow>[
        Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
      ],
    );
    return PositionedDirectional(
      start: 0,
      end: 0,
      bottom: 0,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0x00000000), Color(0xB3000000)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 18, 8, 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    item.title,
                    key: ValueKey<String>('wall-caption-${item.id}'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                if (duration != null) ...<Widget>[
                  const SizedBox(width: StashTokens.space2),
                  Text(duration!, maxLines: 1, style: style),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Container(
      key: const ValueKey<String>('wall-selection-mark'),
      width: StashTokens.selectionMark,
      height: StashTokens.selectionMark,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? p.action : p.mediaPill,
        border: Border.all(
          color: p.textPrimary,
          width: StashTokens.focusRingWidth,
        ),
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: StashTokens.iconXs,
              color: p.onAction,
            )
          : null,
    );
  }
}
