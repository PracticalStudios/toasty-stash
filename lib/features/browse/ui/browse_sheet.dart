import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';

/// Opens a Browse window (D58.10, D60.5: no drawers). [kind] decides the
/// shape: a short menu hangs as an anchored window from the control that
/// opened it (or [anchor]), a small form is a centred dialog, and long
/// content ([tall] alone asks for it) is a full page on phones and a side
/// panel on tablets. The window has a title row, the scrolling [body] and
/// an optional pinned [footer] of actions; [trailing] sits at the title
/// row's end. Back, Esc and a tap outside close it.
Future<T?> showBrowseSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder body,
  WidgetBuilder? footer,
  Widget? trailing,
  bool tall = false,
  StashWindowKind? kind,
  BuildContext? anchor,
  bool showTitle = true,
  double maxWidth = AnchoredWindowLook.maxWidth,
  bool bodyFlows = false,
}) => showStashWindow<T>(
  context,
  kind: kind ?? (tall ? StashWindowKind.page : StashWindowKind.menu),
  anchor: anchor,
  label: title,
  maxWidth: maxWidth,
  builder: (BuildContext window) => StashWindowFrame(
    title: title,
    trailing: trailing,
    showTitle: showTitle,
    bodyFlows: bodyFlows,
    footer: footer?.call(window),
    body: Builder(builder: body),
  ),
);

/// Section label inside a sheet or pane (prototype `.sheet-sec-title`).
class BrowseSectionLabel extends StatelessWidget {
  const BrowseSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: (Theme.of(context).textTheme.labelMedium ?? const TextStyle())
              .copyWith(color: p.textMuted, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// A selectable option row (prototype `.srow.sheet-opt`): label, optional
/// leading icon, check mark when chosen. 48 dp minimum height.
class BrowseOptionRow extends StatelessWidget {
  const BrowseOptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.savedIcon = false,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool savedIcon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    // In an anchored window or a dialog the rows take the window's inset
    // look (AnchoredWindowRow): rounded, a fill on the chosen one.
    final StashWindowPlace? place = StashWindow.placeOf(context);
    final bool inset =
        place == StashWindowPlace.anchored || place == StashWindowPlace.dialog;
    final BorderRadius radius = inset
        ? BorderRadius.circular(AnchoredWindowLook.radius - 2)
        : BorderRadius.zero;
    return StashPressable(
      onTap: onTap,
      semanticLabel: label,
      selected: selected,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: radius,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        margin: inset
            ? const EdgeInsets.symmetric(horizontal: 6, vertical: 1)
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: inset && selected ? p.fill : Colors.transparent,
          borderRadius: radius,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: inset ? 10 : StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                if (savedIcon)
                  SavedNavigationIcon(
                    selected: selected,
                    classicIcon: icon!,
                    size: StashTokens.iconSm,
                    color: p.textMuted,
                  )
                else
                  Icon(icon, size: StashTokens.iconSm, color: p.textMuted),
                const SizedBox(width: StashTokens.space3),
              ],
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: selected ? p.textPrimary : null,
                    fontWeight: selected ? FontWeight.w700 : null,
                  ),
                ),
              ),
              ?trailing,
              if (selected)
                Icon(
                  Icons.check_rounded,
                  size: StashTokens.iconSm,
                  color: p.action,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Reset to default" in a sort sheet's title row. It is always laid out:
/// while no sort is remembered it is a transparent copy that takes the
/// same room but cannot be seen, tapped, focused or read out. Picking a
/// direction is what makes the sort remembered, so mounting the button
/// then grew the title row (a 48 dp button beside a 20 dp title) and
/// pushed the Ascending/Descending switch away from under the finger
/// (D177). Keyed 'sort-reset-default' only while it is real.
class BrowseResetAction extends StatelessWidget {
  const BrowseResetAction({
    super.key,
    required this.visible,
    required this.label,
    required this.onPressed,
  });
  final bool visible;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Widget button = TextButton(
      key: visible ? const ValueKey<String>('sort-reset-default') : null,
      onPressed: visible ? onPressed : null,
      child: Text(label),
    );
    if (visible) return button;
    return ExcludeSemantics(
      child: ExcludeFocus(
        child: IgnorePointer(child: Opacity(opacity: 0, child: button)),
      ),
    );
  }
}
