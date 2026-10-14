/// The numbers a reorder writes (D104 7 A). A playlist's order is each
/// video's `scene_index` in the group; the server has no "move" call, so a
/// move rewrites the numbers of the rows between the old and the new place
/// in ONE `scenesUpdate` (rows outside are not touched).
library;

/// One row's new number after a move: [place] is the row's position in
/// the NEW order.
typedef NumberAt = ({int place, int number});

/// Whether [numbers] from [lo] to [hi] are all set and strictly rising:
/// the rows in that range can swap numbers among themselves.
bool rangeIsClean(List<int?> numbers, int lo, int hi) {
  // The rows just outside must be strictly on their side of the range, or
  // a repeated number at the edge would leave two rows tied after the
  // swap (the server's tie order decides, the move would not stick). An
  // empty number above sorts first, so it is fine there.
  if (lo > 0) {
    final int? above = numbers[lo - 1];
    final int? first = numbers[lo];
    if (above != null && first != null && above >= first) return false;
  }
  if (hi + 1 < numbers.length) {
    final int? below = numbers[hi + 1];
    final int? last = numbers[hi];
    if (below == null || (last != null && below <= last)) return false;
  }
  int? last;
  for (int i = lo; i <= hi; i++) {
    final int? n = numbers[i];
    if (n == null) return false;
    if (last != null && n <= last) return false;
    last = n;
  }
  return true;
}

/// Moves item [from] to [to] (indexes in the current order) in a list
/// numbered [numbers]. Returns the rows (by new position) whose number
/// changes, or null when the range has empty, repeated or unordered
/// numbers (a video added in the web UI has none): then the whole list has
/// to be renumbered ([renumberAll]).
///
/// The range keeps the same set of numbers, handed out again in the new
/// order, so the rows above and below keep theirs and the order stays
/// consistent with them, whatever gaps the numbers have.
List<NumberAt>? planMove(List<int?> numbers, int from, int to) {
  if (from == to ||
      from < 0 ||
      to < 0 ||
      from >= numbers.length ||
      to >= numbers.length) {
    return const <NumberAt>[];
  }
  final int lo = from < to ? from : to;
  final int hi = from < to ? to : from;
  if (!rangeIsClean(numbers, lo, hi)) return null;
  // Old position of the row at each new position of the range.
  final List<int> order = <int>[for (int i = lo; i <= hi; i++) i];
  final int moved = order.removeAt(from - lo);
  order.insert(to - lo, moved);
  return <NumberAt>[
    for (int k = 0; k < order.length; k++)
      if (numbers[order[k]] != numbers[lo + k])
        (place: lo + k, number: numbers[lo + k]!),
  ];
}

/// Every row numbered 1..n in the new order after moving [from] to [to];
/// only rows whose number differs from what they have are returned. Needs
/// the whole list (never a partial page).
List<NumberAt> renumberAll(List<int?> numbers, int from, int to) {
  final List<int> order = <int>[for (int i = 0; i < numbers.length; i++) i];
  if (from >= 0 && from < order.length && to >= 0 && to < order.length) {
    final int moved = order.removeAt(from);
    order.insert(to, moved);
  }
  return <NumberAt>[
    for (int k = 0; k < order.length; k++)
      if (numbers[order[k]] != k + 1) (place: k, number: k + 1),
  ];
}

/// Where a drag-reorder drop goes, in the controller's own list.
///
/// The reorder list reports indices from drag start; rows may have come or
/// gone since (undo, bulk remove, a load). [ids] is the controller's list
/// now, [dragged] the dragged row's id, [drawn] the row ids as drawn at drag
/// start (so [dropAt] means the same place), [dropAt] the list's drop index.
/// Returns the from / to places for a move in [ids], or null when the dragged
/// row is gone or the drop changes nothing.
///
/// Target: the row that was right after the drop place in the list as drawn
/// (first one still in [ids]), else right after the nearest earlier drawn row
/// that is still there.
///
/// Rare: a row restored (undo) mid-drag that sits right before the target is
/// in [ids] but was not drawn, so the dragged row lands right before the
/// target, i.e. after that restored row, not between it and the row above.
/// Accepted.
({int from, int to})? dropTarget({
  required List<String> ids,
  required String dragged,
  required List<String> drawn,
  required int dropAt,
}) {
  final int a = ids.indexOf(dragged);
  if (a < 0) return null;
  final List<String> rest = <String>[
    for (final String k in drawn)
      if (k != dragged) k,
  ];
  final Set<String> present = ids.toSet();
  int b = ids.length - 1;
  bool found = false;
  for (int i = dropAt < 0 ? 0 : dropAt; i < rest.length; i++) {
    if (present.contains(rest[i])) {
      b = ids.indexOf(rest[i]);
      // The list without the dragged row.
      if (b > a) b--;
      found = true;
      break;
    }
  }
  if (!found) {
    // Nothing drawn after the drop place is left: go right after the nearest
    // earlier row that is.
    for (
      int i = (dropAt < rest.length ? dropAt : rest.length) - 1;
      i >= 0;
      i--
    ) {
      if (present.contains(rest[i])) {
        final int p = ids.indexOf(rest[i]);
        b = (p > a ? p - 1 : p) + 1;
        break;
      }
    }
  }
  return b == a ? null : (from: a, to: b);
}
