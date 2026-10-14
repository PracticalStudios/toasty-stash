import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../../data/media/session_images.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/card_favorites.dart';
import '../../browse/ui/card_menu_kinds.dart';
import '../../browse/ui/gallery_card_actions.dart';
import '../../edit/data/edit_source.dart' show EditPick;
import '../../edit/ui/item_tag_actions.dart';
import 'scene_format.dart';
import 'scene_sections.dart';
import 'scene_detail_layout.dart';

/// Card for one related entity in a shelf or grid.
class SceneRelationCard extends ConsumerWidget {
  const SceneRelationCard({
    super.key,
    required this.kind,
    required this.id,
    required this.name,
    required this.onTap,
    this.onLongPress,
    this.onMenu,
    this.imageUrl,
    this.subtitle,
    this.favorite,
  });

  final BrowseKind kind;
  final String id;
  final String name;
  final String? imageUrl;
  final String? subtitle;
  final bool? favorite;
  final VoidCallback onTap;

  /// A gallery's page (O-F24: its tap opens the images instead).
  final VoidCallback? onLongPress;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    // N7: the heart follows the shared favorite source (D72.2), like every
    // Browse/Home card, not only the scene load's value.
    final bool? heart = kind.hasFavorite
        ? cardFavoriteOf(
            ref.watch(cardFavoritesProvider),
            BrowseItem(
              id: id,
              kind: kind,
              title: name,
              favorite: favorite ?? false,
            ),
          )
        : favorite;
    return StashMediaCard(
      kind: kind.mediaKind,
      title: name,
      subtitle: subtitle,
      placeholderSeed: '${kind.segment}-$id',
      image: images?.provider(imageUrl),
      favorite: heart,
      semanticHint: kind == BrowseKind.gallery
          ? l.galleryCardOpenHint
          : l.sceneOpenHint,
      onTap: onTap,
      onLongPress: onLongPress,
      onMenu: onMenu,
      menuSemanticLabel: onMenu == null ? null : l.sceneCardMenu(name),
    );
  }
}

/// One related-entity item (performer, tag, group, gallery).
class SceneRelation {
  const SceneRelation({
    required this.kind,
    required this.id,
    required this.name,
    this.imageUrl,
    this.subtitle,
    this.favorite,
  });

  final BrowseKind kind;
  final String id;
  final String name;
  final String? imageUrl;
  final String? subtitle;
  final bool? favorite;

  static List<SceneRelation> performers(SceneDetail d) => <SceneRelation>[
    for (final PerformerRef p in d.card.performers)
      SceneRelation(
        kind: BrowseKind.performer,
        id: p.id,
        name: p.name,
        imageUrl: p.imageUrl,
        subtitle: (p.disambiguation ?? '').isEmpty ? null : p.disambiguation,
        favorite: p.favorite,
      ),
  ];

  static List<SceneRelation> tags(SceneDetail d) => <SceneRelation>[
    for (final EntityRef t in d.card.tags)
      SceneRelation(kind: BrowseKind.tag, id: t.id, name: t.name),
  ];

  /// The scene's groups; [hide] holds the playlist group ids (D104 8:
  /// playlists are not groups).
  static List<SceneRelation> groups(
    AppLocalizations l,
    SceneDetail d, {
    Set<String> hide = const <String>{},
  }) => <SceneRelation>[
    for (final SceneGroupLink g in d.card.groups)
      if (!hide.contains(g.group.id))
        SceneRelation(
          kind: BrowseKind.group,
          id: g.group.id,
          name: g.group.name,
          imageUrl: g.group.imageUrl,
          subtitle: g.sceneIndex == null
              ? null
              : l.sceneGroupIndex(g.sceneIndex!),
        ),
  ];

  static List<SceneRelation> galleries(SceneDetail d) => <SceneRelation>[
    for (final EntityRef g in d.galleries)
      SceneRelation(
        kind: BrowseKind.gallery,
        id: g.id,
        name: g.name,
        imageUrl: g.imageUrl,
      ),
  ];
}

/// A scene's tags as a wrapping row of [StashChip]s (owner D98.3: a tag
/// shown as an attribute of another item is always a chip, never a
/// thumbnail card). Each opens its tag page; nothing when there are none
/// and the scene cannot be tagged.
class SceneTagSection extends ConsumerWidget {
  const SceneTagSection({
    super.key,
    required this.items,
    required this.actions,
    this.sceneId,
    this.gutter = StashTokens.gutterCompact,
  });

  final List<SceneRelation> items;
  final SceneDetailActions actions;
  final double gutter;

