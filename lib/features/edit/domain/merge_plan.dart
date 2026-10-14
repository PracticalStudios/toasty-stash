/// The preview of a merge (P3.4, D5 / D14 / D17): which item's value each
/// field keeps. The destination's values win by default; where a source
/// has a different value the user can pick it instead, and the picked
/// values are sent as the merge's `values` (servers without `values`,
/// v0.30.x, keep the destination's values and show no choices).
///
/// Only plain fields are offered (text, dates, numbers, choices, ratings,
/// switches, text lists). Links to scenes, images, galleries and groups
/// move to the destination on the server; tags, performers and other
/// relations of the items themselves follow the server's own merge rules.
///
/// Costs: F fields × S items, each compared once: O(F·S·R) for rows of at
/// most R entries.
library;

import 'edit_fields.dart';
import 'edit_forms.dart';

/// Field types a merge preview offers a choice for.
const Set<EditFieldType> mergeChoiceTypes = <EditFieldType>{
  EditFieldType.text,
  EditFieldType.multiline,
  EditFieldType.date,
  EditFieldType.wholeNumber,
  EditFieldType.decimal,
  EditFieldType.duration,
  EditFieldType.choice,
  EditFieldType.rating,
  EditFieldType.toggle,
  EditFieldType.textList,
};

/// One item's value of a field in a merge preview.
class MergeOption {
  const MergeOption({
    required this.itemId,
    required this.itemName,
    required this.value,
  });

  final String itemId;
  final String itemName;

  /// Stored form (normalized).
  final Object? value;
}

/// A field whose value differs between the items being merged.
class MergeFieldChoice {
  const MergeFieldChoice({required this.spec, required this.options});

  final EditFieldSpec spec;

  /// Distinct values; the destination's first.
  final List<MergeOption> options;
}

/// One item taking part in a merge (id, display name, stored values).
class MergeItem {
  const MergeItem({required this.id, required this.name, required this.values});

  final String id;
  final String name;
  final Map<String, Object?> values;
}

bool _empty(Object? v) =>
    v == null || v == '' || (v is List && v.isEmpty) || v == false;

/// Fields of [fields] where [destination] and [sources] differ, with each
/// distinct value once (destination first). A field that only sources
/// fill (the destination's is empty) is offered too.
List<MergeFieldChoice> mergeFieldChoices(
  List<EditFieldSpec> fields,
  MergeItem destination,
  List<MergeItem> sources,
) {
  final List<MergeFieldChoice> out = <MergeFieldChoice>[];
  for (final EditFieldSpec f in fields) {
    if (!mergeChoiceTypes.contains(f.type)) continue;
    final Object? destValue = normalizeStored(f, destination.values[f.key]);
    final List<MergeOption> options = <MergeOption>[
      MergeOption(
        itemId: destination.id,
        itemName: destination.name,
        value: destValue,
      ),
    ];
    for (final MergeItem s in sources) {
      final Object? v = normalizeStored(f, s.values[f.key]);
      if (_empty(v)) continue;
      if (options.any((MergeOption o) => editValuesEqual(o.value, v))) {
        continue;
      }
      options.add(MergeOption(itemId: s.id, itemName: s.name, value: v));
    }
    if (options.length > 1) {
      out.add(MergeFieldChoice(spec: f, options: options));
    }
  }
  return out;
}

/// The merge's `values` (update input fields, no `id`) for [picked]
/// (field key → the id of the item whose value wins). Fields where the
/// destination wins are left out.
Map<String, Object?> mergeValuesOf(
  List<MergeFieldChoice> choices,
  Map<String, String> picked,
  String destinationId,
) {
  final Map<String, Object?> values = <String, Object?>{};
  for (final MergeFieldChoice c in choices) {
    final String? id = picked[c.spec.key];
    if (id == null || id == destinationId) continue;
    final MergeOption? o = c.options
        .where((MergeOption o) => o.itemId == id)
        .firstOrNull;
    if (o == null) continue;
    values[c.spec.key] = inputOf(c.spec, o.value);
  }
  return values;
}
