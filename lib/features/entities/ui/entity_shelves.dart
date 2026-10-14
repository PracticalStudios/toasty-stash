import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_card.dart';
import '../../browse/ui/card_menu_kinds.dart';
import '../../browse/ui/gallery_card_actions.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../../connection/auth_recovery.dart';
import '../../foryou/ui/foryou_card_feedback.dart';
import '../../gallery/ui/gallery_shelf.dart';
import '../../home/ui/item_open.dart' show openPerformer;
import '../data/entity_detail_source.dart';
import '../domain/entity_related.dart';
import '../state/entity_detail_controller.dart';
import 'entity_format.dart';
import 'entity_detail_layout.dart';

/// Section title for a related shelf.
String relatedSectionTitle(AppLocalizations l, RelatedSection s) => switch (s) {
  RelatedSection.scenes => l.browseKindScenes,
  RelatedSection.galleries => l.browseKindGalleries,
  RelatedSection.images => l.browseKindImages,
  RelatedSection.performers => l.browseKindPerformers,
  RelatedSection.appearsWith => l.entityAppearsWith,
  RelatedSection.studios => l.browseKindStudios,
  RelatedSection.childStudios => l.entityChildStudios,
  RelatedSection.subTags => l.entityChildTags,
  RelatedSection.groups => l.browseKindGroups,
  RelatedSection.subGroups => l.entitySubGroups,
  RelatedSection.containingGroups => l.entityContainingGroups,
  RelatedSection.markers => l.browseKindMarkers,
  RelatedSection.sceneMarkers => l.entityMoreFromScene,
};

/// D66.1: a scene card's small performer circle opens that performer's
/// page, like Home; the rest of the card keeps its own tap.
Widget _performerCircle(
  WidgetRef ref,
  AppLocalizations l,
  BrowseItem item,
  Widget card,
) {
  if (item.performers.isEmpty) return card;
  final who = item.performers.first;
  return CardPerformerTap(
    onTap: () => openPerformer(ref, who.id, who.name),
    semanticLabel: l.openPerformerSemantic(who.name),
    child: card,
  );
}

/// Card for one related item: the Browse card (same overlays, D18; same
/// anatomy, D28.1) with the shelf's sort value ([sortKey]) at the end of
/// its line, or the scene's index in the group on a group's scenes.
/// Scene and gallery cards get a long-press and a "⋮" menu from the
/// shelf (O-F7, O-F24).
class EntityRelatedCard extends StatelessWidget {
  const EntityRelatedCard({
    super.key,
    required this.related,
    required this.onTap,
    this.onLongPress,
    this.onMenu,
    this.sortKey,
  });

  final RelatedItem related;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMenu;

  /// The shelf's sort key.
  final String? sortKey;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final int? index = related.groupIndex;
    return BrowseItemCard(
      item: related.item,
      // D97.1: the portrait 2:3 gallery card is the gallery card everywhere.
      portrait: related.item.kind == BrowseKind.gallery,
      sortKey: sortKey,
      value: index == null ? null : l.sceneGroupIndex(index),
      onTap: onTap,
      onLongPress: onLongPress,
      onMenu: onMenu,
      semanticHint: onMenu == null
          ? l.sceneOpenHint
          : related.item.kind == BrowseKind.gallery
          ? l.galleryCardOpenHint
          : l.sceneCardPlayHint,
    );
  }
}

/// One related shelf (prototype `carousel`): header with the total and
/// "See all", the first items, and a "See all" end tile when more exist.
/// Hidden when nothing matches.
///
/// Marker shelves (D26.3) sit behind one compact "Markers (N)" row: the
/// cards show only while [open]; nothing is shown or reserved while the
/// shelf loads or when there are no markers.
class EntityRelatedShelf extends ConsumerWidget {
  const EntityRelatedShelf({
    super.key,
    required this.spec,
    required this.actions,
    this.open = false,
    this.onToggle,
  });

  final RelatedSpec spec;
  final EntityDetailActions actions;

  /// Marker shelves: whether the cards are shown under the compact row.
  final bool open;

  /// Marker shelves: opens or closes the cards.
  final VoidCallback? onToggle;

