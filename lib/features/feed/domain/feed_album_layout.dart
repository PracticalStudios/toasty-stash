/// Gallery collage layouts (FEED-PORT-SPEC §17): the inline card's
/// batch and layout (`AO:src/features/feed/albumLayout.ts:33-351`,
/// `galleryLightbox.ts:23-42`), the theater's exhaustive layout
/// (`albumLayout.ts:354-567`) and the Feed card's collage (D100.2/.3:
/// the theater layout in the photos' own frame, [`feedAlbumLayout`]).
/// Pure functions of image sizes; "round" is the add-on's `Math.round`
/// ([jsRoundInt]).
library;

import 'dart:math' as math;
import 'dart:ui' show Size;

import '../engine/feed_math.dart';

/// Gap between cells (`SPACING`).
const int albumSpacing = 2;

/// Smallest cell side the layouts accept (`MIN_WIDTH`).
const int albumMinSide = 80;

/// Most cells in one row (`MAX_PER_ROW`).
const int albumMaxPerRow = 5;

/// Candidate cap of the theater search.
const int albumTheaterCandidateCap = 20000;

/// Candidate cap of the Feed card's collage search (P1-A1): the theater
/// layout is exhaustive; the Feed card runs it off the build path and
/// caps it so 12 photos lay out in a few milliseconds (measured ~3 ms at
/// this cap), instead of ~57 ms at [albumTheaterCandidateCap]. Photos 1-7
/// (up to 448 candidates) are never capped; from 8 the search may stop
/// early and the collage differ slightly from the theater's.
const int feedCollageCandidateCap = 1200;

/// One placed image.
class AlbumCell {
  const AlbumCell(this.x, this.y, this.w, this.h);

  final int x;
  final int y;
  final int w;
  final int h;

  @override
  bool operator ==(Object other) =>
      other is AlbumCell &&
      other.x == x &&
      other.y == y &&
      other.w == w &&
      other.h == h;

  @override
  int get hashCode => Object.hash(x, y, w, h);

  @override
  String toString() => 'AlbumCell($x, $y, $w, $h)';
}

/// A layout: cells in image order, the total height, and the horizontal
/// offset that centers a scaled-down theater layout.
class AlbumLayout {
  const AlbumLayout({
    this.cells = const <AlbumCell>[],
    this.total = 0,
    this.offsetX = 0,
  });

  final List<AlbumCell> cells;
  final int total;
  final int offsetX;
}

/// Pixel size of one image (0 or unknown → ratio 1).
class AlbumImageSize {
  const AlbumImageSize(this.width, this.height);

  final num width;
  final num height;

  double get ratio {
    final double r = width / height;
    return r.isFinite && r > 0 ? r : 1;
  }
}

// ------------------------------------------------------------- batches

/// Images per INLINE batch (the Feed card's collage only): the grid size,
/// capped by the card width (below 400 → 4, below 500 → 6, else 12)
/// (TV-208..210). With [window] the size in use is [resolvedGridSize] (a
/// size never picked follows the device: 6 on phones, 9 on tablets);
/// without it a size not offered counts as 9. The viewer's grid pages are
/// never capped by width (D99.6A).
int effectiveBatchSize(int gridSize, double width, {Size? window}) {
  final int size = window != null
      ? resolvedGridSize(gridSize, window)
      : (gridSize > 0 ? gridSize : feedGridSizeTablet);
  return math.min(size, width < 400 ? 4 : (width < 500 ? 6 : 12));
}

/// Photos per page of the viewer's grid (D99.6A): the user's grid size on
/// every screen (9 and 12 are never blocked on phones); left on "by
/// device" (0, or any value not offered), [feedGridSizePhone] on phones
/// and [feedGridSizeTablet] from a 600 dp shortest side.
int resolvedGridSize(int gridSize, Size window) {
  if (feedGridSizes.contains(gridSize)) return gridSize;
  return window.shortestSide >= feedGridTabletFrom
      ? feedGridSizeTablet
      : feedGridSizePhone;
}

