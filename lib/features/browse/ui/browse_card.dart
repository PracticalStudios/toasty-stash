import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show appRouterProvider;
import '../../../app/router/nav_intents.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../../app/session/image_providers.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart'
    show PerformerRef;
import '../../gallery/data/gallery_cover_choice.dart';
import '../../home/ui/item_open.dart' show ItemStack, itemDetailLocation;
import '../../gallery/data/gallery_cover_picker.dart' show GalleryCoverChoice;
import '../../settings/prefs/app_preferences.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/card_favorites.dart';
import '../thumbs/card_preview_scope.dart';
import '../thumbs/card_sprites.dart';
import 'browse_strings.dart';

/// Whether the studio image URL is Stash's generated default (no logo
/// uploaded); the web UI then shows the studio name instead.
bool isDefaultStudioImage(String? url) =>
    url == null || url.contains('default=true');

/// Count pills under a card (prototype `countsRow`), zero counts left out.
List<CountSpec> browseCounts(
  AppLocalizations l,
  BrowseItem i, {
  required bool showOrganized,
}) {
  CountSpec? c(int n, IconData icon, String semantic) => n > 0
      ? CountSpec(
          icon: icon,
          label: BrowseStrings.number(l, n),
          semanticLabel: semantic,
        )
      : null;
  final CountSpec? organized = showOrganized && i.organized
      ? CountSpec(
          icon: Icons.check_circle_outline_rounded,
          label: '',
          semanticLabel: l.browseOrganized,
        )
      : null;
  final CountSpec? o = c(
    i.oCounter,
    Icons.water_drop_outlined,
    l.browseOCount(i.oCounter),
  );
  final CountSpec? tags = c(
    i.tagCount,
    Icons.sell_outlined,
    l.browseTagsCount(i.tagCount),
  );
  final CountSpec? markers = c(
    i.markerCount,
    Icons.bookmark_border_rounded,
    l.browseMarkersCount(i.markerCount),
  );
  final CountSpec? performers = c(
    i.performerCount,
    Icons.person_outline_rounded,
    l.browsePerformersCount(i.performerCount),
  );
  final CountSpec? galleries = c(
    i.galleryCount,
    Icons.photo_library_outlined,
    l.browseGalleriesCount(i.galleryCount),
  );
  final CountSpec? images = c(
    i.imageCount,
    Icons.image_outlined,
    l.browseImagesCount(i.imageCount),
  );
  final CountSpec? groups = c(
    i.groupCount,
    Icons.movie_outlined,
    l.browseGroupsCount(i.groupCount),
  );
  final CountSpec? scenes = c(
    i.sceneCount,
    Icons.play_circle_outline_rounded,
    l.browseScenesCount(i.sceneCount),
  );
  final List<CountSpec?> all = switch (i.kind) {
    BrowseKind.scene => <CountSpec?>[
      organized,
      o,
      tags,
      markers,
      performers,
      galleries,
      groups,
    ],
    BrowseKind.image => const <CountSpec?>[],
    BrowseKind.gallery => <CountSpec?>[organized, tags, performers, scenes],
    BrowseKind.performer => <CountSpec?>[
      o,
      scenes,
      images,
      galleries,
      groups,
      tags,
    ],
    BrowseKind.studio => <CountSpec?>[
      scenes,
      images,
      galleries,
      performers,
      groups,
      tags,
    ],
    BrowseKind.tag => <CountSpec?>[
      scenes,
      markers,
      images,
      galleries,
      performers,
      groups,
    ],
    BrowseKind.group => <CountSpec?>[o, scenes, performers, tags],
    BrowseKind.marker => <CountSpec?>[tags],
  };
  return <CountSpec>[...all.nonNulls];
}

