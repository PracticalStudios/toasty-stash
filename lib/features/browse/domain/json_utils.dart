/// Small pure helpers for working with decoded JSON (`Map<String, dynamic>` /
/// `List<dynamic>` trees) without any I/O.
library;

/// Deep-copies a decoded JSON value so callers can never mutate shared state.
Object? deepCopyJson(Object? value) {
  if (value is Map) {
    return <String, dynamic>{
      for (final e in value.entries) e.key.toString(): deepCopyJson(e.value),
    };
  }
  if (value is List) {
    return <dynamic>[for (final v in value) deepCopyJson(v)];
  }
  return value;
}

/// Deep-copies a JSON object.
Map<String, dynamic> deepCopyMap(Map<dynamic, dynamic> value) =>
    deepCopyJson(value)! as Map<String, dynamic>;

/// Structural equality for decoded JSON trees. Numbers compare by value, so
/// `1` and `1.0` are equal.
bool jsonEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key)) return false;
      if (!jsonEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!jsonEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is num && b is num) return a == b;
  return a == b;
}

/// Looks up [key] in [map] ignoring case, the same way the Kotlin client's
/// `getCaseInsensitive` does. An exact match wins over a case-folded one.
Object? getCaseInsensitive(Map<dynamic, dynamic>? map, String key) {
  if (map == null) return null;
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final e in map.entries) {
    if (e.key.toString().toLowerCase() == lower) return e.value;
  }
  return null;
}

/// Returns the entries of [map] whose keys are not in [known], deep-copied.
/// Used to carry unrecognized keys through a parse/write round trip.
Map<String, dynamic> extraKeys(Map<dynamic, dynamic> map, Set<String> known) =>
    <String, dynamic>{
      for (final e in map.entries)
        if (!known.contains(e.key.toString()))
          e.key.toString(): deepCopyJson(e.value),
    };

/// Parses an int from a JSON scalar (`5`, `5.0`, `"5"`). Returns null when the
/// value is missing or not numeric.
int? jsonInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  final s = value.toString().trim();
  return int.tryParse(s) ?? double.tryParse(s)?.toInt();
}

/// Parses a number from a JSON scalar, keeping ints as ints.
num? jsonNum(Object? value) {
  if (value == null) return null;
  if (value is num) return value;
  final s = value.toString().trim();
  return int.tryParse(s) ?? double.tryParse(s);
}
