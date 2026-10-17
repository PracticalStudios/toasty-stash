import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../feed/domain/feed_items.dart' show feedPostOfScene;
import '../../feed/ui/feed_like_button.dart';
import '../../image/ui/image_sheets.dart' show showImageOMenu;
import '../../playlists/domain/playlist_labels.dart';
import '../../playlists/state/playlist_state.dart' show playlistsNowProvider;
import 'scene_format.dart';
import 'scene_rating.dart';
import 'scene_detail_layout.dart';

/// Title, studio / date / duration / resolution line, organized badge.
class SceneIdentity extends StatelessWidget {
  const SceneIdentity({super.key, required this.detail, required this.actions});

  final SceneDetail detail;
  final SceneDetailActions actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SceneCard c = detail.card;
    final String title = c.displayTitle.isEmpty
        ? l.sceneUntitled
        : c.displayTitle;
    final TextStyle muted = (t.bodyMedium ?? const TextStyle()).copyWith(
      color: p.textMuted,
    );
    final String? res = SceneFormat.resolution(c.primaryFile);
    final double? dur = c.durationSeconds;
    final List<String> facts = <String>[
      if (c.date != null) SceneFormat.partialDate(l, c.date!),
      if (dur != null && dur > 0) SceneFormat.duration(dur),
      ?res,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            key: const ValueKey<String>('scene-title'),
            style: (t.headlineSmall ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: StashTokens.space2),
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (c.studio != null)
              StashPressable(
                key: const ValueKey<String>('scene-studio'),
                isLink: true,
                semanticLabel: l.sceneStudioSemantic(c.studio!.name),
                semanticHint: l.sceneOpenHint,
                excludeSemantics: true,
                minTarget: const Size(0, StashTokens.minTouchTarget),
                onTap: () => actions.open(
                  BrowseKind.studio,
                  c.studio!.id,
                  c.studio!.name,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: StashTokens.space1,
                  ),
                  child: Text(
                    c.studio!.name,
                    style: muted.copyWith(
                      color: p.link,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            for (final String f in facts) Text(f, style: muted),
            if (c.organized)
              MediaBadge(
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

/// Play, or for a partly watched scene both "Resume from mm:ss" and
/// "Start from beginning" whatever the "Resume behavior" setting says
/// (D41.1a: they start at their own point and never show the player's
/// resume prompt).
class SceneActionRow extends ConsumerWidget {
  const SceneActionRow({
    super.key,
    required this.detail,
    required this.actions,
  });

  final SceneDetail detail;
  final SceneDetailActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final double? resume = detail.card.resumeTimeSeconds;
    final bool canResume = resume != null && resume > 0;
    return Wrap(
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      children: <Widget>[
        StashButton(
          key: ValueKey<String>(canResume ? 'scene-resume' : 'scene-play'),
          label: canResume
              ? l.sceneResumeFrom(SceneFormat.duration(resume))
              : l.scenePlay,
          icon: Icons.play_arrow_rounded,
          variant: StashButtonVariant.filled,
          loading: actions.playLoading,
          loadingSemanticLabel: l.scenePlayLoadingList,
          onPressed: () => actions.playOrResume(canResume ? resume : null),
        ),
        if (canResume)
          StashButton(
            key: const ValueKey<String>('scene-play-start'),
            label: l.sceneStartFromBeginning,
            icon: Icons.replay_rounded,
            variant: StashButtonVariant.outline,
            loading: actions.playLoading,
            loadingSemanticLabel: l.scenePlayLoadingList,
            onPressed: () => actions.play(0),
          ),
      ],
    );
  }
}

/// Editable rating, O-count and play count.
class SceneEngagementRow extends StatelessWidget {
  const SceneEngagementRow({
    super.key,
    required this.detail,
    required this.actions,
    this.pausedMessage,
  });

  final SceneDetail detail;
  final SceneDetailActions actions;

  /// Shown under the stars while writes are blocked.
  final String? pausedMessage;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SceneCard c = detail.card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: StashTokens.space2,
          runSpacing: StashTokens.space1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            // The Feed's like (D36.6), shared by every screen.
            SharedLikeButton(
              key: const ValueKey<String>('scene-like'),
              post: feedPostOfScene(c),
              size: StashTokens.iconMd,
            ),
            // The server's rating system (R22, H12).
            SceneRatingInput(
              controlKey: const ValueKey<String>('scene-rating'),
              rating100: c.rating100,
              onChanged: actions.rate,
              enabled: actions.ratingEnabled,
            ),
            _OCount(
              count: c.oCounter,
              enabled: actions.ratingEnabled,
              onChange: actions.changeO,
            ),
            Semantics(
              container: true,
              child: CountPill(
                key: const ValueKey<String>('scene-play-count'),
                icon: Icons.play_circle_outline_rounded,
                label: SceneFormat.number(l, c.playCount),
                semanticLabel: l.scenePlayCount(c.playCount),
              ),
            ),
          ],
        ),
        if (pausedMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: Text(
              pausedMessage!,
              key: const ValueKey<String>('scene-rating-paused'),
              style:
                  (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
                      .copyWith(color: p.textMuted),
            ),
          ),
      ],
    );
  }
}

/// The metadata ribbon signature under the hero: progress + marker ticks,
/// a context line (resume point, marker count) and performer / tag / group
/// chips that open their detail pages.
class SceneRibbonStrip extends ConsumerWidget {
  const SceneRibbonStrip({
    super.key,
    required this.detail,
    required this.actions,
    this.maxPerformers = SceneDetailLayout.stripPerformers,
    this.maxTags = SceneDetailLayout.stripTags,
  });

