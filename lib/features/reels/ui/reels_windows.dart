/// Reels anchored windows (D60.4; D58.2, D58.10): the "Sort by" and
/// "Filter" pills at the top-right each open a small window **directly
/// under the pill**, not a bottom sheet. The window is a 12 dp rounded
/// surface in the theme's raised colour with a subtle shadow, capped at
/// ~60 % of the screen height and ~320 dp wide; its content scrolls inside
/// and never grows past the cap. Picking keeps the window open (D57.14);
/// a tap outside or back closes it. The sort window lists the sort keys
/// with a check on the active one plus the plain-language direction
/// toggle; the filter window holds the quick filters, the "Filter by"
/// section and the Loop and Auto-advance switches (D229).
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/browse_filter_domain.dart' show IdLabel, SortSpec;
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_strings.dart';
import '../domain/reels_domain.dart';
import 'reels_filter_by.dart';
import 'reels_quick_row.dart';
import 'reels_sheets.dart';

/// Sizes of an anchored Reels window (D60.4): the shared anchored window
/// ([AnchoredWindowLook], `lib/ui/windows/anchored_window.dart`).
abstract final class ReelsWindowLook {
  static const double radius = AnchoredWindowLook.radius;
  static const double maxWidth = AnchoredWindowLook.maxWidth;
  static const double maxHeightFraction = AnchoredWindowLook.maxHeightFraction;
  static const double margin = AnchoredWindowLook.margin;
  static const double comfortWidth = AnchoredWindowLook.comfortWidth;
  static const double elevation = AnchoredWindowLook.elevation;
  static const Duration open = AnchoredWindowLook.open;
  static const Offset anchorGap = AnchoredWindowLook.anchorGap;
  static const double rowMinHeight = AnchoredWindowLook.rowMinHeight;

  /// Key of the full-screen tap-outside barrier.
  static const String scrimKey = 'reels-window-scrim';
}

/// Sort name shown in the window and its labels.
String reelsSortName(AppLocalizations l, String key) =>
    key == ReelsSort.forYouKey
    ? l.forYouLabel
    : BrowseStrings.sortLabel(l, BrowseKind.scene, key);

/// Order text of the selected sort in plain words (D57.15): "Newest
/// first", "Z-A", ..., or null when the sort has no order (For you,
/// Random).
String? reelsOrderText(AppLocalizations l, SortSpec sort) {
  for (final ReelsSortOption o in ReelsSort.overlayOptions) {
    if (!ReelsSort.isSelected(sort, o)) continue;
    return switch (ReelsSort.directionLabel(sort, o)) {
      'A-Z' => l.reelsSortAz,
      'Z-A' => l.reelsSortZa,
      'ASC' => reelsDirectionText(l, o.key, ascending: true),
      'DESC' => reelsDirectionText(l, o.key, ascending: false),
      _ => null,
    };
  }
  return null;
}

/// What ascending or descending means for the sort [key]: dates read
/// "Oldest first" / "Newest first", lengths and sizes "Shortest" /
/// "Smallest first", counts and scores "Lowest" / "Highest first".
String reelsDirectionText(
  AppLocalizations l,
  String key, {
  required bool ascending,
}) => switch (key) {
  'created_at' || 'updated_at' || 'date' || 'last_played_at' =>
    ascending ? l.reelsSortOldestFirst : l.reelsSortNewestFirst,
  'duration' => ascending ? l.reelsSortShortestFirst : l.reelsSortLongestFirst,
  'filesize' => ascending ? l.reelsSortSmallestFirst : l.reelsSortLargestFirst,
  'play_count' =>
    ascending ? l.reelsSortLeastPlayedFirst : l.reelsSortMostPlayedFirst,
  _ => ascending ? l.reelsSortLowestFirst : l.reelsSortHighestFirst,
};

/// A Reels window anchored under its pill: the shared
/// [AnchoredWindowHost] with the Reels barrier key.
class ReelsAnchorHost extends StatelessWidget {
  const ReelsAnchorHost({
    super.key,
    required this.open,
    required this.shown,
    required this.link,
    required this.anchorKey,
    required this.windowKey,
    required this.child,
    required this.onDismiss,
  });

  final bool open;
  final bool shown;
  final LayerLink link;
  final GlobalKey anchorKey;
  final String windowKey;
  final Widget? child;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => AnchoredWindowHost(
    open: open,
    shown: shown,
    link: link,
    anchorKey: anchorKey,
    windowKey: windowKey,
    onDismiss: onDismiss,
    barrierKey: ReelsWindowLook.scrimKey,
    child: child,
  );
}

/// The shared window parts under their Reels names.
typedef ReelsWindowFrame = AnchoredWindowFrame;
typedef ReelsWindowRow = AnchoredWindowRow;
typedef ReelsWindowSection = AnchoredWindowSection;

