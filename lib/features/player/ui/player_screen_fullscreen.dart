part of 'player_screen.dart';

/// Orientation the player asked the system for.
enum _OrientationLock { none, landscape, portrait }

/// Player screen: fullscreen and rotation (YouTube rules), the swipe
/// gestures, press-and-hold 2x and mute.
///
/// Phones (shortest side under 600 dp):
/// * Landscape is fullscreen. With no lock, turning the phone follows the
///   system auto-rotate, so turning it sideways enters fullscreen and
///   upright leaves it (YouTube auto-rotate).
/// * The fullscreen button, the F key or a swipe up locks landscape for a
///   landscape video (a portrait video stays upright and just hides the
///   system bars). Leaving locks portrait, like YouTube, so a phone still
///   held sideways does not flip straight back. The lock is released when
///   the player closes.
/// Tablets: fullscreen hides the system bars; the orientation is never
/// locked (YouTube on tablets).
/// Swipe down when not fullscreen docks the player into the mini player
/// (D52.8; it follows the finger, `player_screen_mini.dart`), or closes it
/// where there is no dock.
extension _PlayerScreenFullscreen on _PlayerScreenState {
  // ----------------------------------------------------------- system ui

  /// System bar icons: light over the video (fullscreen, and the dark
  /// strip above the portrait video); the page's own style for the
  /// navigation bar under the portrait page and for the tablet page
  /// (Natural Light included, D40).
  SystemUiOverlayStyle _barStyle(BuildContext context, PlayerLayoutMode mode) {
    if (mode == PlayerLayoutMode.fullscreen) return SystemUiOverlayStyle.light;
    final ThemeData theme = Theme.of(context);
    final SystemUiOverlayStyle page =
        theme.appBarTheme.systemOverlayStyle ??
        (theme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light);
    if (mode == PlayerLayoutMode.wide) return page;
    return page.copyWith(
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    );
  }

  /// Fork (touch): system bars hidden while the controls are hidden.
  void _applySystemUi(bool immersive) {
    if (_immersiveApplied == immersive) return;
    _immersiveApplied = immersive;
    if (immersive) {
      unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
      );
    } else {
      _restoreSystemUi();
    }
  }

  void _restoreSystemUi() {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      ),
    );
  }

  bool _isPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide < WindowBreakpoints.medium;

  bool _isLandscape(BuildContext context) {
    final Size s = MediaQuery.sizeOf(context);
    return s.width > s.height;
  }

  bool _fullscreenIn(BuildContext context) =>
      _fullscreenFlag || (_isPhone(context) && _isLandscape(context));

  bool get _videoPortrait {
    final Size s = _service?.state.value.size ?? Size.zero;
    return !s.isEmpty && s.height > s.width;
  }

  void _toggleFullscreen() {
    if (_fullscreenIn(context)) {
      _exitFullscreen();
    } else {
      _enterFullscreen();
    }
  }

  void _enterFullscreen() {
    if (!_isPhone(context)) {
      _rebuild(() => _fullscreenFlag = true);
    } else if (_videoPortrait) {
      _rebuild(() => _fullscreenFlag = true);
      _lockTo(_OrientationLock.portrait);
    } else {
      _lockTo(_OrientationLock.landscape);
      _rebuild(() {});
    }
    // D168.3: the controls leave at once, never to auto-show (a phone
    // that turns sideways later is caught by [_followFullscreen]).
    _hideControlsAtOnce();
  }

  void _exitFullscreen() {
    _feedFull = false; // The watch page from here on (D66.10).
    final bool phone = _isPhone(context);
    final bool sideways =
        _isLandscape(context) || _lock == _OrientationLock.landscape;
    _rebuild(() => _fullscreenFlag = false);
    if (phone && sideways) _lockTo(_OrientationLock.portrait);
    _hideControlsAtOnce(); // D168.3, as on the way in.
  }

  /// D66.10: a Feed tap opens straight into fullscreen (the window is
  /// filled at once; a phone turns sideways once the video is known to be
  /// landscape, a portrait video fits upright).
  void _fitFeedFull() {
    if (!_feedFull || !mounted || !_isPhone(context)) return;
    if (_service?.state.value.size.isEmpty ?? true) return;
    final _OrientationLock want = _videoPortrait
        ? _OrientationLock.portrait
        : _OrientationLock.landscape;
    if (_lock != want) _lockTo(want);
  }

  /// D66.10: Back (or close) from a Feed tap's fullscreen goes straight
  /// back to the Feed, where it was: no watch page, no mini player. The
  /// phone is put upright first so the Feed comes back as it was left.
  void _closeToFeed() {
    _closeMenu();
    if (_lock == _OrientationLock.landscape) {
      _lockTo(_OrientationLock.portrait);
    }
    _close();
  }

  /// Back leaves a fullscreen the user entered by hand (not one that only
  /// comes from holding the phone sideways).
  bool get _enteredFullscreen =>
      _fullscreenFlag || _lock == _OrientationLock.landscape;

  void _lockTo(_OrientationLock lock) {
    _lock = lock;
    unawaited(
      SystemChrome.setPreferredOrientations(switch (lock) {
        _OrientationLock.landscape => const <DeviceOrientation>[
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        _OrientationLock.portrait => const <DeviceOrientation>[
          DeviceOrientation.portraitUp,
        ],
        _OrientationLock.none => const <DeviceOrientation>[],
      }),
    );
  }

  void _releaseOrientation() => unawaited(
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[]),
  );

  /// Swipe up: enter fullscreen; in fullscreen it opens Up next (D80.1,
  /// YouTube). Only the middle strip gets here in fullscreen: a vertical
  /// swipe on a side is brightness / volume (D67, [PlayerSideSwipe]).
  /// Swipe down: leave fullscreen, or dock / close.
  void _onSwipe(PlayerSwipe direction) {
    final bool full = _fullscreenIn(context);
    switch (direction) {
      case PlayerSwipe.up:
        if (!full) {
          _enterFullscreen();
        } else if (!_sheetOpen) {
          _showUpNext();
        }
      case PlayerSwipe.down:
        if (full) {
          _exitFullscreen();
        } else {
          unawaited(_minimise());
        }
    }
  }

  /// Press and hold: 2x while held (controls hidden, like YouTube), the
  /// chosen speed again at release.
  void _hold(bool on) {
    final PlayerService? svc = _service;
    if (svc == null || on == _holding) return;
    _rebuild(() => _holding = on);
    if (on) {
      _hideControls();
      StashHaptics.selection();
      unawaited(svc.setPlaybackSpeed(PlayerTokens.holdSpeed));
    } else {
      unawaited(svc.setPlaybackSpeed(_currentSpeed));
    }
  }

  void _toggleMute() {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool muted = !ref.read(playerSessionPrefsProvider).muted;
    ref.read(playerSessionPrefsProvider.notifier).setMuted(muted);
    _applyVolume(_service);
    _showFlash(
      muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
      muted ? l.playerMuted : l.playerUnmuted,
    );
  }

  /// Mute lasts for the session; a new scene's player gets it too.
  void _applyVolume(PlayerService? svc) {
    if (svc is! PlayerVolumeControl) return;
    final bool muted = ref.read(playerSessionPrefsProvider).muted;
    final PlayerVolumeControl v = svc as PlayerVolumeControl;
    if ((v.volume == 0) == muted) return;
    unawaited(v.setVolume(muted ? 0 : 1));
  }
}
