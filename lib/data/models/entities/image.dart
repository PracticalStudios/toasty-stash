import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';

part 'image.freezed.dart';

/// Image as shown on a card, a gallery grid or the image viewer strip.
@freezed
abstract class ImageCard with _$ImageCard {
  const ImageCard._();
  const factory ImageCard({
    required String id,
    String? title,
    String? code,
    PartialDate? date,
    int? rating100,
    @Default(0) int oCounter,
    @Default(false) bool organized,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? thumbnailUrl,
    String? previewUrl,
    String? imageUrl,

    /// `visual_files`: still images and/or video clips.
    @Default(<MediaFileInfo>[]) List<MediaFileInfo> files,
    @Default(<EntityRef>[]) List<EntityRef> galleries,
    EntityRef? studio,
    @Default(<PerformerRef>[]) List<PerformerRef> performers,
    @Default(<EntityRef>[]) List<EntityRef> tags,
  }) = _ImageCard;

  /// Title, else the first file name.
  String get displayTitle =>
      displayTitleFrom(title, files.map((MediaFileInfo f) => f.basename));

  MediaFileInfo? get primaryFile => files.isEmpty ? null : files.first;

  /// Whether the primary file is a video clip (animated image).
  bool get isVideo => primaryFile?.kind == VisualFileKind.video;
}

/// Everything the image detail page needs.
@freezed
abstract class ImageDetail with _$ImageDetail {
  const factory ImageDetail({
    /// Card fields; on a detail response files carry full file fields and
    /// galleries/performers/tags carry images.
    required ImageCard card,
    String? details,
    String? photographer,
    @Default(<String>[]) List<String> urls,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _ImageDetail;
}
