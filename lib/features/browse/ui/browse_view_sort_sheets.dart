// How a Browse list looks: the "View & sort" sheet the list header opens
// (D140 Q1 B), and the older Sort sheet it is made of (the Sort sheet is
// still opened by search's kind lists). The old standalone View sheet is
// gone: its three options are the View section of "View & sort" and it
// had no other caller (D140 review P3-2). Split out of browse_sheets.dart
// (D140).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/sort.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../state/browse_query.dart';
import '../state/server_support.dart';
import '../state/sort_memory.dart';
import 'browse_sheet.dart';
import 'browse_strings.dart';

/// Key of the "View & sort" sheet's body.
const Key browseViewSortSheetKey = ValueKey<String>('view-sort-sheet');

/// "View & sort" (D140 Q1 B; `mockups/decisions/browse-bar-clutter.html`):
/// one sheet for how the list looks, opened by the header's View & sort
/// button. Sections, in order: Direction, Sort by (the kind's sort keys
/// alphabetically, Random among them), a Reshuffle row only while the sort
/// in effect is Random, and View (grid, list, wall where the kind has one;
/// none on Tags, which are always the dense list, D102.1 A). "Reset to
/// default" sits in the title row while the kind has a remembered sort
/// (D49).
///
/// As in the two sheets it replaces, picking a sort key or Reshuffle closes
/// the sheet (the list reloads behind it); direction and view change in
/// place and the sheet stays.
Future<void> showViewSortSheet(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseViewSortTitle,
    trailing: _SortResetAction(list: list),
    body: (BuildContext c) =>
        _SortSheetBody(key: browseViewSortSheetKey, list: list, withView: true),
  );
}

/// Sort sheet (prototype `openSortSheet`): direction, then the kind's sort
/// keys alphabetically. Only keys the domain confirmed against the pinned
/// server are offered; random adds "Reshuffle". The pick is remembered for
/// the kind (D49); while one is, the header offers "Reset to default".
/// The Browse list header opens [showViewSortSheet] instead (D140), which
/// is this sheet plus the View section; search's kind lists open this one.
Future<void> showSortSheet(
  BuildContext context,
  WidgetRef ref,
  BrowseListId list,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseSortSheetTitle,
    trailing: _SortResetAction(list: list),
    body: (BuildContext c) => _SortSheetBody(list: list),
  );
}

/// "Reset to default" in the sort sheet header, shown while the kind has a
/// remembered sort (D49). Closes the sheet and reloads the list in the
/// sort it starts from without one.
class _SortResetAction extends ConsumerWidget {
  const _SortResetAction({required this.list});
  final BrowseListId list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool remembered = ref.watch(
      sortMemoryProvider.select(
        (SortMemoryState s) => s.browse.containsKey(list.kind),
      ),
    );
    return BrowseResetAction(
      visible: remembered,
      label: AppLocalizations.of(context).browseSortResetDefault,
      onPressed: () {
        Navigator.of(context).pop();
        ref.read(browseListProvider(list).notifier).resetSort();
      },
    );
  }
}

