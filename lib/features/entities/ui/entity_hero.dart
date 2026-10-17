import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../../app/session/image_providers.dart';
import '../../../data/media/session_images.dart';
import '../../browse/ui/browse_card.dart';
import '../../scene/ui/scene_format.dart';
import '../domain/entity_detail.dart';
import 'entity_format.dart';
import 'entity_detail_layout.dart';

TextStyle _overlayText(BuildContext context, TextStyle? base) {
  final StashPalette p = StashPalette.of(context);
  return (base ?? const TextStyle()).copyWith(
    color: p.textPrimary,
    shadows: <Shadow>[
      Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
    ],
  );
}

String? _heroImageUrl(EntityDetail d) => switch (d) {
  PerformerEntity(:final PerformerDetail detail) =>
    isDefaultStudioImage(detail.card.imageUrl) ? null : detail.card.imageUrl,
  StudioEntity(:final StudioDetail detail) =>
    isDefaultStudioImage(detail.card.imageUrl) ? null : detail.card.imageUrl,
  TagEntity(:final TagDetail detail) =>
    isDefaultStudioImage(detail.card.imageUrl) ? null : detail.card.imageUrl,
  GroupEntity(:final GroupDetail detail) => detail.card.frontImageUrl,
  MarkerEntity(:final SceneMarkerDetail detail) =>
    detail.card.screenshotUrl ?? detail.card.sceneScreenshotUrl,
};

/// The entity's own image (performer picture, studio logo, tag image,
/// group front cover, marker screenshot); null when it has none.
String? entityImageUrl(EntityDetail d) => _heroImageUrl(d);

/// Short line under the hero title.
String? entityHeroSubtitle(AppLocalizations l, EntityDetail d) {
  final List<String> parts = switch (d) {
    PerformerEntity(:final PerformerDetail detail) => <String>[
      if ((detail.card.disambiguation ?? '').isNotEmpty)
        detail.card.disambiguation!,
      if ((detail.card.country ?? '').isNotEmpty) detail.card.country!,
      if (detail.careerStart != null)
        l.entitySince(EntityFormat.partialDate(l, detail.careerStart!)),
    ],
    StudioEntity(:final StudioDetail detail) => <String>[
      if (detail.card.parent != null)
        l.entityParentOf(detail.card.parent!.name),
    ],
    TagEntity(:final TagDetail detail) => <String>[
      if ((detail.card.sortName ?? '').isNotEmpty &&
          detail.card.sortName != detail.card.name)
        l.entitySortName(detail.card.sortName!),
    ],
    GroupEntity(:final GroupDetail detail) => <String>[
      if (detail.card.date != null)
        EntityFormat.partialDate(l, detail.card.date!),
      if ((detail.card.durationSeconds ?? 0) > 0)
        EntityFormat.duration(detail.card.durationSeconds!.toDouble()),
    ],
    MarkerEntity() => const <String>[],
  };
  return parts.isEmpty ? null : parts.join(' · ');
}

/// Header image with the name as plain shadowed text on the media (D18:
/// never a box behind it). Performers and group covers use the portrait
/// frame (capped height); studio logos and tag images are fitted inside a
/// 16:9 frame; a group with a back cover gets a front/back switch.
class EntityHero extends ConsumerWidget {
  const EntityHero({
    super.key,
    required this.detail,
    this.rounded = false,
    this.showBack = false,
    this.onFlip,
  });

  final EntityDetail detail;
  final bool rounded;

  /// Group: show the back cover.
  final bool showBack;
  final VoidCallback? onFlip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final EntityDetail d = detail;
    final String? backUrl = d is GroupEntity
        ? d.detail.card.backImageUrl
        : null;
    final bool back = showBack && backUrl != null;
    final String? url = back ? backUrl : _heroImageUrl(d);
    final bool portrait = d is PerformerEntity || d is GroupEntity;
    final BoxFit fit = d is PerformerEntity ? BoxFit.cover : BoxFit.contain;
    final String? sub = entityHeroSubtitle(l, d);

