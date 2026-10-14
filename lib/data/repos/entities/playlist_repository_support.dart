// Playlist filter shaping and Watch later repair (the D104 review's N1-N3
// work), kept beside [PlaylistRepository] but out of its file so both stay
// under the architecture size cap. This is a part of the repository
// library: it shares its imports and private names.
part of 'playlist_repository.dart';

/// [repo]'s [withoutPlaylists]: [filter] (a GroupFilterType) that also
/// leaves out the root and every playlist (D104 8); unchanged when there
/// are none, the read failed, or no safe shape is left.
///
/// Stash v0.31.1 builds the same joins for the same relation at more than
/// one level of a filter and drops or errors on one of them, so the app's
/// `tags` / `containing_groups` criteria must never share a relation with
/// a user criterion:
/// * no top-level `OR`: the app's criteria go flat next to the user's
///   keys. A user `tags` criterion is merged into (our tag added to its
///   EXCLUDES value, or to its `excludes` list for INCLUDES/INCLUDES_ALL);
///   one directly under a nested `AND` is merged where it is. With a user
///   `containing_groups`/`sub_groups` anywhere, ours is dropped and the
///   tag alone hides (every playlist carries it).
/// * a top-level `OR`: `{user, OR: other}` means user OR other, so the
///   user filter stays under `AND`; when it carries relations of its own
///   that nesting would collide, and hiding is given up (playlists show)
///   rather than returning wrong rows or an SQL error.
Future<Map<String, dynamic>?> _withoutPlaylists(
  PlaylistRepository repo,
  Map<String, dynamic>? filter,
) async {
  if (repo.isScoped(filter)) return filter;
  final Map<String, dynamic>? hidden = await repo.hiddenClause();
  if (hidden == null) return filter;
  if (filter == null || filter.isEmpty) {
    final Map<String, dynamic> out = Map<String, dynamic>.of(hidden);
    repo._scoped[out] = true;
    return out;
  }
  final Map<String, dynamic>? ourTags =
      hidden['tags'] as Map<String, dynamic>?;
  final Map<String, dynamic>? ourGroups =
      hidden['containing_groups'] as Map<String, dynamic>?;
  if (filter.containsKey('OR')) {
    if (_hasKey(filter, 'tags') ||
        _hasKey(filter, 'containing_groups') ||
        _hasKey(filter, 'sub_groups')) {
      return filter;
    }
    final Map<String, dynamic> out = <String, dynamic>{
      'AND': filter,
      ...hidden,
    };
    repo._scoped[out] = true;
    return out;
  }
  final String? tagId = ourTags == null
      ? null
      : (ourTags['value'] as List<dynamic>).first as String;
  Map<String, dynamic> out = Map<String, dynamic>.of(filter);
  bool added = false;
  if (tagId != null) {
    final List<List<String>> paths = _keyPaths(filter, 'tags');
    if (paths.isEmpty) {
      out['tags'] = ourTags;
      added = true;
    } else if (paths.length == 1) {
      final List<String> path = paths.single;
      final Object? criterion = _at(filter, path);
      if (_withTag(criterion, tagId) != null) {
        if ((path.contains('NOT') || path.contains('OR')) &&
            (criterion as Map)['modifier'] == 'EXCLUDES') {
          // A user EXCLUDES under `NOT`/`OR` must not take our tag:
          // adding it changes the clause's meaning and silently returns
          // wrong rows (R3-1). Their rows stay right; the root may show,
          // and the groups clause below still hides the playlists.
        } else if (path.length == 1) {
          out['tags'] = _withTag(criterion, tagId);
          added = true;
        } else if (path[path.length - 2] == 'AND') {
          out = _withTagAt(filter, tagId);
          added = true;
        } else {
          // Under `NOT`/`OR` the user's criterion causes no join
          // collision (checked on 7777).
          out['tags'] = ourTags;
          added = true;
        }
      }
    }
    // Two or more user `tags` criteria: leaving ours out is the only shape
    // that cannot drop one of theirs; the root may still hide.
  }
  if (ourGroups != null &&
      !_hasKey(filter, 'containing_groups') &&
      !_hasKey(filter, 'sub_groups')) {
    out['containing_groups'] = ourGroups;
    added = true;
  }
  if (!added) return filter;
  repo._scoped[out] = true;
  return out;
}

