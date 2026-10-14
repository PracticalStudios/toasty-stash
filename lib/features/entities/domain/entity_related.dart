import 'dart:convert';

import '../../../data/repos/entities/entity_repositories.dart';
import '../../browse/browse_routes.dart';
import '../../browse/domain/criterion.dart';
import '../../browse/domain/criterion_modifier.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import 'entity_detail.dart';

/// One related-content shelf of a detail page.
enum RelatedSection {
  scenes,
  galleries,
  images,
  performers,
  appearsWith,
  studios,
  childStudios,
  subTags,
  groups,
  subGroups,
  containingGroups,
  markers,
  sceneMarkers,
}

/// What one related shelf lists: a Browse query (target kind, criteria,
/// sort) scoped to the owning entity. The same query opens the full
/// Browse list ("See all").
class RelatedSpec {
  RelatedSpec({
    required this.owner,
    required this.section,
    required this.query,
    this.groupId,
    this.depth,
  });

  final EntityKey owner;
  final RelatedSection section;
  final BrowseQuery query;

  /// Group whose scene index is shown under each scene card.
  final String? groupId;

  /// Hierarchy depth used (studios / tags: 0 = only this one, -1 = with
  /// all children).
  final int? depth;

  BrowseKind get kind => query.kind;

  /// Identity of the shelf (provider family key); the sort is part of it
  /// so a changed per-kind sort (D49) loads the shelf again.
  String get key =>
      '${owner.kind.segment}/${owner.id}/${section.name}/${depth ?? 0}/'
      '${query.sort.sortKey}/${query.sort.direction.wire}';

  @override
  bool operator ==(Object other) => other is RelatedSpec && other.key == key;

  @override
  int get hashCode => key.hashCode;

  /// GraphQL `*FilterType` input of [query].
  Map<String, dynamic> get filterInput => query.filter.toGraphQL().input;
}

/// Browse list location for [query]: `/browse/grid/<kind>?query=<json>`.
/// The JSON is [BrowseQuery.toJson] (kind, criteria in saved-filter form,
/// sort), which [BrowseQuery.fromJson] reads back. [at] opens the list
/// positioned at that item index (D186: "See all" continues the shelf).
String relatedListLocation(BrowseQuery query, {int? at}) {
  final Uri base = Uri.parse(BrowseRoutes.grid(query.kind));
  return base
      .replace(
        queryParameters: <String, String>{
          ...base.queryParameters,
          'query': jsonEncode(query.toJson()),
          if (at != null && at > 0) 'at': '$at',
        },
      )
      .toString();
}

IdsCriterion _ids(
  String field,
  FilterEntity target,
  String id,
  String label, {
  int? depth,
}) => IdsCriterion(
  id: field,
  hierarchical: depth != null,
  modifier: CriterionModifier.includes,
  items: <IdLabel>[IdLabel(id, label)],
  depth: depth,
  targetEntity: target,
);

/// A shelf's query. Without its own [sort] it follows the kind's
/// remembered Browse sort (D49).
BrowseQuery _query(
  BrowseKind kind,
  List<Criterion> criteria, {
  SortSpec? sort,
}) => BrowseQuery(
  kind: kind,
  filter: ObjectFilter(kind.entity, criteria),
  sort: sort,
  followsSortMemory: sort == null,
);

/// Markers whose scene matches [sceneCriterion].
BrowseQuery _markersByScene(Criterion sceneCriterion) =>
    _query(BrowseKind.marker, <Criterion>[
      SubFilterCriterion(
        id: 'scene_filter',
        filter: ObjectFilter(FilterEntity.scene, <Criterion>[sceneCriterion]),
      ),
    ]);

/// Related shelves of [detail], in prototype order (`detail.js`).
/// [includeChildren] widens studio and tag content to child studios / sub
/// tags (hierarchy depth -1). [sorts] are the remembered Browse sorts per
/// kind (D49); shelves without a sort of their own use them.
List<RelatedSpec> relatedSpecsFor(
  EntityDetail detail, {
  bool includeChildren = false,
  Map<BrowseKind, SortSpec> sorts = const <BrowseKind, SortSpec>{},
}) => <RelatedSpec>[
  for (final RelatedSpec s in _specsFor(detail, includeChildren))
    switch (sorts[s.kind]) {
      final SortSpec last when s.query.followsSortMemory => RelatedSpec(
        owner: s.owner,
        section: s.section,
        query: s.query.copyWith(sort: last),
        groupId: s.groupId,
        depth: s.depth,
      ),
      _ => s,
    },
];

