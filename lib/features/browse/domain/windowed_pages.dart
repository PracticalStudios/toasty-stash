import 'dart:collection';

/// Most pages a Browse list keeps in memory at once (E5). Pages further
/// from the viewport are dropped and fetched again by page number when the
/// user scrolls back to them.
const int browseWindowPages = 8;

/// Paged list store with a bounded window of pages in memory (E5,
/// PERFORMANCE-BUDGETS "O(page + prefetch)").
///
/// * Positions: every known page has a length (the real one once fetched,
///   else `perPage`, or the remainder for the last page), and a start index
///   (prefix sums), so the list keeps its full height even when most pages
///   are not in memory.
/// * Items: at most [window] pages are resident; [trim] drops the pages
///   farthest from the viewport page.
/// * Duplicates: a persistent id -> page map. An item whose id belongs to
///   another page is dropped (the pagination rule "items already shown are
///   never shown again"); a page fetched again keeps its own ids.
///
/// Cost with L = listing size, P = page size, W = [window]:
/// * [put]: O(P) id checks, plus O(L/P) start-index updates only when a
///   page's length differs from what was assumed (duplicates, last page).
/// * [itemAt] / [pageOfIndex]: O(log(L/P)) binary search.
/// * [extendTo]: O(pages added). [trim]: O(W).
/// * Memory: O(W·P) items, O(L/P) ints for lengths and starts, O(ids seen)
///   strings for the id map.
class WindowedPages<T> {
  WindowedPages({
    required this.perPage,
    required this.idOf,
    this.window = browseWindowPages,
  }) : assert(perPage > 0),
       assert(window > 0);

  final int perPage;
  final String Function(T item) idOf;
  final int window;

  int _count = 0;
  final List<int> _lengths = <int>[];
  final List<int> _starts = <int>[];
  final List<bool> _fetched = <bool>[];
  final List<List<T>?> _pages = <List<T>?>[];
  final Map<String, int> _owner = <String, int>{};
  final LinkedHashSet<int> _resident = LinkedHashSet<int>();

  /// Id checks done so far (tests assert O(P) work per page).
  int idChecks = 0;

  /// Server total of the listing (last answer).
  int get count => _count;

  /// Pages with a known position (fetched, evicted or not yet fetched).
  int get pagesKnown => _lengths.length;

  /// Pages fetched at least once.
  int get pagesFetched => _fetched.where((bool f) => f).length;

  /// Positions in the list (items in memory plus placeholders).
  int get length => _lengths.isEmpty ? 0 : _starts.last + _lengths.last;

  /// Pages currently in memory.
  int get residentPages => _resident.length;

  bool isResident(int page) => _resident.contains(page);

  bool isFetched(int page) =>
      page >= 1 && page <= _fetched.length && _fetched[page - 1];

  /// Whether the server has a page after the known ones.
  bool get hasMore => pagesKnown * perPage < _count;

  /// Index of the first item of [page] (1-based).
  int startOf(int page) => _starts[page - 1];

  /// Assumed size of a page not fetched yet.
  int _assumed(int page) {
    final int rest = _count - (page - 1) * perPage;
    return rest.clamp(0, perPage);
  }

  /// Makes pages up to [pages] known (placeholders for unfetched ones).
  void extendTo(int pages, {int? count}) {
    if (count != null) _count = count;
    while (_lengths.length < pages) {
      final int page = _lengths.length + 1;
      _starts.add(_lengths.isEmpty ? 0 : _starts.last + _lengths.last);
      _lengths.add(_assumed(page));
      _fetched.add(false);
      _pages.add(null);
    }
  }

  /// Stores the answer for [page] (1-based) and returns the items kept.
  List<T> put(int page, List<T> items, {required int count}) {
    _count = count;
    extendTo(page);
    final List<T> kept = <T>[];
    final Set<String> inPage = <String>{};
    for (final T item in items) {
      idChecks++;
      final String id = idOf(item);
      final int? owner = _owner[id];
      if (owner != null && owner != page) continue;
      if (!inPage.add(id)) continue;
      _owner[id] = page;
      kept.add(item);
    }
    final int i = page - 1;
    _pages[i] = kept;
    _fetched[i] = true;
    _resident.remove(page);
    _resident.add(page);
    if (_lengths[i] != kept.length) {
      _lengths[i] = kept.length;
      for (int p = i + 1; p < _starts.length; p++) {
        _starts[p] = _starts[p - 1] + _lengths[p - 1];
      }
    }
    return kept;
  }

