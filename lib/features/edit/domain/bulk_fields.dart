/// What the bulk editor offers (C11, after the Stash v0.31.1 bulk edit
/// dialogs and the owner's prototype `openBulkEditor`): the fields of each
/// kind's `Bulk*UpdateInput`, how each can change (leave / set / clear for
/// values, leave / add / remove / set for lists), and the pure step from
/// the editor's choices to the server's input.
///
/// Values are edited with the single-item editors' controls, so every
/// field reuses an [EditFieldSpec] and its draft form (`edit_forms.dart`).
library;

import '../../../data/repos/entities/entity_repositories.dart'
    show BulkListMode, EditEntity;
import 'edit_fields.dart';
import 'edit_forms.dart';
import 'edit_validation.dart';

/// How a bulk field is sent.
enum BulkShape {
  /// One value for every item (text, date, number, switch, rating,
  /// choice); null clears it.
  value,

  /// One linked item (studio, parent studio); null clears it.
  one,

  /// Linked items with a mode (`BulkUpdateIds`).
  ids,

  /// Text rows with a mode (`BulkUpdateStrings`: links, aliases).
  strings,

  /// Linked groups with a description each, with a mode
  /// (`BulkUpdateGroupDescriptionsInput`: a group's containing and sub
  /// groups).
  groupLinks,

  /// Custom fields (`CustomFieldsInput`): "set" writes the given names'
  /// values on every item (other names stay), "remove" drops the given
  /// names.
  custom,
}

/// What a bulk edit does to one field.
enum BulkMode { leave, set, clear, add, remove }

/// One field of the bulk editor.
class BulkFieldSpec {
  const BulkFieldSpec(this.field, this.shape, {this.editKey});

  /// The value control and draft form; [EditFieldSpec.key] is the bulk
  /// input field name.
  final EditFieldSpec field;
  final BulkShape shape;

  /// The single-item update field that restores it (undo), when it
  /// differs from [key] (a scene's `group_ids` → `groups`).
  final String? editKey;

  String get key => field.key;
  String get restoreKey => editKey ?? key;

  /// Modes offered, "leave" first. A switch can only be set.
  List<BulkMode> get modes => switch (shape) {
    BulkShape.value when field.type == EditFieldType.toggle => const <BulkMode>[
      BulkMode.leave,
      BulkMode.set,
    ],
    BulkShape.value || BulkShape.one => const <BulkMode>[
      BulkMode.leave,
      BulkMode.set,
      BulkMode.clear,
    ],
    BulkShape.ids ||
    BulkShape.strings ||
    BulkShape.groupLinks => const <BulkMode>[
      BulkMode.leave,
      BulkMode.add,
      BulkMode.remove,
      BulkMode.set,
    ],
    BulkShape.custom => const <BulkMode>[
      BulkMode.leave,
      BulkMode.set,
      BulkMode.remove,
    ],
  };

  /// Whether a change of this field needs at least one row: list add /
  /// remove, and every custom-field change.
  bool needsRows(BulkMode mode) => switch (shape) {
    BulkShape.custom => mode == BulkMode.set || mode == BulkMode.remove,
    BulkShape.ids ||
    BulkShape.strings ||
    BulkShape.groupLinks => mode == BulkMode.add || mode == BulkMode.remove,
    BulkShape.value || BulkShape.one => false,
  };

  /// Whether [mode] needs a value from the user.
  static bool takesValue(BulkMode mode) =>
      mode == BulkMode.set || mode == BulkMode.add || mode == BulkMode.remove;
}

