// The Reels controller's gestures, keys and overlay back handling (pure
// move out of `reels_controller.dart`, D84.14 split by job): tap / hold,
// the keyboard and the back ladder, ported from Kotlin `ui/pages/
// ReelsPage.kt`. A private extension of the same library, so it reads and
// replaces the controller's state as before.
part of 'reels_controller.dart';

extension _ReelsGestures on ReelsController {
  // ---------------------------------------------------------------------
  // Gestures and keys

  /// `ReelsPage.kt:503-514`.
  void _onTap(bool isPlaying) {
    final sc = _sc;
    if (sc == null || sc.overlay != ReelsOverlay.none) return;
    if (!_hasSettledPlayer || _tapRestored()) return;
    if (isPlaying) {
      _emit(ReelsPause(sc.settledPage));
      _setScreen(sc.copyWith(isPaused: true));
    } else {
      _emit(ReelsPlay(sc.settledPage));
      _setScreen(sc.copyWith(isPaused: false));
    }
  }

  /// A play/pause tap on a restored reel still loading flips how it comes
  /// back. No play or pause command: the kept position stays.
  bool _tapRestored() {
    final sc = _sc!;
    final page = sc.settledPage;
    if (sc.restoredPage != page) return false;
    final job = sc.settleJob;
    final held = (job?.held ?? false) || sc.pausedPage == page;
    _setScreen(
      sc.copyWith(
        isPaused: !held,
        pausedPage: held ? null : page,
        settleJob: job == null ? null : ReelsSettleJob(job.page, job.stage),
      ),
    );
    return true;
  }

  /// Press and hold = 2x (D51.2; replaces the fork's long-press scrub,
  /// `ReelsPage.kt:532-549`): the long-press haptic, the settled player
  /// at 2x, and the controls hide until the finger lifts.
  void _onHold(bool on) {
    final sc = _sc;
    if (sc == null) return;
    if (!on) {
      if (!sc.fast) return;
      _setScreen(sc.copyWith(fast: false));
      if (_hasSettledPlayer) _emit(ReelsSetSpeed(sc.settledPage, 1));
      return;
    }
    if (sc.fast || sc.overlay != ReelsOverlay.none || !_hasSettledPlayer) {
      return;
    }
    _emit(const ReelsHaptic());
    _emit(ReelsSetSpeed(sc.settledPage, 2));
    _setScreen(sc.copyWith(fast: true));
  }

  /// `ReelsPage.kt:415-482`.
  void _onKey(ReelsKeyDown k) {
    final sc = _sc;
    if (sc == null) return;
    if (sc.overlay != ReelsOverlay.none) {
      // Only Back/Escape, which closes the overlay; the info detail is NOT
      // cleared on this path.
      if (k.key == ReelsKey.back) _setOverlay(ReelsOverlay.none);
      return;
    }
    var next = sc;
    final size = _s.sceneIds.length;
    switch (k.key) {
      case ReelsKey.up:
        if (sc.currentPage > 0) _emit(ReelsAnimateToPage(sc.currentPage - 1));
      case ReelsKey.down:
        if (sc.currentPage < size - 1) {
          _emit(ReelsAnimateToPage(sc.currentPage + 1));
        }
      case ReelsKey.left:
        if (_hasSettledPlayer) {
          _emit(ReelsSeek(sc.settledPage, sc.skip.backFrom(k.positionMs)));
        }
      case ReelsKey.right:
        if (_hasSettledPlayer) {
          _emit(
            ReelsSeek(
              sc.settledPage,
              sc.skip.forwardFrom(k.positionMs, k.durationMs),
            ),
          );
        }
      case ReelsKey.enter:
        if (_tapRestored()) return;
        if (_hasSettledPlayer) {
          if (k.isPlaying) {
            _emit(ReelsPause(sc.settledPage));
            next = next.copyWith(isPaused: true);
          } else {
            _emit(ReelsPlay(sc.settledPage));
            next = next.copyWith(isPaused: false);
          }
        }
      case ReelsKey.back:
        _emit(const ReelsNavigateBack());
      case ReelsKey.other:
        break;
    }
    _setScreen(next);
  }

  /// Overlay back handlers (`ReelsPage.kt:641-678`); with no overlay, back
  /// leaves the screen.
  void _onSystemBack() {
    final sc = _sc;
    if (sc == null) return;
    switch (sc.overlay) {
      case ReelsOverlay.info:
        _setOverlay(ReelsOverlay.none);
        _s = _s.copyWith(sceneDetailId: null);
      case ReelsOverlay.sort:
        _setOverlay(ReelsOverlay.none);
      case ReelsOverlay.filter:
        _setOverlay(ReelsOverlay.none);
      case ReelsOverlay.none:
        _emit(const ReelsNavigateBack());
    }
  }
}
