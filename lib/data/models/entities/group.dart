import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';

part 'group.freezed.dart';

/// Group (formerly "movie") as shown on a card or a Home row.
@freezed
abstract class GroupCard with _$GroupCard {
  const factory GroupCard({
    required String id,
    required String name,

    /// Free text as stored (Stash keeps group aliases as one string).
    String? aliases,
    int? durationSeconds,
    PartialDate? date,
    int? rating100,
    String? director,
    String? frontImageUrl,
    String? backImageUrl,
    @Default(0) int oCounter,
    @Default(0) int sceneCount,
    @Default(0) int performerCount,
    @Default(0) int subGroupCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    EntityRef? studio,
    @Default(<EntityRef>[]) List<EntityRef> tags,
    @Default(<GroupRelation>[]) List<GroupRelation> containingGroups,
  }) = _GroupCard;
}

/// Everything the group detail page needs, including the containing /
/// sub-group hierarchy and counts that include sub-groups (`*All`).
@freezed
abstract class GroupDetail with _$GroupDetail {
  const factory GroupDetail({
    /// Card fields; on a detail response containing groups/tags carry
    /// images.
    required GroupCard card,
    String? synopsis,
    @Default(<String>[]) List<String> urls,
    @Default(0) int sceneCountAll,
    @Default(0) int performerCountAll,
    @Default(0) int subGroupCountAll,
    @Default(<GroupRelation>[]) List<GroupRelation> subGroups,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _GroupDetail;
}
