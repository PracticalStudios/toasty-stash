import 'criterion_modifier.dart';
import 'filter_entity.dart';

/// What shape of value a criterion carries. One kind per schema input type,
/// plus two special cases for plain `String` fields.
enum CriterionKind {
  /// StringCriterionInput.
  string,

  /// IntCriterionInput.
  integer,

  /// FloatCriterionInput.
  float,

  /// DateCriterionInput.
  date,

  /// TimestampCriterionInput.
  timestamp,

  /// Plain `Boolean` field.
  boolean,

  /// Plain `String` field holding "true"/"false" (has_markers, has_chapters).
  stringFlag,

  /// Plain `String` field naming a missing property (is_missing).
  isMissing,

  /// MultiCriterionInput (list of ids, optional excludes).
  multiId,

  /// HierarchicalMultiCriterionInput (ids, excludes and a depth).
  hierarchicalMultiId,

  /// ResolutionCriterionInput.
  resolution,

  /// OrientationCriterionInput.
  orientation,

  /// GenderCriterionInput.
  gender,

  /// CircumcisionCriterionInput.
  circumcision,

  /// DuplicationCriterionInput (scenes).
  duplication,

  /// FileDuplicationCriterionInput (files).
  fileDuplication,

  /// PhashDistanceCriterionInput.
  phashDistance,

  /// StashIDCriterionInput (deprecated single stash id).
  stashId,

  /// StashIDsCriterionInput.
  stashIds,

  /// `[CustomFieldCriterionInput!]`.
  customFields,

  /// `[FingerprintFilterInput!]` (file hash lookups).
  fingerprints,

  /// A nested filter input of another type (`*_filter`, file inputs).
  subFilter,
}

/// The six UI groups used by the prototype filter builder
/// (prototype/js/filters.js `GROUPS`).
enum CriterionGroup {
  common('Common'),
  peopleAndTags('People & tags'),
  mediaAndQuality('Media & quality'),
  fileAndPath('File & path'),
  datesAndCounts('Dates & counts'),
  duplicatesAndTools('Duplicates & tools');

  const CriterionGroup(this.label);

  final String label;
}

/// One filterable field of a filter input type.
class CriterionSpec {
  const CriterionSpec({
    required this.id,
    required this.entity,
    required this.graphqlType,
    required this.kind,
    required this.allowedModifiers,
    required this.group,
    this.targetEntity,
    this.nestedEntity,
    this.deprecated = false,
  });

  /// Field name in the filter input and in saved-filter JSON.
  final String id;

  /// The filter this field belongs to.
  final FilterEntity entity;

  /// The schema type of the field, e.g. `HierarchicalMultiCriterionInput`.
  final String graphqlType;

  final CriterionKind kind;

  /// Modifiers the UI may offer for this field.
  final List<CriterionModifier> allowedModifiers;

  final CriterionGroup group;

  /// For id-list kinds: which entity the ids refer to.
  final FilterEntity? targetEntity;

  /// For [CriterionKind.subFilter]: the nested filter's entity.
  final FilterEntity? nestedEntity;

  /// Marked `@deprecated` in the pinned schema.
  final bool deprecated;

  /// Whether the id list carries a depth (hierarchical ids).
  bool get hasDepth => kind == CriterionKind.hierarchicalMultiId;

  /// Whether this nested sub-filter itself supports AND / OR / NOT.
  bool get nestedSupportsLogicalOperators =>
      nestedEntity?.supportsLogicalOperators ?? false;

  @override
  String toString() => 'CriterionSpec(${entity.name}.$id: $kind)';
}

/// Registry of every field of every filter input type in the pinned Stash
/// v0.31.1 schema (graphql/schema/types/filters.graphql). AND/OR/NOT are not
/// listed here; see [FilterEntity.supportsLogicalOperators].
abstract final class CriterionRegistry {
  static final Map<FilterEntity, List<CriterionSpec>> _specs = {
    for (final e in FilterEntity.values)
      e: [for (final raw in _schemaFields[e]!) _build(e, raw)],
  };

