import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/__generated/operations/entities/playlists.graphql.dart';
import 'playlist_delete_documents.dart';
import 'entity_repository.dart' show runRawOperation;
import 'playlist_models.dart';

export 'playlist_models.dart';
part 'playlist_repository_support.dart';
part 'playlist_repository_delete.dart';

/// Reads and writes of the playlist convention (D104). Session-scoped like
/// the other repositories; callers send writes through `session.mutate`.
///
/// Discovery ([layout]) is memoized per session and drops on any write
/// that changes the layout; [refresh] reads it again (a playlist screen
/// opening, pull to refresh) so web UI edits show up. Everything found is
/// found by relation, not by name, whenever a name can be edited:
/// * the root: the tagged group that sits in no other group (lowest id
///   wins), else the top-level group named "Playlists";
/// * Watch later: the sub-group whose link caption is `watch-later`, else
///   the one named "Watch later";
/// * a playlist: any sub-group of the root.
///
/// Scale: every call reads or writes one playlist's rows (a group filter
/// on the link table's primary key) or a bounded list of scene ids; the
/// library size never matters.
class PlaylistRepository {
  PlaylistRepository(this._client, {this.log});

  final GraphQLClient _client;
  final RedactingLogger? log;

  Future<Result<PlaylistLayout>>? _layout;

  /// Per-server cache of the tag, root and Watch later ids (set by the
  /// feature layer); null keeps everything in memory only.
  PlaylistIdStore? idStore;

  /// Scenes per request when links are read or written in one go.
  static const int chunk = 500;

  // ------------------------------------------------------------ reading

  /// The convention as the server has it now (memoized; failures are not
  /// kept).
  Future<Result<PlaylistLayout>> layout({bool refresh = false}) {
    if (refresh) _layout = null;
    final Future<Result<PlaylistLayout>> f = _layout ??= _discover();
    unawaited(
      f.then((Result<PlaylistLayout> r) {
        if (!r.isOk && identical(_layout, f)) _layout = null;
      }),
    );
    return f;
  }

  /// Drops the memo (a write changed the layout).
  void invalidate() => _layout = null;

  /// The plain GroupFilterType criteria that leave out the root and every
  /// playlist: `tags EXCLUDES [tag]` and `containing_groups EXCLUDES [root]
  /// depth -1`. Null when there are none (or the read failed: the Groups
  /// list then shows as it would without playlists). Never `NOT`/`OR`: the
  /// server rejects `NOT` next to `AND`, and fails on a hierarchical
  /// `containing_groups` inside `NOT`.
  Future<Map<String, dynamic>?> hiddenClause() async {
    final Result<PlaylistLayout> r = await layout();
    final PlaylistLayout? l = r.valueOrNull;
    if (l == null) return null;
    final String? tag = l.tagId;
    final String? root = l.rootId;
    if (tag == null && root == null) return null;
    return <String, dynamic>{
      if (tag != null)
        'tags': <String, dynamic>{
          'value': <String>[tag],
          'modifier': 'EXCLUDES',
        },
      if (root != null)
        'containing_groups': <String, dynamic>{
          'value': <String>[root],
          'modifier': 'EXCLUDES',
          'depth': -1,
        },
    };
  }

  /// Filters that already carry the playlist exclusion.
  final Expando<bool> _scoped = Expando<bool>('playlist-scoped');

  /// Whether [filter] came out of [withoutPlaylists].
  bool isScoped(Map<String, dynamic>? filter) =>
      filter != null && _scoped[filter] == true;

  /// [filter] (a GroupFilterType) that also leaves out the root and every
  /// playlist (D104 8); unchanged when there are none, the read failed, or
  /// no safe shape is left. The merge rules live in the part file (N1).
  Future<Map<String, dynamic>?> withoutPlaylists(
    Map<String, dynamic>? filter,
  ) => _withoutPlaylists(this, filter);

  Future<Result<List<Map<String, dynamic>>>> _tags({
    Map<String, dynamic>? filter,
    List<String>? ids,
  }) => _run<List<Map<String, dynamic>>>(
    documentNodeQueryPlaylistFindTags,
    'PlaylistFindTags',
    <String, dynamic>{'tag_filter': ?filter, 'ids': ?ids},
    (Map<String, dynamic> d) => <Map<String, dynamic>>[
      for (final dynamic t
          in (d['findTags'] as Map<String, dynamic>)['tags'] as List<dynamic>)
        t as Map<String, dynamic>,
    ],
  );

