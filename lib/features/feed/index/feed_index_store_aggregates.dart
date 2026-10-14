// The For you aggregates of the Feed index (spec §7, R81 F2/F3): the
// readers' stored copy and the writer's refresh. Split out of
// `feed_index_store.dart` (size rule).
part of 'feed_index_store.dart';

extension FeedIndexAggregates on FeedIndexStore {
  // -------------------------------------------------------- aggregates
  //
  // R81 (foryou-slow-load-r1 F2/F3): readers never compute or store the
  // aggregates of a large index. They take the LAST STORED copy, whatever
  // index version it was made for (tag play rates and coverage barely move
  // between updates), so a session start costs two meta reads at any
  // library size. The background writer recomputes a stale copy after each
  // build or update on its own connection ([refreshAggregates]); the next
  // session start picks it up. Only a small index with no stored copy yet
  // ([feedInlineAggregateMaxScenes]) is computed on the reader, without
  // writing anything; a larger one ranks with neutral numbers until the
  // writer has stored them ([aggregatesStored]).

  /// Library coverage (spec §7.1): the last stored copy (see above).
  Future<DbState> coverage(DateTime now) async =>
      DbState.fromJson(
        await _aggregate(
          FeedMetaKeys.coverageCache,
          () => _coverageData(now),
          empty: const DbState().toJson(),
        ),
      ) ??
      const DbState();

  /// Play-rate numbers (spec §7.2): the last stored copy (see above).
  Future<FeedPrecomputedAggregate> precomputed() async =>
      FeedPrecomputedAggregate.fromJson(
        await _aggregate(
          FeedMetaKeys.precomputedCache,
          _precomputedData,
          empty: const FeedPrecomputedAggregate().toJson(),
        ),
      );

  /// Whether both aggregates have a stored copy (any version). One count
  /// on meta: the copies themselves (≈ 1.3 MB of JSON for 50,000 played
  /// tags) are not read.
  Future<bool> aggregatesStored() async =>
      ((await _select(
            'SELECT COUNT(*) AS n FROM meta WHERE key IN (?, ?)',
            <Object?>[
              FeedMetaKeys.precomputedCache,
              FeedMetaKeys.coverageCache,
            ],
          )).first['n']
          as int?) ==
      2;

  /// The writer's side of F2: each aggregate whose stored copy is missing
  /// or older than `agg_version` is computed on THIS connection and stored
  /// through [write] (the lease's transaction; plain otherwise). The
  /// version is read before computing, so a write landing meanwhile leaves
  /// the copy stale for the next run. True when anything was stored.
  ///
  /// Cost (host, 20 % of scenes played): 100,000 scenes × 10 tags ≈ 0.6 s,
  /// 1,000,000 × 15 ≈ 4 s, on the writer's isolate; readers keep the old
  /// copy meanwhile. D231 adds seven queries (synthetic index after
  /// ANALYZE, 2 performers per scene): the performers and studios of the
  /// 1,000 newest played scenes, their play rates, and the library shares
  /// of tags, performers and studios; about 40 ms at 50,000 scenes × 10 tags
  /// and 1.45 s at 1,000,000 × 8 (performer rates 0.37 s, studio rates
  /// 0.39 s, tag shares 0.44 s, the rest under 0.1 s each). Stored: the
  /// rates of at most the performers and studios on those 1,000 scenes
  /// (1,883 and 198 there, about 50 KB; listing every played one was
  /// 91,285, 2.3 MB) and the shares of about 550 entities (about 9 KB).
  /// Memory: SQLite's sorter for the played links' tag and performer
  /// groups (3 M rows at 1 M scenes) and the rate maps.
  Future<bool> refreshAggregates(
    DateTime now, {
    Future<void> Function(Future<void> Function() write)? write,
  }) async {
    final String version = '${await aggVersion()}';
    bool stored = false;
    for (final (String key, Future<Map<String, Object?>> Function() compute)
        in <(String, Future<Map<String, Object?>> Function())>[
          (FeedMetaKeys.precomputedCache, _precomputedData),
          (FeedMetaKeys.coverageCache, () => _coverageData(now)),
        ]) {
      final (String, Map<String, Object?>)? have = _stored(await meta(key));
      // A copy stored before D231 has no performer and studio rates, and no
      // library shares (added last): redo it.
      if (have?.$1 == version &&
          (key != FeedMetaKeys.precomputedCache ||
              have!.$2.containsKey('tagShares'))) {
        continue;
      }
      final String json = jsonEncode(<String, Object?>{
        'v': version,
        'data': await compute(),
      });
      Future<void> put() => setMeta(key, json);
      await (write == null ? put() : write(put));
      stored = true;
    }
    return stored;
  }