  static final Map<FilterEntity, Map<String, CriterionSpec>> _byId = {
    for (final e in FilterEntity.values)
      e: {for (final s in _specs[e]!) s.id: s},
  };

  /// All fields of [entity], in schema order.
  static List<CriterionSpec> forEntity(FilterEntity entity) =>
      List.unmodifiable(_specs[entity]!);

  /// The field [id] of [entity], or null when the schema has no such field.
  static CriterionSpec? lookup(FilterEntity entity, String id) =>
      _byId[entity]![id];

  /// Fields of [entity] shown under [group].
  static List<CriterionSpec> inGroup(
    FilterEntity entity,
    CriterionGroup group,
  ) => _specs[entity]!.where((s) => s.group == group).toList();

  static CriterionSpec _build(FilterEntity entity, String raw) {
    final deprecated = raw.endsWith('@');
    final body = deprecated ? raw.substring(0, raw.length - 1) : raw;
    final colon = body.indexOf(':');
    final id = body.substring(0, colon);
    final type = body.substring(colon + 1);
    final kind = _kindFor(id, type);
    return CriterionSpec(
      id: id,
      entity: entity,
      graphqlType: type,
      kind: kind,
      allowedModifiers: _modifiersFor(id, kind),
      group: _groupFor(entity, id, kind),
      targetEntity: _targetFor(entity, id, kind),
      nestedEntity: kind == CriterionKind.subFilter
          ? FilterEntity.fromInputType(type)
          : null,
      deprecated: deprecated,
    );
  }

  static CriterionKind _kindFor(String id, String type) => switch (type) {
    'StringCriterionInput' => CriterionKind.string,
    'IntCriterionInput' => CriterionKind.integer,
    'FloatCriterionInput' => CriterionKind.float,
    'DateCriterionInput' => CriterionKind.date,
    'TimestampCriterionInput' => CriterionKind.timestamp,
    'Boolean' => CriterionKind.boolean,
    'String' =>
      id == 'is_missing' ? CriterionKind.isMissing : CriterionKind.stringFlag,
    'MultiCriterionInput' => CriterionKind.multiId,
    'HierarchicalMultiCriterionInput' => CriterionKind.hierarchicalMultiId,
    'ResolutionCriterionInput' => CriterionKind.resolution,
    'OrientationCriterionInput' => CriterionKind.orientation,
    'GenderCriterionInput' => CriterionKind.gender,
    'CircumcisionCriterionInput' => CriterionKind.circumcision,
    'DuplicationCriterionInput' => CriterionKind.duplication,
    'FileDuplicationCriterionInput' => CriterionKind.fileDuplication,
    'PhashDistanceCriterionInput' => CriterionKind.phashDistance,
    'StashIDCriterionInput' => CriterionKind.stashId,
    'StashIDsCriterionInput' => CriterionKind.stashIds,
    '[CustomFieldCriterionInput!]' => CriterionKind.customFields,
    '[FingerprintFilterInput!]' => CriterionKind.fingerprints,
    _ when FilterEntity.fromInputType(type) != null => CriterionKind.subFilter,
    _ => throw StateError('Unmapped schema type $type for $id'),
  };

  static List<CriterionModifier> _modifiersFor(
    String id,
    CriterionKind kind,
  ) => switch (kind) {
    CriterionKind.string => ModifierSets.string,
    CriterionKind.integer ||
    CriterionKind.float ||
    CriterionKind.date ||
    CriterionKind.timestamp => ModifierSets.range,
    CriterionKind.boolean || CriterionKind.stringFlag => ModifierSets.boolean,
    CriterionKind.isMissing => ModifierSets.isMissing,
    CriterionKind.multiId || CriterionKind.hierarchicalMultiId =>
      (id == 'studios' || id == 'parents' && kind == CriterionKind.multiId)
          ? ModifierSets.singleRelation
          : ModifierSets.multi,
    CriterionKind.resolution => ModifierSets.resolution,
    CriterionKind.gender || CriterionKind.circumcision => ModifierSets.enumList,
    CriterionKind.stashId || CriterionKind.stashIds => ModifierSets.stashId,
    CriterionKind.phashDistance => ModifierSets.phashDistance,
    CriterionKind.customFields => ModifierSets.customField,
    CriterionKind.orientation ||
    CriterionKind.duplication ||
    CriterionKind.fileDuplication ||
    CriterionKind.fingerprints ||
    CriterionKind.subFilter => ModifierSets.none,
  };

