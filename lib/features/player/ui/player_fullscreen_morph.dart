/// D180 / D91.2 (YouTube): the watch page ↔ full screen morph. One stage
/// (its one GlobalKey: the video surface is never torn down) whose box is
/// interpolated from its place on the watch page to the whole window and
/// back, by every path that changes the layout: the full-screen button, a
/// swipe up or down, the F key, Back, and an Android rotation.
///
/// * [PlayerFullscreenMorph] holds the way (0 the watch page, 1 full
///   screen): [PlayerTokens.fullscreenMorph] on
///   [PlayerTokens.fullscreenMorphCurve] both ways; turned around midway
///   it goes back from where it is, in the share of that time left.
/// * While it moves the watch page's tree stays (no layout swap until the
///   box fills the window): [PlayerMorphSlot] (the stage's place on the
///   page) lays the stage out at the box's size now, and
///   [PlayerMorphFrame] (around the page) paints it over the page at the
///   box's place now. The page around the video fades with
///   [PlayerFullscreenMorph.chrome]; under it is the player's black.
/// * Entering, the watch-page end is where the box was when it started
///   (the system bars leaving midway do not move it); leaving, it is the
///   slot's live place (the list's restored scroll, the bars coming back).
/// * A rotation (phones): the system turns the whole app (D91 follow-up,
///   no crossfade). Leaving full screen the box starts as the whole
///   window, which is exactly the turned picture, and shrinks into its
///   place; entering, it starts at its size on the page, centred in the
///   turned window, and grows, with the page kept hidden (it was laid out
///   for the other orientation).
/// * Reduced motion: a cut.
///
/// Taps reach the stage where it is drawn. Layout and paint only: no
/// rebuild of the page per frame.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'player_tokens.dart';

/// The way between the watch page (0) and full screen (1).
class PlayerFullscreenMorph {
  PlayerFullscreenMorph({
    required TickerProvider vsync,
    required bool fullscreen,
  }) : _clock = AnimationController(
         vsync: vsync,
         duration: PlayerTokens.fullscreenMorph,
       ),
       _from = fullscreen ? 1 : 0,
       _to = fullscreen ? 1 : 0;

  /// Time through the current run (0 → 1, linear).
  final AnimationController _clock;
  double _from;
  double _to;
  Rect? _fixed;
  bool _chromeOff = false;

  /// The way now: 0 the watch page, 1 full screen.
  late final Animation<double> value = _clock.drive(_MorphWay(this));

  /// Opacity of the page around the video: gone by
  /// [PlayerTokens.fullscreenChromeShare] of the way to full screen.
  late final Animation<double> chrome = _clock.drive(_MorphChrome(this));

  /// Running toward [target].
  bool get moving => _clock.isAnimating;

  /// Where it goes (or rests): 0 or 1.
  double get target => _to;

  /// The watch-page end held for this run (frame coordinates), or null
  /// when it is the slot's live place.
  Rect? get fixedPlace => _fixed;

  /// The page stays hidden all the way (a rotation into full screen).
  bool get chromeOff => _chromeOff;

  /// The stage is drawn by the frame, not in its slot.
  bool get drawing => moving || value.value > 0;

  void addStatusListener(AnimationStatusListener listener) =>
      _clock.addStatusListener(listener);

  /// Runs to [to] (0 or 1) from where it is now. [place]: the watch-page
  /// end to hold (null: the slot's live place). [chromeOff]: the page
  /// stays hidden all the way (a rotation into full screen). [reduced]:
  /// jumps there.
  void go(
    double to, {
    bool reduced = false,
    Rect? place,
    bool chromeOff = false,
  }) {
    final double now = value.value;
    _fixed = place;
    _chromeOff = chromeOff;
    _to = to;
    if (reduced || (now - to).abs() < 1e-6) {
      _from = to;
      _clock.stop();
      _clock.value = 1;
      return;
    }
    _from = now;
    _clock.duration = PlayerTokens.fullscreenMorph * (to - now).abs();
    _clock.forward(from: 0);
  }

