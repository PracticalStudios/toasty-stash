/// Keeps the item at the top of a list at the top across a reflow
/// (rotation, text size, a pane changing the list's width): the user reads
/// an item, not a pixel offset (D84.15, motion audit H4).
///
/// How it works:
/// * Before the reflowed frame is built, the first visible item of the
///   old layout is remembered with how far it is scrolled past the top
///   edge. A window metrics change (rotation, text scale) triggers this by
///   itself; a list whose width can change inside the window (a pane)
///   also calls [AnchoredScrollController.noteLayout].
/// * The scroll position puts that item back during the first layout at
///   the new size ([ScrollPosition.correctForNewDimensions]), so the very
///   first frame drawn at the new size already shows it at the top: no
///   post-frame jump, no wrong frame.
/// * The item is followed by its widget key. [AnchoredScrollController.
///   isItemKey] names the card keys when cards sit inside rows that
///   regroup with the columns (Home For you) or move between boxes
///   (search). Without it, the direct children of the list's lazy slivers
///   are the items (followed by their key, else by their index).
/// * When the reflow moved the item out of the built window, its place is
///   estimated (from the built children, or from the content's length),
///   and the next layout pass of the same frame puts it exactly.
/// * The anchor is kept across several reflows in a row (phone, tablet,
///   phone) until the user or the app scrolls the list or its content
///   changes.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show Drag, DragStartDetails;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// A [ScrollController] that keeps its list's top item on a reflow.
///
/// The anchor lives here, not on the scroll position: a reflow that
/// rebuilds the scroll view (a shell switching layouts) makes a new
/// position, which puts the item back in its very first layout.
class AnchoredScrollController extends ScrollController
    with WidgetsBindingObserver {
  AnchoredScrollController({
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
    this.isItemKey,
  });

  /// Which widget keys name the list's items (cards). Null: the children
  /// of the list's lazy slivers are the items.
  final bool Function(Key key)? isItemKey;

  /// The anchor and its stand-ins, kept until the list is scrolled or its
  /// content changes.
  List<_Anchor>? _held;

  /// A reflow is in effect: an anchor was captured and no scroll of the
  /// user's or the app's hand has happened since. A list can use this to
  /// keep state the reflow must not move (the Feed keeps its playing
  /// preview on the same post, D84.15).
  bool get reflowing => _reflowing;
  bool _reflowing = false;

  /// Whether this frame's layout puts [_held] back.
  bool _armed = false;

  /// Corrections and estimates made in the armed frame (the viewport
  /// allows only a few layout cycles).
  int _corrections = 0;
  int _estimates = 0;

  Object? _signature;
  bool _observing = false;

  /// Call from a [LayoutBuilder] with what drives the list's layout (its
  /// constraints) when it can change without a window metrics change: a
  /// change keeps the top item at the top in that same frame.
  void noteLayout(Object signature) {
    final Object? before = _signature;
    _signature = signature;
    if (before != null && before != signature) _arm();
  }

  /// A correction the list makes itself (a card's frame height landing
  /// after the frame that missed it, see FeedGalleryCard): unlike a scroll
  /// of the user's or the app's hand it keeps the held anchor, so a late
  /// layout cannot drop a reflow the list has not settled yet.
  void nudge(double delta) {
    for (final ScrollPosition p in positions) {
      if (p is _AnchoredScrollPosition) p._nudge(delta);
    }
  }

  @override
  void didChangeMetrics() => _arm();

  @override
  void didChangeTextScaleFactor() => _arm();

  void _arm() {
    if (_armed) return;
    if (_held == null) {
      for (final ScrollPosition p in positions) {
        if (p is _AnchoredScrollPosition) _held ??= p._capture();
      }
    }
    if (_held == null) return;
    _reflowing = true;
    _armed = true;
    _corrections = 0;
    _estimates = 0;
    SchedulerBinding.instance.addPostFrameCallback((_) => _armed = false);
  }

  /// The list moved under the user's or the app's hand: a later reflow
  /// keeps what is at the top then.
  void _release() {
    _held = null;
    _armed = false;
    _reflowing = false;
  }

  @override
  void attach(ScrollPosition position) {
    super.attach(position);
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void detach(ScrollPosition position) {
    super.detach(position);
    if (!hasClients && _observing) {
      _observing = false;
      WidgetsBinding.instance.removeObserver(this);
    }
  }

  @override
  void dispose() {
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    _observing = false;
    super.dispose();
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _AnchoredScrollPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
    owner: this,
  );
}

/// The item kept at the top: its [key] (or, for an unkeyed sliver child,
/// its [index] in the [ordinal]th lazy sliver), and where it sat.
class _Anchor {
  const _Anchor({
    required this.key,
    required this.ordinal,
    required this.index,
    required this.cut,
    required this.lead,
    required this.extent,
    required this.gap,
    required this.fraction,
  });

  final Key? key;
  final int ordinal;
  final int index;

  /// The share of the item scrolled past the top edge (0..0.9), when the
  /// edge cut it.
  final double cut;

  /// The space between the top edge and the item when it sat below the
  /// edge (<= 0: pixels scrolled past it); used when [cut] is 0.
  final double lead;

  /// Its main-axis extent then, and the gap to the next item (sizes cannot
  /// be read during layout; the new extent is told from the new pitch).
  final double extent;
  final double gap;

  /// Where it sat in the content (0..1), to estimate its new place when
  /// the reflow left it outside the built window.
  final double fraction;
}

/// An item found in the tree.
class _Found {
  const _Found(this.box, this.key, this.ordinal, this.index);

  final RenderBox box;
  final Key? key;
  final int ordinal;
  final int index;
}

class _AnchoredScrollPosition extends ScrollPositionWithSingleContext {
  _AnchoredScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
    required this.owner,
  });

  final AnchoredScrollController owner;

  bool Function(Key key)? get isItemKey => owner.isItemKey;

  @override
  ScrollHoldController hold(VoidCallback holdCancelCallback) {
    owner._release();
    return super.hold(holdCancelCallback);
  }

  @override
  Drag drag(DragStartDetails details, VoidCallback dragCancelCallback) {
    owner._release();
    return super.drag(details, dragCancelCallback);
  }

  @override
  void pointerScroll(double delta) {
    owner._release();
    super.pointerScroll(delta);
  }

  @override
  void jumpTo(double value) {
    if (!_nudging) owner._release();
    super.jumpTo(value);
  }

  /// Set while [_nudge] runs: this jump is the list's own correction.
  bool _nudging = false;

  /// Shifts the position by [delta] without dropping the held anchor.
  void _nudge(double delta) {
    _nudging = true;
    try {
      jumpTo(pixels + delta);
    } finally {
      _nudging = false;
    }
  }

  @override
  Future<void> animateTo(
    double to, {
    required Duration duration,
    required Curve curve,
  }) {
    owner._release();
    return super.animateTo(to, duration: duration, curve: curve);
  }

  @override
  bool correctForNewDimensions(
    ScrollMetrics oldPosition,
    ScrollMetrics newPosition,
  ) {
    // The content changed outside a reflow (a new page, new results): the
    // kept anchor may name an item that is no longer the one on top.
    if (!owner._armed) owner._held = null;
    return super.correctForNewDimensions(oldPosition, newPosition);
  }

  // Puts the anchor back in every layout pass of the armed frame, also
  // the first one of a position made during the reflow (which has no old
  // dimensions to correct).
  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    if (!super.applyContentDimensions(minScrollExtent, maxScrollExtent)) {
      return false;
    }
    final List<_Anchor>? anchors = owner._held;
    if (!owner._armed || anchors == null || owner._corrections >= 6) {
      return true;
    }
    final double? target = _targetFor(anchors);
    if (target == null) return true;
    final double at = target.clamp(minScrollExtent, maxScrollExtent);
    if ((at - pixels).abs() < 0.5) return true;
    owner._corrections++;
    correctPixels(at);
    return false;
  }

  // ---------------------------------------------------------------------
  // Capture (outside the list's layout: sizes are readable).

  /// The visible items of the old layout, top first (ties keep the tree
  /// order): the first is the anchor, the next ones stand in for it when
  /// the new layout does not show it any more (content that changes with
  /// the column count).
  List<_Anchor>? _capture() {
    if (!hasPixels || !hasContentDimensions || !hasViewportDimension) {
      return null;
    }
    // At the very top the list stays at the top by itself.
    if (pixels <= minScrollExtent + 0.5) return null;
    final RenderViewportBase? vp = _viewport();
    if (vp == null) return null;
    final List<({_Found f, double y, int order})> seen =
        <({_Found f, double y, int order})>[];
    for (final _Found f in _items(vp)) {
      final double? at = _offsetOf(f.box, vp);
      if (at == null || !f.box.hasSize) continue;
      final double y = at - pixels;
      final double h = _extentOf(f.box.size, vp.axis);
      if (y + h <= 0.5 || y >= viewportDimension) continue;
      seen.add((f: f, y: y, order: seen.length));
    }
    if (seen.isEmpty) return null;
    seen.sort((a, b) {
      if ((a.y - b.y).abs() >= 0.5) return a.y.compareTo(b.y);
      return a.order.compareTo(b.order);
    });
    final double total = maxScrollExtent - minScrollExtent + viewportDimension;
    return <_Anchor>[
      for (final ({_Found f, double y, int order}) e in seen.take(_standIns))
        _anchorOf(e.f, e.y, vp, total),
    ];
  }

  /// How many visible items are kept (the anchor and its stand-ins).
  static const int _standIns = 6;

  _Anchor _anchorOf(_Found f, double y, RenderViewportBase vp, double total) {
    final double h = math.max(1, _extentOf(f.box.size, vp.axis));
    final double? pitch = _pitchOf(f.box, vp);
    return _Anchor(
      key: f.key,
      ordinal: f.ordinal,
      index: f.index,
      cut: y < 0 ? math.min(0.9, -y / h) : 0,
      lead: y < 0 ? 0 : -y,
      extent: h,
      gap: pitch == null ? 0 : math.max(0, pitch - h),
      fraction: total <= 0 ? 0 : ((pixels + y) / total).clamp(0.0, 1.0),
    );
  }

  // ---------------------------------------------------------------------
  // Restore (during the viewport's layout: positions and constraints are
  // readable, sizes are not).

  double? _targetFor(List<_Anchor> anchors) {
    final RenderViewportBase? vp = _viewport();
    if (vp == null) return null;
    final List<_Found> items = _items(vp);
    for (final _Anchor a in anchors) {
      for (final _Found f in items) {
        final bool same = a.key != null
            ? f.key == a.key
            : f.ordinal == a.ordinal && f.index == a.index;
        if (!same) continue;
        final double? at = _offsetOf(f.box, vp);
        if (at == null) continue;
        return at + _within(a, _newExtent(a, f.box, vp));
      }
    }
    // Not laid out now: estimate, and let the next pass put it exactly.
    if (owner._estimates >= 3) return null;
    owner._estimates++;
    final _Anchor a = anchors.first;
    final double? ramp = a.ordinal >= 0 ? _byIndex(a, vp) : null;
    if (ramp != null) return ramp;
    final double total = maxScrollExtent - minScrollExtent + viewportDimension;
    return minScrollExtent + a.fraction * total;
  }

  /// How far the item is scrolled past the top edge in the new layout.
  static double _within(_Anchor a, double extent) =>
      a.cut > 0 ? a.cut * extent : a.lead;

  /// The item's new extent: its tight constraints, else its new pitch less
  /// the old gap, else its old extent.
  double _newExtent(_Anchor a, RenderBox box, RenderViewportBase vp) {
    final BoxConstraints c = box.constraints;
    final bool vertical = vp.axis == Axis.vertical;
    if (vertical ? c.hasTightHeight : c.hasTightWidth) {
      return vertical ? c.maxHeight : c.maxWidth;
    }
    final double? pitch = _pitchOf(box, vp);
    if (pitch != null && pitch - a.gap > 1) return pitch - a.gap;
    return a.extent;
  }

  /// The offset of item [_Anchor.index] from the built children of its
  /// sliver: they lay out in index order on a straight ramp (row by row
  /// in a grid), so the estimate lands within a row of it.
  double? _byIndex(_Anchor a, RenderViewportBase vp) {
    final List<RenderSliverMultiBoxAdaptor> all = _adaptors(vp);
    if (a.ordinal >= all.length) return null;
    final RenderSliverMultiBoxAdaptor s = all[a.ordinal];
    final RenderBox? first = s.firstChild;
    final RenderBox? last = s.lastChild;
    if (first == null || last == null) return null;
    final int i0 = s.indexOf(first);
    final int i1 = s.indexOf(last);
    if (i1 <= i0) return null;
    final double base = s.constraints.precedingScrollExtent;
    final double p0 = base + (s.childScrollOffset(first) ?? 0);
    final double p1 = base + (s.childScrollOffset(last) ?? 0);
    return p0 + (a.index - i0) * (p1 - p0) / (i1 - i0);
  }

  // ---------------------------------------------------------------------
  // Tree helpers.

  RenderViewportBase? _viewport() {
    final RenderObject? root = context.storageContext.findRenderObject();
    RenderViewportBase? found;
    void visit(RenderObject o) {
      if (found != null) return;
      if (o is RenderViewportBase && identical(o.offset, this)) {
        found = o;
        return;
      }
      o.visitChildren(visit);
    }

    if (root != null) visit(root);
    return found;
  }

  /// The lazy slivers of [vp], in order (not the ones of a nested rail).
  static List<RenderSliverMultiBoxAdaptor> _adaptors(RenderViewportBase vp) {
    final List<RenderSliverMultiBoxAdaptor> out =
        <RenderSliverMultiBoxAdaptor>[];
    void visit(RenderObject o) {
      if (o is RenderSliverMultiBoxAdaptor) {
        out.add(o);
        return;
      }
      if (o is RenderSliver) o.visitChildren(visit);
    }

    vp.visitChildren(visit);
    return out;
  }

  /// The live items of the list, in tree order.
  List<_Found> _items(RenderViewportBase vp) {
    final List<_Found> out = <_Found>[];
    final bool Function(Key key)? named = isItemKey;
    final List<RenderSliverMultiBoxAdaptor> slivers = named == null
        ? _adaptors(vp)
        : const <RenderSliverMultiBoxAdaptor>[];
    final Set<RenderObject> seen = <RenderObject>{};
    void visit(Element e) {
      final Key? key = e.widget.key;
      final RenderObject? ro = e.renderObject;
      if (named != null) {
        if (key != null &&
            named(key) &&
            ro is RenderBox &&
            seen.add(ro) &&
            _live(ro, vp)) {
          out.add(_Found(ro, key, -1, -1));
        }
      } else if (ro is RenderBox) {
        final RenderObject? parent = ro.parent;
        // The outermost element of a sliver child carries its key.
        if (parent is RenderSliverMultiBoxAdaptor &&
            seen.add(ro) &&
            _live(ro, vp)) {
          final int ordinal = slivers.indexOf(parent);
          if (ordinal >= 0) {
            out.add(_Found(ro, key, ordinal, parent.indexOf(ro)));
          }
        }
      }
      e.visitChildren(visit);
    }

    (context.storageContext as Element).visitChildren(visit);
    return out;
  }

  /// Whether [o] is laid out in [vp] now (attached, and not a kept-alive
  /// child left out of the layout).
  static bool _live(RenderObject o, RenderViewportBase vp) {
    RenderObject? n = o;
    while (n != null && !identical(n, vp)) {
      if (!n.attached) return false;
      final ParentData? pd = n.parentData;
      if (pd is KeepAliveParentDataMixin && pd.keptAlive) return false;
      n = n.parent;
    }
    return n != null;
  }

  /// [box]'s leading edge as a scroll offset of [vp]'s content, from the
  /// layout offsets alone: paint transforms (a pressed card's scale) may
  /// read sizes, which is not allowed during the viewport's layout. Null
  /// when [box] is not in one of [vp]'s slivers.
  static double? _offsetOf(RenderBox box, RenderViewportBase vp) {
    double inBoxes = 0;
    RenderObject node = box;
    RenderObject? parent = node.parent;
    while (parent != null && !identical(node, vp)) {
      if (parent is RenderSliver) {
        // The first sliver on the list's axis holds the item; slivers of
        // a rail nested across the list add nothing along it.
        if (parent.constraints.axis == vp.axis) {
          final double inSliver =
              parent is RenderSliverMultiBoxAdaptor && node is RenderBox
              ? parent.childScrollOffset(node) ?? 0
              : 0;
          return parent.constraints.precedingScrollExtent + inSliver + inBoxes;
        }
      } else {
        final ParentData? pd = node.parentData;
        if (pd is BoxParentData) {
          inBoxes += vp.axis == Axis.vertical ? pd.offset.dy : pd.offset.dx;
        }
      }
      node = parent;
      parent = node.parent;
    }
    return null;
  }

  static double _extentOf(Size s, Axis axis) =>
      axis == Axis.vertical ? s.height : s.width;

  /// Main-axis distance from the lazy-sliver child holding [box] to the
  /// next child at another position (the row pitch in a grid). Reads
  /// positions only, so it is usable during layout.
  static double? _pitchOf(RenderBox box, RenderViewportBase vp) {
    RenderObject node = box;
    RenderObject? parent = node.parent;
    while (parent != null && !identical(parent, vp)) {
      if (parent is RenderSliverMultiBoxAdaptor &&
          node is RenderBox &&
          parent.constraints.axis == vp.axis) {
        final RenderSliverMultiBoxAdaptor s = parent;
        final double pos = s.childScrollOffset(node) ?? 0;
        for (
          RenderBox? c = s.childAfter(node);
          c != null;
          c = s.childAfter(c)
        ) {
          final double p = s.childScrollOffset(c) ?? pos;
          if (p - pos >= 0.5) return p - pos;
        }
        for (
          RenderBox? c = s.childBefore(node);
          c != null;
          c = s.childBefore(c)
        ) {
          final double p = s.childScrollOffset(c) ?? pos;
          if (pos - p >= 0.5) return pos - p;
        }
        return null;
      }
      node = parent;
      parent = node.parent;
    }
    return null;
  }
}