/// Grid card for a [BrowseItem] (D28.1 YouTube-style card): the Stash web
/// overlays on the thumbnail (studio name or logo, resolution and
/// duration, resume ribbon), the first performer's picture, the title,
/// and one line of up to two performer names, "+N" and the value of the
/// list's sort ([sortKey]). No rating on cards (D20). A scene card's
/// long-press and "⋮" menu come from the caller ([onLongPress],
/// [onMenu]; O-F7).
///
/// With [portrait] a gallery card is different (D83.10): a portrait 2:3
/// cover (cover crop); performer cards share the shape (D113.6) and studio
/// cards too, the logo whole on a dark plate (D114), with only the title and the image count under it,
/// and the same "⋮" menu. Since D97.1 every gallery card opts in — Home
/// rows, entity pages, search, For you and the hub; only the Browse wall
/// and list views keep their own shapes.
///
/// D97.1 cover choice: a landscape Stash cover is replaced by the
/// gallery's earliest portrait image among its first 8 (one small read,
/// session-cached, behind the thumbnail), unless there is none.
class BrowseItemCard extends ConsumerWidget {
  const BrowseItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onLongPress,
    this.onMenu,
    this.showOrganized,
    this.sortKey,
    this.value,
    this.semanticHint,
    this.selectionMode = false,
    this.selected = false,
    this.edgeToEdge = false,
    this.textInset = 0,
    this.portrait = false,
    this.standItem,
  });

  final BrowseItem item;
  final VoidCallback onTap;

  /// The item this slot showed before the list changed order; its cover as
  /// that card showed it (a gallery's picked cover, never a cover that was
  /// not on screen) is drawn under the new cover until it paints (see
  /// [MediaImage.standIn]).
  final BrowseItem? standItem;
  final VoidCallback? onLongPress;

  /// Opens the card's "⋮" menu; null shows no menu button.
  final VoidCallback? onMenu;

  /// See [StashMediaCard.edgeToEdge] and [StashMediaCard.textInset].
  final bool edgeToEdge;
  final double textInset;

  /// Portrait 2:3 cover (D83.10); the Browse gallery grid opts in. With it
  /// the card hides the performer circle and the sort value and shows only
  /// the title and the image count under the cover.
  final bool portrait;

  /// Selection mode (C10): a check mark shows, [selected] outlines it.
  final bool selectionMode;
  final bool selected;

  /// Marks an organized item on its thumbnail; null follows the "Organized
  /// badge" setting (off by default, D109 M4) wherever the card is used.
  final bool? showOrganized;

  /// The list's sort key: its value for the item ends the card's line.
  final String? sortKey;

  /// Replaces the sorted-by value at the end of the line (a group's scene
  /// number on the group's scene shelf).
  final String? value;
  final String? semanticHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final StashPalette p = StashPalette.of(context);
    final BrowseItem i = item;
    final bool organizedOn =
        showOrganized ??
        ref.watch(browsingPreferencesProvider).showOrganizedBadge;
    final bool hasOverlays =
        i.kind == BrowseKind.scene ||
        i.kind == BrowseKind.gallery ||
        i.kind == BrowseKind.image ||
        i.kind == BrowseKind.group;
    final String? logoUrl = isDefaultStudioImage(i.studioImageUrl)
        ? null
        : i.studioImageUrl;
    final double? progress = i.progress;
    // D83.10/D97.1: a portrait gallery card shows the title and the image
    // count under the cover (no performer circle).
    final bool portrait = this.portrait && i.kind.portraitCard;
    final bool galleryPortrait = portrait && i.kind == BrowseKind.gallery;
    // D97.1: a landscape cover gives way to a portrait image when one of
    // the gallery's first 8 is portrait (read lazily, cached for the
    // session); until then, and when there is none, the Stash cover stays.
    // D102.3: Stash's generated default (performers, studios, tags) is no
    // picture, so the card shows the name placeholder.
    String? coverUrl = isDefaultStudioImage(i.imageUrl) ? null : i.imageUrl;
    // The user never sees the cover switch to the pick: the pick is
    // resolved before the card is drawn (sources, cache), and a card that
    // still waits draws the loading placeholder, never the cover first.
    bool coverPending = false;
    bool pickShown = false;
    if (galleryPortrait) {
      final GalleryCoverPick? pick = GalleryCoverPick.maybeOf(i);
      if (pick != null) {
        final GalleryCoverChoice choice = ref.watch(
          galleryCoverChoiceProvider(pick),
        );
        coverPending = choice.pending;
        pickShown = choice.url != null && choice.url != i.imageUrl;
        coverUrl = coverPending ? null : choice.url ?? i.imageUrl;
      }
    }
    final BrowseItem? old = standItem;
    final String? standUrl = old == null
        ? null
        : _shownCoverUrl(ref, old, galleryPortrait);
    final List<CardPerson> people = galleryPortrait
        ? const <CardPerson>[]
        : <CardPerson>[
            for (final PerformerRef who in i.performers)
              CardPerson(
                name: who.name,
                // Avatars load after every thumbnail (bandwidth order).
                image: images?.provider(
                  who.imageUrl,
                  priority: ImageFetchPriority.background,
                ),
              ),
          ];
    final String? leadText = people.isEmpty
        ? BrowseStrings.cardLead(l, i)
        : null;
    String? end = galleryPortrait
        ? null
        : (value ?? BrowseStrings.sortValue(l, i, sortKey));
    if (end == null && people.isNotEmpty && i.kind == BrowseKind.gallery) {
      end = l.browseImagesCount(i.imageCount);
    }
    if (end == leadText) end = null;
    // D54 thumbnail players (scenes): sprite scrub and autoplay preview in
    // a Home or Browse list.
    final bool scene = i.kind == BrowseKind.scene;
    final Uri? vtt = scene && i.spriteVttUrl != null
        ? Uri.tryParse(i.spriteVttUrl!)
        : null;
    final String? clip = scene ? i.previewVideoUrl : null;
    final bool previews =
        clip != null &&
        clip.isNotEmpty &&
        CardPreviewScope.maybeOf(context) != null;
    return StashMediaCard(
      kind: i.kind.mediaKind,
      edgeToEdge: edgeToEdge,
      textInset: textInset,
      portrait: portrait,
      logoPlate: portrait && i.kind == BrowseKind.studio,
      title: i.title,
      placeholderSeed: '${i.kind.segment}-${i.id}',
      subtitle: leadText,
      people: people,
      sortValue: end,
      mediaBadge: organizedOn && i.organized
          ? Icon(
              Icons.check_circle_outline_rounded,
              key: const ValueKey<String>('card-organized'),
              size: StashTokens.iconXs,
              color: p.textPrimary,
              semanticLabel: l.browseOrganized,
              shadows: <Shadow>[
                Shadow(
                  color: p.mediaShadow,
                  blurRadius: StashTokens.mediaShadowBlur,
                ),
              ],
            )
          : null,
      image: coverPending ? null : images?.provider(coverUrl),
      imageBuilder: coverPending ? _pendingCover : null,
      standIn: standUrl == null ? null : images?.provider(standUrl),
      studioLabel: hasOverlays ? i.studioName : null,
      // D216: on a video card the studio name opens the studio (the same
      // route as the card menu's "Go to studio").
      onStudioTap:
          i.kind == BrowseKind.scene &&
              i.studioId != null &&
              i.studioName != null
          ? () => ref
                .read(navIntentsProvider)
                .push(
                  itemDetailLocation(
                    ItemStack.active(ref.read(appRouterProvider)),
                    BrowseKind.studio,
                    i.studioId!,
                    title: i.studioName ?? '',
                  ),
                )
          : null,
      studioLogo: hasOverlays
          ? images?.provider(logoUrl, priority: ImageFetchPriority.background)
          : null,
      resolutionLabel: i.kind == BrowseKind.scene
          ? BrowseStrings.resolution(i.shortSide)
          : null,
      durationLabel:
          (i.kind == BrowseKind.scene || i.kind == BrowseKind.marker) &&
              i.durationSeconds != null &&
              i.durationSeconds! > 0
          ? BrowseStrings.duration(i.durationSeconds!)
          : null,
      favorite: i.kind.hasFavorite ? _favorite(ref, i) : null,
      ribbon: progress == null
          ? null
          : MetadataRibbon(
              progress: progress,
              semanticLabel: l.browseRange(
                BrowseStrings.duration(i.resumeSeconds!),
                BrowseStrings.duration(i.durationSeconds!),
              ),
            ),
      selectionMode: selectionMode,
      selected: selected,
      onTap: pickShown
          ? () {
              // The viewer opens at the gallery's first image, not at the
              // pick: the card's picture must not stand in under it.
              TappedThumbnail.forgetImage();
              onTap();
            }
          : onTap,
      onLongPress: onLongPress,
      onMenu: onMenu,
      menuSemanticLabel: onMenu == null ? null : l.sceneCardMenu(i.title),
      semanticHint: semanticHint,
      scrub: vtt == null || !vtt.hasScheme
          ? null
          : CardScrub(
              load: () async => ref.read(cardSpritesProvider)?.frames(vtt),
              timeLabel: (Duration d) =>
                  BrowseStrings.duration(d.inMilliseconds / 1000),
              duration: (i.durationSeconds ?? 0) > 0
                  ? Duration(milliseconds: (i.durationSeconds! * 1000).round())
                  : null,
            ),
      mediaLayer: previews ? CardPreviewLayer(id: i.id, url: clip) : null,
    );
  }
}

