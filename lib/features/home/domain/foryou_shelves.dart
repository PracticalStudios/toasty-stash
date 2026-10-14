/// How Home "For you" is drawn (D45.2, `mockups/home-galleries/` variant
/// B): scenes stay the D28 stream of 16:9 cards; the galleries the engine
/// picked are gathered, in the engine's order, into titled sideways
/// "Photo sets" shelves of tall covers placed between the scene rows.
/// Only the presentation: the engine's mix (O-F31) and order are kept.
///
/// The prototype's rules (`bufferedStream`), read from the start of the
/// list (so a longer list only adds rows at its end and rows already
/// shown never move):
///
/// * a shelf after every [ForYouShelfRules.everyFor] scenes (4 on a
///   1-column phone, 3 rows of cards on wider grids: 6 on a 2-column
///   tablet), once at least [ForYouShelfRules.minSets] sets are queued, so
///   a scenes-heavy 4:1 mix shows one about every 12 scenes;
/// * no galleries: no shelf and no gap;
/// * few galleries (the first page holds fewer than
///   [ForYouShelfRules.fewBelow]): one shelf with all of them after the
///   first cadence's scenes, never repeated;
/// * a shelf only lands where a row of cards is complete (tablets);
/// * the list's end (the engine ran out) shows what is still queued.
///
/// D203: every shelf holds [ForYouShelfRules.minSets] to
/// [ForYouShelfRules.maxSets] sets (3 to 6), nudged toward the middle
/// (4-5). Past the list's first shelf, a shelf waits for
/// [ForYouShelfRules.targetSets] sets and falls back to 3 only after
/// [ForYouShelfRules.stallFor] scenes with 3 queued; a queue longer than 6
/// is split into 3-6 shelves with the smallest total distance from 4.5
/// (8 → 4+4, 9 → 5+4, 10 → 5+5, 11 → 6+5). The first shelf shows at
/// the cadence once 3 are queued (D208 Q1 A). Fewer queued sets wait
/// to join the next shelf; leftovers at the list's end join the last shelf
/// when it has room. A queue of [ForYouShelfRules.maxSets] sets is shown
/// at once for the first shelf and of [ForYouShelfRules.laterFlushAt] for
/// later ones (a gallery-only stretch never waits for scenes).
///
/// D208: the band grows with the visible width ([ForYouShelfBand]):
/// phones 3-6, portrait tablets 4-7, landscape tablets 5-9, picked from
/// the window the same way as the grid's columns ([ForYouShelfBand.of]).
/// The constants above are the phone band. Q1 A: the first shelf also
/// waits for the band's minimum (no first shelf of 1-2 mid-list); a list
/// that never gathers that many shows its sets once at the list's end.
/// The layout is a pure function of the list, so a rotation (new columns
/// and band) re-groups the whole list, as the column change always did.
///
/// Cost: O(positions) per call, with no allocation per scene beyond its
/// row; positions dropped from memory (B2-4) are laid out from their
/// kind alone, so the layout never changes when cards are dropped.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart' show Size, immutable;

import '../../../app/shell/window_class.dart';

import '../../browse/model/browse_kind.dart';

/// One entry of the For you list.
sealed class ForYouRow {
  const ForYouRow(this.positions);

  /// List positions shown by this entry, ascending (the engine's order).
  final List<int> positions;
}

/// A row of up to `columns` 16:9 cards.
final class ForYouCardRow extends ForYouRow {
  const ForYouCardRow(super.positions);
}

/// A "Photo sets" shelf; [first] is the list's first shelf (its header
/// carries the "For you" subtitle, as in the prototype).
final class ForYouShelfRow extends ForYouRow {
  const ForYouShelfRow(super.positions, {required this.first});

  final bool first;
}

/// D208 Q2 B: how many sets a shelf holds, by visible width.
@immutable
final class ForYouShelfBand {
  const ForYouShelfBand(this.min, this.max);

  /// Fewest sets in a shelf (a library with fewer shows what exists).
  final int min;

  /// Most sets in one shelf.
  final int max;

  /// Phones (either orientation): 3-6 (D203).
  static const ForYouShelfBand phone = ForYouShelfBand(3, 6);

  /// Portrait tablets: 4-7.
  static const ForYouShelfBand tabletPortrait = ForYouShelfBand(4, 7);

  /// Landscape tablets: 5-9.
  static const ForYouShelfBand tabletLandscape = ForYouShelfBand(5, 9);