/// Whether any map or list inside [node] has a [key].
bool _hasKey(Object? node, String key) {
  if (node is Map) {
    for (final MapEntry<Object?, Object?> e in node.entries) {
      if (e.key.toString() == key || _hasKey(e.value, key)) return true;
    }
  } else if (node is List) {
    for (final Object? v in node) {
      if (_hasKey(v, key)) return true;
    }
  }
  return false;
}

/// The key paths to every [key] inside [node] (e.g. `[AND, tags]`).
List<List<String>> _keyPaths(
  Object? node,
  String key, [
  List<String> path = const <String>[],
]) {
  final List<List<String>> out = <List<String>>[];
  if (node is Map) {
    for (final MapEntry<Object?, Object?> e in node.entries) {
      final String k = e.key.toString();
      final List<String> here = <String>[...path, k];
      if (k == key) out.add(here);
      out.addAll(_keyPaths(e.value, key, here));
    }
  } else if (node is List) {
    for (final Object? v in node) {
      out.addAll(_keyPaths(v, key, path));
    }
  }
  return out;
}

/// The value at [path], or null.
Object? _at(Object? node, List<String> path) {
  Object? cur = node;
  for (final String k in path) {
    if (cur is! Map) return null;
    cur = cur[k];
  }
  return cur;
}

/// [criterion] (a user `tags`) with [tagId] added, or null when its
/// modifier leaves no place for another id.
Map<String, dynamic>? _withTag(Object? criterion, String tagId) {
  if (criterion is! Map) return null;
  final Object? modifier = criterion['modifier'];
  final Map<String, dynamic> out = <String, dynamic>{};
  criterion.forEach((Object? k, Object? v) => out['$k'] = v);
  if (modifier == 'EXCLUDES') {
    final List<String> value = _ids(out['value']);
    if (!value.contains(tagId)) out['value'] = <String>[...value, tagId];
    return out;
  }
  if (modifier == 'INCLUDES' || modifier == 'INCLUDES_ALL') {
    final List<String> excludes = _ids(out['excludes']);
    if (!excludes.contains(tagId)) {
      out['excludes'] = <String>[...excludes, tagId];
    }
    return out;
  }
  return null;
}

/// A copy of [node] with its single `tags` criterion merged, so the
/// caller's filter is never changed.
Map<String, dynamic> _withTagAt(
  Map<Object?, Object?> node,
  String tagId,
) {
  final Map<String, dynamic> out = <String, dynamic>{};
  for (final MapEntry<Object?, Object?> e in node.entries) {
    final String k = e.key.toString();
    final Object? v = e.value;
    if (k == 'tags') {
      out[k] = _withTag(v, tagId) ?? v;
    } else if (v is Map) {
      out[k] = _withTagAt(v, tagId);
    } else {
      out[k] = v;
    }
  }
  return out;
}

List<String> _ids(Object? list) => list is List
    ? <String>[for (final Object? v in list) '$v']
    : const <String>[];

/// Two devices' first saves can each create a Watch later. The lowest
/// captioned id wins: the others' videos are moved into it with one
/// `scenesUpdate` (appended after the winner's highest number, in their
/// old order; R3-3), the extras are left in place and empty (never
/// deleted; discovery hides an emptied extra), and the cached id follows
/// (N2). Runs on every ensure, so a video saved into a losing list after
/// an earlier merge is moved too.
Future<void> _mergeWatchLaters(
  PlaylistRepository repo,
  String rootId,
  String? tagId,
) async {
  final Result<List<String>> r = await repo._run<List<String>>(
    documentNodeQueryPlaylistRoot,
    'PlaylistRoot',
    <String, dynamic>{'id': rootId},
    (Map<String, dynamic> d) {
      final Object? g = d['findGroup'];
      if (g is! Map<String, dynamic>) return <String>[];
      final List<String> ids = <String>[
        for (final dynamic s
            in (g['sub_groups'] as List<dynamic>? ?? <Object>[]))
          if ((s as Map<String, dynamic>)['description'] ==
              PlaylistNames.watchLaterCaption)
            ((s['group'] as Map<String, dynamic>)['id']) as String,
      ];
      ids.sort((String a, String b) => _idNum(a).compareTo(_idNum(b)));
      return ids;
    },
  );
  final List<String> ids = r.valueOrNull ?? const <String>[];
  if (ids.length < 2) return;
  final String champion = ids.first;
  // The moved videos go after the champion's highest number, in the
  // losers' order: their old numbers interleave with the champion's, and
  // a null number would jump to the top (R3-3).
  final Result<int> base = await repo.nextIndex(champion);
  if (base is! Ok<int>) return; // A failed read: the next ensure retries.
  int at = base.value;
  final List<MembershipChange> moves = <MembershipChange>[];
  for (final String other in ids.skip(1)) {
    final Result<List<(String, int?)>> scenes = await _scenesIn(repo, other);
    for (final (String, int?) scene
        in scenes.valueOrNull ?? const <(String, int?)>[]) {
      moves.add(
        MembershipChange(
          scene.$1,
          drop: <String>{other},
          add: <String, int>{champion: at++},
        ),
      );
    }
  }
  if (moves.isNotEmpty) await repo.apply(moves);
  final PlaylistIds? cached = await repo.idStore?.read();
  await repo.idStore?.write(
    PlaylistIds(
      tagId: cached?.tagId ?? tagId,
      rootId: cached?.rootId ?? rootId,
      watchLaterId: champion,
    ),
  );
}

