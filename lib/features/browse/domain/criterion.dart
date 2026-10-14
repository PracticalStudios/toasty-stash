import 'criterion_modifier.dart';
import 'criterion_registry.dart';
import 'filter_entity.dart';
import 'json_utils.dart';
import 'object_filter.dart';

/// One criterion of an object filter, in both of its wire shapes:
///
/// * the saved-filter shape used by the Stash web UI and stored by
///   `saveFilter` (`{"modifier": ..., "value": ...}`), via [toSavedJson];
/// * the GraphQL `*FilterType` input shape, via [toGraphQL].
///
/// Parsing a saved criterion and writing it back is lossless: keys this model
/// does not understand are carried through unchanged.
sealed class Criterion {
  const Criterion({required this.id, this.extras = const {}});

  /// Field name in the filter.
  final String id;

  /// Top-level keys of the saved criterion that this model does not use.
  final Map<String, dynamic> extras;

  /// False only for [UnsupportedCriterion].
  bool get isSupported => true;

  /// The saved-filter (web UI) JSON for this criterion.
  Object? toSavedJson();

  /// The GraphQL input value, or null when this criterion contributes nothing
  /// to the query (see [GraphQLFilterResult.skipped]).
  Object? toGraphQL();

  /// Parses the saved-filter JSON [raw] for field [id] of [entity].
  ///
  /// Never throws: a field the schema does not have, or a value this model
  /// cannot read, becomes an [UnsupportedCriterion] that keeps [raw] as-is.
  static Criterion parse(FilterEntity entity, String id, Object? raw) {
    if (id == 'AND' || id == 'OR' || id == 'NOT') {
      if (!entity.supportsLogicalOperators) {
        return UnsupportedCriterion(
          id: id,
          raw: raw,
          reason: '${entity.graphqlInputType} has no $id',
        );
      }
      return _guard(id, raw, () {
        return SubFilterCriterion(
          id: id,
          filter: ObjectFilter.parse(entity, _map(raw)),
        );
      });
    }
    final spec = CriterionRegistry.lookup(entity, id);
    if (spec == null) {
      return UnsupportedCriterion(
        id: id,
        raw: raw,
        reason: 'Not a field of ${entity.graphqlInputType} in Stash v0.31.1',
      );
    }
    return _guard(id, raw, () => _parseKnown(spec, raw));
  }

  static Criterion _guard(String id, Object? raw, Criterion Function() body) {
    try {
      return body();
    } on FormatException catch (e) {
      return UnsupportedCriterion(id: id, raw: raw, reason: e.message);
    }
  }

  static Criterion _parseKnown(CriterionSpec spec, Object? raw) {
    final id = spec.id;
    switch (spec.kind) {
      case CriterionKind.customFields:
        return CustomFieldsCriterion.parse(id, raw);
      case CriterionKind.fingerprints:
        if (raw is! List) throw const FormatException('Expected a list');
        return FingerprintsCriterion(id: id, raw: deepCopyJson(raw)! as List);
      case CriterionKind.subFilter:
        return SubFilterCriterion(
          id: id,
          filter: ObjectFilter.parse(spec.nestedEntity!, _map(raw)),
        );
      default:
        break;
    }
    final map = _map(raw);
    final modifier = _modifier(map, required: _needsModifier(spec.kind));
    final extras = extraKeys(map, const {'modifier', 'value'});
    final value = map['value'];
    final hasValue = map.containsKey('value');
    return switch (spec.kind) {
      CriterionKind.string => StringCriterion(
        id: id,
        modifier: modifier!,
        value: value?.toString(),
        extras: extras,
      ),
      CriterionKind.integer || CriterionKind.float => NumberCriterion._parse(
        id,
        spec.kind == CriterionKind.float,
        modifier!,
        value,
        extras,
      ),
      CriterionKind.date || CriterionKind.timestamp => DateCriterion._parse(
        id,
        spec.kind == CriterionKind.timestamp,
        modifier!,
        value,
        extras,
      ),
      CriterionKind.boolean => BooleanCriterion._parse(
        id,
        modifier!,
        value,
        extras,
      ),
      CriterionKind.stringFlag ||
      CriterionKind.isMissing => StringValueCriterion(
        id: id,
        modifier: modifier!,
        value: value?.toString(),
        extras: extras,
      ),
      CriterionKind.multiId || CriterionKind.hierarchicalMultiId =>
        IdsCriterion._parse(spec, modifier!, value, hasValue, extras),
      CriterionKind.resolution => ResolutionCriterion._parse(
        id,
        modifier!,
        value,
        extras,
      ),
      CriterionKind.orientation ||
      CriterionKind.gender ||
      CriterionKind.circumcision => EnumListCriterion._parse(
        id,
        spec.kind,
        modifier,
        value,
        hasValue,
        extras,
      ),
      CriterionKind.duplication ||
      CriterionKind.fileDuplication => DuplicationCriterion._parse(
        id,
        spec.kind == CriterionKind.fileDuplication,
        modifier,
        value,
        hasValue,
        extras,
      ),
      CriterionKind.phashDistance => PhashDistanceCriterion._parse(
        id,
        modifier!,
        value,
        extras,
      ),
      CriterionKind.stashId ||
      CriterionKind.stashIds => StashIdCriterion._parse(
        id,
        spec.kind == CriterionKind.stashIds,
        modifier!,
        value,
        hasValue,
        extras,
      ),
      CriterionKind.customFields ||
      CriterionKind.fingerprints ||
      CriterionKind.subFilter => throw StateError('handled above'),
    };
  }

