import '../state/entity_channel.dart' show EntityChannelChip;
import 'entity_detail.dart';

/// How many items the content chip [chip] of [d]'s channel page lists,
/// read from the counts the detail answer already carries, or null when
/// the detail has no such count (the page then reads the chip's first page
/// to find out, as before).
///
/// With [withChildren] (a studio or tag page including its children) the
/// counts that include them are used. Counts cost the page nothing; a
/// chip's list is then read only when the chip is opened, not for every
/// chip when the page opens (bandwidth review r1 #7).
int? entityChipCount(
  EntityDetail d,
  EntityChannelChip chip, {
  bool withChildren = false,
}) {
  switch (d) {
    case PerformerEntity(:final detail):
      final c = detail.card;
      return switch (chip) {
        EntityChannelChip.videos => c.sceneCount,
        EntityChannelChip.galleries => c.galleryCount,
        EntityChannelChip.images => c.imageCount,
        EntityChannelChip.groups => c.groupCount,
        _ => null,
      };
    case StudioEntity(:final detail):
      final c = detail.card;
      return switch (chip) {
        EntityChannelChip.videos =>
          withChildren ? detail.sceneCountAll : c.sceneCount,
        EntityChannelChip.galleries =>
          withChildren ? detail.galleryCountAll : c.galleryCount,
        EntityChannelChip.images =>
          withChildren ? detail.imageCountAll : c.imageCount,
        EntityChannelChip.performers =>
          withChildren ? detail.performerCountAll : c.performerCount,
        EntityChannelChip.groups =>
          withChildren ? detail.groupCountAll : c.groupCount,
        _ => null,
      };
    case TagEntity(:final detail):
      final c = detail.card;
      return switch (chip) {
        EntityChannelChip.videos =>
          withChildren ? detail.sceneCountAll : c.sceneCount,
        EntityChannelChip.galleries =>
          withChildren ? detail.galleryCountAll : c.galleryCount,
        EntityChannelChip.images =>
          withChildren ? detail.imageCountAll : c.imageCount,
        EntityChannelChip.groups =>
          withChildren ? detail.groupCountAll : c.groupCount,
        EntityChannelChip.markers =>
          withChildren ? detail.sceneMarkerCountAll : c.sceneMarkerCount,
        _ => null,
      };
    case GroupEntity(:final detail):
      final c = detail.card;
      return switch (chip) {
        EntityChannelChip.videos =>
          withChildren ? detail.sceneCountAll : c.sceneCount,
        _ => null,
      };
    case MarkerEntity():
      return null;
  }
}