  /// The band for [window], with the grid's phone/tablet and orientation
  /// test ([MediaGridLayout.resolve]).
  static ForYouShelfBand of(Size window) {
    if (window.shortestSide < WindowBreakpoints.medium) return phone;
    return window.height >= window.width ? tabletPortrait : tabletLandscape;
  }

  /// Sets a later shelf waits for (the middle, rounded down: 4, 5, 7).
  int get target => (min + max) ~/ 2;

  /// Galleries queued before a later shelf is shown regardless of scenes.
  int get laterFlushAt => max - 1;

  /// Sets of [queued] that go into the next shelf: the first shelf of the
  /// split of [queued] into [min]-[max] sets with the smallest total
  /// distance from the middle (fewer shelves, then larger first, on
  /// ties), never leaving fewer than [min] behind.
  int takeCount(int queued) {
    if (queued <= max) return queued;
    const int big = 1 << 30;
    final int mid2 = min + max;
    final List<int> cost = List<int>.filled(queued + 1, big);
    final List<int> count = List<int>.filled(queued + 1, big);
    cost[0] = 0;
    count[0] = 0;
    for (int i = 0; i <= queued; i++) {
      if (i != 0 && (i < min || cost[i] >= big)) continue;
      for (int k = min; k <= max; k++) {
        final int j = i + k;
        if (j > queued) continue;
        final int c = cost[i] + (2 * k - mid2).abs();
        final int n = count[i] + 1;
        if (c < cost[j] || (c == cost[j] && n < count[j])) {
          cost[j] = c;
          count[j] = n;
        }
      }
    }
    int bestK = min;
    int bestCost = big;
    int bestLen = big;
    for (int k = max; k >= min; k--) {
      if (k > queued) continue;
      final int rest = queued - k;
      if (rest != 0 && (rest < min || cost[rest] >= big)) continue;
      final int c = (2 * k - mid2).abs() + (rest == 0 ? 0 : cost[rest]);
      final int n = 1 + (rest == 0 ? 0 : count[rest]);
      if (c < bestCost || (c == bestCost && n < bestLen)) {
        bestCost = c;
        bestLen = n;
        bestK = k;
      }
    }
    return bestK;
  }
}

abstract final class ForYouShelfRules {
  /// Scenes between shelves on a 1-column list.
  static const int phoneEvery = 4;

  /// Rows of cards between shelves on a wider grid.
  static const int rowsBetween = 3;

  /// Fewest sets in a shelf (D203; a library with fewer shows what exists).
  static const int minSets = 3;

  /// A first page with fewer sets than this is a "few galleries" library.
  static const int fewBelow = 6;

  /// Most sets in one shelf (D203); a queue this long is shown at once and
  /// extras beyond it are deferred to the next shelf.
  static const int maxSets = 6;

  /// Sets a later shelf waits for (D203 middle nudge).
  static const int targetSets = 4;

  /// Galleries queued before a later shelf is shown regardless of scenes
  /// (gallery runs become 5s, not 6s).
  static const int laterFlushAt = 5;

  /// Sets of [queued] that go into the next shelf: the first shelf of the
  /// split of [queued] into 3-6 sets with the smallest total distance from
  /// 4.5 (fewer shelves, then larger first, on ties), never leaving 1 or 2
  /// behind.
  static int takeCount(int queued) => ForYouShelfBand.phone.takeCount(queued);

  /// Scenes between shelves for a grid of [columns].
  static int everyFor(int columns) =>
      columns <= 1 ? phoneEvery : columns * rowsBetween;

  /// Scenes a queued set waits before it is shown on its own.
  static int stallFor(int columns) => everyFor(columns) * minSets;
}

