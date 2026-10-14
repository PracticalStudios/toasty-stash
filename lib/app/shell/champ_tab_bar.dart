import 'package:flutter/material.dart';

import '../../ui/ui.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'window_class.dart';

/// One tab of [ChampTabBar].
class ChampTab {
  const ChampTab({
    required this.glyph,
    required this.label,
    required this.tooltip,
    this.onLongPress,
    this.longPressHint,
  });

  final ChampNavGlyph glyph;
  final String label;
  final String tooltip;

  /// Optional long-press action (Settings: the server chooser, O-F6).
  final VoidCallback? onLongPress;

  /// Screen-reader hint describing [onLongPress].
  final String? longPressHint;
}

/// Compact bottom bar (prototype `.tabbar` / `.tab`, owner finding O-F5).
///
/// Exactly [StashTabBarTokens.height] tall plus the system bottom inset,
/// with no other padding. Each tab column is the whole touch target
/// (≥ 48 dp): 6 dp top padding, a 64×32 pill (accent-soft when selected)
/// with a 22 dp icon, 2 dp gap, and a 12/500 label that scales down
/// instead of overflowing at large text sizes. Colors come from the
/// theme's [NavigationBarThemeData].
class ChampTabBar extends StatelessWidget {
  const ChampTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.toastIcons = true,
  });

  final List<ChampTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool toastIcons;

  /// Width of the centred group of tabs on tablets and desktops (D83.5,
  /// owner pick A: "full-width bar, buttons in a centred ~520 dp group",
  /// YouTube tablet style). The bar keeps its full-width background; only
  /// the five buttons move inward. Phones (below
  /// [WindowBreakpoints.medium]) keep the buttons spread across the whole
  /// width.
  static const double groupWidth = 520;

  @override
  Widget build(BuildContext context) {
    final NavigationBarThemeData theme = NavigationBarTheme.of(context);
    final StashPalette palette = StashPalette.of(context);
    final double inset = MediaQuery.paddingOf(context).bottom;
    final bool grouped =
        MediaQuery.sizeOf(context).width >= WindowBreakpoints.medium;
    final Widget row = Row(
      children: <Widget>[
        for (int i = 0; i < tabs.length; i++)
          Expanded(
            child: _TabButton(
              tab: tabs[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
              theme: theme,
              toastIcons: toastIcons,
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        height: StashTabBarTokens.height + inset,
        padding: EdgeInsets.only(bottom: inset),
        decoration: BoxDecoration(
          color: theme.backgroundColor ?? StashTabBarTokens.background,
          border: Border(
            top: BorderSide(
              color: palette.outlineVariant,
              width: StashTabBarTokens.separatorWidth,
            ),
          ),
        ),
        // D83.5: tablet/desktop buttons sit in one centred group; the bar
        // itself still spans the full width.
        child: grouped
            ? Center(child: SizedBox(width: groupWidth, child: row))
            : row,
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
    required this.theme,
    required this.toastIcons,
  });

  final ChampTab tab;
  final bool selected;
  final VoidCallback onTap;
  final NavigationBarThemeData theme;
  final bool toastIcons;

  @override
  Widget build(BuildContext context) {
    final Set<WidgetState> states = <WidgetState>{
      if (selected) WidgetState.selected,
    };
    final IconThemeData? iconTheme = theme.iconTheme?.resolve(states);
    final TextStyle? labelStyle = theme.labelTextStyle?.resolve(states);
    return StashPressable(
      onTap: onTap,
      onLongPress: tab.onLongPress,
      selected: selected,
      semanticLabel: tab.label,
      semanticHint: tab.longPressHint,
      excludeSemantics: true,
      tooltip: tab.tooltip,
      pressScale: StashTabBarTokens.pressScale,
      showStateLayer: false,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTabBarTokens.indicatorRadius),
      ),
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.only(top: StashTabBarTokens.topPadding),
          child: Column(
            children: <Widget>[
              AnimatedContainer(
                duration: StashMotion.of(context, StashTokens.durPressMax),
                alignment: Alignment.center,
                width: StashTabBarTokens.indicatorSize.width,
                height: StashTabBarTokens.indicatorSize.height,
                decoration: BoxDecoration(
                  color: selected ? theme.indicatorColor : null,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(StashTabBarTokens.indicatorRadius),
                  ),
                ),
                child: ChampNavIcon(
                  glyph: tab.glyph,
                  toast: toastIcons,
                  selected: selected,
                  size: iconTheme?.size ?? StashTabBarTokens.iconSize,
                  color: iconTheme?.color,
                ),
              ),
              const SizedBox(height: StashTabBarTokens.labelGap),
              // The label shrinks to the space left, so the bar height
              // never changes with the text size.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    style: labelStyle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
