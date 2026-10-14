import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/model/browse_kind.dart';

/// Kind + id of one detail page (the controller family key).
typedef EntityKey = ({BrowseKind kind, String id});

/// Kinds with a detail page in this feature (P3.2a).
const Set<BrowseKind> entityDetailKinds = <BrowseKind>{
  BrowseKind.performer,
  BrowseKind.studio,
  BrowseKind.tag,
  BrowseKind.group,
  BrowseKind.marker,
};

/// Loaded detail of one performer, studio, tag, group or scene marker.
/// Wraps the repository models so one controller serves every kind.
sealed class EntityDetail {
  const EntityDetail();

  BrowseKind get kind;
  String get id;

  /// Name (marker: title, else its primary tag).
  String get name;

  /// Favorite flag; null for kinds without one (groups, markers).
  bool? get favorite;

  /// Rating 1–100 or null.
  int? get rating100;

  /// Whether the rating can be edited here (performer, studio, group).
  bool get ratingEditable => false;

  EntityDetail withFavorite(bool value) => this;
  EntityDetail withRating(int? value) => this;
}

final class PerformerEntity extends EntityDetail {
  const PerformerEntity(this.detail);
  final PerformerDetail detail;

  @override
  BrowseKind get kind => BrowseKind.performer;
  @override
  String get id => detail.card.id;
  @override
  String get name => detail.card.name;
  @override
  bool? get favorite => detail.card.favorite;
  @override
  int? get rating100 => detail.card.rating100;
  @override
  bool get ratingEditable => true;

  @override
  PerformerEntity withFavorite(bool value) => PerformerEntity(
    detail.copyWith(card: detail.card.copyWith(favorite: value)),
  );

  @override
  PerformerEntity withRating(int? value) => PerformerEntity(
    detail.copyWith(card: detail.card.copyWith(rating100: value)),
  );
}

final class StudioEntity extends EntityDetail {
  const StudioEntity(this.detail);
  final StudioDetail detail;

  @override
  BrowseKind get kind => BrowseKind.studio;
  @override
  String get id => detail.card.id;
  @override
  String get name => detail.card.name;
  @override
  bool? get favorite => detail.card.favorite;
  @override
  int? get rating100 => detail.card.rating100;
  @override
  bool get ratingEditable => true;

  @override
  StudioEntity withFavorite(bool value) => StudioEntity(
    detail.copyWith(card: detail.card.copyWith(favorite: value)),
  );

  @override
  StudioEntity withRating(int? value) => StudioEntity(
    detail.copyWith(card: detail.card.copyWith(rating100: value)),
  );
}

final class TagEntity extends EntityDetail {
  const TagEntity(this.detail);
  final TagDetail detail;

  @override
  BrowseKind get kind => BrowseKind.tag;
  @override
  String get id => detail.card.id;
  @override
  String get name => detail.card.name;
  @override
  bool? get favorite => detail.card.favorite;

  /// Tags have no rating in Stash.
  @override
  int? get rating100 => null;

  @override
  TagEntity withFavorite(bool value) =>
      TagEntity(detail.copyWith(card: detail.card.copyWith(favorite: value)));
}

final class GroupEntity extends EntityDetail {
  const GroupEntity(this.detail);
  final GroupDetail detail;

  @override
  BrowseKind get kind => BrowseKind.group;
  @override
  String get id => detail.card.id;
  @override
  String get name => detail.card.name;

  /// Groups have no favorite flag in Stash.
  @override
  bool? get favorite => null;
  @override
  int? get rating100 => detail.card.rating100;
  @override
  bool get ratingEditable => true;

  @override
  GroupEntity withRating(int? value) => GroupEntity(
    detail.copyWith(card: detail.card.copyWith(rating100: value)),
  );
}

final class MarkerEntity extends EntityDetail {
  const MarkerEntity(this.detail);
  final SceneMarkerDetail detail;

  @override
  BrowseKind get kind => BrowseKind.marker;
  @override
  String get id => detail.card.id;
  @override
  String get name => detail.card.displayTitle;
  @override
  bool? get favorite => null;
  @override
  int? get rating100 => null;
}
