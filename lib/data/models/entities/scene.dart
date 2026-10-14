import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';
import 'scene_marker.dart';

part 'scene.freezed.dart';

/// Server-generated media for one scene. Every URL is already resolved for
/// the session (see MediaUrlResolver). Card queries fill screenshot,
/// preview, webp, vtt and sprite; detail also fills the rest.
@freezed
abstract class ScenePaths with _$ScenePaths {
  const factory ScenePaths({
    String? screenshot,
    String? preview,
    String? webp,
    String? vtt,
    String? sprite,
    String? stream,
    String? funscript,
    String? interactiveHeatmap,
    String? caption,
  }) = _ScenePaths;
}

/// A scene's membership in a group, with its position in that group.
@freezed
abstract class SceneGroupLink with _$SceneGroupLink {
  const factory SceneGroupLink({
    required EntityRef group,
    int? sceneIndex,
  }) = _SceneGroupLink;
}

/// One playable stream offered by `sceneStreams` (direct, MP4, HLS, ...).
@freezed
abstract class SceneStream with _$SceneStream {
  const factory SceneStream({
    required String url,
    String? mimeType,
    String? label,
  }) = _SceneStream;
}

/// One caption track (`captions`).
@freezed
abstract class SceneCaption with _$SceneCaption {
  const factory SceneCaption({
    required String languageCode,

    /// File type, e.g. `vtt` or `srt`.
    required String captionType,
  }) = _SceneCaption;
}

/// Scene as shown on a card, a Home row or a play queue entry.
@freezed
abstract class SceneCard with _$SceneCard {
  const SceneCard._();
  const factory SceneCard({
    required String id,
    String? title,
    String? code,
    PartialDate? date,
    int? rating100,
    @Default(false) bool organized,
    @Default(0) int oCounter,
    @Default(false) bool interactive,
    double? resumeTimeSeconds,
    double? playDurationSeconds,
    @Default(0) int playCount,
    DateTime? lastPlayedAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(ScenePaths()) ScenePaths paths,
    @Default(<MediaFileInfo>[]) List<MediaFileInfo> files,
    EntityRef? studio,
    @Default(<PerformerRef>[]) List<PerformerRef> performers,
    @Default(<EntityRef>[]) List<EntityRef> tags,
    @Default(0) int markerCount,
    @Default(0) int galleryCount,
    @Default(<SceneGroupLink>[]) List<SceneGroupLink> groups,
  }) = _SceneCard;

  /// Title, else the first file name.
  String get displayTitle =>
      displayTitleFrom(title, files.map((MediaFileInfo f) => f.basename));

  /// The primary (first) file, if any.
  MediaFileInfo? get primaryFile => files.isEmpty ? null : files.first;

  double? get durationSeconds => primaryFile?.durationSeconds;
}

/// Everything the scene detail page and the player need.
@freezed
abstract class SceneDetail with _$SceneDetail {
  const factory SceneDetail({
    /// Card fields; on a detail response its [SceneCard.paths] has every
    /// path, its files carry full video file fields, and tags/groups carry
    /// images.
    required SceneCard card,
    String? details,
    String? director,
    @Default(<String>[]) List<String> urls,
    int? interactiveSpeed,
    @Default(<DateTime>[]) List<DateTime> playHistory,
    @Default(<DateTime>[]) List<DateTime> oHistory,
    @Default(<SceneCaption>[]) List<SceneCaption> captions,
    @Default(<SceneStream>[]) List<SceneStream> streams,
    @Default(<SceneMarkerCard>[]) List<SceneMarkerCard> markers,
    @Default(<EntityRef>[]) List<EntityRef> galleries,
    @Default(<StashIdLink>[]) List<StashIdLink> stashIds,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _SceneDetail;
}
