import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the pages seen so far in this session looked like, so a loading
/// skeleton can take the most likely shape of the page that is about to
/// land (D172: nothing may jump when the real page replaces it).
///
/// Some things are not known before a detail page has loaded: how tall a
/// gallery's or channel page's header is, whether a tag or studio has a
/// picture (a banner), and whether a scene has performers (a 52 dp row on
/// the watch page). The first time a page is opened its skeleton uses the
/// last page of the same kind that was seen ([recall] with a kind key), or
/// the default shape when none was; every time it is opened again it uses
/// that very page's own shape ([recall] with the item key).
///
/// Memory: one double per remembered key, at most [limit] keys (the oldest
/// is dropped); a few KB. Compute: O(1) per call. Lives and dies with the
/// session's provider scope, so tests never leak into each other.
class LoadShapeMemory {
  /// Most keys kept.
  static const int limit = 256;

  final Map<String, double> _values = <String, double>{};

  /// The value remembered for [key], else for [orKey], else null.
  double? recall(String key, {String? orKey}) =>
      _values[key] ?? (orKey == null ? null : _values[orKey]);

  /// The flag remembered for [key], else for [orKey], else [fallback].
  bool recallFlag(String key, {String? orKey, required bool fallback}) =>
      (recall(key, orKey: orKey) ?? (fallback ? 1 : 0)) != 0;

  /// Remembers [value] under [key] (the most recent use is kept longest).
  void remember(String key, double value) {
    _values.remove(key);
    _values[key] = value;
    if (_values.length > limit) _values.remove(_values.keys.first);
  }

  /// Drops what was remembered under [key] (nothing if none).
  void forget(String key) => _values.remove(key);

  /// Remembers a flag (see [recallFlag]).
  void rememberFlag(String key, bool value) => remember(key, value ? 1 : 0);

  /// Key of the height of gallery [id]'s header (the cover card and the
  /// column beside it, D208) at a window [width] and [textScale]: like
  /// [entityHeader], it follows the gallery's own text lines, performers
  /// and studio, which a skeleton cannot know.
  static String galleryHeader(String id, double width, double textScale) =>
      'gallery-header:$id:${width.round()}:'
      '${(textScale * 100).round()}';

  /// Key of whether a tag or studio [id] has a picture.
  static String entityPicture(String kind, String id) =>
      'entity-picture:$kind:$id';

  /// Key of whether the last tag / studio of [kind] had a picture.
  static String entityPictureLast(String kind) => 'entity-picture:$kind';

  /// Key of the height of a channel page's header (everything above its
  /// chip bar) for [kind] [id] at a window [width] and [textScale]: the
  /// height follows the entity's own text lines, which a skeleton cannot
  /// know, so the last measured one is reused (D172).
  static String entityHeader(
    String kind,
    String id,
    double width,
    double textScale,
  ) =>
      'entity-header:$kind:$id:${width.round()}:'
      '${(textScale * 100).round()}';

  /// Key of whether the last scene seen on the watch page had performers
  /// (the page's skeleton has no scene id yet, so no per-scene key).
  static const String scenePerformersLast = 'scene-performers';
}

/// The session's [LoadShapeMemory].
final Provider<LoadShapeMemory> loadShapeProvider = Provider<LoadShapeMemory>(
  (Ref ref) => LoadShapeMemory(),
);
