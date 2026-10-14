/// The tag tagger's save (D17; Stash web UI `TagTagger` "Update Tag"): a
/// stash-box tag's values the user keeps, turned into a `tagUpdate`
/// input. The stash ID of the endpoint is always written; name,
/// description, aliases and parent only when offered and kept.
///
/// Differences from the web UI, on purpose: aliases are added to the
/// tag's own (the web UI replaces them, losing the user's), and a parent
/// that is not in the library is named but not created (the web UI can
/// create it; here it is left to the tag editor).
library;

import '../../../data/repos/entities/entity_repositories.dart'
    show ScrapedTagMatch, TaggerItem, TaggerStashId;

/// Values of a stash-box tag the save can take.
enum TagMatchField { name, description, aliases, parent }

/// The fields worth offering for [match] onto [tag]: only those that
/// would change something.
List<TagMatchField> tagMatchFields(TaggerItem tag, ScrapedTagMatch match) {
  final String? desc = match.description?.trim();
  return <TagMatchField>[
    if (match.name.trim().isNotEmpty && match.name != tag.name)
      TagMatchField.name,
    if (desc != null && desc.isNotEmpty && desc != (tag.description ?? ''))
      TagMatchField.description,
    if (_newAliases(tag, match).isNotEmpty) TagMatchField.aliases,
    if (match.parentStoredId != null &&
        !tag.parentIds.contains(match.parentStoredId) &&
        match.parentStoredId != tag.id)
      TagMatchField.parent,
  ];
}

List<String> _newAliases(TaggerItem tag, ScrapedTagMatch match) {
  final Set<String> have = <String>{
    tag.name.toLowerCase(),
    match.name.toLowerCase(),
    for (final String a in tag.aliases) a.toLowerCase(),
  };
  final List<String> out = <String>[];
  for (final String a in match.aliases) {
    final String t = a.trim();
    if (t.isNotEmpty && have.add(t.toLowerCase())) out.add(t);
  }
  return out;
}

/// The `TagUpdateInput` (no `id`) for saving [match] onto [tag] from
/// [endpoint] with the [kept] fields, at [now] (the stash ID's
/// `updated_at`). Other endpoints' stash IDs stay; this endpoint's is
/// replaced.
Map<String, Object?> tagMatchInput(
  TaggerItem tag,
  ScrapedTagMatch match,
  String endpoint,
  Set<TagMatchField> kept,
  DateTime now,
) {
  final Set<TagMatchField> offered = tagMatchFields(tag, match).toSet();
  bool take(TagMatchField f) => offered.contains(f) && kept.contains(f);
  final String name = take(TagMatchField.name) ? match.name : tag.name;
  final List<String> aliases = <String>[
    for (final String a in tag.aliases)
      if (a.toLowerCase() != name.toLowerCase()) a,
    if (take(TagMatchField.aliases)) ..._newAliases(tag, match),
  ];
  final String? remote = match.remoteId;
  return <String, Object?>{
    if (name != tag.name) 'name': name,
    if (take(TagMatchField.description)) 'description': match.description,
    // A new name equal to one of the aliases drops that alias.
    if (take(TagMatchField.aliases) || name != tag.name) 'aliases': aliases,
    if (take(TagMatchField.parent))
      'parent_ids': <String>[...tag.parentIds, match.parentStoredId!],
    'stash_ids': <Map<String, Object?>>[
      for (final TaggerStashId s in tag.stashIds)
        if (s.endpoint != endpoint) s.toJson(),
      if (remote != null && remote.isNotEmpty)
        <String, Object?>{
          'endpoint': endpoint,
          'stash_id': remote,
          'updated_at': now.toUtc().toIso8601String(),
        },
    ],
  };
}

/// Scene ids in chunks of at most [size] (one stash-box match request
/// each). O(n).
List<List<String>> chunkIds(List<String> ids, int size) => <List<String>>[
  for (int i = 0; i < ids.length; i += size)
    ids.sublist(i, i + size > ids.length ? ids.length : i + size),
];
