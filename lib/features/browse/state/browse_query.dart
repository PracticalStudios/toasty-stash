import '../domain/criterion.dart';
import '../domain/object_filter.dart';
import '../domain/saved_filter.dart';
import '../domain/sort.dart';
import '../model/browse_kind.dart';

/// Grid, list or wall presentation (prototype view sheet "Mode"). The
/// wall (C3) is a third mode because the parity matrix requires it; it
/// exists only for [BrowseKind.hasWall] kinds.
enum BrowseViewMode { grid, list, wall }

/// What a Browse list asks the server for: text, criteria, sort, and the
/// saved filter it came from. Immutable; the random seed is part of [sort]
/// so every page of one listing uses the same shuffle.
class BrowseQuery {
  BrowseQuery({
    required this.kind,
    this.q = '',
    ObjectFilter? filter,
    SortSpec? sort,
    this.savedFilterId,
    this.savedFilterName,
    this.followsSortMemory = false,
    this.baseFilter,
  }) : filter = filter ?? ObjectFilter(kind.entity),
       sort = sort ?? SortCatalog.defaults[kind.entity]!;

  final BrowseKind kind;
  final String q;
  final ObjectFilter filter;
  final SortSpec sort;

  /// The saved filter this query was loaded from (shown as a chip and on
  /// the Saved pill), if any.
  final String? savedFilterId;
  final String? savedFilterName;

  /// A list opened with this query (a performer / studio / tag / group
  /// page's list) starts in the kind's remembered sort (D49) when there is
  /// one, instead of [sort].
  final bool followsSortMemory;

  /// Criteria every read of this list carries under the user's own
  /// ([filter]): fixed, never shown or edited in the filter sheet or the
  /// chips, and kept by "Clear all" (search's Scenes list reads "title or
  /// path has the words, or linked to the top result", D87.2). Null: none.
  final ObjectFilter? baseFilter;

  String? get trimmedQ => q.trim().isEmpty ? null : q.trim();

  /// The GraphQL `*FilterType` input of this list: [filter] AND
  /// [baseFilter]; null when both are empty.
  Map<String, dynamic>? get filterInput => combinedFilterInput(filter);

  /// [user] (a draft of this list's criteria) AND [baseFilter], as the
  /// GraphQL input; null when both are empty.
  Map<String, dynamic>? combinedFilterInput(ObjectFilter user) {
    final Map<String, dynamic> own = user.isEmpty
        ? <String, dynamic>{}
        : user.toGraphQL().input;
    final ObjectFilter? base = baseFilter;
    final Map<String, dynamic> fixed = base == null || base.isEmpty
        ? const <String, dynamic>{}
        : base.toGraphQL().input;
    if (fixed.isEmpty) return own.isEmpty ? null : own;
    if (own.isEmpty) return fixed;
    // Stash: the criteria of one level all hold, AND a nested filter holds.
    final Object? ownAnd = own['AND'];
    return <String, dynamic>{
      ...own,
      'AND': ownAnd is Map<String, dynamic>
          ? <String, dynamic>{...fixed, 'AND': ownAnd}
          : fixed,
    };
  }

  bool get hasActive =>
      trimmedQ != null || !filter.isEmpty || savedFilterId != null;

  /// Criteria shown as chips (sub-filters and unsupported ones included).
  List<Criterion> get criteria => filter.criteria;

  BrowseQuery copyWith({
    String? q,
    ObjectFilter? filter,
    SortSpec? sort,
    String? savedFilterId,
    String? savedFilterName,
    bool clearSaved = false,
  }) => BrowseQuery(
    kind: kind,
    q: q ?? this.q,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    savedFilterId: clearSaved ? null : (savedFilterId ?? this.savedFilterId),
    savedFilterName: clearSaved
        ? null
        : (savedFilterName ?? this.savedFilterName),
    followsSortMemory: followsSortMemory,
    baseFilter: baseFilter,
  );

  /// This query's text, criteria and sort cleared to [sort], keeping the
  /// fixed [baseFilter] ("Clear all").
  BrowseQuery cleared() =>
      BrowseQuery(kind: kind, sort: sort, baseFilter: baseFilter);

  /// Query loaded from [saved]: its text, criteria and sort. An unknown or
  /// missing sort falls back to this kind's default.
  factory BrowseQuery.fromSaved(
    BrowseKind kind,
    SavedFilter saved, {
    bool asSavedFilter = true,
  }) {
    final SortSpec? s = saved.findFilter.sortSpec();
    return BrowseQuery(
      kind: kind,
      q: saved.findFilter.q ?? '',
      filter: saved.objectFilter ?? ObjectFilter(kind.entity),
      sort: s ?? SortCatalog.defaults[kind.entity],
      savedFilterId: asSavedFilter ? saved.id : null,
      savedFilterName: asSavedFilter ? saved.name : null,
    );
  }

  /// A new saved filter (no id) or an overwrite of [id] holding this query.
  SavedFilter toSavedFilter({required String name, String? id, int? perPage}) =>
      SavedFilter.parse(<String, dynamic>{
        'id': ?id,
        'mode': kind.mode.wire,
        'name': name,
        'find_filter': <String, dynamic>{
          'q': ?trimmedQ,
          'per_page': ?perPage,
          'sort': sort.sortKey,
          'direction': sort.direction.wire,
        },
        'object_filter': filter.toSavedJson(),
      });

  /// Restoration form (light state only; no credentials, no items).
  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.segment,
    'q': q,
    'filter': filter.toSavedJson(),
    'sort': sort.sortKey,
    'dir': sort.direction.wire,
    'sfId': savedFilterId,
    'sfName': savedFilterName,
    if (followsSortMemory) 'sortMem': true,
    if (baseFilter case final ObjectFilter b when !b.isEmpty)
      'base': b.toSavedJson(),
  };

  static BrowseQuery? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final BrowseKind? kind = BrowseKind.fromSegment(raw['kind']?.toString());
    if (kind == null) return null;
    final Object? f = raw['filter'];
    final Object? base = raw['base'];
    final String? sortKey = raw['sort']?.toString();
    return BrowseQuery(
      kind: kind,
      q: raw['q']?.toString() ?? '',
      filter: ObjectFilter.parse(kind.entity, f is Map ? f : null),
      sort: sortKey == null || sortKey.isEmpty
          ? null
          : SortSpec.parse(sortKey, SortDirection.fromWire(raw['dir'])),
      savedFilterId: raw['sfId']?.toString(),
      savedFilterName: raw['sfName']?.toString(),
      followsSortMemory: raw['sortMem'] == true,
      baseFilter: base is Map ? ObjectFilter.parse(kind.entity, base) : null,
    );
  }
}
