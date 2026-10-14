import 'json_utils.dart';
import 'sort.dart';

/// The saved `find_filter` (`SavedFindFilterType`): text query, sort,
/// direction and page settings. Raw strings are kept so writing back is
/// lossless, including sort keys this client does not know.
class FindFilter {
  const FindFilter({
    this.q,
    this.page,
    this.perPage,
    this.sort,
    this.direction,
    this.extras = const {},
  });

  /// Parses saved JSON. Keys are matched ignoring case, as in Kotlin
  /// `convertFindFilter`. GraphQL `__typename` is dropped.
  factory FindFilter.parse(Map<dynamic, dynamic>? json) {
    if (json == null) return const FindFilter();
    return FindFilter(
      q: getCaseInsensitive(json, 'q')?.toString(),
      page: jsonInt(getCaseInsensitive(json, 'page')),
      perPage: jsonInt(getCaseInsensitive(json, 'per_page')),
      sort: getCaseInsensitive(json, 'sort')?.toString(),
      direction: getCaseInsensitive(json, 'direction')?.toString(),
      extras: {
        for (final e in json.entries)
          if (!_known.contains(e.key.toString().toLowerCase()))
            e.key.toString(): deepCopyJson(e.value),
      },
    );
  }

  static const _known = {
    'q',
    'page',
    'per_page',
    'sort',
    'direction',
    '__typename',
  };

  /// Default page size (`FindFilterType.per_page` doc: defaults to 25).
  static const defaultPerPage = 25;

  final String? q;
  final int? page;

  /// -1 means "all results".
  final int? perPage;

  /// Raw sort string, e.g. `created_at` or `random_109614`.
  final String? sort;

  /// Raw direction string (`ASC` / `DESC`).
  final String? direction;
  final Map<String, dynamic> extras;

  /// The parsed sort, or null when no sort is saved. See [SortSpec.parse].
  SortSpec? sortSpec({bool useRandomSeed = true}) {
    final s = sort;
    if (s == null || s.trim().isEmpty) return null;
    return SortSpec.parse(
      s,
      SortDirection.fromWire(direction),
      useRandomSeed: useRandomSeed,
    );
  }

  FindFilter copyWith({
    String? q,
    int? page,
    int? perPage,
    SortSpec? sortSpec,
  }) => FindFilter(
    q: q ?? this.q,
    page: page ?? this.page,
    perPage: perPage ?? this.perPage,
    sort: sortSpec?.sortKey ?? sort,
    direction: sortSpec?.direction.wire ?? direction,
    extras: extras,
  );

  Map<String, dynamic> toSavedJson() => {
    ...deepCopyMap(extras),
    if (q != null) 'q': q,
    if (page != null) 'page': page,
    if (perPage != null) 'per_page': perPage,
    if (sort != null) 'sort': sort,
    if (direction != null) 'direction': direction,
  };
}
