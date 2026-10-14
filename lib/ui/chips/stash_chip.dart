import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';
import '../icons/saved_navigation_icon.dart';

/// Filter / input chip (prototype `.chip`, `.chip.active`, `.chip .x`).
///
/// Two modes, never both:
/// * filter chip — [onSelected] toggles [selected]. Selected draws the soft
///   accent fill, accent border and a leading check (shape cue, not only
///   color); the fill/border change runs 240 ms on the emphasized curve.
/// * removable chip — [onRemove] set: the whole chip removes it and shows a
///   trailing close glyph; [removeSemanticLabel] names the action.
///
/// States: default, pressed (0.96), focused, hovered, selected, disabled
/// (no callback).
///
/// Deviation from the prototype: the selected label stays primary text
/// instead of accent text, because accent on the soft fill measures ≈3.7:1
/// on cards (below the 4.5:1 text floor).
class StashChip extends StatelessWidget {
  const StashChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onRemove,
    this.removeSemanticLabel,
    this.small = false,
    this.savedIcon = false,
    this.savedFilled = false,
    this.semanticLabel,
  }) : assert(
         onSelected == null || onRemove == null,
         'A chip is either a filter chip or a removable chip.',
       );

  final String label;
  final IconData? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onRemove;

  /// Announced action for removable chips (for example "Remove filter
  /// Rating").
  final String? removeSemanticLabel;

  /// 24 dp visual (prototype `.chip.sm`).
  final bool small;
  final bool savedIcon;

  /// With [savedIcon]: draw the filled Saved glyph (a saved filter that is
  /// already applied), not the outline.
  final bool savedFilled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final bool isFilter = onRemove == null;
    final bool on = isFilter && selected;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    final TextStyle style =
        ((small ? texts.labelMedium : texts.labelLarge) ?? const TextStyle())
            .copyWith(color: on ? p.onSelected : p.textPrimary);

    final IconData? lead = on ? Icons.check_rounded : icon;
    final Widget content = Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (lead != null || savedIcon)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: StashTokens.space1,
                ),
                // A selected filter chip keeps its check mark in both icon
                // styles; the Saved artwork is only the unselected lead.
                child: savedIcon && !on
                    ? SavedNavigationIcon(
                        selected: selected || savedFilled,
                        size: StashTokens.iconXs,
                        color: p.textMuted,
                        classicIcon: lead ?? Icons.bookmark_outline_rounded,
                      )
                    : Icon(
                        lead,
                        size: StashTokens.iconXs,
                        color: on ? p.selectedIcon : p.textMuted,
                      ),
              ),
            ),
          TextSpan(text: label),
          if (!isFilter)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: StashTokens.space1,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: StashTokens.iconXs,
                  color: p.textMuted,
                ),
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );

    final Widget visual = AnimatedContainer(
      duration: StashMotion.of(context, StashTokens.durState),
      curve: StashTokens.easeEmphasized,
      constraints: BoxConstraints(
        minHeight: small ? StashTokens.chipHeightSm : StashTokens.chipHeight,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: small ? StashTokens.space2 : StashTokens.space3,
      ),
      decoration: BoxDecoration(
        color: on ? p.selectedFill : Colors.transparent,
        borderRadius: radius,
        border: Border.all(color: on ? p.selectedBorder : p.outline),
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: content),
    );

    return StashPressable(
      stateLayerScale: on ? p.filledStateLayerScale : 1,
      onTap:
          onRemove ??
          (onSelected == null ? null : () => onSelected!(!selected)),
      semanticLabel: isFilter
          ? (semanticLabel ?? label)
          : (removeSemanticLabel ?? label),
      selected: isFilter && onSelected != null ? selected : null,
      borderRadius: radius,
      excludeSemantics: true,
      child: visual,
    );
  }
}

/// Entity link chip inside the metadata ribbon strip (tablet
/// `.ribbon-strip .ctx-chip`): performer / tag / group / studio hop.
class ContextChip extends StatelessWidget {
  const ContextChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  /// Defaults to [label]; callers can add the entity kind.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusLg),
    );
    final TextStyle style =
        (Theme.of(context).textTheme.labelMedium ?? const TextStyle()).copyWith(
          color: p.textPrimary,
        );
    return StashPressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: semanticLabel ?? label,
      borderRadius: radius,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: p.fill, borderRadius: radius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.chipHeightSm,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space3,
              vertical: StashTokens.space1 / 2,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: StashTokens.space1,
                        ),
                        child: Icon(
                          icon,
                          size: StashTokens.iconXs,
                          color: p.textMuted,
                        ),
                      ),
                    ),
                    TextSpan(text: label),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Read-only count pill (prototype `.mcount`): icon + number, muted.
class CountPill extends StatelessWidget {
  const CountPill({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
  });

  final IconData icon;

  /// Display text (usually a formatted number).
  final String label;

  /// Full announced text (for example "3 tags").
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle style =
        (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).copyWith(
          color: p.textMuted,
          fontWeight: FontWeight.w600,
        );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.fill,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusLg),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space2,
            vertical: StashTokens.space1 / 2,
          ),
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: StashTokens.space1 / 2,
                    ),
                    child: Icon(
                      icon,
                      size: StashTokens.iconXs,
                      color: p.textMuted,
                    ),
                  ),
                ),
                TextSpan(text: label),
              ],
            ),
            maxLines: 1,
            style: style,
          ),
        ),
      ),
    );
  }
}

/// Data for one [CountPill] inside a card's counts row.
class CountSpec {
  const CountSpec({
    required this.icon,
    required this.label,
    required this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final String semanticLabel;
}

/// Row of [CountPill]s (prototype `.mcard .counts`). Empty list renders
/// nothing.
class CountsRow extends StatelessWidget {
  const CountsRow({super.key, required this.counts});

  final List<CountSpec> counts;

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: StashTokens.space1,
      runSpacing: StashTokens.space1,
      children: <Widget>[
        for (final CountSpec c in counts)
          CountPill(
            icon: c.icon,
            label: c.label,
            semanticLabel: c.semanticLabel,
          ),
      ],
    );
  }
}
