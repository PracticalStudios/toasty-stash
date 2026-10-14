import 'criterion.dart';
import 'filter_entity.dart';

/// The result of turning an [ObjectFilter] into a GraphQL filter input.
class GraphQLFilterResult {
  const GraphQLFilterResult(this.input, this.skipped);

  /// Plain map in the shape of the schema's `*FilterType` input.
  final Map<String, dynamic> input;

  /// Paths (e.g. `performers_filter.foo`) of criteria left out of [input]:
  /// unsupported criteria, and booleans whose modifier has no meaning.
  final List<String> skipped;
}

/// An object filter (`object_filter`) for one [FilterEntity].
///
/// Holds criteria in their saved order. AND / OR / NOT and related-entity
/// `*_filter` fields are [SubFilterCriterion]s holding nested filters.
class ObjectFilter {
  ObjectFilter(this.entity, [List<Criterion> criteria = const []])
    : criteria = List.unmodifiable(criteria);

  /// Parses the saved-filter `object_filter` JSON. A null map gives an empty
  /// filter. Never throws; see [Criterion.parse].
  factory ObjectFilter.parse(FilterEntity entity, Map<dynamic, dynamic>? json) {
    if (json == null) return ObjectFilter(entity);
    return ObjectFilter(entity, [
      for (final e in json.entries)
        Criterion.parse(entity, e.key.toString(), e.value),
    ]);
  }

  final FilterEntity entity;
  final List<Criterion> criteria;

  bool get isEmpty => criteria.isEmpty;

  Criterion? operator [](String id) {
    for (final c in criteria) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Criteria at this level that could not be read.
  List<UnsupportedCriterion> get unsupported =>
      criteria.whereType<UnsupportedCriterion>().toList();

  /// Unsupported criteria anywhere in the tree, as dotted paths.
  List<String> get unsupportedPaths => [
    for (final c in criteria)
      if (c is UnsupportedCriterion)
        c.id
      else if (c is SubFilterCriterion)
        for (final p in c.filter.unsupportedPaths) '${c.id}.$p',
  ];

  bool get hasUnsupported => unsupportedPaths.isNotEmpty;

  /// Returns a copy with [criterion] added, replacing any criterion with the
  /// same id in place.
  ObjectFilter withCriterion(Criterion criterion) {
    final list = [...criteria];
    final i = list.indexWhere((c) => c.id == criterion.id);
    if (i >= 0) {
      list[i] = criterion;
    } else {
      list.add(criterion);
    }
    return ObjectFilter(entity, list);
  }

  /// Returns a copy without the criterion [id].
  ObjectFilter without(String id) =>
      ObjectFilter(entity, criteria.where((c) => c.id != id).toList());

  /// The saved-filter `object_filter` JSON.
  Map<String, dynamic> toSavedJson() => {
    for (final c in criteria) c.id: c.toSavedJson(),
  };

  /// The GraphQL `*FilterType` input.
  GraphQLFilterResult toGraphQL() {
    final input = <String, dynamic>{};
    final skipped = <String>[];
    for (final c in criteria) {
      if (c is SubFilterCriterion) {
        final nested = c.filter.toGraphQL();
        input[c.id] = nested.input;
        skipped.addAll(nested.skipped.map((p) => '${c.id}.$p'));
        continue;
      }
      final value = c.toGraphQL();
      if (value == null) {
        skipped.add(c.id);
      } else {
        input[c.id] = value;
      }
    }
    return GraphQLFilterResult(input, skipped);
  }
}
