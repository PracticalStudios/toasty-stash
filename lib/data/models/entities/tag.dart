import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';

part 'tag.freezed.dart';

/// Tag as shown on a card or a Home row. Counts cover this tag only.
@freezed
abstract class TagCard with _$TagCard {
  const factory TagCard({
    required String id,
    required String name,

    /// Overrides [name] for sorting only.
    String? sortName,
    String? description,
    @Default(false) bool favorite,
    String? imageUrl,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int sceneCount,
    @Default(0) int sceneMarkerCount,
    @Default(0) int imageCount,
    @Default(0) int galleryCount,
    @Default(0) int performerCount,
    @Default(0) int studioCount,
    @Default(0) int groupCount,
    @Default(0) int parentCount,
    @Default(0) int childCount,

    /// Parent tags (the row's "Part of" line, D102.1); up to a few.
    @Default(<EntityRef>[]) List<EntityRef> parents,
  }) = _TagCard;
}

/// Everything the tag detail page needs, including the parent/child
/// hierarchy and counts that include child tags (`*All`).
@freezed
abstract class TagDetail with _$TagDetail {
  const factory TagDetail({
    required TagCard card,
    @Default(<String>[]) List<String> aliases,
    @Default(false) bool ignoreAutoTag,
    @Default(0) int sceneCountAll,
    @Default(0) int sceneMarkerCountAll,
    @Default(0) int imageCountAll,
    @Default(0) int galleryCountAll,
    @Default(0) int performerCountAll,
    @Default(0) int studioCountAll,
    @Default(0) int groupCountAll,
    @Default(<EntityRef>[]) List<EntityRef> parents,
    @Default(<EntityRef>[]) List<EntityRef> children,
    @Default(<StashIdLink>[]) List<StashIdLink> stashIds,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _TagDetail;
}
