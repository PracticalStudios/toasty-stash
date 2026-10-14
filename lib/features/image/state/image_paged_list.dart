import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/domain/windowed_pages.dart';
import '../data/image_list_ref.dart';
import '../data/image_source.dart';

/// Where an [ImagePagedList] is.
enum ImageListPhase { loading, ready, empty, error }

/// The images of one [ImageListRef], read a page at a time and kept in a
/// bounded window (the Browse page store, [WindowedPages]). Shared by the
/// viewer (which swipes through it) and the gallery image grid.
///
/// * The first read is the page holding [ImageListRef.index], so opening
///   image 30 000 of a list reads one page, not 750.
/// * [itemAt] of a position whose page is not in memory returns null and
///   asks for that page (once; a failed page waits for [retry]).
/// * Answers that arrive after [replace] or [dispose] are dropped.
///
/// With L = list length, P = page size, W = [window]: memory O(W·P) cards
/// plus O(L/P) page offsets (500 000 images at P = 40: 12 500 ints) and the
/// ids of pages seen, plus one read count per page that ever failed;
/// [itemAt] O(log(L/P)); each page read O(P).
class ImagePagedList extends ChangeNotifier {
  ImagePagedList({required this._source, required this._list, this.window = 4});

  ImageSource _source;
  ImageListRef _list;
  final int window;

  WindowedPages<ImageCard>? _pages;
  ImageListPhase _phase = ImageListPhase.loading;
  Failure? _failure;
  int _epoch = 0;
  int _generation = 0;
  bool _disposed = false;
  final Set<int> _fetching = <int>{};
  final Map<int, Failure> _failed = <int, Failure>{};
  int _reads = 0;

  /// Successful reads per list page, only for pages that failed once (a
  /// failed page's quiet retry resets its backoff when this changed); a
  /// successful [_load] bumps every entry.
  final Map<int, int> _pageReads = <int, int>{};
  final List<void Function(int start, List<ImageCard> items)> _pageListeners =
      <void Function(int start, List<ImageCard> items)>[];