  static FilterEntity? _targetFor(
    FilterEntity entity,
    String id,
    CriterionKind kind,
  ) {
    if (kind != CriterionKind.multiId &&
        kind != CriterionKind.hierarchicalMultiId) {
      return null;
    }
    return switch (id) {
      'tags' || 'performer_tags' || 'scene_tags' => FilterEntity.tag,
      'performers' => FilterEntity.performer,
      'studios' => FilterEntity.studio,
      'groups' ||
      'movies' ||
      'containing_groups' ||
      'sub_groups' => FilterEntity.group,
      'galleries' => FilterEntity.gallery,
      'scenes' => FilterEntity.scene,
      'parent_folder' => FilterEntity.folder,
      'zip_file' => FilterEntity.file,
      'parents' || 'children' => entity,
      _ => null,
    };
  }

  static CriterionGroup _groupFor(
    FilterEntity entity,
    String id,
    CriterionKind kind,
  ) {
    final override = _groupOverrides[entity]?[id];
    if (override != null) return override;
    final fixed = _defaultGroups[id];
    if (fixed != null) return fixed;
    if (kind == CriterionKind.subFilter) return CriterionGroup.peopleAndTags;
    if (kind == CriterionKind.customFields) return CriterionGroup.common;
    if (id.endsWith('_count')) return CriterionGroup.datesAndCounts;
    return switch (kind) {
      CriterionKind.date ||
      CriterionKind.timestamp => CriterionGroup.datesAndCounts,
      CriterionKind.multiId ||
      CriterionKind.hierarchicalMultiId => CriterionGroup.peopleAndTags,
      _ => CriterionGroup.common,
    };
  }

  static const _c = CriterionGroup.common;
  static const _p = CriterionGroup.peopleAndTags;
  static const _m = CriterionGroup.mediaAndQuality;
  static const _f = CriterionGroup.fileAndPath;
  static const _d = CriterionGroup.datesAndCounts;
  static const _t = CriterionGroup.duplicatesAndTools;