  /// Whether this shelf is a marker list kept behind a compact row.
  bool get collapsible => spec.kind == BrowseKind.marker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // D182 Q2 A: the loading, failed and loaded shelf crossfade; opening or
    // closing a marker shelf is not a state swap.
    return StashStateSwap(
      phase: switch (ref.watch(entityRelatedProvider(spec)).value) {
        null => 'loading',
        Err<RelatedPage>() => 'error',
        Ok<RelatedPage>() => 'content',
      },
      child: _shelfFor(context, ref),
    );
  }

  Widget _shelfFor(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<Result<RelatedPage>> v = ref.watch(
      entityRelatedProvider(spec),
    );
    final String title = relatedSectionTitle(l, spec.section);
    final MediaKind kind = spec.kind.mediaKind;
    // Scene, gallery, performer, studio and tag cards carry the "⋮" button
    // (O-F7, O-F24, D72.2); its 48 dp target counts toward the slot height.
    final bool menuShelf = cardHasMenu(spec.kind);
    // D97.1: a gallery shelf is portrait 2:3 cards, whose slot is taller
    // than ShelfRow's 16:9 one, so it uses [GalleryShelf].
    final bool galleryShelf = spec.kind == BrowseKind.gallery;
    Widget shelf({
      required Key key,
      required Widget header,
      required int itemCount,
      required IndexedWidgetBuilder itemBuilder,
      bool loading = false,
      String? loadingSemanticLabel,
      Widget? error,
      Widget? seeMore,
    }) => galleryShelf
        ? GalleryShelf(
            key: key,
            header: header,
            itemCount: itemCount,
            itemBuilder: itemBuilder,
            hasMenu: menuShelf,
            loading: loading,
            loadingSemanticLabel: loadingSemanticLabel,
            error: error,
            seeMore: seeMore,
          )
        : ShelfRow(
            key: key,
            header: header,
            kind: kind,
            itemCount: itemCount,
            itemBuilder: itemBuilder,
            hasMenu: menuShelf,
            loading: loading,
            loadingSemanticLabel: loadingSemanticLabel,
            error: error,
            seeMore: seeMore,
          );
    final String id = 'related-${spec.section.name}';
    final Result<RelatedPage>? r = v.value;
    if (r == null) {
      if (collapsible) return const SizedBox.shrink();
      return shelf(
        key: ValueKey<String>('$id-loading'),
        header: SectionHeader(title: title),
        itemCount: 0,
        itemBuilder: (_, _) => const SizedBox.shrink(),
        loading: true,
        loadingSemanticLabel: l.entityLoadingSection(title),
      );
    }
    switch (r) {
      case Err<RelatedPage>(:final Failure failure):
        return shelf(
          key: ValueKey<String>('$id-error'),
          header: SectionHeader(title: title),
          itemCount: 0,
          itemBuilder: (_, _) => const SizedBox.shrink(),
          error: isAuthRecoveryFailure(failure)
              ? AuthRecoveryBlock(failure: failure, compact: true)
              : StateBlock(
                  kind: StateBlockKind.error,
                  title: l.entitySectionFailed(title),
                  actionLabel: l.browseRetry,
                  onAction: () => ref.invalidate(entityRelatedProvider(spec)),
                  compact: true,
                ),
        );
      case Ok<RelatedPage>(:final RelatedPage value):
        if (value.items.isEmpty) return const SizedBox.shrink();
        final int more = value.count - value.items.length;
        void seeAll() => actions.openList(spec.query);
        final String count = EntityFormat.number(l, value.count);
        // D102.4 A: child tags are chips (tags are chips everywhere,
        // D98.3); sub-studios stay tiles through the card shelf below.
        if (spec.section == RelatedSection.subTags) {
          return _SubTagsShelf(
            key: ValueKey<String>(id),
            title: title,
            countLabel: count,
            items: value.items,
            more: more,
            onOpen: (BrowseItem item) =>
                actions.open(item.kind, item.id, item.title),
            onSeeAll: seeAll,
          );
        }
        if (collapsible && !open) {
          return SectionHeader(
            key: ValueKey<String>('$id-toggle'),
            title: title,
            countLabel: count,
            expanded: false,
            onTap: onToggle,
          );
        }
        return KeyedSubtree(
          key: PageStorageKey<String>('entity-shelf-${spec.section.name}'),
          child: shelf(
            key: ValueKey<String>(id),
            header: SectionHeader(
              key: collapsible ? ValueKey<String>('$id-toggle') : null,
              title: title,
              countLabel: count,
              expanded: collapsible ? true : null,
              onTap: collapsible ? onToggle : null,
              trailing: StashButton(
                key: ValueKey<String>('$id-see-all'),
                label: l.entitySeeAll,
                semanticLabel: l.entitySeeAllSemantic(title),
                variant: StashButtonVariant.text,
                size: StashButtonSize.small,
                onPressed: seeAll,
              ),
            ),
            itemCount: value.items.length,
            itemBuilder: (BuildContext c, int i) {
              final RelatedItem it = value.items[i];
              final BrowseItem item = it.item;
              void details() {
                final void Function(RelatedSpec, int, int, BrowseItem)? open =
                    actions.openSceneInList;
                if (open != null && item.kind == BrowseKind.scene) {
                  open(spec, i, value.count, item);
                } else {
                  actions.open(item.kind, item.id, item.title);
                }
              }

              final bool scene = item.kind == BrowseKind.scene;
              final bool gallery = item.kind == BrowseKind.gallery;
              final Widget card = EntityRelatedCard(
                key: ValueKey<String>('$id-${item.id}'),
                related: it,
                sortKey: spec.query.sort.key,
                onTap: () {
                  final void Function(RelatedSpec, int, int, BrowseItem)? play =
                      actions.playSceneInList;
                  if (gallery) {
                    // O-F24: a gallery opens its images in the viewer.
                    GalleryCardActions.open(c, item.id);
                  } else if (!scene) {
                    actions.open(item.kind, item.id, item.title);
                  } else if (play != null) {
                    play(spec, i, value.count, item);
                  } else {
                    details();
                  }
                },
                onLongPress: scene || gallery ? details : null,
                onMenu: scene
                    ? () => SceneCardActions.showMenu(
                        c,
                        ref,
                        sceneId: item.id,
                        title: item.title,
                        onDetails: details,
                        post: SceneCardActions.likePostOf(item),
                        rating100: item.rating100,
                      )
                    : gallery
                    ? () => GalleryCardActions.showMenu(
                        c,
                        title: item.title,
                        onDetails: details,
                        likePost: GalleryCardActions.likePostOf(item),
                      )
                    : item.kind.hasFavorite
                    ? () =>
                          showEntityCardMenu(c, item: item, onDetails: details)
                    : null,
              );
              return ForYouFoldable(
                key: ValueKey<String>('$id-fold-${item.id}'),
                itemKey: forYouFoldKeyOf(item.kind.name, item.id),
                child: _performerCircle(ref, l, item, card),
              );
            },
            seeMore: more > 0
                ? SeeMoreTile(
                    key: ValueKey<String>('$id-more'),
                    label: l.entitySeeAll,
                    sublabel: l.entityMoreCount(more),
                    onTap: seeAll,
                  )
                : null,
          ),
        );
    }
  }
}

