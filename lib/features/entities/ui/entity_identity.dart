import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../../app/session/image_providers.dart';
import '../../../data/media/session_images.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../domain/entity_detail.dart';
import 'entity_format.dart';
import 'entity_detail_layout.dart';
import '../../scene/ui/scene_rating.dart';

/// Favorite heart, rating stars, O-count and organized badge (prototype
/// `.action-shelf`). Markers get Play and Open scene instead.
class EntityActionRow extends StatelessWidget {
  const EntityActionRow({
    super.key,
    required this.detail,
    required this.actions,
    this.showFavorite = true,
    this.fitWidth = false,
  });

  final EntityDetail detail;
  final EntityDetailActions actions;

  /// Whether the heart leads the row (the channel header draws its own
  /// favorite button, D52.3).
  final bool showFavorite;

  /// One line that never wraps: the stars shrink to leave room for the
  /// counts (the performer header's narrow text column, D65).
  final bool fitWidth;

  /// Text scale from which [fitWidth] puts the counts under the stars.
  static const double largeTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final EntityDetail d = detail;
    if (d is MarkerEntity) {
      final SceneMarkerCard m = d.detail.card;
      return Wrap(
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        children: <Widget>[
          StashButton(
            key: const ValueKey<String>('marker-play'),
            label: l.entityMarkerPlay(EntityFormat.duration(m.seconds)),
            icon: Icons.play_arrow_rounded,
            variant: StashButtonVariant.filled,
            onPressed: () => actions.play(m.sceneId, m.seconds),
          ),
          StashButton(
            key: const ValueKey<String>('marker-open-scene'),
            label: l.entityOpenScene,
            icon: Icons.movie_outlined,
            variant: StashButtonVariant.outline,
            onPressed: () => actions.open(
              BrowseKind.scene,
              m.sceneId,
              d.detail.scene.displayTitle,
            ),
          ),
        ],
      );
    }
    final int oCount = switch (d) {
      PerformerEntity(:final PerformerDetail detail) => detail.card.oCounter,
      StudioEntity(:final StudioDetail detail) => detail.card.oCounter,
      GroupEntity(:final GroupDetail detail) => detail.card.oCounter,
      _ => 0,
    };
    final bool organized = d is StudioEntity && d.detail.card.organized;
    final bool? fav = showFavorite ? d.favorite : null;
    final bool hasRating = d.ratingEditable || d.rating100 != null;
    final Widget? rating = hasRating
        ? SceneRatingInput(
            controlKey: const ValueKey<String>('entity-rating'),
            rating100: d.rating100,
            onChanged: d.ratingEditable ? actions.rate : null,
            enabled: actions.writesEnabled,
          )
        : null;
    final Widget? oPill = oCount > 0
        ? Semantics(
            container: true,
            child: CountPill(
              key: const ValueKey<String>('entity-o-count'),
              icon: Icons.water_drop_outlined,
              label: EntityFormat.number(l, oCount),
              semanticLabel: l.sceneOCount(oCount),
            ),
          )
        : null;
    if (fitWidth && fav == null && !organized) {
      final Widget? stars = rating == null
          ? null
          : FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: rating,
            );
      // Large text: the counts grow, so they take their own line and the
      // stars keep most of their size.
      if (MediaQuery.textScalerOf(context).scale(1) > largeTextScale) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[?stars, ?oPill],
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (stars != null) Flexible(child: stars),
          if (rating != null && oPill != null)
            const SizedBox(width: StashTokens.space2),
          ?oPill,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (fav != null)
              LikeButton(
                key: const ValueKey<String>('entity-favorite'),
                liked: fav,
                semanticLabel: l.entityFavorite,
                size: StashTokens.iconMd,
                onChanged: actions.writesEnabled ? actions.setFavorite : null,
              ),
            ?rating,
            ?oPill,
            if (organized)
              MediaBadge(
                key: const ValueKey<String>('entity-organized'),
                icon: Icons.check_circle_outline_rounded,
                label: l.sceneOrganized,
                tone: MediaBadgeTone.action,
                semanticLabel: l.sceneOrganized,
              ),
          ],
        ),
      ],
    );
  }
}

