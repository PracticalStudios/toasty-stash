part of 'edit_repository.dart';

/// Documents and readers for one kind.
class _Ops {
  const _Ops({
    required this.find,
    required this.findName,
    required this.readFind,
    required this.update,
    required this.updateName,
    required this.updateVariables,
    required this.readUpdate,
    this.create,
    this.createName,
    this.createVariables,
    this.readCreate,
  });

  final DocumentNode find;
  final String findName;
  final EditSnapshot? Function(Map<String, dynamic> data) readFind;
  final DocumentNode update;
  final String updateName;
  final Map<String, dynamic> Function(Map<String, dynamic> input)
  updateVariables;
  final EditSnapshot Function(Map<String, dynamic> data) readUpdate;
  final DocumentNode? create;
  final String? createName;
  final Map<String, dynamic> Function(Map<String, dynamic> input)?
  createVariables;
  final EditSnapshot Function(Map<String, dynamic> data)? readCreate;
}

T _required<T>(T? value) {
  if (value == null) throw const FormatException('The server returned nothing');
  return value;
}

// ------------------------------------------------------------ mappers

Map<String, Object?> _ref(String id, String name) => <String, Object?>{
  'id': id,
  'name': name,
};

String _performerName(String name, String? disambiguation) =>
    disambiguation == null || disambiguation.trim().isEmpty
    ? name
    : '$name ($disambiguation)';

List<Map<String, Object?>> _stashIds(List<Fragment$EditStashId> ids) =>
    <Map<String, Object?>>[
      for (final Fragment$EditStashId s in ids)
        <String, Object?>{
          'endpoint': s.endpoint,
          'stash_id': s.stash_id,
          'updated_at': timeToJson(s.updated_at),
        },
    ];

Map<String, Object?> _custom(Map<String, dynamic> fields) =>
    <String, Object?>{...fields};

EditSnapshot _scene(Fragment$SceneEdit s) => EditSnapshot(
  kind: EditEntity.scene,
  id: s.id,
  name: displayTitleFrom(s.title, s.files.map((f) => f.path)),
  filePaths: <String>[for (final f in s.files) f.path],
  values: <String, Object?>{
    'title': s.title,
    'code': s.code,
    'date': s.date,
    'director': s.director,
    'urls': <String>[...s.urls],
    'rating100': s.rating100,
    'organized': s.organized,
    'details': s.details,
    'studio_id': s.studio == null ? null : _ref(s.studio!.id, s.studio!.name),
    'performer_ids': <Map<String, Object?>>[
      for (final p in s.performers)
        _ref(p.id, _performerName(p.name, p.disambiguation)),
    ],
    'tag_ids': <Map<String, Object?>>[
      for (final t in s.tags) _ref(t.id, t.name),
    ],
    'groups': <Map<String, Object?>>[
      for (final g in s.groups)
        <String, Object?>{
          'id': g.group.id,
          'name': g.group.name,
          'scene_index': g.scene_index,
        },
    ],
    'gallery_ids': <Map<String, Object?>>[
      for (final g in s.galleries)
        _ref(
          g.id,
          displayTitleFrom(g.title, <String?>[
            ...g.files.map((f) => f.basename),
            g.folder?.path,
          ]),
        ),
    ],
    'stash_ids': _stashIds(s.stash_ids),
    'custom_fields': _custom(s.custom_fields),
  },
);

EditSnapshot _performer(Fragment$PerformerEdit p) => EditSnapshot(
  kind: EditEntity.performer,
  id: p.id,
  name: _performerName(p.name, p.disambiguation),
  values: <String, Object?>{
    'name': p.name,
    'disambiguation': p.disambiguation,
    'alias_list': <String>[...p.alias_list],
    'gender': p.gender?.toJson(),
    'birthdate': p.birthdate,
    'death_date': p.death_date,
    'country': p.country,
    'ethnicity': p.ethnicity,
    'hair_color': p.hair_color,
    'eye_color': p.eye_color,
    'height_cm': p.height_cm,
    'weight': p.weight,
    'measurements': p.measurements,
    'fake_tits': p.fake_tits,
    'penis_length': p.penis_length,
    'circumcised': p.circumcised?.toJson(),
    'career_start': p.career_start,
    'career_end': p.career_end,
    'tattoos': p.tattoos,
    'piercings': p.piercings,
    'urls': <String>[...?p.urls],
    'favorite': p.favorite,
    'rating100': p.rating100,
    'ignore_auto_tag': p.ignore_auto_tag,
    'details': p.details,
    'tag_ids': <Map<String, Object?>>[
      for (final t in p.tags) _ref(t.id, t.name),
    ],
    'stash_ids': _stashIds(p.stash_ids),
    'custom_fields': _custom(p.custom_fields),
  },
);

EditSnapshot _studio(Fragment$StudioEdit s) => EditSnapshot(
  kind: EditEntity.studio,
  id: s.id,
  name: s.name,
  values: <String, Object?>{
    'name': s.name,
    'aliases': <String>[...s.aliases],
    'urls': <String>[...s.urls],
    'rating100': s.rating100,
    'favorite': s.favorite,
    'organized': s.organized,
    'ignore_auto_tag': s.ignore_auto_tag,
    'details': s.details,
    'parent_id': s.parent_studio == null
        ? null
        : _ref(s.parent_studio!.id, s.parent_studio!.name),
    'tag_ids': <Map<String, Object?>>[
      for (final t in s.tags) _ref(t.id, t.name),
    ],
    'stash_ids': _stashIds(s.stash_ids),
    'custom_fields': _custom(s.custom_fields),
  },
);