  /// Group per field id, following prototype/js/filters.js.
  static const Map<String, CriterionGroup> _defaultGroups = {
    'id': _c,
    'title': _c,
    'name': _c,
    'code': _c,
    'details': _c,
    'director': _c,
    'synopsis': _c,
    'photographer': _c,
    'disambiguation': _c,
    'aliases': _c,
    'sort_name': _c,
    'description': _c,
    'rating100': _c,
    'organized': _c,
    'favorite': _c,
    'filter_favorites': _c,
    'has_markers': _c,
    'gender': _c,
    'is_missing': _t,
    'path': _f,
    'basename': _f,
    'dir': _f,
    'file_count': _f,
    'oshash': _f,
    'checksum': _f,
    'url': _f,
    'parent_folder': _f,
    'zip_file': _f,
    'is_zip': _f,
    'mod_time': _f,
    'files_filter': _f,
    'folders_filter': _f,
    'video_file_filter': _f,
    'image_file_filter': _f,
    'resolution': _m,
    'average_resolution': _m,
    'orientation': _m,
    'framerate': _m,
    'bitrate': _m,
    'format': _m,
    'video_codec': _m,
    'audio_codec': _m,
    'duration': _m,
    'resume_time': _m,
    'interactive': _m,
    'interactive_speed': _m,
    'captions': _m,
    'has_chapters': _m,
    'play_count': _d,
    'play_duration': _d,
    'last_played_at': _d,
    'o_counter': _d,
    'date': _d,
    'production_date': _d,
    'created_at': _d,
    'updated_at': _d,
    'birthdate': _d,
    'death_date': _d,
    'birth_year': _d,
    'death_year': _d,
    'age': _d,
    'career_length': _d,
    'career_start': _d,
    'career_end': _d,
    'scene_date': _d,
    'scene_created_at': _d,
    'scene_updated_at': _d,
    'tags': _p,
    'tag_count': _p,
    'performer_tags': _p,
    'scene_tags': _p,
    'performers': _p,
    'performer_count': _p,
    'performer_age': _p,
    'performer_favorite': _p,
    'studios': _p,
    'groups': _p,
    'movies': _p,
    'galleries': _p,
    'scenes': _p,
    'parents': _p,
    'children': _p,
    'containing_groups': _p,
    'sub_groups': _p,
    'country': _p,
    'ethnicity': _p,
    'hair_color': _p,
    'eye_color': _p,
    'height_cm': _p,
    'weight': _p,
    'penis_length': _p,
    'measurements': _p,
    'fake_tits': _p,
    'tattoos': _p,
    'piercings': _p,
    'circumcised': _p,
    'stash_id_count': _t,
    'stash_id_endpoint': _t,
    'stash_ids_endpoint': _t,
    'phash': _t,
    'phash_distance': _t,
    'duplicated': _t,
    'hashes': _t,
    'ignore_auto_tag': _t,
  };

  /// Per-entity placements that differ from the default in the prototype.
  static const Map<FilterEntity, Map<String, CriterionGroup>> _groupOverrides =
      {
        FilterEntity.image: {'o_counter': _c},
        FilterEntity.gallery: {'image_count': _m},
        FilterEntity.tag: {'parent_count': _p, 'child_count': _p},
      };

  /// Fields added by releases after the pinned schema. A server without one
  /// is not offered it, and the schema compat link never sends it there.
  static const Set<String> newerFields = {'production_date'};

