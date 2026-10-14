/// The "Filter by" section of the Reels Filter window (D229; mockup
/// `mockups/decisions/reels-filter-demo-2.html`, slides 2 and 7 to 11):
/// the heading with its own Clear, the picked performers, studios, groups
/// and tags as removable chips (each with its kind letter), first among
/// them the active saved filter when it is not pinned (a bookmark chip),
/// and the "Add or search" row that opens the picker page.
///
/// However many are picked, the chips take two lines at most; what does
/// not fit is counted by a "+N more" chip that opens the picker.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/criterion.dart' show IdLabel;
import '../domain/reels_picks.dart';
import 'reels_filter_chips.dart';

/// Chip label of [kind] (the picker's kind chips, a pick's TalkBack kind).
String reelsPickKindLabel(AppLocalizations l, ReelsPickKind kind) =>
    switch (kind) {
      ReelsPickKind.performer => l.browseKindPerformers,
      ReelsPickKind.studio => l.browseKindStudios,
      ReelsPickKind.group => l.browseKindGroups,
      ReelsPickKind.tag => l.browseKindTags,
    };

/// A section heading of the Filter window with its actions at the end
/// (Edit, Clear, Done). At large text the actions move under the heading
/// instead of squeezing it. Without actions it is the plain section label
/// ([AnchoredWindowSection]).
class ReelsWindowHeader extends StatelessWidget {
  const ReelsWindowHeader({
    super.key,
    required this.label,
    this.actions = const <Widget>[],
  });

  final String label;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    if (actions.isEmpty) return AnchoredWindowSection(label);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, StashTokens.space3, 8, 0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                color: p.textTertiary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.1,
              ),
            ),
          ),
          // Side by side; one under the other when they are too wide.
          Wrap(children: actions),
        ],
      ),
    );
  }
}

class ReelsFilterBySection extends StatelessWidget {
  const ReelsFilterBySection({
    super.key,
    required this.picks,
    required this.savedName,
    required this.onClear,
    required this.onRemovePick,
    required this.onRemoveSaved,
    required this.onOpen,
  });

  final ReelsPicks picks;

  /// Name of the active saved filter when it shows here (it is on and not
  /// pinned); null otherwise.
  final String? savedName;

  /// Removes the picks and the active saved filter; null when there is
  /// nothing to clear (the heading then has no Clear, as on slide 2).
  final VoidCallback? onClear;
  final void Function(ReelsPickKind kind, IdLabel item) onRemovePick;
  final VoidCallback onRemoveSaved;

  /// Opens the picker, on [kind] when given ("+N more": the kind of the
  /// first pick that did not fit).
  final ValueChanged<ReelsPickKind?> onOpen;

  /// The chips take this many lines at most.
  static const int maxLines = 2;

  static const double _spacing = StashTokens.space2;
  static const double _side = 12;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color accent = Theme.of(context).colorScheme.primary;
    final List<_Chip> chips = <_Chip>[
      if (savedName case final String name)
        _Chip(
          key: 'reels-filter-by-saved',
          label: name,
          semanticLabel: l.reelsFilterBySavedRemove(name),
          onTap: onRemoveSaved,
        ),
      for (final (ReelsPickKind kind, IdLabel item) in picks.entries)
        _Chip(
          key: 'reels-filter-by-${kind.name}-${item.id}',
          label: item.label ?? item.id,
          semanticLabel: l.reelsFilterByPickRemove(
            reelsPickKindLabel(l, kind),
            item.label ?? item.id,
          ),
          kind: kind,
          letter: reelsPickKindLabel(l, kind).characters.first.toUpperCase(),
          onTap: () => onRemovePick(kind, item),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsWindowHeader(
          label: l.reelsFilterBy,
          actions: <Widget>[
            if (onClear != null)
              TextButton(
                key: const ValueKey<String>('reels-filter-by-clear'),
                onPressed: onClear,
                child: Text(
                  l.reelsQuickClear,
                  semanticsLabel: l.reelsFilterByClearA11y,
                ),
              ),
          ],
        ),
        if (chips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _side),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) =>
                  _chips(context, l, chips, box.maxWidth),
            ),
          ),
        AnchoredWindowRow(
          key: const ValueKey<String>('reels-filter-picks'),
          onTap: () => onOpen(null),
          semanticLabel: l.reelsFilterByAddA11y(chips.length),
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded, size: 20, color: accent),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Text(
                  l.reelsFilterByAdd,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: accent, fontSize: 14.5),
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: p.textTertiary),
            ],
          ),
        ),
      ],
    );
  }

  /// The chips in two lines at most: all of them when they fit, else as
  /// many as leave room for "+N more" at the end of the second line.
  Widget _chips(
    BuildContext context,
    AppLocalizations l,
    List<_Chip> chips,
    double width,
  ) {
    final ChipTextMeasure measure = ChipTextMeasure(
      context,
      ReelsMarkChip.labelStyle(context),
    );
    final int shown = chipsShownInLines(
      count: chips.length,
      width: width,
      spacing: _spacing,
      maxLines: maxLines,
      chipWidth: (int i) => ReelsMarkChip.widthFor(
        measure.text(chips[i].label),
        hasMark: true,
        removable: true,
      ),
      moreWidth: (int hidden) => ReelsMarkChip.widthFor(
        measure.text(l.reelsFilterByMore(hidden)),
        hasMark: false,
        removable: false,
      ),
    );
    final int hidden = chips.length - shown;
    return Wrap(
      key: const ValueKey<String>('reels-filter-by-chips'),
      spacing: _spacing,
      runSpacing: StashTokens.space1,
      children: <Widget>[
        for (final _Chip c in chips.take(shown))
          ReelsMarkChip(
            key: ValueKey<String>(c.key),
            label: c.label,
            semanticLabel: c.semanticLabel,
            mark: c.kind == null
                ? ReelsChipMark.bookmark
                : ReelsChipMark.letter,
            letter: c.letter,
            dashed: c.kind == null,
            removable: true,
            onTap: c.onTap,
          ),
        if (hidden > 0)
          ReelsMarkChip(
            key: const ValueKey<String>('reels-filter-by-more'),
            label: l.reelsFilterByMore(hidden),
            semanticLabel: l.reelsFilterByMoreA11y(hidden),
            onTap: () => onOpen(chips[shown].kind),
          ),
      ],
    );
  }
}

class _Chip {
  const _Chip({
    required this.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.kind,
    this.letter,
  });

  final String key;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  /// Null for the saved filter's chip.
  final ReelsPickKind? kind;
  final String? letter;
}
