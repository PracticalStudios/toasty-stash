/// What the single-item editors read and write (P3.2 / P3.3 / P3.5).
///
/// An [EditSnapshot] carries an item's editable fields as plain JSON-style
/// values keyed by the server's update input field names, so a draft can
/// be stored as text and compared with what the server holds. The value
/// forms are:
///
/// * text, dates (`YYYY`, `YYYY-MM`, `YYYY-MM-DD`) and enum names: `String`
///   or null;
/// * whole numbers `int`, decimals `double`, switches `bool`;
/// * string lists (links, aliases): `List<String>`;
/// * one linked item (studio, parent studio, primary tag):
///   `{'id': String, 'name': String}` or null;
/// * several linked items (tags, performers, galleries, scenes, parent and
///   child tags): a list of those maps;
/// * a scene's groups: `{'id', 'name', 'scene_index': int?}` maps;
/// * a group's containing / sub groups: `{'id', 'name', 'description':
///   String?}` maps;
/// * stash IDs: `{'endpoint', 'stash_id', 'updated_at': String?}` maps;
/// * custom fields: the server's map as is.
library;

/// The eight kinds of item that can be edited.
enum EditEntity {
  scene,
  performer,
  studio,
  tag,
  group,
  gallery,
  image,
  marker;

  /// Kinds whose items own files on disk (the delete confirmation offers
  /// the file options for these).
  bool get hasFiles =>
      this == scene || this == gallery || this == image;

  /// Kinds that can be created from the app (performer, studio, tag,
  /// group, gallery and, from the player, marker).
  bool get creatable => this != scene && this != image;
}

/// One item's editable fields as the server holds them.
class EditSnapshot {
  const EditSnapshot({
    required this.kind,
    required this.id,
    required this.name,
    required this.values,
    this.filePaths = const <String>[],
    this.sceneId,
    this.sceneTitle,
    this.sceneDurationSeconds,
  });

  final EditEntity kind;
  final String id;

  /// Display name (title, name, else the first file or folder name).
  final String name;

  /// Field values keyed by update input field name (forms in the library
  /// comment above).
  final Map<String, Object?> values;

  /// Files on disk (scenes, galleries, images), shown when the delete
  /// confirmation's "delete file" switch is on.
  final List<String> filePaths;

  /// Markers: the scene the marker belongs to, its display title and its
  /// length (marker times are checked against it).
  final String? sceneId;
  final String? sceneTitle;
  final double? sceneDurationSeconds;
}

/// A marker's scene before the marker exists (create from the player).
class EditMarkerScene {
  const EditMarkerScene({
    required this.id,
    required this.title,
    this.durationSeconds,
  });

  final String id;
  final String title;
  final double? durationSeconds;
}

/// Server settings the editors and the delete confirmation follow.
class EditServerSettings {
  const EditServerSettings({
    this.trashConfigured = false,
    this.deleteFileDefault = false,
    this.deleteGeneratedDefault = true,
    this.createDisabled = const <EditEntity>{},
  });

  /// Deleted files move to the server's trash folder instead of being
  /// removed for good.
  final bool trashConfigured;

  /// Initial state of the "delete file" switch.
  final bool deleteFileDefault;

  /// Initial state of the "delete generated files" switch.
  final bool deleteGeneratedDefault;

  /// Kinds whose pickers must not offer "create" (server interface
  /// setting `disableDropdownCreate`).
  final Set<EditEntity> createDisabled;
}

/// What a delete also removes (scenes, galleries, images).
class DeleteOptions {
  const DeleteOptions({this.deleteFile = false, this.deleteGenerated = false});

  /// Remove the item's files from disk (moved to the trash folder when
  /// the server has one).
  final bool deleteFile;

  /// Remove the generated previews, sprites and thumbnails.
  final bool deleteGenerated;
}