  static bool _needsModifier(CriterionKind kind) => switch (kind) {
    CriterionKind.orientation ||
    CriterionKind.duplication ||
    CriterionKind.fileDuplication => false,
    _ => true,
  };

  static Map<String, dynamic> _map(Object? raw) {
    if (raw is Map) return raw.cast<String, dynamic>();
    throw const FormatException('Expected an object');
  }

  static CriterionModifier? _modifier(
    Map<String, dynamic> map, {
    required bool required,
  }) {
    final raw = map['modifier'];
    if (raw == null) {
      if (required) throw const FormatException('Missing modifier');
      return null;
    }
    final m = CriterionModifier.fromWire(raw);
    if (m == null) throw FormatException('Unknown modifier $raw');
    return m;
  }
}

Map<String, dynamic> _withModifier(
  CriterionModifier? modifier,
  Map<String, dynamic> extras,
) => <String, dynamic>{
  ...deepCopyMap(extras),
  if (modifier != null) 'modifier': modifier.wire,
};

/// StringCriterionInput. Saved as `{"modifier", "value": "text"}`.
final class StringCriterion extends Criterion {
  const StringCriterion({
    required super.id,
    required this.modifier,
    this.value,
    super.extras,
  });

  final CriterionModifier modifier;
  final String? value;

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    if (value != null) 'value': value,
  };

  @override
  Map<String, dynamic> toGraphQL() => {
    'value': value ?? '',
    'modifier': modifier.wire,
  };
}

/// IntCriterionInput / FloatCriterionInput. Saved as
/// `{"modifier", "value": {"value": n, "value2": n}}`.
final class NumberCriterion extends Criterion {
  const NumberCriterion({
    required super.id,
    required this.isFloat,
    required this.modifier,
    this.value,
    this.value2,
    this.valueExtras = const {},
    this.hasValueObject = true,
    super.extras,
  });

  factory NumberCriterion._parse(
    String id,
    bool isFloat,
    CriterionModifier modifier,
    Object? value,
    Map<String, dynamic> extras,
  ) {
    if (value == null) {
      return NumberCriterion(
        id: id,
        isFloat: isFloat,
        modifier: modifier,
        hasValueObject: false,
        extras: extras,
      );
    }
    if (value is! Map) throw const FormatException('Expected a number range');
    final v = value.cast<String, dynamic>();
    final n1 = jsonNum(v['value']);
    final n2 = jsonNum(v['value2']);
    if (v['value'] != null && n1 == null) {
      throw FormatException('Not a number: ${v['value']}');
    }
    return NumberCriterion(
      id: id,
      isFloat: isFloat,
      modifier: modifier,
      value: n1,
      value2: n2,
      valueExtras: extraKeys(v, const {'value', 'value2'}),
      extras: extras,
    );
  }

  final bool isFloat;
  final CriterionModifier modifier;
  final num? value;
  final num? value2;
  final Map<String, dynamic> valueExtras;