  /// (version, data) of a stored aggregate, or null.
  static (String, Map<String, Object?>)? _stored(String? raw) {
    if (raw == null) return null;
    try {
      final Object? j = jsonDecode(raw);
      if (j is Map && j['data'] is Map) {
        return ('${j['v']}', (j['data'] as Map).cast<String, Object?>());
      }
    } on FormatException {
      // Treated as missing.
    }
    return null;
  }

  /// The stored copy of [key]; none stored → computed here on a small
  /// index (read-only, shared by concurrent readers of one version), else
  /// [empty] until the writer stores it.
  Future<Map<String, Object?>> _aggregate(
    String key,
    Future<Map<String, Object?>> Function() compute, {
    required Map<String, Object?> empty,
  }) async {
    final (String, Map<String, Object?>)? stored = _stored(await meta(key));
    if (stored != null) return stored.$2;
    if ((await counts()).scenes > feedInlineAggregateMaxScenes) return empty;
    final int version = await aggVersion();
    final (int, Future<Map<String, Object?>>)? memo = _inline[key];
    if (memo != null && memo.$1 == version) return memo.$2;
    final Future<Map<String, Object?>> f = compute();
    _inline[key] = (version, f);
    try {
      return await f;
    } catch (_) {
      if (identical(_inline[key]?.$2, f)) _inline.remove(key);
      rethrow;
    }
  }

  /// Spec §7.1. Tag and performer coverage count scene groups off the link
  /// tables' primary keys (read in order, no temp B-tree: 1,000,000 scenes
  /// × 15 tags 0.5 s instead of 4.6 s for `COUNT(DISTINCT …)`).
  Future<Map<String, Object?>> _coverageData(DateTime now) async {
    Future<int> n(String sql) async =>
        ((await _select(sql)).first['n'] as int?) ?? 0;
    final int total = math.max(1, await n('SELECT COUNT(*) AS n FROM scenes'));
    return <String, Object?>{
      'tagCoverage':
          await n(
            'SELECT COUNT(*) AS n FROM '
            '(SELECT scene_id FROM scenes_tags GROUP BY scene_id)',
          ) /
          total,
      'performerCoverage':
          await n(
            'SELECT COUNT(*) AS n FROM '
            '(SELECT scene_id FROM performers_scenes GROUP BY scene_id)',
          ) /
          total,
      'ratingCoverage':
          await n('SELECT COUNT(*) AS n FROM scenes WHERE rating IS NOT NULL') /
          total,
      'studioCoverage':
          await n(
            'SELECT COUNT(*) AS n FROM scenes WHERE studio_id IS NOT NULL',
          ) /
          total,
      'playDataCoverage':
          await n('SELECT COUNT(*) AS n FROM scenes WHERE play_count > 0') /
          total,
      'lastDetected': feedUtc(now),
    };
  }

