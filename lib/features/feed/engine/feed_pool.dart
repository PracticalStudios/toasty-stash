/// In-memory candidate pool for the unfiltered ranked feed (spec §9.9,
/// `AO:src/features/algorithm/pool.ts`). The server/index call itself belongs
/// to the data layer; this class only decides what to ask for and what to
/// keep.
library;

import 'dart:collection';

import 'feed_constants.dart';
import 'feed_models.dart';
import 'feed_settings.dart';
import 'feed_signature.dart';

/// What the data layer should fetch to fill the pool.
final class PoolFillRequest {
  const PoolFillRequest({
    required this.perPage,
    required this.type,
    required this.sort,
    required this.excludedIds,
  });

  /// Always 600.
  final int perPage;

  /// `all`, `scenes`, or `galleries`.
  final String type;

  /// `random_<sessionSeed>`.
  final String sort;

  /// Shown history plus every key already in the pool.
  final List<String> excludedIds;
}

/// Candidate buffer served across several pages (one fill per ~3 pages).
final class CandidatePool {
  List<FeedPost> _candidates = [];
  String _key = '';
  /// Keys already taken into the pool for this key, oldest first. Capped
  /// at [seenCap] (E17) so a long session keeps O(pool + history) keys.
  LinkedHashSet<String> _seen = LinkedHashSet<String>();

  /// Pool fetch size plus the shown-history limit (600 + 500).
  static const int seenCap =
      FeedConstants.poolFetchSize + FeedConstants.maxRecentlyShownDefault;

  /// Keys remembered for de-duplication (bounded by [seenCap]).
  int get seenCount => _seen.length;

  /// Current pool key ('' when empty/invalidated).
  String get key => _key;

  /// Candidates held now.
  List<FeedPost> get candidates => List.unmodifiable(_candidates);

  /// Pool minus [recentlyShown]; null when constraints are active, the key
  /// changed, the pool is empty, or nothing is left. O(P + H).
  List<FeedPost>? getPoolCandidates(
    FeedConstraints constraints,
    List<String> recentlyShown,
  ) {
    if (constraints.active) return null;
    if (_key != computePoolKey(constraints) || _candidates.isEmpty) return null;
    final excluded = recentlyShown.toSet();
    final out = [for (final c in _candidates) if (!excluded.contains(c.key)) c];
    return out.isEmpty ? null : out;
  }

  /// Constraints active → false; key changed → true; else fewer than 400 left.
  bool needsRefill(FeedConstraints constraints) {
    if (constraints.active) return false;
    if (_key != computePoolKey(constraints)) return true;
    return _candidates.length < FeedConstants.poolRefillThreshold;
  }

  /// Clear everything (control changes).
  void invalidate() {
    _candidates = [];
    _key = '';
    _seen = LinkedHashSet<String>();
  }

  /// Remove items just committed to a page.
  void drain(List<String> shownIds) {
    if (_candidates.isEmpty) return;
    final shown = shownIds.toSet();
    _candidates = [for (final c in _candidates) if (!shown.contains(c.key)) c];
  }

  /// Start a fill: null when constraints are active; a key change clears the
  /// pool first. Returns what to fetch.
  PoolFillRequest? beginFill({
    required FeedConstraints constraints,
    required List<String> recentlyShown,
    required int sessionSeed,
  }) {
    if (constraints.active) return null;
    final current = computePoolKey(constraints);
    if (_key != current) {
      _candidates = [];
      _seen = LinkedHashSet<String>();
      _key = current;
    }
    final excluded = <String>{...recentlyShown, for (final c in _candidates) c.key};
    return PoolFillRequest(
      perPage: FeedConstants.poolFetchSize,
      type: switch (constraints.filterMode) {
        FeedFilterMode.scenes => 'scenes',
        FeedFilterMode.galleries => 'galleries',
        FeedFilterMode.all => 'all',
      },
      sort: 'random_$sessionSeed',
      excludedIds: excluded.toList(),
    );
  }

  /// Finish a fill with the fetched rows: galleries under [galleryMinImages]
  /// dropped, rows converted to scoring posts, keys already seen skipped.
  /// Returns how many were added.
  int completeFill(List<IndexCandidate> rows, {required int galleryMinImages}) {
    var added = 0;
    for (final row in rows) {
      if (row.type == FeedItemType.gallery &&
          (row.imageCount ?? 0) < galleryMinImages) {
        continue;
      }
      final post = row.toScoringPost();
      if (!_seen.add(post.key)) continue;
      _candidates.add(post);
      added++;
    }
    while (_seen.length > seenCap) {
      _seen.remove(_seen.first);
    }
    return added;
  }
}
