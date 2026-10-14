/// Reads and writes of the Feed index (FEED-PORT-SPEC §1-§8): counts and
/// meta, the saved engine state, build staging and swap, incremental
/// upserts, deletes, candidate queries with the shuffle window, the
/// profile rows, and the coverage / play-rate aggregates.
///
/// Memory: every write takes one server page (≤ 1000 items) at a time and
/// every read returns at most one candidate page (≤ 600 per type), the
/// profile's 1000 rows, or one sweep page of ids; nothing holds the whole
/// library. Disk: O(S + G + E) rows (scenes, galleries, their links and
/// the named entities).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../engine/feed_engine.dart';
import 'feed_index_aggregate.dart';
import 'feed_index_database.dart';
import 'feed_index_rows.dart';
import 'feed_index_schema.dart';
import 'feed_user_store.dart';

export 'feed_index_aggregate.dart';

part 'feed_index_store_aggregates.dart';
part 'feed_index_store_plays.dart';
part 'feed_index_store_shuffle.dart';
part 'feed_index_store_writes.dart';

/// Largest index (scenes) whose aggregates a reader computes itself when
/// none are stored yet (R81): ≈ 0.1 s on the host at this size. Above it
/// readers rank with neutral numbers until the background writer stores
/// them, so For you's first page never waits on a library-sized query.
const int feedInlineAggregateMaxScenes = 20000;

/// Longest a write on the readers' connection keeps retrying a busy
/// database before it fails (the caller keeps the change for later).
const Duration feedReaderWriteWait = Duration(seconds: 30);

/// Row counts read from meta (O(1)).
class FeedIndexCounts {
  const FeedIndexCounts({required this.scenes, required this.galleries});

  final int scenes;
  final int galleries;

  bool get isEmpty => scenes == 0 && galleries == 0;
}

Variable<Object> _v(Object? value) => switch (value) {
  null => const Variable<Object>(null),
  final int i => Variable<int>(i),
  final double d => Variable<double>(d),
  final bool b => Variable<int>(b ? 1 : 0),
  final String s => Variable<String>(s),
  _ => Variable<String>(value.toString()),
};

List<Variable<Object>> _vars(List<Object?> values) => <Variable<Object>>[
  for (final Object? v in values) _v(v),
];

String _marks(int n) => List<String>.filled(n, '?').join(', ');

Iterable<List<T>> _chunks<T>(List<T> list, [int size = feedMaxSqlVars]) sync* {
  for (int i = 0; i < list.length; i += size) {
    yield list.sublist(i, math.min(i + size, list.length));
  }
}

/// The index of one server.
class FeedIndexStore {
  FeedIndexStore(
    this.db, {
    math.Random? random,
    this.openSibling,
    this.serverId,
    FeedUserStore? user,
  }) : _random = random ?? math.Random(),
       user = user ?? FeedUserStore.memory(),
       _ownsUser = user == null;

  final FeedIndexDatabase db;

  /// The user's own data (saved engine state) in its own file, which index
  /// rebuilds, schema changes and index damage never touch. Whoever passes
  /// it closes it. Production code MUST pass it explicitly: the real store
  /// ([openFeedUserStore]) or [FeedUserStore.none] for index-only work
  /// (its state calls throw). The in-memory default exists for tests only;
  /// a test (feed_user_store_wiring_test) rejects a production call without it.
  final FeedUserStore user;
  final bool _ownsUser;

  /// The server whose index this is (P3-4: a build for another server
  /// never writes here); null in tests.
  final String? serverId;
  final math.Random _random;

  /// A second connection to the same file for the background build's
  /// writes (D58.3); null for an in-memory index.
  final Future<FeedIndexStore> Function()? openSibling;

  Future<void> close() async {
    await db.close();
    if (_ownsUser) await user.close();
  }

