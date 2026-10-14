/// The upright watch page's video height (D89 3a, option C; review Y1):
///
/// * At rest the box fits the video: height = clamp(width ÷ video aspect,
///   width × 9/16, 75 % of the screen height). 16:9 gives the old box;
///   at 390 × 844 a 1:1 video gets 390 dp and a 9:16 one 633 dp (693
///   capped at 75 %).
/// * The box starts at 16:9 (the size is unknown until the first frame)
///   and moves to the fit in [StashTokens.durState] on
///   [StashTokens.easeSheet]; under reduced motion it jumps.
/// * Scrolling the page gives the extra height back first: for a scroll
///   offset s the box is max(16:9 height, fit − s), and the page under it
///   moves with the finger (the list's first sliver, [PlayerScrollRoom],
///   takes those first fit − 16:9 pixels of scroll without taking room).
///   Past that the list scrolls under a 16:9 video, as before. Scrolling
///   back down reverses it: the list first, then the video grows.
///
/// Pure math in [playerFitHeight] / [playerShrunkHeight]; the state is a
/// [PlayerVideoFit] owned by the page ([PlayerSurround]).
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';

/// Largest share of the screen height the fitted upright video takes.
const double playerFitMaxShare = 0.75;

/// The upright box height at rest for a video of [aspect] (width ÷
/// height) in a [width] wide page on a [screenHeight] tall screen. Never
/// below 16:9. Pure; O(1).
double playerFitHeight({
  required double width,
  required double screenHeight,
  required double aspect,
}) {
  final double low = width / StashTokens.aspectLandscape;
  final double high = math.max(low, screenHeight * playerFitMaxShare);
  if (aspect <= 0 || !aspect.isFinite) return low;
  return (width / aspect).clamp(low, high);
}

/// The box height at scroll offset [pixels] for a resting height [fit]
/// (C: the tall video gives way to the page first). Pure; O(1).
double playerShrunkHeight({
  required double width,
  required double fit,
  required double pixels,
}) {
  final double low = width / StashTokens.aspectLandscape;
  if (fit <= low) return low;
  return (fit - math.max(0, pixels)).clamp(low, fit);
}

/// The fitted height (animated on a size change) and the page's scroll,
/// for the upright layout.
class PlayerVideoFit extends ChangeNotifier {
  PlayerVideoFit({required TickerProvider vsync})
    : _anim = AnimationController(
        vsync: vsync,
        duration: StashTokens.durState,
        value: 1,
      ) {
    _anim.addListener(notifyListeners);
    scroll.addListener(_onScroll);
  }

  final AnimationController _anim;

  /// The upright list's controller (its offset drives the shrink).
  final ScrollController scroll = ScrollController();

  /// Box height ÷ width the move starts from and ends at (unclamped
  /// targets are clamped per size in [fitHeight]).
  double _fromRatio = 1 / StashTokens.aspectLandscape;
  double _toAspect = StashTokens.aspectLandscape;

  /// The last page size [fitHeight] ran for (a move that starts mid-way
  /// starts where the box is).
  double _lastWidth = 0;
  double _lastScreen = 0;

  /// The list's offset, kept while no list is attached (fullscreen, a
  /// rotation's first frame) so the box comes back at the same height.
  double _lastPixels = 0;

  /// The video's aspect the box fits (16:9 until a size is known).
  double get aspect => _toAspect;

  /// Where the page's list is scrolled to.
  double get pixels =>
      scroll.hasClients ? scroll.positions.last.pixels : _lastPixels;

  void _onScroll() {
    if (scroll.hasClients) _lastPixels = scroll.positions.last.pixels;
    notifyListeners();
  }

  /// The video's size is known (or changed): fit [aspect]. [animate]
  /// false jumps (reduced motion, a layout that doesn't show the box).
  void fitTo(double aspect, {required bool animate}) {
    if (aspect <= 0 || !aspect.isFinite) return;
    if ((aspect - _toAspect).abs() < 0.001) return;
    _fromRatio = _lastWidth > 0
        ? fitHeight(_lastWidth, _lastScreen) / _lastWidth
        : 1 / _toAspect;
    _toAspect = aspect;
    if (animate) {
      _anim.forward(from: 0);
    } else {
      _anim.value = 1;
      notifyListeners();
    }
  }