/// Default grid page size on phones and on tablets (D99.6A: "4 or 6 on
/// phones, 9 on tablets"), and where tablets start (shortest side, dp).
const int feedGridSizePhone = 6;
const int feedGridSizeTablet = 9;
const double feedGridTabletFrom = 600;

/// First index of the batch holding [index] (TV-206).
int batchStartFor(int index, int size) =>
    size <= 0 ? 0 : (index ~/ size) * size;

/// Slideshow's next batch start, wrapping to 0 (TV-207).
int nextSlideshowStart(int start, int size, int count) =>
    size <= 0 || start + size >= count ? 0 : start + size;

/// Server page (1-based) and page size for the batch at [start]
/// (TV-216).
({int page, int perPage}) imagePageFor(int start, int size) {
  if (size <= 0 || start < 0) return (page: 1, perPage: 1);
  return (page: start ~/ size + 1, perPage: size);
}

// -------------------------------------------------------------- inline

/// Inline card layout for [images] at [width] (spec §17.2).
AlbumLayout inlineAlbumLayout(List<AlbumImageSize> images, int width) {
  if (images.isEmpty || width <= 0) return const AlbumLayout();
  final List<double> r = <double>[
    for (final AlbumImageSize i in images) i.ratio,
  ];
  final int budget = jsRoundInt(width * 1.3);
  if (r.length <= 4) {
    final AlbumLayout l = _small(r, width);
    return l.total > budget ? _squash(l, budget) : l;
  }
  return _rowsWithinBudget(r, width, budget);
}

String _shape(double r) => r > 1.2 ? 'w' : (r < 0.8 ? 'n' : 'q');

AlbumLayout _small(List<double> r, int cw) {
  const int s = albumSpacing;
  switch (r.length) {
    case 1:
      final int h = jsRoundInt(cw / math.max(r[0], 0.5));
      return AlbumLayout(cells: <AlbumCell>[AlbumCell(0, 0, cw, h)], total: h);
    case 2:
      if (_shape(r[0]) == 'w' &&
          _shape(r[1]) == 'w' &&
          (r[0] - r[1]).abs() < 0.2) {
        final int h1 = jsRoundInt(cw / r[0]);
        final int h2 = jsRoundInt(cw / r[1]);
        return AlbumLayout(
          cells: <AlbumCell>[
            AlbumCell(0, 0, cw, h1),
            AlbumCell(0, h1 + s, cw, h2),
          ],
          total: h1 + s + h2,
        );
      }
      final int avail = cw - s;
      final int w1 = jsRoundInt(avail * r[0] / (r[0] + r[1]));
      final int w2 = avail - w1;
      final int h = jsRoundInt(
        math.min(cw.toDouble(), math.max(w1 / r[0], w2 / r[1])),
      );
      return AlbumLayout(
        cells: <AlbumCell>[AlbumCell(0, 0, w1, h), AlbumCell(w1 + s, 0, w2, h)],
        total: h,
      );
    case 3:
      final int avail = cw - s;
      if (_shape(r[0]) == 'n') {
        final int leftW = jsRoundInt(avail * 0.5);
        final int totalH = jsRoundInt(leftW / r[0]);
        final int rightW = avail - leftW;
        final int h1 = jsRoundInt((totalH - s) * r[1] / (r[1] + r[2]));
        final int h2 = totalH - s - h1;
        return AlbumLayout(
          cells: <AlbumCell>[
            AlbumCell(0, 0, leftW, totalH),
            AlbumCell(leftW + s, 0, rightW, h1),
            AlbumCell(leftW + s, h1 + s, rightW, h2),
          ],
          total: totalH,
        );
      }
      final int topH = jsRoundInt(cw / r[0] * 0.66);
      final int w2 = jsRoundInt(avail * r[1] / (r[1] + r[2]));
      final int w3 = avail - w2;
      final int botH = jsRoundInt(math.max(w2 / r[1], w3 / r[2]));
      return AlbumLayout(
        cells: <AlbumCell>[
          AlbumCell(0, 0, cw, topH),
          AlbumCell(0, topH + s, w2, botH),
          AlbumCell(w2 + s, topH + s, w3, botH),
        ],
        total: topH + s + botH,
      );
    default:
      if (_shape(r[0]) == 'w') {
        final int topH = jsRoundInt(cw / r[0] * 0.66);
        final int avail = cw - 2 * s;
        final double sum = r[1] + r[2] + r[3];
        final int w2 = jsRoundInt(avail * r[1] / sum);
        final int w3 = jsRoundInt(avail * r[2] / sum);
        final int w4 = avail - w2 - w3;
        final int botH = jsRoundInt(avail / sum);
        final int y = topH + s;
        return AlbumLayout(
          cells: <AlbumCell>[
            AlbumCell(0, 0, cw, topH),
            AlbumCell(0, y, w2, botH),
            AlbumCell(w2 + s, y, w3, botH),
            AlbumCell(w2 + w3 + 2 * s, y, w4, botH),
          ],
          total: y + botH,
        );
      }
      final int leftW = jsRoundInt((cw - s) * 0.5);
      final int totalH = jsRoundInt(leftW / r[0]);
      final int rightW = cw - s - leftW;
      final double unitH = (totalH - 2 * s) / (1 / r[1] + 1 / r[2] + 1 / r[3]);
      final int h2 = jsRoundInt(unitH / r[1]);
      final int h3 = jsRoundInt(unitH / r[2]);
      final int h4 = totalH - 2 * s - h2 - h3;
      final int x = leftW + s;
      return AlbumLayout(
        cells: <AlbumCell>[
          AlbumCell(0, 0, leftW, totalH),
          AlbumCell(x, 0, rightW, h2),
          AlbumCell(x, h2 + s, rightW, h3),
          AlbumCell(x, h2 + h3 + 2 * s, rightW, h4),
        ],
        total: totalH,
      );
  }
}

