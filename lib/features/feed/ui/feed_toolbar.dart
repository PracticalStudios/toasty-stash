/// The Feed's top bar, one row (D109 M7): the mode (All / Scenes /
/// Galleries) and the sort, then filters with a count and settings. Search
/// lives in the Filter window. It sits over the list and hides with
/// the bottom bar (D33, D36.1): it slides up by its own height and fades
/// as the list moves forward, and comes back on the way back.
///
/// The row is one branch by width (D132.3, owner pick B on
/// `mockups/decisions/feed-sort-narrow.html`): below 600 dp the Sort
/// button would sit under the Filter and Settings icons inside the
/// scrolling strip, so there it becomes a 40 dp sort icon in the fixed
/// group with them, carrying a dot while the order is not "For you".
/// At 600 dp and up the labelled button stays in the strip as before.
/// The mode control is the same either way.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';
import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import '../state/feed_controller.dart';
import '../state/feed_view_state.dart';
import 'feed_sheets.dart';

/// Label of a sort choice.
String feedSortLabel(AppLocalizations l, FeedSort s) => switch (s) {
  FeedSort.smart => l.feedSortForYou,
  FeedSort.recentlyAdded => l.feedSortRecentlyAdded,
  FeedSort.recentlyUpdated => l.feedSortRecentlyUpdated,
  FeedSort.mostViewed => l.feedSortMostViewed,
  FeedSort.title => l.feedSortTitle,
  FeedSort.random => l.feedSortRandom,
};

/// Header over the Feed list.
class FeedToolbar extends ConsumerStatefulWidget {
  const FeedToolbar({super.key});

  static const Key headerKey = ValueKey<String>('feed-header');

  /// Hairline under the header.
  static const double dividerHeight = 1;

  /// Height of the mode / sort row at the current text size.
  static double controlsHeight(BuildContext context) {
    final double row =
        MediaQuery.textScalerOf(context).scale(StashTokens.chipHeight) +
        StashTokens.space4;
    return row < StashTokens.minTouchTarget
        ? StashTokens.minTouchTarget + StashTokens.space2
        : row;
  }

  /// Whole header height (it travels this far when it hides).
  static double heightOf(BuildContext context) =>
      controlsHeight(context) + dividerHeight;

  /// Header fill (also behind the status bar).
  static Color background(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface;
  }

  static const Key filterKey = ValueKey<String>('feed-filter');
  static const Key settingsKey = ValueKey<String>('feed-settings');
  static const Key sortKey = ValueKey<String>('feed-sort');
  static const Key modeKey = ValueKey<String>('feed-mode');

  @override
  ConsumerState<FeedToolbar> createState() => _FeedToolbarState();
}

class _FeedToolbarState extends ConsumerState<FeedToolbar> {
  /// The labelled Sort button, 600 dp and up (D132.3): the order's name in
  /// the strip, where the row has room for it.
  Widget _sortButton({
    required AppLocalizations l,
    required FeedViewState st,
    required bool enabled,
  }) => StashButton(
    key: FeedToolbar.sortKey,
    label: feedSortLabel(l, st.sort),
    icon: Icons.sort_rounded,
    semanticLabel: l.feedSortSemantic(feedSortLabel(l, st.sort)),
    size: StashButtonSize.small,
    onPressed: enabled ? () => unawaited(_sortSheet()) : null,
  );

