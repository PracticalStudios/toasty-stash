import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';
import 'scene.dart';

part 'scene_marker.freezed.dart';

/// Scene marker as shown on a card, the marker wall, or a scene's marker
/// list. URLs are resolved for the session.
@freezed
abstract class SceneMarkerCard with _$SceneMarkerCard {
  const SceneMarkerCard._();
  const factory SceneMarkerCard({
    required String id,
    required String title,
    required double seconds,
    double? endSeconds,
    String? streamUrl,
    String? previewUrl,
    String? screenshotUrl,
    required EntityRef primaryTag,
    @Default(<EntityRef>[]) List<EntityRef> tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    required String sceneId,

    /// Scene title, else its first file name.
    @Default('') String sceneTitle,
    String? sceneScreenshotUrl,
    double? sceneDurationSeconds,
  }) = _SceneMarkerCard;

  /// Title, else the primary tag name (Stash's own fallback).
  String get displayTitle => title.trim().isNotEmpty ? title : primaryTag.name;
}

/// Marker detail: the marker plus its scene as a full card.
@freezed
abstract class SceneMarkerDetail with _$SceneMarkerDetail {
  const factory SceneMarkerDetail({
    required SceneMarkerCard card,
    required SceneCard scene,
  }) = _SceneMarkerDetail;
}
