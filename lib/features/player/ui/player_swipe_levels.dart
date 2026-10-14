/// Swipe for brightness and volume in the full-screen player (D67; the
/// reference is YouTube with ReVanced Extended):
///
/// * [PlayerSwipeLevels] follows a vertical swipe on a side of the video
///   (the gesture layer decides the side and the axis): the left side
///   sets this window's brightness, the right side the media volume
///   ([PlayerLevels]). Brightness goes back to the system value
///   ([PlayerSwipeLevels.restore]) when the player leaves fullscreen,
///   closes or the app goes to the background; the level swiped earlier
///   in the same app run comes back on entering fullscreen
///   ([PlayerSwipeLevels.enterFullscreen], D89.3b / Y6), in memory only
///   (never written to disk).
/// * [PlayerLevelIndicator]: icon, the level as a number and a slim
///   vertical bar on the side being changed (D89.3c / Y5, RVX), no dark
///   bubble (D18: a soft shadow), fading [PlayerSwipeLevels.hideAfter]
///   after the finger lifts (at once under reduced motion).
///
/// Cost: one notify per level change (a swipe changes at most once per
/// frame); only the indicator listens.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../ui/ui.dart';
import '../service/player_levels.dart';

/// What a swipe changes.
enum PlayerLevelKind { brightness, volume }

/// The level being swiped and the indicator's state.
class PlayerSwipeLevels extends ChangeNotifier {
  PlayerSwipeLevels(this._levels, this._session);

  final PlayerLevels _levels;

  /// The brightness swiped this app session (D89.3b, Y6).
  final PlayerSessionBrightness _session;

  /// The indicator hides this long after the finger lifts.
  static const Duration hideAfter = Duration(milliseconds: 600);

  /// A swipe over this share of the video's height covers the whole range.
  static const double range = 0.6;

  PlayerLevelKind? _kind;
  bool _shown = false;
  bool _dragging = false;
  double? _brightness;
  double? _volume;

  /// This player set the window's brightness (restore it on the way out).
  bool _brightnessSet = false;

  /// Change swiped before the current level was read.
  double _pending = 0;
  int _serial = 0;
  Timer? _hide;
  bool _disposed = false;

  /// The level the indicator shows (last shown while it fades).
  PlayerLevelKind? get kind => _kind;
  bool get shown => _shown;

  /// Current level of [kind] 0..1 (0 until read).
  double level(PlayerLevelKind kind) =>
      (kind == PlayerLevelKind.brightness ? _brightness : _volume) ?? 0;

  /// A swipe on a side starts.
  void start(PlayerLevelKind kind) {
    _hide?.cancel();
    _kind = kind;
    _dragging = true;
    _shown = true;
    _pending = 0;
    // Volume may have changed with the keys; brightness is ours once set.
    final bool read = kind == PlayerLevelKind.volume || !_brightnessSet;
    if (read) {
      // Moves until the level is read add up in [_pending].
      if (kind == PlayerLevelKind.volume) {
        _volume = null;
      } else {
        _brightness = null;
      }
      unawaited(_read(kind, ++_serial));
    }
    notifyListeners();
  }

  Future<void> _read(PlayerLevelKind kind, int serial) async {
    final double? v = kind == PlayerLevelKind.brightness
        ? await _levels.brightness()
        : await _levels.volume();
    if (_disposed || serial != _serial) return;
    final double base = v ?? _defaultLevel;
    if (kind == PlayerLevelKind.brightness) {
      _brightness = base;
    } else {
      _volume = base;
    }
    final double pending = _pending;
    _pending = 0;
    if (pending != 0 && _kind == kind) {
      _apply(kind, pending);
    } else {
      notifyListeners();
    }
  }

  /// The finger moved: [delta] is a share of the whole range (up is +).
  void update(double delta) {
    final PlayerLevelKind? kind = _kind;
    if (kind == null || !_dragging || delta == 0) return;
    final bool known = kind == PlayerLevelKind.brightness
        ? _brightness != null
        : _volume != null;
    if (!known) {
      _pending += delta;
      return;
    }
    _apply(kind, delta);
  }

  void _apply(PlayerLevelKind kind, double delta) {
    final double before = level(kind);
    final double v = (before + delta).clamp(0.0, 1.0).toDouble();
    if (v == before) return;
    if (kind == PlayerLevelKind.brightness) {
      _brightness = v;
      _brightnessSet = true;
      _session.value = v;
      unawaited(_levels.setBrightness(v));
    } else {
      _volume = v;
      unawaited(_levels.setVolume(v));
    }
    notifyListeners();
  }

  /// The finger lifted: the indicator hides after [hideAfter].
  void end() {
    if (!_dragging) return;
    _dragging = false;
    _hide?.cancel();
    _hide = Timer(hideAfter, () {
      if (_disposed) return;
      _shown = false;
      notifyListeners();
    });
  }

