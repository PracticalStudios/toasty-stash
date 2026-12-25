// D263: whether the reel counts towards hiding the controls.
part of 'reels_screen.dart';

extension _ReelsHide on _ReelsViewState {
  /// Follows the runtime: the setting, a pause (everything back) and a new
  /// reel (its title, names, Save and Like back).
  void _syncAutoHide() {
    final ReelsRuntime? rt = _rt;
    if (rt == null) return;
    _autoHide.enabled = rt.state.hideControls;
    final ReelsScreen? sc = rt.state.screen;
    final String? id = sc == null ? null : rt.sceneAt(sc.settledPage);
    if (sc == null || id == null) {
      // Loading, empty or failed list: the pills must be reachable.
      _hideReel = null;
      _autoHide.revealAll();
      return;
    }
    final (int, String) reel = (sc.settledPage, id);
    if (sc.isPaused) {
      _autoHide.revealAll();
    } else if (reel != _hideReel) {
      _autoHide.revealInfo();
    } else {
      _autoHide.poke();
    }
    _hideReel = reel;
  }

  ReelsCount _reelCount() {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (!mounted || !_shown || rt == null || sc == null) {
      return ReelsCount.wait;
    }
    // After a window, a hold or a drag the full time runs again: going on
    // near the end would bring the controls back only to take them away.
    if (sc.overlay != ReelsOverlay.none ||
        sc.fast ||
        sc.barDragging ||
        _covered()) {
      return ReelsCount.restart;
    }
    if (sc.isPaused) return ReelsCount.wait;
    final PlayerSnapshot? s = _settledSnapshot;
    final bool playing =
        s != null &&
        s.status == PlayerStatus.ready &&
        (s.firstFrame ?? s.size != Size.zero) &&
        s.playing &&
        !s.buffering &&
        sc.slotScene[ReelsPoolPolicy.slotFor(sc.settledPage)] ==
            rt.sceneAt(sc.settledPage);
    return playing ? ReelsCount.run : ReelsCount.wait;
  }

  /// A window pushed over Reels ("Save to…", a dialog).
  bool _covered() {
    BuildContext? at = context;
    while (at != null) {
      final ModalRoute<Object?>? route = ModalRoute.of(at);
      if (route == null) return false;
      if (!route.isCurrent) return true;
      at = route.navigator?.context;
    }
    return false;
  }
}
