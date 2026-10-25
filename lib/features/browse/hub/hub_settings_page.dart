/// A hub module's settings page (D83.14, `mockups/decisions/d82-batch.html`
/// section 14 A): a tap on the module row (or its gear) in Edit Browse opens
/// it. A shelf gets Cards, and Sort and Time range where they make sense; a
/// performer, tag or studio shelf and a saved filter shelf keep their pick
/// and get Cards. Library stats gets the pick-and-order list instead.
/// "Reset this module" clears every setting back to today's behaviour. Every
/// change is kept at once; back closes the page.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/sort.dart';
import '../ui/browse_sheet.dart';
import 'hub_modules.dart';
import 'hub_strings.dart';

/// Opens the settings page of [module].
Future<void> showHubModuleSettings(BuildContext context, HubModule module) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: HubStrings.title(l, module),
    tall: true,
    body: (BuildContext c) => HubModuleSettingsBody(module: module),
  );
}

/// The settings of one module.
class HubModuleSettingsBody extends ConsumerWidget {
  const HubModuleSettingsBody({super.key, required this.module});

  final HubModule module;

  /// Applies [next] to the live module (settings do not change identity).
  void _apply(WidgetRef ref, HubModule next) {
    for (final HubModule m in ref.read(hubModulesProvider).modules) {
      if (m == module) {
        ref.read(hubModulesProvider.notifier).replace(m, next);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final HubModulesState s = ref.watch(hubModulesProvider);
    HubModule m = module;
    for (final HubModule x in s.modules) {
      if (x == module) {
        m = x;
        break;
      }
    }
    if (m.kind == HubModuleKind.stats) {
      return _StatsSettings(
        module: m,
        onChanged: (HubModule next) => _apply(ref, next),
      );
    }
    return ListView(
      key: const ValueKey<String>('hub-settings-list'),
      padding: const EdgeInsets.all(StashTokens.space4),
      children: <Widget>[
        if (m.kind.hasCardCount) ...<Widget>[
          _Heading(l.browseHubSetCards),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashSegmented<int>(
              key: const ValueKey<String>('hub-settings-cards'),
              segments: <StashSegment<int>>[
                for (final int n in hubCardCountOptions)
                  StashSegment<int>(value: n, label: '$n'),
              ],
              selected: m.cardCount,
              onChanged: (int n) => _apply(ref, m.copyWith(cards: n)),
            ),
          ),
        ],
        if (m.kind.hasSort) ...<Widget>[
          _Heading(l.browseHubSetSort),
          _SortRow(
            module: m,
            onChanged: (HubSortChoice c) =>
                _apply(ref, m.copyWith(sort: c.key, sortDir: c.direction)),
          ),
        ],
        if (m.kind.hasTimeRange) ...<Widget>[
          _Heading(l.browseHubSetTimeRange),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashSegmented<HubTimeRange>(
              key: const ValueKey<String>('hub-settings-range'),
              segments: <StashSegment<HubTimeRange>>[
                for (final HubTimeRange r in HubTimeRange.values)
                  StashSegment<HubTimeRange>(
                    value: r,
                    label: HubStrings.rangeLabel(l, r),
                  ),
              ],
              selected: m.range ?? HubTimeRange.all,
              onChanged: (HubTimeRange r) => _apply(ref, m.copyWith(range: r)),
            ),
          ),
        ],
        const SizedBox(height: StashTokens.space5),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StashButton(
            key: const ValueKey<String>('hub-settings-reset'),
            label: l.browseHubResetModule,
            icon: Icons.restart_alt_rounded,
            variant: StashButtonVariant.text,
            onPressed: () => _apply(ref, m.withoutSettings()),
          ),
        ),
      ],
    );
  }
}

/// Library stats settings: pick the numbers to show, drag to reorder.
class _StatsSettings extends StatelessWidget {
  const _StatsSettings({required this.module, required this.onChanged});

