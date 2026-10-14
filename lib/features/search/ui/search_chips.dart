/// Search's chips (D87.1, `mockups/decisions/search-redesign.html` 1-A):
/// the sticky kind row under the field (All · Scenes 8 · Performers 1 …)
/// and the plain chips used for entities and "Search in". Home's chip look
/// (option A): raised fill, the picked one light with dark text, 32 dp
/// high inside a 48 dp touch target, radius 8.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../state/search_controller.dart';

/// Opacity of a kind chip with no results (it can't be tapped).
const double searchChipDimOpacity = 0.38;

/// Largest text scale of a chip's label (D85 N12, review r1 #8): at 200 %
/// text the row used to show "All · Scenes 4 · Perform…"; capped at 1.3×
/// every chip stays readable.
const double searchChipMaxTextScale = 1.3;

/// Icon of a kind (the "Search in" chips and the entity chips).
IconData searchKindIcon(BrowseKind k) => switch (k) {
  BrowseKind.scene => Icons.movie_outlined,
  BrowseKind.performer => Icons.person_outline_rounded,
  BrowseKind.studio => Icons.business_rounded,
  BrowseKind.tag => Icons.sell_outlined,
  BrowseKind.gallery => Icons.photo_library_outlined,
  BrowseKind.image => Icons.image_outlined,
  BrowseKind.group => Icons.video_library_outlined,
  BrowseKind.marker => Icons.bookmark_border_rounded,
};

/// One chip: [label], an optional muted [count] after it and an optional
/// leading [icon]. [selected] draws it light with dark text.
class SearchChip extends StatelessWidget {
  const SearchChip({
    super.key,
    required this.label,
    required this.onTap,
    this.count,
    this.icon,
    this.selected = false,
    this.semanticLabel,
  });

  final String label;
  final String? count;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final Color bg = selected ? p.inverseSurface : p.raised;
    final Color fg = selected ? p.onInverseSurface : p.textPrimary;
    final Color muted = selected ? p.onInverseSurface : p.textMuted;
    final TextStyle style = (t.labelLarge ?? const TextStyle()).copyWith(
      color: fg,
      fontWeight: FontWeight.w500,
    );
    final Widget chip = Container(
      constraints: const BoxConstraints(minHeight: StashTokens.chipHeight),
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(StashTokens.space2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: StashTokens.iconXs, color: muted),
            const SizedBox(width: StashTokens.space1),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (count != null) ...<Widget>[
            const SizedBox(width: StashTokens.space1),
            Text(
              count!,
              maxLines: 1,
              style: style.copyWith(color: muted, fontWeight: FontWeight.w400),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: semanticLabel ?? label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(StashTokens.space2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Center(widthFactor: 1, child: chip),
        ),
      ),
    );
  }
}

/// Widths of the three skeleton chips drawn after "All" until the results
/// are revealed (the mock's 82, 108 and 72 dp).
const List<double> searchChipSkeletonWidths = <double>[82, 108, 72];

/// The sticky kind row (D92 Q4 A, Q5 A).
///
/// * Before a search ("Search in" with an empty field): All, then every
///   kind, no counts.
/// * While a search is on its way (until the reveal, D92 Q3 A): All and
///   three skeleton chips, so the row's place is held.
/// * With revealed results: All, then only the kinds that have results
///   (with their counts, [GlobalSearchState.chipKinds]), then Images and
///   Markers, which show no count until opened (D88.8).
///
/// With a kind picked, [trailing] (Sort and Filter, D92 Q5 A) is fixed at
/// the row's end and the chips scroll in the room left of it.
class SearchKindChips extends StatefulWidget {
  const SearchKindChips({
    super.key,
    required this.state,
    required this.onPick,
    this.gutter = StashTokens.gutterCompact,
    this.trailing,
  });

  final GlobalSearchState state;
  final ValueChanged<BrowseKind?> onPick;
  final double gutter;

  /// Fixed at the end of the row; the chips scroll under a short fade.
  final Widget? trailing;

  static const Key rowKey = ValueKey<String>('search-kind-chips');
  static const Key skeletonKey = ValueKey<String>('search-kind-chips-skeleton');

  @override
  State<SearchKindChips> createState() => _SearchKindChipsState();
}

