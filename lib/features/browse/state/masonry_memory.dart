/// The Images masonry plan (D114, browse-cards Q2 B) and the memory of
/// photo shapes it is planned from.
///
/// Built to avoid the Feed masonry bug class (B12/B13, late layouts during
/// layout or drag): every tile's height is a pure function of the column
/// width and the photo's own pixel size, worked out BEFORE layout in
/// [MasonryPlan]. Nothing measures a tile, nothing calls back after
/// layout, and a tile never changes height once its size is known. A
/// position whose page has not been seen yet is planned as a square.
///
/// [MasonryMemory] lives with the list's controller (browse review r1
/// P2-1), so the shapes of pages the list drops (E5 window) or of a list
/// left and opened again are kept: scrolling back or coming back never
/// re-flows.
///
/// Pages that arrive out of order (a jump to page 20, then scrolling up)
/// do not move the photos already shown:
/// * A page seen with no seen neighbour (the jump target) starts a
///   *block*: its first tile begins a level line across all columns, so
///   what follows depends only on photos from there on.
/// * A page seen just above a block (scrolling up from it) joins the block
///   *upward*: it is planned bottom-up from the level line, so it depends
///   only on what is below it.
/// * The block is placed under whatever comes before it (the lowest point
///   its ragged top allows). When an earlier page lands, the block and all
///   after it move by one amount, which the list takes back from the
///   scroll offset in the same frame (MasonrySliverGrid): nothing on
///   screen moves, and no photo changes column.
/// The cost is a seam: where a block meets the photos above it, columns
/// can end at different heights (a gap of up to one photo), once per jump.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable;

import '../domain/windowed_pages.dart';
import '../model/browse_item.dart';

/// Widest and narrowest tile shape (width / height): a panorama or a
/// banner is cropped to these instead of making a sliver or a skyscraper.
const double masonryMinAspect = 0.4;
const double masonryMaxAspect = 2.5;

/// Planned shape (width / height) of a position without a known size.
const double masonryUnknownAspect = 1;

/// How a seen position is planned (see the library comment).
const int _flow = 0; // after the tile before it (or not seen yet)
const int _block = 1; // starts a level line
const int _up = 2; // bottom-up above the next block

/// Positions of every tile of a masonry list. A plan made by a
/// [MasonryMemory] shares its storage with the memory: it is valid until
/// the memory makes the next one.
@immutable
class MasonryPlan {
  const MasonryPlan._({
    required this.columns,
    required this.columnWidth,
    required this.gap,
    required this.tops,
    required this.heights,
    required this.columnOf,
    required this.totalHeight,
    required this.maxHeight,
    required this._aspects,
    required this._roles,
    required this._upLow,
    required this._upHigh,
  });

  /// [aspectOf] gives the width / height of position `i` (<= 0: unknown).
  factory MasonryPlan.build({
    required int columns,
    required double width,
    required double gap,
    required int count,
    required double Function(int index) aspectOf,
  }) {
    final Float32List aspects = Float32List(count);
    for (int i = 0; i < count; i++) {
      final double a = aspectOf(i);
      aspects[i] = a > 0 ? a : (a < 0 ? -1 : 0);
    }
    final _Planner p = _Planner(
      columns: columns,
      width: width,
      gap: gap,
      aspects: aspects,
      roles: Uint8List(count),
      tops: Float64List(count),
      heights: Float64List(count),
      columnOf: Uint8List(count),
      upLow: <int, double>{},
      upHigh: <int, double>{},
    );
    final ({double total, double maxH}) r = p.run(from: 0, count: count);
    return MasonryPlan._(
      columns: p.cols,
      columnWidth: p.colW,
      gap: gap,
      tops: p.tops,
      heights: p.heights,
      columnOf: p.columnOf,
      totalHeight: r.total,
      maxHeight: r.maxH,
      aspects: aspects,
      roles: p.roles,
      upLow: p.upLow,
      upHigh: p.upHigh,
    );
  }

  final int columns;
  final double columnWidth;
  final double gap;
  final Float64List tops;
  final Float64List heights;
  final Uint8List columnOf;
  final double totalHeight;
  final double maxHeight;
  final Float32List _aspects;
  final Uint8List _roles;