  final HubModule module;
  final ValueChanged<HubModule> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<HubStatKind> order = module.orderedStats;
    final Set<HubStatKind> shown = module.shownStats;
    return CustomScrollView(
      key: const ValueKey<String>('hub-stats-settings'),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space2,
            ),
            child: Text(
              l.browseHubStatsSettingsSub,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ),
        ),
        SliverReorderableList(
          itemCount: order.length,
          onReorderItem: (int from, int to) {
            final List<HubStatKind> next = <HubStatKind>[...order];
            if (from < 0 || from >= next.length || from == to) return;
            final HubStatKind k = next.removeAt(from);
            next.insert(to.clamp(0, next.length), k);
            onChanged(module.copyWith(statOrder: next));
          },
          itemBuilder: (BuildContext c, int i) => _StatRow(
            key: ValueKey<String>('hub-stat-row-${order[i].wire}'),
            index: i,
            kind: order[i],
            shown: shown.contains(order[i]),
            onToggle: () {
              final Set<HubStatKind> next = <HubStatKind>{...shown};
              if (!next.remove(order[i])) next.add(order[i]);
              onChanged(module.copyWith(statShown: next));
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Text(
              l.browseHubStatsShownCount(
                '${shown.length}',
                '${(shown.length / 3).ceil()}',
              ),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    super.key,
    required this.index,
    required this.kind,
    required this.shown,
    required this.onToggle,
  });

  final int index;
  final HubStatKind kind;
  final bool shown;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return Material(
      color: p.raised,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Row(
          children: <Widget>[
            ReorderableDragStartListener(
              key: ValueKey<String>('hub-stat-drag-$index'),
              index: index,
              child: Semantics(
                label: l.browseHubDragSemantic(HubStrings.statLabel(l, kind)),
                child: SizedBox.square(
                  dimension: StashTokens.minTouchTarget,
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    color: p.textMuted,
                    size: StashTokens.iconSm,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                HubStrings.statLabel(l, kind),
                style: shown
                    ? t.bodyLarge
                    : t.bodyLarge?.copyWith(color: p.textMuted),
              ),
            ),
            StashPressable(
              key: ValueKey<String>('hub-stat-toggle-${kind.wire}'),
              onTap: onToggle,
              selected: shown,
              semanticLabel: HubStrings.statLabel(l, kind),
              excludeSemantics: true,
              pressScale: StashTokens.pressScaleRow,
              borderRadius: BorderRadius.circular(StashTokens.radiusMd),
              child: SizedBox.square(
                dimension: StashTokens.minTouchTarget,
                child: Center(
                  child: Icon(
                    shown
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: StashTokens.iconSm,
                    color: shown ? p.action : p.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: StashTokens.space2),
          ],
        ),
      ),
    );
  }
}

/// The sort control: one row that opens the module's sort options.
class _SortRow extends StatelessWidget {
  const _SortRow({required this.module, required this.onChanged});

  final HubModule module;
  final ValueChanged<HubSortChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final List<HubSortChoice> choices = HubStrings.sortChoices(module.kind);
    final SortSpec current = HubStrings.sortOf(module);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    return StashPressable(
      key: const ValueKey<String>('hub-settings-sort'),
      onTap: () => showBrowseSheet<void>(
        context,
        title: l.browseHubSetSort,
        body: (BuildContext c) => ListView.builder(
          itemCount: choices.length,
          itemBuilder: (BuildContext c, int i) {
            final HubSortChoice o = choices[i];
            final String label = HubStrings.sortOptionLabel(
              l,
              module.kind,
              o.key,
            );
            return BrowseOptionRow(
              key: ValueKey<String>('hub-sort-${o.key}-${o.direction.name}'),
              label: label,
              trailing: Text(
                HubStrings.sortDirectionLabel(l, o.key, o.direction),
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
              selected:
                  o.key == current.key && o.direction == current.direction,
              onTap: () {
                Navigator.of(context).pop();
                onChanged(o);
              },
            );
          },
        ),
      ),
      semanticLabel: HubStrings.sortOptionLabel(l, module.kind, current.key),
      pressScale: StashTokens.pressScaleRow,
      borderRadius: radius,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
        decoration: BoxDecoration(color: p.raised, borderRadius: radius),
        child: LayoutBuilder(
          builder: (BuildContext _, BoxConstraints box) => Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  HubStrings.sortOptionLabel(l, module.kind, current.key),
                  style: t.bodyLarge,
                ),
              ),
              // Outside the flex split, so it hugs the end edge; at large
              // text it is capped at half the row and cut with an ellipsis
              // instead of pushing the row past its edge.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                child: Text(
                  HubStrings.sortDirectionLabel(
                    l,
                    current.key,
                    current.direction,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
              const SizedBox(width: StashTokens.space2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: StashTokens.iconSm,
                color: p.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: StashTokens.space5,
      bottom: StashTokens.space2,
    ),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}