/// A chip that opens an entity (parent studio, tag, sub-group, ...).
class EntityLinkChip extends StatelessWidget {
  const EntityLinkChip({
    super.key,
    required this.kind,
    required this.id,
    required this.name,
    required this.actions,
    this.label,
    this.semanticLabel,
  });

  final BrowseKind kind;
  final String id;
  final String name;
  final String? label;
  final String? semanticLabel;
  final EntityDetailActions actions;

  static IconData iconFor(BrowseKind kind) => switch (kind) {
    BrowseKind.performer => Icons.person_outline_rounded,
    BrowseKind.studio => Icons.business_outlined,
    BrowseKind.tag => Icons.sell_outlined,
    BrowseKind.group => Icons.movie_outlined,
    BrowseKind.gallery => Icons.photo_library_outlined,
    BrowseKind.image => Icons.image_outlined,
    BrowseKind.marker => Icons.bookmark_border_rounded,
    BrowseKind.scene => Icons.movie_outlined,
  };

  @override
  Widget build(BuildContext context) => ContextChip(
    key: ValueKey<String>('chip-${kind.segment}-$id'),
    label: label ?? name,
    icon: iconFor(kind),
    semanticLabel: semanticLabel ?? label ?? name,
    onTap: () => actions.open(kind, id, name),
  );
}

/// A labelled wrap of chips ("Parents", "Tags", ...).
class EntityChipGroup extends StatelessWidget {
  const EntityChipGroup({super.key, required this.label, required this.chips});

  final String label;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: StashTokens.space2),
      child: Wrap(
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            label,
            style: (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
                .copyWith(color: p.textMuted),
          ),
          ...chips,
        ],
      ),
    );
  }
}

/// Aliases, hierarchy and relation chips under the hero (prototype
/// `.metachips`). Markers: title, scene row and tags.
class EntityIdentity extends ConsumerWidget {
  const EntityIdentity({
    super.key,
    required this.detail,
    required this.actions,
  });

  final EntityDetail detail;
  final EntityDetailActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final TextStyle muted = (t.bodyMedium ?? const TextStyle()).copyWith(
      color: p.textMuted,
    );
    Widget chip(BrowseKind k, EntityRef r, {String? label}) => EntityLinkChip(
      kind: k,
      id: r.id,
      name: r.name,
      label: label,
      semanticLabel: l.entityOpenSemantic(
        BrowseStrings.kindOne(l, k),
        label ?? r.name,
      ),
      actions: actions,
    );
    Widget aliases(List<String> list) => list.isEmpty
        ? const SizedBox.shrink()
        : Text(
            l.entityAliases(list.join(', ')),
            key: const ValueKey<String>('entity-aliases'),
            style: muted,
          );

