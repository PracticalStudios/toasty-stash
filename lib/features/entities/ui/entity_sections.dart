import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'entity_detail_layout.dart';

/// Description with "Show more" for long text, capped at a readable width.
class EntityAbout extends StatefulWidget {
  const EntityAbout({super.key, required this.text});

  final String text;

  @override
  State<EntityAbout> createState() => _EntityAboutState();
}

class _EntityAboutState extends State<EntityAbout> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool long = widget.text.length > EntityDetailLayout.aboutClampChars;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: StashTokens.readableMaxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            widget.text,
            key: const ValueKey<String>('entity-about'),
            maxLines: long && !_open
                ? EntityDetailLayout.aboutClampLines
                : null,
            overflow: long && !_open ? TextOverflow.ellipsis : null,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (long)
            StashButton(
              key: const ValueKey<String>('entity-about-toggle'),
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

/// "Include sub-studio / sub-tag content" switch (prototype `.srow`).
class EntityIncludeChildrenRow extends StatelessWidget {
  const EntityIncludeChildrenRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.gutter = StashTokens.gutterCompact,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, StashTokens.space3, gutter, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.all(
            Radius.circular(StashTokens.radiusMd),
          ),
        ),
        child: MergeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: StashTokens.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space3,
                vertical: StashTokens.space1,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  Switch(
                    key: const ValueKey<String>('entity-include-children'),
                    value: value,
                    onChanged: onChanged,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Section title + body with the screen's horizontal gutter.
class EntitySection extends StatelessWidget {
  const EntitySection({
    super.key,
    required this.title,
    required this.child,
    this.gutter = StashTokens.gutterCompact,
  });

  final String title;
  final Widget child;
  final double gutter;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      SectionHeader(
        title: title,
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
/// `.morerow`).
class EntityCollapsibleSection extends StatelessWidget {
  const EntityCollapsibleSection({
    super.key,
    required this.title,
    required this.open,
    required this.onToggle,
    required this.child,
    this.gutter = StashTokens.gutterCompact,
  });

  final String title;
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
