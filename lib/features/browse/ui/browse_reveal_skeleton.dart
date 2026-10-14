import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../model/browse_kind.dart';
import '../state/browse_controller.dart';
import '../state/browse_query.dart';
import '../state/criteria_catalog.dart';
import 'browse_results.dart';
import 'browse_strings.dart';

/// B6: the loading look kept painted while the loaded list waits (hidden)
/// for the D186 jump, so the frame where page 1 lands is never blank. It is
/// drawn where the last loading frame's skeleton was (R1): the same top
/// below the active chips and the quick rail, the same padding and columns,
/// and the rail's chips are painted here too, so neither moves nor vanishes
/// while the list waits. Taps go through it.
class BrowseRevealSkeleton extends ConsumerWidget {
  const BrowseRevealSkeleton({
    super.key,
    required this.kind,
    required this.list,
    required this.skeletonTop,
    required this.hasMenu,
    this.railTop,
  });

  final BrowseKind kind;

  /// The list whose query decides the rail chips' selected states.
  final BrowseListId list;

  /// Top of the loading skeleton's grid in the results viewport, measured
  /// from the last loading frame ([measureRevealStandIn]).
  final double skeletonTop;

  /// Top of the quick rail in the results viewport; null when there is none.
  final double? railTop;

  /// Whether the results' cards carry a menu ("⋮"): the stand-in's cards
  /// then keep the same 48 dp target height as the loading skeleton's.
  final bool hasMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final BrowseQuery q = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.query),
    );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double gutter = c.maxWidth >= WindowBreakpoints.medium
                ? StashTokens.gutterRoomy
                : StashTokens.gutterCompact;
            final EdgeInsets pad = EdgeInsets.fromLTRB(
              gutter,
              skeletonTop,
              gutter,
              StashTokens.space3,
            );
            return Stack(
              children: <Widget>[
                if (railTop != null)
                  PositionedDirectional(
                    top: railTop!,
                    start: 0,
                    end: 0,
                    child: _rail(l, q, gutter),
                  ),
                Padding(
                  padding: pad,
                  child: kind == BrowseKind.tag
                      ? _tagSkeleton()
                      : _cardSkeleton(context, c.maxWidth, gutter),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The phone quick-chips rail, rebuilt so it stays visible while the
  /// loaded list (which owns the real one) is hidden: same chips, keys and
  /// paddings as the results' rail, taps blocked by the stand-in itself.
  Widget _rail(AppLocalizations l, BrowseQuery q, double gutter) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(gutter, StashTokens.space2, gutter, 0),
        child: Row(
          children: <Widget>[
            for (final QuickChip chip in quickChips(kind))
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: StashTokens.space2,
                ),
                child: StashChip(
                  key: ValueKey<String>('rail-${chip.id.name}'),
                  label: BrowseStrings.quickChip(l, chip.id),
                  selected: chip.isOn(q.filter),
                  onSelected: (_) {},
                ),
              ),
          ],
        ),
      );

  /// Tags are a dense list, never cards: the same row-height blocks as the
  /// results' loading skeleton.
  Widget _tagSkeleton() => SkeletonRegion(
    semanticLabel: '',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < 8; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: StashTokens.space1),
          const SkeletonBox(height: StashTokens.minTouchTarget),
        ],
      ],
    ),
  );

  /// The cards' loading skeleton: the same grid rule as the results'
  /// (`_delegate`).
  Widget _cardSkeleton(BuildContext context, double width, double gutter) {
    final double inner = math.max(0, width - gutter * 2);
    final MediaGridLayout layout = kind.portraitCard
        ? MediaGridLayout.galleryOf(context, gridWidth: inner)
        : MediaGridLayout.of(context, gridWidth: inner);
    final double extent = MediaCardMetrics.cardSize(
      context,
      layout.cardWidth,
      hasMenu: hasMenu,
      portrait: kind.portraitCard,
    ).height;
    return SkeletonRegion(
      semanticLabel: '',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: layout.columns,
          mainAxisExtent: extent,
          crossAxisSpacing: StashTokens.cardGap,
          mainAxisSpacing: StashTokens.gridRowGap,
        ),
        itemCount: 6,
        itemBuilder: (BuildContext c, int i) => SkeletonMediaCard(
          kind: kind.mediaKind,
          portrait: kind.portraitCard,
        ),
      ),
    );
  }
}