  static bool _marked(Object? text, String marker) =>
      text is String && text.startsWith(marker);

  Future<Result<PlaylistLayout>> _discover() async {
    final PlaylistIds? cached = await idStore?.read();

    // 1. The tag: the cached id if it still exists, else by name with the
    // app's marker (never the owner's own "Playlist" tag).
    String? tagId;
    if (cached?.tagId != null) {
      final Result<List<Map<String, dynamic>>> r = await _tags(
        ids: <String>[cached!.tagId!],
      );
      if (r case Err<List<Map<String, dynamic>>>(:final Failure failure)) {
        return Err<PlaylistLayout>(failure);
      }
      final List<Map<String, dynamic>> rows = r.valueOrNull!;
      if (rows.isNotEmpty) tagId = rows.first['id'] as String;
    }
    if (tagId == null) {
      // EQUALS on the two known names (N3): a name INCLUDES search over a
      // long list of "Playlist*" tags could page the app's own tag off and
      // make a second one.
      for (final String name in <String>[
        PlaylistNames.tag,
        PlaylistNames.tagAlt,
      ]) {
        final Result<List<Map<String, dynamic>>> r = await _tags(
          filter: <String, dynamic>{
            'name': <String, dynamic>{'value': name, 'modifier': 'EQUALS'},
          },
        );
        if (r case Err<List<Map<String, dynamic>>>(:final Failure failure)) {
          return Err<PlaylistLayout>(failure);
        }
        for (final Map<String, dynamic> t in r.valueOrNull!) {
          if (_marked(t['description'], PlaylistNames.tagMarker)) {
            tagId = t['id'] as String;
            break;
          }
        }
        if (tagId != null) break;
      }
    }

    // 2. The root: the cached id if it still exists; else a top-level
    // group that carries the tag and the app's marker, else one with the
    // marker named "Playlists". The other tagged top-level groups are
    // orphans (playlists left outside the root); they are listed whether
    // or not the root exists, and only an ensure that (re)created the
    // root links them back (N3, R3-5).
    String? rootId;
    final List<PlaylistInfo> orphans = <PlaylistInfo>[];
    if (cached?.rootId != null) {
      final Result<List<Map<String, dynamic>>> r = await _groups(
        ids: <String>[cached!.rootId!],
      );
      if (r case Err<List<Map<String, dynamic>>>(:final Failure failure)) {
        return Err<PlaylistLayout>(failure);
      }
      if (r.valueOrNull!.isNotEmpty) rootId = cached.rootId;
    }
    if (tagId != null) {
      final Result<List<Map<String, dynamic>>> r = await _groups(
        filter: <String, dynamic>{
          'tags': <String, dynamic>{
            'value': <String>[tagId],
            'modifier': 'INCLUDES',
            'depth': 0,
          },
          'containing_group_count': <String, dynamic>{
            'value': 0,
            'modifier': 'EQUALS',
          },
        },
      );
      if (r case Err<List<Map<String, dynamic>>>(:final Failure failure)) {
        return Err<PlaylistLayout>(failure);
      }
      final List<Map<String, dynamic>> rows = r.valueOrNull!;
      if (rootId == null) {
        for (final Map<String, dynamic> g in rows) {
          if (_marked(g['synopsis'], PlaylistNames.rootMarker)) {
            rootId = g['id'] as String;
            break;
          }
        }
      }
      for (final Map<String, dynamic> g in rows) {
        // A second marked root (a two-device first-save race) is not an
        // orphan playlist: never adopt it (R3-5).
        if (g['id'] == rootId ||
            _marked(g['synopsis'], PlaylistNames.rootMarker)) {
          continue;
        }
        orphans.add(
          PlaylistInfo(
            id: g['id'] as String,
            name: g['name'] as String,
            sceneCount: (g['scene_count'] as num?)?.toInt() ?? 0,
            tagIds: <String>[tagId],
          ),
        );
      }
    }
    if (rootId == null) {
      final Result<List<Map<String, dynamic>>> r = await _groups(
        filter: <String, dynamic>{
          'name': <String, dynamic>{
            'value': PlaylistNames.root,
            'modifier': 'EQUALS',
          },
          'containing_group_count': <String, dynamic>{
            'value': 0,
            'modifier': 'EQUALS',
          },
        },
      );
      if (r case Err<List<Map<String, dynamic>>>(:final Failure failure)) {
        return Err<PlaylistLayout>(failure);
      }
      for (final Map<String, dynamic> g in r.valueOrNull!) {
        if (_marked(g['synopsis'], PlaylistNames.rootMarker)) {
          rootId = g['id'] as String;
          break;
        }
      }
    }
    if (rootId == null) {
      return Ok<PlaylistLayout>(PlaylistLayout(tagId: tagId, orphans: orphans));
    }

    // 3. The playlists: the root's sub-groups in the root's order. Watch
    // later: the cached id, else the caption, else the name.
    final String root = rootId;
    final Result<PlaylistLayout> full = await _run<PlaylistLayout>(
      documentNodeQueryPlaylistRoot,
      'PlaylistRoot',
      <String, dynamic>{'id': root},
      (Map<String, dynamic> d) {
        final Object? g = d['findGroup'];
        if (g is! Map<String, dynamic>) {
          return PlaylistLayout(tagId: tagId, orphans: orphans);
        }
        final List<PlaylistInfo> lists = <PlaylistInfo>[];
        final Set<int> captioned = <int>{};
        int? lowestCaption;
        int? byId;
        final List<dynamic> subs =
            (g['sub_groups'] as List<dynamic>?) ?? <Object>[];
        for (final dynamic s in subs) {
          final Map<String, dynamic> link = s as Map<String, dynamic>;
          final Map<String, dynamic> grp =
              link['group'] as Map<String, dynamic>;
          final List<String> tags = <String>[
            for (final dynamic t
                in (grp['tags'] as List<dynamic>? ?? <Object>[]))
              (t as Map)['id'] as String,
          ];
          lists.add(
            PlaylistInfo(
              id: grp['id'] as String,
              name: grp['name'] as String,
              sceneCount: (grp['scene_count'] as num?)?.toInt() ?? 0,
              // The app tag authorizes a delete, so with no app tag in the
              // layout nothing is tagged: Delete would be refused anyway
              // (D147 r2 P3-4).
              hasTag: tagId != null && tags.contains(tagId),
              tagIds: tags,
            ),
          );
          if ((link['description'] as String?) ==
              PlaylistNames.watchLaterCaption) {
            captioned.add(lists.length - 1);
            final int at = lists.length - 1;
            if (lowestCaption == null ||
                _idNum(grp['id']) < _idNum(lists[lowestCaption].id)) {
              lowestCaption = at;
            }
          }
          if (cached?.watchLaterId == grp['id']) byId ??= lists.length - 1;
        }
        // Two devices' first saves can leave two captioned Watch laters:
        // the lowest id wins everywhere, whatever a cache says (N2).
        int? watchAt = captioned.length > 1
            ? lowestCaption
            : (byId ?? lowestCaption);
        if (watchAt == null) {
          for (int i = 0; i < lists.length; i++) {
            if (lists[i].name.toLowerCase() ==
                PlaylistNames.watchLater.toLowerCase()) {
              watchAt = i;
              break;
            }
          }
        }
        final List<PlaylistInfo> ordered = <PlaylistInfo>[];
        for (int i = 0; i < lists.length; i++) {
          final PlaylistInfo p = lists[i];
          // An emptied duplicate Watch later (a merge left it behind) is
          // not a playlist the Saved screen should list (R3-3).
          if (p.sceneCount == 0 &&
              i != watchAt &&
              captioned.contains(i) &&
              captioned.length > 1) {
            continue;
          }
          final PlaylistInfo fixed = PlaylistInfo(
            id: p.id,
            name: p.name,
            sceneCount: p.sceneCount,
            hasTag: p.hasTag,
            tagIds: p.tagIds,
            isWatchLater: i == watchAt,
          );
          if (i == watchAt) {
            ordered.insert(0, fixed);
          } else {
            ordered.add(fixed);
          }
        }
        return PlaylistLayout(
          tagId: tagId,
          rootId: root,
          rootTagIds: <String>[
            for (final dynamic t in (g['tags'] as List<dynamic>? ?? <Object>[]))
              (t as Map)['id'] as String,
          ],
          playlists: ordered,
          orphans: orphans,
        );
      },
    );
    final PlaylistLayout? l = full.valueOrNull;
    if (l != null) {
      final PlaylistIds now = PlaylistIds(
        tagId: l.tagId,
        rootId: l.rootId,
        watchLaterId: l.watchLater?.id,
      );
      if (now != cached) unawaited(idStore?.write(now));
    }
    return full;
  }

