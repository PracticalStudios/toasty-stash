/// Motion of the Feed's gallery theater (owner finding O-F11), matched to
/// the image viewer: the theater grows out of its card like a shared
/// element and shrinks back into it on close; with no card on screen it
/// scales and fades like the viewer's overlay route. Open 160 ms on the
/// sheet curve (quick and in one piece like the other media opens, D83.1 /
/// D83.3, review r2), close 240 ms on the exit curve, instant under
/// reduced motion (MOTION-SPEC §4 Theater, §5 rule 4).
///
/// The open runs on the media opens' shared clock ([OpenFrameClock],
/// D71.5 r3 M1): it starts after the theater's first frame (the heavy
/// one: grid and first images) and moves at most 1/8 per drawn frame, so
/// a slow first frame never eats the motion and turns it into a cut; it
/// ends [StashTokens.durOpenMaxWall] after it started at the latest.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';

/// Where a theater grows from: the card's rect in global coordinates, or
/// null when the card is gone.
typedef TheaterOrigin = Rect? Function();

/// Global rect of the widget holding [key], or null when it is not laid
/// out.
Rect? globalRectOf(GlobalKey key) {
  final RenderObject? r = key.currentContext?.findRenderObject();
  if (r is! RenderBox || !r.attached || !r.hasSize) return null;
  return MatrixUtils.transformRect(
    r.getTransformTo(null),
    Offset.zero & r.size,
  );
}

/// A full-screen, see-through route for the gallery theater: the Feed
/// stays painted under it while it grows out of the card.
class TheaterRoute<T> extends PageRoute<T> {
  TheaterRoute({
    required this.builder,
    required this.origin,
    required bool reduceMotion,
    super.settings,
  }) : _open = reduceMotion ? Duration.zero : StashTokens.durOpenPage,
       _close = reduceMotion ? Duration.zero : StashTokens.durTheaterClose;

  final WidgetBuilder builder;
  final TheaterOrigin? origin;
  final Duration _open;
  final Duration _close;

  @override
  Duration get transitionDuration => _open;

  @override
  Duration get reverseTransitionDuration => _close;

  @override
  bool get opaque => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  /// The page under the theater stays still (no push parallax): the
  /// theater grows over it.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => TheaterExpand(
    animation: animation,
    origin: origin,
    openDuration: _open,
    child: child,
  );
}

/// Grows [child] from the [origin] rect to the full screen as [animation]
/// runs forward, and back into it as it runs in reverse. The child is laid
/// out at full size and scaled to cover the moving frame, clipped with
/// corners that go from the card's radius to square; the content fades in
/// over the first half of the open so the card shows through at first,
/// and a black backdrop builds up around the frame. Without an origin the
/// frame scales 0.96 → 1 (0.97 on close) about the center and fades, like
/// the image viewer's overlay route.
class TheaterExpand extends StatefulWidget {
  const TheaterExpand({
    super.key,
    required this.animation,
    required this.origin,
    required this.child,
    this.openDuration = StashTokens.durOpenPage,
  });

  final Animation<double> animation;
  final TheaterOrigin? origin;
  final Widget child;

  /// The open's length on its own clock; zero (reduced motion): none.
  final Duration openDuration;

  @override
  State<TheaterExpand> createState() => _TheaterExpandState();
}