    final Widget body = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        MediaImage(
          image: images?.provider(url),
          placeholderSeed: '${d.kind.segment}-${d.id}${back ? '-back' : ''}',
          placeholderLabel: d.name,
          fit: fit,
        ),
        PositionedDirectional(
          start: StashTokens.gutterCompact,
          end: StashTokens.gutterCompact,
          bottom: StashTokens.space4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  d.name,
                  key: const ValueKey<String>('entity-title'),
                  maxLines: EntityDetailLayout.heroTitleLines,
                  overflow: TextOverflow.ellipsis,
                  style: _overlayText(
                    context,
                    t.headlineSmall,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (sub != null)
                Text(
                  sub,
                  key: const ValueKey<String>('entity-hero-sub'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _overlayText(context, t.bodyMedium),
                ),
            ],
          ),
        ),
        if (backUrl != null && onFlip != null)
          PositionedDirectional(
            top: StashTokens.space2,
            end: StashTokens.space2,
            child: StashIconButton(
              key: const ValueKey<String>('entity-hero-flip'),
              icon: Icons.flip_rounded,
              semanticLabel: back ? l.entityShowFront : l.entityShowBack,
              variant: StashIconButtonVariant.tonal,
              onPressed: onFlip,
            ),
          ),
      ],
    );
    final Widget framed = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double w = box.maxWidth;
        final double h = portrait
            ? (w / StashTokens.aspectPortrait).clamp(
                0,
                EntityDetailLayout.portraitHeroMaxHeight,
              )
            : w / StashTokens.aspectLandscape;
        return SizedBox(
          width: w,
          height: h,
          child: ColoredBox(color: p.card, child: body),
        );
      },
    );
    return KeyedSubtree(
      key: const ValueKey<String>('entity-hero'),
      child: rounded
          ? ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.radiusLg),
              ),
              child: framed,
            )
          : ClipRect(child: framed),
    );
  }
}

/// Marker hero: the marker (or scene) screenshot, the time range as plain
/// shadowed text bottom-end (D18), a play button, and the scene ribbon
/// with the marker's position.
class MarkerHero extends ConsumerWidget {
  const MarkerHero({
    super.key,
    required this.marker,
    required this.actions,
    this.rounded = false,
  });

  final SceneMarkerDetail marker;
  final EntityDetailActions actions;
  final bool rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final SceneMarkerCard m = marker.card;
    final double? dur = marker.scene.durationSeconds ?? m.sceneDurationSeconds;
    final MetadataRibbon ribbon = MetadataRibbon(
      markers: SceneFormat.ribbonMarkers(<SceneMarkerCard>[m], dur),
      semanticLabel: l.entityMarkerRibbon(EntityFormat.markerTimeSpoken(l, m)),
    );
    final TextStyle overlay =
        _overlayText(context, Theme.of(context).textTheme.labelMedium).copyWith(
          fontSize: StashTokens.mediaOverlayFontSize,
          letterSpacing: StashTokens.mediaOverlayLetterSpacing,
        );
    final Widget body = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          MediaImage(
            image: images?.provider(m.screenshotUrl ?? m.sceneScreenshotUrl),
            placeholderSeed: 'marker-${m.id}',
            placeholderLabel: m.displayTitle,
          ),
          PositionedDirectional(
            end: StashTokens.mediaOverlayInset,
            bottom: StashTokens.mediaOverlayBottom,
            start: box.maxWidth / 2,
            child: Spoken(
              label: EntityFormat.markerTimeSpoken(l, m),
              child: Text(
                EntityFormat.markerTime(l, m),
                key: const ValueKey<String>('marker-hero-time'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: overlay,
              ),
            ),
          ),
          Center(
            child: StashIconButton(
              key: const ValueKey<String>('marker-hero-play'),
              icon: Icons.play_arrow_rounded,
              semanticLabel: l.entityMarkerPlay(
                EntityFormat.duration(m.seconds),
              ),
              variant: StashIconButtonVariant.filled,
              onPressed: () => actions.play(m.sceneId, m.seconds),
            ),
          ),
          if (!ribbon.isEmpty)
            PositionedDirectional(start: 0, end: 0, bottom: 0, child: ribbon),
        ],
      ),
    );
    final Widget framed = AspectRatio(
      aspectRatio: StashTokens.aspectLandscape,
      child: ColoredBox(color: p.card, child: body),
    );
    return KeyedSubtree(
      key: const ValueKey<String>('entity-hero'),
      child: rounded
          ? ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.radiusLg),
              ),
              child: framed,
            )
          : ClipRect(child: framed),
    );
  }
}
