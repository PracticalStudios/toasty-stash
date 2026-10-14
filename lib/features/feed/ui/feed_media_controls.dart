/// What a Feed video's overlays share (O-F27, D18, D26): the text shadow,
/// the seek bar's marker segments and the shadowed icon button (the mute
/// toggle). The card's inline controls (play / pause, seek, the speed
/// sheet) were dropped with D205: a tap opens the full-screen player.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../ui/ui.dart';

/// Shadow that keeps text on media readable (D18: `0 0 3px #000`).
List<Shadow> feedMediaShadow(StashPalette p) => <Shadow>[
  Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
];

/// Marker segments for the seek bar (D26); none → one rail.
List<RibbonMarker> feedMarkers(SceneDetail? detail) {
  if (detail == null || detail.markers.isEmpty) return const <RibbonMarker>[];
  final double? d = detail.card.durationSeconds;
  if (d == null || d <= 0) return const <RibbonMarker>[];
  return <RibbonMarker>[
    for (final SceneMarkerCard m in detail.markers)
      if (m.seconds > 0 && m.seconds < d)
        RibbonMarker(position: m.seconds / d, label: m.displayTitle),
  ];
}

/// A button on a Feed video: a white shadowed icon (no box behind it,
/// like YouTube's inline controls) with a 48 dp touch target.
class FeedMediaButton extends StatelessWidget {
  const FeedMediaButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.backdrop = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// A soft dark disc behind the icon (the mute toggle on a playing
  /// video, where no scrim is drawn).
  final bool backdrop;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Widget glyph = Icon(
      icon,
      size: backdrop ? StashTokens.iconXs + 2 : StashTokens.iconMd,
      color: p.mediaInk,
      shadows: backdrop ? null : feedMediaShadow(p),
    );
    return StashPressable(
      onTap: onTap,
      semanticLabel: label,
      tooltip: label,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.minTouchTarget / 2),
      ),
      child: SizedBox.square(
        dimension: StashTokens.minTouchTarget,
        child: Center(
          child: backdrop
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.mediaPill,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: StashTokens.inlineButtonVisual,
                    child: Center(child: glyph),
                  ),
                )
              : glyph,
        ),
      ),
    );
  }
}
