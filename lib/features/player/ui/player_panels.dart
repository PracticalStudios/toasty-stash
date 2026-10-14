/// Content around the embedded video (D43, player mockup "Proposed
/// blend" `.dpad`): the scene header (title, studio / date / resolution /
/// length, performers). The Up next list (For you recommendations for
/// this scene, D45.5; there is no queue) is in `player_up_next_list.dart`,
/// exported here.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/session/load_shape.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../scene/ui/scene_format.dart';
import 'player_tokens.dart';

export 'player_up_next_list.dart';

/// Title, facts line and performers of the playing scene.
class PlayerSceneHeader extends ConsumerWidget {
  const PlayerSceneHeader({
    super.key,
    required this.detail,
    this.loading = true,
    this.onPerformer,
    this.large = false,
    this.performers = true,
  });

  final SceneDetail? detail;

  /// The scene is still loading (skeleton); false with no [detail] shows
  /// nothing (the video area says why).
  final bool loading;

  /// Opens a performer's page (closes the player); null: not tappable.
  final ValueChanged<PerformerRef>? onPerformer;

  /// Tablet: a larger title (mockup `.dev-tablet .dtitle`).
  final bool large;

  /// The performers row under the facts (phones). False on tablets: the
  /// performers share one row with the pills there ([PlayerWatchRow],
  /// D89 1b).
  final bool performers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SceneDetail? d = detail;
    if (d == null && !loading) return const SizedBox.shrink();
    final LoadShapeMemory shapes = ref.read(loadShapeProvider);
    if (d != null && performers) {
      // The next skeleton takes this scene's shape (idempotent; no rebuild).
      shapes.rememberFlag(
        LoadShapeMemory.scenePerformersLast,
        d.card.performers.isNotEmpty,
      );
    }
    // D172: the loading look has the block's real shape (title, facts and
    // the performers row), so Up next below does not jump when the
    // details land; the block then appears as a unit with the performers'
    // pictures (at most 0.5 s after the details).
    return LoadReveal(
      key: const ValueKey<String>('player-details-reveal'),
      placeholder: SkeletonRegion(
        semanticLabel: l.playerLoading,
        // D172: the performers row is drawn only when the last scene seen
        // had performers (else the row of a scene without them would be
        // 52 dp shorter than its skeleton); a first scene assumes them.
        child: _PlayerSceneHeaderSkeleton(
          large: large,
          performers:
              performers &&
              shapes.recallFlag(
                LoadShapeMemory.scenePerformersLast,
                fallback: true,
              ),
        ),
      ),
      child: d == null ? null : _details(context, l, p, t, d),
    );
  }

  Widget _details(
    BuildContext context,
    AppLocalizations l,
    StashPalette p,
    TextTheme t,
    SceneDetail d,
  ) {
    final String facts = factsOf(l, d.card);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            d.card.displayTitle,
            key: const ValueKey<String>('player-details-title'),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: (large ? t.titleLarge : t.titleMedium)?.copyWith(
              color: p.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (facts.isNotEmpty) ...<Widget>[
          const SizedBox(height: StashTokens.space1),
          Text(
            facts,
            key: const ValueKey<String>('player-details-facts'),
            style: t.bodySmall?.copyWith(color: p.textMuted),
          ),
        ],
        if (performers && d.card.performers.isNotEmpty) ...<Widget>[
          const SizedBox(height: StashTokens.space1),
          SingleChildScrollView(
            key: const ValueKey<String>('player-performers'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final PerformerRef pr in d.card.performers)
                  PlayerPerformerChip(
                    performer: pr,
                    onTap: onPerformer == null ? null : () => onPerformer!(pr),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// "Studio · date · 1080p · 24:18" (mockup `.dmeta`).
  static String factsOf(
    AppLocalizations l,
    SceneCard c, {
    bool studio = true,
  }) => <String>[
    if (studio && c.studio != null) c.studio!.name,
    if (c.date != null) SceneFormat.partialDate(l, c.date!),
    ?SceneFormat.resolution(c.primaryFile),
    if (c.durationSeconds != null) SceneFormat.duration(c.durationSeconds!),
  ].join(' · ');
}

/// The loading look of [PlayerSceneHeader] (D172): one title line, the
/// facts line and (phones) a performers row of two 32 dp faces with
/// names in their 48 dp targets, at the real styles' line heights.
class _PlayerSceneHeaderSkeleton extends StatelessWidget {
  const _PlayerSceneHeaderSkeleton({
    required this.large,
    required this.performers,
  });

  final bool large;
  final bool performers;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final TextScaler scale = MediaQuery.textScalerOf(context);
    // One measured line of the real text's style (D172 r1).
    Widget bar(TextStyle? style, double widthFactor) =>
        SkeletonTextLine(style: style, widthFactor: widthFactor);

    Widget face(double nameWidth) => Padding(
      padding: const EdgeInsetsDirectional.only(end: StashTokens.space3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SkeletonBox(
            width: PlayerTokens.avatarSize,
            height: PlayerTokens.avatarSize,
            shape: BoxShape.circle,
          ),
          const SizedBox(width: StashTokens.space2),
          SkeletonBox(
            width: nameWidth,
            height: scale.scale(t.bodyMedium?.fontSize ?? 14),
          ),
        ],
      ),
    );
    return Column(
      key: const ValueKey<String>('player-details-loading'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        bar(large ? t.titleLarge : t.titleMedium, 0.9),
        const SizedBox(height: StashTokens.space1),
        bar(t.bodySmall, 0.55),
        if (performers) ...<Widget>[
          const SizedBox(height: StashTokens.space1),
          SizedBox(
            height: StashTokens.minTouchTarget,
            child: Row(children: <Widget>[face(88), face(72)]),
          ),
        ],
      ],
    );
  }
}

/// One performer under the title: a 32 dp picture and the name in a
/// 48 dp target, 12 dp to the next one.
class PlayerPerformerChip extends ConsumerWidget {
  const PlayerPerformerChip({
    super.key,
    required this.performer,
    this.onTap,
    this.shrinks = false,
  });

  final PerformerRef performer;
  final VoidCallback? onTap;

  /// In a bounded row: the name ellipsizes when there is too little room
  /// (the tablet row's one performer that doesn't fit, D89 1b).
  final bool shrinks;

  /// Width of the chip for [name] in [style], its end gap included
  /// (picture + gap + name + gap; the tablet row folds by it).
  static double widthOf(String name, TextStyle? style, TextScaler scaler) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: name, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final double w = tp.width;
    tp.dispose();
    return PlayerTokens.avatarSize +
        StashTokens.space2 +
        w +
        StashTokens.space3;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String name = performer.name;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: StashTokens.space3),
      child: StashPressable(
        key: ValueKey<String>('player-performer-${performer.id}'),
        onTap: onTap,
        semanticLabel: name,
        isLink: onTap != null,
        excludeSemantics: true,
        dimWhenDisabled: false,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.minTouchTarget / 2),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: PlayerTokens.avatarSize,
                child: ClipOval(
                  child: MediaImage(
                    image: ref
                        .watch(sessionImageLoaderProvider)
                        ?.provider(performer.imageUrl),
                    placeholderSeed: 'performer-${performer.id}',
                    placeholderLabel: name,
                    // D131 Q1 A: the 32 dp chip is under 64 dp, so a
                    // missing picture shows initials (shared size rule).
                    placeholderIsCircle: true,
                  ),
                ),
              ),
              const SizedBox(width: StashTokens.space2),
              if (shrinks)
                Flexible(child: _name(t, p, name))
              else
                _name(t, p, name),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _name(TextTheme t, StashPalette p, String name) => Text(
    name,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: t.bodyMedium?.copyWith(color: p.textPrimary),
  );
}
