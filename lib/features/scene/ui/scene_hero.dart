import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../../app/session/image_providers.dart';
import '../../../data/media/session_images.dart';
import '../../browse/ui/browse_card.dart' show isDefaultStudioImage;
import 'scene_format.dart';
import 'scene_detail_layout.dart';

TextStyle _overlayText(BuildContext context) {
  final StashPalette p = StashPalette.of(context);
  return (Theme.of(context).textTheme.labelMedium ?? const TextStyle())
      .copyWith(
        color: p.textPrimary,
        fontSize: StashTokens.mediaOverlayFontSize,
        fontWeight: FontWeight.w400,
        letterSpacing: StashTokens.mediaOverlayLetterSpacing,
        shadows: <Shadow>[
          Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
        ],
      );
}

/// Hero: screenshot (animated preview image as fallback) with the Stash
/// web overlays as plain shadowed text (D18: never a box behind it) —
/// studio top-end, interactive speed bottom-start, resolution + duration
/// bottom-end — a play button, and the metadata ribbon on the bottom edge.
class SceneHero extends ConsumerWidget {
  const SceneHero({
    super.key,
    required this.detail,
    required this.actions,
    this.rounded = false,
  });

  final SceneDetail detail;
  final SceneDetailActions actions;
  final bool rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final SceneCard c = detail.card;
    final TextStyle overlay = _overlayText(context);
    final String? res = SceneFormat.resolution(c.primaryFile);
    final double? dur = c.durationSeconds;
    final String? logoUrl = isDefaultStudioImage(c.studio?.imageUrl)
        ? null
        : c.studio?.imageUrl;
    final ImageProvider<Object>? logo = images?.provider(logoUrl);
    final double? progress = SceneFormat.progress(c);
    final MetadataRibbon ribbon = MetadataRibbon(
      progress: progress,
      markers: SceneFormat.ribbonMarkers(detail.markers, dur),
      semanticLabel: SceneFormat.ribbonLabel(l, detail),
    );
    final double? resume = c.resumeTimeSeconds;
    final bool canResume = resume != null && resume > 0;

    final Widget body = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double width = box.maxWidth;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            MediaImage(
              image: images?.provider(c.paths.screenshot ?? c.paths.webp),
              placeholderSeed: 'scene-${c.id}',
              placeholderLabel: c.displayTitle,
            ),
            if (logo != null)
              PositionedDirectional(
                top: StashTokens.mediaOverlayInset,
                end: StashTokens.mediaOverlayInset,
                start: width * (1 - StashTokens.overlayMaxFraction),
                child: MediaStudioLogo(
                  image: logo,
                  maxWidth: width * StashTokens.overlayMaxFraction,
                ),
              )
            else if (c.studio != null)
              PositionedDirectional(
                top: StashTokens.mediaOverlayInset,
                end: StashTokens.mediaOverlayInset,
                start: width * (1 - StashTokens.overlayMaxFraction),
                child: Text(
                  c.studio!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: overlay.copyWith(
                    fontWeight: FontWeight.w900,
                    color: p.textPrimary.withValues(
                      alpha: StashTokens.mediaLabelOpacity,
                    ),
                  ),
                ),
              ),
            if (c.interactive && detail.interactiveSpeed != null)
              PositionedDirectional(
                start: StashTokens.mediaOverlayInset,
                bottom: StashTokens.mediaOverlayBottom,
                end: width / 2,
                child: Text(
                  SceneFormat.number(l, detail.interactiveSpeed!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: overlay,
                ),
              ),
            if (res != null || (dur != null && dur > 0))
              PositionedDirectional(
                end: StashTokens.mediaOverlayInset,
                bottom: StashTokens.mediaOverlayBottom,
                start: width / 2,
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      if (res != null)
                        TextSpan(
                          text: res.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      if (res != null && dur != null && dur > 0)
                        const WidgetSpan(
                          child: SizedBox(width: StashTokens.mediaOverlayGap),
                        ),
                      if (dur != null && dur > 0)
                        TextSpan(text: SceneFormat.duration(dur)),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: overlay,
                ),
              ),
            Center(
              child: StashIconButton(
                key: const ValueKey<String>('scene-hero-play'),
                icon: Icons.play_arrow_rounded,
                semanticLabel: canResume
                    ? l.sceneResumeFrom(SceneFormat.duration(resume))
                    : l.scenePlay,
                variant: StashIconButtonVariant.filled,
                loading: actions.playLoading,
                loadingSemanticLabel: l.scenePlayLoadingList,
                onPressed: () =>
                    actions.playOrResume(canResume ? resume : null),
              ),
            ),
            if (!ribbon.isEmpty)
              PositionedDirectional(start: 0, end: 0, bottom: 0, child: ribbon),
          ],
        );
      },
    );
    final Widget framed = AspectRatio(
      aspectRatio: StashTokens.aspectLandscape,
      child: ColoredBox(color: p.card, child: body),
    );
    return KeyedSubtree(
      key: const ValueKey<String>('scene-hero'),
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
