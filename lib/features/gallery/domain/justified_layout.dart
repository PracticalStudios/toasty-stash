/// Justified rows for the gallery page's images (owner finding O-F29;
/// Google Photos / Flickr style): every image keeps its own aspect ratio,
/// uncropped; each row has one height, and the widths are scaled so a full
/// row fills the width exactly; the last row keeps the target height and
/// is not stretched. Aspect ratios are clamped for the layout so a
/// panorama or a very tall image never makes a huge or a tiny row.
///
/// Incremental: images whose size is not known yet count as squares; when
/// a page of sizes arrives ([JustifiedLayout.setAspects]) only the rows
/// from the first changed image are broken again, and the work stops as
/// soon as a row starts where it started before (every row after it is
/// the same). With N images and k per row: memory O(N) (a float per image,
/// an int and a double per row), a page of P sizes costs O(P) row
/// breaking plus O(N/k) to refresh the row tops.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Aspect ratio used for an image of unknown size.
const double justifiedUnknownAspect = 1;

class JustifiedLayout {
  JustifiedLayout({
    required this.width,
    required this.targetHeight,
    required this.gap,
    this.minAspect = 0.5,
    this.maxAspect = 3,
  }) : assert(width > 0 && targetHeight > 0 && gap >= 0);

  final double width;
  final double targetHeight;
  final double gap;
  final double minAspect;
  final double maxAspect;

  Float32List _aspects = Float32List(0);
  int _count = 0;

  // Rows: first image, height, top; [_rows] of them are valid.
  Int32List _starts = Int32List(0);
  Float64List _heights = Float64List(0);
  Float64List _tops = Float64List(0);
  int _rows = 0;

  /// Images laid out.
  int get count => _count;

  /// Rows.
  int get rowCount => _rows;

  /// Height of all rows with the gaps between them.
  double get extent => _rows == 0 ? 0 : _tops[_rows - 1] + _heights[_rows - 1];

  /// The layout's aspect of image [i] (clamped).
  double aspectAt(int i) => _aspects[i];

  int rowStart(int row) => _starts[row];
  int rowLength(int row) =>
      (row + 1 < _rows ? _starts[row + 1] : _count) - _starts[row];
  double rowHeight(int row) => _heights[row];
  double rowTop(int row) => _tops[row];

  /// Whether [row] is the last one (kept at the target height).
  bool isLastRow(int row) => row == _rows - 1;

  /// Widths of the images of [row]; a full row sums to [width] with its
  /// gaps (the last image takes the rounding rest).
  List<double> rowWidths(int row) {
    final int start = _starts[row];
    final int n = rowLength(row);
    final double h = _heights[row];
    final List<double> w = List<double>.filled(n, 0);
    double used = 0;
    for (int i = 0; i < n; i++) {
      w[i] = _aspects[start + i] * h;
      used += w[i];
    }
    if (!_isShortLast(row)) {
      final double room = width - gap * (n - 1);
      w[n - 1] += room - used;
    }
    return w;
  }

