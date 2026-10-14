import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/data/browse_play_list.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_card.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../../edit/data/edit_source.dart' show EditPick;
import '../../edit/ui/item_tag_actions.dart';
import '../../home/ui/item_open.dart' show openPerformer;
import '../../scene/ui/scene_facts.dart';
import '../../scene/ui/scene_format.dart';
import 'gallery_parts.dart';

/// The details panel's section header (O-F36 look pass: the image
/// viewer's details sheet, D40 / player Details): a 14 dp w600 title
/// announced as a heading with an optional muted count, inside the
/// page's gutter. Set [open] and [onToggle] to make it the disclosure
/// button of a collapsible section (the More section).
class GalleryInfoHeader extends StatelessWidget {
  const GalleryInfoHeader({
    super.key,
    required this.title,
    required this.gutter,
    this.countLabel,
    this.open,
    this.onToggle,
  });

  final String title;
  final String? countLabel;
  final double gutter;

  /// Null: a plain heading; otherwise the section's open state (and the
  /// tap that toggles it).
  final bool? open;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final Widget label = Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: title,
            style: (t.titleSmall ?? const TextStyle()).copyWith(
              color: p.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (countLabel != null) ...<InlineSpan>[
            const WidgetSpan(child: SizedBox(width: StashTokens.space2)),
            TextSpan(
              text: countLabel,
              style: (t.labelMedium ?? const TextStyle()).copyWith(
                color: p.textMuted,
              ),
            ),
          ],
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    Widget head = Row(
      children: <Widget>[
        Expanded(child: label),
        if (open != null)
          AnimatedRotation(
            turns: open! ? 0.5 : 0,
            duration: StashMotion.of(context, StashTokens.durChevron),
            curve: StashTokens.easeSheet,
            child: Icon(
              Icons.expand_more_rounded,
              size: StashTokens.iconSm,
              color: p.textMuted,
            ),
          ),
      ],
    );
    head = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        gutter,
        StashTokens.space4,
        gutter,
        StashTokens.space2,
      ),
      child: head,
    );
    if (onToggle == null) {
      return Semantics(
        header: true,
        label: title,
        value: countLabel,
        excludeSemantics: true,
        child: head,
      );
    }
    return StashPressable(
      onTap: onToggle,
      semanticLabel: title,
      semanticValue: countLabel,
      pressScale: StashTokens.pressScaleCard,
      isHeader: true,
      expanded: open,
      excludeSemantics: true,
      child: head,
    );
  }
}

/// A section of the gallery's details panel in the sheet's hierarchy:
/// the header, then the body, both on the page's gutter.
class GalleryInfoSection extends StatelessWidget {
  const GalleryInfoSection({
    super.key,
    required this.title,
    required this.child,
    required this.gutter,
    this.countLabel,
    this.open,
    this.onToggle,
  });

  final String title;
  final String? countLabel;
  final Widget child;
  final double gutter;
  final bool? open;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      GalleryInfoHeader(
        title: title,
        countLabel: countLabel,
        gutter: gutter,
        open: open,
        onToggle: onToggle,
      ),
      if (open ?? true)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: child,
        ),
    ],
  );
}

/// Performers or tags as the sheet's chip sections: the section header,
/// then a wrapping row of [StashChip]s (48 dp targets) that open their
/// pages.
class GalleryChipSection extends ConsumerWidget {
  const GalleryChipSection({
    super.key,
    this.galleryId,
    required this.title,
    required this.kind,
    required this.items,
    required this.actions,
    required this.gutter,
  });

  final String title;
  final BrowseKind kind;
  final List<EntityRef> items;
  final GalleryActions actions;
  final double gutter;

  /// The gallery, for a tags section: with it (and a server) the section
  /// ends in the "+ Add tag" chip and a tag chip's long press offers
  /// Remove (D93 1 C / 4 D).
  final String? galleryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? id = galleryId;
    final bool tags = kind == BrowseKind.tag;
    final bool editable =
        tags && id != null && id.isNotEmpty && canEditTags(ref);
    return GalleryInfoSection(
      title: title,
      gutter: gutter,
      child: Wrap(
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (final EntityRef e in items) _chip(e, editable ? id : null),
          if (editable)
            AddTagChip(
              key: const ValueKey<String>('gallery-add-tag'),
              kind: EditEntity.gallery,
              id: id,
            ),
        ],
      ),
    );
  }

  Widget _chip(EntityRef e, String? galleryId) {
    final Widget chip = StashChip(
      key: ValueKey<String>('gallery-chip-${kind.segment}-${e.id}'),
      label: e.name,
      icon: _chipIcon(kind),
      onSelected: (bool _) => actions.open(kind, e.id, e.name),
    );
    if (galleryId == null) return chip;
    return TagChipHold(
      kind: EditEntity.gallery,
      id: galleryId,
      tag: EditPick(e.id, e.name),
      onOpen: () => actions.open(kind, e.id, e.name),
      child: chip,
    );
  }

  static IconData _chipIcon(BrowseKind kind) => switch (kind) {
    BrowseKind.performer => Icons.person_outline_rounded,
    BrowseKind.tag => Icons.sell_outlined,
    _ => Icons.link_rounded,
  };
}

