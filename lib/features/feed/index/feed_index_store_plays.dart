// Play data written into the Feed index on its own (D231): Stash does not
// move `updated_at` when a scene is played, so the incremental update never
// brought a play made after the first build. Two writers use this: the
// play sync (`feed_index_plays.dart`, the server's rows) and the app's own
// play report (`recordPlay`, the count the server answered with).
part of 'feed_index_store.dart';

/// One scene's play data for the index: the server's play count and its
/// last play (UTC, [feedUtc] form).
class FeedScenePlay {
  const FeedScenePlay(this.id, this.playCount, this.lastPlayedAt);

  final int id;
  final int playCount;
  final String lastPlayedAt;
}

extension FeedIndexPlayWrites on FeedIndexStore {
  /// The play sync's mark, or null before the catch-up finished.
  Future<String?> playsSyncedTo() => meta(FeedMetaKeys.playsSyncedTo);

  /// [plays] set on the rows the index has, in ONE transaction with
  /// [checkpoint] (the catch-up's place) and the version. A scene the
  /// index does not hold is skipped (the incremental update adds it with
  /// its play data). Returns how many rows changed.
  ///
  /// A row is written only when its play count is not above the given one
  /// ([strict]: below it): counts only grow, so an answer read before a
  /// newer play landed here never takes that play back, and the same play
  /// arriving twice (the app's report, then the server's row) is one
  /// play. No clock is compared.
  ///
  /// Cost: ≤ 333 rows per statement by primary key, so a 1000-row page is
  /// 4 statements; the version (which marks the stored aggregates stale)
  /// moves only when a row changed.
  Future<int> applyPlays(
    List<FeedScenePlay> plays, {
    String? checkpoint,
    bool strict = false,
  }) => db.transaction(() async {
    int changed = 0;
    final String below = strict ? '<' : '<=';
    for (final List<FeedScenePlay> chunk in _chunks(
      plays,
      (feedMaxSqlVars * 2 - 1) ~/ 3,
    )) {
      changed += await db.customUpdate(
        'WITH v(id, pc, lp) AS (VALUES '
        '${List<String>.filled(chunk.length, '(?, ?, ?)').join(', ')}) '
        'UPDATE scenes SET '
        'play_count = (SELECT pc FROM v WHERE v.id = scenes.id), '
        'last_played_at = (SELECT lp FROM v WHERE v.id = scenes.id) '
        'WHERE id IN (SELECT id FROM v) AND EXISTS (SELECT 1 FROM v '
        'WHERE v.id = scenes.id AND COALESCE(scenes.play_count, 0) $below v.pc '
        'AND (COALESCE(scenes.play_count, 0) <> v.pc '
        'OR scenes.last_played_at IS NOT v.lp))',
        variables: _vars(<Object?>[
          for (final FeedScenePlay p in chunk) ...<Object?>[
            p.id,
            p.playCount,
            p.lastPlayedAt,
          ],
        ]),
      );
    }
    if (checkpoint != null) {
      await setMeta(FeedMetaKeys.playsCatchUp, checkpoint);
    }
    if (changed > 0) await db.customStatement(FeedIndexStore._bumpVersion);
    return changed;
  });

  /// The mark moved to [mark] and the catch-up's place cleared, in one
  /// transaction.
  Future<void> setPlaysSyncedTo(String mark) => db.transaction(() async {
    await setMeta(FeedMetaKeys.playsSyncedTo, mark);
    await deleteMeta(FeedMetaKeys.playsCatchUp);
  });

  /// A play this app just reported, with the count the server answered
  /// with and [at] (this device's clock, replaced by the server's own time
  /// at the next play sync). On the readers' connection, so it waits for
  /// no build ([_readerSafeWrite]). False when the index has no such
  /// scene or already holds that count.
  Future<bool> recordPlay(int sceneId, int playCount, DateTime at) async =>
      await _readerSafeWrite(
        () => applyPlays(<FeedScenePlay>[
          FeedScenePlay(sceneId, playCount, feedUtc(at)),
        ], strict: true),
      ) >
      0;
}
