// The `random_<seed>` window, keyset-paged (adaptive For you P2a): each
// page asks for the rows after the last `(shuffle_order, id)` the run read,
// instead of counting the window and skipping `page × perPage` rows.
// Split out of `feed_index_store.dart` (size rule).
part of 'feed_index_store.dart';

/// Where one table's walk through the window stands: in the tail
/// (`shuffle_order >= start`) or, after the wrap, the head
/// (`shuffle_order < start`); the last row read there (null = none yet);
/// [done] once the head is read to its end (one full wrap).
typedef _ShufflePos = ({bool head, int? order, int? id, bool done});

const _ShufflePos _shuffleStart = (
  head: false,
  order: null,
  id: null,
  done: false,
);

/// Where a run stands in the `random_<seed>` window, per table: the
/// keyset cursor of [FeedIndexStore.candidates]. The run that owns it
/// (a For you run, the Feed pipeline's ranked pages) passes the same one
/// for every page; a new run starts with a new one (or [reset]).
///
/// Page 0 always starts at the window's start, so it returns the same rows
/// as the counted window did. The next page continues after the last row
/// the previous page read, so a run never repeats a row within one wrap,
/// however its exclusion list grows or shrinks between pages. The same
/// page asked again (a retry) reads again from where that page started.
/// Any other page, or a different sort, walks from the start, reading keys
/// only for the pages it skips. Memory O(tables).
class ShuffleCursor {
  String? _sort;
  int _page = -1;
  Map<String, _ShufflePos> _from = const <String, _ShufflePos>{};
  Map<String, _ShufflePos> _to = const <String, _ShufflePos>{};

  /// Starts over: the next page reads from the window's start.
  void reset() {
    _sort = null;
    _page = -1;
    _from = const <String, _ShufflePos>{};
    _to = const <String, _ShufflePos>{};
  }

  /// Where [page] of [sort] starts per table, and how many pages to skip
  /// from there first.
  (Map<String, _ShufflePos>, int) _plan(String sort, int page) {
    const Map<String, _ShufflePos> start = <String, _ShufflePos>{};
    if (sort != _sort || page <= 0) return (start, math.max(0, page));
    if (page == _page) return (_from, 0);
    if (page > _page) return (_to, page - _page - 1);
    return (start, page);
  }
}

/// One page of the window being read: the starts it resolved and the ends
/// reached, per table, saved into the cursor once the page is read.
class _ShufflePage {
  _ShufflePage(this.cursor, this.sort, this.page) {
    final (Map<String, _ShufflePos> base, int skip) = cursor._plan(sort, page);
    _base = base;
    this.skip = skip;
    from = Map<String, _ShufflePos>.of(base);
    to = Map<String, _ShufflePos>.of(base);
  }

  final ShuffleCursor cursor;
  final String sort;
  final int page;
  late final Map<String, _ShufflePos> _base;
  late final int skip;
  late final Map<String, _ShufflePos> from;
  late final Map<String, _ShufflePos> to;

  _ShufflePos startOf(String table) => _base[table] ?? _shuffleStart;

  void commit() {
    cursor
      .._sort = sort
      .._page = page
      .._from = from
      .._to = to;
  }
}

extension _ShuffleWindow on FeedIndexStore {
  /// `AO:feed-backend.py:1875-1923` (spec §6 pseudo-code), keyset-paged:
  /// rows in `(shuffle_order, id)` order from `seed mod 2^31`, wrapping
  /// once to the start. Per page O(log N + perPage) through the shuffle
  /// index (plus the excluded rows stepped over), with no count and no
  /// offset; a skipped page reads keys only.
  Future<List<Map<String, Object?>>> _shuffleWindow(
    String table,
    String where,
    String sort,
    int perPage,
    _ShufflePage at,
  ) async {
    final int seed = int.tryParse(sort.substring('random_'.length)) ?? 42;
    final int start = seed % (1 << 31);
    _ShufflePos pos = at.startOf(table);
    for (int i = 0; i < at.skip && !pos.done; i++) {
      pos = (await _shuffleRead(table, where, start, perPage, pos, true)).$2;
    }
    at.from[table] = pos;
    final (List<Map<String, Object?>> rows, _ShufflePos end) =
        await _shuffleRead(table, where, start, perPage, pos, false);
    at.to[table] = end;
    return rows;
  }

  /// Up to [n] rows after [at]: the rest of the tail, then the head.
  Future<(List<Map<String, Object?>>, _ShufflePos)> _shuffleRead(
    String table,
    String where,
    int start,
    int n,
    _ShufflePos at,
    bool keysOnly,
  ) async {
    if (n <= 0 || at.done) return (const <Map<String, Object?>>[], at);
    final String cols = keysOnly ? 'id, shuffle_order' : '*';
    final List<Map<String, Object?>> rows = <Map<String, Object?>>[];
    _ShufflePos pos = at;
    if (!pos.head) {
      final List<Map<String, Object?>> got = await _select(
        'SELECT $cols FROM $table WHERE $where AND '
        '${pos.order == null ? 'shuffle_order >= ?' : '(shuffle_order, id) > (?, ?)'} '
        'ORDER BY shuffle_order, id LIMIT ?',
        <Object?>[
          ...pos.order == null
              ? <Object?>[start]
              : <Object?>[pos.order, pos.id],
          n,
        ],
      );
      rows.addAll(got);
      pos = got.length < n
          ? (head: true, order: null, id: null, done: false)
          : _past(got.last, head: false);
    }
    final int missing = n - rows.length;
    if (missing > 0) {
      final List<Map<String, Object?>> got = await _select(
        'SELECT $cols FROM $table WHERE $where AND '
        '${pos.order == null ? '' : '(shuffle_order, id) > (?, ?) AND '}'
        'shuffle_order < ? ORDER BY shuffle_order, id LIMIT ?',
        <Object?>[
          if (pos.order != null) ...<Object?>[pos.order, pos.id],
          start,
          missing,
        ],
      );
      rows.addAll(got);
      pos = got.length < missing
          ? (head: true, order: null, id: null, done: true)
          : _past(got.last, head: true);
    }
    return (rows, pos);
  }
}

_ShufflePos _past(Map<String, Object?> row, {required bool head}) => (
  head: head,
  order: row['shuffle_order']! as int,
  id: row['id']! as int,
  done: false,
);
