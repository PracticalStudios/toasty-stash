import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';

part 'gallery.freezed.dart';

/// A gallery chapter: a named start position inside the gallery.
@freezed
abstract class GalleryChapterInfo with _$GalleryChapterInfo {
  const factory GalleryChapterInfo({
    required String id,
    required String title,

    /// 1-based image position the chapter starts at.
    required int imageIndex,
  }) = _GalleryChapterInfo;
}

/// The image chosen as a gallery's cover.
@freezed
abstract class GalleryCoverImage with _$GalleryCoverImage {
  const factory GalleryCoverImage({
    required String id,
    String? thumbnailUrl,
    String? previewUrl,
    String? imageUrl,
  }) = _GalleryCoverImage;
}

/// Gallery as shown on a card or a Home row.
@freezed
abstract class GalleryCard with _$GalleryCard {
  const GalleryCard._();
  const factory GalleryCard({
    required String id,
    String? title,
    String? code,
    PartialDate? date,
    int? rating100,
    @Default(false) bool organized,
    String? photographer,
    @Default(0) int imageCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? coverUrl,

    /// The cover's own pixel size (D97.1/D97.2); null while unknown.
    int? coverWidth,
    int? coverHeight,
    String? previewUrl,
    @Default(<GalleryFileInfo>[]) List<GalleryFileInfo> files,
    String? folderPath,
    EntityRef? studio,
    @Default(<PerformerRef>[]) List<PerformerRef> performers,
    @Default(<EntityRef>[]) List<EntityRef> tags,
    @Default(0) int sceneCount,
  }) = _GalleryCard;

  /// Title, else the zip file name, else the folder name.
  String get displayTitle => displayTitleFrom(title, <String?>[
        ...files.map((GalleryFileInfo f) => f.basename),
        folderPath,
      ]);
}

/// Everything the gallery detail page needs.
@freezed
abstract class GalleryDetail with _$GalleryDetail {
  const factory GalleryDetail({
    /// Card fields; on a detail response files carry path/size/fingerprints
    /// and performers/tags carry images.
    required GalleryCard card,
    String? details,
    @Default(<String>[]) List<String> urls,
    @Default(<GalleryChapterInfo>[]) List<GalleryChapterInfo> chapters,
    GalleryCoverImage? cover,

    /// Linked scenes (name = display title, image = screenshot).
    @Default(<EntityRef>[]) List<EntityRef> scenes,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _GalleryDetail;
}
