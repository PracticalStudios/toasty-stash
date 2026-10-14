import '../../../ui/media/media_card_metrics.dart';
import '../domain/filter_entity.dart';

/// The eight browsable entity kinds, in the prototype's tile order
/// (`prototype/js/screens/browse.js` TILE_ORDER).
///
/// [segment] is the route path segment (`/browse/grid/<segment>`,
/// `/browse/<segment>/:id`) and the restoration key; it never changes.
enum BrowseKind {
  scene('scene', FilterEntity.scene, MediaKind.scene),
  gallery('gallery', FilterEntity.gallery, MediaKind.gallery),
  image('image', FilterEntity.image, MediaKind.image),
  performer('performer', FilterEntity.performer, MediaKind.performer),
  studio('studio', FilterEntity.studio, MediaKind.studio),
  tag('tag', FilterEntity.tag, MediaKind.tag),
  group('group', FilterEntity.group, MediaKind.group),
  marker('marker', FilterEntity.sceneMarker, MediaKind.scene);

  const BrowseKind(this.segment, this.entity, this.mediaKind);

  final String segment;

  /// The filter input this kind's list takes.
  final FilterEntity entity;

  /// Card anatomy used for this kind (markers use the landscape scene card).
  final MediaKind mediaKind;

  /// Saved-filter mode (`SCENES`, `SCENE_MARKERS`, ...).
  FilterMode get mode => entity.mode!;

  static BrowseKind? fromSegment(String? segment) {
    for (final BrowseKind k in values) {
      if (k.segment == segment) return k;
    }
    return null;
  }

  /// The kind listing [entity], or null for nested-only filter inputs.
  static BrowseKind? fromEntity(FilterEntity? entity) {
    for (final BrowseKind k in values) {
      if (k.entity == entity) return k;
    }
    return null;
  }

  /// The kind for a saved-filter mode (`MOVIES` resolves to groups).
  static BrowseKind? fromModeWire(String mode) =>
      fromEntity(FilterEntity.fromMode(FilterMode.fromWire(mode)));

  /// Kinds whose cards carry a favorite flag (prototype FAV_ENTITIES).
  bool get hasFavorite => this == performer || this == studio || this == tag;

  /// Kinds whose Browse card is the tall 2:3 cover (D83.10 galleries;
  /// D113.6 performers and D114 studios follow the gallery shape).
  bool get portraitCard =>
      this == gallery || this == performer || this == studio;

  /// Kinds with a wall view (C3; the Stash v0.31.1 web UI's wall lists:
  /// scenes, markers, images). Galleries have none (D109 Q9 A, D45.3): a
  /// wall saved for one reads as a grid.
  bool get hasWall => this == scene || this == marker || this == image;
}