  /// Tiles planned bottom-up (above a block) are not in top order among
  /// themselves; for them the search keys are the lowest top from the
  /// tile to the end of its group, and the highest from the group's start
  /// to the tile. Elsewhere both keys are the tile's top, and both key
  /// sequences never decrease.
  final Map<int, double> _upLow;
  final Map<int, double> _upHigh;

  double _low(int i) => _roles[i] == _up ? _upLow[i]! : tops[i];
  double _high(int i) => _roles[i] == _up ? _upHigh[i]! : tops[i];

  int get count => tops.length;

  /// Whether position [i]'s page has been seen (its tile has its own
  /// shape, or is a square for good because the photo has no size).
  bool isSeen(int i) => i >= 0 && i < _aspects.length && _aspects[i] != 0;

  /// Left edge of tile [i] within the sliver's width.
  double leftOf(int i) => columnOf[i] * (columnWidth + gap);

  /// Vertical share of one tile (an average over the list).
  double get averageStep => count == 0 ? 0 : (totalHeight + gap) / count;

  /// First index from which every tile's top is at or after [offset]
  /// (tops never decrease, except among tiles planned bottom-up).
  int lowerBound(double offset) => _search(offset, _low);

  /// First index from which a tile's top may be at or after [offset]:
  /// every tile before it starts above [offset].
  int firstReaching(double offset) => _search(offset, _high);

  int _search(double offset, double Function(int i) key) {
    int lo = 0;
    int hi = count;
    while (lo < hi) {
      final int mid = (lo + hi) >> 1;
      if (key(mid) < offset) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }
}

/// Works out tile positions from index `from` on, into the given arrays.
class _Planner {
  _Planner({
    required int columns,
    required double width,
    required this.gap,
    required this.aspects,
    required this.roles,
    required this.tops,
    required this.heights,
    required this.columnOf,
    required this.upLow,
    required this.upHigh,
  }) : cols = math.max(1, math.min(columns, 255)),
       colW = _columnWidth(columns, width, gap);

  static double _columnWidth(int columns, double width, double gap) {
    final int n = math.max(1, math.min(columns, 255));
    return math.max(0, (width - gap * (n - 1)) / n);
  }

  final int cols;
  final double colW;
  final double gap;
  final Float32List aspects;
  final Uint8List roles;
  final Float64List tops;
  final Float64List heights;
  final Uint8List columnOf;
  final Map<int, double> upLow;
  final Map<int, double> upHigh;

  double _heightOf(int i) {
    final double a = aspects[i];
    final double aspect = a <= 0
        ? masonryUnknownAspect
        : a.clamp(masonryMinAspect, masonryMaxAspect).toDouble();
    return colW / aspect;
  }

  /// Column bottoms (each with its trailing gap) of the tiles before
  /// [from]: the last tile of each column, back to the block [from] is in
  /// (a column with no tile since the block's level line ends there).
  Float64List _bottomsBefore(int from) {
    final Float64List b = Float64List(cols);
    if (from <= 0) return b;
    final List<bool> found = List<bool>.filled(cols, false);
    int left = cols;
    for (int j = from - 1; j >= 0 && left > 0; j--) {
      final int c = columnOf[j];
      if (!found[c]) {
        found[c] = true;
        left--;
        b[c] = tops[j] + heights[j] + gap;
      }
      if (roles[j] == _block) {
        for (int k = 0; k < cols; k++) {
          if (!found[k]) b[k] = tops[j];
        }
        break;
      }
    }
    return b;
  }

