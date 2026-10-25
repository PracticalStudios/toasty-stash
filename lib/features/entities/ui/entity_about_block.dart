import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/entity_detail.dart';
import 'entity_channel_header.dart' show EntityChannelLayout;
import 'entity_facts.dart';

/// A studio page's About as a folding block under the header (D251 Q2a A,
/// in place of the About chip). Folded, it is a bordered About row with
/// the description's first line (or what the block holds) and a down arrow
/// (Q2b B); open, the row's arrow points up, the block lists everything
/// About had minus the Performers shelf (Q2c A) and "less" at its end
/// folds it. The page opens it folded every time (Q2d A).
class EntityAboutBlock extends StatelessWidget {
  const EntityAboutBlock({
    super.key,
    required this.summary,
    required this.open,
    required this.onToggle,
    required this.children,
    required this.gutter,
    required this.wide,
  });

  /// The folded row's second line.
  final String summary;
  final bool open;

  /// Folds or opens the block; null: always open (a studio with no content
  /// chips, whose page has nothing else to show), with no arrow or "less".
  final VoidCallback? onToggle;

  /// The open block's sections, each with [gutter] of its own.
  final List<Widget> children;
  final double gutter;

  /// Wide (tablet) layout: held to the header's content width.
  final bool wide;

  static const Key rowKey = ValueKey<String>('entity-about-row');
  static const Key bodyKey = ValueKey<String>('entity-about-block');
  static const Key lessKey = ValueKey<String>('entity-about-less');
  static const Key summaryKey = ValueKey<String>('entity-about-summary');

  /// The row's padding above and below its text.
  static const double _rowPadV = StashTokens.space2;

  /// The row's border width; the Ink decoration pads its child by it.
  static const double _borderWidth = 1;

  /// The row's title style (the text theme's titleSmall, weight 600).
  static TextStyle? _titleStyle(TextTheme t, StashPalette p) =>
      t.titleSmall?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600);

  /// The folded row's height in [context] (its padding plus the title line
  /// and the summary line, measured through the same text scaler as the
  /// row), so the loading look holds the chip bar where the real row puts
  /// it at any text size (D172).
  static double foldedRowHeight(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final StashPalette p = StashPalette.of(context);
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection dir = Directionality.of(context);
    double line(TextStyle? style) {
      final TextPainter tp = TextPainter(
        text: TextSpan(text: 'Ag', style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final double h = tp.height;
      tp.dispose();
      return h;
    }

    final double h =
        (_rowPadV + _borderWidth) * 2 +
        line(_titleStyle(t, p)) +
        line(t.bodyMedium);
    // The 48 dp minimum is inside the border, like the row's own.
    const double min = StashTokens.minTouchTarget + _borderWidth * 2;
    return h < min ? min : h;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final bool foldable = onToggle != null;
    final Widget row = Padding(
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, StashTokens.space2),
      child: MergeSemantics(
        child: Semantics(
          button: foldable,
          expanded: foldable ? open : null,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: rowKey,
              onTap: onToggle,
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.radiusMd),
              ),
              child: Ink(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: open && foldable ? p.action : p.outline,
                    width: _borderWidth,
                  ),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(StashTokens.radiusMd),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: StashTokens.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: StashTokens.space3,
                      vertical: _rowPadV,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                l.sceneSectionAbout,
                                style: _titleStyle(t, p),
                              ),
                              if (!open)
                                Text(
                                  summary,
                                  key: summaryKey,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyMedium?.copyWith(
                                    color: p.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (foldable) ...<Widget>[
                          const SizedBox(width: StashTokens.space2),
                          ExcludeSemantics(
                            child: Icon(
                              open
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              color: p.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final Widget block = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        row,
        if (open)
          Column(
            key: bodyKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ...children,
              // The pair of the header's "more": body size, text colour,
              // weight 600, its text on the block's text edge, a 48 dp target.
              if (foldable)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    gutter,
                    0,
                    gutter,
                    StashTokens.space2,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      button: true,
                      child: InkWell(
                        key: lessKey,
                        onTap: onToggle,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(StashTokens.radiusSm),
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: StashTokens.minTouchTarget,
                            minWidth: StashTokens.minTouchTarget,
                          ),
                          child: Align(
                            widthFactor: 1,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              l.entityAboutLess,
                              style: t.bodyMedium?.copyWith(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
    if (!wide) return block;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: EntityChannelLayout.maxContentWidth,
        ),
        child: block,
      ),
    );
  }
}

/// The folded About row's line for studio [d]: the description's first
/// line, else what the block holds ("Parent studio, details, links"), in
/// the block's order (D251).
String studioAboutSummary(AppLocalizations l, StudioEntity d) {
  final String? about = entityAbout(d);
  if (about != null) {
    return about
        .split('\n')
        .map((String s) => s.trim())
        .firstWhere((String s) => s.isNotEmpty, orElse: () => about);
  }
  final StudioDetail s = d.detail;
  // (label, a plain word that reads lower case inside the line). "Stash
  // IDs" names Stash itself and keeps its capitals.
  final List<(String, bool)> parts = <(String, bool)>[
    if (s.aliases.isNotEmpty) (l.entityAboutPartAliases, true),
    if (s.card.parent != null) (l.entityParentStudio, true),
    if (s.children.isNotEmpty) (l.entityChildStudios, true),
    if (s.card.tags.isNotEmpty) (l.entityTags, true),
    if (entityKeyFacts(l, d).any((EntityFact f) => f.value.isNotEmpty))
      (l.sceneSectionDetails, true),
    if (entityUrls(d).isNotEmpty) (l.sceneSectionLinks, true),
    if (entityCustomFields(d).isNotEmpty) (l.sceneSectionCustomFields, true),
    if (entityStashIds(d).isNotEmpty) (l.sceneSectionStashIds, false),
  ];
  if (parts.isEmpty) return l.entitySectionMore;
  return <String>[
    parts.first.$1,
    for (final (String part, bool plain) in parts.skip(1))
      plain ? part.substring(0, 1).toLowerCase() + part.substring(1) : part,
  ].join(', ');
}
