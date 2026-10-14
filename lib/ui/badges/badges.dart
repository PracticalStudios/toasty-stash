import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';

/// Color role of a [MediaBadge] — shape and text carry meaning, color only
/// reinforces it (ACCESSIBILITY-LOCALIZATION §1 non-color cues).
enum MediaBadgeTone { neutral, star, action, like }

/// Small pill drawn on media (prototype `.badge`, tablet `.count-ov`):
/// dark scrim, 20 dp tall, optional icon + text.
class MediaBadge extends StatelessWidget {
  const MediaBadge({
    super.key,
    this.label,
    this.icon,
    this.tone = MediaBadgeTone.neutral,
    this.semanticLabel,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;
  final MediaBadgeTone tone;

  /// Announced text; null leaves the badge to its parent's label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color ink = switch (tone) {
      MediaBadgeTone.neutral => p.textPrimary,
      MediaBadgeTone.star => p.star,
      MediaBadgeTone.action => p.action,
      MediaBadgeTone.like => p.like,
    };
    final TextStyle style =
        (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).copyWith(
          color: ink,
        );
    final Widget badge = DecoratedBox(
      decoration: BoxDecoration(
        color: p.mediaPill,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.radiusSm),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.badgeHeight,
          minWidth: StashTokens.badgeHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space1),
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                if (icon != null)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(icon, size: StashTokens.iconXs, color: ink),
                  ),
                if (icon != null && label != null)
                  const WidgetSpan(child: SizedBox(width: StashTokens.space1)),
                if (label != null) TextSpan(text: label),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ),
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: badge,
    );
  }
}

/// Numeric counter dot for icons (for example the active-filter count on
/// a collapsed filter rail, tablet NOTES §3). Hidden at zero. Values over
/// [max] show as "[max]+".
class CounterBadge extends StatelessWidget {
  const CounterBadge({
    super.key,
    required this.count,
    this.max = 99,
    this.semanticLabel,
  });

  final int count;
  final int max;

  /// Announced text (for example "3 filters active").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final StashPalette p = StashPalette.of(context);
    final String text = count > max ? '$max+' : '$count';
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.action,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusMd),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: StashTokens.iconXs,
            minHeight: StashTokens.iconXs,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space1),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                text,
                maxLines: 1,
                style:
                    (Theme.of(context).textTheme.labelSmall ??
                            const TextStyle())
                        .copyWith(
                          color: p.onAction,
                          fontWeight: FontWeight.w600,
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
