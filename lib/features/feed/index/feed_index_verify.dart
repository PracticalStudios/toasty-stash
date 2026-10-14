// Prune and deep verify of the Feed index (spec §5.2), split out of
// `feed_index_sync.dart` (size rule). Cancellable per page and under the
// build lease (repair r1, P2-2).
part of 'feed_index_sync.dart';

/// Result of a deep verify (`AO:feed-backend.py:1694-1806`).
class FeedVerifyResult {
  const FeedVerifyResult({
    this.serverScenes = 0,
    this.serverGalleries = 0,
    this.extrasPruned = 0,
    this.extrasRetained = 0,
    this.missingAdded = 0,
  });

  final int serverScenes;
  final int serverGalleries;
  final int extrasPruned;
  final int extrasRetained;
  final int missingAdded;
}

extension FeedIndexVerify on FeedIndexSync {
  // ------------------------------------------------------------ prune

  /// Deletes the given ids the server confirms are gone, 100 per check;
  /// ids that cannot be checked are kept (`AO:feed-backend.py:1576-1647`).
  /// Returns (deleted, retained). [cancelled] stops it before the next
  /// check and before the next delete.
  Future<(int, int)> prune({
    List<String> sceneIds = const <String>[],
    List<String> galleryIds = const <String>[],
    FeedCancelled? cancelled,
  }) async {
    final FeedCancelled stop = cancelled ?? () => false;
    int deleted = 0;
    int retained = 0;
    Future<void> run(List<String> ids, bool galleries) async {
      final List<String> clean = <String>{
        for (final String id in ids)
          if ((int.tryParse(id) ?? 0) > 0) id,
      }.toList();
      for (int i = 0; i < clean.length; i += 100) {
        if (_halt(stop)) return;
        final List<String> chunk = clean.sublist(
          i,
          i + 100 > clean.length ? clean.length : i + 100,
        );
        // Through `_page` (repair r2, P3-N5): the check renews the lease,
        // has the page timeout, and the stop signal drops it in flight.
        final Result<FeedIdCheck> r = await _page(
          () async => Ok<FeedIdCheck>(
            await remote.checkIds(chunk, galleries: galleries),
          ),
          beat: true,
        );
        final FeedIdCheck? c = r.valueOrNull;
        if (c == null || _halt(stop)) return;
        final List<int> gone = <int>[
          for (final String id in c.absent) ?int.tryParse(id),
        ];
        retained += chunk.length - gone.length;
        deleted += await _write(
          () => store.deleteItems(
            sceneIds: galleries ? const <int>[] : gone,
            galleryIds: galleries ? gone : const <int>[],
          ),
        );
      }
    }

    await run(sceneIds, false);
    await run(galleryIds, true);
    return (deleted, retained);
  }

  // ----------------------------------------------------------- verify

  /// Deep verify (spec §5.2): server ids and index ids are walked side by
  /// side; ids only in the index are pruned after the server confirms
  /// them gone, ids only on the server are fetched and added (cursor
  /// untouched). Cooldown [verifyCooldown] unless [force]; a finished
  /// full build counts as one. [cancelled] (and a lost lease, and the
  /// stop signal) stop it before the next server page and the next write
  /// (P2-2); each id page renews the lease.
  Future<Result<FeedVerifyResult>> verify({
    bool force = false,
    FeedCancelled? cancelled,
  }) => _verifying ??= _verify(
    force,
    cancelled ?? () => false,
  ).whenComplete(() => _verifying = null);

  Future<Result<FeedVerifyResult>> _verify(
    bool force,
    FeedCancelled cancelled,
  ) async {
    final DateTime now = _clock();
    if (!force) {
      final DateTime? last = DateTime.tryParse(
        await store.meta(FeedMetaKeys.lastVerifyAt) ?? '',
      );
      if (last != null && now.difference(last) < verifyCooldown) {
        return const Ok(FeedVerifyResult());
      }
    }
    try {
      final _VerifyTally s = _VerifyTally();
      final Failure? sf = await _merge(
        table: 'scenes',
        serverIds: (int last) => remote.sceneIdsAfter(last, pageSize),
        tally: s,
        galleries: false,
        cancelled: cancelled,
      );
      if (sf != null) return Err(sf);
      final _VerifyTally g = _VerifyTally();
      final Failure? gf = await _merge(
        table: 'galleries',
        serverIds: (int last) => remote.galleryIdsAfter(last, pageSize),
        tally: g,
        galleries: true,
        cancelled: cancelled,
      );
      if (gf != null) return Err(gf);
      await _write(
        () => store.setMeta(FeedMetaKeys.lastVerifyAt, feedUtc(now)),
      );
      return Ok(
        FeedVerifyResult(
          serverScenes: s.server,
          serverGalleries: g.server,
          extrasPruned: s.pruned + g.pruned,
          extrasRetained: s.retained + g.retained,
          missingAdded: s.added + g.added,
        ),
      );
    } on FeedLeaseLost {
      return const Err(FeedIndexSync._lost);
    } on _StoppedFailure {
      // A stop during a write (repair r3, R3-N1): the verify answers,
      // it does not throw.
      return const Err(CancelledFailure());
    } catch (e) {
      // Repair r2 (P2-N2): a database error ends the verify with an
      // answer, never a throw. A lock error (another connection held the
      // write lock past `busy_timeout`) is "busy", like the incremental
      // update's: the coordinator retries silently.
      return Err(
        isFeedLockError(e)
            ? CancelledFailure('Feed index busy: $e')
            : UnknownFailure('Feed index verify failed', e),
      );
    }
  }