  Future<List<Map<String, Object?>>> _select(
    String sql, [
    List<Object?> args = const <Object?>[],
  ]) async => <Map<String, Object?>>[
    for (final QueryRow r
        in await db.customSelect(sql, variables: _vars(args)).get())
      r.data,
  ];

  // ------------------------------------------------------------- meta

  Future<String?> meta(String key) async {
    final List<Map<String, Object?>> r = await _select(
      'SELECT value FROM meta WHERE key = ?',
      <Object?>[key],
    );
    return r.isEmpty ? null : r.first['value'] as String?;
  }

  Future<void> setMeta(String key, String value) => db.customStatement(
    'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)',
    <Object>[key, value],
  );

  Future<void> deleteMeta(String key) =>
      db.customStatement('DELETE FROM meta WHERE key = ?', <Object>[key]);

  /// Counts from meta; missing → live `COUNT(*)` (not written back,
  /// TV-244).
  Future<FeedIndexCounts> counts() async {
    Future<int> one(String key, String table) async {
      final int? stored = int.tryParse(await meta(key) ?? '');
      if (stored != null) return stored;
      final List<Map<String, Object?>> r = await _select(
        'SELECT COUNT(*) AS n FROM $table',
      );
      return (r.first['n'] as int?) ?? 0;
    }

    return FeedIndexCounts(
      scenes: await one(FeedMetaKeys.sceneCount, 'scenes'),
      galleries: await one(FeedMetaKeys.galleryCount, 'galleries'),
    );
  }

  /// `agg_version` (0 before the first write).
  Future<int> aggVersion() async =>
      int.tryParse(await meta(FeedMetaKeys.aggVersion) ?? '') ?? 0;

  /// The incremental cursor, or null before the first build.
  Future<String?> cursor() => meta(FeedMetaKeys.lastUpdated);

  static const String _writeCounts =
      "INSERT OR REPLACE INTO meta (key, value) VALUES ('scene_count', "
      "CAST((SELECT COUNT(*) FROM scenes) AS TEXT)), ('gallery_count', "
      "CAST((SELECT COUNT(*) FROM galleries) AS TEXT))";

  static const String _bumpVersion =
      "INSERT INTO meta (key, value) VALUES ('agg_version', '1') "
      'ON CONFLICT(key) DO UPDATE SET '
      'value = CAST(CAST(value AS INTEGER) + 1 AS TEXT)';

  // ------------------------------------------------------------ state

  /// Saved engine state JSON (`state.algorithmState`), from [user].
  Future<String?> loadState() => user.loadState();

  /// Into [user]'s own file, so a save never waits on the index build's
  /// write lock (R81 F3 needs no retry here).
  Future<void> saveState(String json) => user.saveState(json);

  // ------------------------------------------------------------ build

  /// Build heartbeat on, error cleared (`AO:feed-backend.py:1268-1271`),
  /// leftover staging dropped and fresh staging tables made (`:1305-1310`).
  Future<void> beginBuild(DateTime now) => db.transaction(() async {
    await setMeta(FeedMetaKeys.buildStartedAt, feedUtc(now));
    await deleteMeta(FeedMetaKeys.buildError);
    await deleteMeta(FeedMetaKeys.buildCheckpoint);
    for (final String t in feedStagedTables) {
      await db.customStatement('DROP TABLE IF EXISTS ${t}_new');
      await db.customStatement(feedStagingDdl(t));
    }
  });

  /// One build page into staging, in its own transaction. Existing ids
  /// keep their shuffle number (read from the live table, O(1) per row);
  /// new ids get a random one in [0, 2^31) (`:1130-1148`).
  ///
  /// [checkpoint] (B2-2) is stored in the same batch, so an interrupted
  /// build resumes after the last page that really landed.
  Future<void> writeStagingPage({
    List<FeedIndexSceneRow> scenes = const <FeedIndexSceneRow>[],
    List<FeedIndexGalleryRow> galleries = const <FeedIndexGalleryRow>[],
    FeedIndexLookups? lookups,
    String? checkpoint,
  }) => db.batch((Batch b) {
    _writeRows(b, scenes, galleries, suffix: '_new');
    if (lookups != null) _writeLookups(b, lookups, suffix: '_new');
    if (checkpoint != null) {
      b.customStatement(
        'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)',
        <Object?>[FeedMetaKeys.buildCheckpoint, checkpoint],
      );
    }
  });