  /// False when the saved criterion had no `value` object at all.
  final bool hasValueObject;

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    if (hasValueObject)
      'value': {
        ...deepCopyMap(valueExtras),
        if (value != null) 'value': value,
        if (value2 != null) 'value2': value2,
      },
  };

  @override
  Map<String, dynamic> toGraphQL() {
    num conv(num n) => isFloat ? n.toDouble() : n.toInt();
    return {
      'value': conv(value ?? 0),
      if (value2 != null) 'value2': conv(value2!),
      'modifier': modifier.wire,
    };
  }
}

/// DateCriterionInput / TimestampCriterionInput. Saved as
/// `{"modifier", "value": {"value": "2024-01-05", "value2": ...}}`.
final class DateCriterion extends Criterion {
  const DateCriterion({
    required super.id,
    required this.isTimestamp,
    required this.modifier,
    this.value,
    this.value2,
    this.valueExtras = const {},
    this.hasValueObject = true,
    super.extras,
  });

  factory DateCriterion._parse(
    String id,
    bool isTimestamp,
    CriterionModifier modifier,
    Object? value,
    Map<String, dynamic> extras,
  ) {
    if (value == null) {
      return DateCriterion(
        id: id,
        isTimestamp: isTimestamp,
        modifier: modifier,
        hasValueObject: false,
        extras: extras,
      );
    }
    if (value is! Map) throw const FormatException('Expected a date range');
    final v = value.cast<String, dynamic>();
    return DateCriterion(
      id: id,
      isTimestamp: isTimestamp,
      modifier: modifier,
      value: v['value']?.toString(),
      value2: v['value2']?.toString(),
      valueExtras: extraKeys(v, const {'value', 'value2'}),
      extras: extras,
    );
  }

  final bool isTimestamp;
  final CriterionModifier modifier;
  final String? value;
  final String? value2;
  final Map<String, dynamic> valueExtras;
  final bool hasValueObject;

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    if (hasValueObject)
      'value': {
        ...deepCopyMap(valueExtras),
        if (value != null) 'value': value,
        if (value2 != null) 'value2': value2,
      },
  };

  @override
  Map<String, dynamic> toGraphQL() => {
    'value': value ?? '',
    if (value2 != null) 'value2': value2,
    'modifier': modifier.wire,
  };
}

/// A plain `Boolean` field. Saved as `{"modifier": "EQUALS", "value": "true"}`.
final class BooleanCriterion extends Criterion {
  const BooleanCriterion({
    required super.id,
    required this.value,
    this.modifier = CriterionModifier.equals,
    this.savedAsString = true,
    super.extras,
  });

  factory BooleanCriterion._parse(
    String id,
    CriterionModifier modifier,
    Object? value,
    Map<String, dynamic> extras,
  ) {
    final bool b;
    if (value is bool) {
      b = value;
    } else {
      // Same as Kotlin String?.toBoolean(): only "true" (any case) is true.
      b = value?.toString().toLowerCase() == 'true';
    }
    return BooleanCriterion(
      id: id,
      value: b,
      modifier: modifier,
      savedAsString: value is! bool,
      extras: extras,
    );
  }

  final bool value;
  final CriterionModifier modifier;

  /// The web UI stores `"true"`/`"false"` strings; keep a real bool if the
  /// saved filter had one.
  final bool savedAsString;

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    'value': savedAsString ? value.toString() : value,
  };

  /// EQUALS gives the value, NOT_EQUALS its opposite; any other modifier
  /// contributes nothing (Kotlin FilterParser.convertBoolean).
  @override
  bool? toGraphQL() => switch (modifier) {
    CriterionModifier.equals => value,
    CriterionModifier.notEquals => !value,
    _ => null,
  };
}

/// A plain `String` field: `is_missing`, `has_markers`, `has_chapters`.
final class StringValueCriterion extends Criterion {
  const StringValueCriterion({
    required super.id,
    required this.value,
    this.modifier = CriterionModifier.equals,
    super.extras,
  });

  final CriterionModifier modifier;
  final String? value;

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    if (value != null) 'value': value,
  };

  @override
  String? toGraphQL() => value;
}

/// An id plus the display label the web UI stores next to it.
class IdLabel {
  const IdLabel(this.id, [this.label, this.extras = const {}]);

