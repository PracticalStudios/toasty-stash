/// Reels 3-player pool rules (REELS-PORT-SPEC §5).
///
/// Kotlin: `ui/pages/reels/ReelsPlayerPool.kt`, preload/settle rules
/// `ui/pages/ReelsPage.kt:249-346`. Pure policy: which page goes to which
/// player, which pages to prepare, which players to stop.
library;

/// One page to load and prepare during a preload pass.
class ReelsPreloadStep {
  const ReelsPreloadStep(this.page, {required this.preCache});

  final int page;

  /// Also write the first [ReelsPoolPolicy.preCacheBytes] of the stream to
  /// the disk cache after preparing (adjacent pages only).
  final bool preCache;

  @override
  bool operator ==(Object other) =>
      other is ReelsPreloadStep &&
      other.page == page &&
      other.preCache == preCache;

  @override
  int get hashCode => Object.hash(page, preCache);

  @override
  String toString() => 'Preload($page${preCache ? ', preCache' : ''})';
}

abstract final class ReelsPoolPolicy {
  /// Number of players (`ReelsPlayerPool.kt:37`).
  static const int poolSize = 3;

  /// Shared disk cache (`ReelsPlayerPool.kt:38,52-58`).
  static const String cacheDirName = 'reels_video_cache';
  static const int cacheBytes = 150 * 1024 * 1024;

  /// Bytes written ahead for adjacent pages (`ReelsPlayerPool.kt:39`).
  static const int preCacheBytes = 1024 * 1024;

  /// Player buffering (`ReelsPlayerPool.kt:108-117`). Recorded for
  /// parity only: the video_player plugin exposes none of these, see
  /// `player/service/platform_player_backend.dart` (packet R15).
  static const Duration minBuffer = Duration(seconds: 15);
  static const Duration maxBuffer = Duration(seconds: 30);
  static const Duration bufferForPlayback = Duration(milliseconds: 1500);
  static const Duration bufferAfterRebuffer = Duration(seconds: 3);
  static const int targetBufferBytes = 40 * 1024 * 1024;
  static const Duration backBuffer = Duration.zero;

  /// Platform HTTP source timeouts (`ReelsPlayerPool.kt:64-65`).
  static const Duration connectTimeout = Duration(seconds: 5);
  static const Duration readTimeout = Duration(seconds: 30);

  /// Full scene load for one page (`ReelsPage.kt:227`).
  static const Duration sceneLoadTimeout = Duration(seconds: 15);

  /// Players are created repeating one item (`ReelsPlayerPool.kt:122`).
  static const bool defaultRepeatOne = true;

  /// Slot of [page]: Kotlin `pageIndex % 3`, whose result keeps the sign of
  /// the page, so page −1 maps to −1 (no slot) (`ReelsPlayerPool.kt:131`).
  static int slotFor(int page) => page.remainder(poolSize);

  /// Slots kept playing-ready around [current]: those of current, current−1
  /// and current+1 (`ReelsPlayerPool.kt:198-210`). At page 0 the "previous"
  /// slot is −1 and matches nothing, so only the slots of pages 0 and 1 are
  /// kept (REELS-PORT-SPEC §12 item 5).
  ///
  /// With [listSize] (packet R15), the last page keeps no "next" slot: that
  /// slot can only hold page current−2, an obsolete preparation, so its
  /// native player is freed. Kotlin kept it alive until the next swipe.
  static Set<int> keptSlots(int current, {int? listSize}) => {
    slotFor(current),
    slotFor(current - 1),
    if (listSize == null || current + 1 < listSize) slotFor(current + 1),
  };

  /// Slots (among 0..2) to stop on settling at [current].
  static List<int> distantSlots(int current, {int? listSize}) {
    final kept = keptSlots(current, listSize: listSize);
    return [
      for (var s = 0; s < poolSize; s++)
        if (!kept.contains(s)) s,
    ];
  }

  /// Preload pass for a new target page (`ReelsPage.kt:249-280`):
  /// the target (unless it is the settled page), then target−1 and
  /// target+1 when inside the list and not the target or settled page; those
  /// two are also pre-cached. A target outside the list does nothing.
  static List<ReelsPreloadStep> preloadPlan({
    required int target,
    required int settled,
    required int listSize,
  }) {
    if (target < 0 || target >= listSize) return const [];
    return [
      if (target != settled) ReelsPreloadStep(target, preCache: false),
      for (final adj in [target - 1, target + 1])
        if (adj >= 0 && adj < listSize && adj != target && adj != settled)
          ReelsPreloadStep(adj, preCache: true),
    ];
  }

  /// Whether a video surface is shown for [page] (`ReelsPage.kt:556-558`).
  static bool showsSurface({
    required int page,
    required int settled,
    required int listSize,
  }) => listSize > 0 && page < listSize && (page - settled).abs() <= 1;

  /// Pages the swipe list reports (`ReelsPage.kt:200`).
  static int pagerPageCount(int listSize) => listSize < 1 ? 1 : listSize;

  /// Page the swipe list opens at (`ReelsPage.kt:199`).
  static int initialPage(int savedIndex, int listSize) {
    final hi = listSize - 1 < 0 ? 0 : listSize - 1;
    return savedIndex.clamp(0, hi);
  }
}
