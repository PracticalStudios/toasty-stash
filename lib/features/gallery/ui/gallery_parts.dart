import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../entities/ui/entity_channel_header.dart' show EntityChannelLayout;
import '../../scene/ui/scene_format.dart';
import '../../scene/ui/scene_rating.dart';

import 'gallery_header_people.dart';

export 'gallery_sections.dart';

/// Layout sizes of the gallery page (entity detail sizes, prototype
/// `buildGallery`).
abstract final class GalleryLayout {
  /// Expanded: identity pane width (same as the entity pages).
  static const double identityPaneWidth = 440;

  /// Medium: hero and identity side by side from this width.
  static const double sideBySideMinWidth = StashTokens.roomyContentWidth;

  /// Compact landscape (short window): side by side from this width.
  static const double compactSideBySideMinWidth = 600;
  static const int heroFlex = 115;
  static const int identityFlex = 100;
  static const int heroTitleLines = 2;
}

/// What the gallery parts can ask the page to do.
class GalleryActions {
  const GalleryActions({
    required this.viewImages,
    required this.openChapter,
    required this.openImage,
    required this.open,
    required this.rate,
    required this.sortImages,
    required this.writesEnabled,
    this.imageMenu,
    this.chapterMenu,
    this.showPerformers,
  });

  final VoidCallback viewImages;
  final ValueChanged<GalleryChapterInfo> openChapter;

  /// Grid tap: image at [index] of the grid's list.
  final void Function(int index, ImageCard card) openImage;
  final void Function(BrowseKind kind, String id, String name) open;
  final ValueChanged<int> rate;
  final VoidCallback sortImages;
  final bool writesEnabled;

  /// The "⋮" of image [index] of the grid (cover, chapter, remove; D9);
  /// null: no menu.
  final void Function(int index, ImageCard card)? imageMenu;

  /// The "⋮" of a chapter (edit, delete; D9); null: no menu.
  final ValueChanged<GalleryChapterInfo>? chapterMenu;

  /// D208 Q5 A: the header's "+X" opens the details panel at the full
  /// performer list; null: "+X" does nothing.
  final VoidCallback? showPerformers;
}

/// Performer-sized cover with the gallery title, image count, performers
/// and studio (D208 Q5 A). Tapping the cover opens the photo viewer at the
/// first image (D208 Q3; announced "View images").
class GalleryHero extends ConsumerWidget {
  const GalleryHero({
    super.key,
    required this.detail,
    required this.actions,
    this.rounded = false,
  });