  final String id;
  final String? label;
  final Map<String, dynamic> extras;

  static IdLabel parse(Object? raw) {
    if (raw is Map) {
      final id = raw['id'];
      if (id == null) throw const FormatException('Item without id');
      return IdLabel(
        id.toString(),
        raw['label']?.toString(),
        extraKeys(raw, const {'id', 'label'}),
      );
    }
    if (raw is String || raw is num) return IdLabel(raw.toString());
    throw const FormatException('Bad id item');
  }

  Map<String, dynamic> toJson() => {
    ...deepCopyMap(extras),
    'id': id,
    'label': label ?? id,
  };

  @override
  bool operator ==(Object other) =>
      other is IdLabel && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}

/// MultiCriterionInput / HierarchicalMultiCriterionInput.
///
/// Saved as `{"modifier", "value": {"items": [{id,label}], "excluded": [...],
/// "depth": 0}}`. The web UI saves `galleries` in an older list form,
/// `{"modifier", "value": [{id,label}]}`, which is kept as-is.
final class IdsCriterion extends Criterion {
  const IdsCriterion({
    required super.id,
    required this.hierarchical,
    required this.modifier,
    this.items,
    this.excluded,
    this.depth,
    this.listForm = false,
    this.targetEntity,
    this.valueExtras = const {},
    this.hasValue = true,
    super.extras,
  });

  factory IdsCriterion._parse(
    CriterionSpec spec,
    CriterionModifier modifier,
    Object? value,
    bool hasValue,
    Map<String, dynamic> extras,
  ) {
    final hierarchical = spec.kind == CriterionKind.hierarchicalMultiId;
    List<IdLabel>? list(Object? v) {
      if (v == null) return null;
      if (v is! List) throw const FormatException('Expected an id list');
      return [for (final i in v) IdLabel.parse(i)];
    }

    if (value is List) {
      return IdsCriterion(
        id: spec.id,
        hierarchical: hierarchical,
        modifier: modifier,
        items: list(value),
        listForm: true,
        targetEntity: spec.targetEntity,
        extras: extras,
      );
    }
    if (value == null) {
      return IdsCriterion(
        id: spec.id,
        hierarchical: hierarchical,
        modifier: modifier,
        targetEntity: spec.targetEntity,
        hasValue: hasValue,
        extras: extras,
      );
    }
    if (value is! Map) throw const FormatException('Expected an id object');
    final v = value.cast<String, dynamic>();
    final depthRaw = v['depth'];
    final depth = jsonInt(depthRaw);
    return IdsCriterion(
      id: spec.id,
      hierarchical: hierarchical,
      modifier: modifier,
      items: list(v['items']),
      excluded: list(v['excluded']),
      depth: depth,
      targetEntity: spec.targetEntity,
      valueExtras: extraKeys(v, const {'items', 'excluded', 'depth'}),
      extras: extras,
    );
  }

  final bool hierarchical;
  final CriterionModifier modifier;
  final List<IdLabel>? items;
  final List<IdLabel>? excluded;

  /// Hierarchy depth: 0 = only these, -1 = all descendants.
  final int? depth;
  final bool listForm;
  final FilterEntity? targetEntity;
  final Map<String, dynamic> valueExtras;
  final bool hasValue;

  List<String>? get ids => items?.map((e) => e.id).toList();
  List<String>? get excludedIds => excluded?.map((e) => e.id).toList();

  @override
  Map<String, dynamic> toSavedJson() {
    final base = _withModifier(modifier, extras);
    if (listForm) {
      return {
        ...base,
        'value': [for (final i in items ?? const []) i.toJson()],
      };
    }
    if (items == null && excluded == null && depth == null) {
      return {...base, if (hasValue) 'value': deepCopyMap(valueExtras)};
    }
    return {
      ...base,
      'value': {
        ...deepCopyMap(valueExtras),
        if (items != null) 'items': [for (final i in items!) i.toJson()],
        if (excluded != null)
          'excluded': [for (final i in excluded!) i.toJson()],
        if (depth != null) 'depth': depth,
      },
    };
  }

