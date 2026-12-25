import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/pressable.dart';
import '../states/spinner.dart';

/// Button hierarchy (prototype `.btn` family: primary / tonal / outline /
/// ghost / danger).
enum StashButtonVariant {
  /// Solid accent — the one primary action on a surface.
  filled,

  /// Tonal fill — secondary actions (prototype default `.btn`).
  tonal,

  /// Transparent with an outline.
  outline,

  /// Text-only accent action (prototype `.btn.ghost`).
  text,

  /// Destructive: outline + danger ink (prototype `.btn.danger`).
  danger,
}

/// Visual sizes (prototype `.btn.sm` / `.btn` / `.btn.lg`). The touch
/// target is always at least 48 dp.
enum StashButtonSize { small, regular, large }

/// Labeled button. Every label, including the in-flight label, comes from
/// the caller (no literal text in components).
///
/// States: default, pressed (scale 0.96 + state layer), focused (outside
/// ring), hovered, disabled ([onPressed] null → dimmed, not announced as
/// enabled), loading ([loading] → spinner replaces the icon, taps ignored,
/// not dimmed, [loadingSemanticLabel] announced).
class StashButton extends StatelessWidget {
  const StashButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = StashButtonVariant.tonal,
    this.size = StashButtonSize.regular,
    this.icon,
    this.loading = false,
    this.loadingSemanticLabel,
    this.semanticLabel,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final StashButtonVariant variant;
  final StashButtonSize size;
  final IconData? icon;

  /// In-flight: shows a spinner and ignores taps.
  final bool loading;

  /// Announced while [loading] (for example "Saving").
  final String? loadingSemanticLabel;

  /// Overrides the announced label (defaults to [label]).
  final String? semanticLabel;

  /// Fill the available width.
  final bool expand;

  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;

    final (Color bg, Color fg, Color? border) = switch (variant) {
      StashButtonVariant.filled => (p.primaryFill, p.onPrimaryFill, null),
      StashButtonVariant.tonal => (p.fill, p.textPrimary, null),
      StashButtonVariant.outline => (
        Colors.transparent,
        p.textPrimary,
        p.outline,
      ),
      StashButtonVariant.text => (Colors.transparent, p.accentText, null),
      StashButtonVariant.danger => (Colors.transparent, p.dangerInk, p.danger),
    };

    final (double height, double padding, TextStyle? style) = switch (size) {
      StashButtonSize.small => (
        StashTokens.buttonHeightSm,
        StashTokens.space3,
        texts.labelMedium,
      ),
      StashButtonSize.regular => (
        StashTokens.buttonHeight,
        StashTokens.space4,
        texts.labelLarge,
      ),
      StashButtonSize.large => (
        StashTokens.buttonHeightLg,
        StashTokens.space5,
        texts.bodyLarge,
      ),
    };
    final double iconSize = size == StashButtonSize.large
        ? StashTokens.iconSm
        : StashTokens.iconXs;

    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );

    final Widget? lead = loading
        ? StashSpinner(size: iconSize, color: fg)
        : icon == null
        ? null
        : Icon(icon, size: iconSize, color: fg);

    final Widget text = Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (lead != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: StashTokens.space2,
                ),
                child: lead,
              ),
            ),
          TextSpan(text: label),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: (style ?? const TextStyle()).copyWith(
        color: fg,
        fontWeight: FontWeight.w500,
      ),
    );

    final Widget visual = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: border == null ? null : Border.all(color: border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height,
          minWidth: expand ? double.infinity : height,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: padding,
            vertical: StashTokens.space2,
          ),
          child: Center(
            widthFactor: expand ? null : 1,
            heightFactor: 1,
            child: text,
          ),
        ),
      ),
    );

    return StashPressable(
      onTap: loading ? null : onPressed,
      dimWhenDisabled: !loading,
      stateLayerScale: variant == StashButtonVariant.filled
          ? p.filledStateLayerScale
          : 1,
      borderRadius: radius,
      semanticLabel: semanticLabel ?? label,
      semanticHint: loading ? loadingSemanticLabel : null,
      excludeSemantics: true,
      focusNode: focusNode,
      autofocus: autofocus,
      child: visual,
    );
  }
}