/// The Sort sheet's sections; with [withView] the "View & sort" sheet's:
/// Reshuffle only while Random is in effect, then the View section.
class _SortSheetBody extends ConsumerWidget {
  const _SortSheetBody({super.key, required this.list, this.withView = false});
  final BrowseListId list;
  final bool withView;
  BrowseKind get kind => list.kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseController ctl = ref.read(browseListProvider(list).notifier);
    final SortSpec sort = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.query.sort),
    );
    final ServerBrowseSupport support = ref.watch(serverBrowseSupportProvider);
    final String? inEffect = support.sortInEffect(kind.entity, sort.key);
    final List<SortOptionDef> options =
        SortCatalog.forEntity(kind.entity)
            .where(
              (SortOptionDef o) =>
                  o.verified && support.acceptsSort(kind.entity, o.key),
            )
            .toList()
          ..sort(
            (SortOptionDef a, SortOptionDef b) =>
                BrowseStrings.sortLabel(l, kind, a.key).toLowerCase().compareTo(
                  BrowseStrings.sortLabel(l, kind, b.key).toLowerCase(),
                ),
          );
    // The header's own test (browse_toolbar.dart): Random is in effect.
    final bool randomNow = inEffect != null && inEffect.startsWith('random');
    final bool reshuffle =
        options.any((SortOptionDef o) => o.isRandom) &&
        (!withView || randomNow);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          BrowseSectionLabel(l.browseSortDirection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StashSegmented<SortDirection>(
                segments: <StashSegment<SortDirection>>[
                  StashSegment<SortDirection>(
                    key: const ValueKey<String>('sort-direction-asc'),
                    value: SortDirection.asc,
                    label: l.browseDirectionAsc,
                    icon: Icons.arrow_upward_rounded,
                  ),
                  StashSegment<SortDirection>(
                    key: const ValueKey<String>('sort-direction-desc'),
                    value: SortDirection.desc,
                    label: l.browseDirectionDesc,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ],
                selected: sort.direction,
                onChanged: ctl.setDirection,
              ),
            ),
          ),
          BrowseSectionLabel(l.browseSortBy),
          for (final SortOptionDef o in options)
            BrowseOptionRow(
              key: ValueKey<String>('sort-${o.key}'),
              label: BrowseStrings.sortLabel(l, kind, o.key),
              icon: o.isRandom ? Icons.shuffle_rounded : null,
              // After an "invalid sort" fallback, the key in use (D31).
              selected: inEffect == o.key,
              onTap: () {
                Navigator.of(context).pop();
                ctl.setSortKey(o.key);
              },
            ),
          if (reshuffle)
            BrowseOptionRow(
              key: const ValueKey<String>('sort-reshuffle'),
              label: l.browseReshuffle,
              icon: Icons.shuffle_on_rounded,
              selected: false,
              onTap: () {
                showStashToast(context, message: l.browseReshuffled);
                Navigator.of(context).pop();
                ctl.reshuffle();
              },
            ),
          if (withView && kind != BrowseKind.tag) _ViewSection(list: list),
          const SizedBox(height: StashTokens.space4),
        ],
      ),
    );
  }
}

/// The "View & sort" sheet's last section: grid, list and (where the kind
/// has one) wall as one segmented switch, the one the prototype draws for
/// the view (D140 page). At large text it shows its icons, each still
/// announced by name. The options keep the old View sheet's keys
/// (`view-grid`, `view-list`, `view-wall`).
class _ViewSection extends ConsumerWidget {
  const _ViewSection({required this.list});
  final BrowseListId list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseViewMode view = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.view),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrowseSectionLabel(l.browseViewTitle),
        Padding(
          key: const ValueKey<String>('view-sort-view'),
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashSegmented<BrowseViewMode>(
              segments: <StashSegment<BrowseViewMode>>[
                StashSegment<BrowseViewMode>(
                  key: const ValueKey<String>('view-grid'),
                  value: BrowseViewMode.grid,
                  label: l.browseViewGrid,
                  icon: Icons.grid_view_rounded,
                ),
                StashSegment<BrowseViewMode>(
                  key: const ValueKey<String>('view-list'),
                  value: BrowseViewMode.list,
                  label: l.browseViewList,
                  icon: Icons.view_list_rounded,
                ),
                if (list.kind.hasWall)
                  StashSegment<BrowseViewMode>(
                    key: const ValueKey<String>('view-wall'),
                    value: BrowseViewMode.wall,
                    label: l.browseViewWall,
                    icon: Icons.dashboard_rounded,
                  ),
              ],
              selected: view,
              onChanged: ref.read(browseListProvider(list).notifier).setView,
            ),
          ),
        ),
      ],
    );
  }
}