  @override
  Map<String, dynamic> toGraphQL() => {
    if (items != null) 'value': ids,
    'modifier': modifier.wire,
    if (hierarchical && depth != null) 'depth': depth,
    if (excluded != null) 'excludes': excludedIds,
  };
}

/// ResolutionCriterionInput. Saved with the web UI label (`"1080p"`).
final class ResolutionCriterion extends Criterion {
  const ResolutionCriterion({
    required super.id,
    required this.modifier,
    required this.label,
    required this.value,
    super.extras,
  });

  factory ResolutionCriterion._parse(
    String id,
    CriterionModifier modifier,
    Object? value,
    Map<String, dynamic> extras,
  ) {
    final label = value?.toString() ?? '';
    final wire = resolutionEnumFor(label);
    if (wire == null) throw FormatException('Unknown resolution "$label"');
    return ResolutionCriterion(
      id: id,
      modifier: modifier,
      label: label,
      value: wire,
      extras: extras,
    );
  }

  final CriterionModifier modifier;

  /// Label exactly as saved.
  final String label;

  /// `ResolutionEnum` value, e.g. `FULL_HD`.
  final String value;

  /// Web UI label → `ResolutionEnum`. Accepts the enum names too, and the
  /// Kotlin client's "114p" typo for 144p.
  static String? resolutionEnumFor(String label) {
    final key = label.trim().toLowerCase();
    const map = {
      '144p': 'VERY_LOW',
      '114p': 'VERY_LOW',
      '240p': 'LOW',
      '360p': 'R360P',
      '480p': 'STANDARD',
      '540p': 'WEB_HD',
      '720p': 'STANDARD_HD',
      '1080p': 'FULL_HD',
      '1440p': 'QUAD_HD',
      '1920p': 'VR_HD',
      '4k': 'FOUR_K',
      '5k': 'FIVE_K',
      '6k': 'SIX_K',
      '7k': 'SEVEN_K',
      '8k': 'EIGHT_K',
      '8k+': 'HUGE',
      'huge': 'HUGE',
    };
    final hit = map[key];
    if (hit != null) return hit;
    final upper = label.trim().toUpperCase();
    return map.values.contains(upper) ? upper : null;
  }

  /// `ResolutionEnum` → the label the web UI writes.
  static const labels = {
    'VERY_LOW': '144p',
    'LOW': '240p',
    'R360P': '360p',
    'STANDARD': '480p',
    'WEB_HD': '540p',
    'STANDARD_HD': '720p',
    'FULL_HD': '1080p',
    'QUAD_HD': '1440p',
    'VR_HD': '1920p',
    'FOUR_K': '4k',
    'FIVE_K': '5k',
    'SIX_K': '6k',
    'SEVEN_K': '7k',
    'EIGHT_K': '8k',
    'HUGE': 'Huge',
  };

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    'value': label,
  };

  @override
  Map<String, dynamic> toGraphQL() => {
    'value': value,
    'modifier': modifier.wire,
  };
}

/// Orientation, gender and circumcision: a list of enum labels.
///
/// Saved as `{"modifier", "value": ["Male", "Non-Binary"]}` (a single string
/// is also accepted and written back as a single string).
final class EnumListCriterion extends Criterion {
  const EnumListCriterion({
    required super.id,
    required this.kind,
    required this.labels,
    this.modifier,
    this.singleValue = false,
    this.hasValue = true,
    super.extras,
  });

  factory EnumListCriterion._parse(
    String id,
    CriterionKind kind,
    CriterionModifier? modifier,
    Object? value,
    bool hasValue,
    Map<String, dynamic> extras,
  ) {
    final List<String> labels;
    var single = false;
    if (value is List) {
      labels = [
        for (final v in value)
          if (v != null) v.toString(),
      ];
    } else if (value != null) {
      labels = [value.toString()];
      single = true;
    } else {
      labels = const [];
    }
    for (final l in labels) {
      if (enumFor(kind, l) == null) {
        throw FormatException('Unknown ${kind.name} value "$l"');
      }
    }
    return EnumListCriterion(
      id: id,
      kind: kind,
      labels: labels,
      modifier: modifier,
      singleValue: single,
      hasValue: hasValue,
      extras: extras,
    );
  }

  final CriterionKind kind;
  final CriterionModifier? modifier;