EditSnapshot _tag(Fragment$TagEdit t) => EditSnapshot(
  kind: EditEntity.tag,
  id: t.id,
  name: t.name,
  values: <String, Object?>{
    'name': t.name,
    'sort_name': t.sort_name,
    'aliases': <String>[...t.aliases],
    'description': t.description,
    'favorite': t.favorite,
    'ignore_auto_tag': t.ignore_auto_tag,
    'parent_ids': <Map<String, Object?>>[
      for (final x in t.parents) _ref(x.id, x.name),
    ],
    'child_ids': <Map<String, Object?>>[
      for (final x in t.children) _ref(x.id, x.name),
    ],
    'stash_ids': _stashIds(t.stash_ids),
    'custom_fields': _custom(t.custom_fields),
  },
);

EditSnapshot _group(Fragment$GroupEdit g) => EditSnapshot(
  kind: EditEntity.group,
  id: g.id,
  name: g.name,
  values: <String, Object?>{
    'name': g.name,
    'aliases': g.aliases,
    'duration': g.duration,
    'date': g.date,
    'rating100': g.rating100,
    'director': g.director,
    'synopsis': g.synopsis,
    'urls': <String>[...g.urls],
    'studio_id': g.studio == null ? null : _ref(g.studio!.id, g.studio!.name),
    'tag_ids': <Map<String, Object?>>[
      for (final t in g.tags) _ref(t.id, t.name),
    ],
    'containing_groups': <Map<String, Object?>>[
      for (final c in g.containing_groups)
        <String, Object?>{
          'id': c.group.id,
          'name': c.group.name,
          'description': c.description,
        },
    ],
    'sub_groups': <Map<String, Object?>>[
      for (final c in g.sub_groups)
        <String, Object?>{
          'id': c.group.id,
          'name': c.group.name,
          'description': c.description,
        },
    ],
    'custom_fields': _custom(g.custom_fields),
  },
);

EditSnapshot _gallery(Fragment$GalleryEdit g) => EditSnapshot(
  kind: EditEntity.gallery,
  id: g.id,
  name: displayTitleFrom(g.title, <String?>[
    ...g.files.map((f) => f.path),
    g.folder?.path,
  ]),
  filePaths: <String>[
    for (final f in g.files) f.path,
    if (g.files.isEmpty && g.folder != null) g.folder!.path,
  ],
  values: <String, Object?>{
    'title': g.title,
    'code': g.code,
    'date': g.date,
    'photographer': g.photographer,
    'urls': <String>[...g.urls],
    'rating100': g.rating100,
    'organized': g.organized,
    'details': g.details,
    'studio_id': g.studio == null ? null : _ref(g.studio!.id, g.studio!.name),
    'performer_ids': <Map<String, Object?>>[
      for (final p in g.performers)
        _ref(p.id, _performerName(p.name, p.disambiguation)),
    ],
    'tag_ids': <Map<String, Object?>>[
      for (final t in g.tags) _ref(t.id, t.name),
    ],
    'scene_ids': <Map<String, Object?>>[
      for (final s in g.scenes)
        _ref(s.id, displayTitleFrom(s.title, s.files.map((f) => f.basename))),
    ],
    'custom_fields': _custom(g.custom_fields),
  },
);

EditSnapshot _image(Fragment$ImageEdit i) {
  final List<String> paths = <String>[
    for (final Fragment$ImageEdit$visual_files f in i.visual_files)
      if (f is Fragment$ImageEdit$visual_files$$ImageFile)
        f.path
      else if (f is Fragment$ImageEdit$visual_files$$VideoFile)
        f.path,
  ];
  return EditSnapshot(
    kind: EditEntity.image,
    id: i.id,
    name: displayTitleFrom(i.title, paths),
    filePaths: paths,
    values: <String, Object?>{
      'title': i.title,
      'code': i.code,
      'date': i.date,
      'photographer': i.photographer,
      'urls': <String>[...i.urls],
      'rating100': i.rating100,
      'organized': i.organized,
      'details': i.details,
      'studio_id': i.studio == null
          ? null
          : _ref(i.studio!.id, i.studio!.name),
      'performer_ids': <Map<String, Object?>>[
        for (final p in i.performers)
          _ref(p.id, _performerName(p.name, p.disambiguation)),
      ],
      'tag_ids': <Map<String, Object?>>[
        for (final t in i.tags) _ref(t.id, t.name),
      ],
      'gallery_ids': <Map<String, Object?>>[
        for (final g in i.galleries)
          _ref(
            g.id,
            displayTitleFrom(g.title, <String?>[
              ...g.files.map((f) => f.basename),
              g.folder?.path,
            ]),
          ),
      ],
      'custom_fields': _custom(i.custom_fields),
    },
  );
}

EditSnapshot _marker(Fragment$MarkerEdit m) => EditSnapshot(
  kind: EditEntity.marker,
  id: m.id,
  name: m.title.trim().isEmpty ? m.primary_tag.name : m.title,
  sceneId: m.scene.id,
  sceneTitle: displayTitleFrom(m.scene.title, m.scene.files.map((f) => f.basename)),
  sceneDurationSeconds: m.scene.files.isEmpty
      ? null
      : m.scene.files.first.duration,
  values: <String, Object?>{
    'title': m.title,
    'seconds': m.seconds,
    'end_seconds': m.end_seconds,
    'primary_tag_id': _ref(m.primary_tag.id, m.primary_tag.name),
    'tag_ids': <Map<String, Object?>>[
      for (final t in m.tags) _ref(t.id, t.name),
    ],
  },
);