/// Heights scaled into [budget]; widths untouched.
AlbumLayout _squash(AlbumLayout l, int budget) {
  if (l.total <= 0) return l;
  final double k = budget / l.total;
  return AlbumLayout(
    cells: <AlbumCell>[
      for (final AlbumCell c in l.cells)
        AlbumCell(c.x, jsRoundInt(c.y * k), c.w, jsRoundInt(c.h * k)),
    ],
    total: budget,
  );
}

AlbumLayout _rowsWithinBudget(List<double> r, int cw, int budget) {
  final double avg = r.reduce((double a, double b) => a + b) / r.length;
  final double target = cw / (avg * math.max(1, (r.length / 3.5).ceil()));
  final AlbumLayout first = _rows(r, cw, target);
  if (first.total <= budget) return first;
  AlbumLayout? best;
  AlbumLayout? shortest;
  for (int s = 1; s <= 12; s++) {
    final AlbumLayout l = _rows(r, cw, budget * s / 12);
    if (shortest == null || l.total < shortest.total) shortest = l;
    if (l.total <= budget && (best == null || l.total > best.total)) best = l;
  }
  return best ?? _squash(shortest!, budget);
}

/// Row breaking by dynamic programming: rows of 1..5 images, height
/// `(cw − (k−1)·2)/Σr`, rows taller than 3T skipped, scanning stops below
/// 0.3T, cost `(h − T)²·k`; no solution → one row. O(N × 5).
AlbumLayout _rows(List<double> r, int cw, double target) {
  final int n = r.length;
  final List<double> best = List<double>.filled(n + 1, double.infinity);
  final List<int> prev = List<int>.filled(n + 1, -1);
  best[0] = 0;
  for (int i = 1; i <= n; i++) {
    double sum = 0;
    for (int k = 1; k <= math.min(albumMaxPerRow, i); k++) {
      final int j = i - k;
      sum += r[j];
      final double h = (cw - (k - 1) * albumSpacing) / sum;
      if (h > 3 * target) continue;
      if (h < 0.3 * target) break;
      if (best[j] == double.infinity) continue;
      final double cost = best[j] + (h - target) * (h - target) * k;
      if (cost < best[i]) {
        best[i] = cost;
        prev[i] = j;
      }
    }
  }
  final List<(int, int)> rows = <(int, int)>[];
  if (best[n] == double.infinity) {
    rows.add((0, n));
  } else {
    int i = n;
    while (i > 0) {
      rows.add((prev[i], i));
      i = prev[i];
    }
  }
  final List<AlbumCell> cells = <AlbumCell>[];
  int y = 0;
  for (final (int from, int to) in rows.reversed) {
    double sum = 0;
    for (int i = from; i < to; i++) {
      sum += r[i];
    }
    final int k = to - from;
    final int rowH = jsRoundInt((cw - (k - 1) * albumSpacing) / sum);
    int x = 0;
    for (int i = from; i < to; i++) {
      final int w = i == to - 1 ? cw - x : jsRoundInt(r[i] * rowH);
      cells.add(AlbumCell(x, y, w, rowH));
      x += w + albumSpacing;
    }
    y += rowH + albumSpacing;
  }
  return AlbumLayout(cells: cells, total: y - albumSpacing);
}