  /// Labels exactly as saved.
  final List<String> labels;
  final bool singleValue;
  final bool hasValue;

  static const _allowed = {
    CriterionKind.orientation: {'LANDSCAPE', 'PORTRAIT', 'SQUARE'},
    CriterionKind.gender: {
      'MALE',
      'FEMALE',
      'TRANSGENDER_MALE',
      'TRANSGENDER_FEMALE',
      'INTERSEX',
      'NON_BINARY',
    },
    CriterionKind.circumcision: {'CUT', 'UNCUT'},
  };

  /// Label → enum value ("Non-Binary" → `NON_BINARY`), or null if unknown.
  static String? enumFor(CriterionKind kind, String label) {
    final wire = label
        .trim()
        .toUpperCase()
        .replaceAll(' ', '_')
        .replaceAll('-', '_');
    return _allowed[kind]!.contains(wire) ? wire : null;
  }

  List<String> get values => [for (final l in labels) enumFor(kind, l)!];

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    if (hasValue) 'value': singleValue ? labels.first : [...labels],
  };

  @override
  Map<String, dynamic> toGraphQL() => switch (kind) {
    CriterionKind.orientation => {'value': values},
    CriterionKind.gender => {
      'value_list': values,
      'modifier': (modifier ?? CriterionModifier.includes).wire,
    },
    _ => {
      'value': values,
      'modifier': (modifier ?? CriterionModifier.includes).wire,
    },
  };
}

/// DuplicationCriterionInput / FileDuplicationCriterionInput.
///
/// The web UI saves `{"modifier": "EQUALS", "value": "true"}` meaning
/// "duplicated by phash". An object value (`{"phash": true, "url": false}`)
/// is also accepted and kept.
final class DuplicationCriterion extends Criterion {
  const DuplicationCriterion({
    required super.id,
    required this.isFile,
    required this.value,
    this.modifier,
    this.hasValue = true,
    super.extras,
  });

  factory DuplicationCriterion._parse(
    String id,
    bool isFile,
    CriterionModifier? modifier,
    Object? value,
    bool hasValue,
    Map<String, dynamic> extras,
  ) {
    if (value != null && value is! Map && value is! String && value is! bool) {
      throw const FormatException('Bad duplication value');
    }
    return DuplicationCriterion(
      id: id,
      isFile: isFile,
      modifier: modifier,
      value: deepCopyJson(value),
      hasValue: hasValue,
      extras: extras,
    );
  }

  final bool isFile;
  final CriterionModifier? modifier;

  /// A "true"/"false" string, a bool, or an object of flags.
  final Object? value;
  final bool hasValue;

  static const _sceneKeys = [
    'duplicated',
    'distance',
    'phash',
    'url',
    'stash_id',
    'title',
  ];
  static const _fileKeys = ['duplicated', 'distance', 'phash'];

  @override
  Map<String, dynamic> toSavedJson() => {
    ..._withModifier(modifier, extras),
    if (hasValue) 'value': deepCopyJson(value),
  };

  @override
  Map<String, dynamic> toGraphQL() {
    final v = value;
    if (v is Map) {
      final out = <String, dynamic>{};
      for (final key in isFile ? _fileKeys : _sceneKeys) {
        if (!v.containsKey(key) || v[key] == null) continue;
        out[key] = key == 'distance'
            ? jsonInt(v[key])
            : v[key].toString().toLowerCase() == 'true';
      }
      return out;
    }
    // `duplicated` is deprecated in v0.31.1 in favor of `phash`.
    return {'phash': v.toString().toLowerCase() == 'true'};
  }
}

/// PhashDistanceCriterionInput. Saved as
/// `{"modifier", "value": {"value": "hash", "distance": 0}}`.
final class PhashDistanceCriterion extends Criterion {
  const PhashDistanceCriterion({
    required super.id,
    required this.modifier,
    this.value,
    this.distance,
    this.hasValueObject = true,
    this.plainString = false,
    this.valueExtras = const {},
    super.extras,
  });

