/// What search means by "the best answer" (D87.2, review S1/S3): name
/// ranking inside a kind, the top result, and the scene reads by id that
/// make a name search find that person's, studio's, tag's or group's
/// scenes (Stash's scene `q` never looks at those names).
///
/// Pure functions; no I/O.
library;

import '../../browse/domain/criterion.dart';
import '../../browse/domain/criterion_modifier.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';

/// Kinds a top result can be, in tie-break order.
const List<BrowseKind> searchTopKinds = <BrowseKind>[
  BrowseKind.performer,
  BrowseKind.studio,
  BrowseKind.tag,
  BrowseKind.group,
];

/// How well [name] matches [q], ignoring case: 0 the same name, 1 the name
/// starts with it, 2 a later word of the name starts with it; null
/// otherwise. O(len(name)).
int? searchNameRank(String name, String q) {
  final String n = name.trim().toLowerCase();
  final String t = q.trim().toLowerCase();
  if (t.isEmpty || n.isEmpty) return null;
  if (n == t) return 0;
  if (n.startsWith(t)) return 1;
  for (final String w in n.split(RegExp(r'[\s\-_.,&/]+')).skip(1)) {
    if (w.startsWith(t)) return 2;
  }
  return null;
}

/// [items] with names matching [q] first (exact, then prefix, then word
/// prefix), the rest after them; the server's order is kept inside each
/// band (stable). O(n log n) on the ≤ 8 items of a group.
List<BrowseItem> searchRanked(List<BrowseItem> items, String q) {
  final List<(int, int, BrowseItem)> keyed = <(int, int, BrowseItem)>[
    for (int i = 0; i < items.length; i++)
      (searchNameRank(items[i].title, q) ?? 3, i, items[i]),
  ];
  keyed.sort(
    ((int, int, BrowseItem) a, (int, int, BrowseItem) b) =>
        a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2,
  );
  return <BrowseItem>[for (final (_, _, BrowseItem it) in keyed) it];
}

/// The top result for [q] among the performer, studio, tag and group
/// answers: the best name match — exact, then the whole name's start, then
/// the start of a later word, so "rook" also finds "D. Rook" (D87.2 match
/// rule, review r1 #4). Ties go to [searchTopKinds] order, then the
/// server's order. Null when no name matches.
BrowseItem? searchTopPick(Map<BrowseKind, List<BrowseItem>> byKind, String q) {
  BrowseItem? best;
  int bestRank = 3;
  for (final BrowseKind k in searchTopKinds) {
    for (final BrowseItem it in byKind[k] ?? const <BrowseItem>[]) {
      final int? r = searchNameRank(it.title, q);
      if (r != null && r < bestRank) {
        best = it;
        bestRank = r;
      }
    }
  }
  return best;
}

/// The scene criterion "linked to [entity]" (performers / studios / tags /
/// groups INCLUDES its id). Studio, tag and group use depth 0 (only that
/// one), the same as their page's default.
Criterion searchEntityCriterion(BrowseItem entity) {
  final (String field, FilterEntity target, bool tree) = switch (entity.kind) {
    BrowseKind.performer => ('performers', FilterEntity.performer, false),
    BrowseKind.studio => ('studios', FilterEntity.studio, true),
    BrowseKind.tag => ('tags', FilterEntity.tag, true),
    _ => ('groups', FilterEntity.group, true),
  };
  return IdsCriterion(
    id: field,
    hierarchical: tree,
    modifier: CriterionModifier.includes,
    items: <IdLabel>[IdLabel(entity.id, entity.title)],
    depth: tree ? 0 : null,
    targetEntity: target,
  );
}

/// Newest first: the order of scenes (and other media) in search.
const SortSpec searchNewestFirst = SortSpec('date', SortDirection.desc);

/// "Scenes with X": [entity]'s scenes read by id, newest first. The id
/// criterion is the list's fixed base ([BrowseQuery.baseFilter]), so the
/// Filter window starts empty and "Clear all" keeps it (review r2 P2-1).
BrowseQuery searchScenesWith(BrowseItem entity) => BrowseQuery(
  kind: BrowseKind.scene,
  baseFilter: ObjectFilter(FilterEntity.scene, <Criterion>[
    searchEntityCriterion(entity),
  ]),
  sort: searchNewestFirst,
);

