/// The "Filter by" section of the Reels Filter window (D229, D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`): the heading with
/// "Clear all" (one line, the app's text button), then Browse's Saved
/// chip (D252 blueprint, D253 Q3 B) and the active filters as the Reels
/// pick chips (D253 Q4 A), and under them, while a saved filter is on,
/// what it does: "applies as one block" or "Changed since saved".
///
/// However many filters are on, the chips take two lines at most; "+N
/// more" counts the rest and shows them all in place ("Show less" folds
/// them again). The chip added last never hides behind "+N more" and has
/// an accent ring until the next tap.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/filter_panel.dart' show FilterPanelChip;
import '../domain/reels_picks.dart';
import 'reels_filter_chips.dart';
import 'reels_filter_labels.dart';

/// A section heading of the Filter window with its actions at the end
/// (Clear all). At large text the actions move under the heading instead
/// of squeezing it. Without actions it is the plain section label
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
    required this.showLabel,
    required this.expanded,
    required this.lastAdded,
    required this.ring,
    required this.onClearAll,
    required this.onOpenSaved,
    required this.onOpen,
    required this.onPicks,
    required this.onExpand,
  });

  final ReelsPicks picks;

  /// Name of the active saved filter; null when none is on.
  final String? savedName;

  /// The heading shows (it steps aside while the keyboard is up).
  final bool showLabel;

  /// Every chip shows ("+N more" was tapped).
  final bool expanded;

  /// Key of the chip added last ([ReelsActiveChip.key]); it never hides.
  final String? lastAdded;

  /// [lastAdded] has its ring (until the next tap).
  final bool ring;

  /// Clear all: every filter and the saved filter; null when nothing is
  /// on (the heading then has no action).
  final VoidCallback? onClearAll;

  /// The Saved chip: the saved-filter list.
  final VoidCallback onOpenSaved;

  /// A chip: its editor.
  final ValueChanged<ReelsFilterView> onOpen;

  /// A chip's cross.
  final ValueChanged<ReelsPicks> onPicks;

  /// "+N more" (true) and "Show less" (false).
  final ValueChanged<bool> onExpand;

  /// The chips take this many lines at most.
  static const int maxLines = 2;

  static const double _spacing = StashTokens.space2;
  static const double _side = 12;

  /// Width of Browse's Saved chip for a name [textWidth] wide: 12 dp
  /// sides, the 18 dp bookmark and arrow with 4 dp gaps, the 1 dp edge,
  /// at most [FilterPanelChip.maxWidth].
  static double savedChipWidth(double textWidth) => math.min(
    FilterPanelChip.maxWidth,
    math.max(
      StashTokens.minTouchTarget,
      textWidth +
          2 * StashTokens.space3 +
          2 * (StashTokens.iconSm - 2 + StashTokens.space1) +
          2,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String? saved = savedName;
    final bool header = showLabel && onClearAll != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showLabel)
          ReelsWindowHeader(
            label: l.reelsFilterBy,
            actions: <Widget>[
              if (onClearAll != null)
                TextButton(
                  key: const ValueKey<String>('reels-filter-clear-all'),
                  onPressed: onClearAll,
                  child: Text(
                    l.reelsFilterClearAll,
                    maxLines: 1,
                    softWrap: false,
                    semanticsLabel: l.reelsFilterByClearA11y,
                  ),
                ),
            ],
          ),
        Padding(
          // The heading's 48 dp button already leaves room under it.
          padding: EdgeInsets.fromLTRB(_side, header ? 0 : 8, _side, 0),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) =>
                _chips(context, l, box.maxWidth),
          ),
        ),
        if (saved != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
            child: Text(
              picks.isEmpty ? l.reelsFilterBlock(saved) : l.reelsFilterChanged,
              key: const ValueKey<String>('reels-filter-saved-line'),
              style: TextStyle(
                fontSize: 12,
                color: picks.isEmpty
                    ? p.textTertiary
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }

  /// Browse's Saved chip, then the active filters in two lines at most:
  /// all of them when they fit, else as many as leave room for "+N more"
  /// at the end of the second line, the chip added last always among
  /// them.
  Widget _chips(BuildContext context, AppLocalizations l, double width) {
    final StashPalette p = StashPalette.of(context);
    final List<ReelsActiveChip> all = reelsActiveChips(l, picks);
    final ChipTextMeasure measure = ChipTextMeasure(
      context,
      ReelsMarkChip.labelStyle(context),
    );
    final ChipTextMeasure savedMeasure = ChipTextMeasure(
      context,
      Theme.of(context).textTheme.labelLarge ?? const TextStyle(),
    );
    final String savedLabel = savedName ?? l.reelsKindSaved;
    final double savedWidth = savedChipWidth(savedMeasure.text(savedLabel));
    double chipWidth(ReelsActiveChip c) => ReelsMarkChip.widthFor(
      measure.text(c.label),
      hasMark: true,
      removable: true,
    );
    double moreWidth(String label) => ReelsMarkChip.widthFor(
      measure.text(label),
      hasMark: false,
      removable: false,
    );
    final List<ReelsActiveChip> shown = expanded
        ? all
        : _fit(all, width, savedWidth, chipWidth, l, moreWidth);
    final int hidden = all.length - shown.length;
    final Widget savedChip = FilterPanelChip(
      key: const ValueKey<String>('reels-filter-saved'),
      label: savedLabel,
      saved: true,
      // On the raised window the panel's own fill would not show.
      fill: p.fill == p.raised ? p.fillStrong : p.fill,
      onTap: onOpenSaved,
      semanticLabel: savedName == null
          ? l.browseFilterSavedChip
          : l.browseChipSaved(savedName!),
    );
    return Wrap(
      key: const ValueKey<String>('reels-filter-by-chips'),
      spacing: _spacing,
      runSpacing: StashTokens.space1,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        savedChip,
        for (final ReelsActiveChip c in shown)
          ReelsMarkChip(
            key: ValueKey<String>('reels-filter-chip-${c.key}'),
            label: c.label,
            // Favorites and Unwatched are switches in the list: their
            // chips only remove.
            semanticLabel: c.view == ReelsFilterView.main
                ? c.label
                : l.reelsFilterChipA11y(c.kindLabel, c.label),
            mark: c.letter != null ? ReelsChipMark.letter : ReelsChipMark.icon,
            letter: c.letter,
            icon: c.icon,
            removable: true,
            removeLabel: l.browseChipRemove(c.label),
            ring: ring && c.key == lastAdded,
            onTap: () {
              if (c.view != ReelsFilterView.main) onOpen(c.view);
            },
            onRemove: () => onPicks(c.remove(picks)),
          ),
        if (hidden > 0)
          ReelsMarkChip(
            key: const ValueKey<String>('reels-filter-by-more'),
            label: l.reelsFilterByMore(hidden),
            semanticLabel: l.reelsFilterByMoreA11y(hidden),
            onTap: () => onExpand(true),
          )
        else if (expanded && _overflows(all, width, savedWidth, chipWidth))
          ReelsMarkChip(
            key: const ValueKey<String>('reels-filter-by-less'),
            label: l.reelsFilterShowLess,
            semanticLabel: l.reelsFilterShowLess,
            onTap: () => onExpand(false),
          ),
      ],
    );
  }

  /// Whether every chip together takes more than [maxLines] lines.
  bool _overflows(
    List<ReelsActiveChip> all,
    double width,
    double savedWidth,
    double Function(ReelsActiveChip) chipWidth,
  ) =>
      chipsShownInLines(
        count: all.length + 1,
        width: width,
        spacing: _spacing,
        maxLines: maxLines,
        chipWidth: (int i) => i == 0 ? savedWidth : chipWidth(all[i - 1]),
        moreWidth: (int _) => 0,
      ) <
      all.length + 1;

  /// The chips that fit in [maxLines] lines with the Saved chip first and
  /// "+N more" last. When the chip added last would be cut, the chips
  /// before it give way instead, so it stays in view.
  List<ReelsActiveChip> _fit(
    List<ReelsActiveChip> all,
    double width,
    double savedWidth,
    double Function(ReelsActiveChip) chipWidth,
    AppLocalizations l,
    double Function(String) moreWidth,
  ) {
    int count(List<ReelsActiveChip> order) =>
        chipsShownInLines(
          count: order.length + 1,
          width: width,
          spacing: _spacing,
          maxLines: maxLines,
          chipWidth: (int i) => i == 0 ? savedWidth : chipWidth(order[i - 1]),
          moreWidth: (int hidden) => moreWidth(l.reelsFilterByMore(hidden)),
        ) -
        1;
    final int k = math.max(0, count(all));
    if (k >= all.length) return all;
    final int last = all.indexWhere((ReelsActiveChip c) => c.key == lastAdded);
    if (last < k) return all.take(k).toList();
    // The chip added last takes the place of the ones before it, from the
    // end, until it fits.
    final ReelsActiveChip newest = all[last];
    final List<ReelsActiveChip> rest = <ReelsActiveChip>[
      for (int i = 0; i < all.length; i++)
        if (i != last) all[i],
    ];
    for (int before = math.min(k, rest.length); before >= 0; before--) {
      final List<ReelsActiveChip> order = <ReelsActiveChip>[
        ...rest.take(before),
        newest,
        ...rest.skip(before),
      ];
      final int fits = count(order);
      if (fits > before) return order.take(before + 1).toList();
    }
    return all.take(k).toList();
  }
}
