import 'dart:convert';

import '../domain/criterion.dart';
import '../domain/criterion_modifier.dart';
import '../domain/criterion_registry.dart';
import '../domain/filter_entity.dart';
import '../domain/object_filter.dart';
import '../model/browse_kind.dart';

/// How a criterion is edited in the Browse filter panel.
enum CriterionEditorType {
  text,
  number,
  rating,
  duration,
  date,
  boolean,
  flag,
  ids,
  resolution,
  gender,
  orientation,
}

/// A criterion the Browse filter panel offers for one kind.
class CuratedCriterion {
  const CuratedCriterion(this.spec, this.editor);

  final CriterionSpec spec;
  final CriterionEditorType editor;

  String get id => spec.id;
}

/// The most-used criteria per kind (FEATURE-PARITY-MATRIX C7 scope for
/// P2.1; the full builder over every registry field is P2.2). Ids are
/// checked against the pinned-schema registry; an id the registry does not
/// know is dropped.
const Map<BrowseKind, List<String>> _curatedIds = <BrowseKind, List<String>>{
  BrowseKind.scene: <String>[
    'title',
    'rating100',
    'organized',
    'has_markers',
    'resolution',
    'duration',
    'tags',
    'performers',
    'studios',
    'groups',
    'date',
    'play_count',
    'o_counter',
    'interactive',
    'performer_favorite',
  ],
  BrowseKind.image: <String>[
    'title',
    'rating100',
    'organized',
    'o_counter',
    'resolution',
    'orientation',
    'tags',
    'performers',
    'studios',
    'galleries',
    'date',
  ],
  BrowseKind.gallery: <String>[
    'title',
    'rating100',
    'organized',
    'has_chapters',
    'image_count',
    'average_resolution',
    'tags',
    'performers',
    'studios',
    'date',
  ],
  BrowseKind.performer: <String>[
    'name',
    'filter_favorites',
    'rating100',
    'gender',
    'tags',
    'studios',
    'scene_count',
    'age',
    'country',
  ],
  BrowseKind.studio: <String>[
    'name',
    'favorite',
    'rating100',
    'tags',
    'parents',
    'scene_count',
    'child_count',
  ],
  BrowseKind.tag: <String>[
    'name',
    'favorite',
    'scene_count',
    'parents',
    'children',
    'child_count',
  ],
  BrowseKind.group: <String>[
    'name',
    'rating100',
    'studios',
    'tags',
    'performers',
    'scene_count',
    'date',
    'duration',
  ],
  BrowseKind.marker: <String>[
    'tags',
    'scene_tags',
    'performers',
    'scenes',
    'duration',
    'created_at',
  ],
};

/// Editor for a registry field, or null when the panel cannot edit it.
CriterionEditorType? editorFor(CriterionSpec spec) {
  if (spec.id == 'rating100') return CriterionEditorType.rating;
  if (spec.id == 'duration') return CriterionEditorType.duration;
  return switch (spec.kind) {
    CriterionKind.string => CriterionEditorType.text,
    CriterionKind.integer || CriterionKind.float => CriterionEditorType.number,
    CriterionKind.date || CriterionKind.timestamp => CriterionEditorType.date,
    CriterionKind.boolean => CriterionEditorType.boolean,
    CriterionKind.stringFlag => CriterionEditorType.flag,
    CriterionKind.multiId ||
    CriterionKind.hierarchicalMultiId => CriterionEditorType.ids,
    CriterionKind.resolution => CriterionEditorType.resolution,
    CriterionKind.gender => CriterionEditorType.gender,
    CriterionKind.orientation => CriterionEditorType.orientation,
    _ => null,
  };
}

/// Curated criteria of [kind], in panel order.
List<CuratedCriterion> curatedCriteria(BrowseKind kind) => <CuratedCriterion>[
  for (final String id in _curatedIds[kind]!)
    if (CriterionRegistry.lookup(kind.entity, id) case final CriterionSpec s)
      if (editorFor(s) case final CriterionEditorType e) CuratedCriterion(s, e),
];

/// The curated entry for criterion [id] of [kind], if any.
CuratedCriterion? curatedFor(BrowseKind kind, String id) {
  for (final CuratedCriterion c in curatedCriteria(kind)) {
    if (c.id == id) return c;
  }
  return null;
}

/// Whether an applied criterion can be opened in an editor: it is known to
/// the registry, supported, and of an editable shape.
CuratedCriterion? editableFor(BrowseKind kind, Criterion c) {
  if (!c.isSupported) return null;
  final CriterionSpec? spec = CriterionRegistry.lookup(kind.entity, c.id);
  if (spec == null) return null;
  final CriterionEditorType? e = editorFor(spec);
  if (e == null) return null;
  return CuratedCriterion(spec, e);
}

/// "Favorites" criterion of [kind], or null when the kind has none.
Criterion? favoriteCriterion(BrowseKind kind) => switch (kind) {
  BrowseKind.performer => const BooleanCriterion(
    id: 'filter_favorites',
    value: true,
  ),
  BrowseKind.studio ||
  BrowseKind.tag => const BooleanCriterion(id: 'favorite', value: true),
  _ => null,
};