  /// Every field of every filter input, copied from the pinned schema as
  /// `name:Type`. A trailing `@` marks `@deprecated` fields.
  static const Map<FilterEntity, List<String>> _schemaFields = {
    FilterEntity.performer: [
      'name:StringCriterionInput',
      'disambiguation:StringCriterionInput',
      'details:StringCriterionInput',
      'filter_favorites:Boolean',
      'birth_year:IntCriterionInput',
      'age:IntCriterionInput',
      'ethnicity:StringCriterionInput',
      'country:StringCriterionInput',
      'eye_color:StringCriterionInput',
      'height_cm:IntCriterionInput',
      'measurements:StringCriterionInput',
      'fake_tits:StringCriterionInput',
      'penis_length:FloatCriterionInput',
      'circumcised:CircumcisionCriterionInput',
      'career_length:StringCriterionInput@',
      'career_start:DateCriterionInput',
      'career_end:DateCriterionInput',
      'tattoos:StringCriterionInput',
      'piercings:StringCriterionInput',
      'aliases:StringCriterionInput',
      'gender:GenderCriterionInput',
      'is_missing:String',
      'tags:HierarchicalMultiCriterionInput',
      'tag_count:IntCriterionInput',
      'scene_count:IntCriterionInput',
      'marker_count:IntCriterionInput',
      'image_count:IntCriterionInput',
      'gallery_count:IntCriterionInput',
      'play_count:IntCriterionInput',
      'o_counter:IntCriterionInput',
      'stash_id_endpoint:StashIDCriterionInput@',
      'stash_ids_endpoint:StashIDsCriterionInput',
      'rating100:IntCriterionInput',
      'url:StringCriterionInput',
      'hair_color:StringCriterionInput',
      'weight:IntCriterionInput',
      'death_year:IntCriterionInput',
      'studios:HierarchicalMultiCriterionInput',
      'groups:HierarchicalMultiCriterionInput',
      'performers:MultiCriterionInput',
      'ignore_auto_tag:Boolean',
      'birthdate:DateCriterionInput',
      'death_date:DateCriterionInput',
      'scenes_filter:SceneFilterType',
      'images_filter:ImageFilterType',
      'galleries_filter:GalleryFilterType',
      'tags_filter:TagFilterType',
      'markers_filter:SceneMarkerFilterType',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.sceneMarker: [
      'tags:HierarchicalMultiCriterionInput',
      'scene_tags:HierarchicalMultiCriterionInput',
      'performers:MultiCriterionInput',
      'scenes:MultiCriterionInput',
      'duration:FloatCriterionInput',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'scene_date:DateCriterionInput',
      'scene_created_at:TimestampCriterionInput',
      'scene_updated_at:TimestampCriterionInput',
      'scene_filter:SceneFilterType',
    ],
    FilterEntity.scene: [
      'id:IntCriterionInput',
      'title:StringCriterionInput',
      'code:StringCriterionInput',
      'details:StringCriterionInput',
      'director:StringCriterionInput',
      'oshash:StringCriterionInput',
      'checksum:StringCriterionInput',
      'phash:StringCriterionInput@',
      'phash_distance:PhashDistanceCriterionInput',
      'path:StringCriterionInput',
      'file_count:IntCriterionInput',
      'rating100:IntCriterionInput',
      'organized:Boolean',
      'o_counter:IntCriterionInput',
      'duplicated:DuplicationCriterionInput',
      'resolution:ResolutionCriterionInput',
      'orientation:OrientationCriterionInput',
      'framerate:IntCriterionInput',
      'bitrate:IntCriterionInput',
      'video_codec:StringCriterionInput',
      'audio_codec:StringCriterionInput',
      'duration:IntCriterionInput',
      'has_markers:String',
      'is_missing:String',
      'studios:HierarchicalMultiCriterionInput',
      'movies:MultiCriterionInput@',
      'groups:HierarchicalMultiCriterionInput',
      'galleries:MultiCriterionInput',
      'tags:HierarchicalMultiCriterionInput',
      'tag_count:IntCriterionInput',
      'performer_tags:HierarchicalMultiCriterionInput',
      'performer_favorite:Boolean',
      'performer_age:IntCriterionInput',
      'performers:MultiCriterionInput',
      'performer_count:IntCriterionInput',
      'stash_id_endpoint:StashIDCriterionInput@',
      'stash_ids_endpoint:StashIDsCriterionInput',
      'stash_id_count:IntCriterionInput',
      'url:StringCriterionInput',
      'interactive:Boolean',
      'interactive_speed:IntCriterionInput',
      'captions:StringCriterionInput',
      'resume_time:IntCriterionInput',
      'play_count:IntCriterionInput',
      'play_duration:IntCriterionInput',
      'last_played_at:TimestampCriterionInput',
      'date:DateCriterionInput',
      // Stash 0.32 (newer than the pinned schema; see [newerFields]).
      'production_date:DateCriterionInput',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'galleries_filter:GalleryFilterType',
      'performers_filter:PerformerFilterType',
      'studios_filter:StudioFilterType',
      'tags_filter:TagFilterType',
      'movies_filter:MovieFilterType@',
      'groups_filter:GroupFilterType',
      'markers_filter:SceneMarkerFilterType',
      'files_filter:FileFilterType',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.movie: [
      'name:StringCriterionInput',
      'director:StringCriterionInput',
      'synopsis:StringCriterionInput',
      'duration:IntCriterionInput',
      'rating100:IntCriterionInput',
      'studios:HierarchicalMultiCriterionInput',
      'is_missing:String',
      'url:StringCriterionInput',
      'performers:MultiCriterionInput',
      'tags:HierarchicalMultiCriterionInput',
      'tag_count:IntCriterionInput',
      'date:DateCriterionInput',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'scenes_filter:SceneFilterType',
      'studios_filter:StudioFilterType',
    ],
    FilterEntity.group: [
      'name:StringCriterionInput',
      'director:StringCriterionInput',
      'synopsis:StringCriterionInput',
      'duration:IntCriterionInput',
      'rating100:IntCriterionInput',
      'studios:HierarchicalMultiCriterionInput',
      'is_missing:String',
      'url:StringCriterionInput',
      'performers:MultiCriterionInput',
      'tags:HierarchicalMultiCriterionInput',
      'tag_count:IntCriterionInput',
      'date:DateCriterionInput',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'o_counter:IntCriterionInput',
      'containing_groups:HierarchicalMultiCriterionInput',
      'sub_groups:HierarchicalMultiCriterionInput',
      'containing_group_count:IntCriterionInput',
      'sub_group_count:IntCriterionInput',
      'scene_count:IntCriterionInput',
      'scenes_filter:SceneFilterType',
      'studios_filter:StudioFilterType',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.studio: [
      'name:StringCriterionInput',
      'details:StringCriterionInput',
      'parents:MultiCriterionInput',
      'stash_id_endpoint:StashIDCriterionInput@',
      'stash_ids_endpoint:StashIDsCriterionInput',
      'tags:HierarchicalMultiCriterionInput',
      'is_missing:String',
      'rating100:IntCriterionInput',
      'favorite:Boolean',
      'scene_count:IntCriterionInput',
      'image_count:IntCriterionInput',
      'gallery_count:IntCriterionInput',
      'group_count:IntCriterionInput',
      'tag_count:IntCriterionInput',
      'url:StringCriterionInput',
      'aliases:StringCriterionInput',
      'child_count:IntCriterionInput',
      'ignore_auto_tag:Boolean',
      'organized:Boolean',
      'scenes_filter:SceneFilterType',
      'images_filter:ImageFilterType',
      'galleries_filter:GalleryFilterType',
      'groups_filter:GroupFilterType',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.gallery: [
      'id:IntCriterionInput',
      'title:StringCriterionInput',
      'details:StringCriterionInput',
      'checksum:StringCriterionInput',
      'path:StringCriterionInput',
      'file_count:IntCriterionInput',
      'is_missing:String',
      'is_zip:Boolean',
      'rating100:IntCriterionInput',
      'organized:Boolean',
      'average_resolution:ResolutionCriterionInput',
      'has_chapters:String',
      'scenes:MultiCriterionInput',
      'studios:HierarchicalMultiCriterionInput',
      'tags:HierarchicalMultiCriterionInput',
      'tag_count:IntCriterionInput',
      'performer_tags:HierarchicalMultiCriterionInput',
      'performers:MultiCriterionInput',
      'performer_count:IntCriterionInput',
      'performer_favorite:Boolean',
      'performer_age:IntCriterionInput',
      'image_count:IntCriterionInput',
      'url:StringCriterionInput',
      'date:DateCriterionInput',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'code:StringCriterionInput',
      'photographer:StringCriterionInput',
      'scenes_filter:SceneFilterType',
      'images_filter:ImageFilterType',
      'performers_filter:PerformerFilterType',
      'studios_filter:StudioFilterType',
      'tags_filter:TagFilterType',
      'files_filter:FileFilterType',
      'folders_filter:FolderFilterType',
      'parent_folder:HierarchicalMultiCriterionInput',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.tag: [
      'name:StringCriterionInput',
      'sort_name:StringCriterionInput',
      'aliases:StringCriterionInput',
      'favorite:Boolean',
      'description:StringCriterionInput',
      'is_missing:String',
      'scene_count:IntCriterionInput',
      'image_count:IntCriterionInput',
      'gallery_count:IntCriterionInput',
      'performer_count:IntCriterionInput',
      'studio_count:IntCriterionInput',
      'movie_count:IntCriterionInput',
      'group_count:IntCriterionInput',
      'marker_count:IntCriterionInput',
      'parents:HierarchicalMultiCriterionInput',
      'children:HierarchicalMultiCriterionInput',
      'parent_count:IntCriterionInput',
      'child_count:IntCriterionInput',
      'ignore_auto_tag:Boolean',
      'stash_id_endpoint:StashIDCriterionInput@',
      'stash_ids_endpoint:StashIDsCriterionInput',
      'scenes_filter:SceneFilterType',
      'images_filter:ImageFilterType',
      'galleries_filter:GalleryFilterType',
      'groups_filter:GroupFilterType',
      'performers_filter:PerformerFilterType',
      'studios_filter:StudioFilterType',
      'markers_filter:SceneMarkerFilterType',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.image: [
      'title:StringCriterionInput',
      'details:StringCriterionInput',
      'id:IntCriterionInput',
      'checksum:StringCriterionInput',
      'phash_distance:PhashDistanceCriterionInput',
      'path:StringCriterionInput',
      'file_count:IntCriterionInput',
      'rating100:IntCriterionInput',
      'date:DateCriterionInput',
      'url:StringCriterionInput',
      'organized:Boolean',
      'o_counter:IntCriterionInput',
      'resolution:ResolutionCriterionInput',
      'orientation:OrientationCriterionInput',
      'is_missing:String',
      'studios:HierarchicalMultiCriterionInput',
      'tags:HierarchicalMultiCriterionInput',
      'tag_count:IntCriterionInput',
      'performer_tags:HierarchicalMultiCriterionInput',
      'performers:MultiCriterionInput',
      'performer_count:IntCriterionInput',
      'performer_favorite:Boolean',
      'performer_age:IntCriterionInput',
      'galleries:MultiCriterionInput',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
      'code:StringCriterionInput',
      'photographer:StringCriterionInput',
      'galleries_filter:GalleryFilterType',
      'performers_filter:PerformerFilterType',
      'studios_filter:StudioFilterType',
      'tags_filter:TagFilterType',
      'files_filter:FileFilterType',
      'custom_fields:[CustomFieldCriterionInput!]',
    ],
    FilterEntity.file: [
      'path:StringCriterionInput',
      'basename:StringCriterionInput',
      'dir:StringCriterionInput',
      'parent_folder:HierarchicalMultiCriterionInput',
      'zip_file:MultiCriterionInput',
      'mod_time:TimestampCriterionInput',
      'duplicated:FileDuplicationCriterionInput',
      'hashes:[FingerprintFilterInput!]',
      'video_file_filter:VideoFileFilterInput',
      'image_file_filter:ImageFileFilterInput',
      'scene_count:IntCriterionInput',
      'image_count:IntCriterionInput',
      'gallery_count:IntCriterionInput',
      'scenes_filter:SceneFilterType',
      'images_filter:ImageFilterType',
      'galleries_filter:GalleryFilterType',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
    ],
    FilterEntity.folder: [
      'path:StringCriterionInput',
      'basename:StringCriterionInput',
      'parent_folder:HierarchicalMultiCriterionInput',
      'zip_file:MultiCriterionInput',
      'mod_time:TimestampCriterionInput',
      'gallery_count:IntCriterionInput',
      'files_filter:FileFilterType',
      'galleries_filter:GalleryFilterType',
      'created_at:TimestampCriterionInput',
      'updated_at:TimestampCriterionInput',
    ],
    FilterEntity.videoFile: [
      'resolution:ResolutionCriterionInput',
      'orientation:OrientationCriterionInput',
      'framerate:IntCriterionInput',
      'bitrate:IntCriterionInput',
      'format:StringCriterionInput',
      'video_codec:StringCriterionInput',
      'audio_codec:StringCriterionInput',
      'duration:IntCriterionInput',
      'captions:StringCriterionInput',
      'interactive:Boolean',
      'interactive_speed:IntCriterionInput',
    ],
    FilterEntity.imageFile: [
      'format:StringCriterionInput',
      'resolution:ResolutionCriterionInput',
      'orientation:OrientationCriterionInput',
    ],
  };
}