/// A window row with a label and, under it, a small muted subtitle.
class ReelsWindowSwitch extends StatelessWidget {
  const ReelsWindowSwitch({
    super.key,
    required this.label,
    required this.sub,
    required this.value,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final String sub;
  final bool value;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return ReelsWindowRow(
      onTap: onTap,
      enabled: enabled,
      toggled: value,
      semanticLabel: label,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                ),
                // Two lines at most so a switch row stays compact at large
                // text; TalkBack reads the label and the switch state.
                Text(
                  sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textTertiary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: StashTokens.space3),
          ReelsSwitch(value: value),
        ],
      ),
    );
  }
}

/// The sort window: every sort key with a check on the active one, then
/// the plain-language direction toggle.
class ReelsSortWindow extends StatelessWidget {
  const ReelsSortWindow({super.key, required this.state, required this.onSort});

  final ReelsState state;
  final ValueChanged<ReelsSortOption> onSort;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SortSpec sort = state.sort;
    ReelsSortOption? selected;
    for (final ReelsSortOption o in ReelsSort.overlayOptions) {
      if (ReelsSort.isSelected(sort, o)) selected = o;
    }
    final String? order = reelsOrderText(l, sort);
    return ReelsWindowFrame(
      label: l.reelsSortBy,
      scrollKey: const ValueKey<String>('reels-sort-scroll'),
      header: order == null || selected == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ReelsWindowRow(
                key: const ValueKey<String>('reels-sort-order'),
                onTap: () => onSort(selected!),
                semanticLabel: l.reelsSortOrderFlip(order),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.swap_vert, size: 18, color: p.textPrimary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        order,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      children: <Widget>[
        for (final ReelsSortOption o in ReelsSort.overlayOptions)
          ReelsWindowRow(
            key: ValueKey<String>('reels-sort-${o.key}'),
            onTap: () => onSort(o),
            selected: ReelsSort.isSelected(sort, o),
            semanticLabel: reelsSortName(l, o.key),
            showCheck: ReelsSort.isSelected(sort, o),
            child: Text(
              reelsSortName(l, o.key),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ReelsSort.isSelected(sort, o)
                    ? p.textPrimary
                    : p.textMuted,
                fontSize: 14.5,
                fontWeight: ReelsSort.isSelected(sort, o)
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }
}

/// The filter window (D85.2, D229; mockup
/// `mockups/decisions/reels-filter-demo-2.html`): the quick filters on
/// top (the built-in toggles and the pinned saved filters), then the
/// "Filter by" section (the picked performers, studios, groups and tags,
/// the active saved filter when it is not pinned, and "Add or search",
/// which opens the picker page), then Loop and Auto-advance, and at the
/// bottom the way into the Reels settings. Everything applies
/// at once. Edit next to "Quick filters" swaps the content for the
/// row's edit mode until Done.
class ReelsFilterWindow extends StatefulWidget {
  const ReelsFilterWindow({
    super.key,
    required this.state,
    required this.onAllScenes,
    required this.onToggleLoop,
    required this.onToggleAutoAdvance,
    required this.onToggleQuick,
    required this.onClearQuick,
    required this.onMoreSettings,
    required this.onOpenPicks,
    required this.onPicksChanged,
    required this.onClearFilterBy,
    required this.onPinned,
    required this.onTogglePin,
    required this.onQuickSettings,
  });

  final ReelsState state;

  /// The cross on the active saved filter's chip: back to all scenes.
  final VoidCallback onAllScenes;
  final VoidCallback onToggleLoop;
  final VoidCallback onToggleAutoAdvance;
  final ValueChanged<ReelsQuickFilter> onToggleQuick;
  final VoidCallback onClearQuick;
  final VoidCallback onMoreSettings;

  /// Opens the picker page, on the given kind when there is one.
  final ValueChanged<ReelsPickKind?> onOpenPicks;

  /// A pick's chip was removed.
  final ValueChanged<ReelsPicks> onPicksChanged;

  /// Clear under "Filter by": the picks and the active saved filter.
  final VoidCallback onClearFilterBy;

  /// A pinned saved filter's chip was tapped.
  final ValueChanged<ReelsPinnedFilter> onPinned;

  /// Edit mode: a saved filter's pin was tapped.
  final ValueChanged<ReelsPinnedFilter> onTogglePin;

  /// Edit mode: a built-in toggle was shown or hidden. The same settings
  /// Settings > Feed & Reels edits.
  final ValueChanged<ReelsQuickFilterSettings> onQuickSettings;

  @override
  State<ReelsFilterWindow> createState() => _ReelsFilterWindowState();
}

class _ReelsFilterWindowState extends State<ReelsFilterWindow> {
  /// The saved filters listed in edit mode (the pins when it opened);
  /// null outside edit mode.
  List<ReelsPinnedFilter>? _editing;

  /// Edit mode was just left: Edit takes the focus Done had.
  bool _focusEdit = false;

  @override
  Widget build(BuildContext context) => ReelsTapGuard(
    builder: (BuildContext context, ReelsTapGuardState g) =>
        _window(context, g),
  );

  void _show(ReelsQuickFilter f, bool show) {
    final ReelsQuickFilterSettings s = widget.state.quickSettings;
    widget.onQuickSettings(
      s.copyWith(
        hidden: show
            ? (<ReelsQuickFilter>{...s.hidden}..remove(f))
            : <ReelsQuickFilter>{...s.hidden, f},
      ),
    );
  }

  Widget _window(BuildContext context, ReelsTapGuardState g) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ReelsState state = widget.state;
    final List<ReelsPinnedFilter>? editing = _editing;
    if (editing != null) {
      return ReelsWindowFrame(
        label: l.reelsFilterTitle,
        scrollKey: const ValueKey<String>('reels-filter-scroll'),
        children: <Widget>[
          ReelsQuickEdit(
            settings: state.quickSettings,
            listed: editing,
            pins: state.pins,
            onShow: (ReelsQuickFilter f, bool show) {
              if (!g.multiTouch) _show(f, show);
            },
            onTogglePin: g.guardValue(widget.onTogglePin),
            onDone: g.guard(
              () => setState(() {
                _editing = null;
                _focusEdit = true;
              }),
            ),
          ),
        ],
      );
    }
    return ReelsWindowFrame(
      label: l.reelsFilterTitle,
      scrollKey: const ValueKey<String>('reels-filter-scroll'),
      children: <Widget>[
        ReelsFilterQuickSection(
          active: state.quickFilters,
          settings: state.quickSettings,
          pins: state.pins,
          activePinId: state.activePin?.id,
          focusEdit: _focusEdit,
          onToggle: g.guardValue(widget.onToggleQuick),
          onClear: g.guard(widget.onClearQuick),
          onPinned: g.guardValue(widget.onPinned),
          onEdit: g.guard(
            () => setState(
              () => _editing = List<ReelsPinnedFilter>.of(state.pins.items),
            ),
          ),
        ),
        ReelsFilterBySection(
          picks: state.picks,
          savedName: state.showsSavedChip
              ? state.filter.name ?? l.reelsKindSaved
              : null,
          onClear: state.picks.isEmpty && !state.filter.isSaved
              ? null
              : g.guard(widget.onClearFilterBy),
          onRemovePick: (ReelsPickKind kind, IdLabel item) {
            if (g.multiTouch) return;
            widget.onPicksChanged(state.picks.without(kind, item.id));
          },
          onRemoveSaved: g.guard(widget.onAllScenes),
          onOpen: g.guardValue(widget.onOpenPicks),
        ),
        ReelsWindowSection(l.reelsPlayback),
        ReelsWindowSwitch(
          key: const ValueKey<String>('reels-loop'),
          label: l.reelsLoop,
          sub: l.reelsLoopSub,
          value: state.loop,
          onTap: g.guard(widget.onToggleLoop),
        ),
        // Auto-advance acts only while Loop is off (fork
        // `ReelsPage.kt:364-372`), so it reads off then.
        ReelsWindowSwitch(
          key: const ValueKey<String>('reels-auto-advance'),
          label: l.reelsAutoAdvance,
          sub: state.loop ? l.reelsAutoAdvanceLoopOn : l.reelsAutoAdvanceSub,
          value: state.autoAdvance && !state.loop,
          enabled: !state.loop,
          onTap: g.guard(widget.onToggleAutoAdvance),
        ),
        // D85.2 owner note: the way into the Reels settings, at the
        // bottom of the window.
        ReelsWindowRow(
          key: const ValueKey<String>('reels-more-filter-settings'),
          onTap: g.guard(widget.onMoreSettings),
          semanticLabel: l.reelsMoreFilterSettings,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l.reelsMoreFilterSettings,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: p.textTertiary),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ignores taps that are part of a multi-finger gesture inside its child
/// (D197 review): a two-finger pinch over a Reels window must not count as
/// a tap on a row. The window sits in the root overlay, out of reach of
/// the pager's pinch layer, so it counts its own pointers. A gesture is
/// marked multi-touch from its second finger until the next gesture
/// starts (the last finger's up reaches this listener before the tap
/// fires, so the mark is cleared on the next first down, not on up).
class ReelsTapGuard extends StatefulWidget {
  const ReelsTapGuard({super.key, required this.builder});

  final Widget Function(BuildContext context, ReelsTapGuardState guard) builder;

  @override
  State<ReelsTapGuard> createState() => ReelsTapGuardState();
}

class ReelsTapGuardState extends State<ReelsTapGuard> {
  final Set<int> _down = <int>{};
  bool _multi = false;

  /// The current or last gesture used two or more fingers.
  bool get multiTouch => _multi;

  /// [f], skipped while [multiTouch].
  VoidCallback guard(VoidCallback f) => () {
    if (!_multi) f();
  };

  /// [f] with a value, skipped while [multiTouch].
  ValueChanged<T> guardValue<T>(ValueChanged<T> f) => (T v) {
    if (!_multi) f(v);
  };

  void _onDown(PointerDownEvent e) {
    if (_down.isEmpty) _multi = false;
    _down.add(e.pointer);
    if (_down.length > 1) _multi = true;
  }

  void _onUp(PointerEvent e) => _down.remove(e.pointer);

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _onDown,
    onPointerUp: _onUp,
    onPointerCancel: _onUp,
    child: widget.builder(context, this),
  );
}
