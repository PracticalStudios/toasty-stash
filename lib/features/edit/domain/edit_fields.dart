/// What each editor shows (P3.2 / P3.3 / P3.5): the fields of every kind,
/// grouped in sections, with their input type. Field keys are the server's
/// update input field names; labels come from `edit_strings.dart`.
library;

import '../../../data/repos/entities/entity_repositories.dart' show EditEntity;

/// How a field is edited and stored in a draft.
enum EditFieldType {
  /// One line of text.
  text,

  /// Several lines of text.
  multiline,

  /// `YYYY`, `YYYY-MM` or `YYYY-MM-DD` (partial dates, P3.5).
  date,

  /// Whole number.
  wholeNumber,

  /// Number with decimals.
  decimal,

  /// Length in seconds, typed as `h:mm:ss`, `m:ss` or seconds.
  duration,

  /// Marker time in seconds with decimals, typed as `m:ss.s` or seconds.
  time,

  /// On / off switch.
  toggle,

  /// Stars on Stash's 0–100 scale; 0 is "no rating".
  rating,

  /// One value of a fixed list ([EditFieldSpec.choices]).
  choice,

  /// List of text rows (links, aliases).
  textList,

  /// One linked item ([EditFieldSpec.target]).
  linkOne,

  /// Several linked items ([EditFieldSpec.target]).
  linkMany,

  /// A scene's groups, each with the scene's number in that group.
  sceneGroups,

  /// A group's containing or sub groups, each with a description.
  groupLinks,

  /// Stash-box IDs (endpoint + ID rows).
  stashIds,

  /// Custom fields (name + value rows).
  customFields,
}

/// Sections of an editor, in display order; each has a jump chip.
enum EditSection {
  basics,
  appearance,
  career,
  people,
  tags,
  relations,
  links,
  stashIds,
  customFields,
  notes,
}

/// One field of an editor.
class EditFieldSpec {
  const EditFieldSpec(
    this.key,
    this.type,
    this.section, {
    this.required = false,
    this.requiredOnCreate = false,
    this.target,
    this.choices = const <String>[],
    this.blankWhenEmpty = false,
    this.dedupe = false,
  });

  /// Server input field name (also the draft key).
  final String key;
  final EditFieldType type;
  final EditSection section;

  /// Must not be empty to save.
  final bool required;

  /// Must not be empty to create (the server's create input requires it).
  final bool requiredOnCreate;

  /// Kind of the linked items ([EditFieldType.linkOne] / [linkMany] /
  /// [sceneGroups] / [groupLinks]).
  final EditEntity? target;

  /// Server enum names for [EditFieldType.choice].
  final List<String> choices;

  /// An empty value is sent as `""` rather than null (the server keeps
  /// this column non-null, e.g. a marker's title).
  final bool blankWhenEmpty;

  /// Rows equal to another row (ignoring case) are dropped on save
  /// (aliases; the server ignores them anyway).
  final bool dedupe;

  bool get isLink =>
      type == EditFieldType.linkOne ||
      type == EditFieldType.linkMany ||
      type == EditFieldType.sceneGroups ||
      type == EditFieldType.groupLinks;
}

/// Gender enum names of the pinned schema (`GenderEnum`).
const List<String> editGenders = <String>[
  'FEMALE',
  'MALE',
  'TRANSGENDER_FEMALE',
  'TRANSGENDER_MALE',
  'INTERSEX',
  'NON_BINARY',
];

/// Circumcision enum names of the pinned schema (`CircumcisedEnum`).
const List<String> editCircumcised = <String>['CUT', 'UNCUT'];

const EditFieldSpec _rating = EditFieldSpec(
  'rating100',
  EditFieldType.rating,
  EditSection.basics,
);
const EditFieldSpec _organized = EditFieldSpec(
  'organized',
  EditFieldType.toggle,
  EditSection.basics,
);
const EditFieldSpec _favorite = EditFieldSpec(
  'favorite',
  EditFieldType.toggle,
  EditSection.basics,
);
const EditFieldSpec _ignoreAutoTag = EditFieldSpec(
  'ignore_auto_tag',
  EditFieldType.toggle,
  EditSection.basics,
);
const EditFieldSpec _date = EditFieldSpec(
  'date',
  EditFieldType.date,
  EditSection.basics,
);
const EditFieldSpec _code = EditFieldSpec(
  'code',
  EditFieldType.text,
  EditSection.basics,
);
const EditFieldSpec _studio = EditFieldSpec(
  'studio_id',
  EditFieldType.linkOne,
  EditSection.people,
  target: EditEntity.studio,
);
const EditFieldSpec _performers = EditFieldSpec(
  'performer_ids',
  EditFieldType.linkMany,
  EditSection.people,
  target: EditEntity.performer,
);
const EditFieldSpec _tags = EditFieldSpec(
  'tag_ids',
  EditFieldType.linkMany,
  EditSection.tags,
  target: EditEntity.tag,
);
const EditFieldSpec _urls = EditFieldSpec(
  'urls',
  EditFieldType.textList,
  EditSection.links,
);
const EditFieldSpec _stashIds = EditFieldSpec(
  'stash_ids',
  EditFieldType.stashIds,
  EditSection.stashIds,
);
const EditFieldSpec _customFields = EditFieldSpec(
  'custom_fields',
  EditFieldType.customFields,
  EditSection.customFields,
);
const EditFieldSpec _details = EditFieldSpec(
  'details',
  EditFieldType.multiline,
  EditSection.notes,
);