  /// Plans positions [from, count); returns the list's height and the
  /// tallest tile planned.
  ({double total, double maxH}) run({
    required int from,
    required int count,
    double maxSoFar = 0,
  }) {
    final Float64List bottoms = _bottomsBefore(from);
    double maxH = maxSoFar;
    int i = from;
    while (i < count) {
      if (roles[i] == _up) {
        int a = i;
        while (a < count && roles[a] == _up) {
          a++;
        }
        if (a < count && roles[a] == _block) {
          maxH = math.max(maxH, _upward(i, a, bottoms));
          i = a;
          // [_upward] left the block's level line in [bottoms].
          maxH = math.max(maxH, _place(i, bottoms));
          i++;
          continue;
        }
        // No block below (should not happen): plan as flowing tiles.
      } else if (roles[i] == _block) {
        double line = 0;
        for (int c = 0; c < cols; c++) {
          line = math.max(line, bottoms[c]);
        }
        for (int c = 0; c < cols; c++) {
          bottoms[c] = line;
        }
      }
      maxH = math.max(maxH, _place(i, bottoms));
      i++;
    }
    double total = 0;
    for (int c = 0; c < cols; c++) {
      total = math.max(total, bottoms[c]);
    }
    return (total: count == 0 ? 0 : total - gap, maxH: maxH);
  }

  /// Puts tile [i] at the end of the shortest column.
  double _place(int i, Float64List bottoms) {
    int c = 0;
    for (int k = 1; k < cols; k++) {
      if (bottoms[k] < bottoms[c]) c = k;
    }
    final double h = _heightOf(i);
    tops[i] = bottoms[c];
    heights[i] = h;
    columnOf[i] = c;
    bottoms[c] += h + gap;
    return h;
  }

  /// Plans tiles [start, block) bottom-up from the block's level line, the
  /// last one first, each on top of the column that reaches least high;
  /// then places the whole group as high as the tiles before it allow.
  /// Leaves the level line in [bottoms].
  double _upward(int start, int block, Float64List bottoms) {
    final Float64List reach = Float64List(cols); // <= 0, from the line
    double maxH = 0;
    for (int j = block - 1; j >= start; j--) {
      int c = 0;
      for (int k = 1; k < cols; k++) {
        if (reach[k] > reach[c]) c = k;
      }
      final double h = _heightOf(j);
      final double top = reach[c] - gap - h;
      tops[j] = top;
      heights[j] = h;
      columnOf[j] = c;
      reach[c] = top;
      maxH = math.max(maxH, h);
    }
    double line = 0;
    for (int c = 0; c < cols; c++) {
      line = math.max(line, bottoms[c] - reach[c]);
    }
    double high = double.negativeInfinity;
    for (int j = start; j < block; j++) {
      tops[j] += line;
      high = math.max(high, tops[j]);
      upHigh[j] = high;
    }
    double low = double.infinity;
    for (int j = block - 1; j >= start; j--) {
      low = math.min(low, tops[j]);
      upLow[j] = low;
    }
    for (int c = 0; c < cols; c++) {
      bottoms[c] = line;
    }
    return maxH;
  }
}

/// Remembers the shape of every photo seen in a list, and hands out the
/// plan for the current sizes. Read from the list's build, never from
/// layout. Kept by the list's controller for as long as the listing.
class MasonryMemory {
  /// Width / height per position: 0 not seen yet, -1 seen with no size.
  Float32List _aspect = Float32List(0);
  Uint8List _role = Uint8List(0);
  Float64List _tops = Float64List(0);
  Float64List _heights = Float64List(0);
  Uint8List _columnOf = Uint8List(0);
  final Map<int, double> _upLow = <int, double>{};
  final Map<int, double> _upHigh = <int, double>{};
  int _known = 0;

  MasonryPlan? _plan;
  int _columns = 0;
  double _width = 0;
  double _gap = 0;
  int _count = 0;
  double _maxH = 0;

  /// First position whose plan may have changed since the last plan.
  int _dirtyFrom = 0;

  /// Forgets everything (a new listing starts).
  void reset() {
    _aspect = Float32List(0);
    _role = Uint8List(0);
    _tops = Float64List(0);
    _heights = Float64List(0);
    _columnOf = Uint8List(0);
    _upLow.clear();
    _upHigh.clear();
    _known = 0;
    _count = 0;
    _maxH = 0;
    _plan = null;
    _dirtyFrom = 0;
  }

