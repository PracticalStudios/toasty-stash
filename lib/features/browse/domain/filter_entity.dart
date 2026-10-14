/// Which filter input type a filter (or nested sub-filter) targets.
///
/// The first eight are the browseable entities. The rest only appear nested
/// inside another filter (for example `files_filter`, `folders_filter`,
/// the deprecated `movies_filter`, and the video/image file inputs).
enum FilterEntity {
  scene('SceneFilterType', FilterMode.scenes),
  gallery('GalleryFilterType', FilterMode.galleries),
  image('ImageFilterType', FilterMode.images),
  performer('PerformerFilterType', FilterMode.performers),
  studio('StudioFilterType', FilterMode.studios),
  tag('TagFilterType', FilterMode.tags),
  group('GroupFilterType', FilterMode.groups),
  sceneMarker('SceneMarkerFilterType', FilterMode.sceneMarkers),
  movie('MovieFilterType', FilterMode.movies),
  file('FileFilterType', null),
  folder('FolderFilterType', null),
  videoFile('VideoFileFilterInput', null),
  imageFile('ImageFileFilterInput', null);

  const FilterEntity(this.graphqlInputType, this.mode);

  /// Name of the GraphQL input type in the pinned schema.
  final String graphqlInputType;

  /// The saved-filter mode for browseable entities; null for nested-only.
  final FilterMode? mode;

  /// The eight entities that have a Browse list.
  static const browseable = [
    scene,
    gallery,
    image,
    performer,
    studio,
    tag,
    group,
    sceneMarker,
  ];

  /// Whether the input type has AND / OR / NOT sub-filters.
  bool get supportsLogicalOperators => switch (this) {
    sceneMarker || videoFile || imageFile => false,
    _ => true,
  };

  static FilterEntity? fromInputType(String name) {
    for (final e in values) {
      if (e.graphqlInputType == name) return e;
    }
    return null;
  }

  /// Maps a saved-filter mode to its entity. `MOVIES` is the legacy name for
  /// groups and resolves to [group].
  static FilterEntity? fromMode(FilterMode? mode) => switch (mode) {
    null => null,
    FilterMode.movies => group,
    _ => browseable.firstWhere((e) => e.mode == mode),
  };
}

/// The `FilterMode` enum from the pinned schema.
enum FilterMode {
  scenes('SCENES'),
  performers('PERFORMERS'),
  studios('STUDIOS'),
  galleries('GALLERIES'),
  sceneMarkers('SCENE_MARKERS'),
  movies('MOVIES'),
  groups('GROUPS'),
  tags('TAGS'),
  images('IMAGES');

  const FilterMode(this.wire);

  final String wire;

  static FilterMode? fromWire(Object? value) {
    if (value == null) return null;
    final s = value.toString();
    for (final m in values) {
      if (m.wire == s) return m;
    }
    return null;
  }
}