/// Bulk input field names of each kind (the pinned schema's
/// `Bulk*UpdateInput`, deprecated fields left out). Markers have none.
const Map<EditEntity, List<String>> bulkKeysByKind = <EditEntity, List<String>>{
  EditEntity.scene: <String>[
    'title',
    'code',
    'date',
    'director',
    'rating100',
    'organized',
    'studio_id',
    'performer_ids',
    'tag_ids',
    'group_ids',
    'gallery_ids',
    'urls',
    'details',
    'custom_fields',
  ],
  EditEntity.image: <String>[
    'title',
    'code',
    'date',
    'photographer',
    'rating100',
    'organized',
    'studio_id',
    'performer_ids',
    'tag_ids',
    'gallery_ids',
    'urls',
    'details',
    'custom_fields',
  ],
  EditEntity.gallery: <String>[
    'code',
    'date',
    'photographer',
    'rating100',
    'organized',
    'studio_id',
    'performer_ids',
    'tag_ids',
    'scene_ids',
    'urls',
    'details',
    'custom_fields',
  ],
  EditEntity.performer: <String>[
    'disambiguation',
    'gender',
    'birthdate',
    'death_date',
    'country',
    'ethnicity',
    'rating100',
    'favorite',
    'ignore_auto_tag',
    'hair_color',
    'eye_color',
    'height_cm',
    'weight',
    'measurements',
    'fake_tits',
    'penis_length',
    'circumcised',
    'tattoos',
    'piercings',
    'career_start',
    'career_end',
    'tag_ids',
    'alias_list',
    'urls',
    'details',
    'custom_fields',
  ],
  EditEntity.studio: <String>[
    'rating100',
    'favorite',
    'organized',
    'ignore_auto_tag',
    'parent_id',
    'tag_ids',
    'urls',
    'details',
  ],
  EditEntity.tag: <String>[
    'favorite',
    'ignore_auto_tag',
    'parent_ids',
    'child_ids',
    'aliases',
    'description',
  ],
  EditEntity.group: <String>[
    'date',
    'director',
    'rating100',
    'studio_id',
    'tag_ids',
    'containing_groups',
    'sub_groups',
    'urls',
    'synopsis',
    'custom_fields',
  ],
};

/// Whether [kind] has a bulk editor.
bool bulkEditable(EditEntity kind) => bulkKeysByKind.containsKey(kind);

/// The bulk editor's fields for [kind], in display order. With
/// [serverKeys] (the keys of the server's [bulkUpdateInputType], D31) keys
/// the server's release does not have are left out; [customFields] false
/// leaves custom fields out (a server without them, like the single-item
/// editor).
List<BulkFieldSpec> bulkFieldsFor(
  EditEntity kind, {
  Set<String>? serverKeys,
  bool customFields = true,
}) {
  final List<EditFieldSpec> single = editFieldsByKind[kind]!;
  return <BulkFieldSpec>[
    for (final String key in bulkKeysByKind[kind] ?? const <String>[])
      if ((serverKeys == null || serverKeys.contains(key)) &&
          (customFields || key != 'custom_fields'))
        _bulkField(kind, key, single),
  ];
}

/// The bulk update input of [kind], e.g. `BulkStudioUpdateInput`.
String bulkUpdateInputType(EditEntity kind) =>
    'Bulk${editTypeName(kind)}UpdateInput';

BulkFieldSpec _bulkField(
  EditEntity kind,
  String key,
  List<EditFieldSpec> single,
) {
  if (kind == EditEntity.scene && key == 'group_ids') {
    return const BulkFieldSpec(
      EditFieldSpec(
        'group_ids',
        EditFieldType.linkMany,
        EditSection.relations,
        target: EditEntity.group,
      ),
      BulkShape.ids,
      editKey: 'groups',
    );
  }
  final EditFieldSpec f = single.firstWhere((EditFieldSpec s) => s.key == key);
  // A bulk edit never requires a field (an empty value clears it).
  final EditFieldSpec plain = EditFieldSpec(
    f.key,
    f.type,
    f.section,
    target: f.target,
    choices: f.choices,
    dedupe: f.dedupe,
  );
  return BulkFieldSpec(plain, switch (f.type) {
    EditFieldType.linkOne => BulkShape.one,
    EditFieldType.linkMany => BulkShape.ids,
    EditFieldType.textList => BulkShape.strings,
    EditFieldType.groupLinks => BulkShape.groupLinks,
    EditFieldType.customFields => BulkShape.custom,
    _ => BulkShape.value,
  });
}

/// The editor's choices: a mode per field (missing = leave) and the
/// draft-form values of fields that take one.
class BulkChoices {
  const BulkChoices({
    this.modes = const <String, BulkMode>{},
    this.draft = const <String, Object?>{},
  });

  final Map<String, BulkMode> modes;
  final Map<String, Object?> draft;

  BulkMode modeOf(String key) => modes[key] ?? BulkMode.leave;

  /// Fields that change.
  List<BulkFieldSpec> active(List<BulkFieldSpec> fields) => <BulkFieldSpec>[
    for (final BulkFieldSpec f in fields)
      if (modeOf(f.key) != BulkMode.leave) f,
  ];

  BulkChoices withMode(String key, BulkMode mode) =>
      BulkChoices(modes: <String, BulkMode>{...modes, key: mode}, draft: draft);

  BulkChoices withValue(String key, Object? value) => BulkChoices(
    modes: modes,
    draft: <String, Object?>{...draft, key: editCopy(value)},
  );
}

