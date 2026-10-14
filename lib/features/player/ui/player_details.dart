/// The player's Details (D43, D109 M2 "YouTube shape": title, facts line
/// with a tappable studio, rating, Open scene page, description,
/// performers, tags, then Code / Director / Interactive when set). The
/// file facts, Added / Updated, hashes, streams and captions live on the
/// scene page only. Reuses [SceneAbout] and [SceneFactList].
///
/// "Open scene page" sits right under the title (owner finding O-F7: a
/// card tap plays, so the page is reached from here). Performers, tags and
/// the studio open their pages too. Each of those closes the player first
/// (the page opens below it).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart' show isConnectivityFailure;
import '../../../core/result.dart' show Failure;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../edit/data/edit_source.dart' show EditPick;
import '../../edit/ui/item_tag_actions.dart';
import '../../scene/state/scene_detail_controller.dart';
import '../../scene/ui/scene_facts.dart';
import '../../scene/ui/scene_rating.dart';
import '../../scene/ui/scene_sections.dart';
import 'player_panels.dart';

/// Something in the details was picked: an entity page, or the scene page
/// ([kind] null).
typedef PlayerDetailsOpen = void Function(
  BrowseKind? kind,
  String id,
  String name,
);

class PlayerSceneDetails extends ConsumerWidget {
  const PlayerSceneDetails({
    super.key,
    required this.detail,
    required this.onOpen,
  });

  final SceneDetail detail;
  final PlayerDetailsOpen onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SceneCard c = detail.card;
    // Tags follow the scene as loaded now: "+ Add tag" saves while this
    // sheet is open (D93 1 C).
    final List<EntityRef> tags =
        ref.watch(sceneDetailControllerProvider(c.id)).detail?.card.tags ??
        c.tags;
    final bool canTag = canEditTags(ref);
    final String? about = detail.details?.trim();
    final EntityRef? studio = c.studio;
    final String facts = PlayerSceneHeader.factsOf(
      l,
      c,
      studio: studio == null,
    );
    // D109 M2: Date and Studio repeat the facts line; Added / Updated and
    // the files are the scene page's.
    final List<SceneFact> extraFacts = <SceneFact>[
      for (final SceneFact f in sceneDetailFacts(l, detail))
        if (f.value.isNotEmpty &&
            (f.label == l.sceneFieldCode ||
                f.label == l.sceneFieldDirector ||
                f.label == l.sceneFieldInteractive))
          f,
    ];