// ------------------------------------------------------- feed collage

/// The Feed card's collage: cells placed in a frame [height] tall
/// (D100.2, D100.3).
class AlbumCollage {
  const AlbumCollage({this.cells = const <AlbumCell>[], this.height = 0});

  /// Cells in image order, already placed in the frame.
  final List<AlbumCell> cells;

  /// Frame height for the width the layout was made at.
  final int height;

  /// Left edge of the cells' bounding box in the frame, offset included
  /// (D214): the waiting placeholder starts here. 0 with no cells.
  int get boxLeft {
    if (cells.isEmpty) return 0;
    int left = cells.first.x;
    for (final AlbumCell c in cells) {
      left = math.min(left, c.x);
    }
    return left;
  }

  /// Width of the cells' bounding box (D214): from [boxLeft] to the
  /// rightmost cell edge. 0 with no cells.
  int get boxWidth {
    if (cells.isEmpty) return 0;
    int right = cells.first.x + cells.first.w;
    for (final AlbumCell c in cells) {
      right = math.max(right, c.x + c.w);
    }
    return right - boxLeft;
  }
}

/// Height of a gallery card's cover placeholder at [width] (P1-A2): the
/// cover's own shape ([coverWidth] × [coverHeight]; 16:9 when unknown)
/// clamped to the same 2:1..4:5 frame as the collage, so the card does
/// not jump when the collage lands. Pure; O(1).
double feedGalleryPlaceholderHeight(
  int? coverWidth,
  int? coverHeight,
  double width,
) {
  final double aspect =
      coverWidth != null &&
          coverHeight != null &&
          coverWidth > 0 &&
          coverHeight > 0
      ? coverWidth / coverHeight
      : 16 / 9;
  return (width / aspect).clamp(width * 0.5, width * 1.25);
}

/// The Feed card's collage of [images] at [width] (D100.2, D100.3): the
/// theater's coverage-scored layout ([theaterAlbumLayout]) made at the
/// tallest frame allowed (4:5, 1.25·width), drawn at its own height
/// clamped between 2:1 (0.5·width) and 4:5, centered. No photo is
/// cropped.
AlbumCollage feedAlbumLayout(List<AlbumImageSize> images, int width) {
  if (images.isEmpty || width <= 0) return const AlbumCollage();
  final int maxHeight = jsRoundInt(width * 1.25);
  final int minHeight = jsRoundInt(width * 0.5);
  final AlbumLayout l = theaterAlbumLayout(
    images,
    width,
    maxHeight,
    candidateCap: feedCollageCandidateCap,
  );
  if (l.cells.isEmpty) return const AlbumCollage();
  int top = l.cells.first.y;
  int bottom = l.cells.first.y + l.cells.first.h;
  for (final AlbumCell c in l.cells) {
    top = math.min(top, c.y);
    bottom = math.max(bottom, c.y + c.h);
  }
  final int content = bottom - top;
  final int height = content < minHeight
      ? minHeight
      : (content > maxHeight ? maxHeight : content);
  final int dy = jsRoundInt((height - content) / 2) - top;
  return AlbumCollage(
    cells: <AlbumCell>[
      for (final AlbumCell c in l.cells)
        AlbumCell(c.x + l.offsetX, c.y + dy, c.w, c.h),
    ],
    height: height,
  );
}

// ------------------------------------------------------------- theater