  Future<Result<List<Map<String, dynamic>>>> _groups({
    Map<String, dynamic>? filter,
    List<String>? ids,
  }) => _run<List<Map<String, dynamic>>>(
    documentNodeQueryPlaylistFindGroups,
    'PlaylistFindGroups',
    <String, dynamic>{'group_filter': ?filter, 'ids': ?ids, 'per_page': 20},
    (Map<String, dynamic> d) => <Map<String, dynamic>>[
      for (final dynamic g
          in (d['findGroups'] as Map<String, dynamic>)['groups']
              as List<dynamic>)
        g as Map<String, dynamic>,
    ],
  );

  /// The current group links of [sceneIds] (scene id → group id → number),
  /// read in chunks of [chunk]. A scene that no longer exists is missing.
  Future<Result<Map<String, Map<String, int?>>>> sceneLinks(
    List<String> sceneIds,
  ) async {
    final Map<String, Map<String, int?>> out = <String, Map<String, int?>>{};
    for (int i = 0; i < sceneIds.length; i += chunk) {
      final List<String> ids = sceneIds.sublist(
        i,
        i + chunk > sceneIds.length ? sceneIds.length : i + chunk,
      );
      final Result<Map<String, Map<String, int?>>> r =
          await _run<Map<String, Map<String, int?>>>(
            documentNodeQueryPlaylistSceneGroups,
            'PlaylistSceneGroups',
            <String, dynamic>{'ids': ids, 'per_page': ids.length},
            (Map<String, dynamic> d) => _linksOf(
              ((d['findScenes'] as Map<String, dynamic>)['scenes']
                  as List<dynamic>),
            ),
          );
      switch (r) {
        case Ok<Map<String, Map<String, int?>>>(:final value):
          out.addAll(value);
        case Err<Map<String, Map<String, int?>>>(:final Failure failure):
          return Err<Map<String, Map<String, int?>>>(failure);
      }
    }
    return Ok<Map<String, Map<String, int?>>>(out);
  }

