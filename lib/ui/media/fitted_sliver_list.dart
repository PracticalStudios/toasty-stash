/// A one-column list of cards fitted to their text (D130 Q2 B) that jumps
/// far in constant time (browse review r1 P1-1).
///
/// A plain [SliverList] does not know where item N starts: when the scroll
/// offset jumps far past its built children (Jump to page, a restored deep
/// offset, a fast back-to-top), it builds and lays out every child in
/// between, one by one. Each of those builds runs the list's item builder
/// (Browse fetches the page behind every placeholder it builds), so a jump
/// to page 4,000 built ~160k cards and queued ~4,000 page requests.
///
/// [FittedSliverList] knows an upper bound of a card's height
/// ([FittedSliverList.estimatedExtent], the grid's fixed row height the
/// cards shrink from). Cards not built yet count at that height: after the
/// last built card for the list's length, and for where item N starts
/// ([RenderFittedSliverList.scrollOffsetOf]). When the offset lands far
/// from what is built, the list drops what is built and starts at the item
/// that measure puts there, then lays out as a [SliverList] does, so a
/// jump to `scrollOffsetOf(N)` lands exactly on item N and builds only
/// what is on screen. Scrolling back up from there, the list meets cards
/// of their real height and corrects the offset by itself when it reaches
/// the first item (the [SliverList] contract for estimated positions).
///
/// A [FittedListAnchor] remembers the first built item and its place, so a
/// list built again (coming back to a page) starts from the same item
/// instead of walking from the top or guessing from the offset.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The first built item of a [FittedSliverList] and its scroll offset
/// within the sliver, kept by the list's owner across rebuilds of the
/// scroll view. Plain data, written during layout.
class FittedListAnchor {
  int? _index;
  double _offset = 0;

  /// The remembered item, or null.
  int? get index => _index;

  /// Its scroll offset within the sliver.
  double get offset => _offset;

  /// Forgets the item (a new listing starts).
  void clear() => _index = null;
}

/// A [SliverList] of cards that starts near the target instead of walking
/// to it (see the library comment).
class FittedSliverList extends SliverList {
  const FittedSliverList({
    super.key,
    required super.delegate,
    required this.estimatedExtent,
    this.anchor,
  });

  /// Upper bound of one child's main-axis extent (a card plus its gap).
  final double estimatedExtent;

  /// Where the list was, kept across rebuilds of the scroll view; null:
  /// not remembered.
  final FittedListAnchor? anchor;

  /// Items not laid out yet count at [estimatedExtent] each, the same
  /// measure a far start uses, so the list is long enough for a jump to
  /// `N * estimatedExtent` (the average of the cards seen so far would
  /// cut it short). The real length shows once the end is laid out.
  @override
  double? estimateMaxScrollOffset(
    SliverConstraints? constraints,
    int firstIndex,
    int lastIndex,
    double leadingScrollOffset,
    double trailingScrollOffset,
  ) {
    final int? count = delegate.estimatedChildCount;
    if (count == null || estimatedExtent <= 0) {
      return super.estimateMaxScrollOffset(
        constraints,
        firstIndex,
        lastIndex,
        leadingScrollOffset,
        trailingScrollOffset,
      );
    }
    return trailingScrollOffset +
        math.max(0, count - lastIndex - 1) * estimatedExtent;
  }

  @override
  RenderFittedSliverList createRenderObject(BuildContext context) {
    final SliverMultiBoxAdaptorElement element =
        context as SliverMultiBoxAdaptorElement;
    return RenderFittedSliverList(
      childManager: element,
      estimatedExtent: estimatedExtent,
      anchor: anchor,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderFittedSliverList renderObject,
  ) {
    renderObject
      ..estimatedExtent = estimatedExtent
      ..anchor = anchor;
  }
}

/// The render object of [FittedSliverList].
class RenderFittedSliverList extends RenderSliverList {
  RenderFittedSliverList({
    required super.childManager,
    required this._estimatedExtent,
    this.anchor,
  });