/// Fields of each kind, in display order.
const Map<EditEntity, List<EditFieldSpec>>
editFieldsByKind = <EditEntity, List<EditFieldSpec>>{
  EditEntity.scene: <EditFieldSpec>[
    EditFieldSpec('title', EditFieldType.text, EditSection.basics),
    _code,
    _date,
    EditFieldSpec('director', EditFieldType.text, EditSection.basics),
    _rating,
    _organized,
    _studio,
    _performers,
    _tags,
    EditFieldSpec(
      'groups',
      EditFieldType.sceneGroups,
      EditSection.relations,
      target: EditEntity.group,
    ),
    EditFieldSpec(
      'gallery_ids',
      EditFieldType.linkMany,
      EditSection.relations,
      target: EditEntity.gallery,
    ),
    _urls,
    _stashIds,
    _customFields,
    _details,
  ],
  EditEntity.performer: <EditFieldSpec>[
    EditFieldSpec(
      'name',
      EditFieldType.text,
      EditSection.basics,
      required: true,
    ),
    EditFieldSpec('disambiguation', EditFieldType.text, EditSection.basics),
    EditFieldSpec(
      'alias_list',
      EditFieldType.textList,
      EditSection.basics,
      dedupe: true,
    ),
    EditFieldSpec(
      'gender',
      EditFieldType.choice,
      EditSection.basics,
      choices: editGenders,
    ),
    EditFieldSpec('birthdate', EditFieldType.date, EditSection.basics),
    EditFieldSpec('death_date', EditFieldType.date, EditSection.basics),
    EditFieldSpec('country', EditFieldType.text, EditSection.basics),
    EditFieldSpec('ethnicity', EditFieldType.text, EditSection.basics),
    _rating,
    _favorite,
    _ignoreAutoTag,
    EditFieldSpec('hair_color', EditFieldType.text, EditSection.appearance),
    EditFieldSpec('eye_color', EditFieldType.text, EditSection.appearance),
    EditFieldSpec(
      'height_cm',
      EditFieldType.wholeNumber,
      EditSection.appearance,
    ),
    EditFieldSpec('weight', EditFieldType.wholeNumber, EditSection.appearance),
    EditFieldSpec('measurements', EditFieldType.text, EditSection.appearance),
    EditFieldSpec('fake_tits', EditFieldType.text, EditSection.appearance),
    EditFieldSpec(
      'penis_length',
      EditFieldType.decimal,
      EditSection.appearance,
    ),
    EditFieldSpec(
      'circumcised',
      EditFieldType.choice,
      EditSection.appearance,
      choices: editCircumcised,
    ),
    EditFieldSpec('tattoos', EditFieldType.text, EditSection.appearance),
    EditFieldSpec('piercings', EditFieldType.text, EditSection.appearance),
    EditFieldSpec('career_start', EditFieldType.date, EditSection.career),
    EditFieldSpec('career_end', EditFieldType.date, EditSection.career),
    _tags,
    _urls,
    _stashIds,
    _customFields,
    _details,
  ],
  EditEntity.studio: <EditFieldSpec>[
    EditFieldSpec(
      'name',
      EditFieldType.text,
      EditSection.basics,
      required: true,
    ),
    EditFieldSpec(
      'aliases',
      EditFieldType.textList,
      EditSection.basics,
      dedupe: true,
    ),
    _rating,
    _favorite,
    _organized,
    _ignoreAutoTag,
    EditFieldSpec(
      'parent_id',
      EditFieldType.linkOne,
      EditSection.relations,
      target: EditEntity.studio,
    ),
    _tags,
    _urls,
    _stashIds,
    _customFields,
    _details,
  ],
  EditEntity.tag: <EditFieldSpec>[
    EditFieldSpec(
      'name',
      EditFieldType.text,
      EditSection.basics,
      required: true,
    ),
    EditFieldSpec('sort_name', EditFieldType.text, EditSection.basics),
    EditFieldSpec(
      'aliases',
      EditFieldType.textList,
      EditSection.basics,
      dedupe: true,
    ),
    _favorite,
    _ignoreAutoTag,
    EditFieldSpec(
      'parent_ids',
      EditFieldType.linkMany,
      EditSection.relations,
      target: EditEntity.tag,
    ),
    EditFieldSpec(
      'child_ids',
      EditFieldType.linkMany,
      EditSection.relations,
      target: EditEntity.tag,
    ),
    _stashIds,
    _customFields,
    EditFieldSpec('description', EditFieldType.multiline, EditSection.notes),
  ],
  EditEntity.group: <EditFieldSpec>[
    EditFieldSpec(
      'name',
      EditFieldType.text,
      EditSection.basics,
      required: true,
    ),
    EditFieldSpec('aliases', EditFieldType.text, EditSection.basics),
    EditFieldSpec('duration', EditFieldType.duration, EditSection.basics),
    _date,
    EditFieldSpec('director', EditFieldType.text, EditSection.basics),
    _rating,
    _studio,
    _tags,
    EditFieldSpec(
      'containing_groups',
      EditFieldType.groupLinks,
      EditSection.relations,
      target: EditEntity.group,
    ),
    EditFieldSpec(
      'sub_groups',
      EditFieldType.groupLinks,
      EditSection.relations,
      target: EditEntity.group,
    ),
    _urls,
    _customFields,
    EditFieldSpec('synopsis', EditFieldType.multiline, EditSection.notes),
  ],
  EditEntity.gallery: <EditFieldSpec>[
    EditFieldSpec(
      'title',
      EditFieldType.text,
      EditSection.basics,
      requiredOnCreate: true,
    ),
    _code,
    _date,
    EditFieldSpec('photographer', EditFieldType.text, EditSection.basics),
    _rating,
    _organized,
    _studio,
    _performers,
    _tags,
    EditFieldSpec(
      'scene_ids',
      EditFieldType.linkMany,
      EditSection.relations,
      target: EditEntity.scene,
    ),
    _urls,
    _customFields,
    _details,
  ],
  EditEntity.image: <EditFieldSpec>[
    EditFieldSpec('title', EditFieldType.text, EditSection.basics),
    _code,
    _date,
    EditFieldSpec('photographer', EditFieldType.text, EditSection.basics),
    _rating,
    _organized,
    _studio,
    _performers,
    _tags,
    EditFieldSpec(
      'gallery_ids',
      EditFieldType.linkMany,
      EditSection.relations,
      target: EditEntity.gallery,
    ),
    _urls,
    _customFields,
    _details,
  ],
  EditEntity.marker: <EditFieldSpec>[
    EditFieldSpec(
      'title',
      EditFieldType.text,
      EditSection.basics,
      blankWhenEmpty: true,
    ),
    EditFieldSpec(
      'seconds',
      EditFieldType.time,
      EditSection.basics,
      required: true,
    ),
    EditFieldSpec('end_seconds', EditFieldType.time, EditSection.basics),
    EditFieldSpec(
      'primary_tag_id',
      EditFieldType.linkOne,
      EditSection.tags,
      required: true,
      target: EditEntity.tag,
    ),
    _tags,
  ],
};

