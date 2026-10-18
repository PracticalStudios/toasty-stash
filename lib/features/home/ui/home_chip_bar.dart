/// The Home section chip row (D34, D36.2; `mockups/home-chips/`, option A
/// chip styling): "For you" first, then the server's saved front-page rows
/// in the web UI's order, then the row editor. D142 places Search and the
/// official mark in `HomeHeaderBar` above this row. The row hides and returns
/// with the shell's auto-hiding bars (D33 values).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'home_chip_enter.dart';

/// One chip of the row.
@immutable
class HomeChipSpec {
  const HomeChipSpec({required this.id, required this.label});

  final String id;
  final String label;
}

/// A compact action chip after the section chips (an entity page's sort
/// and filter, D59.3): icon-only when [label] is null, always read out as
/// [semanticLabel]. It is not a section: never selected.
@immutable
class HomeChipAction {
  const HomeChipAction({
    required this.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.label,
  });

  final Key key;
  final IconData icon;
  final String? label;
  final String semanticLabel;
  final VoidCallback? onTap;
}

class HomeChipBar extends StatefulWidget {
  const HomeChipBar({
    super.key,
    required this.chips,
    required this.selected,
    required this.onSelect,
    required this.onSearch,
    required this.onCustomize,
    this.onLongPress,
    this.rowsLoading = false,
    this.rowsArrived = true,
    this.onRetryRows,
    this.showSearch = true,
    this.showCustomize = true,
    this.dividerAfterFirst = true,
    this.chipKeyOf,
    this.semanticLabel,
    this.onReshuffle,
  }) : actions = const <HomeChipAction>[];

  /// The same bar on another page (an entity page's sections, D52.3): no
  /// search, no row editor, no divider after the first chip; chip keys
  /// from [chipKeyOf]; the row read out as [semanticLabel]; [actions]
  /// follow the chips after a thin divider (right after the last chip
  /// while the row fits, pinned at the bar's end once it scrolls).
  const HomeChipBar.sections({
    super.key,
    required this.chips,
    required this.selected,
    required this.onSelect,
    required Key Function(String id) this.chipKeyOf,
    required String this.semanticLabel,
    this.rowsLoading = false,
    this.actions = const <HomeChipAction>[],
  }) : onSearch = null,
       rowsArrived = true,
       onLongPress = null,
       onCustomize = null,
       onRetryRows = null,
       onReshuffle = null,
       showSearch = false,
       showCustomize = false,
       dividerAfterFirst = false;

  final List<HomeChipSpec> chips;
  final String selected;
  final ValueChanged<String> onSelect;

  /// D141: the Home For you chip's algorithm menu, also a custom action
  /// for TalkBack (Android's screen reader).
  /// Long press (or its TalkBack action) on the first chip. Gets the
  /// chip's own context so a window can hang under that chip (D141).
  final void Function(String id, BuildContext chipContext)? onLongPress;
  final VoidCallback? onSearch;

  /// Opens the row editor; null while the rows are not loaded.
  final VoidCallback? onCustomize;

  /// The rows are still loading (placeholder chips show).
  final bool rowsLoading;

  /// The rows have been read (Home: the rows are ready). When the bar is
  /// first built before that, the chips that come with the first arrival
  /// count as first shown: they appear in place, with no D245 join (owner
  /// 2026-10-18: nothing animates in right after a cold start). Chips
  /// added after that still join.
  final bool rowsArrived;

  /// The rows failed to load: a retry chip shows.
  final VoidCallback? onRetryRows;

  /// The shown row sorts randomly: a Reshuffle chip is offered (D66.3);
  /// null for any other sort and for "For you".
  final VoidCallback? onReshuffle;

  /// Whether the search button leads the bar (Home).
  final bool showSearch;

  /// Whether the row editor chip ends the row (Home).
  final bool showCustomize;

  /// Whether a thin divider follows the first chip (Home's "For you").
  final bool dividerAfterFirst;

  /// Key of chip [id]; null: [chipKey].
  final Key Function(String id)? chipKeyOf;