  /// The scene the tags belong to: with it (and a server) the section ends
  /// in the "+ Add tag" chip and a tag chip's long press offers Remove
  /// (D93 1 C / 4 D).
  final String? sceneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String? id = sceneId;
    final bool editable = id != null && id.isNotEmpty && canEditTags(ref);
    if (items.isEmpty && !editable) return const SizedBox.shrink();
    return SceneSection(
      key: const ValueKey<String>('scene-tags-section'),
      title: l.sceneSectionTags,
      countLabel: items.isEmpty ? null : SceneFormat.number(l, items.length),
      gutter: gutter,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        children: <Widget>[
          for (final SceneRelation r in items)
            _tagChip(r, editable ? id : null),
          if (editable)
            AddTagChip(
              key: const ValueKey<String>('scene-add-tag'),
              kind: EditEntity.scene,
              id: id,
            ),
        ],
      ),
    );
  }

  Widget _tagChip(SceneRelation r, String? sceneId) {
    final Widget chip = StashChip(
      key: ValueKey<String>('scene-tag-${r.id}'),
      label: r.name,
      icon: Icons.sell_outlined,
      onSelected: (bool _) => actions.open(r.kind, r.id, r.name),
    );
    if (sceneId == null) return chip;
    return TagChipHold(
      kind: EditEntity.scene,
      id: sceneId,
      tag: EditPick(r.id, r.name),
      onOpen: () => actions.open(r.kind, r.id, r.name),
      child: chip,
    );
  }
}

/// A related card. A gallery opens its images in the viewer at image 1;
/// its page is on long-press or "⋮" → Details (O-F24). Others open their
/// page.
Widget _relationCard(
  BuildContext context,
  SceneRelation r,
  SceneDetailActions actions,
) {
  void details() => actions.open(r.kind, r.id, r.name);
  final bool gallery = r.kind == BrowseKind.gallery;
  final bool entityMenu = !gallery && r.kind.hasFavorite;
  return SceneRelationCard(
    key: ValueKey<String>('scene-${r.kind.segment}-${r.id}'),
    kind: r.kind,
    id: r.id,
    name: r.name,
    imageUrl: r.imageUrl,
    subtitle: r.subtitle,
    favorite: r.favorite,
    onTap: gallery ? () => GalleryCardActions.open(context, r.id) : details,
    onLongPress: gallery ? details : null,
    onMenu: gallery
        ? () => unawaited(
            GalleryCardActions.showMenu(
              context,
              title: r.name,
              onDetails: details,
              galleryId: r.id,
            ),
          )
        : entityMenu
        ? () => unawaited(
            showEntityCardMenu(
              context,
              item: BrowseItem(
                id: r.id,
                kind: r.kind,
                title: r.name,
                favorite: r.favorite ?? false,
              ),
              onDetails: details,
            ),
          )
        : null,
  );
}

/// Horizontal shelf of related entities with a header and count.
class SceneRelationShelf extends StatelessWidget {
  const SceneRelationShelf({
    super.key,
    required this.title,
    required this.items,
    required this.actions,
    required this.mediaKind,
  });

  final String title;
  final List<SceneRelation> items;
  final SceneDetailActions actions;
  final MediaKind mediaKind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    if (items.isEmpty) return const SizedBox.shrink();
    // Own storage key: without it every shelf would share (and restore)
    // the page list's scroll offset.
    return KeyedSubtree(
      key: PageStorageKey<String>('scene-shelf-${mediaKind.name}'),
      child: ShelfRow(
        header: SectionHeader(
          title: title,
          countLabel: SceneFormat.number(l, items.length),
        ),
        kind: mediaKind,
        itemCount: items.length,
        // Scene, gallery, performer and tag cards carry the "⋮" button
        // (O-F7, O-F24, D72.2); its 48 dp target counts toward the slot.
        hasMenu: items.any((SceneRelation r) => cardHasMenu(r.kind)),
        itemBuilder: (BuildContext c, int i) =>
            _relationCard(c, items[i], actions),
      ),
    );
  }
}

/// Grid of related entities (tablet Galleries / Groups tabs), or an empty
/// block. Columns follow the D28 grid table ([MediaGridLayout]).
class SceneRelationGrid extends StatelessWidget {
  const SceneRelationGrid({
    super.key,
    required this.items,
    required this.actions,
    required this.mediaKind,
    required this.emptyTitle,
  });

  final List<SceneRelation> items;
  final SceneDetailActions actions;
  final MediaKind mediaKind;
  final String emptyTitle;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return StateBlock(
        kind: StateBlockKind.empty,
        title: emptyTitle,
        compact: true,
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) => CustomScrollView(
        key: PageStorageKey<String>('scene-grid-${mediaKind.name}'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        slivers: <Widget>[
          // D130 Q2 B: one column fits each card to its text.
          mediaCardSliver(
            gridDelegate: mediaGridDelegate(context, width: c.maxWidth),
            itemCount: items.length,
            itemBuilder: (BuildContext c, int i) =>
                _relationCard(c, items[i], actions),
          ),
        ],
      ),
    );
  }
}