/// Chapter rows (prototype chapters list): title and start image; a tap
/// opens the viewer at the chapter's first image.
class GalleryChapters extends StatelessWidget {
  const GalleryChapters({
    super.key,
    required this.chapters,
    required this.actions,
  });

  final List<GalleryChapterInfo> chapters;
  final GalleryActions actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final GalleryChapterInfo ch in chapters)
          StashPressable(
            key: ValueKey<String>('gallery-chapter-${ch.id}'),
            onTap: () => actions.openChapter(ch),
            semanticLabel: l.galleryChapterSemantic(ch.title, ch.imageIndex),
            pressScale: StashTokens.pressScaleRow,
            borderRadius: const BorderRadius.all(
              Radius.circular(StashTokens.radiusSm),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: StashTokens.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: StashTokens.space2,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: StashTokens.iconSm,
                      color: p.textMuted,
                    ),
                    const SizedBox(width: StashTokens.space3),
                    Expanded(
                      child: Text(
                        ch.title,
                        style: (t.bodyLarge ?? const TextStyle()).copyWith(
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: StashTokens.space2),
                    Text(
                      l.galleryChapterStart(ch.imageIndex),
                      style: (t.bodySmall ?? const TextStyle()).copyWith(
                        color: p.textMuted,
                      ),
                    ),
                    if (actions.chapterMenu != null)
                      StashIconButton(
                        key: ValueKey<String>('gallery-chapter-menu-${ch.id}'),
                        icon: Icons.more_vert_rounded,
                        semanticLabel: l.galleryChapterMenu(ch.title),
                        variant: StashIconButtonVariant.muted,
                        small: true,
                        onPressed: actions.writesEnabled
                            ? () => actions.chapterMenu!(ch)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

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
    onTap: () => openPerformer(ref, who.id, who.name, fromCard: item.kind),
    semanticLabel: l.openPerformerSemantic(who.name),
    child: card,
  );
}

/// Linked scenes as a shelf of scene cards. Like every scene shelf (owner
/// finding O-F7), a tap plays the scene at its resume point with the
/// shelf's scenes after it as the queue (D27.1 list handoff; that scene
/// alone with continuous playback off); long-press or "⋮" → Details
/// opens the scene page with the same list.
class GalleryScenesShelf extends ConsumerWidget {
  const GalleryScenesShelf({
    super.key,
    required this.scenes,
    required this.actions,
  });

  final List<EntityRef> scenes;
  final GalleryActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    SceneInList inList(int i) => SceneInList(
      FixedPlayListSource(<String>[for (final EntityRef s in scenes) s.id]),
      i,
    );
    return ShelfRow(
      key: const ValueKey<String>('gallery-scenes'),
      // The header sits on the same gutter as the cards it heads (the
      // shelf's own rule, which differs from the page's on the narrow
      // identity pane).
      header: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) =>
            GalleryInfoHeader(
              title: l.browseKindScenes,
              countLabel: BrowseStrings.number(l, scenes.length),
              gutter: box.maxWidth < StashTokens.roomyContentWidth
                  ? StashTokens.gutterCompact
                  : StashTokens.gutterRoomy,
            ),
      ),
      kind: MediaKind.scene,
      itemCount: scenes.length,
      hasMenu: true,
      itemBuilder: (BuildContext c, int i) {
        final EntityRef s = scenes[i];
        void details() =>
            SceneCardActions.openDetails(ref, s.id, s.name, inList: inList(i));
        final BrowseItem item = BrowseItem(
          id: s.id,
          kind: BrowseKind.scene,
          title: s.name,
          imageUrl: s.imageUrl,
        );
        final Widget card = BrowseItemCard(
          key: ValueKey<String>('gallery-scene-${s.id}'),
          item: item,
          semanticHint: l.sceneCardPlayHint,
          onTap: () => SceneCardActions.play(c, ref, s.id, inList: inList(i)),
          onLongPress: details,
          onMenu: () => SceneCardActions.showMenu(
            c,
            ref,
            sceneId: s.id,
            title: s.name,
            onDetails: details,
          ),
        );
        return _performerCircle(ref, l, item, card);
      },
    );
  }
}

