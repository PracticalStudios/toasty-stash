/// The Sort window of Home's row chips (owner 2026-11-26, D257 mirror): the
/// app's kind sort window (direction, then the kind's verified sorts A to
/// Z with a tick; the same rows as Browse and the channel pages) hanging
/// under the Sort chip, but a pick belongs to the chip, not to the kind:
/// it is remembered by the chip's content ([HomeRowSpec.contentKey]) and
/// the row's stored sort stays its default. "Customize rows" is the last
/// row. "Reset to default" shows while a pick is on.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/server_support.dart';
import '../../browse/state/sort_memory.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../browse/ui/browse_strings.dart';

/// Opens the window under [anchor]. [stored] is the row's own sort (what
/// shows without a pick); [onCustomize] opens the row editor. [forYou]
/// adds the "For you" row (the row allows it, `allowsForYouSort`).
Future<void> showHomeSortWindow(
  BuildContext context, {
  required BuildContext anchor,
  required BrowseKind kind,
  required String contentKey,
  required SortSpec stored,
  required VoidCallback onCustomize,
  VoidCallback? onReshuffle,
  bool forYou = false,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseSortSheetTitle,
    anchor: anchor,
    trailing: _ResetAction(contentKey: contentKey),
    body: (BuildContext c) => HomeSortBody(
      kind: kind,
      contentKey: contentKey,
      stored: stored,
      onCustomize: onCustomize,
      onReshuffle: onReshuffle,
      forYou: forYou,
    ),
  );
}

class _ResetAction extends ConsumerWidget {
  const _ResetAction({required this.contentKey});
  final String contentKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool picked = ref.watch(
      sortMemoryProvider.select(
        (SortMemoryState s) => s.homeChips.containsKey(contentKey),
      ),
    );
    return BrowseResetAction(
      visible: picked,
      label: AppLocalizations.of(context).browseSortResetDefault,
      onPressed: () {
        Navigator.of(context).pop();
        ref.read(sortMemoryProvider.notifier).forgetHomeChip(contentKey);
      },
    );
  }
}

/// The window's body (public for tests).
class HomeSortBody extends ConsumerWidget {
  const HomeSortBody({
    super.key,
    required this.kind,
    required this.contentKey,
    required this.stored,
    required this.onCustomize,
    this.onReshuffle,
    this.forYou = false,
  });

  /// The row allows the For you sort: its row leads the sorts (owner
  /// 2026-12-01). Picked, it has no direction, so the switch is hidden.
  final bool forYou;

  static const Key forYouKey = ValueKey<String>('sort-foryou');

  final BrowseKind kind;
  final String contentKey;
  final SortSpec stored;
  final VoidCallback onCustomize;

  /// Random picked while Random is the sort: reshuffles the shown list only.
  final VoidCallback? onReshuffle;

  static const Key customizeKey = ValueKey<String>('home-sort-customize');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final SortMemoryController memory = ref.read(sortMemoryProvider.notifier);
    final SortSpec sort =
        ref.watch(
          sortMemoryProvider.select(
            (SortMemoryState s) => s.homeChips[contentKey],
          ),
        ) ??
        stored;
    final bool forYouPicked = forYou && sort.key == forYouSortKey;
    // A row whose own sort cannot be remembered (Scene Number) shows it
    // ticked, but it cannot be picked again and has no direction to change.
    final bool pinned = !SortMemoryState.rememberable(kind, sort);
    final ServerBrowseSupport support = ref.watch(serverBrowseSupportProvider);
    final List<SortOptionDef> options =
        SortCatalog.forEntity(kind.entity)
            .where(
              (SortOptionDef o) =>
                  o.verified &&
                  support.acceptsSort(kind.entity, o.key) &&
                  // A sort that cannot be remembered would do nothing here
                  // (Scene Number belongs to a group's own list).
                  (o.key == sort.key ||
                      SortMemoryState.rememberable(
                        kind,
                        SortSpec(o.key, SortDirection.asc),
                      )),
            )
            .toList()
          ..sort(
            (SortOptionDef a, SortOptionDef b) =>
                BrowseStrings.sortLabel(l, kind, a.key).toLowerCase().compareTo(
                  BrowseStrings.sortLabel(l, kind, b.key).toLowerCase(),
                ),
          );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!forYouPicked && !pinned) ...<Widget>[
            BrowseSectionLabel(l.browseSortDirection),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: StashSegmented<SortDirection>(
                  segments: <StashSegment<SortDirection>>[
                    StashSegment<SortDirection>(
                      value: SortDirection.asc,
                      label: l.browseDirectionAsc,
                      icon: Icons.arrow_upward_rounded,
                    ),
                    StashSegment<SortDirection>(
                      value: SortDirection.desc,
                      label: l.browseDirectionDesc,
                      icon: Icons.arrow_downward_rounded,
                    ),
                  ],
                  selected: sort.direction,
                  // In place: the window stays, the list reloads under it.
                  onChanged: (SortDirection d) => memory.rememberHomeChip(
                    kind,
                    contentKey,
                    sort.withDirection(d),
                  ),
                ),
              ),
            ),
          ],
          BrowseSectionLabel(l.browseSortBy),
          if (forYou) ...<Widget>[
            BrowseOptionRow(
              key: forYouKey,
              label: l.forYouLabel,
              icon: Icons.auto_awesome_rounded,
              selected: forYouPicked,
              onTap: () {
                Navigator.of(context).pop();
                memory.rememberHomeChip(
                  kind,
                  contentKey,
                  const SortSpec(forYouSortKey, SortDirection.desc),
                );
              },
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
                vertical: StashTokens.space1,
              ),
              color: p.outline,
            ),
          ],
          for (final SortOptionDef o in options)
            BrowseOptionRow(
              key: ValueKey<String>('sort-${o.key}'),
              label: BrowseStrings.sortLabel(l, kind, o.key),
              icon: o.isRandom ? Icons.shuffle_rounded : null,
              selected: sort.key == o.key,
              onTap: () {
                Navigator.of(context).pop();
                // Random again reshuffles (a new seed, the list reloads).
                if (o.isRandom && sort.key == o.key) {
                  onReshuffle?.call();
                }
                memory.rememberHomeChip(
                  kind,
                  contentKey,
                  // After For you (no direction) a sort starts in its own.
                  SortSpec(
                    o.key,
                    forYouPicked ? o.defaultDirection : sort.direction,
                  ),
                );
              },
            ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space1,
            ),
            color: p.outline,
          ),
          BrowseOptionRow(
            key: customizeKey,
            label: l.homeCustomizeButton,
            icon: Icons.tune_rounded,
            selected: false,
            onTap: () {
              Navigator.of(context).pop();
              onCustomize();
            },
          ),
          const SizedBox(height: StashTokens.space4),
        ],
      ),
    );
  }
}