/// The cover URL a portrait gallery card of [old] showed: its picked cover
/// when the pick had resolved, else the Stash cover. Null while the pick
/// was still pending (the card showed the loading placeholder, so there is
/// no picture to stand in with). Read, never watched: no lookup is started.
String? _shownCoverUrl(WidgetRef ref, BrowseItem old, bool galleryPortrait) {
  if (galleryPortrait) {
    final GalleryCoverPick? pick = GalleryCoverPick.maybeOf(old);
    if (pick != null) {
      // peek, not the choice provider: that one starts the lookup.
      final GalleryCoverChoice? choice = ref
          .read(galleryCoverPickerProvider)
          ?.peek(pick);
      if (choice == null) return old.imageUrl;
      return choice.pending ? null : choice.url ?? old.imageUrl;
    }
  }
  return old.imageUrl;
}

/// List-view row for a [BrowseItem] (prototype `.listrow`). No rating
/// (D20). A scene row's long-press and "⋮" menu come from the caller
/// ([onLongPress], [onMenu]; O-F7).
class BrowseItemRow extends ConsumerWidget {
  const BrowseItemRow({
    super.key,
    required this.item,
    required this.onTap,
    this.onLongPress,
    this.onMenu,
    this.selected = false,
    this.selectionMode = false,
    this.standUrl,
  });