  /// Hides the indicator and gives the screen back its system brightness
  /// (leaving fullscreen or the player, going to the background).
  void restore() {
    _hide?.cancel();
    _dragging = false;
    _serial++;
    if (_shown && !_disposed) {
      _shown = false;
      notifyListeners();
    }
    if (!_brightnessSet) return;
    _brightnessSet = false;
    _brightness = null;
    unawaited(_levels.setBrightness(null));
  }

  /// Entering fullscreen: a brightness swiped earlier in this app session
  /// comes back (D89.3b, Y6); without one the window keeps the system
  /// level. The remembered value stays for the whole app run; leaving
  /// fullscreen, closing or the background only give the window back the
  /// system value ([restore]).
  void enterFullscreen() {
    final double? v = _session.value;
    if (v == null || _brightnessSet) return;
    _brightness = v;
    _brightnessSet = true;
    unawaited(_levels.setBrightness(v));
  }

  @override
  void dispose() {
    restore();
    _disposed = true;
    super.dispose();
  }

  static const double _defaultLevel = 0.5;
}

/// The icon, level number and bar on the side being changed.
class PlayerLevelIndicator extends StatelessWidget {
  const PlayerLevelIndicator({super.key, required this.levels});

  final PlayerSwipeLevels levels;

  /// The indicator of [kind] (its fill carries [fillKey]).
  static ValueKey<String> keyOf(PlayerLevelKind kind) =>
      ValueKey<String>('player-level-${kind.name}');

  /// The level's number of [kind] (D89.3c, Y5).
  static ValueKey<String> numberKeyOf(PlayerLevelKind kind) =>
      ValueKey<String>('player-level-number-${kind.name}');

  static const ValueKey<String> fillKey = ValueKey<String>('player-level-fill');

  static const double barWidth = 4;
  static const double barHeight = 128;
  static const double icon = 24;
  static const double numberFontSize = 13;
  static const double numberHeight = 16;
  static const double numberGap = 4;
  static const double barGap = 6;
  static const double sideInset = 48;
  static const double trackAlpha = 0.3;
  static const double shadowBlur = 6;
  static const Duration fade = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ListenableBuilder(
      listenable: levels,
      builder: (BuildContext context, _) {
        final PlayerLevelKind? kind = levels.kind;
        if (kind == null) return const SizedBox.shrink();
        return AnimatedOpacity(
          opacity: levels.shown ? 1 : 0,
          duration: StashMotion.of(context, fade),
          child: _bar(context, kind, levels.level(kind)),
        );
      },
    ),
  );

  Widget _bar(BuildContext context, PlayerLevelKind kind, double level) {
    final StashPalette p = StashPalette.of(context);
    final bool brightness = kind == PlayerLevelKind.brightness;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final List<BoxShadow> shadow = <BoxShadow>[
      BoxShadow(color: p.mediaShadow, blurRadius: shadowBlur),
    ];
    final IconData glyph = brightness
        ? Icons.brightness_6_rounded
        : level <= 0
        ? Icons.volume_off_rounded
        : Icons.volume_up_rounded;
    return Align(
      // Brightness on the left, volume on the right (screen sides,
      // as the sides of the swipe).
      alignment: brightness ? Alignment.centerLeft : Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.only(
          left: brightness ? safe.left + sideInset : 0,
          right: brightness ? 0 : safe.right + sideInset,
        ),
        child: Semantics(
          liveRegion: true,
          value: '${(level * 100).round()}%',
          child: Column(
            key: keyOf(kind),
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                glyph,
                size: icon,
                color: p.mediaInk,
                shadows: <Shadow>[
                  Shadow(color: p.mediaShadow, blurRadius: shadowBlur),
                ],
              ),
              const SizedBox(height: numberGap),
              Text(
                '${(level.clamp(0.0, 1.0).toDouble() * 100).round()}',
                key: numberKeyOf(kind),
                style: TextStyle(
                  color: p.mediaInk,
                  fontSize: numberFontSize,
                  fontWeight: FontWeight.w600,
                  height: numberHeight / numberFontSize,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                  shadows: <Shadow>[
                    Shadow(color: p.mediaShadow, blurRadius: shadowBlur),
                  ],
                ),
              ),
              const SizedBox(height: barGap),
              Container(
                width: barWidth,
                height: barHeight,
                decoration: BoxDecoration(
                  color: p.mediaInk.withValues(alpha: trackAlpha),
                  borderRadius: BorderRadius.circular(barWidth / 2),
                  boxShadow: shadow,
                ),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  key: fillKey,
                  heightFactor: level.clamp(0.0, 1.0).toDouble(),
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.action,
                      borderRadius: BorderRadius.circular(barWidth / 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