  /// The resting height now (mid-move while the size change animates).
  double fitHeight(double width, double screenHeight) {
    _lastWidth = width;
    _lastScreen = screenHeight;
    final double to = playerFitHeight(
      width: width,
      screenHeight: screenHeight,
      aspect: _toAspect,
    );
    final double t = _anim.value;
    if (t >= 1) return to;
    final double from = playerFitHeight(
      width: width,
      screenHeight: screenHeight,
      aspect: 1 / _fromRatio,
    );
    return from + (to - from) * StashTokens.easeSheet.transform(t);
  }

  @override
  void dispose() {
    _anim.dispose();
    scroll.dispose();
    super.dispose();
  }
}

/// The upright video box: [fit]'s height, shrunk by the list's scroll.
/// Rebuilds only when that height changes (a 16:9 video never does).
class PlayerFitBox extends StatefulWidget {
  const PlayerFitBox({
    super.key,
    required this.fit,
    required this.width,
    required this.screenHeight,
    required this.child,
  });

  final PlayerVideoFit fit;
  final double width;
  final double screenHeight;
  final Widget child;

  static const ValueKey<String> boxKey = ValueKey<String>('player-fit-box');

  @override
  State<PlayerFitBox> createState() => _PlayerFitBoxState();
}

class _PlayerFitBoxState extends State<PlayerFitBox> {
  late double _height = _now();

  double _now() => playerShrunkHeight(
    width: widget.width,
    fit: widget.fit.fitHeight(widget.width, widget.screenHeight),
    pixels: widget.fit.pixels,
  );

  void _changed() {
    final double h = _now();
    if (h != _height) setState(() => _height = h);
  }

  @override
  void initState() {
    super.initState();
    widget.fit.addListener(_changed);
  }

  @override
  void didUpdateWidget(PlayerFitBox old) {
    super.didUpdateWidget(old);
    if (old.fit != widget.fit) {
      old.fit.removeListener(_changed);
      widget.fit.addListener(_changed);
    }
    _height = _now();
  }

  @override
  void dispose() {
    widget.fit.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    key: PlayerFitBox.boxKey,
    width: widget.width,
    height: _height,
    child: widget.child,
  );
}

/// The list's first sliver: it takes the first fit − 16:9 pixels of
/// scroll offset and no room, so while the video gives that height back
/// the page moves with the finger rather than twice as fast.
/// Rebuilds only when that extent changes (never while just scrolling).
class PlayerScrollRoom extends StatefulWidget {
  const PlayerScrollRoom({
    super.key,
    required this.fit,
    required this.width,
    required this.screenHeight,
  });

  final PlayerVideoFit fit;
  final double width;
  final double screenHeight;

  static const ValueKey<String> roomKey = ValueKey<String>(
    'player-scroll-room',
  );

  @override
  State<PlayerScrollRoom> createState() => _PlayerScrollRoomState();
}

class _PlayerScrollRoomState extends State<PlayerScrollRoom> {
  late double _extent = _now();

  double _now() => math.max(
    0,
    widget.fit.fitHeight(widget.width, widget.screenHeight) -
        widget.width / StashTokens.aspectLandscape,
  );

  void _changed() {
    final double e = _now();
    if (e != _extent) setState(() => _extent = e);
  }

  @override
  void initState() {
    super.initState();
    widget.fit.addListener(_changed);
  }

  @override
  void didUpdateWidget(PlayerScrollRoom old) {
    super.didUpdateWidget(old);
    if (old.fit != widget.fit) {
      old.fit.removeListener(_changed);
      widget.fit.addListener(_changed);
    }
    _extent = _now();
  }

  @override
  void dispose() {
    widget.fit.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ScrollRoom(key: PlayerScrollRoom.roomKey, extent: _extent);
}

class _ScrollRoom extends LeafRenderObjectWidget {
  const _ScrollRoom({super.key, required this.extent});

  final double extent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrollRoom(extent);

  @override
  void updateRenderObject(BuildContext context, _RenderScrollRoom r) =>
      r.extent = extent;
}

class _RenderScrollRoom extends RenderSliver {
  _RenderScrollRoom(this._extent);

  double _extent;
  set extent(double v) {
    if (v == _extent) return;
    _extent = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    // Takes scroll offset, never room: nothing paints or hit-tests here.
    geometry = SliverGeometry(scrollExtent: _extent);
  }
}