  final BrowseItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// See [BrowseItemCard.standItem].
  final String? standUrl;

  /// Opens the row's "⋮" menu; null shows no menu button.
  final VoidCallback? onMenu;
  final bool selected;

  /// Selection mode (C10): [selected] is the item's check mark.
  final bool selectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final BrowseItem i = item;
    final List<String> meta = <String>[
      ?BrowseStrings.resolution(i.shortSide),
      if (i.date != null && i.kind != BrowseKind.image) i.date!,
      if (i.durationSeconds != null && i.durationSeconds! > 0)
        BrowseStrings.duration(i.durationSeconds!),
      if (i.tagCount > 0) l.browseTagsCount(i.tagCount),
      if (i.markerCount > 0 && i.kind == BrowseKind.scene)
        l.browseMarkersCount(i.markerCount),
    ];
    final double? progress = i.progress;
    final StashPalette p = StashPalette.of(context);
    return MediaListRow(
      title: i.title,
      placeholderSeed: '${i.kind.segment}-${i.id}',
      subtitle: BrowseStrings.subtitle(l, i),
      meta: meta.isEmpty ? null : meta.join(' · '),
      image: images?.provider(i.imageUrl),
      standIn: standUrl == null ? null : images?.provider(standUrl),
      selected: selected,
      selectionMode: selectionMode,
      ribbon: progress == null
          ? null
          : MetadataRibbon(
              progress: progress,
              semanticLabel: l.browseRange(
                BrowseStrings.duration(i.resumeSeconds!),
                BrowseStrings.duration(i.durationSeconds!),
              ),
            ),
      trailing: <Widget>[
        if (i.organized)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: StashTokens.space2,
            ),
            child: Semantics(
              label: l.browseOrganized,
              child: Icon(
                Icons.check_circle_outline_rounded,
                size: StashTokens.iconXs,
                color: p.textMuted,
              ),
            ),
          ),
        if (i.kind.hasFavorite && _favorite(ref, i))
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: StashTokens.space2,
            ),
            child: Semantics(
              label: l.browseFavorite,
              child: Icon(
                Icons.favorite_rounded,
                size: StashTokens.iconXs,
                color: p.like,
              ),
            ),
          ),
        if (onMenu != null)
          StashIconButton(
            key: const ValueKey<String>('media-row-menu'),
            icon: Icons.more_vert_rounded,
            semanticLabel: l.sceneCardMenu(i.title),
            variant: StashIconButtonVariant.muted,
            small: true,
            onPressed: onMenu,
          ),
      ],
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