  final SceneDetail detail;
  final SceneDetailActions actions;
  final int maxPerformers;
  final int maxTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SceneCard c = detail.card;
    // D104 8: playlists are not groups; the strip says "In Watch later".
    final PlaylistLayout playlists = ref.watch(playlistsNowProvider);
    final String? inPlaylist = playlistLineOf(l, c.groups, playlists);
    final double? resume = c.resumeTimeSeconds;
    final List<String> ctx = <String>[
      if (resume != null && resume > 0)
        l.sceneResumeAt(SceneFormat.duration(resume))
      else
        l.sceneNotStarted,
      if (detail.markers.isNotEmpty) l.sceneMarkersCount(detail.markers.length),
    ];
    final List<EntityRef> tags = c.tags;
    final int hiddenTags = tags.length - maxTags;
    final List<Widget> chips = <Widget>[
      for (final PerformerRef pf in c.performers.take(maxPerformers))
        ContextChip(
          key: ValueKey<String>('strip-performer-${pf.id}'),
          label: pf.name,
          icon: Icons.person_outline_rounded,
          semanticLabel: l.scenePerformerSemantic(pf.name),
          onTap: () => actions.open(BrowseKind.performer, pf.id, pf.name),
        ),
      for (final EntityRef tg in tags.take(maxTags))
        ContextChip(
          key: ValueKey<String>('strip-tag-${tg.id}'),
          label: tg.name,
          icon: Icons.sell_outlined,
          semanticLabel: l.sceneTagSemantic(tg.name),
          onTap: () => actions.open(BrowseKind.tag, tg.id, tg.name),
        ),
      if (hiddenTags > 0)
        Semantics(
          label: l.sceneMoreTagsSemantic(hiddenTags),
          excludeSemantics: true,
          child: Text(
            l.sceneMoreTags(hiddenTags),
            style: (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
                .copyWith(color: StashPalette.of(context).textMuted),
          ),
        ),
      if (inPlaylist != null)
        ContextChip(
          key: const ValueKey<String>('strip-in-playlist'),
          label: inPlaylist,
          icon: Icons.playlist_play_rounded,
          onTap: null,
        ),
      for (final SceneGroupLink g in ordinaryGroups(
        c.groups,
        playlists.groupIds,
      ).take(1))
        ContextChip(
          key: ValueKey<String>('strip-group-${g.group.id}'),
          label: g.group.name,
          icon: Icons.movie_outlined,
          semanticLabel: l.sceneGroupSemantic(g.group.name),
          onTap: () => actions.open(BrowseKind.group, g.group.id, g.group.name),
        ),
    ];
    return KeyedSubtree(
      key: const ValueKey<String>('scene-ribbon-strip'),
      child: RibbonStrip(
        ribbon: MetadataRibbon(
          progress: SceneFormat.progress(c),
          markers: SceneFormat.ribbonMarkers(detail.markers, c.durationSeconds),
          semanticLabel: SceneFormat.ribbonLabel(l, detail),
          placement: RibbonPlacement.strip,
        ),
        contextItems: ctx,
        chips: chips,
      ),
    );
  }
}

/// The O-count (D21): a tap adds one; a long-press offers increment,
/// decrement and reset (the web UI's O button and its menu). Read-only
/// without [onChange].
class _OCount extends StatelessWidget {
  const _OCount({
    required this.count,
    required this.enabled,
    required this.onChange,
  });

  final int count;
  final bool enabled;
  final ValueChanged<OCountChange>? onChange;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Widget pill = CountPill(
      key: const ValueKey<String>('scene-o-count'),
      icon: Icons.water_drop_outlined,
      label: SceneFormat.number(l, count),
      semanticLabel: l.sceneOCount(count),
    );
    final ValueChanged<OCountChange>? change = onChange;
    if (change == null) return Semantics(container: true, child: pill);
    return StashPressable(
      key: const ValueKey<String>('scene-o-button'),
      onTap: enabled ? () => change(OCountChange.increment) : null,
      onLongPress: enabled
          ? () async {
              final OCountChange? c = await showImageOMenu(context);
              if (c != null) change(c);
            }
          : null,
      semanticLabel: '${l.imageOAdd}, ${l.sceneOCount(count)}',
      semanticHint: l.sceneOMenuHint,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
          minWidth: StashTokens.minTouchTarget,
        ),
        child: Center(widthFactor: 1, child: pill),
      ),
    );
  }
}