  /// The stage's place on the watch page at the last layout (frame
  /// coordinates), or null when it has none.
  Rect? place() {
    final RenderPlayerMorphSlot? s = _slot;
    final RenderPlayerMorphFrame? f = _frame;
    if (s == null ||
        f == null ||
        !s.attached ||
        !f.attached ||
        !s.hasSize ||
        !_isAncestor(f, s)) {
      return null;
    }
    return MatrixUtils.transformRect(s.getTransformTo(f), Offset.zero & s.size);
  }

  void dispose() => _clock.dispose();

  RenderPlayerMorphFrame? _frame;
  RenderPlayerMorphSlot? _slot;

  bool _drawnApart(RenderPlayerMorphSlot slot) {
    final RenderPlayerMorphFrame? f = _frame;
    return drawing &&
        identical(_slot, slot) &&
        f != null &&
        f.attached &&
        _isAncestor(f, slot);
  }

  static bool _isAncestor(RenderObject ancestor, RenderObject node) {
    RenderObject? n = node.parent;
    while (n != null) {
      if (identical(n, ancestor)) return true;
      n = n.parent;
    }
    return false;
  }
}

class _MorphWay extends Animatable<double> {
  const _MorphWay(this.m);
  final PlayerFullscreenMorph m;

  @override
  double transform(double t) =>
      m._from +
      (m._to - m._from) * PlayerTokens.fullscreenMorphCurve.transform(t);
}

class _MorphChrome extends Animatable<double> {
  const _MorphChrome(this.m);
  final PlayerFullscreenMorph m;

  @override
  double transform(double t) {
    if (m._chromeOff) return 0;
    final double way = _MorphWay(m).transform(t);
    return (1 - way / PlayerTokens.fullscreenChromeShare).clamp(0.0, 1.0);
  }
}

/// Around the player's page: paints the page, then (while the morph
/// draws) the stage over it at its box now.
class PlayerMorphFrame extends SingleChildRenderObjectWidget {
  const PlayerMorphFrame({super.key, required this.morph, super.child});

  final PlayerFullscreenMorph morph;

  @override
  RenderPlayerMorphFrame createRenderObject(BuildContext context) =>
      RenderPlayerMorphFrame(morph);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPlayerMorphFrame renderObject,
  ) => renderObject.morph = morph;
}

class RenderPlayerMorphFrame extends RenderProxyBox {
  RenderPlayerMorphFrame(this._morph);

  PlayerFullscreenMorph _morph;

  /// The window the box grows to (this frame's box), known before the
  /// page is laid out.
  Size _window = Size.zero;

  set morph(PlayerFullscreenMorph v) {
    if (identical(v, _morph)) return;
    if (attached) _detachFrom(_morph);
    _morph = v;
    if (attached) _attachTo(_morph);
    markNeedsLayout();
  }

  void _attachTo(PlayerFullscreenMorph m) {
    m._frame = this;
    m._clock.addListener(markNeedsPaint);
  }

  void _detachFrom(PlayerFullscreenMorph m) {
    if (identical(m._frame, this)) m._frame = null;
    m._clock.removeListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _attachTo(_morph);
  }

  @override
  void detach() {
    _detachFrom(_morph);
    super.detach();
  }

  @override
  void performLayout() {
    final Size b = constraints.biggest;
    _window = b.isFinite ? b : Size.zero;
    super.performLayout();
  }

  /// The stage's box now (this frame's coordinates), or null while the
  /// stage is drawn in its slot.
  Rect? get debugStageBox => _box();

  Rect? _box() {
    final RenderPlayerMorphSlot? slot = _morph._slot;
    if (slot == null || !slot.hasSize || !_morph._drawnApart(slot)) {
      return null;
    }
    final Rect place =
        _morph._fixed ??
        MatrixUtils.transformRect(
          slot.getTransformTo(this),
          Offset.zero & slot.size,
        );
    return Rect.lerp(place, Offset.zero & _window, _morph.value.value);
  }