  factory PhashDistanceCriterion._parse(
    String id,
    CriterionModifier modifier,
    Object? value,
    Map<String, dynamic> extras,
  ) {
    if (value == null) {
      return PhashDistanceCriterion(
        id: id,
        modifier: modifier,
        hasValueObject: false,
        extras: extras,
      );
    }
    if (value is String) {
      return PhashDistanceCriterion(
        id: id,
        modifier: modifier,
        value: value,
        hasValueObject: false,
        plainString: true,
        extras: extras,
      );
    }
    if (value is! Map) throw const FormatException('Bad phash value');
    final v = value.cast<String, dynamic>();
    return PhashDistanceCriterion(
      id: id,
      modifier: modifier,
      value: v['value']?.toString(),
      distance: jsonInt(v['distance']),
      valueExtras: extraKeys(v, const {'value', 'distance'}),
      extras: extras,
    );
  }

  final CriterionModifier modifier;
  final String? value;
  final int? distance;
  final bool hasValueObject;

  /// The value was saved as a bare hash string.
  final bool plainString;
  final Map<String, dynamic> valueExtras;

  @override
  Map<String, dynamic> toSavedJson() {
    return {
      ..._withModifier(modifier, extras),
      if (plainString) 'value': value,
      if (hasValueObject)
        'value': {
          ...deepCopyMap(valueExtras),
          if (value != null) 'value': value,
          if (distance != null) 'distance': distance,
        },
    };
  }

  @override
  Map<String, dynamic> toGraphQL() => {
    'value': value ?? '',
    'modifier': modifier.wire,
    if (distance != null) 'distance': distance,
  };
}

/// StashIDCriterionInput (deprecated) and StashIDsCriterionInput.
///
/// Saved as `{"modifier", "value": {"endpoint": "...", "stashID": "..."}}`;
/// a list under `stashIDs` / `stash_ids` is accepted for the plural input,
/// and a bare string is read as the stash id (web UI backwards
/// compatibility).
final class StashIdCriterion extends Criterion {
  const StashIdCriterion({
    required super.id,
    required this.plural,
    required this.modifier,
    this.endpoint,
    this.stashIds,
    this.listKey,
    this.plainString = false,
    this.hasValue = true,
    this.valueExtras = const {},
    super.extras,
  });

  factory StashIdCriterion._parse(
    String id,
    bool plural,
    CriterionModifier modifier,
    Object? value,
    bool hasValue,
    Map<String, dynamic> extras,
  ) {
    if (value == null) {
      return StashIdCriterion(
        id: id,
        plural: plural,
        modifier: modifier,
        hasValue: hasValue,
        extras: extras,
      );
    }
    if (value is String) {
      return StashIdCriterion(
        id: id,
        plural: plural,
        modifier: modifier,
        stashIds: [value],
        plainString: true,
        extras: extras,
      );
    }
    if (value is! Map) throw const FormatException('Bad stash id value');
    final v = value.cast<String, dynamic>();
    String? listKey;
    List<String>? ids;
    for (final key in const ['stashIDs', 'stash_ids', 'stashID', 'stash_id']) {
      if (!v.containsKey(key)) continue;
      listKey = key;
      final raw = v[key];
      if (raw is List) {
        ids = [
          for (final i in raw)
            if (i != null) i.toString(),
        ];
      } else if (raw != null) {
        ids = [raw.toString()];
      }
      break;
    }
    return StashIdCriterion(
      id: id,
      plural: plural,
      modifier: modifier,
      endpoint: v['endpoint']?.toString(),
      stashIds: ids,
      listKey: listKey,
      valueExtras: extraKeys(v, {'endpoint', ?listKey}),
      extras: extras,
    );
  }

  final bool plural;
  final CriterionModifier modifier;
  final String? endpoint;
  final List<String>? stashIds;

  /// Which key held the id(s) in the saved value.
  final String? listKey;
  final bool plainString;
  final bool hasValue;
  final Map<String, dynamic> valueExtras;

  @override
  Map<String, dynamic> toSavedJson() {
    final base = _withModifier(modifier, extras);
    if (plainString) return {...base, 'value': stashIds!.first};
    if (!hasValue) return base;
    final key =
        listKey ??
        (stashIds == null ? null : (plural ? 'stashIDs' : 'stashID'));
    final singular = key == 'stashID' || key == 'stash_id';
    return {
      ...base,
      'value': {
        ...deepCopyMap(valueExtras),
        if (endpoint != null) 'endpoint': endpoint,
        ?key: stashIds == null
            ? null
            : singular
            ? (stashIds!.isEmpty ? '' : stashIds!.first)
            : [...stashIds!],
      },
    };
  }