  /// The row holding image [index] (binary search, O(log rows)).
  int rowOf(int index) {
    int lo = 0;
    int hi = _rows - 1;
    while (lo < hi) {
      final int mid = (lo + hi + 1) >> 1;
      if (_starts[mid] <= index) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// The row at [offset] from the top of the layout.
  int rowAt(double offset) {
    int lo = 0;
    int hi = _rows - 1;
    while (lo < hi) {
      final int mid = (lo + hi + 1) >> 1;
      if (_tops[mid] <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// The same images laid out for another [width] / [targetHeight]
  /// (rotation, resize). O(N).
  JustifiedLayout resized({
    required double width,
    required double targetHeight,
  }) {
    final JustifiedLayout l = JustifiedLayout(
      width: width,
      targetHeight: targetHeight,
      gap: gap,
      minAspect: minAspect,
      maxAspect: maxAspect,
    );
    l._aspects = Float32List.fromList(_aspects);
    l._count = _count;
    l._relayout(0, _count, force: true);
    return l;
  }

  /// Sets the number of images (all new ones unknown) and lays out.
  void setCount(int count) {
    if (count == _count) return;
    final Float32List a = Float32List(count);
    final int keep = math.min(count, _count);
    a.setRange(0, keep, _aspects);
    for (int i = keep; i < count; i++) {
      a[i] = justifiedUnknownAspect;
    }
    _aspects = a;
    _count = count;
    // A change of length changes which row is last: lay out from the
    // row holding the old end.
    _relayout(keep == 0 ? 0 : keep - 1, count, force: true);
  }

  /// Sizes of images from [start] on (width, height; 0 = unknown).
  void setAspects(int start, List<(num, num)> sizes) {
    int first = -1;
    int last = -1;
    for (int k = 0; k < sizes.length; k++) {
      final int i = start + k;
      if (i < 0 || i >= _count) continue;
      final double a = clampAspect(sizes[k].$1, sizes[k].$2);
      if (a != _aspects[i]) {
        _aspects[i] = a;
        if (first < 0) first = i;
        last = i;
      }
    }
    if (first >= 0) _relayout(first, last);
  }

  /// [w] / [h] clamped to the layout range; unknown sizes are squares.
  double clampAspect(num w, num h) {
    if (w <= 0 || h <= 0) return justifiedUnknownAspect;
    return (w / h).clamp(minAspect, maxAspect).toDouble();
  }

  bool _isShortLast(int row) {
    if (row != _rows - 1) return false;
    final int start = _starts[row];
    double natural = 0;
    for (int i = start; i < _count; i++) {
      natural += _aspects[i] * targetHeight;
    }
    return natural + gap * (_count - start - 1) < width;
  }

  /// Breaks rows again from the row holding [index]; stops once a row
  /// starts where an old row started past [last] (the last changed image).
  void _relayout(int index, int last, {bool force = false}) {
    if (_count == 0) {
      _rows = 0;
      return;
    }
    int row = _rows == 0 ? 0 : rowOf(math.min(index, _count - 1));
    // The row before may have taken fewer images than it can now.
    if (row > 0) row--;
    final Int32List oldStarts = _starts;
    final int oldRows = _rows;
    int i = row < oldRows ? oldStarts[row] : 0;
    if (row >= oldRows) row = 0;
    final List<int> starts = <int>[];
    final List<double> heights = <double>[];
    int resume = -1;
    while (i < _count) {
      // Realigned with an old row past the change: the rest is the same.
      if (!force && starts.isNotEmpty && i > last) {
        final int old = _find(oldStarts, oldRows, i);
        if (old >= 0) {
          resume = old;
          break;
        }
      }
      final (int n, double h) = _breakRow(i);
      starts.add(i);
      heights.add(h);
      i += n;
    }
    final int tail = resume < 0 ? 0 : oldRows - resume;
    final int total = row + starts.length + tail;
    final Int32List ns = Int32List(total);
    final Float64List nh = Float64List(total);
    ns.setRange(0, row, oldStarts);
    nh.setRange(0, row, _heights);
    for (int k = 0; k < starts.length; k++) {
      ns[row + k] = starts[k];
      nh[row + k] = heights[k];
    }
    if (tail > 0) {
      ns.setRange(row + starts.length, total, oldStarts, resume);
      nh.setRange(row + starts.length, total, _heights, resume);
    }
    // The last row may have changed from full to short: lay it out again.
    if (total > 0 && resume >= 0) {
      final (int _, double lastH) = _breakRow(ns[total - 1]);
      nh[total - 1] = lastH;
    }
    _starts = ns;
    _heights = nh;
    _rows = total;
    final Float64List tops;
    if (_tops.length >= total) {
      tops = _tops;
    } else {
      tops = Float64List(math.max(total, _tops.length * 2))
        ..setRange(0, math.min(row, _tops.length), _tops);
    }
    double y = row == 0 ? 0 : tops[row - 1] + nh[row - 1] + gap;
    for (int r = row; r < total; r++) {
      tops[r] = y;
      y += nh[r] + gap;
    }
    _tops = tops;
  }

  static int _find(Int32List starts, int rows, int value) {
    int lo = 0;
    int hi = rows - 1;
    while (lo <= hi) {
      final int mid = (lo + hi) >> 1;
      final int v = starts[mid];
      if (v == value) return mid;
      if (v < value) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return -1;
  }

  /// One row from image [start]: how many images and its height. Images
  /// are added while the row is narrower than the width at the target
  /// height; the row then ends with or without the last one, whichever
  /// height is nearer the target. A short last row keeps the target.
  (int, double) _breakRow(int start) {
    double sum = 0;
    int n = 0;
    while (start + n < _count) {
      final double a = _aspects[start + n];
      final double withIt = sum + a;
      final int k = n + 1;
      final double natural = withIt * targetHeight + gap * (k - 1);
      if (natural >= width) {
        final double hWith = (width - gap * (k - 1)) / withIt;
        if (n == 0) return (1, hWith);
        final double hWithout = (width - gap * (n - 1)) / sum;
        return (hWith - targetHeight).abs() <= (hWithout - targetHeight).abs()
            ? (k, hWith)
            : (n, hWithout);
      }
      sum = withIt;
      n = k;
    }
    return (n, targetHeight);
  }
}
