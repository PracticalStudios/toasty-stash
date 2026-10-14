/// Reels pinch to fill or fit (D101, mockup `reels-pinch.html`): spreading
/// two fingers on the video fills the screen, pinching them together fits
/// the whole video. It flips the same remembered setting as Settings ›
/// "Reels fill the screen", for all Reels.
///
/// * A pinch counts once the two fingers are [ReelsPinchLook.threshold]
///   (20 %) further apart or closer than where they landed, and it fires
///   once per gesture. Looser movement does nothing.
/// * One finger is untouched (paging, double tap, tap, hold): the layer
///   only listens to raw pointers, it never joins the gesture arena. When
///   the second finger lands the pager is locked (a page swipe already
///   under way is cancelled) until every finger is up.
/// * D101 2 D: a short note ("Filled" / "Fitted") at the top, only when the
///   picture barely changes ([reelsPinchBarelyChanges]).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../ui/ui.dart';

/// Measures of the pinch and its note (mockup `reels-pinch.html`).
abstract final class ReelsPinchLook {
  /// A pinch counts at ±20 % finger distance.
  static const double threshold = 0.20;

  /// Fingers closer than this at landing (dp-ish px) are noise, not a pinch.
  static const double minSpan = 24;

  /// The fill / fit switch: 240 ms on the sheet curve.
  static const Duration switchTime = Duration(milliseconds: 240);

  /// The note is "barely a change" when the picture moves less than this.
  static const double noteDelta = 24;

  /// Whole life of the note: fade in about 120 ms, hold, fade out 200 ms.
  static const Duration noteTime = Duration(milliseconds: 1100);
  static const double noteIn = 0.11;
  static const double noteOut = 0.82;

  /// Note shape (the note is a 14 / 20 medium text pill on media; its
  /// scrim and ink are the on-media tokens, [StashPalette.mediaPill] and
  /// [StashPalette.mediaInk]).
  static const double noteRadius = 18;
}

/// Where the video shows: fitted (the whole picture between the [margins]),
/// or, [fill] on and a portrait video, covering the whole [box]; a landscape
/// one keeps the fit-and-centre rule. An unknown [aspect] (0 or less) fills
/// the fit area. Unclipped: a cover rect reaches past the box.
Rect reelsVideoRect({
  required Size box,
  required EdgeInsets margins,
  required double aspect,
  required bool fill,
}) {
  final Rect page = Offset.zero & box;
  if (fill && aspect > 0 && aspect < 1) {
    double w = box.width;
    double h = w / aspect;
    if (h < box.height) {
      h = box.height;
      w = h * aspect;
    }
    return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
  }
  final Rect area = fill ? page : margins.deflateRect(page);
  if (aspect <= 0 || area.isEmpty) return area;
  double w = area.width;
  double h = w / aspect;
  if (h > area.height) {
    h = area.height;
    w = h * aspect;
  }
  return Rect.fromLTWH(
    area.left + (area.width - w) / 2,
    area.top + (area.height - h) / 2,
    w,
    h,
  );
}

/// D101 2 D: true when going from [a] to [b] moves the picture by less than
/// [ReelsPinchLook.noteDelta] (no edge, width or height moves that far), or
/// the two are the same look already, so the pinch never looks like it did
/// nothing.
bool reelsPinchBarelyChanges(Rect a, Rect b) =>
    math.max(
      math.max((a.left - b.left).abs(), (a.top - b.top).abs()),
      math.max((a.width - b.width).abs(), (a.height - b.height).abs()),
    ) <
    ReelsPinchLook.noteDelta;

/// Listens to raw pointers over [builder]'s child and calls [onPinch] once
/// per pinch: `fill` true = spread (fill), false = pinch in (fit), with the
/// layer's size. [builder] gets `pinching` (true from the second finger
/// down until all fingers are up) to lock the pager.
class ReelsPinchLayer extends StatefulWidget {
  const ReelsPinchLayer({
    super.key,
    required this.onPinch,
    required this.builder,
    this.pinching,
  });

  final void Function(bool fill, Size box) onPinch;
  final Widget Function(BuildContext context, bool pinching) builder;

  /// Optional: the layer also writes its two-or-more-fingers-down state
  /// here, so chrome outside the layer (the "2×" label) can react. Owned by
  /// the caller.
  final ValueNotifier<bool>? pinching;

  @override
  State<ReelsPinchLayer> createState() => _ReelsPinchLayerState();
}

class _ReelsPinchLayerState extends State<ReelsPinchLayer> {
  final Map<int, Offset> _pts = <int, Offset>{};
  final ValueNotifier<bool> _own = ValueNotifier<bool>(false);
  int? _a;
  int? _b;
  double _base = 0;
  bool _armed = false;

  /// The state the builder and any outside listener see.
  ValueNotifier<bool> get _pinching => widget.pinching ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  double get _span => (_pts[_a]! - _pts[_b]!).distance;