/// One row of the Tags list (D102.1 A): the name, "N scenes" and the
/// parent tag; a small picture sits at the trailing edge ONLY for a tag
/// that really has one ([isDefaultStudioImage] false), so no slot is
/// reserved for the 100k tags without a picture. One shared pressable
/// row, no per-row query.
class BrowseItemTagRow extends ConsumerWidget {
  const BrowseItemTagRow({
    super.key,
    required this.item,
    required this.onTap,
    this.onLongPress,
    this.onMenu,
    this.selected = false,
    this.selectionMode = false,
  });

  final BrowseItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMenu;
  final bool selected;
  final bool selectionMode;

  /// Picture slot size (mock `tagRow` 48 dp).
  static const double pictureSize = 48;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final BrowseItem i = item;
    final String? url = isDefaultStudioImage(i.imageUrl) ? null : i.imageUrl;
    final String meta = <String>[
      l.browseScenesCount(i.sceneCount),
      if ((i.subtitle ?? '').isNotEmpty) l.entityParentOf(i.subtitle!),
    ].join(' · ');
    final Widget row = Container(
      constraints: const BoxConstraints(minHeight: StashTokens.minTouchTarget),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space2,
      ),
      decoration: BoxDecoration(
        color: selected ? p.actionSoft : Colors.transparent,
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      foregroundDecoration: selected
          ? BoxDecoration(border: Border.all(color: p.action))
          : null,
      child: Row(
        children: <Widget>[
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    i.title,
                    key: const ValueKey<String>('tag-row-name'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: texts.titleSmall,
                  ),
                  const SizedBox(height: StashTokens.space1),
                  Text(
                    meta,
                    key: const ValueKey<String>('tag-row-meta'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (texts.labelSmall ?? const TextStyle()).copyWith(
                      color: p.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (url != null) ...<Widget>[
            const SizedBox(width: StashTokens.space3),
            ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.space2),
              ),
              child: SizedBox.square(
                dimension: pictureSize,
                child: MediaImage(
                  image: images?.provider(url),
                  placeholderSeed: 'tag-${i.id}',
                  placeholderLabel: i.title,
                ),
              ),
            ),
          ],
          if (onMenu != null)
            StashIconButton(
              key: const ValueKey<String>('tag-row-menu'),
              icon: Icons.more_vert_rounded,
              semanticLabel: l.sceneCardMenu(i.title),
              variant: StashIconButtonVariant.muted,
              small: true,
              onPressed: onMenu,
            ),
          if (selectionMode)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: StashTokens.space2,
              ),
              child: Container(
                width: StashTokens.selectionMark,
                height: StashTokens.selectionMark,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? p.action : p.fillStrong,
                  border: Border.all(
                    color: selected ? p.action : p.outline,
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
              ),
            ),
        ],
      ),
    );
    return StashPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: i.title,
      semanticValue: meta,
      selected: selectionMode || selected ? selected : null,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: BorderRadius.zero,
      child: row,
    );
  }
}

/// Grid delegate for a gallery grid (D97.1): portrait 2:3 covers, 2 per
/// row on phones and [MediaGridLayout.gallery]'s columns on tablets, rows
/// sized from [MediaCardMetrics] at the current text scale (cards never
/// overflow at 200%).
SliverGridDelegate galleryGridDelegate(
  BuildContext context, {
  required double width,
  bool hasMenu = false,
  double spacing = StashTokens.cardGap,
  double rowSpacing = StashTokens.gridRowGap,
}) {
  final MediaGridLayout layout = MediaGridLayout.galleryOf(
    context,
    gridWidth: width,
    gap: spacing,
  );
  final double extent = MediaCardMetrics.cardSize(
    context,
    layout.cardWidth,
    hasMenu: hasMenu,
    portrait: true,
  ).height;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: layout.columns,
    mainAxisExtent: extent,
    crossAxisSpacing: spacing,
    mainAxisSpacing: rowSpacing,
  );
}

/// [i]'s favorite flag, a card menu's change of this run first (D72.2).
bool _favorite(WidgetRef ref, BrowseItem i) =>
    ref.watch(
      cardFavoritesProvider.select(
        (Map<String, bool> m) => m[cardFavoriteKey(i)],
      ),
    ) ??
    i.favorite;

/// The loading look of a gallery card that waits for its D97.1 pick: the
/// static placeholder fill (no name text; D172 Q1: breathing only after a
/// second of waiting, and the wait is capped well below that).
Widget _pendingCover(BuildContext context, MediaDecodeSize size) =>
    const MediaPlaceholder(
      key: ValueKey<String>('gallery-cover-pending'),
      breathing: false,
    );