  static Map<String, Map<String, int?>> _linksOf(
    List<dynamic> scenes,
  ) => <String, Map<String, int?>>{
    for (final dynamic s in scenes)
      (s as Map<String, dynamic>)['id'] as String: <String, int?>{
        for (final dynamic g in (s['groups'] as List<dynamic>? ?? <Object>[]))
          ((g as Map)['group'] as Map)['id'] as String:
              (g['scene_index'] as num?)?.toInt(),
      },
  };

  /// The number a video added now gets in [listId]: highest + 1, or 1 for
  /// an empty playlist. One row is read (DESC puts empty numbers last).
  Future<Result<int>> nextIndex(String listId) => _run<int>(
    documentNodeQueryPlaylistLastIndex,
    'PlaylistLastIndex',
    <String, dynamic>{'scene_filter': sceneFilterOf(listId)},
    (Map<String, dynamic> d) {
      final Map<String, dynamic> f = d['findScenes'] as Map<String, dynamic>;
      final Map<String, Map<String, int?>> links = _linksOf(
        f['scenes'] as List<dynamic>,
      );
      final int? last = links.values.firstOrNull?[listId];
      if (last != null) return last + 1;
      // Rows exist but none is numbered: they count as 1..n once written.
      return ((f['count'] as num?)?.toInt() ?? 0) + 1;
    },
  );

  /// SceneFilterType of the videos of playlist [listId] (this group only).
  static Map<String, dynamic> sceneFilterOf(String listId) => <String, dynamic>{
    'groups': <String, dynamic>{
      'value': <String>[listId],
      'modifier': 'INCLUDES',
      'depth': 0,
    },
  };