  /// Page (1-based) holding position [index].
  int pageOfIndex(int index) {
    int lo = 0;
    int hi = _starts.length - 1;
    while (lo < hi) {
      final int mid = (lo + hi + 1) >> 1;
      if (_starts[mid] <= index) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  /// Item at [index], or null when its page is not in memory.
  T? itemAt(int index) {
    if (index < 0 || index >= length) return null;
    final int page = pageOfIndex(index);
    final List<T>? items = _pages[page - 1];
    if (items == null) return null;
    final int at = index - _starts[page - 1];
    return at < items.length ? items[at] : null;
  }

  /// Position of the item with [id] when its page is in memory.
  int? indexOfId(String id) {
    final int? page = _owner[id];
    if (page == null) return null;
    final List<T>? items = _pages[page - 1];
    if (items == null) return null;
    for (int i = 0; i < items.length; i++) {
      if (idOf(items[i]) == id) return _starts[page - 1] + i;
    }
    return null;
  }

  /// The item with [id] was deleted on the server: it leaves its page and
  /// the store lines up with the server's page numbers again (every page
  /// after it now starts one item later on the server).
  /// * The count drops by one; the item's page loses it and, when the next
  ///   page is in memory, takes that page's first item at its end (the
  ///   server's page now ends with it): [complete].
  /// * Every later page is dropped (a placeholder again, read anew by page
  ///   number) and its ids forgotten, so the new reads keep every item.
  /// * Not [complete] (the next page was not in memory): the item's page
  ///   is one short until it is read again.
  /// Null when the item is not in memory. O(P + L/P + ids seen).
  ({int index, int page, bool complete})? removeId(String id) {
    final int? page = _owner[id];
    if (page == null) return null;
    final List<T>? items = _pages[page - 1];
    if (items == null) return null;
    final int at = items.indexWhere((T t) => idOf(t) == id);
    if (at < 0) return null;
    final int index = _starts[page - 1] + at;
    final List<T> kept = List<T>.of(items)..removeAt(at);
    _owner.remove(id);
    _count = _count > 0 ? _count - 1 : 0;
    bool complete = page >= _lengths.length;
    if (!complete) {
      final List<T>? next = _pages[page];
      if (next != null && next.isNotEmpty) {
        kept.add(next.first);
        complete = true;
      }
    }
    _owner.removeWhere((String _, int p) => p > page);
    for (final T t in kept) {
      _owner[idOf(t)] = page;
    }
    _pages[page - 1] = kept;
    _lengths[page - 1] = kept.length;
    for (int p = page + 1; p <= _lengths.length; p++) {
      _pages[p - 1] = null;
      _fetched[p - 1] = false;
      _resident.remove(p);
      _lengths[p - 1] = _assumed(p);
    }
    for (int p = page; p < _starts.length; p++) {
      _starts[p] = _starts[p - 1] + _lengths[p - 1];
    }
    return (index: index, page: page, complete: complete);
  }

  /// Drops resident pages farthest from [center] until at most [window]
  /// remain.
  void trim(int center) {
    while (_resident.length > window) {
      int far = _resident.first;
      for (final int p in _resident) {
        if ((p - center).abs() > (far - center).abs()) far = p;
      }
      _resident.remove(far);
      _pages[far - 1] = null;
    }
  }

  /// Calls [visit] with the first index and the items of every page in
  /// memory (O(W·P) in all), for callers that need positions.
  void forEachResident(void Function(int start, List<T> items) visit) {
    for (final int p in _resident) {
      final List<T>? items = _pages[p - 1];
      if (items != null) visit(_starts[p - 1], items);
    }
  }

  /// Items in memory, in list order (O(W·P)).
  List<T> get residentItems => <T>[
    for (int p = 1; p <= _pages.length; p++) ...?_pages[p - 1],
  ];
}