  Future<Failure?> _merge({
    required String table,
    required Future<Result<List<String>>> Function(int lastId) serverIds,
    required _VerifyTally tally,
    required bool galleries,
    required FeedCancelled cancelled,
  }) async {
    Failure? halted() => !_halt(cancelled)
        ? null
        : leaseLost
        ? FeedIndexSync._lost
        : const CancelledFailure();
    final List<String> extras = <String>[];
    final List<String> missing = <String>[];
    Future<Failure?> flush({bool all = false}) async {
      if (extras.length >= 100 || (all && extras.isNotEmpty)) {
        final Failure? h = halted();
        if (h != null) return h;
        final (int d, int r) = await prune(
          sceneIds: galleries ? const <String>[] : extras,
          galleryIds: galleries ? extras : const <String>[],
          cancelled: cancelled,
        );
        tally.pruned += d;
        tally.retained += r;
        extras.clear();
      }
      if (missing.length >= 100 || (all && missing.isNotEmpty)) {
        final Failure? h = halted();
        if (h != null) return h;
        final Failure? f = await _addMissing(
          List<String>.of(missing),
          galleries,
          cancelled,
        );
        if (f != null) return f;
        tally.added += missing.length;
        missing.clear();
      }
      return halted();
    }

    List<int> server = <int>[];
    int si = 0;
    int serverLast = 0;
    bool serverDone = false;
    List<int> local = <int>[];
    int li = 0;
    int localLast = 0;
    bool localDone = false;
    Future<Failure?> fillServer() async {
      if (serverDone || si < server.length) return null;
      final Failure? h = halted();
      if (h != null) return h;
      final Result<List<String>> r = await _page(
        () => serverIds(serverLast),
        beat: true,
      );
      if (r case Err<List<String>>(:final Failure failure)) return failure;
      final Failure? after = halted();
      if (after != null) return after;
      server = <int>[for (final String id in r.valueOrNull!) ?int.tryParse(id)]
        ..sort();
      si = 0;
      tally.server += server.length;
      if (server.length < pageSize || server.isEmpty) serverDone = true;
      if (server.isNotEmpty) {
        if (server.last <= serverLast) serverDone = true;
        serverLast = server.last;
      }
      return null;
    }

    Future<void> fillLocal() async {
      if (localDone || li < local.length) return;
      local = await store.idsAfter(table, localLast, pageSize);
      li = 0;
      if (local.length < pageSize) localDone = true;
      if (local.isNotEmpty) localLast = local.last;
    }

    while (true) {
      final Failure? f = await fillServer();
      if (f != null) return f;
      await fillLocal();
      final bool hasS = si < server.length;
      final bool hasL = li < local.length;
      if (!hasS && !hasL) break;
      if (hasS && hasL && server[si] == local[li]) {
        si++;
        li++;
      } else if (hasS && (!hasL || server[si] < local[li])) {
        missing.add('${server[si++]}');
      } else {
        extras.add('${local[li++]}');
      }
      final Failure? ff = await flush();
      if (ff != null) return ff;
    }
    return flush(all: true);
  }

  Future<Failure?> _addMissing(
    List<String> ids,
    bool galleries,
    FeedCancelled cancelled,
  ) async {
    final FeedIndexLookups l = FeedIndexLookups();
    if (galleries) {
      final Result<List<FeedServerGallery>> r = await _page(
        () => remote.galleriesByIds(ids),
        beat: true,
      );
      if (r case Err<List<FeedServerGallery>>(:final Failure failure)) {
        return failure;
      }
      if (_halt(cancelled)) return const CancelledFailure();
      final List<FeedIndexGalleryRow> rows = <FeedIndexGalleryRow>[
        for (final FeedServerGallery g in r.valueOrNull!) ?feedGalleryRow(g, l),
      ];
      await _write(() => store.upsertChanged(galleries: rows, lookups: l));
    } else {
      final Result<List<FeedServerScene>> r = await _page(
        () => remote.scenesByIds(ids),
        beat: true,
      );
      if (r case Err<List<FeedServerScene>>(:final Failure failure)) {
        return failure;
      }
      if (_halt(cancelled)) return const CancelledFailure();
      final List<FeedIndexSceneRow> rows = <FeedIndexSceneRow>[
        for (final FeedServerScene s in r.valueOrNull!) ?feedSceneRow(s, l),
      ];
      await _write(() => store.upsertChanged(scenes: rows, lookups: l));
    }
    return null;
  }
}

class _VerifyTally {
  int server = 0;
  int pruned = 0;
  int retained = 0;
  int added = 0;
}