  /// [listener] hears every page as it arrives (its first position and
  /// its cards), and at once every page already in memory (the gallery
  /// page's justified rows read image sizes this way, O-F29).
  void addPageListener(void Function(int start, List<ImageCard> items) l) {
    _pageListeners.add(l);
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null) return;
    for (int page = 1; page <= p.pagesKnown; page++) {
      if (!p.isResident(page)) continue;
      final int start = p.startOf(page);
      final int end = page < p.pagesKnown ? p.startOf(page + 1) : p.length;
      l(start, <ImageCard>[for (int i = start; i < end; i++) ?p.itemAt(i)]);
    }
  }

  void removePageListener(void Function(int start, List<ImageCard> items) l) =>
      _pageListeners.remove(l);

  void _heard(WindowedPages<ImageCard> p, int page, List<ImageCard> kept) {
    if (_pageListeners.isEmpty) return;
    final int start = p.startOf(page);
    for (final void Function(int, List<ImageCard>) l
        in List<void Function(int, List<ImageCard>)>.of(_pageListeners)) {
      l(start, kept);
    }
  }

  ImageListRef get list => _list;
  ImageListPhase get phase => _phase;
  Failure? get failure => _failure;

  /// Changes every time the list is replaced (a new sort), so views keyed
  /// on it start over instead of reusing positions of the old list (fork
  /// f35b5d5c: the pager is recreated on a sort change).
  int get generation => _generation;

  /// Positions in the list (0 until the first page arrived).
  int get length => _pages?.length ?? 0;

  /// Server total.
  int get count => _pages?.count ?? 0;

  /// Pages in memory (tests check the window bound).
  int get residentPages => _pages?.residentPages ?? 0;

  bool isFailedAt(int index) {
    final WindowedPages<ImageCard>? p = _pages;
    return p != null && _failed.containsKey(p.pageOfIndex(index));
  }

  /// Why the page holding [index] failed, or null when it did not.
  Failure? failureAt(int index) {
    final WindowedPages<ImageCard>? p = _pages;
    return p == null ? null : _failed[p.pageOfIndex(index)];
  }

  /// Reads (the first page or any later one) that succeeded so far: a
  /// quiet retry starts its backoff over when this changed since its
  /// failure (`QuietListRetry.reads`).
  int get reads => _reads;

  /// Successful reads of the list page holding [index] since it first
  /// failed (0 for a page that never failed); a successful (re)load of
  /// the list ([start], [retry] with no index, [replace]) counts as one
  /// for every such page. Unlike [reads], a read of another page never
  /// changes it: a failed page's quiet retry passes
  /// this, so the reads of other pages (or of its own neighbors) cannot
  /// reset its backoff (review media-rework-step3-r2 P1-1).
  int readsAt(int index) {
    final WindowedPages<ImageCard>? p = _pages;
    return p == null ? 0 : _pageReads[p.pageOfIndex(index)] ?? 0;
  }

  /// The list page holding [index] (1-based), or null before the first
  /// page arrived.
  int? pageAt(int index) => _pages?.pageOfIndex(index);

  /// Reads the page holding the opened image first.
  Future<void> start() => _load(_list, _list.index);

  /// Same source, new list (sort change, server switch).
  Future<void> replace(ImageListRef next, {ImageSource? source}) {
    if (source != null) _source = source;
    _list = next;
    _generation++;
    return _load(next, next.index);
  }

  /// Reads the first page again after an error, or the page holding
  /// [index] (not when it is already being read).
  Future<void> retry([int? index]) {
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null || index == null) return _load(_list, index ?? _list.index);
    final int page = p.pageOfIndex(index);
    if (_fetching.contains(page)) return Future<void>.value();
    _failed.remove(page);
    return _fetch(page, _epoch);
  }

  /// Reads again every failed page holding a position in [start, end),
  /// each once; pages in memory or in flight are not read. A theater grid
  /// page can span two list pages (6 or 9 photos per grid page, 40 per
  /// list page): its retry must ask the page that failed, not the one
  /// holding its first photo (review media-rework-step3-r2 P1-1).
  /// O(pages in the range · log(L/P)).
  Future<void> retryFailedIn(int start, int end) {
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null || p.length == 0) return Future<void>.value();
    final int from = start.clamp(0, p.length - 1);
    final int to = end.clamp(0, p.length);
    if (to <= from) return Future<void>.value();
    final int epoch = _epoch;
    final List<Future<void>> reads = <Future<void>>[
      for (
        int page = p.pageOfIndex(from);
        page <= p.pageOfIndex(to - 1);
        page++
      )
        if (_failed.containsKey(page) && !_fetching.contains(page))
          _refetch(page, epoch),
    ];
    return Future.wait(reads);
  }

  Future<void> _refetch(int page, int epoch) {
    _failed.remove(page);
    return _fetch(page, epoch);
  }

  Future<void> _load(ImageListRef list, int index) async {
    final int epoch = ++_epoch;
    _fetching.clear();
    _failed.clear();
    _pages = null;
    _phase = ImageListPhase.loading;
    _failure = null;
    _notify();
    final int page = index ~/ list.perPage + 1;
    final Result<ImagePage> r = await _source.page(list, page);
    if (_disposed || epoch != _epoch) return;
    switch (r) {
      case Ok<ImagePage>(:final ImagePage value):
        _reads++;
        // A (re)load is a successful read of every list page's record: the
        // page it read, and every page that failed before it (a new sort,
        // a server switch or a retry starts the list over). Each failed
        // page's quiet retry sees its count change and starts its backoff
        // over at 1 s, so a page that reached the 5-min lane before the
        // reload does not wait 5 min when it fails again (review
        // media-rework-step3-r3 P3-2). O(pages that ever failed).
        _pageReads.updateAll((int _, int n) => n + 1);
        if (value.count <= 0 || (page == 1 && value.items.isEmpty)) {
          _phase = ImageListPhase.empty;
          _notify();
          return;
        }
        if (value.items.isEmpty) {
          // The list got shorter since the position was taken: start at
          // the first image instead.
          _list = list.at(0);
          return _load(_list, 0);
        }
        final WindowedPages<ImageCard> store = WindowedPages<ImageCard>(
          perPage: list.perPage,
          idOf: (ImageCard c) => c.id,
          window: window,
        )..extendTo(_pageCount(value.count, list.perPage), count: value.count);
        final List<ImageCard> kept = store.put(
          page,
          value.items,
          count: value.count,
        );
        _pages = store;
        _phase = ImageListPhase.ready;
        _heard(store, page, kept);
        _notify();
      case Err<ImagePage>(:final Failure failure):
        _phase = ImageListPhase.error;
        _failure = failure;
        _notify();
    }
  }

  static int _pageCount(int count, int perPage) =>
      count <= 0 ? 0 : (count + perPage - 1) ~/ perPage;

  /// The card at [index], or null while its page is not in memory (the
  /// page is then requested).
  ImageCard? itemAt(int index) {
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null || index < 0 || index >= p.length) return null;
    final ImageCard? c = p.itemAt(index);
    if (c == null) ensure(index);
    return c;
  }

  /// Asks for the page holding [index] unless it is in memory, in flight
  /// or failed. Safe to call during build (the request starts after it).
  void ensure(int index) {
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null || index < 0 || index >= p.length) return;
    final int page = p.pageOfIndex(index);
    if (p.isResident(page) ||
        _fetching.contains(page) ||
        _failed.containsKey(page)) {
      return;
    }
    _fetching.add(page);
    final int epoch = _epoch;
    scheduleMicrotask(() => _fetch(page, epoch));
  }

  Future<void> _fetch(int page, int epoch) async {
    _fetching.add(page);
    final Result<ImagePage> r = await _source.page(_list, page);
    _fetching.remove(page);
    if (_disposed || epoch != _epoch) return;
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null) return;
    switch (r) {
      case Ok<ImagePage>(:final ImagePage value):
        _reads++;
        if (_pageReads.containsKey(page)) {
          _pageReads[page] = _pageReads[page]! + 1;
        }
        final List<ImageCard> kept = p.put(page, value.items, count: p.count);
        p.trim(page);
        _heard(p, page, kept);
      case Err<ImagePage>(:final Failure failure):
        _failed[page] = failure;
        _pageReads.putIfAbsent(page, () => 0);
    }
    _notify();
  }

  /// Keeps the pages around [index] and drops the farthest ones.
  void focus(int index) {
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null || p.length == 0) return;
    p.trim(p.pageOfIndex(index.clamp(0, p.length - 1)));
  }

  /// The image with [id] was deleted on the server: it leaves the list
  /// where it is in memory, the positions after it move up by one, and
  /// views keyed on [generation] start over at their position. Answers
  /// still in flight (counted before the delete) are dropped; the image's
  /// own page is read again when it is one short
  /// ([WindowedPages.removeId]). Returns the image's position, or null
  /// when it is not in memory (nothing changes then). O(P + L/P).
  int? remove(String id) {
    final WindowedPages<ImageCard>? p = _pages;
    if (p == null || _phase != ImageListPhase.ready) return null;
    final ({int index, int page, bool complete})? r = p.removeId(id);
    if (r == null) return null;
    final int epoch = ++_epoch;
    _generation++;
    _fetching.clear();
    _failed.removeWhere((int page, Failure _) => page >= r.page);
    if (p.length == 0) {
      _phase = ImageListPhase.empty;
    } else if (!r.complete) {
      _fetching.add(r.page);
      scheduleMicrotask(() => _fetch(r.page, epoch));
    }
    _notify();
    return r.index;
  }

  /// Replaces the card with [updated]'s id where it is in memory (after a
  /// rating, O-counter or tag write). O(P).
  void patch(ImageCard updated) {
    final WindowedPages<ImageCard>? p = _pages;
    final int? at = p?.indexOfId(updated.id);
    if (p == null || at == null) return;
    final int page = p.pageOfIndex(at);
    final int start = p.startOf(page);
    final int end = page < p.pagesKnown ? p.startOf(page + 1) : p.length;
    final List<ImageCard> items = <ImageCard>[
      for (int i = start; i < end; i++)
        if (p.itemAt(i) case final ImageCard c)
          c.id == updated.id ? updated : c,
    ];
    p.put(page, items, count: p.count);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    super.dispose();
  }
}
