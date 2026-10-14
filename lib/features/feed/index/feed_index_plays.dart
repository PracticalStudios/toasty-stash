// The play sync of the Feed index (D231), split out of
// `feed_index_sync.dart` (size rule).
//
// Stash does not move a scene's `updated_at` when it is played, so the
// incremental update (items changed after the cursor) never brought a play
// made after the first build: play counts and last-played times stayed as
// the build read them, and For you's profile with them. This sync reads
// the play data on its own, after every incremental update:
//
// * routine: the played scenes, last played first, from the top down to
//   the mark (`plays_synced_to`: the newest play already in the rows).
//   20 new plays on any library size: one request of 100 three-field rows
//   (≈ 7 KB), one statement, one meta write. Nothing new: one request, no
//   write.
// * catch-up, once, for an index finished before this sync existed (no
//   mark): every played scene by id (keyset), 1000 per request, its place
//   stored with each page, so it resumes where it stopped. P played scenes
//   cost 2 + P / 1000 requests (≈ 70 KB each) and 4 statements a page:
//   5,000 played of 50,000 → 7 requests, all 50,000 played → 52.
//
// A first build puts the mark down before its first page (the newest play
// the server has then), so a new index needs no catch-up. A routine walk
// that finds the server's played total lower on a later page than the
// highest count seen in this run (a played scene left the list, so every
// later row moved up one and a row would be skipped) stops with the mark
// unmoved; the next run reads again from the top.
//
// A play recorded elsewhere with a time older than the mark (back-dated by
// another tool) is not picked up until a full rebuild. A play removed on the
// server is not taken back.
part of 'feed_index_sync.dart';

/// A [FeedIndexRemote] that also reads the played scenes' play data on its
/// own. A remote without it (a test fake) gets no play sync.
abstract interface class FeedPlaysRemote {
  /// Played scenes with id > [lastId], by id ascending.
  Future<Result<List<FeedServerPlay>>> scenePlaysAfterId(
    int lastId,
    int perPage,
  );

  /// Page [page] (1-based) of the played scenes, last played first, with
  /// the server's total of played scenes.
  Future<Result<FeedServerPlayPage>> recentScenePlays(int page, int perPage);
}

extension FeedIndexPlays on FeedIndexSync {
  /// The incremental update, then the play sync when the update went
  /// through. A play sync that stopped (a failed page, a cancel, a lost
  /// lease) is reported in [FeedIncrementalResult.playsFailed] only: the
  /// mark did not move, the next update runs it again, and the update
  /// itself still counts as done.
  Future<FeedIncrementalResult> _incrementalWithPlays(
    FeedCancelled cancelled,
  ) async {
    final FeedIncrementalResult r = await _runIncremental(cancelled);
    if (r.needsBuild || r.failed) return r;
    final int? plays = await syncPlays(cancelled: cancelled);
    return FeedIncrementalResult(
      scenes: r.scenes,
      galleries: r.galleries,
      plays: plays ?? 0,
      playsFailed: plays == null,
    );
  }

  /// Brings the index's play data up to the server's (see the file
  /// comment). Returns how many rows changed; null when it stopped before
  /// the end (the mark stays, and every page already written is a set of
  /// valid rows). Never throws.
  Future<int?> syncPlays({FeedCancelled? cancelled}) async {
    final Object plays = remote;
    if (plays is! FeedPlaysRemote) return 0;
    final FeedCancelled stop = cancelled ?? () => false;
    try {
      if (!await store.isComplete()) return 0; // the build's own rows
      final String? mark = await store.playsSyncedTo();
      return mark == null
          ? await _catchUpPlays(plays, stop)
          : await _recentPlays(plays, mark, stop);
    } catch (_) {
      // Lost lease, stop, busy or unreadable index: the next update's.
      return null;
    }
  }

  /// The newest play the server has now ([feedUtc] form); the epoch when
  /// nothing was played; null when the read failed.
  Future<String?> _newestPlay(FeedPlaysRemote plays) async {
    final Result<FeedServerPlayPage> r = await _page(
      () => plays.recentScenePlays(1, 1),
      beat: true,
    );
    final List<FeedServerPlay>? top = r.valueOrNull?.plays;
    if (top == null) return null;
    final DateTime? at = top.firstOrNull?.lastPlayedAt;
    return at == null ? feedEpochCursor : feedUtc(at);
  }

  /// Start of a live first build: the mark is the newest play the server
  /// has before the first page is read, so every row the build writes is
  /// at least that current. A failed read leaves no mark (the finished
  /// index is then caught up like an older one).
  Future<void> _markPlaysAtBuildStart() async {
    final Object plays = remote;
    if (plays is! FeedPlaysRemote) return;
    final String? newest = await _newestPlay(plays);
    if (newest == null) return;
    await _write(() => store.setPlaysSyncedTo(newest));
  }

