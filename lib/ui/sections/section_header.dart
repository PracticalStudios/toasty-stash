import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';
import '../foundation/pressable.dart';

/// Section / shelf header (prototype `.row-head`, `.carousel-head`):
/// title, muted count, optional expand chevron and trailing action.
///
/// * Announced as a heading; when [onTap] is set it is also a button and
///   reports [expanded] when that is non-null.
/// * Chevron turns 180° over 320 ms on the sheet curve when [expanded]
///   changes (MOTION-SPEC §4 Home); instant under reduced motion.
/// * Press: 0.97 + state layer; focus ring; disabled when [onTap] null.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.countLabel,
    this.onTap,
    this.expanded,
    this.trailing,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      StashTokens.gutterCompact,
      StashTokens.space3,
      StashTokens.gutterCompact,
      StashTokens.space2,
    ),
  });

  final String title;

  /// Formatted count shown after the title (caller formats the number).
  final String? countLabel;

  /// Tap on the header (expand in place on Home rows).
  final VoidCallback? onTap;

  /// Expanded state; null hides the chevron.
  final bool? expanded;

  /// Trailing action (for example a "See all" text button).
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final Widget label = Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: title,
            style: (texts.titleMedium ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (countLabel != null) ...<InlineSpan>[
            const WidgetSpan(child: SizedBox(width: StashTokens.space2)),
            TextSpan(
              text: countLabel,
              style: (texts.labelMedium ?? const TextStyle()).copyWith(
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
        if (expanded != null)
          AnimatedRotation(
            turns: expanded! ? 0.5 : 0,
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

    if (onTap != null) {
      head = StashPressable(
        onTap: onTap,
        semanticLabel: title,
        semanticValue: countLabel,
        pressScale: StashTokens.pressScaleCard,
        isHeader: true,
        expanded: expanded,
        excludeSemantics: true,
        child: Padding(padding: padding, child: head),
      );
    } else {
      head = Semantics(
        header: true,
        label: title,
        value: countLabel,
        excludeSemantics: true,
        child: Padding(padding: padding, child: head),
      );
    }

    if (trailing == null) return head;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(child: head),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: StashTokens.space2),
          child: trailing,
        ),
      ],
    );
  }
}