  double get estimatedExtent => _estimatedExtent;
  double _estimatedExtent;
  set estimatedExtent(double value) {
    if (value == _estimatedExtent) return;
    _estimatedExtent = value;
    markNeedsLayout();
  }

  /// Where the list was, kept by its owner; null: not remembered.
  FittedListAnchor? anchor;

  @override
  void performLayout() {
    // The layout right after a correction (this list's own at item 0, or
    // ours below) starts from places that correction is about to explain;
    // nothing is held then.
    final ({int index, double offset})? held =
        geometry?.scrollOffsetCorrection != null ? null : _heldCard();
    _startNearTarget();
    super.performLayout();
    if (_keepHeldCardInPlace(held)) {
      _placed.clear();
      return;
    }
    _remember();
    _recordPlaces();
  }

  /// Where each built item started and how tall it was after the last
  /// layout. A card replaced since then (its loading slot became the real
  /// card of its page) keeps its position but has no height yet, so the
  /// item's old height comes from here (the position is only a fallback).
  final Map<int, ({double at, double extent})> _placed =
      <int, ({double at, double extent})>{};

  void _recordPlaces() {
    _placed.clear();
    if (geometry?.scrollOffsetCorrection != null) return;
    for (RenderBox? ch = firstChild; ch != null; ch = childAfter(ch)) {
      final double? at = childScrollOffset(ch);
      if (at == null || !ch.hasSize) continue;
      _placed[indexOf(ch)] = (at: at, extent: paintExtentOf(ch));
    }
  }

  /// The item the reader is looking at: the first built item (a card or a
  /// loading slot) that starts on screen, else the first one that reaches
  /// into the screen, with its scroll offset. A list keeps its FIRST built
  /// child's place, so when an item above that one changes height (a
  /// loading slot becomes the real card of its page, which is rarely 261
  /// dp, the slot's height) every item below it moves. The held item is how
  /// [_keepHeldCardInPlace] notices (D114: visible content does not move
  /// late). An item replaced since the last layout has no height of its
  /// own yet; the one it had then stands in, so a screen full of slots whose
  /// page lands holds its first slot, not the first real card below.
  ({int index, double offset})? _heldCard() {
    final double top = constraints.scrollOffset;
    ({int index, double offset})? reaching;
    for (RenderBox? ch = firstChild; ch != null; ch = childAfter(ch)) {
      final int i = indexOf(ch);
      final ({double at, double extent})? was = _placed[i];
      final double? at = childScrollOffset(ch) ?? was?.at;
      final double? extent = ch.hasSize ? paintExtentOf(ch) : was?.extent;
      if (at == null || extent == null) continue;
      if (at >= top) return (index: i, offset: at);
      if (reaching == null && at + extent > top) {
        reaching = (index: i, offset: at);
      }
    }
    return reaching;
  }

  /// When the held card now starts somewhere else (cards above it changed
  /// height in this layout), moves the scroll offset by the difference in
  /// the same frame: the viewport applies the correction and lays the
  /// list out again, so the card stays at the same place on screen.
  /// Returns true when it asked for that.
  bool _keepHeldCardInPlace(({int index, double offset})? held) {
    if (held == null || geometry?.scrollOffsetCorrection != null) return false;
    for (RenderBox? ch = firstChild; ch != null; ch = childAfter(ch)) {
      if (indexOf(ch) != held.index) continue;
      final double? at = childScrollOffset(ch);
      if (at == null) return false;
      final double delta = at - held.offset;
      if (delta.abs() < 1e-6) return false;
      geometry = SliverGeometry(scrollOffsetCorrection: delta);
      return true;
    }
    return false;
  }

  /// How far from the built children a layout still walks to its offset
  /// (a few cards); beyond it the list starts again at the target.
  double _reach(SliverConstraints c) =>
      2 * math.max(c.viewportMainAxisExtent, _estimatedExtent);

