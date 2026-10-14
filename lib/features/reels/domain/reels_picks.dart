/// Reels filters by performer, studio, group and tag (D197, D229; mockups
/// `mockups/decisions/reels-filters.html` and `reels-filter-demo-2.html`).
///
/// * Q1 A: several picks of one kind match ANY of them (`INCLUDES`).
///   Picks of different kinds all apply (a scene must match each kind
///   that has picks). Tags (D229) follow the same rule: any of the picked
///   tags, the picked tag only (no sub-tags, no "all of").
/// * D229: the picks show as removable chips under "Filter by" in the
///   Filter window; "Add or search" opens the picker page with one kind
///   chip per kind (and Saved).
/// * Q3 A: with a saved filter on, the picks narrow it (both apply, like
///   the quick toggles, D85.2); the pill keeps the saved filter's name
///   (D57.11). The combination is sent to the server: the picks sit at
///   the top level of `scene_filter` and the saved filter (with the quick
///   criteria) goes into its `AND` sub-filter, so the saved filter's own
///   `OR` / `NOT` / same-field criteria are never replaced.
///
/// Stored per server with the other Reels prefs (D17.1, D49.3) as JSON
/// text with the labels, so the list page shows the names at once.
library;

import 'dart:convert';

import '../../browse/domain/browse_filter_domain.dart';

/// The kinds of pick, in chip order.
enum ReelsPickKind {
  performer('performers', FilterEntity.performer, hierarchical: false),
  studio('studios', FilterEntity.studio, hierarchical: true),
  group('groups', FilterEntity.group, hierarchical: true),
  tag('tags', FilterEntity.tag, hierarchical: true);

  const ReelsPickKind(this.field, this.entity, {required this.hierarchical});

  /// `SceneFilterType` field, also the stored key.
  final String field;

  /// The entity the list page searches.
  final FilterEntity entity;

  /// `HierarchicalMultiCriterionInput` (sent with depth 0: only the picked
  /// studio, group or tag, not its children).
  final bool hierarchical;
}

/// The performers, studios, groups and tags picked for Reels (D197, D229).
class ReelsPicks {
  const ReelsPicks({
    this.performers = const <IdLabel>[],
    this.studios = const <IdLabel>[],
    this.groups = const <IdLabel>[],
    this.tags = const <IdLabel>[],
  });

  static const ReelsPicks none = ReelsPicks();

  final List<IdLabel> performers;
  final List<IdLabel> studios;
  final List<IdLabel> groups;
  final List<IdLabel> tags;

  List<IdLabel> of(ReelsPickKind kind) => switch (kind) {
    ReelsPickKind.performer => performers,
    ReelsPickKind.studio => studios,
    ReelsPickKind.group => groups,
    ReelsPickKind.tag => tags,
  };

  bool get isEmpty =>
      performers.isEmpty && studios.isEmpty && groups.isEmpty && tags.isEmpty;

  /// Every pick, performers first.
  List<IdLabel> get all => <IdLabel>[
    ...performers,
    ...studios,
    ...groups,
    ...tags,
  ];

  /// Every pick with its kind, in chip order (the "Filter by" chips).
  List<(ReelsPickKind, IdLabel)> get entries => <(ReelsPickKind, IdLabel)>[
    for (final ReelsPickKind k in ReelsPickKind.values)
      for (final IdLabel i in of(k)) (k, i),
  ];

  /// Copy without the pick [id] of [kind] (a chip's cross).
  ReelsPicks without(ReelsPickKind kind, String id) => withKind(kind, <IdLabel>[
    for (final IdLabel i in of(kind))
      if (i.id != id) i,
  ]);

  /// Copy with the picks of [kind] replaced by [items] (repeated ids are
  /// kept once, first one wins).
  ReelsPicks withKind(ReelsPickKind kind, List<IdLabel> items) {
    final Set<String> seen = <String>{};
    final List<IdLabel> list = <IdLabel>[
      for (final IdLabel i in items)
        if (seen.add(i.id)) IdLabel(i.id, i.label),
    ];
    return ReelsPicks(
      performers: kind == ReelsPickKind.performer ? list : performers,
      studios: kind == ReelsPickKind.studio ? list : studios,
      groups: kind == ReelsPickKind.group ? list : groups,
      tags: kind == ReelsPickKind.tag ? list : tags,
    );
  }

  /// One any-match criterion per kind that has picks (Q1 A).
  List<Criterion> criteria() => <Criterion>[
    for (final ReelsPickKind k in ReelsPickKind.values)
      if (of(k).isNotEmpty)
        IdsCriterion(
          id: k.field,
          hierarchical: k.hierarchical,
          modifier: CriterionModifier.includes,
          items: List<IdLabel>.of(of(k)),
          depth: k.hierarchical ? 0 : null,
          targetEntity: k.entity,
        ),
  ];

  /// [base] (the saved filter with the quick criteria) narrowed by the
  /// picks (Q3 A): the picks at the top level, [base] in an `AND`
  /// sub-filter; [base] alone when nothing is picked, the picks alone
  /// when [base] is empty.
  ObjectFilter narrow(ObjectFilter base) {
    if (isEmpty) return base;
    return ObjectFilter(FilterEntity.scene, <Criterion>[
      ...criteria(),
      if (!base.isEmpty) SubFilterCriterion(id: 'AND', filter: base),
    ]);
  }

  /// Stored JSON text; null when nothing is picked (removes the key).
  String? toStored() => isEmpty
      ? null
      : jsonEncode(<String, Object?>{
          for (final ReelsPickKind k in ReelsPickKind.values)
            if (of(k).isNotEmpty)
              k.field: <Map<String, String>>[
                for (final IdLabel i in of(k))
                  <String, String>{'id': i.id, 'label': i.label ?? i.id},
              ],
        });

  /// Reads [toStored]; anything unreadable is dropped (no picks).
  factory ReelsPicks.fromStored(Object? raw) {
    if (raw is! String) return none;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return none;
    }
    if (decoded is! Map) return none;
    List<IdLabel> list(Object? v) => <IdLabel>[
      if (v is List)
        for (final Object? e in v)
          if (e is Map && e['id'] is String)
            IdLabel(e['id'] as String, e['label']?.toString()),
    ];
    ReelsPicks out = none;
    for (final ReelsPickKind k in ReelsPickKind.values) {
      out = out.withKind(k, list(decoded[k.field]));
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is ReelsPicks &&
      _same(other.performers, performers) &&
      _same(other.studios, studios) &&
      _same(other.groups, groups) &&
      _same(other.tags, tags);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(performers),
    Object.hashAll(studios),
    Object.hashAll(groups),
    Object.hashAll(tags),
  );

  @override
  String toString() =>
      'ReelsPicks(performers=${performers.map((IdLabel i) => i.id)}, '
      'studios=${studios.map((IdLabel i) => i.id)}, '
      'groups=${groups.map((IdLabel i) => i.id)}, '
      'tags=${tags.map((IdLabel i) => i.id)})';
}

bool _same(List<IdLabel> a, List<IdLabel> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