  /// The checkpoint of an interrupted build whose staging tables are still
  /// there, else null (B2-2).
  Future<String?> resumableBuild() async {
    final String? c = await meta(FeedMetaKeys.buildCheckpoint);
    if (c == null) return null;
    if (c.contains('"live":true')) return c; // D58.3 live build, no staging
    final List<Map<String, Object?>> t = await _select(
      "SELECT COUNT(*) AS n FROM sqlite_master WHERE type = 'table' "
      "AND name IN (${feedStagedTables.map((_) => '?').join(', ')})",
      <Object?>[for (final String t in feedStagedTables) '${t}_new'],
    );
    final Object? n = t.isEmpty ? null : t.first['n'];
    return n is int && n == feedStagedTables.length ? c : null;
  }

  /// Build interrupted by the network or the app going away (B2-2): the
  /// staging pages and the checkpoint stay for the next run to resume;
  /// the error is stored and the heartbeat cleared.
  Future<void> pauseBuild(String error) => db.transaction(() async {
    await setMeta(
      FeedMetaKeys.buildError,
      error.length > 500 ? error.substring(0, 500) : error,
    );
    await deleteMeta(FeedMetaKeys.buildStartedAt);
  });

  /// Swap staging in, in ONE transaction: each table replaced by its
  /// staging copy, the 18 indexes made, cursor, counts and version
  /// written, heartbeat cleared (`AO:feed-backend.py:1369-1400`).
  Future<void> finishBuild(String cursor) => db.transaction(() async {
    for (final String t in feedStagedTables) {
      await db.customStatement('DROP TABLE IF EXISTS $t');
      await db.customStatement('ALTER TABLE ${t}_new RENAME TO $t');
    }
    for (final String s in feedIndexStatements) {
      await db.customStatement(s);
    }
    await setMeta(FeedMetaKeys.lastUpdated, cursor);
    await db.customStatement(_writeCounts);
    await db.customStatement(_bumpVersion);
    await deleteMeta(FeedMetaKeys.buildStartedAt);
    await deleteMeta(FeedMetaKeys.buildCheckpoint);
  });

  /// Build failed: staging dropped, error (≤ 500 chars) stored, heartbeat
  /// cleared (`:1269-1279`).
  Future<void> failBuild(String error) => db.transaction(() async {
    for (final String t in feedStagedTables) {
      await db.customStatement('DROP TABLE IF EXISTS ${t}_new');
    }
    await deleteMeta(FeedMetaKeys.buildCheckpoint);
    await setMeta(
      FeedMetaKeys.buildError,
      error.length > 500 ? error.substring(0, 500) : error,
    );
    await deleteMeta(FeedMetaKeys.buildStartedAt);
  });

  int _shuffle() => _random.nextInt(1 << 31);

  // ------------------------------------------------------ incremental

  /// Changed items in ONE transaction: old links replaced, rows upserted
  /// with shuffle numbers kept, names upserted, then [cursor] / a live
  /// build's [checkpoint] (D58.3), counts, version (`AO:…:1466-1509`).
  ///
  /// R81 (F4b): the version (which marks the stored aggregates stale) moves
  /// only when a scene is new or changed a field the aggregates read, so
  /// the item every update reads again (cursor − 1 s) costs no recompute.
  /// Galleries never move it (no aggregate reads them).
  Future<void> upsertChanged({
    List<FeedIndexSceneRow> scenes = const <FeedIndexSceneRow>[],
    List<FeedIndexGalleryRow> galleries = const <FeedIndexGalleryRow>[],
    FeedIndexLookups? lookups,
    String? cursor,
    String? checkpoint,
  }) async {
    // First-load fix: a live build's page ([checkpoint] set) adds scenes
    // the aggregates have not seen, so the version moves without the three
    // reads that would only prove it (and that kept the page's write lock
    // open for three more round trips).
    final bool bump = scenes.isEmpty
        ? false
        : checkpoint != null || await _aggregatesMove(scenes);
    return _upsert(scenes, galleries, lookups, cursor, checkpoint, bump);
  }