/// Lays out positions 0 .. `kinds.length - 1` (their kinds; galleries go to
/// shelves, everything else to card rows) for a grid of [columns].
/// [firstPage] is the size of the list's first page; [complete] is true
/// once the list has ended, so what is still queued is shown.
List<ForYouRow> layoutForYou({
  required List<BrowseKind> kinds,
  required int columns,
  required int firstPage,
  required bool complete,
  ForYouShelfBand band = ForYouShelfBand.phone,
}) {
  final int cols = math.max(1, columns);
  final int every = ForYouShelfRules.everyFor(cols);
  final int stall = ForYouShelfRules.stallFor(cols);
  final List<ForYouRow> rows = <ForYouRow>[];
  List<int> row = <int>[];
  final List<List<int>> waiting = <List<int>>[];
  bool anyShelf = false;

  void emitShelf(List<int> sets) {
    rows.add(ForYouShelfRow(List<int>.unmodifiable(sets), first: !anyShelf));
    anyShelf = true;
  }

  // A shelf waits for the current row of cards to complete.
  void placeShelf(List<int> sets) {
    if (sets.isEmpty) return;
    if (row.isEmpty) {
      emitShelf(sets);
    } else {
      waiting.add(sets);
    }
  }

  void addCard(int p) {
    row.add(p);
    if (row.length < cols) return;
    rows.add(ForYouCardRow(List<int>.unmodifiable(row)));
    row = <int>[];
    for (final List<int> s in waiting) {
      emitShelf(s);
    }
    waiting.clear();
  }

  final int head = math.min(firstPage, kinds.length);
  final List<int> fewSets = <int>[
    for (int i = 0; i < head; i++)
      if (kinds[i] == BrowseKind.gallery) i,
  ];
  final bool few =
      fewSets.isNotEmpty && fewSets.length < ForYouShelfRules.fewBelow;
  bool fewPending = few;
  List<int> queue = <int>[];
  int since = 0;
  int waited3 = 0;

  // D203: shows the first [ForYouShelfRules.takeCount] sets of [pool] as
  // one shelf and returns the rest, which stay queued for the next shelf.
  List<int> flush(List<int> pool) {
    final int n = band.takeCount(pool.length);
    placeShelf(pool.sublist(0, n));
    since = 0;
    waited3 = 0;
    return pool.sublist(n);
  }

  for (int p = 0; p < kinds.length; p++) {
    if (kinds[p] == BrowseKind.gallery) {
      // Few: the first page's sets are held for their one shelf.
      if (few && p < head) continue;
      queue.add(p);
      final int limit = anyShelf ? band.laterFlushAt : band.max;
      if (!fewPending && queue.length >= limit) {
        queue = flush(queue);
      }
      continue;
    }
    addCard(p);
    since++;
    if (anyShelf) {
      final int waitingFor = (fewPending ? fewSets.length : 0) + queue.length;
      if (waitingFor >= band.min) waited3++;
    }
    if (since < every) continue;
    final List<int> pool = <int>[if (fewPending) ...fewSets, ...queue];
    // D208 Q1 A: the first shelf waits for the band's minimum at the
    // cadence (fewer wait for the list's end). Later shelves (D203) wait
    // for the middle and fall back to the minimum only after the stall
    // with the minimum queued.
    if (!anyShelf) {
      if (pool.length >= band.min) {
        fewPending = false;
        queue = flush(pool);
      }
    } else if (pool.length >= band.target ||
        (pool.length >= band.min && waited3 >= stall)) {
      fewPending = false;
      queue = flush(pool);
    }
  }
  if (complete) {
    List<int> pool = <int>[if (fewPending) ...fewSets, ...queue];
    while (pool.isNotEmpty) {
      if (pool.length < band.min &&
          _joinLastShelf(rows, waiting, pool, band.max)) {
        break;
      }
      pool = flush(pool);
    }
    if (row.isNotEmpty) rows.add(ForYouCardRow(List<int>.unmodifiable(row)));
    for (final List<int> s in waiting) {
      emitShelf(s);
    }
  } else if (row.isNotEmpty) {
    // The last row so far; later pages complete it in place.
    rows.add(ForYouCardRow(List<int>.unmodifiable(row)));
  }
  return rows;
}

/// D203: at the list's end, 1 or 2 leftover sets join the last shelf when
/// it has room (so no shelf of 1 or 2 stands alone); false when there is
/// no such shelf and they must show alone.
bool _joinLastShelf(
  List<ForYouRow> rows,
  List<List<int>> waiting,
  List<int> sets,
  int maxSets,
) {
  if (waiting.isNotEmpty) {
    if (waiting.last.length + sets.length > maxSets) {
      return false;
    }
    waiting.last.addAll(sets);
    return true;
  }
  final int i = rows.lastIndexWhere((ForYouRow r) => r is ForYouShelfRow);
  if (i < 0 || rows[i].positions.length + sets.length > maxSets) {
    return false;
  }
  final ForYouShelfRow old = rows[i] as ForYouShelfRow;
  rows[i] = ForYouShelfRow(<int>[...old.positions, ...sets], first: old.first);
  return true;
}
