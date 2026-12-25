import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../badges/badges.dart';
import '../foundation/pressable.dart';
import '../icons/saved_navigation_icon.dart';
import '../states/spinner.dart';

/// Ink roles for [StashIconButton] (prototype `.iconbtn`, `.muted`,
/// `.danger`; `.btn.icon` for the filled/tonal circles).
enum StashIconButtonVariant { plain, muted, danger, filled, tonal }

/// Icon-only button. [semanticLabel] is required and doubles as the hover
/// tooltip, so no icon is ever shape-only (DESIGN-SYSTEM §4 "icon-only
/// ambiguity").
///
/// States: default, pressed, focused, hovered, disabled ([onPressed] null),
/// selected (toggle: [selected] non-null → announced as toggled, and
/// [selectedIcon] gives a shape change, not only a color change), loading
/// ([loading] → spinner replaces the icon, taps ignored, not dimmed,
/// [loadingSemanticLabel] announced), and an optional [badgeCount].
class StashIconButton extends StatelessWidget {
  const StashIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = StashIconButtonVariant.plain,
    this.small = false,
    this.savedIcon = false,
    this.selected,
    this.selectedIcon,
    this.badgeCount = 0,
    this.badgeSemanticLabel,
    this.focusNode,
    this.loading = false,
    this.loadingSemanticLabel,
    this.glyphSize,
  });

  /// The icon's size when not the button size's own.
  final double? glyphSize;

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final StashIconButtonVariant variant;

  /// 32 dp visual instead of 40 (prototype `.iconbtn.sm`); target stays 48.
  final bool small;
  final bool savedIcon;

  /// Toggle state; null means this is not a toggle.
  final bool? selected;
  final IconData? selectedIcon;

  /// Counter dot (hidden at 0).
  final int badgeCount;
  final String? badgeSemanticLabel;
  final FocusNode? focusNode;

  /// Work started by this button is running: spinner, taps ignored.
  final bool loading;

  /// Announced while [loading] (for example "Loading the list").
  final String? loadingSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final bool on = selected ?? false;
    final (Color bg, Color fg) = switch (variant) {
      StashIconButtonVariant.plain => (Colors.transparent, p.textPrimary),
      StashIconButtonVariant.muted => (Colors.transparent, p.textMuted),
      StashIconButtonVariant.danger => (Colors.transparent, p.dangerInk),
      StashIconButtonVariant.filled => (p.primaryFill, p.onPrimaryFill),
      StashIconButtonVariant.tonal => (p.fill, p.textPrimary),
    };
    final Color ink = on && variant != StashIconButtonVariant.filled
        ? p.action
        : fg;
    final Color fill = on && bg == Colors.transparent ? p.actionSoft : bg;
    final double box = small
        ? StashTokens.chipHeight
        : StashTokens.buttonHeight;
    final double glyph =
        glyphSize ?? (small ? StashTokens.iconXs : StashTokens.iconSm);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusLg),
    );

    Widget visual = DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: radius),
      child: SizedBox.square(
        dimension: box,
        child: Center(
          child: loading
              ? StashSpinner(size: glyph, color: ink)
              : savedIcon
              ? SavedNavigationIcon(
                  selected: on,
                  size: glyph,
                  color: ink,
                  classicIcon: on && selectedIcon != null
                      ? selectedIcon!
                      : icon,
                )
              : Icon(
                  on && selectedIcon != null ? selectedIcon : icon,
                  size: glyph,
                  color: ink,
                ),
        ),
      ),
    );
    if (badgeCount > 0) {
      visual = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          visual,
          PositionedDirectional(
            top: -StashTokens.space1,
            end: -StashTokens.space1,
            child: CounterBadge(
              count: badgeCount,
              semanticLabel: badgeSemanticLabel,
            ),
          ),
        ],
      );
    }

    return StashPressable(
      onTap: loading ? null : onPressed,
      dimWhenDisabled: !loading,
      stateLayerScale: variant == StashIconButtonVariant.filled
          ? p.filledStateLayerScale
          : 1,
      semanticHint: loading ? loadingSemanticLabel : null,
      semanticLabel: semanticLabel,
      semanticValue: badgeCount > 0 ? badgeSemanticLabel : null,
      toggled: selected,
      tooltip: semanticLabel,
      borderRadius: radius,
      excludeSemantics: true,
      focusNode: focusNode,
      child: visual,
    );
  }
}