  /// Whether writing [scenes] changes what the aggregates read: a new id,
  /// or another play count, duration, rating, studio, tag or performer
  /// set. O(rows) by primary key, one page (≤ 1000) at a time.
  Future<bool> _aggregatesMove(List<FeedIndexSceneRow> scenes) async {
    for (final List<FeedIndexSceneRow> chunk in _chunks(scenes)) {
      final List<int> ids = <int>[
        for (final FeedIndexSceneRow r in chunk) r.id,
      ];
      final String m = _marks(ids.length);
      final Map<int, Map<String, Object?>> old = <int, Map<String, Object?>>{
        for (final Map<String, Object?> r in await _select(
          'SELECT id, studio_id, rating, play_count, duration FROM scenes '
          'WHERE id IN ($m)',
          ids,
        ))
          r['id']! as int: r,
      };
      if (old.length < ids.toSet().length) return true;
      Future<Map<int, Set<int>>> links(String table, String col) async {
        final Map<int, Set<int>> out = <int, Set<int>>{};
        for (final Map<String, Object?> r in await _select(
          'SELECT scene_id AS s, $col AS v FROM $table WHERE scene_id IN ($m)',
          ids,
        )) {
          (out[r['s']! as int] ??= <int>{}).add(r['v']! as int);
        }
        return out;
      }

      final Map<int, Set<int>> tags = await links('scenes_tags', 'tag_id');
      final Map<int, Set<int>> perf = await links(
        'performers_scenes',
        'performer_id',
      );
      bool same(Set<int>? a, List<int> b) {
        final Set<int> x = a ?? const <int>{};
        final Set<int> y = b.toSet();
        return x.length == y.length && x.containsAll(y);
      }

      for (final FeedIndexSceneRow r in chunk) {
        final Map<String, Object?> o = old[r.id]!;
        if (o['studio_id'] != r.studioId ||
            o['rating'] != r.rating ||
            ((o['play_count'] as int?) ?? 0) != r.playCount ||
            ((o['duration'] as num?)?.toDouble() ?? 0) != r.duration ||
            !same(tags[r.id], r.tagIds) ||
            !same(perf[r.id], r.performerIds)) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _upsert(
    List<FeedIndexSceneRow> scenes,
    List<FeedIndexGalleryRow> galleries,
    FeedIndexLookups? lookups,
    String? cursor,
    String? checkpoint,
    bool bump,
  ) => db.batch((Batch b) {
    _deleteLinks(b, scenes, galleries);
    _writeRows(b, scenes, galleries);
    if (lookups != null) _writeLookups(b, lookups);
    for (final (String k, String? v) in <(String, String?)>[
      (FeedMetaKeys.lastUpdated, cursor),
      (FeedMetaKeys.buildCheckpoint, checkpoint),
    ]) {
      if (v != null) {
        b.customStatement(
          'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)',
          <Object?>[k, v],
        );
      }
    }
    b.customStatement(_writeCounts);
    if (bump) b.customStatement(_bumpVersion);
  });

  // ---------------------------------------------------------- deletes

  /// Rows and links of the given ids removed in one transaction with
  /// counts and version; the cursor is untouched (`:1576-1647`). Returns
  /// how many rows were deleted.
  Future<int> deleteItems({
    List<int> sceneIds = const <int>[],
    List<int> galleryIds = const <int>[],
  }) async {
    if (sceneIds.isEmpty && galleryIds.isEmpty) return 0;
    // R81 (F3): the Feed's prune runs on the readers' connection.
    return _readerSafeWrite(() async {
      int deleted = 0;
      Future<void> drop(
        String table,
        String link1,
        String link2,
        String col,
        List<int> ids,
      ) async {
        for (final List<int> chunk in _chunks(ids)) {
          final String m = _marks(chunk.length);
          final List<Map<String, Object?>> n = await _select(
            'SELECT COUNT(*) AS n FROM $table WHERE id IN ($m)',
            chunk,
          );
          deleted += (n.first['n'] as int?) ?? 0;
          for (final String t in <String>[table, link1, link2]) {
            final String c = t == table ? 'id' : col;
            await db.customStatement('DELETE FROM $t WHERE $c IN ($m)', chunk);
          }
        }
      }

      const String ps = 'performers_scenes', pg = 'performers_galleries';
      await drop('scenes', 'scenes_tags', ps, 'scene_id', sceneIds);
      final int scenes = deleted;
      await drop('galleries', 'galleries_tags', pg, 'gallery_id', galleryIds);
      await db.customStatement(_writeCounts);
      // R81 (F4b): only scenes feed the aggregates.
      if (scenes > 0) await db.customStatement(_bumpVersion);
      return deleted;
    });
  }

  /// Up to [limit] local ids of [table] greater than [afterId], ascending
  /// (deep verify's merge walk: O(limit) memory).
  Future<List<int>> idsAfter(String table, int afterId, int limit) async =>
      <int>[
        for (final Map<String, Object?> r in await _select(
          'SELECT id FROM $table WHERE id > ? ORDER BY id LIMIT ?',
          <Object?>[afterId, limit],
        ))
          r['id']! as int,
      ];

  // ------------------------------------------------------- candidates

  /// One candidate page (`AO:feed-backend.py:1811-2018`): scenes then
  /// galleries (per [type]: `all`, `scenes`, `galleries`), each up to
  /// [perPage] rows, excluding [excluded] item keys ("scene-12", or bare
  /// ids), enriched with performer, tag and studio names.
  ///
  /// `random_<seed>` reads rows in shuffle-number order from
  /// `seed mod 2^31`, wrapping once to the start (spec §6), keyset-paged
  /// by [cursor] (P2a): a run passes its own cursor for every page, so a
  /// page continues after the last row the previous one read. Without a
  /// cursor, page N walks pages 0..N-1 first (keys only). Time per type:
  /// O(log N + perPage) with the shuffle index, plus the exclusion list
  /// (≤ history + pool keys). Memory O(perPage).
  /// D58.3: serialised in Dart, not a SQL transaction (drift's take the
  /// write lock); the exclusion list is TEMP, so reads never wait.
  Future<List<IndexCandidate>> candidates({
    required String sort,
    int page = 0,
    int perPage = FeedConstants.candidatePoolSize,
    String type = 'all',
    List<String> excluded = const <String>[],
    ShuffleCursor? cursor,
  }) {
    final Future<List<IndexCandidate>> r = _reads.then((_) async {
      final _ShufflePage? at = sort.startsWith('random_')
          ? _ShufflePage(cursor ?? ShuffleCursor(), sort, page)
          : null;
      final List<IndexCandidate> out = <IndexCandidate>[];
      if (type != 'galleries') {
        out.addAll(
          await _candidatesOf(
            FeedItemType.scene,
            sort,
            page,
            perPage,
            excluded,
            at,
          ),
        );
      }
      if (type != 'scenes') {
        const FeedItemType g = FeedItemType.gallery;
        out.addAll(await _candidatesOf(g, sort, page, perPage, excluded, at));
      }
      at?.commit();
      return out;
    });
    _reads = r.then((_) {}, onError: (Object _) {});
    return r;
  }

  Future<void> _reads = Future<void>.value(); // candidates() queue

  Future<List<IndexCandidate>> _candidatesOf(
    FeedItemType kind,
    String sort,
    int page,
    int perPage,
    List<String> excluded,
    _ShufflePage? at,
  ) async {
    final bool scene = kind == FeedItemType.scene;
    final String table = scene ? 'scenes' : 'galleries';
    final String prefix = '${kind.name}-';
    final List<int> ex = <int>[
      for (final String k in excluded)
        if (k.startsWith(prefix))
          ?int.tryParse(k.substring(prefix.length))
        else if (!k.contains('-'))
          ?int.tryParse(k),
    ];
    await db.customStatement('DELETE FROM excluded_ids');
    for (final List<int> chunk in _chunks(ex)) {
      await db.customStatement(
        'INSERT OR IGNORE INTO excluded_ids (id) VALUES '
        '${List<String>.filled(chunk.length, '(?)').join(', ')}',
        chunk,
      );
    }
    final String where = ex.isEmpty
        ? '1 = 1'
        : '$table.id NOT IN (SELECT id FROM excluded_ids)';
    final List<Map<String, Object?>> rows;
    if (at != null) {
      rows = await _shuffleWindow(table, where, sort, perPage, at);
    } else {
      final String order = switch (sort) {
        'date' || 'created_at' => 'created_at DESC',
        'updated_at' => 'updated_at DESC',
        'rating' => 'rating DESC NULLS LAST',
        'play_count' when scene => 'play_count DESC',
        'title' => 'title ASC',
        'random' => 'RANDOM()',
        _ => 'created_at DESC',
      };
      rows = await _select(
        'SELECT * FROM $table WHERE $where ORDER BY $order LIMIT ? OFFSET ?',
        <Object?>[perPage, page * perPage],
      );
    }
    return _enrich(kind, rows);
  }

  /// Names for the rows' performers, tags and studio
  /// (`AO:feed-backend.py:1941-1993`), in row order.
  Future<List<IndexCandidate>> _enrich(
    FeedItemType kind,
    List<Map<String, Object?>> rows,
  ) async {
    if (rows.isEmpty) return const <IndexCandidate>[];
    final bool scene = kind == FeedItemType.scene;
    final List<int> ids = <int>[
      for (final Map<String, Object?> r in rows) r['id']! as int,
    ];
    final Map<int, List<(int, String)>> perf = <int, List<(int, String)>>{};
    final Map<int, List<(int, String)>> tags = <int, List<(int, String)>>{};
    final String link = scene ? 'performers_scenes' : 'performers_galleries';
    final String tagLink = scene ? 'scenes_tags' : 'galleries_tags';
    final String col = scene ? 'scene_id' : 'gallery_id';
    for (final List<int> chunk in _chunks(ids)) {
      final String m = _marks(chunk.length);
      for (final Map<String, Object?> r in await _select(
        'SELECT l.$col AS item, l.performer_id AS pid, '
        "COALESCE(p.name, '') AS name FROM $link l "
        'LEFT JOIN performers p ON p.id = l.performer_id '
        'WHERE l.$col IN ($m) ORDER BY l.$col, l.performer_id',
        chunk,
      )) {
        (perf[r['item']! as int] ??= <(int, String)>[]).add((
          r['pid']! as int,
          r['name']! as String,
        ));
      }
      for (final Map<String, Object?> r in await _select(
        'SELECT l.$col AS item, l.tag_id AS tid, '
        "COALESCE(t.name, '') AS name FROM $tagLink l "
        'LEFT JOIN tags t ON t.id = l.tag_id '
        'WHERE l.$col IN ($m) ORDER BY l.$col, l.tag_id',
        chunk,
      )) {
        (tags[r['item']! as int] ??= <(int, String)>[]).add((
          r['tid']! as int,
          r['name']! as String,
        ));
      }
    }
    final List<int> studioIds = <int>{
      for (final Map<String, Object?> r in rows)
        if (r['studio_id'] case final int s) s,
    }.toList();
    final Map<int, String> studios = <int, String>{};
    for (final List<int> chunk in _chunks(studioIds)) {
      for (final Map<String, Object?> r in await _select(
        'SELECT id, name FROM studios WHERE id IN (${_marks(chunk.length)})',
        chunk,
      )) {
        studios[r['id']! as int] = r['name']! as String;
      }
    }
    return <IndexCandidate>[
      for (final Map<String, Object?> r in rows)
        IndexCandidate(
          type: kind,
          id: r['id']! as int,
          title: r['title'] as String? ?? '',
          studioId: r['studio_id'] as int?,
          studioName: studios[r['studio_id']],
          rating: r['rating'] as int?,
          playCount: scene ? (r['play_count'] as int? ?? 0) : 0,
          lastPlayedAt: scene ? r['last_played_at'] as String? : null,
          createdAt: r['created_at'] as String? ?? '',
          duration: scene ? ((r['duration'] as num?)?.toDouble() ?? 0) : 0,
          performerIds: <int>[
            for (final (int, String) p
                in perf[r['id']] ?? const <(int, String)>[])
              p.$1,
          ],
          performerNames: <String>[
            for (final (int, String) p
                in perf[r['id']] ?? const <(int, String)>[])
              p.$2,
          ],
          tagIds: <int>[
            for (final (int, String) t
                in tags[r['id']] ?? const <(int, String)>[])
              t.$1,
          ],
          tagNames: <String>[
            for (final (int, String) t
                in tags[r['id']] ?? const <(int, String)>[])
              t.$2,
          ],
          imageCount: scene ? null : r['image_count'] as int?,
        ),
    ];
  }

  // ------------------------------------------------------ profile rows

  /// Played scenes, newest play first, 1000 at most, with their tags,
  /// performers and studio (`AO:feed-backend.py:2163-2207`).
  Future<List<ProfileRow>> profileRows() async {
    final List<Map<String, Object?>> rows = await _select(
      'SELECT id, studio_id, last_played_at FROM scenes '
      'WHERE play_count > 0 AND last_played_at IS NOT NULL '
      'ORDER BY last_played_at DESC LIMIT 1000',
    );
    if (rows.isEmpty) return const <ProfileRow>[];
    final List<int> ids = <int>[
      for (final Map<String, Object?> r in rows) r['id']! as int,
    ];
    final Map<int, List<int>> tags = <int, List<int>>{};
    final Map<int, List<int>> perf = <int, List<int>>{};
    for (final List<int> chunk in _chunks(ids)) {
      final String m = _marks(chunk.length);
      for (final Map<String, Object?> r in await _select(
        'SELECT scene_id, tag_id FROM scenes_tags WHERE scene_id IN ($m)',
        chunk,
      )) {
        (tags[r['scene_id']! as int] ??= <int>[]).add(r['tag_id']! as int);
      }
      for (final Map<String, Object?> r in await _select(
        'SELECT scene_id, performer_id FROM performers_scenes '
        'WHERE scene_id IN ($m)',
        chunk,
      )) {
        (perf[r['scene_id']! as int] ??= <int>[]).add(
          r['performer_id']! as int,
        );
      }
    }
    return <ProfileRow>[
      for (final Map<String, Object?> r in rows)
        ProfileRow(
          tagIds: tags[r['id']] ?? const <int>[],
          performerIds: perf[r['id']] ?? const <int>[],
          studioId: r['studio_id'] as int?,
          lastPlayedAt: r['last_played_at'] as String?,
        ),
    ];
  }

  /// Aggregates a reader computed itself (no stored copy yet), per key.
  final Map<String, (int, Future<Map<String, Object?>>)> _inline =
      <String, (int, Future<Map<String, Object?>>)>{};
}