/// Links [l]'s orphans back into the root, page by page until none are
/// left (N3), and returns the layout read afterwards. Only an ensure that
/// (re)created the root calls this (R3-5): an ensure that found a root
/// never pulls back a playlist the owner moved out in the web UI.
Future<Result<PlaylistLayout>> _relinkOrphans(
  PlaylistRepository repo,
  String rootId,
  PlaylistLayout l,
) async {
  for (;;) {
    if (l.orphans.isEmpty) return Ok<PlaylistLayout>(l);
    bool linked = false;
    for (final PlaylistInfo o in l.orphans) {
      final Result<bool> w = await repo._run<bool>(
        documentNodeMutationPlaylistGroupUpdate,
        'PlaylistGroupUpdate',
        <String, dynamic>{
          'input': <String, dynamic>{
            'id': o.id,
            'containing_groups': <Map<String, dynamic>>[
              <String, dynamic>{
                'group_id': rootId,
                if (o.name.toLowerCase() ==
                    PlaylistNames.watchLater.toLowerCase())
                  'description': PlaylistNames.watchLaterCaption,
              },
            ],
          },
        },
        (Map<String, dynamic> d) => true,
        mutation: true,
      );
      if (w.isOk) linked = true;
    }
    if (!linked) return Ok<PlaylistLayout>(l);
    final Result<PlaylistLayout> read = await repo.layout(refresh: true);
    switch (read) {
      case Ok<PlaylistLayout>(:final PlaylistLayout value):
        l = value;
      case Err<PlaylistLayout>(:final Failure failure):
        return Err<PlaylistLayout>(failure);
    }
  }
}

/// Every scene of playlist [listId] with its number, read in pages of
/// [PlaylistRepository.chunk] (no play-count filter; used to merge
/// duplicate Watch laters).
Future<Result<List<(String, int?)>>> _scenesIn(
  PlaylistRepository repo,
  String listId,
) async {
  final List<(String, int?)> out = <(String, int?)>[];
  for (int page = 1; ; page++) {
    final Result<(List<(String, int?)>, int)> r =
        await repo._run<(List<(String, int?)>, int)>(
          documentNodeQueryPlaylistWatched,
          'PlaylistWatched',
          <String, dynamic>{
            'scene_filter': PlaylistRepository.sceneFilterOf(listId),
            'page': page,
            'per_page': PlaylistRepository.chunk,
          },
          (Map<String, dynamic> d) {
            final Map<String, dynamic> f =
                d['findScenes'] as Map<String, dynamic>;
            final List<dynamic> scenes = f['scenes'] as List<dynamic>;
            return (
              <(String, int?)>[
                for (final dynamic s in scenes)
                  (
                    (s as Map<String, dynamic>)['id'] as String,
                    PlaylistRepository._linksOf(
                      <dynamic>[s],
                    )[s['id']]?[listId],
                  ),
              ],
              (f['count'] as num?)?.toInt() ?? 0,
            );
          },
        );
    switch (r) {
      case Ok<(List<(String, int?)>, int)>(:final value):
        out.addAll(value.$1);
        if (value.$1.isEmpty || out.length >= value.$2) {
          return Ok<List<(String, int?)>>(out);
        }
      case Err<(List<(String, int?)>, int)>(:final Failure failure):
        return Err<List<(String, int?)>>(failure);
    }
  }
}

int _idNum(Object? id) =>
    int.tryParse('$id'.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
