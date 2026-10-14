/// D163 (owner, D165.5 5: Q1 A "the Feed indicator as-is", Q2 B "a brief
/// fade"): in Reels the paused glyph is gone. A tap that pauses or resumes
/// flashes the app's shared play / pause indicator — the very widget the
/// Feed draws over its inline controls — centred on the video:
///
/// * a tap that pauses shows the play glyph, a tap that resumes shows the
///   pause glyph;
/// * each is the page's Q2 B animation (reels-pause.html): it fades in
///   over [ReelsPlayPauseLook.fadeIn], holds [ReelsPlayPauseLook.hold],
///   fades out over [ReelsPlayPauseLook.fade] and is gone
///   [ReelsPlayPauseLook.life] after the tap, even while the video stays
///   paused (YouTube's fade); the glyph scales 0.7 to 1 over 160 ms on
///   every tap (Feed look A);
/// * under reduced motion it shows at once and hides at once after
///   [ReelsPlayPauseLook.reducedHold];
/// * a new reel on the page clears it;
/// * it takes no touches: the whole video is the tap target;
/// * screen readers hear "Paused" / "Playing" from the tap itself, as
///   before.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// The flash's timing.
abstract final class ReelsPlayPauseLook {
  /// Whole life after the tap: hold, then fade out.
  static const Duration life = Duration(milliseconds: 700);

  /// The fade in at the start (linear, as on the page).
  static const Duration fadeIn = Duration(milliseconds: 220);

  /// Fully drawn between the fade in and the fade out.
  static const Duration hold = Duration(milliseconds: 260);

  /// The fade at the end (linear).
  static const Duration fade = Duration(milliseconds: 220);

  /// The glyph's own pop (fade and scale 0.7 to 1, the Feed's ease).
  static const Duration pop = Duration(milliseconds: 160);

  /// Reduced motion: fully drawn this long, then gone at once.
  static const Duration reducedHold = Duration(milliseconds: 480);
}

/// Where the flash is asked for; the layer listens.
class ReelsPlayPauseFlash extends ChangeNotifier {
  bool _playing = false;
  int _serial = 0;

  /// True shows the pause glyph (the tap resumed the video), false the
  /// play glyph (the tap paused it).
  bool get playing => _playing;

  /// Counts the asks, so a new ask restarts the flash.
  int get serial => _serial;

  void show({required bool playing}) {
    _playing = playing;
    _serial++;
    notifyListeners();
  }

  /// Hides a flash that is up (the reel it was for is gone).
  void clear() {
    _cleared++;
    notifyListeners();
  }

  int _cleared = 0;

  /// Counts the clears, so the layer can tell an ask from a clear.
  int get cleared => _cleared;
}

/// Draws the flash centred on the video; never takes touches.
class ReelsPlayPauseFlashLayer extends StatefulWidget {
  const ReelsPlayPauseFlashLayer({
    super.key,
    required this.flash,
    this.page = 0,
  });

  final ReelsPlayPauseFlash flash;

  /// The settled page; a change clears the flash (it showed the old reel's
  /// state).
  final int page;

  @override
  State<ReelsPlayPauseFlashLayer> createState() =>
      _ReelsPlayPauseFlashLayerState();
}

class _ReelsPlayPauseFlashLayerState extends State<ReelsPlayPauseFlashLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ReelsPlayPauseLook.life,
    // The phone's "remove animations" flag would run this at 5 % speed
    // (gone in about 24 ms); the flash is feedback, so its clock stays.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_done);
  late final Animation<double> _pop = CurvedAnimation(
    parent: _c,
    curve: Interval(
      0,
      ReelsPlayPauseLook.pop.inMicroseconds /
          ReelsPlayPauseLook.life.inMicroseconds,
      curve: StashTokens.easeSheet,
    ),
  );
  bool _live = false;
  int _seenCleared = 0;

  @override
  void initState() {
    super.initState();
    widget.flash.addListener(_asked);
  }

  @override
  void didUpdateWidget(ReelsPlayPauseFlashLayer old) {
    super.didUpdateWidget(old);
    if (old.flash != widget.flash) {
      old.flash.removeListener(_asked);
      widget.flash.addListener(_asked);
    }
    if (old.page != widget.page && _live) _hide();
  }

  @override
  void dispose() {
    widget.flash.removeListener(_asked);
    _c.dispose();
    super.dispose();
  }

  void _asked() {
    if (!mounted) return;
    if (widget.flash.cleared != _seenCleared) {
      _seenCleared = widget.flash.cleared;
      _hide();
      return;
    }
    setState(() => _live = true);
    _c.forward(from: 0);
  }

  void _hide() {
    _c.stop();
    _c.value = 0;
    setState(() => _live = false);
  }

  void _done(AnimationStatus s) {
    if (s == AnimationStatus.completed && mounted) {
      setState(() => _live = false);
    }
  }

  /// The page's animation: up over [ReelsPlayPauseLook.fadeIn], held,
  /// down over [ReelsPlayPauseLook.fade], all linear. Reduced motion shows
  /// at once and hides at once after [ReelsPlayPauseLook.reducedHold].
  double _opacity(double t, bool reduced) {
    final double life = ReelsPlayPauseLook.life.inMicroseconds.toDouble();
    final double ms = t * life;
    if (reduced) {
      return ms < ReelsPlayPauseLook.reducedHold.inMicroseconds ? 1 : 0;
    }
    final double up = ReelsPlayPauseLook.fadeIn.inMicroseconds.toDouble();
    final double down = ReelsPlayPauseLook.fade.inMicroseconds.toDouble();
    if (ms < up) return ms / up;
    if (ms <= life - down) return 1;
    return ((life - ms) / down).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool paused = !widget.flash.playing;
    final bool reduced = StashMotion.reduced(context);
    return IgnorePointer(
      child: Center(
        child: Semantics(
          liveRegion: _live,
          label: _live ? (paused ? l.reelsPaused : l.reelsPlaying) : null,
          excludeSemantics: true,
          child: AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? child) => Opacity(
              key: const ValueKey<String>('reels-paused-glyph'),
              opacity: _live ? _opacity(_c.value, reduced) : 0,
              child: child,
            ),
            child: MediaPlayPauseIndicator(
              // A fresh glyph per ask, so it pops in on every tap.
              key: ValueKey<int>(widget.flash.serial),
              playing: !paused,
              glyphIn: reduced ? null : _pop,
            ),
          ),
        ),
      ),
    );
  }
}