  @override
  Map<String, dynamic> toGraphQL() => {
    if (endpoint != null) 'endpoint': endpoint,
    if (stashIds != null)
      if (plural)
        'stash_ids': [...stashIds!]
      else
        'stash_id': stashIds!.isEmpty ? '' : stashIds!.first,
    'modifier': modifier.wire,
  };
}

/// One entry of `custom_fields`.
class CustomFieldValue {
  const CustomFieldValue({
    required this.field,
    required this.modifier,
    this.value,
    this.extras = const {},
  });

  factory CustomFieldValue.parse(Object? raw) {
    if (raw is! Map) throw const FormatException('Bad custom field');
    final field = raw['field'];
    final modifier = CriterionModifier.fromWire(raw['modifier']);
    if (field == null || modifier == null) {
      throw const FormatException('Custom field needs field and modifier');
    }
    final value = raw['value'];
    if (value != null && value is! List) {
      throw const FormatException('Custom field value must be a list');
    }
    return CustomFieldValue(
      field: field.toString(),
      modifier: modifier,
      value: value == null ? null : deepCopyJson(value)! as List,
      extras: extraKeys(raw, const {'field', 'modifier', 'value'}),
    );
  }

  final String field;
  final CriterionModifier modifier;
  final List<dynamic>? value;
  final Map<String, dynamic> extras;

  Map<String, dynamic> toSavedJson() => {
    ...deepCopyMap(extras),
    'field': field,
    'modifier': modifier.wire,
    if (value != null) 'value': deepCopyJson(value),
  };

  Map<String, dynamic> toGraphQL() => {
    'field': field,
    if (value != null) 'value': deepCopyJson(value),
    'modifier': modifier.wire,
  };
}

/// `custom_fields`: a list saved exactly like the GraphQL input.
final class CustomFieldsCriterion extends Criterion {
  const CustomFieldsCriterion({required super.id, required this.fields});

  factory CustomFieldsCriterion.parse(String id, Object? raw) {
    if (raw is! List) throw const FormatException('Expected a list');
    return CustomFieldsCriterion(
      id: id,
      fields: [for (final r in raw) CustomFieldValue.parse(r)],
    );
  }

  final List<CustomFieldValue> fields;

  @override
  List<Map<String, dynamic>> toSavedJson() => [
    for (final f in fields) f.toSavedJson(),
  ];

  @override
  List<Map<String, dynamic>> toGraphQL() => [
    for (final f in fields) f.toGraphQL(),
  ];
}

/// `hashes` on FileFilterType: passed through unchanged.
final class FingerprintsCriterion extends Criterion {
  const FingerprintsCriterion({required super.id, required this.raw});

  final List<dynamic> raw;

  @override
  List<dynamic> toSavedJson() => deepCopyJson(raw)! as List;

  @override
  List<dynamic> toGraphQL() => [
    for (final r in raw)
      if (r is Map)
        {
          'type': r['type'],
          'value': r['value'],
          if (r['distance'] != null) 'distance': jsonInt(r['distance']),
        },
  ];
}

/// A nested filter: AND / OR / NOT, or a related-entity `*_filter`.
final class SubFilterCriterion extends Criterion {
  const SubFilterCriterion({required super.id, required this.filter});

  final ObjectFilter filter;

  bool get isLogical => id == 'AND' || id == 'OR' || id == 'NOT';

  @override
  Map<String, dynamic> toSavedJson() => filter.toSavedJson();

  @override
  Map<String, dynamic> toGraphQL() => filter.toGraphQL().input;
}

/// A saved criterion this model cannot represent: a field the pinned schema
/// does not have, or a value it cannot read. It is kept verbatim so saving
/// the filter again does not lose it, shown to the user as unsupported, and
/// left out of the GraphQL query.
final class UnsupportedCriterion extends Criterion {
  const UnsupportedCriterion({
    required super.id,
    required this.raw,
    required this.reason,
  });

  final Object? raw;
  final String reason;

  @override
  bool get isSupported => false;

  @override
  Object? toSavedJson() => deepCopyJson(raw);

  @override
  Object? toGraphQL() => null;
}