  /// The played videos of playlist [listId] (play count above 0), all of
  /// them, read in pages of [chunk].
  Future<Result<List<WatchedScene>>> watchedIn(String listId) async {
    final List<WatchedScene> out = <WatchedScene>[];
    for (int page = 1; ; page++) {
      final Result<(List<WatchedScene>, int)> r =
          await _run<(List<WatchedScene>, int)>(
            documentNodeQueryPlaylistWatched,
            'PlaylistWatched',
            <String, dynamic>{
              'scene_filter': <String, dynamic>{
                ...sceneFilterOf(listId),
                'play_count': <String, dynamic>{
                  'value': 0,
                  'modifier': 'GREATER_THAN',
                },
              },
              'page': page,
              'per_page': chunk,
            },
            (Map<String, dynamic> d) {
              final Map<String, dynamic> f =
                  d['findScenes'] as Map<String, dynamic>;
              final List<dynamic> scenes = f['scenes'] as List<dynamic>;
              return (
                <WatchedScene>[
                  for (final dynamic s in scenes)
                    WatchedScene(
                      sceneId: (s as Map<String, dynamic>)['id'] as String,
                      sceneIndex: _linksOf(<dynamic>[s])[s['id']]?[listId],
                      playCount: (s['play_count'] as num?)?.toInt() ?? 0,
                      resumeSeconds:
                          (s['resume_time'] as num?)?.toDouble() ?? 0,
                    ),
                ],
                (f['count'] as num?)?.toInt() ?? 0,
              );
            },
          );
      switch (r) {
        case Ok<(List<WatchedScene>, int)>(:final value):
          out.addAll(value.$1);
          if (value.$1.isEmpty || out.length >= value.$2) {
            return Ok<List<WatchedScene>>(out);
          }
        case Err<(List<WatchedScene>, int)>(:final Failure failure):
          return Err<List<WatchedScene>>(failure);
      }
    }
  }

  // ------------------------------------------------------------ writing

