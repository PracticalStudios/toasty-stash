part of 'feed_previews.dart';

/// D150 quiet retry of the playing card when its preview failed.
extension _FeedRetry on FeedPreviews {
  /// D150: the playing card's preview failed; it is opened again quietly
  /// again (see [_retry]). A card scrolled away stops it; a tap or a
  /// scroll back opens it again at once, as before.
  void _scheduleRetry(String key) {
    if (_disposed || key != _current) return;
    final int done = _retries[key] ?? 0;
    if (done >= quietRetryLimit) return;
    _retry?.cancel();
    _retry = Timer(quietRetryDelay(done), () {
      _retry = null;
      final FeedPreviewSlot? slot = _slots[key];
      if (_disposed || _suspended || _current != key || slot == null) return;
      if (!slot.failed) return;
      _retries[key] = done + 1;
      final bool paused = slot.userPaused;
      _release(key);
      _current = null;
      setCurrent(key);
      _slots[key]?.userPaused = paused; // A held card stays held.
    });
  }
}
