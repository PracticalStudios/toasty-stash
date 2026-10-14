/// The `CriterionModifier` enum from the pinned Stash v0.31.1 schema
/// (graphql/schema/types/filters.graphql).
enum CriterionModifier {
  equals('EQUALS'),
  notEquals('NOT_EQUALS'),
  greaterThan('GREATER_THAN'),
  lessThan('LESS_THAN'),
  isNull('IS_NULL'),
  notNull('NOT_NULL'),
  includesAll('INCLUDES_ALL'),
  includes('INCLUDES'),
  excludes('EXCLUDES'),
  matchesRegex('MATCHES_REGEX'),
  notMatchesRegex('NOT_MATCHES_REGEX'),
  between('BETWEEN'),
  notBetween('NOT_BETWEEN');

  const CriterionModifier(this.wire);

  /// The exact string used in GraphQL and in saved-filter JSON.
  final String wire;

  static CriterionModifier? fromWire(Object? value) {
    if (value == null) return null;
    final s = value.toString();
    for (final m in values) {
      if (m.wire == s) return m;
    }
    return null;
  }

  /// Modifiers that take no value (the value is ignored by the server).
  bool get isNullCheck => this == isNull || this == notNull;

  /// Modifiers that use the second value of a range.
  bool get usesSecondValue => this == between || this == notBetween;
}

/// Allowed modifier lists per criterion input type. Derived from the Stash
/// web UI criterion options (ui/v2.5/src/models/list-filter/criteria) and the
/// Kotlin client's FilterOption.kt.
abstract final class ModifierSets {
  static const string = [
    CriterionModifier.equals,
    CriterionModifier.notEquals,
    CriterionModifier.includes,
    CriterionModifier.excludes,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
    CriterionModifier.matchesRegex,
    CriterionModifier.notMatchesRegex,
  ];

  /// Int, float, date and timestamp ranges.
  static const range = [
    CriterionModifier.equals,
    CriterionModifier.notEquals,
    CriterionModifier.greaterThan,
    CriterionModifier.lessThan,
    CriterionModifier.between,
    CriterionModifier.notBetween,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
  ];

  /// Plain booleans are written as EQUALS "true"/"false".
  static const boolean = [CriterionModifier.equals];

  static const isMissing = [CriterionModifier.equals];

  /// Multi-id relationships (tags, performers, groups, galleries, scenes).
  static const multi = [
    CriterionModifier.includesAll,
    CriterionModifier.includes,
    CriterionModifier.excludes,
    CriterionModifier.equals,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
  ];

  /// Single-valued relationships such as studios and parent studios, where
  /// "includes all" is meaningless.
  static const singleRelation = [
    CriterionModifier.includes,
    CriterionModifier.excludes,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
  ];

  static const resolution = [
    CriterionModifier.equals,
    CriterionModifier.notEquals,
    CriterionModifier.greaterThan,
    CriterionModifier.lessThan,
  ];

  static const enumList = [
    CriterionModifier.includes,
    CriterionModifier.excludes,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
  ];

  static const stashId = [
    CriterionModifier.equals,
    CriterionModifier.notEquals,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
  ];

  static const phashDistance = [
    CriterionModifier.equals,
    CriterionModifier.notEquals,
    CriterionModifier.isNull,
    CriterionModifier.notNull,
  ];

  /// Custom field criteria accept every modifier; the value list length
  /// depends on the modifier.
  static const customField = CriterionModifier.values;

  /// Kinds without a modifier in GraphQL (orientation, duplication, nested
  /// sub-filters).
  static const none = <CriterionModifier>[];
}
