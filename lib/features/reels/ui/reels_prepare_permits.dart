/// The places of Reels' preload steps (perf/reels-feed-load, review r2
/// N6, r3 B1): at most [max] NEW native opens of preload steps in flight
/// across every pass. A step that only joins an open of the same scene
/// already running takes no place, so the forward neighbour never waits
/// for the landed reel's open. A newer pass wakes the older pass's
/// waiting steps ([wakeAll]); each then sees it went stale and stops.
///
/// Memory: one completer per waiting step (at most the steps of the
/// passes in flight, ≤ 3 each). O(1) per take, give and wake-up.
library;

import 'dart:async';

class ReelsPreparePermits {
  ReelsPreparePermits(this.max);

  /// Most places held at once.
  final int max;

  int _held = 0;
  final List<Completer<void>> _waiting = <Completer<void>>[];

  /// Places held now (tests, diagnostics).
  int get held => _held;

  /// Waits for a place; false (none taken) once [stale].
  Future<bool> take(bool Function() stale) async {
    while (_held >= max) {
      if (stale()) return false;
      final Completer<void> c = Completer<void>();
      _waiting.add(c);
      await c.future;
    }
    if (stale()) return false;
    _held++;
    return true;
  }

  /// Gives a place back; the longest waiting step tries again.
  void give() {
    _held--;
    if (_waiting.isNotEmpty) _waiting.removeAt(0).complete();
  }

  /// Wakes every waiting step: each checks whether it went stale.
  void wakeAll() {
    for (final Completer<void> c in _waiting) {
      c.complete();
    }
    _waiting.clear();
  }
}
