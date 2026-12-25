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

  /// Opens the original of [slot]'s failed reel again at its position (a
  /// quiet retry, or a swipe back to it); playing when it is the settled
  /// reel. No-op when the slot holds no player or no longer failed.
  Future<void> _reopen(int slot, String sceneId) async {
    if (slot < 0 || _disposed) return;
    final PlayerService? svc = _slots[slot];
    if (svc == null || !_holding[slot]) return;
    final Result<SceneDetail?> r;
    try {
      r = await loadScene(sceneId).timeout(ReelsPoolPolicy.sceneLoadTimeout);
    } on TimeoutException {
      return;
    }
    final SceneDetail? detail = r.valueOrNull;
    if (_disposed || detail == null || !identical(_slots[slot], svc)) return;
    final PlayableScene scene = playableSceneFromDetail(detail);
    final PlaybackSource? first = ReelsPlayers._source(scene);
    final PlayerSnapshot before = svc.state.value;
    if (first == null || before.status != PlayerStatus.failed) return;
    // A later prepare for the same scene is a no-op again.
    _openFor[slot] = sceneId;
    _openFuture[slot] = Future<bool>.value(true);
    await svc.open(
      PlayerOpenRequest(
        scene: scene,
        first: first,
        startAt: before.position,
        autoPlay: _isCurrent(slot) && !_held,
      ),
    );
  }

  void _endRetry(int slot) {
    _retry[slot]?.cancel();
    _retry[slot] = null;
    _retries[slot] = 0;
  }
}
