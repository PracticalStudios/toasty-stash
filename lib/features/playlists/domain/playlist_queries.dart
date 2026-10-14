/// Browse queries over a playlist's videos (D104): the same list the
/// playlist page shows, so Home can show Watch later as an ordinary row.
library;

import '../../browse/domain/criterion.dart';
import '../../browse/domain/criterion_modifier.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../home/domain/home_rows.dart';
import '../data/playlist_source.dart' show PlaylistInfo;

/// The videos of playlist [listId] in playlist order (this group only).
BrowseQuery playlistScenesQuery(String listId, String name) => BrowseQuery(
  kind: BrowseKind.scene,
  filter: ObjectFilter(FilterEntity.scene, <Criterion>[
    IdsCriterion(
      id: 'groups',
      hierarchical: true,
      modifier: CriterionModifier.includes,
      items: <IdLabel>[IdLabel(listId, name)],
      depth: 0,
      targetEntity: FilterEntity.group,
    ),
  ]),
  sort: const SortSpec('group_scene_number', SortDirection.asc),
);

/// Home's Watch later row (D104 4 B): a row chip that is not one of the
/// web UI's stored rows, so the web UI's Home never changes. [title] is
/// the localized name. Its index is -1 (the editor never sees it).
HomeRowSpec watchLaterRowSpec(PlaylistInfo watchLater, String title) =>
    HomeRowSpec(
      index: -1,
      query: playlistScenesQuery(watchLater.id, title),
      message: HomeRowMessage.other,
      name: title,
    );