  void _down(PointerDownEvent e) {
    _pts[e.pointer] = e.position;
    if (_a == null) {
      _a = e.pointer;
    } else if (_b == null) {
      _b = e.pointer;
      _base = _span;
      _armed = _base >= ReelsPinchLook.minSpan;
      _pinching.value = true;
    }
  }

  void _move(PointerMoveEvent e) {
    if (!_pts.containsKey(e.pointer)) return;
    _pts[e.pointer] = e.position;
    if (!_armed || _a == null || _b == null) return;
    final double r = _span / _base;
    final bool? fill = r >= 1 + ReelsPinchLook.threshold
        ? true
        : r <= 1 - ReelsPinchLook.threshold
        ? false
        : null;
    if (fill == null) return;
    _armed = false; // once per gesture
    final Size box =
        (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;
    widget.onPinch(fill, box);
  }

  void _up(PointerEvent e) {
    if (_pts.remove(e.pointer) == null) return;
    if (e.pointer == _a || e.pointer == _b) _armed = false;
    if (e.pointer == _a) {
      _a = _b;
      _b = null;
    } else if (e.pointer == _b) {
      _b = null;
    }
    if (_pts.isEmpty) {
      _a = null;
      _b = null;
      _pinching.value = false;
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: ValueListenableBuilder<bool>(
      valueListenable: _pinching,
      builder: (BuildContext context, bool pinching, _) =>
          widget.builder(context, pinching),
    ),
  );
}

/// Where the note is asked for; the layer listens.
class ReelsPinchNote extends ChangeNotifier {
  String? _label;
  bool _visual = false;
  int _serial = 0;

  String? get label => _label;

  /// False: only screen readers hear the label (the picture changes enough).
  bool get visual => _visual;

  /// Counts the asks, so a new ask restarts the note.
  int get serial => _serial;

  void show(String label, {required bool visual}) {
    _label = label;
    _visual = visual;
    _serial++;
    notifyListeners();
  }
}

/// Draws the note [top] dp from the layer's top, centred; never takes
/// touches. Always announces the label (a live region); shows it only when
/// asked to. Under reduced motion it neither slides nor fades.
class ReelsPinchNoteLayer extends StatefulWidget {
  const ReelsPinchNoteLayer({super.key, required this.note, required this.top});

  final ReelsPinchNote note;
  final double top;

  @override
  State<ReelsPinchNoteLayer> createState() => _ReelsPinchNoteLayerState();
}

class _ReelsPinchNoteLayerState extends State<ReelsPinchNoteLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ReelsPinchLook.noteTime,
  )..addStatusListener(_done);
  bool _live = false;

  @override
  void initState() {
    super.initState();
    widget.note.addListener(_asked);
  }

  @override
  void didUpdateWidget(ReelsPinchNoteLayer old) {
    super.didUpdateWidget(old);
    if (old.note != widget.note) {
      old.note.removeListener(_asked);
      widget.note.addListener(_asked);
    }
  }

  @override
  void dispose() {
    widget.note.removeListener(_asked);
    _c.dispose();
    super.dispose();
  }

  void _asked() {
    setState(() => _live = true);
    _c.forward(from: 0);
  }

  void _done(AnimationStatus s) {
    if (s == AnimationStatus.completed && mounted) {
      setState(() => _live = false);
    }
  }

  /// 0 to 1 over the fade in, 1 while held, back to 0 over the fade out.
  double _opacity(double t) {
    if (t < ReelsPinchLook.noteIn) return t / ReelsPinchLook.noteIn;
    if (t <= ReelsPinchLook.noteOut) return 1;
    return (1 - (t - ReelsPinchLook.noteOut) / (1 - ReelsPinchLook.noteOut))
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final String? label = widget.note.label;
    if (!_live || label == null) return const SizedBox.shrink();
    final bool reduced = StashMotion.reduced(context);
    final StashPalette p = StashPalette.of(context);
    final Widget chip = widget.note.visual
        ? DecoratedBox(
            key: const ValueKey<String>('reels-pinch-note'),
            decoration: BoxDecoration(
              color: p.mediaPill,
              borderRadius: BorderRadius.circular(ReelsPinchLook.noteRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                label,
                style: TextStyle(
                  color: p.mediaInk,
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
        : const SizedBox(width: 1, height: 1);
    return Positioned(
      top: widget.top,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Semantics(
            liveRegion: true,
            label: label,
            excludeSemantics: true,
            child: AnimatedBuilder(
              animation: _c,
              builder: (BuildContext context, Widget? child) {
                final double o = reduced ? 1 : _opacity(_c.value);
                final double dy = reduced
                    ? 0
                    : -4 * (1 - math.min(1, _c.value / ReelsPinchLook.noteIn));
                return Opacity(
                  opacity: o,
                  child: Transform.translate(
                    offset: Offset(0, dy),
                    child: child,
                  ),
                );
              },
              child: chip,
            ),
          ),
        ),
      ),
    );
  }
}