  /// The Sort icon, below 600 dp (D132.3): a 40 dp box in its 48 dp target,
  /// standing in the fixed group with Filter and Settings so no swipe can
  /// put it under them. A dot says the order is not "For you"
  /// ([FeedSort.ranked], the only order the label-free form cannot show);
  /// it repeats what the button's own name announces, so it carries no
  /// semantics, and the long-press tooltip (StashPressable) names the order.
  Widget _sortIcon({
    required AppLocalizations l,
    required FeedViewState st,
    required bool enabled,
    required String sortName,
  }) {
    final Widget button = StashIconButton(
      key: FeedToolbar.sortKey,
      icon: Icons.sort_rounded,
      semanticLabel: l.feedSortSemantic(sortName),
      onPressed: enabled ? () => unawaited(_sortSheet()) : null,
    );
    if (st.sort.ranked) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        button,
        PositionedDirectional(
          // The target is 48 dp wide and the box 40, so the box's corner is
          // 4 dp in; the dot overhangs it by 1 dp (the option B drawing).
          top: StashTokens.space1 - 1,
          end: StashTokens.space1 - 1,
          child: const ExcludeSemantics(child: _SortDot()),
        ),
      ],
    );
  }

  Future<void> _sortSheet() {
    final AppLocalizations l = AppLocalizations.of(context);
    final FeedController ctl = ref.read(feedControllerProvider.notifier);
    final FeedSort current = ref.read(feedControllerProvider).sort;
    return showBrowseSheet<void>(
      context,
      title: l.feedSortTitleSheet,
      body: (BuildContext sheet) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final FeedSort s in FeedSort.values)
              BrowseOptionRow(
                key: ValueKey<String>('feed-sort-${s.value}'),
                label: feedSortLabel(l, s),
                selected: s == current,
                onTap: () {
                  Navigator.of(sheet).pop();
                  ctl.setSort(s);
                },
              ),
            const SizedBox(height: StashTokens.space2),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final FeedViewState st = ref.watch(feedControllerProvider);
    final FeedController ctl = ref.read(feedControllerProvider.notifier);
    final bool enabled = st.phase != FeedPhase.idle;
    final double barHeight = FeedToolbar.controlsHeight(context);
    // A search text counts as one criterion (it now sits in the window);
    // so does each type's search chip (D255).
    final int filterCount = st.filters.criteriaCount + st.filters.searchCount;
    final String sortName = feedSortLabel(l, st.sort);
    // D132.3 option B: below 600 dp the Sort button becomes a 40 dp sort
    // icon in the fixed group (outside the scrolling strip); tablets and
    // wider windows keep the labelled button. The mode control is unchanged
    // either way.
    final bool narrowSort =
        MediaQuery.sizeOf(context).width < WindowBreakpoints.medium;
    return Material(
      key: FeedToolbar.headerKey,
      color: FeedToolbar.background(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: barHeight,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: StashTokens.space3,
                    ),
                    child: Row(
                      children: <Widget>[
                        StashSegmented<FeedFilterMode>(
                          key: FeedToolbar.modeKey,
                          segments: <StashSegment<FeedFilterMode>>[
                            StashSegment<FeedFilterMode>(
                              value: FeedFilterMode.all,
                              label: l.feedModeAll,
                            ),
                            StashSegment<FeedFilterMode>(
                              value: FeedFilterMode.scenes,
                              label: l.feedModeScenes,
                            ),
                            StashSegment<FeedFilterMode>(
                              value: FeedFilterMode.galleries,
                              label: l.feedModeGalleries,
                            ),
                          ],
                          selected: st.settings.filterMode,
                          onChanged: enabled ? ctl.setMode : null,
                        ),
                        // The labelled button only sits in the strip when
                        // the icon form is off (D132.3).
                        if (!narrowSort) ...<Widget>[
                          const SizedBox(width: StashTokens.space2),
                          _sortButton(l: l, st: st, enabled: enabled),
                        ],
                      ],
                    ),
                  ),
                ),
                if (narrowSort)
                  _sortIcon(
                    l: l,
                    st: st,
                    enabled: enabled,
                    sortName: sortName,
                  ),
                StashIconButton(
                  key: FeedToolbar.filterKey,
                  icon: Icons.filter_list_rounded,
                  semanticLabel: l.feedFilter,
                  badgeCount: filterCount,
                  badgeSemanticLabel: l.feedFiltersApplied(filterCount),
                  onPressed: !enabled
                      ? null
                      : () => showFeedFilterSheet(context, ref),
                ),
                StashIconButton(
                  key: FeedToolbar.settingsKey,
                  icon: Icons.tune_rounded,
                  semanticLabel: l.feedSettingsTitle,
                  onPressed: !enabled
                      ? null
                      : () => showFeedSettingsSheet(context, ref),
                ),
                const SizedBox(width: StashTokens.space2),
              ],
            ),
          ),
          Divider(
            height: FeedToolbar.dividerHeight,
            thickness: FeedToolbar.dividerHeight,
            color: StashPalette.of(context).outlineVariant,
          ),
        ],
      ),
    );
  }
}

/// The dot on the narrow Sort icon (D132.3): 8 dp of accent in the icon's
/// top end corner, meaning "the order is not For you". Shape and the
/// button's own label carry that, never the color alone.
class _SortDot extends StatelessWidget {
  const _SortDot();

  /// The mockup's dot: 8 dp across.
  static const double size = 8;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.action,
        borderRadius: const BorderRadius.all(Radius.circular(size / 2)),
      ),
      child: const SizedBox.square(dimension: size),
    );
  }
}