/// Uniformity penalty: `0.75 · min(1.5, Σ max(0, 1 − a/(0.6·mean)))`;
/// empty or all-zero → 0 (TV-199..203).
double uniformityPenaltyFor(List<double> areas) {
  if (areas.isEmpty) return 0;
  final double mean =
      areas.reduce((double a, double b) => a + b) / areas.length;
  if (!(mean > 0)) return 0;
  double shortfall = 0;
  for (final double a in areas) {
    shortfall += math.max(0, 1 - a / (0.6 * mean));
  }
  return 0.75 * math.min(1.5, shortfall);
}

/// An item of a stacking: one image, or two stacked vertically.
class _Item {
  const _Item.single(this.a) : b = null;
  const _Item.pair(this.a, int this.b);

  final int a;
  final int? b;

  bool get stacked => b != null;

  double ratio(List<double> r) => b == null ? r[a] : 1 / (1 / r[a] + 1 / r[b!]);

  /// Share of the stack's height taken by the top image.
  double topFraction(List<double> r) => (1 / r[a]) / (1 / r[a] + 1 / r[b!]);
}

/// Theater layout (spec §17.3): every stacking of adjacent pairs, every
/// row split, scored by coverage minus penalties; the best one emitted,
/// scaled into [maxHeight] and centered. At most [candidateCap]
/// candidates are scored (O(cap × n)); the Feed card passes its smaller
/// [feedCollageCandidateCap] (P1-A1).
AlbumLayout theaterAlbumLayout(
  List<AlbumImageSize> images,
  int width,
  int maxHeight, {
  int candidateCap = albumTheaterCandidateCap,
}) {
  if (images.isEmpty || width <= 0 || maxHeight <= 0) {
    return const AlbumLayout();
  }
  final List<double> r = <double>[
    for (final AlbumImageSize i in images) i.ratio,
  ];
  final List<List<_Item>> stackings = <List<_Item>>[];
  void stack(int i, List<_Item> acc) {
    if (i >= r.length) {
      stackings.add(List<_Item>.of(acc));
      return;
    }
    stack(i + 1, <_Item>[...acc, _Item.single(i)]);
    if (i + 1 < r.length) stack(i + 2, <_Item>[...acc, _Item.pair(i, i + 1)]);
  }

  stack(0, const <_Item>[]);

  List<List<_Item>>? bestRows;
  double bestScore = double.negativeInfinity;
  int tried = 0;
  outer:
  for (final List<_Item> items in stackings) {
    final int m = items.length;
    final int masks = 1 << (m - 1);
    for (int mask = 0; mask < masks; mask++) {
      if (tried++ >= candidateCap) break outer;
      final List<List<_Item>> rows = <List<_Item>>[];
      List<_Item> row = <_Item>[];
      bool valid = true;
      for (int k = 0; k < m; k++) {
        row.add(items[k]);
        if (k == m - 1 || (mask >> k) & 1 == 1) {
          if (row.length > albumMaxPerRow) {
            valid = false;
            break;
          }
          rows.add(row);
          row = <_Item>[];
        }
      }
      if (!valid) continue;
      final double score = _theaterScore(rows, r, width, maxHeight);
      if (score > bestScore) {
        bestScore = score;
        bestRows = rows;
      }
    }
  }
  if (bestRows == null) return const AlbumLayout();
  return _emitTheater(bestRows, r, width, maxHeight);
}

double _rowHeight(List<_Item> row, List<double> r, int width) {
  double sum = 0;
  for (final _Item it in row) {
    sum += it.ratio(r);
  }
  return (width - (row.length - 1) * albumSpacing) / sum;
}