/// The "Sub-tags" (child tags) shelf as a chip cloud (D102.4 A): up to
/// [relatedShelfSize] chips, each the tag's name and scene count; when the
/// tag has more children, a "+N more" chip opens the full list.
class _SubTagsShelf extends StatelessWidget {
  const _SubTagsShelf({
    super.key,
    required this.title,
    required this.countLabel,
    required this.items,
    required this.more,
    required this.onOpen,
    required this.onSeeAll,
  });

  final String title;
  final String countLabel;
  final List<RelatedItem> items;
  final int more;
  final void Function(BrowseItem item) onOpen;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double gutter = c.maxWidth < StashTokens.roomyContentWidth
            ? StashTokens.gutterCompact
            : StashTokens.gutterRoomy;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SectionHeader(
              title: title,
              countLabel: countLabel,
              trailing: StashButton(
                label: l.entitySeeAll,
                semanticLabel: l.entitySeeAllSemantic(title),
                variant: StashButtonVariant.text,
                size: StashButtonSize.small,
                onPressed: onSeeAll,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                0,
                gutter,
                StashTokens.space2,
              ),
              child: Wrap(
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  for (final RelatedItem it in items)
                    StashChip(
                      key: ValueKey<String>('sub-tag-${it.item.id}'),
                      label:
                          '${it.item.title} · '
                          '${EntityFormat.number(l, it.item.sceneCount)}',
                      small: true,
                      onSelected: (_) => onOpen(it.item),
                    ),
                  if (more > 0)
                    StashChip(
                      key: const ValueKey<String>('sub-tags-more'),
                      label: l.entityMoreCount(more),
                      small: true,
                      onSelected: (_) => onSeeAll(),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