  /// The stage where it is drawn (a tap during the morph reaches it
  /// there). The page takes no pointer while the morph moves (review r1
  /// F6: its parts fade but would still take taps at opacity 0), the same
  /// as an IgnorePointer around it, without a rebuild at either end.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final RenderBox? stage = _morph._slot?.child;
    final Rect? box = _box();
    if (box != null && stage != null && stage.hasSize) {
      final bool hit = result.addWithPaintOffset(
        offset: box.topLeft,
        position: position,
        hitTest: (BoxHitTestResult r, Offset p) =>
            stage.hitTest(r, position: p),
      );
      if (hit) return true;
    }
    if (_morph.moving) return false;
    return super.hitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset); // The page; its slot leaves the stage out.
    final RenderBox? stage = _morph._slot?.child;
    final Rect? box = _box();
    if (box == null || stage == null || !stage.hasSize) return;
    context.paintChild(stage, offset + box.topLeft);
  }
}

/// The stage's place on the watch page. At rest it is the stage as is;
/// while the morph draws, it keeps its own size on the page, lays the
/// stage out at the box's size now and leaves its painting to
/// [PlayerMorphFrame].
class PlayerMorphSlot extends SingleChildRenderObjectWidget {
  const PlayerMorphSlot({super.key, required this.morph, super.child});

  final PlayerFullscreenMorph morph;

  @override
  RenderPlayerMorphSlot createRenderObject(BuildContext context) =>
      RenderPlayerMorphSlot(morph);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPlayerMorphSlot renderObject,
  ) => renderObject.morph = morph;
}

class RenderPlayerMorphSlot extends RenderProxyBox {
  RenderPlayerMorphSlot(this._morph);

  /// Its own layer (review r1 F8): the per-frame relayout of the stage
  /// repaints this slot only, not the page around it (the page sits in a
  /// repaint boundary under [PlayerMorphFrame]).
  @override
  bool get isRepaintBoundary => true;

  PlayerFullscreenMorph _morph;

  set morph(PlayerFullscreenMorph v) {
    if (identical(v, _morph)) return;
    if (attached) _detachFrom(_morph);
    _morph = v;
    if (attached) _attachTo(_morph);
    markNeedsLayout();
  }

  /// The stage is drawn by the frame now, not here.
  bool get drawnApart => _morph._drawnApart(this);

  void _attachTo(PlayerFullscreenMorph m) {
    m._slot = this;
    m._clock.addListener(markNeedsLayout);
  }

  void _detachFrom(PlayerFullscreenMorph m) {
    if (identical(m._slot, this)) m._slot = null;
    m._clock.removeListener(markNeedsLayout);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _attachTo(_morph);
  }

  @override
  void detach() {
    _detachFrom(_morph);
    super.detach();
  }

  @override
  void performLayout() {
    final RenderBox? stage = child;
    final RenderPlayerMorphFrame? frame = _morph._frame;
    if (stage == null ||
        frame == null ||
        !constraints.hasBoundedWidth ||
        !constraints.hasBoundedHeight ||
        !drawnApart) {
      super.performLayout();
      return;
    }
    size = constraints.biggest;
    final Size place = _morph._fixed?.size ?? size;
    final Size box = Size.lerp(place, frame._window, _morph.value.value)!;
    stage.layout(
      BoxConstraints.tight(
        Size(math.max(0, box.width), math.max(0, box.height)),
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (drawnApart) return;
    super.paint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (drawnApart) return false;
    return super.hitTestChildren(result, position: position);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final RenderPlayerMorphFrame? frame = _morph._frame;
    final Rect? box = frame?._box();
    if (frame == null || box == null) {
      super.applyPaintTransform(child, transform);
      return;
    }
    // Drawn by the frame at the box's place: from here, the box's place
    // less this slot's own.
    final Offset at = MatrixUtils.transformPoint(
      getTransformTo(frame),
      Offset.zero,
    );
    transform.translateByDouble(box.left - at.dx, box.top - at.dy, 0, 1);
  }
}