double _theaterScore(
  List<List<_Item>> rows,
  List<double> r,
  int width,
  int maxHeight,
) {
  double h = (rows.length - 1) * albumSpacing.toDouble();
  final List<double> heights = <double>[];
  for (final List<_Item> row in rows) {
    final double rh = _rowHeight(row, r, width);
    heights.add(rh);
    h += rh;
  }
  final double scale = math.min(1, maxHeight / h);
  final double coverage = scale * scale * h / maxHeight;
  double small = 0;
  int stacks = 0;
  final List<double> areas = <double>[];
  for (int i = 0; i < rows.length; i++) {
    final double rh = heights[i];
    for (final _Item it in rows[i]) {
      final double ratio = it.ratio(r);
      if (!it.stacked) {
        if (ratio * rh * scale < albumMinSide || rh * scale < albumMinSide) {
          small += 0.5;
        }
        areas.add(ratio * rh * rh);
      } else {
        stacks++;
        final double f = it.topFraction(r);
        final double colW = ratio * rh;
        if (colW * scale < albumMinSide) small += 0.5;
        if (rh * scale * f < albumMinSide) small += 0.5;
        if (rh * scale * (1 - f) < albumMinSide) small += 0.5;
        areas
          ..add(colW * rh * f)
          ..add(colW * rh * (1 - f));
      }
    }
  }
  return coverage -
      math.min(small, 2) -
      0.01 * stacks -
      uniformityPenaltyFor(areas);
}

AlbumLayout _emitTheater(
  List<List<_Item>> rows,
  List<double> r,
  int width,
  int maxHeight,
) {
  final Map<int, AlbumCell> placed = <int, AlbumCell>{};
  int y = 0;
  for (final List<_Item> row in rows) {
    final double rh = _rowHeight(row, r, width);
    final int rowH = math.max(1, jsRoundInt(rh));
    int x = 0;
    for (final _Item it in row) {
      final int w = math.max(1, jsRoundInt(it.ratio(r) * rh));
      if (!it.stacked) {
        placed[it.a] = AlbumCell(x, y, w, rowH);
      } else {
        final int inner = math.max(1, rowH - albumSpacing);
        final int top = math.max(1, jsRoundInt(inner * it.topFraction(r)));
        final int bottom = math.max(1, inner - top);
        placed[it.a] = AlbumCell(x, y, w, top);
        placed[it.b!] = AlbumCell(x, y + top + albumSpacing, w, bottom);
      }
      x += w + albumSpacing;
    }
    y += rowH + albumSpacing;
  }
  final int total = y - albumSpacing;
  final List<AlbumCell> cells = <AlbumCell>[
    for (int i = 0; i < r.length; i++) placed[i]!,
  ];
  if (total > maxHeight) {
    final double k = maxHeight / total;
    return AlbumLayout(
      cells: <AlbumCell>[
        for (final AlbumCell c in cells)
          AlbumCell(
            jsRoundInt(c.x * k),
            jsRoundInt(c.y * k),
            jsRoundInt(c.w * k),
            jsRoundInt(c.h * k),
          ),
      ],
      total: jsRoundInt(total * k),
      offsetX: jsRoundInt((width - width * k) / 2),
    );
  }
  final int shift = jsRoundInt((maxHeight - total) / 2);
  return AlbumLayout(
    cells: <AlbumCell>[
      for (final AlbumCell c in cells) AlbumCell(c.x, c.y + shift, c.w, c.h),
    ],
    total: maxHeight,
  );
}

/// Theater height: 90% of the viewport, 96% in full screen
/// (`AO:src/features/feed/GalleryCard.tsx:381-389`).
int theaterMaxHeight(double viewportHeight, {bool fullscreen = false}) =>
    jsRoundInt(viewportHeight * (fullscreen ? 0.96 : 0.9));

/// Theater sort key sent to `findImages`: `random` carries a seed
/// (TV-217).
String theaterSortString(String sort, int seed) =>
    sort == 'random' ? 'random_$seed' : sort;

/// Anything but path ascending reads batches from the server (TV-218).
bool isCustomOrder(String sort, String direction) =>
    !(sort == 'path' && direction == 'asc');

/// Image sort values offered in the theater
/// (`AO:src/features/feed/GalleryCard.tsx:22`).
const List<String> theaterSortValues = <String>[
  'filesize',
  'file_count',
  'date',
  'resolution',
  'title',
  'path',
  'rating',
  'file_mod_time',
  'tag_count',
  'performer_count',
  'random',
  'o_counter',
  'created_at',
  'updated_at',
];

/// Grid sizes offered (`GalleryCard.tsx:987-990`).
const List<int> feedGridSizes = <int>[4, 6, 9, 12];
