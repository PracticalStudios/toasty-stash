part of 'player_screen.dart';

/// The swipe levels of this player (created at the first fullscreen) and
/// whether the player is in fullscreen as they last saw it.
class _Levels {
  PlayerSwipeLevels? levels;
  bool fullscreen = false;
}

/// Player screen: swipe for brightness and volume in fullscreen (D67,
/// YouTube with ReVanced Extended). A vertical swipe on the left side sets
/// this window's brightness, on the right side the media volume (the outer
/// [PlayerSideSwipe.zone] of the width each; the middle keeps the swipe
/// that leaves fullscreen); each can be turned off (the settings window's
/// More, Settings > Playback). Not on the portrait watch page, where a
/// swipe down docks (D55/D62). Leaving fullscreen, the player or the app
/// gives the screen back its system brightness.
extension _PlayerScreenLevels on _PlayerScreenState {
  /// Top and bottom bands where a side swipe does not start: the system
  /// gesture edges, and above the bottom one the seek bar and the action
  /// row while the controls show.
  static const double _edge = 48;
  static const double _controlsBand = 136;

  PlayerSwipeLevels get _swipeLevels => _lv.levels ??= PlayerSwipeLevels(
    ref.read(playerLevelsProvider),
    ref.read(playerSessionBrightnessProvider),
  );

  /// After this frame: leaving fullscreen restores the brightness; coming
  /// back brings this session's swiped level (D89.3b, Y6).
  void _levelsAfterFrame({required bool fullscreen}) {
    if (fullscreen == _lv.fullscreen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || fullscreen == _lv.fullscreen) return;
      _lv.fullscreen = fullscreen;
      if (fullscreen) {
        _lv.levels?.enterFullscreen();
      } else {
        _lv.levels?.restore();
      }
    });
  }

  /// The side swipes for the stage (null off fullscreen). With both
  /// turned off it still marks the side zones: a swipe up there opens no
  /// Up next (D80.1: the middle only).
  PlayerSideSwipe? _sideSwipe(bool fullscreen) {
    final AppPreferences prefs = ref.watch(appPreferencesProvider);
    if (!fullscreen) return null;
    final PlayerSwipeLevels levels = _swipeLevels;
    return PlayerSideSwipe(
      left: prefs.swipeBrightness,
      right: prefs.swipeVolume,
      pages: _pagerOn, // D194: the Feed pager pages where no level swipes.
      edges: EdgeInsets.only(
        top: _edge,
        bottom: _controlsVisible ? _controlsBand : _edge,
      ),
      onStart: (bool right) => levels.start(
        right ? PlayerLevelKind.volume : PlayerLevelKind.brightness,
      ),
      onUpdate: (double share) =>
          levels.update(share / PlayerSwipeLevels.range),
      onEnd: levels.end,
    );
  }

  /// [stage] with the level indicator over it (fullscreen only).
  Widget _withLevels(Widget stage, {required bool fullscreen}) => Stack(
    fit: StackFit.passthrough,
    children: <Widget>[
      stage,
      if (fullscreen)
        Positioned.fill(child: PlayerLevelIndicator(levels: _swipeLevels)),
    ],
  );

  /// The settings window's switches (More).
  List<PlayerMenuItem> _levelItems(AppLocalizations l) {
    final AppPreferences prefs = ref.read(appPreferencesProvider);
    void flip(String id, bool on) =>
        unawaited(ref.read(appPreferencesProvider.notifier).set(id, !on));
    return <PlayerMenuItem>[
      PlayerMenuItem.toggle(
        id: 'settings-swipe-brightness',
        icon: Icons.brightness_6_outlined,
        label: l.playerSwipeBrightness,
        on: prefs.swipeBrightness,
        onTap: () => flip('swipeBrightness', prefs.swipeBrightness),
      ),
      PlayerMenuItem.toggle(
        id: 'settings-swipe-volume',
        icon: Icons.volume_up_outlined,
        label: l.playerSwipeVolume,
        on: prefs.swipeVolume,
        onTap: () => flip('swipeVolume', prefs.swipeVolume),
      ),
    ];
  }
}