/// The stand-in's place: the loading frame's skeleton-grid and quick-rail
/// tops in the results viewport (R1). Null until measured; [done] stops the
/// measuring once the hold is over.
class RevealStandIn {
  double? skeletonTop;
  double? railTop;
  bool done = false;
}

/// Measures the stand-in's place from every frame in which the results
/// still show their loading skeleton, so the last loading frame wins and
/// the placeholder never moves when the loaded list takes over (R1). Runs
/// in a post-frame callback: element traversal is not allowed during build.
void scheduleRevealStandIn(
  RevealStandIn standIn,
  GlobalKey<BrowseResultsState>? resultsKey,
) {
  if (standIn.done) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (standIn.done) return;
    final (double, double?)? m = measureRevealStandIn(
      resultsKey?.currentContext,
    );
    if (m == null) return;
    standIn.skeletonTop = m.$1;
    standIn.railTop = m.$2;
  });
}

/// The loading frame's skeleton grid and quick-rail tops in [results]'s
/// viewport, found by the results' own keys. Null when no skeleton is in
/// the tree. Must not run during build (`visitChildElements`).
(double, double?)? measureRevealStandIn(BuildContext? results) {
  if (results == null) return null;
  final RenderObject? root = results.findRenderObject();
  if (root is! RenderBox || !root.attached || !root.hasSize) return null;
  RenderBox? skeleton;
  RenderBox? rail;
  void find(Element e) {
    final Key? k = e.widget.key;
    final RenderObject? ro = e.renderObject;
    if (k is ValueKey<String> && ro is RenderBox && ro.attached && ro.hasSize) {
      if (skeleton == null && k.value == 'browse-skeleton') skeleton = ro;
      if (rail == null && k.value.startsWith('rail-')) rail = ro;
    }
    e.visitChildren(find);
  }

  results.visitChildElements(find);
  final RenderBox? skel = skeleton;
  final RenderBox? railBox = rail;
  final double origin = root.localToGlobal(Offset.zero).dy;
  final double? railTop = railBox == null
      ? null
      : railBox.localToGlobal(Offset.zero).dy - origin - StashTokens.space2;
  if (skel != null) {
    return (skel.localToGlobal(Offset.zero).dy - origin, railTop);
  }
  if (railBox != null) {
    // No skeleton sliver found: the rail's bottom is the content top.
    return (
      railBox.localToGlobal(Offset.zero).dy +
          railBox.size.height -
          origin +
          StashTokens.space3,
      railTop,
    );
  }
  return null;
}

/// Moves the list so the card [id] is exactly [inset] below the scroll
/// view's top, measured from the laid-out card (N2: the jump's estimate can
/// be off, most for a card in the last rows of a page). True when it moved,
/// null when the card is not built yet (the caller jumps by estimate again).
bool? refineReveal(BrowseResultsState results, String id, double inset) {
  Element? tile;
  void find(Element e) {
    if (tile != null) return;
    final Key? k = e.widget.key;
    if (k is ValueKey<String> &&
        (k.value == 'card-$id' || k.value == 'masonry-$id')) {
      tile = e;
      return;
    }
    e.visitChildren(find);
  }

  (results.context as Element).visitChildren(find);
  final Element? t = tile;
  final RenderObject? ro = t?.renderObject;
  final ScrollableState? sc = t == null ? null : Scrollable.maybeOf(t);
  final RenderObject? view = sc?.context.findRenderObject();
  if (t == null) return null;
  if (ro is! RenderBox || view is! RenderBox) return false;
  if (!ro.attached || !ro.hasSize || !view.hasSize) return false;
  final double delta =
      ro.localToGlobal(Offset.zero).dy -
      view.localToGlobal(Offset.zero).dy -
      inset;
  if (delta.abs() < 1) return false;
  final ScrollPosition p = sc!.position;
  final double to = (p.pixels + delta).clamp(0, p.maxScrollExtent).toDouble();
  if ((to - p.pixels).abs() < 1) return false;
  p.jumpTo(to);
  return true;
}