  /// Spec §7.2. Per tag: its played links over all its links, over the
  /// base play rate. Only tags on a played scene are listed: any other
  /// tag's rate is 0, which is also what the engine reads for a missing
  /// tag (`tagSignal`), and `maxTagLift` is at least 1 either way.
  ///
  /// foryou-slow-load-r1 (F1) and R81: the played scenes come off
  /// `idx_s_play_count`, their links by primary key (`CROSS JOIN` fixes
  /// that order), and each listed tag's total is one range count on
  /// `idx_st_tag`, so only the played links are grouped (sorted), never
  /// every link. Host, 20 % played: 100,000 scenes × 10 tags 0.95 → 0.39 s,
  /// 1,000,000 × 15 14.8 → 2.9 s (the first F1 form sorted all links).
  /// Before F1 SQLite walked `idx_st_tag` and sought the scene row of
  /// every link (5.2 s at 100,000).
  Future<Map<String, Object?>> _precomputedData() async {
    final Map<String, Object?> s = (await _select(
      'SELECT COUNT(*) AS total, '
      'SUM(CASE WHEN play_count > 0 THEN 1 ELSE 0 END) AS played, '
      'MAX(play_count) AS maxp, '
      'SUM(CASE WHEN play_count > 0 THEN duration ELSE 0 END) AS dur '
      'FROM scenes',
    )).first;
    final int total = (s['total'] as int?) ?? 0;
    final int played = (s['played'] as int?) ?? 0;
    final int maxPlay = (s['maxp'] as int?) ?? 0;
    final double base = played / math.max(total, 1);
    final Map<String, double> rates = <String, double>{};
    if (base > 0) {
      for (final Map<String, Object?> r in await _select(
        'WITH p AS (SELECT st.tag_id AS tag, COUNT(*) AS played '
        'FROM scenes s CROSS JOIN scenes_tags st ON st.scene_id = s.id '
        'WHERE s.play_count > 0 GROUP BY st.tag_id) '
        'SELECT p.tag AS tag, p.played AS played, '
        '(SELECT COUNT(*) FROM scenes_tags x WHERE x.tag_id = p.tag) AS total '
        'FROM p',
      )) {
        final int t = (r['total'] as int?) ?? 0;
        if (t == 0) continue;
        rates['${r['tag']}'] =
            (((r['played'] as int?) ?? 0) / t) / math.max(base, 0.001);
      }
    }
    // D231: the same rate for performers and studios, so the blend can tell
    // a taste from an entity on most scenes. Only the performers and studios
    // of the newest played scenes the base profile reads (`profileRows`,
    // 1,000) are listed: the blend reads no other, and the copy is decoded
    // at every session start. Performers take the tags' shape (played links
    // by primary key, grouped; each total one range count on
    // `idx_ps_performer`). Studios: the played scenes off
    // `idx_s_play_count`, grouped (`+studio_id`: left to itself, SQLite
    // walks all of `idx_s_studio` and looks every scene row up, 1.3 s at
    // 1,000,000 scenes after ANALYZE), each total one index-only range count
    // on `idx_s_studio`.
    final Map<String, double> performerRates = <String, double>{};
    final Map<String, double> studioRates = <String, double>{};
    if (base > 0) {
      const String recent =
          'SELECT id, studio_id FROM scenes WHERE play_count > 0 '
          'AND last_played_at IS NOT NULL ORDER BY last_played_at DESC '
          'LIMIT 1000';
      final Set<String> recentPerformers = <String>{
        for (final Map<String, Object?> r in await _select(
          'SELECT DISTINCT ps.performer_id AS who FROM ($recent) r '
          'CROSS JOIN performers_scenes ps ON ps.scene_id = r.id',
        ))
          '${r['who']}',
      };
      final Set<String> recentStudios = <String>{
        for (final Map<String, Object?> r in await _select(
          'SELECT DISTINCT studio_id AS who FROM ($recent) '
          'WHERE studio_id IS NOT NULL',
        ))
          '${r['who']}',
      };
      for (final Map<String, Object?> r in await _select(
        'WITH p AS (SELECT ps.performer_id AS who, COUNT(*) AS played '
        'FROM scenes s CROSS JOIN performers_scenes ps ON ps.scene_id = s.id '
        'WHERE s.play_count > 0 GROUP BY ps.performer_id) '
        'SELECT p.who AS who, p.played AS played, (SELECT COUNT(*) FROM '
        'performers_scenes x WHERE x.performer_id = p.who) AS total FROM p',
      )) {
        final int t = (r['total'] as int?) ?? 0;
        if (t == 0 || !recentPerformers.contains('${r['who']}')) continue;
        performerRates['${r['who']}'] =
            (((r['played'] as int?) ?? 0) / t) / math.max(base, 0.001);
      }
      for (final Map<String, Object?> r in await _select(
        'WITH p AS (SELECT studio_id AS who, COUNT(*) AS played FROM scenes '
        'WHERE play_count > 0 AND studio_id IS NOT NULL '
        'GROUP BY +studio_id) '
        'SELECT p.who AS who, p.played AS played, (SELECT COUNT(*) FROM scenes '
        'x WHERE x.studio_id = p.who) AS total FROM p',
      )) {
        final int t = (r['total'] as int?) ?? 0;
        if (t == 0 || !recentStudios.contains('${r['who']}')) continue;
        studioRates['${r['who']}'] =
            (((r['played'] as int?) ?? 0) / t) / math.max(base, 0.001);
      }
    }
    // D231: the share of the scenes that carry each common tag, performer
    // and studio ([FeedConstants.libraryShareFloor] and up), played or not.
    // Each is one ordered walk of the entity's own index (`idx_st_tag`,
    // `idx_ps_performer`, `idx_s_studio`), counted per group with no sort.
    Future<Map<String, double>> shares(String id, String from) async {
      final int least = math.max(
        1,
        (total * FeedConstants.libraryShareFloor).ceil(),
      );
      return <String, double>{
        if (total > 0)
          for (final Map<String, Object?> r in await _select(
            'SELECT $id AS id, COUNT(*) AS n FROM $from '
            'GROUP BY $id HAVING COUNT(*) >= ?',
            <Object?>[least],
          ))
            '${r['id']}': ((r['n'] as int?) ?? 0) / total,
      };
    }

    return FeedPrecomputedAggregate(
      totalScenes: total,
      scenesPlayed: played,
      maxPlayCount: maxPlay == 0 ? 1 : maxPlay,
      totalPlayDuration: (s['dur'] as num?)?.toDouble() ?? 0,
      basePlayRate: base,
      tagPlayRates: rates,
      performerPlayRates: performerRates,
      studioPlayRates: studioRates,
      shares: LibraryShares(
        tags: await shares('tag_id', 'scenes_tags'),
        performers: await shares('performer_id', 'performers_scenes'),
        studios: await shares(
          'studio_id',
          'scenes WHERE studio_id IS NOT NULL',
        ),
      ),
    ).toJson();
  }
}