/// Broken rules of [choices]: the single-item rules on every value that
/// is sent, and "pick at least one" for add / remove of lists and for
/// custom-field changes.
List<EditIssue> validateBulk(
  List<BulkFieldSpec> fields,
  BulkChoices choices, {
  bool partialDates = true,
}) {
  final List<BulkFieldSpec> valued = <BulkFieldSpec>[
    for (final BulkFieldSpec f in fields)
      if (BulkFieldSpec.takesValue(choices.modeOf(f.key))) f,
  ];
  final List<EditIssue> issues = validateDraft(
    <EditFieldSpec>[for (final BulkFieldSpec f in valued) f.field],
    choices.draft,
    EditRuleContext(partialDates: partialDates),
  );
  for (final BulkFieldSpec f in valued) {
    if (!f.needsRows(choices.modeOf(f.key))) continue;
    final Object? stored = fromDraft(f.field, choices.draft[f.key]);
    final bool empty = switch (stored) {
      final List<Object?> l => l.isEmpty,
      final Map<Object?, Object?> m => m.isEmpty,
      _ => true,
    };
    if (empty) issues.add(EditIssue(f.key, EditIssueCode.required));
  }
  return issues;
}

/// The bulk update input (without `ids`) for [choices]; empty when
/// nothing changes. A value set to nothing (empty text, no stars) clears
/// the field, like "clear" does.
Map<String, Object?> bulkInput(
  List<BulkFieldSpec> fields,
  BulkChoices choices,
) {
  final Map<String, Object?> input = <String, Object?>{};
  for (final BulkFieldSpec f in fields) {
    final BulkMode mode = choices.modeOf(f.key);
    if (mode == BulkMode.leave) continue;
    if (mode == BulkMode.clear) {
      input[f.key] = null;
      continue;
    }
    final Object? stored = fromDraft(f.field, choices.draft[f.key]);
    switch (f.shape) {
      case BulkShape.value:
        input[f.key] = f.field.type == EditFieldType.toggle
            ? stored == true
            : f.field.type == EditFieldType.rating &&
                  (stored is! num || stored <= 0)
            ? null
            : inputOf(f.field, stored);
      case BulkShape.one:
        input[f.key] = inputOf(f.field, stored);
      case BulkShape.ids:
        input[f.key] = <String, Object?>{
          'ids': inputOf(f.field, stored),
          'mode': _listMode(mode).wire,
        };
      case BulkShape.strings:
        input[f.key] = <String, Object?>{
          'values': <Object?>[...?(stored as List<Object?>?)],
          'mode': _listMode(mode).wire,
        };
      case BulkShape.groupLinks:
        input[f.key] = <String, Object?>{
          'groups': inputOf(f.field, stored),
          'mode': _listMode(mode).wire,
        };
      case BulkShape.custom:
        final Map<String, Object?> values = stored is Map
            ? stored.cast<String, Object?>()
            : const <String, Object?>{};
        input[f.key] = mode == BulkMode.remove
            ? <String, Object?>{'remove': values.keys.toList()}
            : <String, Object?>{'partial': values};
    }
  }
  return input;
}

BulkListMode _listMode(BulkMode m) => switch (m) {
  BulkMode.add => BulkListMode.add,
  BulkMode.remove => BulkListMode.remove,
  _ => BulkListMode.set,
};

/// The single-item fields a bulk edit of [choices] changes (undo puts
/// exactly these back).
List<String> bulkRestoreKeys(List<BulkFieldSpec> fields, BulkChoices choices) =>
    <String>[
      for (final BulkFieldSpec f in choices.active(fields)) f.restoreKey,
    ];

/// The values an item holds after a bulk [input] changed its custom
/// fields, from what it held [before] (undo compares the two to know
/// which names to put back and which to remove). Other fields are not
/// needed: their undo input comes from [before] alone.
Map<String, Object?> bulkCustomFieldsAfter(
  Map<String, Object?> before,
  Map<String, Object?> input,
) {
  final Object? change = input['custom_fields'];
  if (change is! Map) return before;
  final Map<String, Object?> fields = <String, Object?>{
    ...?(before['custom_fields'] as Map?)?.cast<String, Object?>(),
  };
  final Object? partial = change['partial'];
  if (partial is Map) fields.addAll(partial.cast<String, Object?>());
  final Object? remove = change['remove'];
  if (remove is List) {
    for (final Object? k in remove) {
      fields.remove('$k');
    }
  }
  return <String, Object?>{...before, 'custom_fields': fields};
}