/// Facts of the Details section (fork `GalleryDetails` table). Studio,
/// photographer and code are identity rows above (the sheet keeps every
/// field in one place), the file facts are [galleryFileFacts]. Empty
/// values are left out.
List<SceneFact> galleryFacts(AppLocalizations l, GalleryDetail d) {
  final GalleryCard c = d.card;
  return <SceneFact>[
    if (c.date != null)
      SceneFact(l.sceneFieldDate, SceneFormat.partialDate(l, c.date!)),
    SceneFact(l.browseKindImages, BrowseStrings.number(l, c.imageCount)),
    if (d.chapters.isNotEmpty)
      SceneFact(l.galleryChapters, BrowseStrings.number(l, d.chapters.length)),
  ];
}

/// The Files section's facts (folder, zip, size, modified). Empty values
/// are left out.
List<SceneFact> galleryFileFacts(AppLocalizations l, GalleryDetail d) {
  final GalleryCard c = d.card;
  final GalleryFileInfo? file = c.files.isEmpty ? null : c.files.first;
  return <SceneFact>[
    if ((c.folderPath ?? '').isNotEmpty)
      SceneFact(l.galleryFieldFolder, c.folderPath!),
    if (file != null) SceneFact(l.galleryFieldZip, file.path ?? file.basename),
    if (file?.sizeBytes != null)
      SceneFact(l.sceneFileSize, SceneFormat.bytes(l, file!.sizeBytes!)),
    if (file?.modTime != null)
      SceneFact(l.sceneFileModified, SceneFormat.dateTime(l, file!.modTime!)),
  ];
}

/// Created / updated / id (the entity pages' More section).
List<SceneFact> galleryMoreFacts(AppLocalizations l, GalleryDetail d) =>
    <SceneFact>[
      SceneFact(l.sceneFieldAdded, SceneFormat.dateTime(l, d.card.createdAt)),
      SceneFact(l.sceneFieldUpdated, SceneFormat.dateTime(l, d.card.updatedAt)),
      SceneFact(l.entityId, d.card.id),
    ];

/// D83.7: the one-line summary of a gallery's details ("12 tags"); the
/// performers and the date sit in the header (D208 Q5 A). Falls back to
/// the Details title when the gallery has no tags.
String galleryDetailsSummary(AppLocalizations l, GalleryDetail d) {
  final GalleryCard c = d.card;
  return c.tags.isEmpty
      ? l.sceneSectionDetails
      : l.browseTagsCount(c.tags.length);
}

/// Whether a gallery page's one-line details summary is expanded (D83.7),
/// remembered for this app run and this server only: leaving the page and
/// coming back keeps it; restarting the app starts collapsed. Not persisted.
/// Keyed by gallery id. Lives with the panel so every worker's files stay
/// their own.
class GalleryDetailsOpen extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    // Per server: another server's ids mean other galleries.
    ref.watch(activeServerProvider);
    return const <String>{};
  }

  void set(String galleryId, bool open) {
    if (state.contains(galleryId) == open) return;
    final Set<String> next = <String>{...state};
    if (open) {
      next.add(galleryId);
    } else {
      next.remove(galleryId);
    }
    state = next;
  }

  void toggle(String galleryId) => set(galleryId, !state.contains(galleryId));
}

final NotifierProvider<GalleryDetailsOpen, Set<String>>
galleryDetailsOpenProvider = NotifierProvider<GalleryDetailsOpen, Set<String>>(
  GalleryDetailsOpen.new,
);

/// D83.7: the whole details block behind one summary line. Collapsed, the
/// images grid starts right under the header; a tap expands [body] in
/// place, another collapses it. The line is one button announced as
/// "Show details" / "Hide details"; reduced motion changes the size with
/// no animation.
class GalleryDetailsPanel extends StatelessWidget {
  const GalleryDetailsPanel({
    super.key,
    required this.summary,
    required this.gutter,
    required this.open,
    required this.onToggle,
    required this.body,
  });

  final String summary;
  final double gutter;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> body;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusMd),
      ),
      child: ColoredBox(
        color: p.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            StashPressable(
              key: const ValueKey<String>('gallery-details-toggle'),
              onTap: onToggle,
              semanticLabel: open
                  ? l.galleryDetailsHideSemantic
                  : l.galleryDetailsShowSemantic,
              expanded: open,
              isButton: true,
              excludeSemantics: true,
              pressScale: StashTokens.pressScaleRow,
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.radiusMd),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: StashTokens.minTouchTarget,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          summary,
                          key: const ValueKey<String>(
                            'gallery-details-summary',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (t.bodyMedium ?? const TextStyle()).copyWith(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: StashTokens.space2),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: StashMotion.of(
                          context,
                          StashTokens.durChevron,
                        ),
                        curve: StashTokens.easeSheet,
                        child: Icon(
                          Icons.expand_more_rounded,
                          size: StashTokens.iconSm,
                          color: p.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: StashMotion.of(context, StashTokens.durState),
              curve: StashTokens.easeSheet,
              alignment: Alignment.topCenter,
              child: open
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: body,
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
