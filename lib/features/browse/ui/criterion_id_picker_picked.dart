// The Reels picker's picked-chips row (its fold to two lines, the width
// each chip is measured at, and the "+N more" / "Show less" buttons); split
// out of criterion_id_picker.dart. A move only: the same members, keys and
// formula.
part of 'criterion_id_picker.dart';

extension _IdPickerPicked on IdPickerState {
  /// The picked names as removable chips: the first [count] of them (all
  /// of them when null), then [after].
  Widget _pickedWrap(
    AppLocalizations l, {
    int? count,
    List<Widget> after = const <Widget>[],
  }) => Wrap(
    spacing: StashTokens.space2,
    runSpacing: StashTokens.space2,
    children: <Widget>[
      for (final IdLabel s in widget.selected.take(
        count ?? widget.selected.length,
      ))
        StashChip(
          key: ValueKey<String>('picked-${s.id}'),
          label: s.label ?? s.id,
          small: true,
          onRemove: () => _toggle(s),
          removeSemanticLabel: l.browseChipRemove(s.label ?? s.id),
        ),
      ...after,
    ],
  );

  /// The picked chips when there are any. Above the search box they are
  /// all shown. Under it ([IdPicker.pickedBelowSearch]) they show at most
  /// [IdPicker.pickedBelowLines] lines, then "+N more" for the rest, which
  /// shows them all in place ("Show less" folds them again).
  List<Widget> _picked(AppLocalizations l) {
    // No picks: the next picks start folded (no setState; see _pickedFolded).
    if (widget.selected.isEmpty) _pickedAll = false;
    if (!widget.showPicked || widget.selected.isEmpty) return const <Widget>[];
    const EdgeInsets pad = EdgeInsets.symmetric(
      horizontal: StashTokens.space4,
      vertical: StashTokens.space2,
    );
    if (!widget.pickedBelowSearch) {
      return <Widget>[
        Padding(
          key: const ValueKey<String>('picker-picked'),
          padding: pad,
          child: _pickedWrap(l),
        ),
      ];
    }
    // No scroll view here: the chips scroll with the page.
    return <Widget>[
      Padding(
        key: const ValueKey<String>('picker-picked'),
        padding: pad,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) =>
              _pickedFolded(context, l, box.maxWidth),
        ),
      ),
    ];
  }

  /// The picked chips under the search box in [width]: folded to two
  /// lines and "+N more", or all of them and "Show less" when expanded.
  Widget _pickedFolded(
    BuildContext context,
    AppLocalizations l,
    double width,
  ) {
    final List<IdLabel> picks = widget.selected;
    final ChipTextMeasure measure = ChipTextMeasure(
      context,
      Theme.of(context).textTheme.labelMedium ?? const TextStyle(),
    );
    final int fitting = chipsShownInLines(
      count: picks.length,
      width: width,
      spacing: StashTokens.space2,
      maxLines: IdPicker.pickedBelowLines,
      chipWidth: (int i) => _pickedChipWidth(
        measure.text(picks[i].label ?? picks[i].id),
        removable: true,
        inlineScale: measure.inlineScale,
      ),
      moreWidth: (int hidden) => _pickedChipWidth(
        measure.text(l.reelsFilterByMore(hidden)),
        removable: false,
        inlineScale: measure.inlineScale,
      ),
    );
    // Every pick fits in two lines: show them with no control. Clearing
    // _pickedAll here (no setState: this is the layout that decides it)
    // makes the next overflow fold again instead of expanding.
    if (fitting == picks.length) {
      _pickedAll = false;
      return _pickedWrap(l, count: picks.length);
    }
    final int shown = _pickedAll ? picks.length : fitting;
    final int hidden = picks.length - shown;
    return _pickedWrap(
      l,
      count: shown,
      after: <Widget>[
        if (hidden > 0)
          _PickedToggle(
            key: const ValueKey<String>('picker-picked-more'),
            label: l.reelsFilterByMore(hidden),
            semanticLabel: l.reelsFilterByMoreA11y(hidden),
            onTap: () => _showAllPicked(true),
          ),
        if (_pickedAll)
          _PickedToggle(
            key: const ValueKey<String>('picker-picked-less'),
            label: l.sceneShowLess,
            semanticLabel: l.sceneShowLess,
            onTap: () => _showAllPicked(false),
          ),
      ],
    );
  }

  /// Width of a picked chip whose label is [textWidth] wide, as laid out:
  /// the label, the cross and its gap when [removable] (a [StashChip]),
  /// the side padding and the edge, and at least one touch target. The
  /// cross and its gap sit in an inline span, which the text scale
  /// stretches by [inlineScale]; the padding and edge do not scale.
  static double _pickedChipWidth(
    double textWidth, {
    required bool removable,
    required double inlineScale,
  }) => math.max(
    StashTokens.minTouchTarget,
    textWidth +
        (removable
            ? (StashTokens.iconXs + StashTokens.space1) * inlineScale
            : 0) +
        2 * (StashTokens.space2 + 1),
  );
}

/// "+N more" and "Show less" under the Reels picker's chips: a chip
/// without a cross that is a button for its label.
class _PickedToggle extends StatelessWidget {
  const _PickedToggle({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle style =
        (Theme.of(context).textTheme.labelMedium ?? const TextStyle()).copyWith(
          color: p.textPrimary,
        );
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    return StashPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      borderRadius: radius,
      child: Container(
        constraints: const BoxConstraints(minHeight: StashTokens.chipHeightSm),
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space2),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: p.outline),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ),
    );
  }
}
