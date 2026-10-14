/// Double tap anywhere likes the reel (D51.2): a heart bursts at the
/// finger (mockup `.burst`): a 104 dp heart in the like colour pops in
/// (0 → 1.25 → 0.92 → 1), holds, then floats up 110 dp while growing to
/// 1.35 and fading; six small dots fly out around it. Reduced motion: the
/// heart only fades in and out, no dots. Each burst runs its own 950 ms
/// animation and removes itself; nothing runs when no burst shows.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../ui/ui.dart';
import 'reels_chrome.dart';

/// Where bursts are asked for; the layer listens.
class ReelsHeartBursts extends ChangeNotifier {
  final List<ReelsHeartBurst> _bursts = <ReelsHeartBurst>[];
  int _next = 0;

  List<ReelsHeartBurst> get bursts =>
      List<ReelsHeartBurst>.unmodifiable(_bursts);

  /// A burst centred on [at] (layer coordinates).
  void burst(Offset at) {
    final int id = _next++;
    // A small tilt that varies per burst (-15..15 degrees), repeatable.
    final double tilt = (((id * 37) % 31) - 15) * math.pi / 180;
    _bursts.add(ReelsHeartBurst(id, at, tilt));
    notifyListeners();
  }

  void _done(int id) {
    _bursts.removeWhere((ReelsHeartBurst b) => b.id == id);
    notifyListeners();
  }
}

@immutable
class ReelsHeartBurst {
  const ReelsHeartBurst(this.id, this.at, this.tilt);
  final int id;
  final Offset at;
  final double tilt;
}

/// Draws the bursts above the video; never takes touches.
class ReelsHeartLayer extends StatelessWidget {
  const ReelsHeartLayer({super.key, required this.bursts});

  final ReelsHeartBursts bursts;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ListenableBuilder(
      listenable: bursts,
      builder: (BuildContext context, _) => Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (final ReelsHeartBurst b in bursts.bursts)
            _BurstView(
              key: ValueKey<int>(b.id),
              burst: b,
              onDone: () => bursts._done(b.id),
            ),
        ],
      ),
    ),
  );
}

class _BurstView extends StatefulWidget {
  const _BurstView({super.key, required this.burst, required this.onDone});

  final ReelsHeartBurst burst;
  final VoidCallback onDone;

  @override
  State<_BurstView> createState() => _BurstViewState();
}

class _BurstViewState extends State<_BurstView>
    with SingleTickerProviderStateMixin {
  static const double _heart = 104;
  static const double _dot = 8;
  static const Duration _full = Duration(milliseconds: 950);
  static const Duration _reduced = Duration(milliseconds: 700);

  late final AnimationController _c = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _c.duration = StashMotion.reduced(context) ? _reduced : _full;
    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Heart scale over time (mockup keyframes `hb`).
  static double _scale(double t) {
    if (t < 0.14) {
      return 1.25 * Curves.easeOut.transform((t / 0.14).clamp(0.0, 1.0));
    }
    if (t < 0.28) return 1.25 - 0.33 * ((t - 0.14) / 0.14);
    if (t < 0.40) return 0.92 + 0.08 * ((t - 0.28) / 0.12);
    if (t < 0.70) return 1;
    return 1 + 0.35 * ((t - 0.70) / 0.30);
  }

  static double _opacity(double t) {
    if (t < 0.14) return t / 0.14;
    if (t < 0.70) return 1;
    return 1 - (t - 0.70) / 0.30;
  }

  static double _rise(double t) => t < 0.70
      ? 0
      : -110 * Curves.easeIn.transform(((t - 0.70) / 0.30).clamp(0.0, 1.0));

  /// Reduced motion: fade in (15 %), hold, fade out (from 70 %).
  static double _fadeOnly(double t) => t < 0.15
      ? t / 0.15
      : t < 0.70
      ? 1
      : 1 - (t - 0.70) / 0.30;

  @override
  Widget build(BuildContext context) {
    final Color like = StashPalette.of(context).like;
    final bool reduced = StashMotion.reduced(context);
    final Offset at = widget.burst.at;
    return Positioned(
      left: at.dx - _heart / 2,
      top: at.dy - _heart / 2,
      width: _heart,
      height: _heart,
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, _) {
          final double t = _c.value;
          final Widget heart = Icon(
            Icons.favorite_rounded,
            size: _heart,
            color: like,
            shadows: const <Shadow>[
              Shadow(
                color: ReelsLook.heartShadow,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          );
          if (reduced) {
            return Opacity(
              key: const ValueKey<String>('reels-heart-burst'),
              opacity: _fadeOnly(t).clamp(0.0, 1.0),
              child: heart,
            );
          }
          // Dots: out from 30 to 78 dp over 600 ms, starting at 80 ms.
          final double dt = ((t * 950 - 80) / 600).clamp(0.0, 1.0);
          return Stack(
            key: const ValueKey<String>('reels-heart-burst'),
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              if (dt > 0 && dt < 1)
                for (int i = 0; i < 6; i++)
                  Transform.rotate(
                    angle: widget.burst.tilt + i * math.pi / 3,
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        -(30 + 48 * Curves.easeOut.transform(dt)),
                      ),
                      child: Opacity(
                        opacity: 1 - dt,
                        child: Transform.scale(
                          scale: 1 - 0.7 * dt,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: like,
                              shape: BoxShape.circle,
                            ),
                            child: const SizedBox.square(dimension: _dot),
                          ),
                        ),
                      ),
                    ),
                  ),
              Transform.translate(
                offset: Offset(0, _rise(t)),
                child: Transform.rotate(
                  angle: widget.burst.tilt,
                  child: Transform.scale(
                    scale: _scale(t),
                    child: Opacity(
                      opacity: _opacity(t).clamp(0.0, 1.0),
                      child: heart,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