List<RelatedSpec> _specsFor(EntityDetail detail, bool includeChildren) {
  final EntityKey owner = (kind: detail.kind, id: detail.id);
  final String id = detail.id;
  final String name = detail.name;
  RelatedSpec spec(
    RelatedSection s,
    BrowseQuery q, {
    String? groupId,
    int? depth,
  }) => RelatedSpec(
    owner: owner,
    section: s,
    query: q,
    groupId: groupId,
    depth: depth,
  );

  switch (detail) {
    case PerformerEntity():
      Criterion p(String field) =>
          _ids(field, FilterEntity.performer, id, name);
      return <RelatedSpec>[
        spec(
          RelatedSection.scenes,
          _query(BrowseKind.scene, [p('performers')]),
        ),
        spec(
          RelatedSection.galleries,
          _query(BrowseKind.gallery, [p('performers')]),
        ),
        spec(
          RelatedSection.images,
          _query(BrowseKind.image, [p('performers')]),
        ),
        spec(
          RelatedSection.groups,
          _query(BrowseKind.group, [p('performers')]),
        ),
        spec(
          RelatedSection.appearsWith,
          _query(BrowseKind.performer, [p('performers')]),
        ),
        spec(
          RelatedSection.markers,
          _query(BrowseKind.marker, [p('performers')]),
        ),
      ];
    case StudioEntity():
      final int depth = includeChildren ? -1 : 0;
      Criterion s() =>
          _ids('studios', FilterEntity.studio, id, name, depth: depth);
      return <RelatedSpec>[
        spec(
          RelatedSection.scenes,
          _query(BrowseKind.scene, [s()]),
          depth: depth,
        ),
        spec(
          RelatedSection.galleries,
          _query(BrowseKind.gallery, [s()]),
          depth: depth,
        ),
        spec(
          RelatedSection.images,
          _query(BrowseKind.image, [s()]),
          depth: depth,
        ),
        spec(
          RelatedSection.performers,
          _query(BrowseKind.performer, [s()]),
          depth: depth,
        ),
        spec(
          RelatedSection.groups,
          _query(BrowseKind.group, [s()]),
          depth: depth,
        ),
        spec(
          RelatedSection.childStudios,
          _query(BrowseKind.studio, [
            _ids('parents', FilterEntity.studio, id, name),
          ]),
        ),
        spec(RelatedSection.markers, _markersByScene(s()), depth: depth),
      ];
    case TagEntity():
      final int depth = includeChildren ? -1 : 0;
      Criterion t() => _ids('tags', FilterEntity.tag, id, name, depth: depth);
      return <RelatedSpec>[
        spec(
          RelatedSection.scenes,
          _query(BrowseKind.scene, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.images,
          _query(BrowseKind.image, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.galleries,
          _query(BrowseKind.gallery, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.groups,
          _query(BrowseKind.group, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.markers,
          _query(BrowseKind.marker, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.performers,
          _query(BrowseKind.performer, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.studios,
          _query(BrowseKind.studio, [t()]),
          depth: depth,
        ),
        spec(
          RelatedSection.subTags,
          _query(BrowseKind.tag, [
            _ids('parents', FilterEntity.tag, id, name, depth: 0),
          ]),
        ),
      ];
    case GroupEntity():
      Criterion g(String field) =>
          _ids(field, FilterEntity.group, id, name, depth: 0);
      return <RelatedSpec>[
        spec(
          RelatedSection.scenes,
          _query(BrowseKind.scene, [
            g('groups'),
          ], sort: const SortSpec('group_scene_number', SortDirection.asc)),
          groupId: id,
        ),
        spec(
          RelatedSection.performers,
          _query(BrowseKind.performer, [
            _ids('groups', FilterEntity.group, id, name, depth: 0),
          ]),
        ),
        spec(
          RelatedSection.subGroups,
          _query(BrowseKind.group, [g('containing_groups')]),
        ),
        spec(
          RelatedSection.containingGroups,
          _query(BrowseKind.group, [g('sub_groups')]),
        ),
        spec(RelatedSection.markers, _markersByScene(g('groups'))),
      ];
    case MarkerEntity(:final SceneMarkerDetail detail):
      return <RelatedSpec>[
        spec(
          RelatedSection.sceneMarkers,
          _query(BrowseKind.marker, [
            _ids(
              'scenes',
              FilterEntity.scene,
              detail.scene.id,
              detail.scene.displayTitle,
            ),
          ], sort: const SortSpec('seconds', SortDirection.asc)),
        ),
      ];
  }
}
