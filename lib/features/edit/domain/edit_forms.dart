/// Moving field values between the three forms an editor uses:
///
/// * **stored form** — what the server holds, as in `EditSnapshot.values`
///   (numbers as numbers, linked items as `{id, name}` maps, custom fields
///   as a map);
/// * **draft form** — what the editor's controls hold, all plain JSON so a
///   draft can be saved as text: numbers, dates and times as the text the
///   user typed, custom fields as `{key, value, type}` rows;
/// * **input form** — what a write sends (linked items as ids, custom
///   field changes as `{partial, remove}`).
///
/// A save compares the draft (turned back into stored form) with the
/// stored values field by field and sends only the fields that differ.
/// Undo is the same comparison the other way round: from what the server
/// stored after the save back to what it held before, limited to the
/// fields the save changed. Every function here is pure; one draft of F
/// fields with at most R rows per list costs O(F·R) time and memory.
library;

import 'dart:convert';

import 'edit_fields.dart';

// ------------------------------------------------------------ JSON

/// Deep equality of JSON-style values (maps compared by key, lists in
/// order, `1` equal to `1.0`).
bool editValuesEqual(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is num && b is num) return a == b;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final Object? k in a.keys) {
      if (!b.containsKey(k)) return false;
      if (!editValuesEqual(a[k], b[k])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!editValuesEqual(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

/// Plain copy of a JSON-style value (maps and lists copied at every
/// level), so drafts never share rows with the snapshot they came from.
Object? editCopy(Object? v) {
  if (v is Map) {
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> e in v.entries)
        '${e.key}': editCopy(e.value),
    };
  }
  if (v is List) return <Object?>[for (final Object? x in v) editCopy(x)];
  return v;
}

// ------------------------------------------------------------ text

/// `h:mm:ss`, `m:ss` or plain seconds (whole numbers) → seconds; null
/// when unreadable.
int? parseEditDuration(String raw) {
  final String s = raw.trim();
  if (s.isEmpty) return null;
  final List<String> parts = s.split(':');
  if (parts.length > 3) return null;
  int total = 0;
  for (int i = 0; i < parts.length; i++) {
    final int? n = int.tryParse(parts[i].trim());
    if (n == null || n < 0) return null;
    if (i > 0 && n > 59) return null;
    total = total * 60 + n;
  }
  return total;
}

/// Seconds → `h:mm:ss` (with hours) or `m:ss`.
String formatEditDuration(int seconds) {
  final int h = seconds ~/ 3600;
  final int m = (seconds % 3600) ~/ 60;
  final int s = seconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// `h:mm:ss.fff`, `m:ss.f` or seconds with decimals → seconds; null when
/// unreadable. Only the last part may have decimals.
double? parseEditTime(String raw) {
  final String s = raw.trim();
  if (s.isEmpty) return null;
  final List<String> parts = s.split(':');
  if (parts.length > 3) return null;
  double total = 0;
  for (int i = 0; i < parts.length; i++) {
    final String p = parts[i].trim();
    final bool last = i == parts.length - 1;
    if (p.isEmpty) return null;
    if (!RegExp(last ? r'^\d+(\.\d+)?$' : r'^\d+$').hasMatch(p)) return null;
    final double n = double.parse(p);
    if (i > 0 && n >= 60) return null;
    total = total * 60 + n;
  }
  return total;
}

/// Seconds → `m:ss` / `h:mm:ss` plus up to three decimals when not whole.
String formatEditTime(double seconds) {
  final int whole = seconds.floor();
  final double frac = seconds - whole;
  final String base = formatEditDuration(whole);
  if (frac < 0.0005) return base;
  final String f = frac
      .toStringAsFixed(3)
      .substring(1)
      .replaceFirst(RegExp(r'0+$'), '');
  return '$base$f';
}

/// A decimal without a needless `.0`.
String formatEditDecimal(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toString();

/// Whether [s] is `YYYY`, `YYYY-MM` or `YYYY-MM-DD` naming a real
/// calendar date; with [partial] false only `YYYY-MM-DD` passes.
bool isValidEditDate(String s, {bool partial = true}) {
  final RegExpMatch? m = RegExp(r'^(\d{4})(?:-(\d{2})(?:-(\d{2}))?)?$')
      .firstMatch(s);
  if (m == null) return false;
  if (!partial && m.group(3) == null) return false;
  final int y = int.parse(m.group(1)!);
  final int mo = int.tryParse(m.group(2) ?? '1') ?? 1;
  final int d = int.tryParse(m.group(3) ?? '1') ?? 1;
  if (y < 1 || mo < 1 || mo > 12 || d < 1 || d > 31) return false;
  final DateTime dt = DateTime(y, mo, d);
  return dt.month == mo && dt.day == d;
}

// ------------------------------------------------------------ custom fields

/// Row types of a custom field; a value keeps its type while its text
/// still reads as that type.
abstract final class CustomFieldType {
  static const String text = 'string';
  static const String whole = 'int';
  static const String decimal = 'float';
  static const String flag = 'bool';
  static const String json = 'json';

  static String of(Object? v) => switch (v) {
    String() => text,
    int() => whole,
    double() => decimal,
    bool() => flag,
    _ => json,
  };
}

Map<String, Object?> _customRow(String key, Object? value) {
  final String type = CustomFieldType.of(value);
  return <String, Object?>{
    'key': key,
    'value': switch (value) {
      String() => value,
      double() => formatEditDecimal(value),
      int() || bool() => '$value',
      _ => jsonEncode(value),
    },
    'type': type,
  };
}

/// A custom field row's text as a typed value: its old type when the text
/// still reads as that type, else text.
Object? customFieldValue(Map<String, Object?> row) {
  final String text = '${row['value'] ?? ''}';
  final String t = text.trim();
  switch (row['type']) {
    case CustomFieldType.whole:
      final int? n = int.tryParse(t);
      if (n != null) return n;
    case CustomFieldType.decimal:
      final double? n = double.tryParse(t);
      if (n != null) return n;
    case CustomFieldType.flag:
      if (t == 'true') return true;
      if (t == 'false') return false;
    case CustomFieldType.json:
      try {
        return jsonDecode(t);
      } on FormatException {
        // Falls back to text.
      }
  }
  return text;
}

// ------------------------------------------------------------ stored ⇄ draft

String _text(Object? v) => v == null ? '' : '$v';

List<Map<String, Object?>> _maps(Object? v) => <Map<String, Object?>>[
  if (v is List)
    for (final Object? x in v)
      if (x is Map) <String, Object?>{...x.cast<String, Object?>()},
];

/// A stored value as the draft form of [f].
Object? toDraft(EditFieldSpec f, Object? stored) => switch (f.type) {
  EditFieldType.text ||
  EditFieldType.multiline ||
  EditFieldType.date ||
  EditFieldType.choice => _text(stored),
  EditFieldType.wholeNumber => _text(stored),
  EditFieldType.decimal =>
    stored is num ? formatEditDecimal(stored.toDouble()) : '',
  EditFieldType.duration =>
    stored is num ? formatEditDuration(stored.round()) : '',
  EditFieldType.time => stored is num ? formatEditTime(stored.toDouble()) : '',
  EditFieldType.toggle => stored == true,
  EditFieldType.rating => stored is num ? stored.round() : 0,
  EditFieldType.textList => <String>[
    if (stored is List)
      for (final Object? s in stored) '${s ?? ''}',
  ],
  EditFieldType.linkOne =>
    stored is Map ? <String, Object?>{...stored.cast<String, Object?>()} : null,
  EditFieldType.linkMany => _maps(stored),
  EditFieldType.sceneGroups => <Map<String, Object?>>[
    for (final Map<String, Object?> g in _maps(stored))
      <String, Object?>{
        'id': g['id'],
        'name': g['name'],
        'index': _text(g['scene_index']),
      },
  ],
  EditFieldType.groupLinks => <Map<String, Object?>>[
    for (final Map<String, Object?> g in _maps(stored))
      <String, Object?>{
        'id': g['id'],
        'name': g['name'],
        'description': _text(g['description']),
      },
  ],
  EditFieldType.stashIds => <Map<String, Object?>>[
    for (final Map<String, Object?> s in _maps(stored))
      <String, Object?>{
        'endpoint': _text(s['endpoint']),
        'stash_id': _text(s['stash_id']),
        'updated_at': ?s['updated_at'],
      },
  ],
  EditFieldType.customFields => <Map<String, Object?>>[
    if (stored is Map)
      for (final MapEntry<Object?, Object?> e in stored.entries)
        _customRow('${e.key}', e.value),
  ],
};

String? _trimmedOrNull(Object? v) {
  final String s = _text(v).trim();
  return s.isEmpty ? null : s;
}

/// A draft value of [f] in stored form. Text is trimmed, empty text is
/// null (or `""` for [EditFieldSpec.blankWhenEmpty]), empty list rows are
/// dropped. Unreadable numbers stay null here; validation reports them.
Object? fromDraft(EditFieldSpec f, Object? draft) {
  switch (f.type) {
    case EditFieldType.text:
    case EditFieldType.date:
    case EditFieldType.choice:
      final String? s = _trimmedOrNull(draft);
      return s ?? (f.blankWhenEmpty ? '' : null);
    case EditFieldType.multiline:
      final String s = _text(draft);
      return s.trim().isEmpty ? (f.blankWhenEmpty ? '' : null) : s.trimRight();
    case EditFieldType.wholeNumber:
      return int.tryParse(_text(draft).trim());
    case EditFieldType.decimal:
      return double.tryParse(_text(draft).trim());
    case EditFieldType.duration:
      return parseEditDuration(_text(draft));
    case EditFieldType.time:
      return parseEditTime(_text(draft));
    case EditFieldType.toggle:
      return draft == true;
    case EditFieldType.rating:
      final int r = draft is num ? draft.round() : 0;
      return r <= 0 ? null : r.clamp(1, 100);
    case EditFieldType.textList:
      final List<String> out = <String>[];
      final Set<String> seen = <String>{};
      if (draft is List) {
        for (final Object? x in draft) {
          final String s = _text(x).trim();
          if (s.isEmpty) continue;
          if (f.dedupe && !seen.add(s.toLowerCase())) continue;
          out.add(s);
        }
      }
      return out;
    case EditFieldType.linkOne:
      return draft is Map
          ? <String, Object?>{'id': draft['id'], 'name': draft['name']}
          : null;
    case EditFieldType.linkMany:
      return <Map<String, Object?>>[
        for (final Map<String, Object?> r in _maps(draft))
          <String, Object?>{'id': r['id'], 'name': r['name']},
      ];
    case EditFieldType.sceneGroups:
      return <Map<String, Object?>>[
        for (final Map<String, Object?> r in _maps(draft))
          <String, Object?>{
            'id': r['id'],
            'name': r['name'],
            'scene_index': int.tryParse(_text(r['index']).trim()),
          },
      ];
    case EditFieldType.groupLinks:
      return <Map<String, Object?>>[
        for (final Map<String, Object?> r in _maps(draft))
          <String, Object?>{
            'id': r['id'],
            'name': r['name'],
            'description': _trimmedOrNull(r['description']),
          },
      ];
    case EditFieldType.stashIds:
      return <Map<String, Object?>>[
        for (final Map<String, Object?> r in _maps(draft))
          if (_trimmedOrNull(r['endpoint']) != null ||
              _trimmedOrNull(r['stash_id']) != null)
            <String, Object?>{
              'endpoint': _text(r['endpoint']).trim(),
              'stash_id': _text(r['stash_id']).trim(),
              'updated_at': ?r['updated_at'],
            },
      ];
    case EditFieldType.customFields:
      return <String, Object?>{
        for (final Map<String, Object?> r in _maps(draft))
          if (_text(r['key']).trim().isNotEmpty)
            _text(r['key']).trim(): customFieldValue(r),
      };
  }
}

/// A stored value as it would come back from a round trip through the
/// editor (trimmed, empty rows dropped), so values that only differ in
/// such details are not sent as changes.
Object? normalizeStored(EditFieldSpec f, Object? stored) =>
    fromDraft(f, toDraft(f, stored));

/// The draft of every field in [fields] from [stored] values.
Map<String, Object?> draftOf(
  List<EditFieldSpec> fields,
  Map<String, Object?> stored,
) => <String, Object?>{
  for (final EditFieldSpec f in fields) f.key: toDraft(f, stored[f.key]),
};

// ------------------------------------------------------------ stored → input

/// The input form of one stored value of [f] (not for custom fields,
/// whose update form depends on the old value — see [updateInput]).
Object? inputOf(EditFieldSpec f, Object? stored) => switch (f.type) {
  EditFieldType.linkOne => stored is Map ? stored['id'] : null,
  EditFieldType.linkMany => <Object?>[
    for (final Map<String, Object?> r in _maps(stored)) r['id'],
  ],
  EditFieldType.sceneGroups => <Map<String, Object?>>[
    for (final Map<String, Object?> r in _maps(stored))
      <String, Object?>{'group_id': r['id'], 'scene_index': r['scene_index']},
  ],
  EditFieldType.groupLinks => <Map<String, Object?>>[
    for (final Map<String, Object?> r in _maps(stored))
      <String, Object?>{'group_id': r['id'], 'description': r['description']},
  ],
  EditFieldType.stashIds => <Map<String, Object?>>[
    for (final Map<String, Object?> r in _maps(stored))
      <String, Object?>{
        'endpoint': r['endpoint'],
        'stash_id': r['stash_id'],
        'updated_at': ?r['updated_at'],
      },
  ],
  _ => stored,
};

/// Custom field change from [from] to [to]: `{partial: changed or added
/// keys, remove: removed keys}`; null when nothing changed.
Map<String, Object?>? customFieldsChange(
  Map<String, Object?> from,
  Map<String, Object?> to,
) {
  final Map<String, Object?> partial = <String, Object?>{
    for (final MapEntry<String, Object?> e in to.entries)
      if (!from.containsKey(e.key) || !editValuesEqual(from[e.key], e.value))
        e.key: e.value,
  };
  final List<String> remove = <String>[
    for (final String k in from.keys)
      if (!to.containsKey(k)) k,
  ];
  if (partial.isEmpty && remove.isEmpty) return null;
  return <String, Object?>{
    if (partial.isNotEmpty) 'partial': partial,
    if (remove.isNotEmpty) 'remove': remove,
  };
}

Map<String, Object?> _mapOf(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const <String, Object?>{};

/// Stored values of every field in [fields] from the draft.
Map<String, Object?> storedOfDraft(
  List<EditFieldSpec> fields,
  Map<String, Object?> draft,
) => <String, Object?>{
  for (final EditFieldSpec f in fields) f.key: fromDraft(f, draft[f.key]),
};

/// Update input that turns [before] (as stored) into [after] (from a
/// draft). Empty when nothing differs.
Map<String, Object?> updateInput(
  List<EditFieldSpec> fields,
  Map<String, Object?> before,
  Map<String, Object?> after,
) {
  final Map<String, Object?> input = <String, Object?>{};
  for (final EditFieldSpec f in fields) {
    final Object? was = normalizeStored(f, before[f.key]);
    final Object? now = after[f.key];
    if (editValuesEqual(was, now)) continue;
    if (f.type == EditFieldType.customFields) {
      final Map<String, Object?>? change = customFieldsChange(
        _mapOf(was),
        _mapOf(now),
      );
      if (change != null) input[f.key] = change;
    } else {
      input[f.key] = inputOf(f, now);
    }
  }
  return input;
}

/// Undo input: puts the [keys] a save changed back to exactly what
/// [original] held, starting from [current] (what the server stored after
/// the save; custom fields need it to know which keys to remove).
Map<String, Object?> restoreInput(
  List<EditFieldSpec> fields,
  Map<String, Object?> current,
  Map<String, Object?> original,
  Iterable<String> keys,
) {
  final Set<String> wanted = keys.toSet();
  final Map<String, Object?> input = <String, Object?>{};
  for (final EditFieldSpec f in fields) {
    if (!wanted.contains(f.key)) continue;
    if (f.type == EditFieldType.customFields) {
      final Map<String, Object?>? change = customFieldsChange(
        _mapOf(current[f.key]),
        _mapOf(original[f.key]),
      );
      if (change != null) input[f.key] = change;
    } else {
      input[f.key] = inputOf(f, original[f.key]);
    }
  }
  return input;
}

/// Create input from [values] (stored form): only fields with a value
/// (no nulls, empty lists, `false` or empty maps), plus [extra] (for
/// example a marker's `scene_id`).
Map<String, Object?> createInput(
  List<EditFieldSpec> fields,
  Map<String, Object?> values, {
  Map<String, Object?> extra = const <String, Object?>{},
}) {
  final Map<String, Object?> input = <String, Object?>{...extra};
  for (final EditFieldSpec f in fields) {
    final Object? v = values[f.key];
    final bool empty =
        v == null ||
        v == false ||
        (v is List && v.isEmpty) ||
        (v is Map && v.isEmpty && f.type != EditFieldType.linkOne);
    if (empty && !(f.blankWhenEmpty && v == '')) continue;
    input[f.key] = inputOf(f, v);
  }
  return input;
}
