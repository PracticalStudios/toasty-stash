import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'scene_detail_layout.dart';

/// Description with "Show more" for long text, capped at a readable width.
class SceneAbout extends StatefulWidget {
  const SceneAbout({super.key, required this.text});

  final String text;

  @override
  State<SceneAbout> createState() => _SceneAboutState();
}

class _SceneAboutState extends State<SceneAbout> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool long = widget.text.length > SceneDetailLayout.aboutClampChars;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: StashTokens.readableMaxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            widget.text,
            key: const ValueKey<String>('scene-about'),
            maxLines: long && !_open ? SceneDetailLayout.aboutClampLines : null,
            overflow: long && !_open ? TextOverflow.ellipsis : null,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (long)
            StashButton(
              key: const ValueKey<String>('scene-about-toggle'),
              label: _open ? l.sceneShowLess : l.sceneShowMore,
              variant: StashButtonVariant.text,
              size: StashButtonSize.small,
              onPressed: () => setState(() => _open = !_open),
            ),
        ],
      ),
    );
  }
}

/// Section title + body with the screen's horizontal gutter.
class SceneSection extends StatelessWidget {
  const SceneSection({
    super.key,
    required this.title,
    required this.child,
    this.gutter = StashTokens.gutterCompact,
    this.countLabel,
  });

  final String title;
  final String? countLabel;
  final Widget child;
  final double gutter;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      SectionHeader(
        title: title,
        countLabel: countLabel,
        padding: EdgeInsetsDirectional.fromSTEB(
          gutter,
          StashTokens.space4,
          gutter,
          StashTokens.space2,
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: child,
      ),
    ],
  );
}

/// Section whose body opens and closes from its header (prototype
/// `.morerow`: File info, History on the phone).
class SceneCollapsibleSection extends StatelessWidget {
  const SceneCollapsibleSection({
    super.key,
    required this.title,
    required this.open,
    required this.onToggle,
    required this.child,
    this.gutter = StashTokens.gutterCompact,
    this.countLabel,
  });

  final String title;
  final String? countLabel;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;
  final double gutter;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      SectionHeader(
        title: title,
        countLabel: countLabel,
        expanded: open,
        onTap: onToggle,
        padding: EdgeInsetsDirectional.fromSTEB(
          gutter,
          StashTokens.space3,
          gutter,
          StashTokens.space3,
        ),
      ),
      if (open)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: child,
        ),
    ],
  );
}

/// One tab of the tablet detail pane.
class SceneTab {
  const SceneTab(this.id, this.label);
  final String id;
  final String label;
}

/// Tab strip (tablet `.tabs`): scrolls sideways when the labels don't fit
/// (200% text), selected tab underlined in the action color.
class SceneTabBar extends StatelessWidget {
  const SceneTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.gutter = StashTokens.gutterCompact,
  });

  final List<SceneTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle base =
        Theme.of(context).textTheme.titleSmall ?? const TextStyle();
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('scene-tab-bar'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < tabs.length; i++)
              StashPressable(
                key: ValueKey<String>('scene-tab-${tabs[i].id}'),
                semanticLabel: tabs[i].label,
                selected: i == selected,
                excludeSemantics: true,
                onTap: () => onSelected(i),
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: StashTokens.space3,
                          vertical: StashTokens.space3,
                        ),
                        child: Text(
                          tabs[i].label,
                          style: base.copyWith(
                            color: i == selected ? p.textPrimary : p.textMuted,
                            fontWeight: i == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: StashTokens.focusRingWidth,
                        child: i == selected
                            ? ColoredBox(color: p.action)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