/// Fields of [kind]; custom fields left out when [customFields] is false
/// (the server has no custom fields, D20 capability gate). With
/// [serverKeys] (the keys of the server's [editUpdateInputType], D31) a
/// field the server's release does not have is left out too, e.g.
/// performer career dates or studio "organized" on v0.30.x.
List<EditFieldSpec> editFieldsFor(
  EditEntity kind, {
  bool customFields = true,
  Set<String>? serverKeys,
}) => <EditFieldSpec>[
  for (final EditFieldSpec f in editFieldsByKind[kind]!)
    if ((customFields || f.type != EditFieldType.customFields) &&
        (serverKeys == null || serverKeys.contains(f.key)))
      f,
];

/// Schema type name of [kind] (`SceneMarker` for markers).
String editTypeName(EditEntity kind) => switch (kind) {
  EditEntity.marker => 'SceneMarker',
  _ => '${kind.name[0].toUpperCase()}${kind.name.substring(1)}',
};

/// The update input of [kind], e.g. `StudioUpdateInput`. Every field key
/// of [editFieldsByKind] is a key of this input in the pinned schema.
String editUpdateInputType(EditEntity kind) =>
    '${editTypeName(kind)}UpdateInput';

/// Sections of [fields] in display order (only those with a field).
List<EditSection> editSectionsOf(List<EditFieldSpec> fields) => <EditSection>[
  for (final EditSection s in EditSection.values)
    if (fields.any((EditFieldSpec f) => f.section == s)) s,
];
