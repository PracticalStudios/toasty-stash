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
  /// copy meanwhile. Memory: SQLite's sorter for the played links' tag
  /// groups (3 M rows at 1 M scenes) and the rate map (one entry per tag
  /// on a played scene).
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
      if (_stored(await meta(key))?.$1 == version) continue;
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
    return FeedPrecomputedAggregate(
      totalScenes: total,
      scenesPlayed: played,
      maxPlayCount: maxPlay == 0 ? 1 : maxPlay,
      totalPlayDuration: (s['dur'] as num?)?.toDouble() ?? 0,
      basePlayRate: base,
      tagPlayRates: rates,
    ).toJson();
  }
}
