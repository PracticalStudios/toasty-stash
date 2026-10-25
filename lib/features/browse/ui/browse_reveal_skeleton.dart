import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import '../model/browse_kind.dart';
import 'browse_results.dart';

/// B6: the loading look kept painted while the loaded list waits (hidden)
/// for the D186 jump, so the frame where page 1 lands is never blank. It is
/// drawn where the last loading frame's skeleton was (R1): the same top
/// below the active chips, the same padding and columns, so it does not
/// move while the list waits. Taps go through it.
class BrowseRevealSkeleton extends StatelessWidget {
  const BrowseRevealSkeleton({
    super.key,
    required this.kind,
    required this.skeletonTop,
    required this.hasMenu,
  });

  final BrowseKind kind;

  /// Top of the loading skeleton's grid in the results viewport, measured
  /// from the last loading frame ([measureRevealStandIn]).
  final double skeletonTop;

  /// Whether the results' cards carry a menu ("⋮"): the stand-in's cards
  /// then keep the same 48 dp target height as the loading skeleton's.
  final bool hasMenu;

  @override
  Widget build(BuildContext context) {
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
            return Padding(
              padding: pad,
              child: kind == BrowseKind.tag
                  ? _tagSkeleton()
                  : _cardSkeleton(context, c.maxWidth, gutter),
            );
          },
        ),
      ),
    );
  }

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

/// The stand-in's place: the loading frame's skeleton-grid top in the
/// results viewport (R1). Null until measured; [done] stops the measuring
/// once the hold is over.
class RevealStandIn {
  double? skeletonTop;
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
    final double? top = measureRevealStandIn(resultsKey?.currentContext);
    if (top == null) return;
    standIn.skeletonTop = top;
  });
}

/// The loading frame's skeleton-grid top in [results]'s viewport, found by
/// the results' own key. Null when no skeleton is in the tree. Must not run
/// during build (`visitChildElements`).
double? measureRevealStandIn(BuildContext? results) {
  if (results == null) return null;
  final RenderObject? root = results.findRenderObject();
  if (root is! RenderBox || !root.attached || !root.hasSize) return null;
  RenderBox? skeleton;
  void find(Element e) {
    if (skeleton != null) return;
    final Key? k = e.widget.key;
    final RenderObject? ro = e.renderObject;
    if (k is ValueKey<String> &&
        k.value == 'browse-skeleton' &&
        ro is RenderBox &&
        ro.attached &&
        ro.hasSize) {
      skeleton = ro;
      return;
    }
    e.visitChildren(find);
  }

  results.visitChildElements(find);
  final RenderBox? skel = skeleton;
  if (skel == null) return null;
  return skel.localToGlobal(Offset.zero).dy -
      root.localToGlobal(Offset.zero).dy;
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
