import 'dart:collection';

import '../../../core/result.dart';
import '../../feed/engine/feed_models.dart' show FeedItemType;
import '../../feed/engine/feed_engine.dart' show FeedPost;
import '../../feed/index/feed_index_store.dart' show ShuffleCursor;
import 'foryou_scope.dart';
import 'foryou_service.dart' show EngineForYouService;

typedef ForYouPageLoad<T> = Future<Result<T>> Function(bool Function());

/// A timed-out caller must not consume the page's winners.
Future<Result<T>> forYouTimed<T>(
  ForYouPageLoad<T> load,
  void Function() onTimeout,
) {
  bool active = true;
  return load(() => active).timeout(
    EngineForYouService.pageTimeout,
    onTimeout: () {
      active = false;
      onTimeout();
      return Err<T>(const TimeoutFailure('For you took too long'));
    },
  );
}

/// What a screen's list has used so far.
class ForYouRun {
  ForYouRun(this.seed, [this.scope = ForYouScope.none]);

  final int seed;

  /// The criteria this list was started with (Reels quick filters and
  /// picks); a different one starts a new run.
  final ForYouScope scope;
  int page = 0;
  final LinkedHashSet<String> shown = LinkedHashSet<String>();

  /// Pages drawn from a partial index (D58.3).
  int indexPage = 0;

  /// Where this run stands in the index's random window (P2a keyset
  /// paging), for [page] and for [indexPage]; a new run starts at the
  /// window's start.
  final ShuffleCursor indexCursor = ShuffleCursor();
  final ShuffleCursor partialCursor = ShuffleCursor();
  bool plain = false; // This page is a plain pick (D195).

  /// No-index pool: server cards not shown yet, the last server page read
  /// per kind (advanced only after a successful read, so a failed refill
  /// asks for the same page again), and whether a kind ran out.
  final List<FeedPost> pool = <FeedPost>[];
  int scenePage = 0;
  int galleryPage = 0;
  bool scenesDone = false;
  bool galleriesDone = false;

  /// A Home row's two-page window was asked once for this run; a failed
  /// page is then asked again alone, never as another two-page window.
  bool windowTried = false;

  /// The pool refill in flight, if any (N3): a page that timed out keeps
  /// reading, so a later refill waits for it and then asks for the page
  /// after the one it read; two reads of one kind never share a page
  /// number, and a failed read still leaves the page to be asked again.
  Future<Failure?>? _filling;

  /// Runs [fill] once the refill in flight (if any) has finished.
  Future<Failure?> one(Future<Failure?> Function() fill) {
    final Future<Failure?>? before = _filling;
    final Future<Failure?> mine = () async {
      if (before != null) {
        try {
          await before;
        } catch (_) {}
      }
      return fill();
    }();
    _filling = mine;
    return mine;
  }

  void remember(Iterable<String> keys) {
    for (final String k in keys) {
      shown.remove(k);
      shown.add(k);
    }
    while (shown.length > EngineForYouService.shownCap) {
      shown.remove(shown.first);
    }
  }

  /// Candidates for a scoped list: reads server pages (never the index)
  /// until the pool holds [low] scenes or the server has no more.
  ///
  /// A Home row ([ForYouScope.kind]): the first fill asks for the window
  /// (two pages read once); more fills happen only while the pool is still
  /// EMPTY, at most [EngineForYouService.rowEmptyRefills] more (a high
  /// gallery minimum can empty a page), so one ask never chains 8
  /// sequential reads.
  Future<Result<List<FeedPost>>> scopedPool(
    Set<String> skip,
    int low,
    Future<Failure?> Function() fill,
  ) async {
    if (scope.matchesNothing) return const Ok<List<FeedPost>>(<FeedPost>[]);
    pool.removeWhere((FeedPost p) => skip.contains(p.key));
    final bool row = scope.kind != null;
    bool kindDone() =>
        scope.kind == FeedItemType.gallery ? galleriesDone : scenesDone;
    final int limit = row ? 1 + EngineForYouService.rowEmptyRefills : 8;
    for (
      int i = 0;
      i < limit &&
          !kindDone() &&
          ((i == 0 || !row) ? pool.length < low : pool.isEmpty);
      i++
    ) {
      final Failure? f = await fill();
      if (f != null && pool.isEmpty) return Err<List<FeedPost>>(f);
      if (f != null) break;
    }
    return Ok<List<FeedPost>>(List<FeedPost>.of(pool));
  }
}
