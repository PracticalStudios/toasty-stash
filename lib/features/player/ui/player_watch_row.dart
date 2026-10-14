/// The tablet watch page's one row (D89 1b, option B, YouTube tablet):
/// the performers on the left, the action pills at the right end, 16 dp
/// apart at the least. When the row runs out of room:
///
/// 1. the pills fold first when even one performer (and "+N" if more
///    follow) would not fit: Details, then Chapters, go into More (its
///    window already lists Details and the markers);
/// 2. performers that don't fit fold into a "+N" picture (a 32 dp circle
///    in a 48 dp target); a tap opens a Performers window listing them,
///    and a row there opens that performer's page;
/// 3. one performer always shows; its name ellipsizes if it must.
///
/// Phones keep two rows (D89 1a: the performers row in
/// [PlayerSceneHeader], then [PlayerActionRow]).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'player_action_row.dart';
import 'player_panels.dart';

class PlayerWatchRow extends StatelessWidget {
  const PlayerWatchRow({
    super.key,
    required this.performers,
    required this.actions,
    this.onPerformer,
    this.padding = EdgeInsets.zero,
  });

  final List<PerformerRef> performers;
  final PlayerActionData actions;
  final ValueChanged<PerformerRef>? onPerformer;
  final EdgeInsets padding;

  static const ValueKey<String> rowKey = ValueKey<String>('player-watch-row');
  static const ValueKey<String> performersKey = ValueKey<String>(
    'player-performers',
  );
  static const ValueKey<String> moreKey = ValueKey<String>(
    'player-performers-more',
  );

  /// Least room between the performers and the pills.
  static const double gap = StashTokens.space4;

  /// Room kept for "+N" (its 48 dp target).
  static const double plusWidth = StashTokens.minTouchTarget;

  /// The pills after folding for a [width] wide row: [playerPillOrder]
  /// less Details, then Chapters, while the first performer (and "+N" if
  /// more follow) doesn't fit beside them.
  static List<PlayerAction> foldedOrder(
    BuildContext context, {
    required double width,
    required PlayerActionData actions,
    required double firstNeed,
  }) {
    List<PlayerAction> order = playerPillOrder;
    for (final PlayerAction fold in <PlayerAction>[
      PlayerAction.details,
      PlayerAction.chapters,
    ]) {
      final double room =
          width - PlayerActionRow.pillsWidth(context, actions, order) - gap;
      if (firstNeed <= 0 || room >= firstNeed) break;
      order = <PlayerAction>[
        for (final PlayerAction a in order)
          if (a != fold) a,
      ];
    }
    return order;
  }

