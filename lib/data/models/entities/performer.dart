import 'package:freezed_annotation/freezed_annotation.dart';

import 'entity_common.dart';

part 'performer.freezed.dart';

/// Performer as shown on a card or a Home row.
@freezed
abstract class PerformerCard with _$PerformerCard {
  const factory PerformerCard({
    required String id,
    required String name,
    String? disambiguation,

    /// Server enum name (`FEMALE`, `MALE`, ...).
    String? gender,
    @Default(false) bool favorite,
    int? rating100,
    PartialDate? birthdate,
    PartialDate? deathDate,
    String? country,
    String? imageUrl,
    @Default(0) int oCounter,
    @Default(0) int sceneCount,
    @Default(0) int imageCount,
    @Default(0) int galleryCount,
    @Default(0) int groupCount,
    @Default(0) int performerCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(<EntityRef>[]) List<EntityRef> tags,
  }) = _PerformerCard;
}

/// Everything the performer detail page needs.
@freezed
abstract class PerformerDetail with _$PerformerDetail {
  const factory PerformerDetail({
    /// Card fields; on a detail response tags carry images.
    required PerformerCard card,
    @Default(<String>[]) List<String> urls,
    @Default(<String>[]) List<String> aliases,
    String? ethnicity,
    String? eyeColor,
    String? hairColor,
    int? heightCm,
    int? weightKg,
    String? measurements,
    String? fakeTits,
    double? penisLengthCm,

    /// Server enum name (`CUT` / `UNCUT`).
    String? circumcised,
    PartialDate? careerStart,
    PartialDate? careerEnd,
    String? tattoos,
    String? piercings,
    String? details,
    @Default(false) bool ignoreAutoTag,
    @Default(<EntityRef>[]) List<EntityRef> groups,
    @Default(<StashIdLink>[]) List<StashIdLink> stashIds,
    @Default(<String, dynamic>{}) Map<String, dynamic> customFields,
  }) = _PerformerDetail;
}