  /// What a screen reader calls the chip row; null: Home's label.
  final String? semanticLabel;

  /// Compact action chips after the sections (D59.3); none on Home.
  final List<HomeChipAction> actions;

  /// Widest label of an action chip (a sort name), so the pinned actions
  /// leave the sections room at 200% text.
  static const double maxActionLabelWidth = 96;

  static const Key searchButtonKey = ValueKey<String>('home-search');
  static const Key customizeButtonKey = ValueKey<String>('home-customize');
  static const Key reshuffleButtonKey = ValueKey<String>('home-reshuffle');
  static const Key chipRowKey = ValueKey<String>('home-chip-row');

  /// Key of chip [id].
  static Key chipKey(String id) => ValueKey<String>('home-chip-$id');

  /// Chip height at [context]'s text scale (O-F18, YouTube-compact): 32
  /// while the label's line fits with [StashTokens.space1] above and
  /// below it (up to about 140% text), then it grows with the text so a
  /// label is never clipped (200%).
  static double chipHeightOf(BuildContext context) => math.max(
    StashTokens.chipHeight,
    MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight +
        StashTokens.space1 * 2,
  );

  /// Bar content height: the chip with [StashTokens.space2] above and
  /// below it — 48 at 100% text, never under the 48 dp touch target. It
  /// is also the distance the bar travels when it hides (D36.1). The
  /// touch targets (48 dp) come from each control's hit area, not from
  /// padding around the chips.
  static double heightOf(BuildContext context) => math.max(
    StashTokens.minTouchTarget,
    chipHeightOf(context) + StashTokens.space2 * 2,
  );

  /// Gap between the bar and the first card (O-F18: tight).
  static const double listTopGap = StashTokens.space2;

  static const double _lineHeight = 1.4;

  static const double _fontSize = 14;

  /// Widest chip label; longer names are cut with "…".
  static const double maxLabelWidth = 200;

  /// Background of the bar and the status-bar strip above it.
  static Color background(BuildContext context) =>
      StashPalette.of(context).wall;

  @override
  State<HomeChipBar> createState() => _HomeChipBarState();
}