  /// Rows for the index out of one server page (ids that are not numbers
  /// and scenes without a play time are left out).
  List<FeedScenePlay> _playRows(Iterable<FeedServerPlay> page) =>
      <FeedScenePlay>[
        for (final FeedServerPlay p in page)
          if ((int.tryParse(p.id), p.lastPlayedAt) case (
            final int id,
            final DateTime at,
          ))
            FeedScenePlay(id, p.playCount, feedUtc(at)),
      ];

  Future<int?> _recentPlays(
    FeedPlaysRemote plays,
    String mark,
    FeedCancelled cancelled,
  ) async {
    final int size = math.min(pageSize, feedPlaysPageSize);
    String newest = mark;
    int changed = 0;
    int? highestCount; // the highest played total seen on this run's pages
    for (int page = 1; page <= maxPages; page++) {
      if (_halt(cancelled)) return null;
      final Result<FeedServerPlayPage> r = await _page(
        () => plays.recentScenePlays(page, size),
        beat: true,
      );
      final FeedServerPlayPage? answer = _halt(cancelled)
          ? null
          : r.valueOrNull;
      if (answer == null) return null;
      final List<FeedServerPlay> items = answer.plays;
      // The total only falls when a played scene leaves the list, and a row
      // that leaves moves every later row up one: the row at the page
      // boundary would be skipped. So a total lower than the highest seen in
      // this run stops the walk before
      // this page's rows are written (the mark stays; the next run reads
      // again). A higher total (a new play shifts rows down) only repeats a
      // row, which writes nothing new. No total (null): no check.
      final int? count = answer.count;
      if (count != null) {
        if (highestCount != null && count < highestCount) return null;
        highestCount = math.max(highestCount ?? count, count);
      }
      // Played at the mark's second or later (the one at the mark is read
      // again every time and changes nothing).
      final List<FeedScenePlay> rows = <FeedScenePlay>[
        for (final FeedScenePlay p in _playRows(items))
          if (p.lastPlayedAt.compareTo(mark) >= 0) p,
      ];
      if (rows.isNotEmpty) {
        changed += await _write(() => store.applyPlays(rows));
        for (final FeedScenePlay p in rows) {
          if (p.lastPlayedAt.compareTo(newest) > 0) newest = p.lastPlayedAt;
        }
      }
      // A short page, or a play older than the mark: the rest is known.
      if (items.length < size ||
          items.any((FeedServerPlay p) {
            final DateTime? at = p.lastPlayedAt;
            return at != null && feedUtc(at).compareTo(mark) < 0;
          })) {
        if (newest != mark) {
          final String to = newest;
          await _write(() => store.setPlaysSyncedTo(to));
        }
        return changed;
      }
      await yieldBetweenPages?.call(() => _halt(cancelled));
    }
    return null; // the page cap is a safety stop, not the end
  }

  Future<int?> _catchUpPlays(
    FeedPlaysRemote plays,
    FeedCancelled cancelled,
  ) async {
    // Resumed: the place and the mark the first run read. The mark is read
    // BEFORE the walk, so a play made while it runs (on a scene already
    // passed) is newer than the mark and the next routine sync reads it.
    final List<String>? at = (await store.meta(FeedMetaKeys.playsCatchUp))
        ?.split('|');
    int lastId = at != null && at.length == 2 ? int.tryParse(at[0]) ?? 0 : 0;
    final String? mark = lastId > 0 ? at![1] : await _newestPlay(plays);
    if (mark == null) return null;
    int changed = 0;
    for (int n = 0; n < maxPages; n++) {
      if (_halt(cancelled)) return null;
      final int from = lastId;
      final Result<List<FeedServerPlay>> r = await _page(
        () => plays.scenePlaysAfterId(from, pageSize),
        beat: true,
      );
      final List<FeedServerPlay>? items = _halt(cancelled)
          ? null
          : r.valueOrNull;
      if (items == null) return null;
      // The highest readable id on the page (a row whose id is not a
      // number does not end the walk).
      int next = from;
      for (final FeedServerPlay p in items) {
        next = math.max(next, int.tryParse(p.id) ?? from);
      }
      // A full page that does not move forward: stopped, never "done".
      if (items.length >= pageSize && next <= from) return null;
      if (items.length < pageSize) {
        // The last page and the mark in one transaction.
        return changed +
            await _write(() async {
              final int rows = await store.applyPlays(_playRows(items));
              await store.setPlaysSyncedTo(mark);
              return rows;
            });
      }
      changed += await _write(
        () => store.applyPlays(_playRows(items), checkpoint: '$next|$mark'),
      );
      lastId = next;
      await yieldBetweenPages?.call(() => _halt(cancelled));
    }
    return null; // the page cap is a safety stop, not the end
  }
}
