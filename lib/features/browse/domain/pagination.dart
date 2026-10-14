import 'find_filter.dart';
import 'sort.dart';

/// Stable pagination for a Browse list.
///
/// Rule: one listing uses one fixed sort for all of its pages. A random sort
/// is given its seed once, before page 1, and every later page reuses the
/// same `random_<seed>`; reshuffling starts a new listing from page 1. Pages
/// are 1-based and all use the same `per_page`. Items already shown are never
/// shown again: [WindowedPages.put] drops ids that belong to another page.
class PagedQuery {
  PagedQuery._(this.sort, this.perPage, this.q);

  /// Creates a listing. [nextSeed] supplies randomness for a random sort.
  factory PagedQuery.start({
    required SortSpec sort,
    required int Function(int limit) nextSeed,
    int perPage = FindFilter.defaultPerPage,
    String? q,
  }) {
    if (perPage == 0 || perPage < -1) {
      throw ArgumentError.value(perPage, 'perPage', 'must be > 0 or -1');
    }
    return PagedQuery._(sort.withResolvedRandom(nextSeed), perPage, q);
  }

  /// The fixed sort for every page (random already has its seed).
  final SortSpec sort;
  final int perPage;
  final String? q;

  /// The GraphQL `FindFilterType` input for [page] (1-based).
  Map<String, dynamic> findFilterFor(int page) {
    if (page < 1) throw ArgumentError.value(page, 'page', 'must be >= 1');
    return {
      if (q != null && q!.isNotEmpty) 'q': q,
      'page': page,
      'per_page': perPage,
      'sort': sort.sortKey,
      'direction': sort.direction.wire,
    };
  }

  /// Whether a page after [page] exists given the server's total [count].
  bool hasMore(int page, int count) => perPage != -1 && page * perPage < count;

  /// The number of pages for [count] results.
  int pageCount(int count) {
    if (count <= 0) return 0;
    if (perPage == -1) return 1;
    return (count + perPage - 1) ~/ perPage;
  }

  /// Starts over with a new random seed (same listing otherwise).
  PagedQuery reshuffled(int Function(int limit) nextSeed) =>
      PagedQuery._(sort.reshuffled(nextSeed), perPage, q);
}