class _HomeChipBarState extends State<HomeChipBar> {
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};

  /// Chip ids shown so far, and those that joined after the first build
  /// (they come in with a fade and a width change, D245 Q2).
  final Set<String> _seen = <String>{};
  final Set<String> _joined = <String>{};

  /// Built before the rows arrived: their first arrival is a first showing.
  bool _awaitingRows = false;

  GlobalKey _keyOf(String id) => _keys.putIfAbsent(id, GlobalKey.new);

  @override
  void didUpdateWidget(HomeChipBar old) {
    super.didUpdateWidget(old);
    final bool firstArrival = _awaitingRows && widget.rowsArrived;
    if (firstArrival) _awaitingRows = false;
    for (final HomeChipSpec c in widget.chips) {
      if (_seen.add(c.id) && !firstArrival) _joined.add(c.id);
    }
    if (old.selected != widget.selected) _reveal(widget.selected);
  }

  @override
  void initState() {
    super.initState();
    _seen.addAll(widget.chips.map((HomeChipSpec c) => c.id));
    _awaitingRows = !widget.rowsArrived;
    _reveal(widget.selected);
  }

  /// Brings the selected chip to the middle of the row.
  void _reveal(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = _keys[id]?.currentContext;
      if (!mounted || c == null) return;
      // Not laid out (Home covered by a page of its stack at start or
      // restore, NAV-BUG-08): nothing to scroll yet.
      final RenderObject? box = c.findRenderObject();
      final ScrollableState? row = Scrollable.maybeOf(c);
      if (box is! RenderBox ||
          !box.hasSize ||
          row == null ||
          !row.position.hasContentDimensions) {
        return;
      }
      // Only the chip row scrolls: a bar pinned inside a page's list
      // (an entity page, D52.3) must not move that list.
      row.position.ensureVisible(
        box,
        alignment: 0.5,
        duration: StashMotion.of(context, StashTokens.durFade),
        curve: StashTokens.easeSheet,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final double height = HomeChipBar.heightOf(context);
    final List<Widget> chips = <Widget>[];
    // Per row child: the id of a section chip that joined after the first
    // build, else null.
    final List<String?> ids = <String?>[];
    void add(Widget w, [String? joinedId]) {
      chips.add(w);
      ids.add(joinedId);
    }

    for (int i = 0; i < widget.chips.length; i++) {
      final HomeChipSpec c = widget.chips[i];
      add(
        _Chip(
          key: _keyOf(c.id),
          chipKey: (widget.chipKeyOf ?? HomeChipBar.chipKey)(c.id),
          label: c.label,
          selected: c.id == widget.selected,
          onLongPress: widget.onLongPress != null && i == 0
              ? (BuildContext chipContext) =>
                    widget.onLongPress!(c.id, chipContext)
              : null,
          longPressLabel: l.homeForYouAlgorithmAction,
          onTap: () {
            if (c.id != widget.selected) StashHaptics.selection();
            widget.onSelect(c.id);
          },
        ),
        _joined.contains(c.id) ? c.id : null,
      );
      // The saved rows follow "For you" after a thin divider.
      if (widget.dividerAfterFirst &&
          i == 0 &&
          (widget.chips.length > 1 || widget.rowsLoading)) {
        add(
          Container(
            width: 1,
            height: HomeChipBar.chipHeightOf(context) * 0.7,
            color: p.outline,
          ),
        );
      }
    }
    if (widget.rowsLoading) {
      for (int i = 0; i < 3; i++) {
        add(
          SkeletonBox(
            key: ValueKey<String>('home-chip-skeleton-$i'),
            width: 88,
            height: HomeChipBar.chipHeightOf(context),
            radius: StashTokens.space2,
          ),
        );
      }
    }
    if (widget.onRetryRows != null) {
      add(
        _Chip(
          chipKey: const ValueKey<String>('home-chip-retry'),
          label: l.browseRetry,
          icon: Icons.refresh_rounded,
          selected: false,
          onTap: widget.onRetryRows!,
        ),
      );
    }
    if (widget.onReshuffle != null) {
      add(
        _Chip(
          chipKey: HomeChipBar.reshuffleButtonKey,
          icon: Icons.shuffle_rounded,
          semanticLabel: l.browseReshuffle,
          selected: false,
          onTap: widget.onReshuffle,
        ),
      );
    }
    if (widget.showCustomize) {
      add(
        _Chip(
          chipKey: HomeChipBar.customizeButtonKey,
          icon: Icons.tune_rounded,
          semanticLabel: l.homeCustomizeButton,
          selected: false,
          onTap: widget.onCustomize,
        ),
      );
    }
    final Widget row = Semantics(
      container: true,
      label: widget.semanticLabel ?? l.homeChipsLabel,
      // A handful of chips: all built, so each can be scrolled
      // into view.
      child: SingleChildScrollView(
        key: HomeChipBar.chipRowKey,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space2),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < chips.length; i++)
              if (ids[i] != null)
                // The gap travels with the joining chip, so the row
                // makes room without a jump.
                HomeChipEnter(
                  key: ValueKey<String>('home-chip-enter-${ids[i]}'),
                  gap: i > 0 ? StashTokens.space2 : 0,
                  // A chip selected while it joined was revealed at width
                  // 0: reveal it again at its full width.
                  onJoined: () {
                    if (mounted && widget.selected == ids[i]) {
                      _reveal(ids[i]!);
                    }
                  },
                  child: chips[i],
                )
              else ...<Widget>[
                if (i > 0) const SizedBox(width: StashTokens.space2),
                chips[i],
              ],
          ],
        ),
      ),
    );
    final List<HomeChipAction> actions = widget.actions;
    return Material(
      color: HomeChipBar.background(context),
      child: SizedBox(
        height: height,
        child: Row(
          children: <Widget>[
            if (widget.showSearch)
              StashIconButton(
                key: HomeChipBar.searchButtonKey,
                icon: Icons.search_rounded,
                semanticLabel: l.homeSearchButton,
                onPressed: widget.onSearch,
              )
            else
              const SizedBox(width: StashTokens.space2),
            // With actions the row only takes the chips' width, so the
            // actions follow the last chip until the row has to scroll.
            if (actions.isEmpty)
              Expanded(child: row)
            else ...<Widget>[
              Flexible(child: row),
              Container(
                width: 1,
                height: HomeChipBar.chipHeightOf(context) * 0.7,
                color: p.outline,
              ),
              const SizedBox(width: StashTokens.space1),
              for (final HomeChipAction a in actions)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: StashTokens.space1,
                  ),
                  child: _Chip(
                    chipKey: a.key,
                    label: a.label,
                    icon: a.icon,
                    semanticLabel: a.semanticLabel,
                    selected: false,
                    maxLabelWidth: HomeChipBar.maxActionLabelWidth,
                    onTap: a.onTap,
                  ),
                ),
            ],
            const SizedBox(width: StashTokens.space1),
          ],
        ),
      ),
    );
  }
}