class _SearchKindChipsState extends State<SearchKindChips> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _selected = GlobalKey();

  GlobalSearchState get state => widget.state;

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(SearchKindChips old) {
    super.didUpdateWidget(old);
    if (old.state.scope != state.scope ||
        (old.trailing == null) != (widget.trailing == null)) {
      _revealSelected();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A kind picked from a link ("All 8", "Search in") may sit beyond the
  /// room the fixed Sort and Filter leave: scroll its chip into view.
  void _revealSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = _selected.currentContext;
      if (!mounted || c == null || !_scroll.hasClients) return;
      Scrollable.ensureVisible(
        c,
        alignment: 0.5,
        duration: StashMotion.of(context, StashTokens.durFade),
        curve: StashTokens.easeEmphasized,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final double gutter = widget.gutter;
    final Widget? trailing = widget.trailing;
    final ValueChanged<BrowseKind?> onPick = widget.onPick;
    final bool searched = state.resultsForText;
    final bool waiting = searched && !state.revealed;
    final bool counted = searched && state.revealed;
    final Widget all = SearchChip(
      key: const ValueKey<String>('search-chip-all'),
      label: l.searchChipAll,
      selected: state.scope == null,
      onTap: () => onPick(null),
    );
    final List<Widget> chips = waiting
        ? <Widget>[
            all,
            for (final double w in searchChipSkeletonWidths)
              _SkeletonChip(width: w),
          ]
        : <Widget>[
            all,
            if (counted)
              for (final (BrowseKind, ChipSlot) e in state.chipSlots)
                switch (e.$2) {
                  ChipSlot.count => _kindChip(l, e.$1, state.countOf(e.$1)),
                  ChipSlot.pending => KeyedSubtree(
                    key: ValueKey<String>('search-chip-slot-${e.$1.segment}'),
                    child: _SkeletonChip(width: _slotWidth(context, l, e.$1)),
                  ),
                  ChipSlot.hole => _HoleChip(
                    key: ValueKey<String>('search-chip-slot-${e.$1.segment}'),
                    width: _slotWidth(context, l, e.$1),
                  ),
                }
            else
              for (final BrowseKind k in searchKinds) _kindChip(l, k, null),
          ];
    // At most ten chips: a plain scrolling row, every chip built, so a
    // picked one can always be brought into view.
    final Widget list = SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.only(
        start: gutter,
        end: trailing == null ? gutter : StashTokens.space2,
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < chips.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: StashTokens.space2),
            chips[i],
          ],
        ],
      ),
    );
    final Widget row = trailing == null
        ? list
        : Row(
            children: <Widget>[
              Expanded(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  // A mask: only the alpha matters (dstIn), so any opaque
                  // theme colour fading to transparent works.
                  shaderCallback: (Rect r) => LinearGradient(
                    colors: <Color>[
                      Theme.of(context).colorScheme.onSurface,
                      Colors.transparent,
                    ],
                    stops: <double>[0.92, 1],
                  ).createShader(r),
                  child: list,
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(end: gutter),
                child: trailing,
              ),
            ],
          );
    return SizedBox(
      key: waiting ? SearchKindChips.skeletonKey : SearchKindChips.rowKey,
      height: StashTokens.minTouchTarget,
      child: waiting
          ? SkeletonRegion(semanticLabel: l.searchLoading, child: row)
          : row,
    );
  }

  /// Room for [k]'s chip once counted: what the real chip measures with a
  /// two-digit count, so its answer fills the slot and the chips after it
  /// stay put (each extra digit of the real count moves them a few dp).
  double _slotWidth(BuildContext context, AppLocalizations l, BrowseKind k) {
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: searchChipMaxTextScale);
    final TextStyle base =
        Theme.of(context).textTheme.labelLarge ?? const TextStyle();
    double measure(String text, FontWeight w) => (TextPainter(
      text: TextSpan(
        text: text,
        style: base.copyWith(fontWeight: w),
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout()).width;
    return StashTokens.space3 * 2 +
        measure(BrowseStrings.kindPlural(l, k), FontWeight.w500) +
        StashTokens.space1 +
        measure('8', FontWeight.w400);
  }

  Widget _kindChip(AppLocalizations l, BrowseKind k, int? n) {
    final String name = BrowseStrings.kindPlural(l, k);
    final Widget chip = MediaQuery.withClampedTextScaling(
      maxScaleFactor: searchChipMaxTextScale,
      child: SearchChip(
        key: ValueKey<String>('search-chip-${k.segment}'),
        label: name,
        count: n == null || n == 0 ? null : BrowseStrings.number(l, n),
        selected: state.scope == k,
        semanticLabel: n == null ? name : l.searchChipSemantic(name, n),
        onTap: () => widget.onPick(k),
      ),
    );
    return state.scope == k ? KeyedSubtree(key: _selected, child: chip) : chip;
  }
}

/// The slot of a late kind that turned out empty. Content already shown
/// must not move (D92 Q3 A), so the slot stays as blank room; it is
/// dropped only when it lies beyond the visible row, where nothing shown
/// can move.
class _HoleChip extends StatefulWidget {
  const _HoleChip({super.key, required this.width});

  final double width;

  @override
  State<_HoleChip> createState() => _HoleChipState();
}

class _HoleChipState extends State<_HoleChip> {
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final RenderObject? o = context.findRenderObject();
      if (o is! RenderBox || !o.attached) return;
      final double left = o.localToGlobal(Offset.zero).dx;
      if (left >= MediaQuery.sizeOf(context).width) {
        setState(() => _collapsed = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: _collapsed ? 0 : widget.width);
}

/// A chip-shaped breathing block (32 dp high in the 48 dp row, radius 8).
class _SkeletonChip extends StatelessWidget {
  const _SkeletonChip({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Center(
    child: SkeletonBox(
      width: width,
      height: StashTokens.chipHeight,
      radius: StashTokens.space2,
    ),
  );
}
