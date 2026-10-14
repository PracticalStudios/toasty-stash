part of 'reels_players.dart';

/// D150 quiet retry of a failed settled reel.
extension _ReelsRetry on ReelsPlayers {
  bool _isCurrent(int slot) {
    final int? cur = _current;
    return cur != null && ReelsPoolPolicy.slotFor(cur) == slot;
  }

  /// D150: the settled reel failed; it is opened again quietly again
  /// after 5, 15, 30 and 60 s, then every 60 s, at most [quietRetryLimit]
  /// times. A reel that is not settled waits for its swipe back ([play]).
  void _scheduleRetry(int slot) {
    _retry[slot]?.cancel();
    if (!_isCurrent(slot) || _retries[slot] >= quietRetryLimit) return;
    _retry[slot] = Timer(quietRetryDelay(_retries[slot]), () {
      _retry[slot] = null;
      final String? sceneId = _openFor[slot];
      final PlayerService? svc = _slots[slot];
      if (_disposed || sceneId == null || svc == null) return;
      if (!_isCurrent(slot) || svc.state.value.status != PlayerStatus.failed) {
        return;
      }
      _retries[slot]++;
      unawaited(_reopen(slot, sceneId));
    });
  }

  void _endRetry(int slot) {
    _retry[slot]?.cancel();
    _retry[slot] = null;
    _retries[slot] = 0;
  }
}