    Widget section(String title, Widget child, {String? key}) => Padding(
      key: key == null ? null : ValueKey<String>(key),
      padding: const EdgeInsets.only(top: StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              title,
              style: t.titleSmall?.copyWith(
                color: p.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: StashTokens.space2),
          child,
        ],
      ),
    );

    Widget chips(
      List<({String id, String name})> items,
      BrowseKind kind, {
      Widget? trailing,
      String? tagItemId,
    }) => Wrap(
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (final ({String id, String name}) e in items)
          _DetailsChip(
            key: ValueKey<String>('player-details-${kind.name}-${e.id}'),
            kind: kind,
            id: e.id,
            name: e.name,
            // A2: tag chips get the same long-press menu (Go to tag /
            // Remove) as the scene and gallery pages.
            sceneId: kind == BrowseKind.tag ? tagItemId : null,
            onOpen: onOpen,
          ),
        ?trailing,
      ],
    );

    return Column(
      key: const ValueKey<String>('player-details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          c.displayTitle,
          key: const ValueKey<String>('player-details-sheet-title'),
          style: t.titleMedium?.copyWith(
            color: p.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (facts.isNotEmpty || studio != null) ...<Widget>[
          const SizedBox(height: StashTokens.space1),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              if (studio != null)
                InkWell(
                  key: const ValueKey<String>('player-details-studio'),
                  onTap: () =>
                      onOpen(BrowseKind.studio, studio.id, studio.name),
                  child: Text(
                    studio.name,
                    style: t.bodySmall?.copyWith(
                      color: p.textPrimary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              if (facts.isNotEmpty)
                Text(
                  studio == null ? facts : ' · $facts',
                  style: t.bodySmall?.copyWith(color: p.textMuted),
                ),
            ],
          ),
        ],
        // Rating in the server's rating system (R22, H12; D20: detail
        // screens keep ratings visible and editable).
        _PlayerDetailsRating(sceneId: c.id, fallback: c.rating100),
        const SizedBox(height: StashTokens.space1),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StashButton(
            key: const ValueKey<String>('player-open-scene-page'),
            label: l.playerOpenScenePage,
            icon: Icons.open_in_new_rounded,
            variant: StashButtonVariant.outline,
            onPressed: () => onOpen(null, c.id, c.displayTitle),
          ),
        ),
        if (about != null && about.isNotEmpty)
          section(l.sceneSectionAbout, SceneAbout(text: about)),
        if (c.performers.isNotEmpty)
          section(
            l.sceneSectionPerformers,
            chips(<({String id, String name})>[
              for (final PerformerRef r in c.performers)
                (id: r.id, name: r.name),
            ], BrowseKind.performer),
          ),
        if (tags.isNotEmpty || canTag)
          section(
            l.sceneSectionTags,
            chips(
              <({String id, String name})>[
                for (final EntityRef r in tags) (id: r.id, name: r.name),
              ],
              BrowseKind.tag,
              tagItemId: c.id,
              trailing: canTag
                  ? AddTagChip(
                      key: const ValueKey<String>('player-details-add-tag'),
                      kind: EditEntity.scene,
                      id: c.id,
                    )
                  : null,
            ),
          ),
        if (extraFacts.isNotEmpty)
          section(l.sceneSectionDetails, SceneFactList(facts: extraFacts)),
      ],
    );
  }
}

/// One chip of the details sheet. A tag chip with [sceneId] set also gets
/// the long-press menu (Go to tag / Remove) the scene and gallery pages
/// have (A2); without an edit source [TagChipHold] leaves it unchanged.
class _DetailsChip extends StatelessWidget {
  const _DetailsChip({
    super.key,
    required this.kind,
    required this.id,
    required this.name,
    required this.onOpen,
    this.sceneId,
  });

  final BrowseKind kind;
  final String id;
  final String name;
  final PlayerDetailsOpen onOpen;

  /// The scene that has this tag: enables the long-press menu.
  final String? sceneId;

  @override
  Widget build(BuildContext context) {
    final Widget chip = StashChip(
      label: name,
      onSelected: (bool _) => onOpen(kind, id, name),
    );
    final String? scene = sceneId;
    if (scene == null) return chip;
    return TagChipHold(
      kind: EditEntity.scene,
      id: scene,
      tag: EditPick(id, name),
      onOpen: () => onOpen(kind, id, name),
      child: chip,
    );
  }
}

/// The scene's rating, live from the scene controller (the scene page
/// below shows the same value); a change confirms with a toast.
class _PlayerDetailsRating extends ConsumerWidget {
  const _PlayerDetailsRating({required this.sceneId, required this.fallback});

  final String sceneId;
  final int? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SceneDetailState st = ref.watch(
      sceneDetailControllerProvider(sceneId),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SceneRatingInput(
        controlKey: const ValueKey<String>('player-details-rating'),
        rating100: st.detail?.card.rating100 ?? fallback,
        enabled: st.detail != null && !st.writing,
        onChanged: (int v) async {
          final AppLocalizations l = AppLocalizations.of(context);
          final RatingChange change = await ref
              .read(sceneDetailControllerProvider(sceneId).notifier)
              .setRating(v);
          if (!context.mounted) return;
          showStashToast(
            context,
            message: switch (change) {
              RatingSaved(:final int? saved) =>
                saved == null ? l.sceneRatingCleared : l.sceneRatingSaved,
              RatingNotSaved(:final Failure failure) =>
                isConnectivityFailure(failure)
                    ? l.sceneWriteOffline
                    : l.sceneRatingFailed,
            },
          );
        },
      ),
    );
  }
}