class _TheaterExpandState extends State<TheaterExpand>
    with SingleTickerProviderStateMixin {
  late CurvedAnimation _curved = _curve(widget.animation);

  /// The open's own clock (null: opened without motion).
  OpenFrameClock? _clock;

  /// Repaints on every tick of [_clock].
  final ValueNotifier<int> _ticks = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    if (widget.animation.status == AnimationStatus.forward &&
        widget.animation.value < 1) {
      _begin(afterFrame: true);
    }
    widget.animation.addStatusListener(_status);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A pushed route's first frame is laid out offstage with its animation
    // shown as complete: a fresh push all the same (as PageOpenMotion).
    final AnimationStatus s = widget.animation.status;
    if ((ModalRoute.of(context)?.offstage ?? false) &&
        s != AnimationStatus.reverse &&
        s != AnimationStatus.dismissed) {
      _begin(afterFrame: true);
    }
  }

  /// The open starts moving: now, or once this frame is drawn.
  void _begin({required bool afterFrame}) {
    if (_clock != null || widget.openDuration <= Duration.zero) return;
    final OpenFrameClock c = _clock = OpenFrameClock(
      vsync: this,
      duration: widget.openDuration,
      minFrames: PageOpenStyle.slide.minFrames,
      onTick: () => _ticks.value++,
    );
    if (!afterFrame) {
      c.start();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) c.start();
    });
  }

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.forward && widget.animation.value < 1) {
      _begin(afterFrame: false);
    }
    // Closed during the open: the close takes over from where it is.
    if (s == AnimationStatus.reverse || s == AnimationStatus.dismissed) {
      _clock?.finish();
    }
  }

  /// How far the theater is in, 0..1 (eased).
  double get _t {
    final AnimationStatus s = widget.animation.status;
    final OpenFrameClock? c = _clock;
    if (s == AnimationStatus.reverse ||
        s == AnimationStatus.dismissed ||
        c == null) {
      return _curved.value;
    }
    return c.isDone ? 1 : StashTokens.easeSheet.transform(c.value);
  }

  static CurvedAnimation _curve(Animation<double> a) => CurvedAnimation(
    parent: a,
    curve: StashTokens.easeSheet,
    reverseCurve: StashTokens.easeOut.flipped,
  );

  @override
  void didUpdateWidget(TheaterExpand old) {
    super.didUpdateWidget(old);
    if (!identical(old.animation, widget.animation)) {
      old.animation.removeStatusListener(_status);
      widget.animation.addStatusListener(_status);
      _curved.dispose();
      _curved = _curve(widget.animation);
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_status);
    _clock?.dispose();
    _ticks.dispose();
    _curved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final Size size = box.biggest;
        final Rect full = Offset.zero & size;
        return AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_curved, _ticks]),
          child: SizedBox.fromSize(size: size, child: widget.child),
          builder: (BuildContext context, Widget? child) {
            final double t = _t;
            final bool closing =
                widget.animation.status == AnimationStatus.reverse;
            final Rect? from = t >= 1 ? null : widget.origin?.call();
            final Rect frame;
            final double radius;
            final double fade;
            if (from == null || from.isEmpty) {
              final double s = lerpDouble(
                closing
                    ? StashTokens.theaterExitScale
                    : StashTokens.theaterEnterScale,
                1,
                t,
              )!;
              frame = Rect.fromCenter(
                center: full.center,
                width: size.width * s,
                height: size.height * s,
              );
              radius = 0;
              fade = t;
            } else {
              frame = Rect.lerp(from, full, t)!;
              radius = lerpDouble(StashTokens.radiusThumb, 0, t)!;
              fade = math.min(1, t / StashTokens.theaterContentFade);
            }
            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: const ColoredBox(
                        color: StashTokens.playerBackground,
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: frame,
                  child: ClipRRect(
                    key: const ValueKey<String>('feed-theater-frame'),
                    borderRadius: BorderRadius.circular(radius),
                    child: FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: Opacity(
                        key: const ValueKey<String>('feed-theater-content'),
                        opacity: fade.clamp(0.0, 1.0),
                        // ux-motion r1 P3-13: the theater is recorded
                        // once; the fade and clip only blend its layer.
                        child: RepaintBoundary(child: child),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Pushes the gallery theater built by [builder] on the root navigator,
/// growing from [origin].
Future<void> pushTheater(
  BuildContext context, {
  required WidgetBuilder builder,
  TheaterOrigin? origin,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  TheaterRoute<void>(
    builder: builder,
    origin: origin,
    reduceMotion: StashMotion.reduced(context),
  ),
);