  /// Makes sure the tag, the root and (with [watchLater]) Watch later
  /// exist, creating only what is missing, and returns the new layout.
  /// Callers send it through `session.mutate`. The layout is read again
  /// first, so a second device that created them a moment earlier is
  /// honored: a tag-name conflict re-reads instead of failing, and the
  /// lowest-id root and Watch later win. Only when this ensure itself
  /// (re)creates a deleted root does it link the tagged groups left
  /// without one back in, page by page (N3, R3-5). Two Watch laters are
  /// merged into the lowest-id one on every ensure (N2, R3-3).
  Future<Result<PlaylistLayout>> ensure({required bool watchLater}) async {
    Result<PlaylistLayout> read = await layout(refresh: true);
    PlaylistLayout l;
    switch (read) {
      case Ok<PlaylistLayout>(:final PlaylistLayout value):
        l = value;
      case Err<PlaylistLayout>(:final Failure failure):
        return Err<PlaylistLayout>(failure);
    }
    String? tagId = l.tagId;
    if (tagId == null) {
      final Result<String> t = await _createTag(PlaylistNames.tag);
      switch (t) {
        case Ok<String>(:final String value):
          tagId = value;
        case Err<String>(:final Failure failure):
          // A unique-name conflict: another device (or the owner's own
          // "Playlist" tag) got there first. Read again; if ours exists
          // now use it, else take the distinct name.
          final Result<PlaylistLayout> again = await layout(refresh: true);
          tagId = again.valueOrNull?.tagId;
          if (tagId == null) {
            final Result<String> alt = await _createTag(PlaylistNames.tagAlt);
            switch (alt) {
              case Ok<String>(:final String value):
                tagId = value;
              case Err<String>():
                invalidate();
                return Err<PlaylistLayout>(failure);
            }
          } else {
            l = again.valueOrNull!;
          }
      }
    }
    // An existing root means a tagged top-level group was moved out by the
    // owner (web UI): never pull it back (R3-5).
    final bool hadRoot = l.rootId != null;
    if (l.rootId == null) {
      final Result<String> g = await _createGroup(<String, dynamic>{
        'name': PlaylistNames.root,
        'tag_ids': <String>[tagId],
        'synopsis': PlaylistNames.rootSynopsis,
      });
      if (g case Err<String>(:final Failure failure)) {
        invalidate();
        return Err<PlaylistLayout>(failure);
      }
      // The lowest-id root wins if two devices made one at once; the read
      // below sees it.
    }
    read = await layout(refresh: true);
    switch (read) {
      case Ok<PlaylistLayout>(:final PlaylistLayout value):
        l = value;
      case Err<PlaylistLayout>(:final Failure failure):
        return Err<PlaylistLayout>(failure);
    }
    final String? rootId = l.rootId;
    if (rootId == null) {
      return const Err<PlaylistLayout>(
        UnknownFailure('The playlists group could not be found'),
      );
    }
    if (!l.rootTagIds.contains(tagId)) {
      // The tag was deleted or taken off the root in the web UI: put it
      // back (a write, so it is allowed here).
      await _run<bool>(
        documentNodeMutationPlaylistGroupUpdate,
        'PlaylistGroupUpdate',
        <String, dynamic>{
          'input': <String, dynamic>{
            'id': rootId,
            'tag_ids': <String>[...l.rootTagIds, tagId],
          },
        },
        (Map<String, dynamic> d) => true,
        mutation: true,
      );
    }
    // Restore: link the playlists left without a root back into it, page
    // by page (N3). Only the ensure that had to create the root above:
    // with a root already standing, the groups are ones the owner moved
    // out and must be left alone (R3-5).
    if (!hadRoot) {
      final Result<PlaylistLayout> restored = await _relinkOrphans(
        this,
        rootId,
        l,
      );
      switch (restored) {
        case Ok<PlaylistLayout>(:final PlaylistLayout value):
          l = value;
        case Err<PlaylistLayout>(:final Failure failure):
          return Err<PlaylistLayout>(failure);
      }
    }
    if (watchLater && l.watchLater == null) {
      final Result<String> g = await _createGroup(<String, dynamic>{
        'name': PlaylistNames.watchLater,
        'tag_ids': <String>[tagId],
        'containing_groups': <Map<String, dynamic>>[
          <String, dynamic>{
            'group_id': rootId,
            'description': PlaylistNames.watchLaterCaption,
          },
        ],
      });
      switch (g) {
        case Ok<String>(:final String value):
          // Watch later is the first sub-group: move it in front of any
          // playlist that was already there.
          final String? first = l.playlists.firstOrNull?.id;
          if (first != null) {
            await _run<bool>(
              documentNodeMutationPlaylistReorderSubGroups,
              'PlaylistReorderSubGroups',
              <String, dynamic>{
                'input': <String, dynamic>{
                  'group_id': rootId,
                  'sub_group_ids': <String>[value],
                  'insert_at_id': first,
                  'insert_after': false,
                },
              },
              (Map<String, dynamic> d) => d['reorderSubGroups'] == true,
              mutation: true,
            );
          }
        case Err<String>(:final Failure failure):
          invalidate();
          return Err<PlaylistLayout>(failure);
      }
    }
    // Every ensure re-checks for duplicate Watch laters, so videos saved
    // into a losing list after an earlier merge are moved too (R3-3).
    await _mergeWatchLaters(this, rootId, tagId);
    return layout(refresh: true);
  }

  Future<Result<String>> _createTag(String name) => _run<String>(
    documentNodeMutationPlaylistTagCreate,
    'PlaylistTagCreate',
    <String, dynamic>{
      'input': <String, dynamic>{
        'name': name,
        'ignore_auto_tag': true,
        'description': PlaylistNames.tagDescription,
      },
    },
    (Map<String, dynamic> d) =>
        (d['tagCreate'] as Map<String, dynamic>)['id'] as String,
    mutation: true,
  );

  /// A new playlist [name] at the end of the root (creating the tag and
  /// the root first when this is the first save of all).
  Future<Result<PlaylistInfo>> createPlaylist(String name) async {
    final Result<PlaylistLayout> e = await ensure(watchLater: false);
    final PlaylistLayout? l = e.valueOrNull;
    if (l == null || l.rootId == null || l.tagId == null) {
      return Err<PlaylistInfo>(switch (e) {
        Err<PlaylistLayout>(:final Failure failure) => failure,
        _ => const UnknownFailure('The playlists group is missing'),
      });
    }
    final Result<String> g = await _createGroup(<String, dynamic>{
      'name': name.trim(),
      'tag_ids': <String>[l.tagId!],
      'containing_groups': <Map<String, dynamic>>[
        <String, dynamic>{'group_id': l.rootId},
      ],
    });
    invalidate();
    return g.map(
      (String id) =>
          PlaylistInfo(id: id, name: name.trim(), tagIds: <String>[l.tagId!]),
    );
  }