  /// Positions the storage holds; grown in chunks (doubling).
  void _ensure(int n) {
    if (n <= _aspect.length) {
      _known = math.max(_known, n);
      return;
    }
    final int cap = math.max(n, math.max(256, _aspect.length * 2));
    Float32List f32(Float32List old) =>
        Float32List(cap)..setRange(0, old.length, old);
    Uint8List u8(Uint8List old) => Uint8List(cap)..setRange(0, old.length, old);
    Float64List f64(Float64List old) =>
        Float64List(cap)..setRange(0, old.length, old);
    _aspect = f32(_aspect);
    _role = u8(_role);
    _tops = f64(_tops);
    _heights = f64(_heights);
    _columnOf = u8(_columnOf);
    _known = math.max(_known, n);
  }

  bool _seen(int i) => i >= 0 && i < _known && _aspect[i] != 0;

  /// Notes the sizes of the photos in memory. Only the first sighting of a
  /// position counts, so a tile never changes shape afterwards.
  void observe(WindowedPages<BrowseItem> pages) {
    _ensure(pages.length);
    final List<(int, List<BrowseItem>)> fresh = <(int, List<BrowseItem>)>[];
    pages.forEachResident((int start, List<BrowseItem> items) {
      if (items.isEmpty || start >= _known) return;
      if (_aspect[start] == 0) fresh.add((start, items));
    });
    if (fresh.isEmpty) return;
    fresh.sort(
      ((int, List<BrowseItem>) a, (int, List<BrowseItem>) b) =>
          a.$1.compareTo(b.$1),
    );
    for (final (int start, List<BrowseItem> items) in fresh) {
      final int end = math.min(start + items.length, _known); // exclusive
      final int role = start == 0 || _seen(start - 1)
          ? _flow
          : (_seen(end) ? _up : _block);
      for (int i = start; i < end; i++) {
        if (_aspect[i] != 0) continue;
        final BrowseItem it = items[i - start];
        final int? w = it.coverWidth;
        final int? h = it.coverHeight;
        _aspect[i] = (w == null || h == null || w <= 0 || h <= 0) ? -1 : w / h;
        _role[i] = role == _block && i > start ? _flow : role;
      }
      _dirtyFrom = math.min(_dirtyFrom, start);
    }
  }

  /// The plan for [count] positions in [columns] columns [width] wide;
  /// the same object while nothing changed. Only positions from the first
  /// changed one on are planned again.
  MasonryPlan plan({
    required int columns,
    required double width,
    required double gap,
    required int count,
  }) {
    final MasonryPlan? cur = _plan;
    final bool sameShape =
        cur != null && columns == _columns && width == _width && gap == _gap;
    if (sameShape && count == _count && _dirtyFrom >= count) return cur;
    _ensure(count);
    int from = sameShape ? math.min(_dirtyFrom, math.min(_count, count)) : 0;
    // Start at the top of the group of upward tiles [from] belongs to.
    while (from > 0 &&
        from < count &&
        (_role[from] == _up || _role[from] == _block) &&
        _role[from - 1] == _up) {
      from--;
    }
    _columns = columns;
    _width = width;
    _gap = gap;
    _count = count;
    _dirtyFrom = 1 << 62;
    final _Planner p = _Planner(
      columns: columns,
      width: width,
      gap: gap,
      aspects: _aspect,
      roles: _role,
      tops: _tops,
      heights: _heights,
      columnOf: _columnOf,
      upLow: _upLow,
      upHigh: _upHigh,
    );
    final ({double total, double maxH}) r = p.run(
      from: from,
      count: count,
      maxSoFar: from == 0 ? 0 : _maxH,
    );
    _maxH = r.maxH;
    return _plan = MasonryPlan._(
      columns: p.cols,
      columnWidth: p.colW,
      gap: gap,
      tops: Float64List.sublistView(_tops, 0, count),
      heights: Float64List.sublistView(_heights, 0, count),
      columnOf: Uint8List.sublistView(_columnOf, 0, count),
      totalHeight: r.total,
      maxHeight: r.maxH,
      aspects: Float32List.sublistView(_aspect, 0, count),
      roles: Uint8List.sublistView(_role, 0, count),
      upLow: _upLow,
      upHigh: _upHigh,
    );
  }
}