    final List<Widget> children = switch (detail) {
      PerformerEntity(:final PerformerDetail detail) => <Widget>[
        aliases(detail.aliases),
        EntityChipGroup(
          label: l.entityTags,
          chips: <Widget>[
            for (final EntityRef r in detail.card.tags) chip(BrowseKind.tag, r),
          ],
        ),
      ],
      StudioEntity(:final StudioDetail detail) => <Widget>[
        aliases(detail.aliases),
        EntityChipGroup(
          label: l.entityParentStudio,
          chips: <Widget>[
            if (detail.card.parent != null)
              chip(BrowseKind.studio, detail.card.parent!),
          ],
        ),
        EntityChipGroup(
          label: l.entityChildStudios,
          chips: <Widget>[
            for (final EntityRef r in detail.children)
              chip(BrowseKind.studio, r),
          ],
        ),
        EntityChipGroup(
          label: l.entityTags,
          chips: <Widget>[
            for (final EntityRef r in detail.card.tags) chip(BrowseKind.tag, r),
          ],
        ),
      ],
      TagEntity(:final TagDetail detail) => <Widget>[
        aliases(detail.aliases),
        EntityChipGroup(
          label: l.entityParentTags,
          chips: <Widget>[
            for (final EntityRef r in detail.parents) chip(BrowseKind.tag, r),
          ],
        ),
        EntityChipGroup(
          label: l.entityChildTags,
          chips: <Widget>[
            for (final EntityRef r in detail.children) chip(BrowseKind.tag, r),
          ],
        ),
      ],
      GroupEntity(:final GroupDetail detail) => <Widget>[
        if ((detail.card.aliases ?? '').trim().isNotEmpty)
          aliases(<String>[detail.card.aliases!.trim()]),
        EntityChipGroup(
          label: l.entityStudio,
          chips: <Widget>[
            if (detail.card.studio != null)
              chip(BrowseKind.studio, detail.card.studio!),
          ],
        ),
        EntityChipGroup(
          label: l.entityContainingGroups,
          chips: <Widget>[
            for (final GroupRelation g in detail.card.containingGroups)
              chip(BrowseKind.group, g.group, label: _withDescription(g)),
          ],
        ),
        EntityChipGroup(
          label: l.entitySubGroups,
          chips: <Widget>[
            for (final GroupRelation g in detail.subGroups)
              chip(BrowseKind.group, g.group, label: _withDescription(g)),
          ],
        ),
        EntityChipGroup(
          label: l.entityTags,
          chips: <Widget>[
            for (final EntityRef r in detail.card.tags) chip(BrowseKind.tag, r),
          ],
        ),
      ],
      MarkerEntity(:final SceneMarkerDetail detail) => <Widget>[
        Semantics(
          header: true,
          child: Text(
            detail.card.displayTitle,
            key: const ValueKey<String>('entity-title'),
            style: (t.headlineSmall ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: StashTokens.space1),
        Spoken(
          label: EntityFormat.markerTimeSpoken(l, detail.card),
          child: Text(EntityFormat.markerTime(l, detail.card), style: muted),
        ),
        const SizedBox(height: StashTokens.space3),
        _MarkerSceneRow(marker: detail, actions: actions),
        EntityChipGroup(
          label: l.entityPrimaryTag,
          chips: <Widget>[chip(BrowseKind.tag, detail.card.primaryTag)],
        ),
        EntityChipGroup(
          label: l.entityTags,
          chips: <Widget>[
            for (final EntityRef r in detail.card.tags) chip(BrowseKind.tag, r),
          ],
        ),
      ],
    };
    return Column(
      key: const ValueKey<String>('entity-identity'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  static String _withDescription(GroupRelation g) {
    final String desc = (g.description ?? '').trim();
    return desc.isEmpty ? g.group.name : '${g.group.name} · $desc';
  }
}

/// The marker's scene as a list row (prototype `buildMarker` "Parent
/// scene"). Like every scene card (O-F7) a tap plays the scene from its
/// resume point; long-press or the "⋮" menu opens its details.
class _MarkerSceneRow extends ConsumerWidget {
  const _MarkerSceneRow({required this.marker, required this.actions});

  final SceneMarkerDetail marker;
  final EntityDetailActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final SceneCard s = marker.scene;
    final String title = s.displayTitle.isEmpty
        ? l.sceneUntitled
        : s.displayTitle;
    void details() => actions.open(BrowseKind.scene, s.id, title);
    return MediaListRow(
      key: const ValueKey<String>('marker-scene'),
      title: title,
      subtitle: l.entityParentScene,
      placeholderSeed: 'scene-${s.id}',
      image: images?.provider(s.paths.screenshot),
      semanticLabel: title,
      trailing: <Widget>[
        StashIconButton(
          key: const ValueKey<String>('marker-scene-menu'),
          icon: Icons.more_vert_rounded,
          semanticLabel: l.sceneCardMenu(title),
          variant: StashIconButtonVariant.muted,
          small: true,
          onPressed: () => SceneCardActions.showMenu(
            context,
            ref,
            sceneId: s.id,
            title: title,
            onDetails: details,
            post: SceneCardActions.likePostOf(BrowseItem.fromScene(s)),
            rating100: s.rating100,
          ),
        ),
      ],
      onTap: () => actions.play(s.id, null),
      onLongPress: details,
    );
  }
}
