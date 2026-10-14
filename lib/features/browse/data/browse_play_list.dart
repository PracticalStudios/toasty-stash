/// "Play all" from a Browse or "See all" scene list (D27.1 continuous
/// playback, fork bc98c208 / 4b8c41dc): the list, with its filter, sort
/// (a random sort keeps its seed) and text search, as the player queue's
/// [PlayListSource]. The queue holds a sliding window of ids and asks for
/// more as it moves.
///
/// Ids are read a page at a time through the same [BrowseSource.list]
/// calls the grid makes (so pages the grid already read come from the
/// session's read cache when offline). At most [maxPages] pages of ids are
/// kept: memory O(maxPages x perPage) ids; each [idsAt] costs O(count /
/// perPage + 1) page reads at most.
library;

import 'dart:collection';
import 'dart:math' as math;

import '../../../core/result.dart';
import '../../player/queue/play_queue_holder.dart' show PlayListSource;
import '../domain/find_filter.dart';
import '../domain/pagination.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/browse_query.dart';
import 'browse_source.dart';

class BrowsePlayListSource implements PlayListSource {
  BrowsePlayListSource({
    required this.source,
    required this.paged,
    required this.filter,
    required this.total,
  });

  /// A list opened with [query] (a detail page's scene shelf, D27.1): its
  /// criteria, text and sort, [perPage] ids per read.
  factory BrowsePlayListSource.forQuery({
    required BrowseSource source,
    required BrowseQuery query,
    required int total,
    int perPage = FindFilter.defaultPerPage,
  }) {
    final Map<String, dynamic> input =
        query.filterInput ?? const <String, dynamic>{};
    return BrowsePlayListSource(
      source: source,
      paged: PagedQuery.start(
        sort: query.sort,
        nextSeed: math.Random().nextInt,
        perPage: perPage,
        q: query.trimmedQ,
      ),
      filter: input.isEmpty ? null : input,
      total: total,
    );
  }

  final BrowseSource source;

  /// The list's paging (sort, direction, text, page size).
  final PagedQuery paged;

  /// The list's `SceneFilterType` input, or null.
  final Map<String, dynamic>? filter;

  @override
  final int total;

  /// Pages of ids kept (least recently used dropped first).
  static const int maxPages = 8;

  final LinkedHashMap<int, List<String>> _pages =
      LinkedHashMap<int, List<String>>();

  int get _perPage => paged.perPage > 0 ? paged.perPage : 24;

  Future<List<String>?> _page(int page) async {
    final List<String>? kept = _pages.remove(page);
    if (kept != null) {
      _pages[page] = kept;
      return kept;
    }
    final Map<String, dynamic> find = paged.findFilterFor(page);
    final Result<BrowsePage> r = await source.list(
      BrowseKind.scene,
      page: page,
      perPage: _perPage,
      sort: find['sort'] as String?,
      direction: find['direction'] as String?,
      q: find['q'] as String?,
      filter: filter,
    );
    final BrowsePage? p = r.valueOrNull;
    if (p == null) return null;
    final List<String> ids = <String>[for (final BrowseItem i in p.items) i.id];
    _pages[page] = ids;
    while (_pages.length > maxPages) {
      _pages.remove(_pages.keys.first);
    }
    return ids;
  }

  /// Ids of positions [start] .. [start] + [count] - 1 (fewer at the end
  /// of the list or when a page can't be read).
  @override
  Future<List<String>> idsAt(int start, int count) async {
    final List<String> out = <String>[];
    if (count <= 0 || start >= total) return out;
    final int per = _perPage;
    final int end = start + count > total ? total : start + count;
    for (int page = start ~/ per + 1; (page - 1) * per < end; page++) {
      final List<String>? ids = await _page(page);
      if (ids == null) break;
      final int base = (page - 1) * per;
      for (int i = 0; i < ids.length; i++) {
        final int at = base + i;
        if (at >= start && at < end) out.add(ids[i]);
      }
      if (ids.length < per) break;
    }
    return out;
  }
}

/// A short list whose ids are all known up front (a gallery page's linked
/// scenes) as a play queue source: memory O(ids), each [idsAt] O(count).
class FixedPlayListSource implements PlayListSource {
  FixedPlayListSource(List<String> ids) : _ids = List<String>.unmodifiable(ids);

  final List<String> _ids;

  @override
  int get total => _ids.length;

  @override
  Future<List<String>> idsAt(int start, int count) async {
    if (count <= 0 || start >= _ids.length || start < 0) return <String>[];
    final int end = math.min(_ids.length, start + count);
    return _ids.sublist(start, end);
  }
}