/// Scenes whose title has every word of [q], or that are linked to
/// [entity]: the Scenes chip once a name matched, so its count and list
/// include her scenes (checked on the v0.31.1 fixture: nested OR works,
/// "D. Rook" → 4). Replaces the text-only read, whose `q` never sees names.
///
/// One word keeps "title or path has it" as before. With more words each
/// word is its own INCLUDES condition, ANDed: Stash's INCLUDES matches ANY
/// word of one value, so a raw multi-word value widens — "beacon m"
/// matched the whole library (review r1 #4) — and string criteria have no
/// all-words modifier. The words cannot be ANDed alongside the union's OR:
/// Stash rejects a level carrying both ("cannot have AND and OR in the
/// same filter", checked on 127.0.0.1:7777), so the multi-word union is
/// the entity OR the title having every word; the plain `q` read (title
/// and path, all words) still narrows text-only searches.
ObjectFilter searchUnionFilter(String q, BrowseItem entity) {
  final List<String> words = q
      .trim()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList(growable: false);
  StringCriterion text(String field, String value) => StringCriterion(
    id: field,
    modifier: CriterionModifier.includes,
    value: value,
  );
  if (words.length < 2) {
    final String word = words.isEmpty ? q.trim() : words.first;
    return ObjectFilter(FilterEntity.scene, <Criterion>[
      text('title', word),
      SubFilterCriterion(
        id: 'OR',
        filter: ObjectFilter(FilterEntity.scene, <Criterion>[
          text('path', word),
          SubFilterCriterion(
            id: 'OR',
            filter: ObjectFilter(FilterEntity.scene, <Criterion>[
              searchEntityCriterion(entity),
            ]),
          ),
        ]),
      ),
    ]);
  }
  ObjectFilter titleAllWords(int i) =>
      ObjectFilter(FilterEntity.scene, <Criterion>[
        text('title', words[i]),
        if (i + 1 < words.length)
          SubFilterCriterion(id: 'AND', filter: titleAllWords(i + 1)),
      ]);
  return ObjectFilter(FilterEntity.scene, <Criterion>[
    searchEntityCriterion(entity),
    SubFilterCriterion(id: 'OR', filter: titleAllWords(0)),
  ]);
}

/// Order of each kind's results: media newest first (S3), markers by when
/// they were made; people, studios, tags and groups by how many scenes
/// they have (the likeliest answer first; ranking by name happens on top).
SortSpec searchSortFor(BrowseKind kind) => switch (kind) {
  BrowseKind.scene ||
  BrowseKind.gallery ||
  BrowseKind.image => searchNewestFirst,
  BrowseKind.marker => const SortSpec('created_at', SortDirection.desc),
  _ => const SortSpec('scenes_count', SortDirection.desc),
};

/// The list a kind chip shows for [q] (and its "All" link): the kind with
/// the text, or, for scenes once [top] matched, [searchUnionFilter]. An
/// empty [q] is the whole kind ("Search in" before typing).
BrowseQuery searchQueryFor(BrowseKind kind, String q, {BrowseItem? top}) {
  if (kind == BrowseKind.scene && top != null && q.trim().isNotEmpty) {
    // The union is the list's fixed, invisible base (review r2 P2-1).
    return BrowseQuery(
      kind: kind,
      baseFilter: searchUnionFilter(q.trim(), top),
      sort: searchNewestFirst,
    );
  }
  return BrowseQuery(kind: kind, q: q.trim(), sort: searchSortFor(kind));
}

/// [q] with the part that matches [name]'s letters marked: (before, match,
/// after); null when [name] does not contain [q]. For bold suggestion
/// text (S6).
(String, String, String)? searchMatchSpan(String name, String q) {
  final String t = q.trim().toLowerCase();
  if (t.isEmpty) return null;
  final int at = name.toLowerCase().indexOf(t);
  if (at < 0) return null;
  return (
    name.substring(0, at),
    name.substring(at, at + t.length),
    name.substring(at + t.length),
  );
}