/// A chip: raised fill; selected = light fill with dark text (YouTube,
/// option A). Icon-only chips carry a [semanticLabel].
class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.chipKey,
    required this.selected,
    required this.onTap,
    this.label,
    this.icon,
    this.semanticLabel,
    this.maxLabelWidth = HomeChipBar.maxLabelWidth,
    this.onLongPress,
    this.longPressLabel,
  });

  final Key chipKey;
  final double maxLabelWidth;
  final String? label;
  final IconData? icon;
  final String? semanticLabel;
  final bool selected;
  final VoidCallback? onTap;
  final ValueChanged<BuildContext>? onLongPress;
  final String? longPressLabel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color bg = selected ? p.inverseSurface : p.raised;
    final Color fg = selected ? p.onInverseSurface : p.textPrimary;
    final Duration d = StashMotion.of(context, StashTokens.durFade);
    final String? text = label;
    final String name = semanticLabel ?? text ?? '';
    // The window anchors on this chip on both paths: the touch and the
    // TalkBack action, which sends no pointer-down (D141).
    final VoidCallback? longPress = onLongPress == null
        ? null
        : () => onLongPress!(context);
    return Semantics(
      key: chipKey,
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: selected ? l.homeChipSelected(name) : name,
      // TalkBack's double-tap presses the chip (NAV-BUG-09).
      onTap: onTap,
      onLongPress: longPress,
      customSemanticsActions: longPress == null || longPressLabel == null
          ? null
          : <CustomSemanticsAction, VoidCallback>{
              CustomSemanticsAction(label: longPressLabel!): longPress,
            },
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: StashTokens.minTouchTarget,
          minHeight: StashTokens.minTouchTarget,
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: longPress,
          borderRadius: BorderRadius.circular(StashTokens.space2),
          child: Center(
            child: AnimatedContainer(
              duration: d,
              curve: StashTokens.easeSheet,
              constraints: BoxConstraints(
                minHeight: HomeChipBar.chipHeightOf(context),
                minWidth: StashTokens.chipHeight,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: text == null
                    ? StashTokens.space2
                    : StashTokens.space3,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(StashTokens.space2),
              ),
              // No `alignment` here: an aligned container fills the
              // 48 dp hit area, which drew 48 dp pills (O-F18). The row
              // centers its content inside the 32 dp pill instead.
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (icon != null)
                    Icon(icon, size: StashTokens.iconSm, color: fg),
                  if (icon != null && text != null)
                    const SizedBox(width: StashTokens.space1),
                  if (text != null)
                    AnimatedDefaultTextStyle(
                      duration: d,
                      style: TextStyle(
                        fontSize: HomeChipBar._fontSize,
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                      // Long row names end in "…" so a chip never
                      // fills the bar (200% text).
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxLabelWidth),
                        child: Text(
                          text,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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