  final GalleryDetail detail;
  final GalleryActions actions;
  final bool rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final GalleryCard c = detail.card;
    final String sub = <String>[
      l.browseImagesCount(c.imageCount),
      if (c.date != null) SceneFormat.partialDate(l, c.date!),
    ].join(' · ');
    // The cover uses the performer photo card size. Landscape covers fit
    // inside that box without stretching or cropping.
    final bool wide =
        MediaQuery.sizeOf(context).width >= EntityChannelLayout.wideMinWidth;
    final Size box = EntityChannelLayout.performerCardSize(wide: wide);
    final int? w = c.coverWidth;
    final int? h = c.coverHeight;
    final bool landscape = w != null && h != null && w > h;
    final Widget cover = SizedBox.fromSize(
      key: const ValueKey<String>('gallery-cover'),
      size: box,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          EntityChannelLayout.performerCardRadius,
        ),
        child: ColoredBox(
          color: p.card,
          child: MediaImage(
            image: images?.provider(c.coverUrl),
            placeholderSeed: 'gallery-${c.id}',
            placeholderLabel: c.displayTitle,
            fit: landscape ? BoxFit.contain : BoxFit.cover,
          ),
        ),
      ),
    );
    final Widget card = c.imageCount > 0
        ? StashPressable(
            key: const ValueKey<String>('gallery-cover-open'),
            onTap: actions.viewImages,
            semanticLabel: l.galleryViewImages,
            excludeSemantics: true,
            pressScale: StashTokens.pressScaleRow,
            borderRadius: BorderRadius.circular(
              EntityChannelLayout.performerCardRadius,
            ),
            child: cover,
          )
        : cover;
    return KeyedSubtree(
      key: const ValueKey<String>('gallery-hero'),
      child: Padding(
        // Full-bleed placement (phone) keeps the page gutters.
        padding: rounded
            ? EdgeInsets.zero
            : const EdgeInsets.fromLTRB(
                StashTokens.gutterCompact,
                StashTokens.space3,
                StashTokens.gutterCompact,
                0,
              ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints row) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              card,
              SizedBox(
                width: _coverGap(
                  MediaQuery.sizeOf(context),
                  row.maxWidth - box.width,
                  wide ? StashTokens.space4 : StashTokens.space3,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        c.displayTitle,
                        key: const ValueKey<String>('gallery-title'),
                        maxLines: GalleryLayout.heroTitleLines,
                        overflow: TextOverflow.ellipsis,
                        style: (t.headlineSmall ?? const TextStyle()).copyWith(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      sub,
                      key: const ValueKey<String>('gallery-hero-sub'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (t.bodyMedium ?? const TextStyle()).copyWith(
                        color: p.textMuted,
                      ),
                    ),
                    if (c.performers.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: StashTokens.space1),
                        child: GalleryHeaderPerformers(
                          performers: c.performers,
                          onPerformer: (PerformerRef r) =>
                              actions.open(BrowseKind.performer, r.id, r.name),
                          onMore: actions.showPerformers ?? () {},
                        ),
                      ),
                    if (c.studio != null)
                      Padding(
                        padding: const EdgeInsets.only(top: StashTokens.space2),
                        child: StashChip(
                          key: ValueKey<String>(
                            'gallery-chip-studio-${c.studio!.id}',
                          ),
                          label: c.studio!.name,
                          icon: Icons.business_outlined,
                          onSelected: (bool _) => actions.open(
                            BrowseKind.studio,
                            c.studio!.id,
                            c.studio!.name,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// D208 Q5 A: on tablets, the cover-to-text gap gives up to 2 dp when
  /// that lets the 5th performer slot fit (48 dp targets never overlap);
  /// phones keep [gap].
  static double _coverGap(Size window, double rest, double gap) {
    if (window.shortestSide < WindowBreakpoints.medium) return gap;
    const int want = GalleryHeaderPerformers.tabletSlots;
    const double need = want * GalleryHeaderPerformers.pitch;
    if (rest - gap >= need || rest - gap + 2 < need) return gap;
    return gap - 2;
  }
}

/// Actions and identity under the hero: rating and organized (prototype
/// action shelf; D208 Q3: no View images button, the cover opens the
/// viewer). Photographer / code, the performers and tags and every other detail are sections of the details
/// panel below (D83.7; O-F36 look pass: the image viewer's sheet).
class GalleryIdentity extends StatelessWidget {
  const GalleryIdentity({
    super.key,
    required this.detail,
    required this.actions,
    this.pausedMessage,
  });

  final GalleryDetail detail;
  final GalleryActions actions;
  final String? pausedMessage;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final GalleryCard c = detail.card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: StashTokens.space3,
          runSpacing: StashTokens.space2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SceneRatingInput(
              controlKey: const ValueKey<String>('gallery-rating'),
              rating100: c.rating100,
              onChanged: actions.rate,
              enabled: actions.writesEnabled,
            ),
            if (c.organized)
              MediaBadge(
                key: const ValueKey<String>('gallery-organized'),
                icon: Icons.check_circle_outline_rounded,
                label: l.sceneOrganized,
                tone: MediaBadgeTone.action,
                semanticLabel: l.sceneOrganized,
              ),
          ],
        ),
        if (pausedMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: Text(
              pausedMessage!,
              key: const ValueKey<String>('gallery-writes-paused'),
              style: (t.bodySmall ?? const TextStyle()).copyWith(
                color: p.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Photographer / code of a gallery (D83.7; the studio chip moved to the
/// header, D208 Q5 A): the identity
/// rows that collapse with the rest of the page details into the one-line
/// summary, shown again inside the expanded panel.
class GalleryMetaChips extends StatelessWidget {
  const GalleryMetaChips({
    super.key,
    required this.detail,
    required this.actions,
  });

  final GalleryDetail detail;
  final GalleryActions actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final GalleryCard c = detail.card;
    final List<Widget> meta = <Widget>[
      if ((c.photographer ?? '').isNotEmpty)
        _MetaText(
          key: const ValueKey<String>('gallery-photographer'),
          icon: Icons.photo_camera_outlined,
          text: c.photographer!,
          semanticLabel: '${l.imageFieldPhotographer}: ${c.photographer}',
        ),
      if ((c.code ?? '').isNotEmpty)
        _MetaText(
          icon: Icons.tag_rounded,
          text: c.code!,
          semanticLabel: '${l.sceneFieldCode}: ${c.code}',
        ),
    ];
    if (meta.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: StashTokens.space3),
      child: Wrap(
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: meta,
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({
    super.key,
    required this.icon,
    required this.text,
    required this.semanticLabel,
  });

  final IconData icon;
  final String text;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: StashTokens.chipHeight),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: StashTokens.iconXs, color: p.textMuted),
            const SizedBox(width: StashTokens.space1),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style:
                    (Theme.of(context).textTheme.labelMedium ??
                            const TextStyle())
                        .copyWith(color: p.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