  /// The built range: first and last index with a known place, the first
  /// one's top and the last one's end (a child rebuilt since the last
  /// layout counts at [estimatedExtent]); null when no child has a place.
  ({int a, int b, double top, double end})? _built() {
    RenderBox? first = firstChild;
    while (first != null && childScrollOffset(first) == null) {
      first = childAfter(first);
    }
    RenderBox? last = lastChild;
    while (last != null && childScrollOffset(last) == null) {
      last = childBefore(last);
    }
    if (first == null || last == null) return null;
    final double lastTop = childScrollOffset(last)!;
    return (
      a: indexOf(first),
      b: indexOf(last),
      top: childScrollOffset(first)!,
      end: lastTop + (last.hasSize ? paintExtentOf(last) : _estimatedExtent),
    );
  }

  /// Where item [index] starts in this list's current layout, as the list
  /// itself would place it: a built item where it is; an item after the
  /// built ones [estimatedExtent] apart from the last one's end (the
  /// same measure as [FittedSliverList.estimateMaxScrollOffset]); an item
  /// before them spread evenly from 0 to the first one; with nothing built,
  /// `index * estimatedExtent`. A jump to this offset starts exactly at
  /// [index] (Browse's Jump to page).
  double scrollOffsetOf(int index) {
    final double est = _estimatedExtent;
    final ({int a, int b, double top, double end})? r = _built();
    if (r == null) return index * est;
    if (index > r.b) return r.end + (index - r.b - 1) * est;
    if (index < r.a) return r.a <= 0 ? 0 : r.top * index / r.a;
    for (RenderBox? ch = firstChild; ch != null; ch = childAfter(ch)) {
      if (indexOf(ch) == index) return childScrollOffset(ch) ?? r.top;
    }
    return r.top;
  }

  void _startNearTarget() {
    final double est = _estimatedExtent;
    final int count = childManager.childCount;
    if (est <= 0 || count <= 0) return;
    final SliverConstraints c = constraints;
    final double at0 = c.scrollOffset;
    final double from = math.max(0, at0 + c.cacheOrigin);
    final double to = from + c.remainingCacheExtent;
    final double reach = _reach(c);
    int index;
    double at;
    final ({int a, int b, double top, double end})? r = _built();
    if (r != null) {
      if (from <= r.end + reach && to >= r.top - reach) return;
      // Far from everything built: start at the target, found by the
      // inverse of [scrollOffsetOf].
      if (at0 > r.end) {
        index = math.min(
          count - 1,
          r.b + 1 + ((at0 - r.end) / est + 1e-6).floor(),
        );
        at = r.end + (index - r.b - 1) * est;
      } else {
        index = r.a <= 0
            ? 0
            : (at0 / r.top * r.a + 1e-6).floor().clamp(0, r.a - 1);
        at = r.a <= 0 ? 0 : r.top * index / r.a;
      }
    } else {
      // Nothing placed (a new list, or children rebuilt without a place):
      // near the top, walking from the first item is short; deeper, start
      // where the list last was, else at the estimate.
      if (from <= reach) return;
      index = (at0 / est + 1e-6).floor().clamp(0, count - 1);
      at = index * est;
      final FittedListAnchor? kept = anchor;
      final int? i = kept?.index;
      if (kept != null &&
          i != null &&
          i < count &&
          (kept.offset - at0).abs() <= reach) {
        index = i;
        at = kept.offset;
      }
    }
    // Drop what is built (kept-alive children are cached as usual).
    _placed.clear();
    if (firstChild != null) collectGarbage(childCount, 0);
    addInitialChild(index: index, layoutOffset: at);
  }

  void _remember() {
    final FittedListAnchor? a = anchor;
    final RenderBox? first = firstChild;
    if (a == null || first == null) return;
    if (geometry?.scrollOffsetCorrection != null) return;
    final double? at = childScrollOffset(first);
    if (at == null) return;
    a._index = indexOf(first);
    a._offset = at;
  }
}