  /// How many of [widths] (each chip with its 12 dp end gap) show in
  /// [room], keeping [plusWidth] for "+N" while more follow; at least 1.
  static int shownIn(List<double> widths, double room) {
    int shown = 0;
    double used = 0;
    for (int i = 0; i < widths.length; i++) {
      final bool more = i < widths.length - 1;
      // 0.5 dp slack: the measured widths are the laid-out ones.
      if (used + widths[i] + (more ? plusWidth : 0) > room + 0.5) break;
      used += widths[i];
      shown++;
    }
    return shown == 0 && widths.isNotEmpty ? 1 : shown;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle? nameStyle = Theme.of(context).textTheme.bodyMedium;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    return Padding(
      key: rowKey,
      padding: padding,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;
          final List<double> widths = <double>[
            for (final PerformerRef p in performers)
              PlayerPerformerChip.widthOf(p.name, nameStyle, scaler),
          ];
          final List<PlayerAction> order = foldedOrder(
            context,
            width: width,
            actions: actions,
            firstNeed: widths.isEmpty
                ? 0
                : widths.first + (widths.length > 1 ? plusWidth : 0),
          );
          final double pills = PlayerActionRow.pillsWidth(
            context,
            actions,
            order,
          );
          final double room = (width - pills - gap).clamp(0, width);
          final int shown = shownIn(widths, room);
          final int extra = performers.length - shown;
          return Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  key: performersKey,
                  children: <Widget>[
                    for (int i = 0; i < shown; i++)
                      if (shown == 1)
                        Flexible(child: _chip(performers[i], shrinks: true))
                      else
                        _chip(performers[i]),
                    if (extra > 0)
                      _PlusPerformers(
                        rest: performers.sublist(shown),
                        onPerformer: onPerformer,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: gap),
              ConstrainedBox(
                // Never past the row (large text): the pills scroll then.
                constraints: BoxConstraints(
                  maxWidth: (width - gap).clamp(0, width),
                ),
                child: PlayerActionRow(
                  data: actions,
                  order: order,
                  style: PlayerActionStyle.pill,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(PerformerRef p, {bool shrinks = false}) => PlayerPerformerChip(
    performer: p,
    shrinks: shrinks,
    onTap: onPerformer == null ? null : () => onPerformer!(p),
  );
}

/// "+N": the performers that didn't fit; a tap lists them in a window.
class _PlusPerformers extends StatelessWidget {
  const _PlusPerformers({required this.rest, this.onPerformer});

  final List<PerformerRef> rest;
  final ValueChanged<PerformerRef>? onPerformer;

  /// The window's width (the mock's 260 dp list).
  static const double windowWidth = 260;

  Future<void> _open(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final PerformerRef? picked = await showStashWindow<PerformerRef>(
      context,
      kind: StashWindowKind.menu,
      label: l.sceneSectionPerformers,
      anchor: context,
      maxWidth: windowWidth,
      builder: (BuildContext c) => AnchoredWindowFrame(
        label: l.sceneSectionPerformers,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              6,
              StashTokens.space4,
              StashTokens.space1,
            ),
            child: Semantics(
              header: true,
              child: Text(
                l.sceneSectionPerformers,
                style: Theme.of(c).textTheme.labelLarge?.copyWith(
                  color: StashPalette.of(c).textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          for (final PerformerRef p in rest) _PerformerWindowRow(performer: p),
        ],
      ),
    );
    if (picked != null) onPerformer?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      key: PlayerWatchRow.moreKey,
      onTap: () => _open(context),
      semanticLabel:
          '${l.sceneSectionPerformers}, ${l.entityMoreCount(rest.length)}',
      isButton: true,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.minTouchTarget / 2),
      ),
      child: SizedBox.square(
        dimension: StashTokens.minTouchTarget,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            key: const ValueKey<String>('player-performers-more-face'),
            width: StashTokens.minTouchTarget - 2 * StashTokens.space2,
            height: StashTokens.minTouchTarget - 2 * StashTokens.space2,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.fill, shape: BoxShape.circle),
            child: Text(
              l.sceneMoreTags(rest.length),
              maxLines: 1,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: p.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// A folded performer in the window: a 40 dp picture and the name, a
/// 56 dp row; a tap closes the window and opens the performer.
class _PerformerWindowRow extends ConsumerWidget {
  const _PerformerWindowRow({required this.performer});

  final PerformerRef performer;

  static const double avatar = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StashPalette p = StashPalette.of(context);
    return AnchoredWindowRow(
      key: ValueKey<String>('player-performers-more-${performer.id}'),
      semanticLabel: performer.name,
      onTap: () => Navigator.of(context).pop(performer),
      child: SizedBox(
        height: StashTokens.minTouchTarget,
        child: Row(
          children: <Widget>[
            SizedBox.square(
              dimension: avatar,
              child: ClipOval(
                child: MediaImage(
                  image: ref
                      .watch(sessionImageLoaderProvider)
                      ?.provider(performer.imageUrl),
                  placeholderSeed: 'performer-${performer.id}',
                  placeholderLabel: performer.name,
                  // D131 Q1 A: the 40 dp window row is under 64 dp, so a
                  // missing picture shows initials (shared size rule).
                  placeholderIsCircle: true,
                ),
              ),
            ),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Text(
                performer.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: p.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
