import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';

part 'studio.freezed.dart';

/// Studio as shown on a card or a Home row. Counts cover this studio only.
@freezed
abstract class StudioCard with _$StudioCard {
  const factory StudioCard({
    required String id,
    required String name,
    String? imageUrl,
    @Default(false) bool favorite,
    int? rating100,
    @Default(false) bool organized,
    @Default(0) int oCounter,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int sceneCount,
    @Default(0) int imageCount,
    @Default(0) int galleryCount,
    @Default(0) int performerCount,
    @Default(0) int groupCount,
    EntityRef? parent,
    @Default(0) int childCount,
    @Default(<EntityRef>[]) List<EntityRef> tags,
  }) = _StudioCard;
}

/// Everything the studio detail page needs, including the parent/child
/// hierarchy and counts that include child studios (`*All`).
@freezed
abstract class StudioDetail with _$StudioDetail {
  const factory StudioDetail({
    /// Card fields; on a detail response parent/tags carry images.
    required StudioCard card,
    @Default(<String>[]) List<String> urls,
    @Default(<String>[]) List<String> aliases,
    String? details,
    @Default(false) bool ignoreAutoTag,
    @Default(0) int sceneCountAll,
    @Default(0) int imageCountAll,
    @Default(0) int galleryCountAll,
    @Default(0) int performerCountAll,
    @Default(0) int groupCountAll,
    @Default(<EntityRef>[]) List<EntityRef> children,
    @Default(<EntityRef>[]) List<EntityRef> groups,
    @Default(<StashIdLink>[]) List<StashIdLink> stashIds,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _StudioDetail;
}
