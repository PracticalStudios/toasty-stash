// Tag and performer names for the Feed index (bandwidth review r1 #9), split
// out of `feed_index_sync.dart` (size rule): rows carry ids only, the names
// come from these sweeps.
part of 'feed_index_sync.dart';

/// A [FeedIndexRemote] that also reads tag and performer names on their
/// own (bandwidth review r1 #9). The index rows then carry ids only (their
/// names repeated in every row were about half of a full build's
/// download): a build reads every name once, each update the names changed
/// after the cursor. A remote without it (a test fake) returns names inside
/// its rows and the sweeps are skipped.
abstract interface class FeedNamesRemote {
  /// Page [page] (1-based) of every tag / performer, by id.
  Future<Result<List<FeedServerRef>>> tagNames(int page, int perPage);
  Future<Result<List<FeedServerRef>>> performerNames(int page, int perPage);

  /// Page [page] of the tags / performers changed after [cursor].
  Future<Result<List<FeedServerRef>>> tagsChangedAfter(
    String cursor,
    int page,
    int perPage,
  );
  Future<Result<List<FeedServerRef>>> performersChangedAfter(
    String cursor,
    int page,
    int perPage,
  );
}

extension FeedIndexNames on FeedIndexSync {
  /// Reads every page of each of [reads] (tags, performers: names only,
  /// page numbers from 1 until a short or empty page or [maxPages]) and
  /// writes each page's names through [write]; [into] picks the lookup map
  /// each read fills. Null when done, else the failure.
  Future<Failure?> _sweepNames({
    required FeedCancelled cancelled,
    required List<Future<Result<List<FeedServerRef>>> Function(int page)> reads,
    required List<Map<int, String> Function(FeedIndexLookups l)> into,
    required Future<void> Function(FeedIndexLookups l) write,
    bool beat = false,
  }) async {
    for (int k = 0; k < reads.length; k++) {
      for (int page = 1; page <= maxPages; page++) {
        if (_halt(cancelled)) {
          return leaseLost ? FeedIndexSync._lost : const CancelledFailure();
        }
        final Result<List<FeedServerRef>> r = await _page(
          () => reads[k](page),
          beat: beat,
        );
        if (r case Err<List<FeedServerRef>>(:final Failure failure)) {
          return failure;
        }
        // Cancelled while the page was in flight: it is not written.
        if (_halt(cancelled)) {
          return leaseLost ? FeedIndexSync._lost : const CancelledFailure();
        }
        final List<FeedServerRef> refs = r.valueOrNull!;
        if (refs.isEmpty) break;
        final FeedIndexLookups l = FeedIndexLookups();
        final Map<int, String> names = into[k](l);
        for (final FeedServerRef ref in refs) {
          final int? id = int.tryParse(ref.id);
          if (id != null && ref.name.isNotEmpty) names[id] = ref.name;
        }
        if (!l.isEmpty) await write(l);
        await yieldBetweenPages?.call(() => _halt(cancelled));
        if (refs.length < pageSize) break;
      }
    }
    return null;
  }
}