  Future<Result<String>> _createGroup(Map<String, dynamic> input) =>
      _run<String>(
        documentNodeMutationPlaylistGroupCreate,
        'PlaylistGroupCreate',
        <String, dynamic>{'input': input},
        (Map<String, dynamic> d) =>
            (d['groupCreate'] as Map<String, dynamic>)['id'] as String,
        mutation: true,
      );

  /// Puts the Playlist tag back on playlist [info] (best effort: the
  /// tag is a helper, the root decides what a playlist is).
  Future<void> restoreTag(PlaylistInfo info, String tagId) async {
    if (info.isVirtual || info.tagIds.contains(tagId)) return;
    await _run<bool>(
      documentNodeMutationPlaylistGroupUpdate,
      'PlaylistGroupUpdate',
      <String, dynamic>{
        'input': <String, dynamic>{
          'id': info.id,
          'tag_ids': <String>[...info.tagIds, tagId],
        },
      },
      (Map<String, dynamic> d) => true,
      mutation: true,
    );
    invalidate();
  }

  /// Applies [changes] to the scenes' playlist links in ONE `scenesUpdate`
  /// (one transaction): each scene is written with the group list the
  /// server has right now, changed only where [MembershipChange] says so,
  /// so its other groups (and their numbers) stay. Scenes whose links do
  /// not change are not written. `Ok` with the ids written.
  Future<Result<List<String>>> apply(List<MembershipChange> changes) async {
    if (changes.isEmpty) return const Ok<List<String>>(<String>[]);
    final Result<Map<String, Map<String, int?>>> read = await sceneLinks(
      <String>[for (final MembershipChange c in changes) c.sceneId],
    );
    final Map<String, Map<String, int?>> now;
    switch (read) {
      case Ok<Map<String, Map<String, int?>>>(:final value):
        now = value;
      case Err<Map<String, Map<String, int?>>>(:final Failure failure):
        return Err<List<String>>(failure);
    }
    final List<Map<String, dynamic>> input = <Map<String, dynamic>>[];
    for (final MembershipChange c in changes) {
      final Map<String, int?>? before = now[c.sceneId];
      if (before == null) continue; // The scene is gone.
      final Map<String, int?> after = <String, int?>{...before};
      for (final String g in c.drop) {
        after.remove(g);
      }
      for (final MapEntry<String, int> e in c.add.entries) {
        after.putIfAbsent(e.key, () => e.value);
      }
      after.addAll(c.put);
      if (_same(before, after)) continue;
      input.add(<String, dynamic>{
        'id': c.sceneId,
        'groups': <Map<String, dynamic>>[
          for (final MapEntry<String, int?> e in after.entries)
            <String, dynamic>{'group_id': e.key, 'scene_index': e.value},
        ],
      });
    }
    if (input.isEmpty) return const Ok<List<String>>(<String>[]);
    final Result<List<String>> w = await _run<List<String>>(
      documentNodeMutationPlaylistScenesUpdate,
      'PlaylistScenesUpdate',
      <String, dynamic>{'input': input},
      (Map<String, dynamic> d) => <String>[
        for (final dynamic s
            in (d['scenesUpdate'] as List<dynamic>? ?? <Object>[]))
          if (s is Map) s['id'] as String,
      ],
      mutation: true,
    );
    // Counts (Home's Watch later, Saved) changed: the next read is fresh.
    if (w.isOk) invalidate();
    return w;
  }

  static bool _same(Map<String, int?> a, Map<String, int?> b) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, int?> e in a.entries) {
      if (!b.containsKey(e.key) || b[e.key] != e.value) return false;
    }
    return true;
  }

  Future<Result<T>> _run<T>(
    DocumentNode document,
    String name,
    Map<String, dynamic> variables,
    T Function(Map<String, dynamic> data) map, {
    bool mutation = false,
  }) => runRawOperation<T>(
    client: _client,
    log: log,
    document: document,
    operationName: name,
    variables: variables,
    mutation: mutation,
    map: map,
  );
}
