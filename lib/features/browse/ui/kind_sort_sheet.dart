import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/sort.dart';
import '../model/browse_kind.dart';
import '../state/server_support.dart';
import '../state/sort_memory.dart';
import 'browse_sheet.dart';
import 'browse_strings.dart';

/// Sort sheet of a list that follows the per-kind sort memory (D49.2) but
/// is not a Browse list: an entity page's chip grid (D52.3). Same look and
/// options as Browse's sheet (direction, then the kind's verified keys
/// alphabetically); a pick is remembered for [kind] at once, so every
/// list of that kind (Browse, other entity pages) starts in it too, and
/// "Reset to default" forgets it. The lists re-read themselves from the
/// memory; nothing is returned.
Future<void> showKindSortSheet(
  BuildContext context,
  BrowseKind kind,
  SortSpec current,
) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseSortSheetTitle,
    trailing: _ResetAction(kind: kind),
    body: (BuildContext c) => _Body(kind: kind, current: current),
  );
}

class _ResetAction extends ConsumerWidget {
  const _ResetAction({required this.kind});
  final BrowseKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool remembered = ref.watch(
      sortMemoryProvider.select(
        (SortMemoryState s) => s.browse.containsKey(kind),
      ),
    );
    return BrowseResetAction(
      visible: remembered,
      label: AppLocalizations.of(context).browseSortResetDefault,
      onPressed: () {
        Navigator.of(context).pop();
        ref.read(sortMemoryProvider.notifier).forgetBrowse(kind);
      },
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.kind, required this.current});
  final BrowseKind kind;
  final SortSpec current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SortMemoryController memory = ref.read(sortMemoryProvider.notifier);
    final SortSpec sort =
        ref.watch(
          sortMemoryProvider.select((SortMemoryState s) => s.browse[kind]),
        ) ??
        current;
    final ServerBrowseSupport support = ref.watch(serverBrowseSupportProvider);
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
                onChanged: (SortDirection d) =>
                    memory.rememberBrowse(kind, sort.withDirection(d)),
              ),
            ),
          ),
          BrowseSectionLabel(l.browseSortBy),
          for (final SortOptionDef o in options)
            BrowseOptionRow(
              key: ValueKey<String>('sort-${o.key}'),
              label: BrowseStrings.sortLabel(l, kind, o.key),
              icon: o.isRandom ? Icons.shuffle_rounded : null,
              selected: sort.key == o.key,
              onTap: () {
                Navigator.of(context).pop();
                memory.rememberBrowse(kind, SortSpec(o.key, sort.direction));
              },
            ),
          const SizedBox(height: StashTokens.space4),
        ],
      ),
    );
  }
}