/// Quick chips per kind (prototype `quickChips` in js/filters.js).
enum QuickChipId {
  unorganized,
  hasMarkers,
  uhd,
  resumable,
  unplayed,
  oCount,
  favorites,
  hasScenes,
  hasChapters,
}

class QuickChip {
  const QuickChip(this.id, this.criterion);

  final QuickChipId id;
  final Criterion criterion;

  /// On when the filter holds exactly this criterion.
  bool isOn(ObjectFilter filter) {
    final Criterion? c = filter[criterion.id];
    return c != null && _same(c, criterion);
  }

  /// Adds the criterion, or removes it when already on.
  ObjectFilter toggle(ObjectFilter filter) => isOn(filter)
      ? filter.without(criterion.id)
      : filter.withCriterion(criterion);

  static bool _same(Criterion a, Criterion b) =>
      jsonEncode(a.toSavedJson()) == jsonEncode(b.toSavedJson());
}

const Criterion _unorganized = BooleanCriterion(id: 'organized', value: false);
const Criterion _oCount = NumberCriterion(
  id: 'o_counter',
  isFloat: false,
  modifier: CriterionModifier.greaterThan,
  value: 0,
);

List<QuickChip> quickChips(BrowseKind kind) => switch (kind) {
  BrowseKind.scene => const <QuickChip>[
    QuickChip(QuickChipId.unorganized, _unorganized),
    QuickChip(
      QuickChipId.hasMarkers,
      StringValueCriterion(id: 'has_markers', value: 'true'),
    ),
    // Shorter side above 1440p's range = 1920 and up (the prototype's "4K"
    // label threshold).
    QuickChip(
      QuickChipId.uhd,
      ResolutionCriterion(
        id: 'resolution',
        modifier: CriterionModifier.greaterThan,
        label: '1440p',
        value: 'QUAD_HD',
      ),
    ),
    QuickChip(
      QuickChipId.resumable,
      NumberCriterion(
        id: 'resume_time',
        isFloat: false,
        modifier: CriterionModifier.greaterThan,
        value: 0,
      ),
    ),
    QuickChip(
      QuickChipId.unplayed,
      NumberCriterion(
        id: 'play_count',
        isFloat: false,
        modifier: CriterionModifier.equals,
        value: 0,
      ),
    ),
    QuickChip(QuickChipId.oCount, _oCount),
  ],
  BrowseKind.performer => const <QuickChip>[
    QuickChip(
      QuickChipId.favorites,
      BooleanCriterion(id: 'filter_favorites', value: true),
    ),
    QuickChip(
      QuickChipId.hasScenes,
      NumberCriterion(
        id: 'scene_count',
        isFloat: false,
        modifier: CriterionModifier.greaterThan,
        value: 0,
      ),
    ),
  ],
  BrowseKind.gallery => const <QuickChip>[
    QuickChip(QuickChipId.unorganized, _unorganized),
    QuickChip(
      QuickChipId.hasChapters,
      StringValueCriterion(id: 'has_chapters', value: 'true'),
    ),
  ],
  BrowseKind.image => const <QuickChip>[
    QuickChip(QuickChipId.unorganized, _unorganized),
    QuickChip(QuickChipId.oCount, _oCount),
  ],
  BrowseKind.studio || BrowseKind.tag => const <QuickChip>[
    QuickChip(
      QuickChipId.favorites,
      BooleanCriterion(id: 'favorite', value: true),
    ),
  ],
  BrowseKind.group || BrowseKind.marker => const <QuickChip>[],
};

/// Resolution choices in the editor: `ResolutionEnum` value and the label
/// the web UI writes into saved filters.
const List<(String, String)> resolutionChoices = <(String, String)>[
  ('VERY_LOW', '144p'),
  ('LOW', '240p'),
  ('R360P', '360p'),
  ('STANDARD', '480p'),
  ('WEB_HD', '540p'),
  ('STANDARD_HD', '720p'),
  ('FULL_HD', '1080p'),
  ('QUAD_HD', '1440p'),
  ('VR_HD', '1920p'),
  ('FOUR_K', '4k'),
  ('FIVE_K', '5k'),
  ('SIX_K', '6k'),
  ('SEVEN_K', '7k'),
  ('EIGHT_K', '8k'),
  ('HUGE', 'Huge'),
];

/// Gender choices: `GenderEnum` value and saved label.
const List<(String, String)> genderChoices = <(String, String)>[
  ('MALE', 'Male'),
  ('FEMALE', 'Female'),
  ('TRANSGENDER_MALE', 'Transgender Male'),
  ('TRANSGENDER_FEMALE', 'Transgender Female'),
  ('INTERSEX', 'Intersex'),
  ('NON_BINARY', 'Non-Binary'),
];

/// Orientation choices: `OrientationEnum` value and saved label.
const List<(String, String)> orientationChoices = <(String, String)>[
  ('LANDSCAPE', 'Landscape'),
  ('PORTRAIT', 'Portrait'),
  ('SQUARE', 'Square'),
];

/// Target entity of an id criterion (tags, performers, ...).
FilterEntity? idTarget(CriterionSpec spec) => spec.targetEntity;
