/// Thumbnail players on a card, the drawing side (D54): the sprite scrub
/// (press and hold the thumbnail, then slide sideways to flip through the
/// video's frames). Frames are passed in ([CardFrames]); nothing here
/// fetches.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/haptics.dart';

/// Frames of one video, decoded (a Stash sprite sheet and its VTT).
/// Whoever gets one owns it and calls [dispose].
abstract interface class CardFrames {
  /// Number of frames.
  int get count;

  /// Length of the video the frames cover.
  Duration get duration;

  /// Width / height of a frame.
  double get aspect;

  /// Frame shown at [at] (0 .. [count] - 1).
  int indexAt(Duration at);

  /// Paints frame [index] into [dst].
  void paint(Canvas canvas, Rect dst, int index);

  void dispose();
}

/// What a card needs to scrub: [load] gives the frames (null: none);
/// [timeLabel] formats the time under the finger.
@immutable
class CardScrub {
  const CardScrub({required this.load, required this.timeLabel, this.duration});

  final Future<CardFrames?> Function() load;
  final String Function(Duration at) timeLabel;

  /// Length known before the frames load (the video's duration).
  final Duration? duration;
}

/// A card's preview started by a long press (D68.3, D84.7): the card's
/// preview layer, registered in the [CardHoldSlot] of the
/// [CardScrubRegion] around it.
abstract interface class CardHoldTarget {
  /// Starts the pressed card's preview, which then keeps playing after the
  /// finger lifts (D84.7); false when none can play now (the region then
  /// behaves as without a preview).
  bool holdStart();

  /// Stops it (the finger slid into a scrub before lifting).
  void holdEnd();
}

/// What a list with long-press previews does with a card tap (D84.7),
/// provided above the cards by [CardHoldHostScope].
abstract interface class CardHoldHost {
  /// A card was tapped; [card] is a context inside that card's thumbnail.
  /// A preview started by a long press stops. True when it was that
  /// card's own preview: the tap only stopped it and must not open the
  /// card; false otherwise (the tap goes on as usual).
  bool cardTapped(BuildContext card);
}

/// Provides a [CardHoldHost] to the cards below it.
class CardHoldHostScope extends InheritedWidget {
  const CardHoldHostScope({
    super.key,
    required this.host,
    required super.child,
  });

  final CardHoldHost host;

  /// The host above [context], or null. Does not subscribe (read in tap
  /// callbacks).
  static CardHoldHost? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CardHoldHostScope>()?.host;

  /// Tells the host above [card] (a context in a card's thumbnail) about
  /// a tap; true when the tap only stopped that card's preview.
  static bool tapped(BuildContext card) =>
      maybeOf(card)?.cardTapped(card) ?? false;

  @override
  bool updateShouldNotify(CardHoldHostScope old) => !identical(old.host, host);
}

/// Where a [CardHoldTarget] under a [CardScrubRegion] registers.
class CardHoldSlot {
  CardHoldTarget? target;

  /// The slot of the enclosing region, or null.
  static CardHoldSlot? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HoldSlotScope>()?.slot;
}

class _HoldSlotScope extends InheritedWidget {
  const _HoldSlotScope({required this.slot, required super.child});

  final CardHoldSlot slot;

  @override
  bool updateShouldNotify(_HoldSlotScope old) => !identical(old.slot, slot);
}

/// Wraps a card thumbnail: press and hold (≥ [holdDelay]), then slide
/// sideways, and the thumbnail shows the frame under the finger, a thin
/// position line and the time; release goes back to the cover. A hold
/// released without sliding runs [onHoldStill] (the card's long-press
/// action), so the long-press menu stays where it was. A tap is not
/// taken (the card opens as before) and a drag that starts before the
/// hold is not either (lists keep scrolling).
///
/// Long-press preview (D68.3, D84.7): when a [CardHoldTarget] under the
/// region starts a preview on the long press, the clip starts and keeps
/// playing after the finger lifts (no holding; the list's
/// [CardHoldHost] stops it on the next tap, a scroll away or leaving
/// the list). Sliding sideways past [slideSlop] before lifting stops it
/// and scrubs as above. The long-press action does not run then (the
/// "⋮" button keeps the menu and Details). [scrub] may be null for a card
/// with a preview and no sprites. A finger lifted before [holdDelay] is
/// the card's tap, as before.
///
/// Memory: the frames are held only while the finger is down (a Stash
/// sheet, 1440 × 810, is 4.5 MB decoded). Cost: one overlay rebuild per
/// frame change under the finger; nothing when idle.
class CardScrubRegion extends StatefulWidget {
  const CardScrubRegion({
    super.key,
    required this.scrub,
    required this.child,
    this.onHoldStill,
  });

  /// Hold time before the scrub starts; a little under the platform's
  /// long press so the scrub, not the card's own long press, takes the
  /// gesture.
  static const Duration holdDelay = Duration(milliseconds: 400);

  /// Sideways travel that turns a hold into a scrub.
  static const double slideSlop = 8;

  final CardScrub? scrub;
  final Widget child;
  final VoidCallback? onHoldStill;

  @override
  State<CardScrubRegion> createState() => _CardScrubRegionState();
}

class _CardScrubRegionState extends State<CardScrubRegion> {
  final ValueNotifier<double?> _at = ValueNotifier<double?>(null);
  final CardHoldSlot _slot = CardHoldSlot();
  CardFrames? _frames;
  bool _moved = false;
  bool _previewing = false;
  int _serial = 0;

  @override
  void dispose() {
    _stopPreview();
    _serial++;
    _frames?.dispose();
    _frames = null;
    _at.dispose();
    super.dispose();
  }

  double _fraction(Offset local) {
    final double w = context.size?.width ?? 0;
    return w <= 0 ? 0 : (local.dx / w).clamp(0.0, 1.0);
  }

  void _start(LongPressStartDetails d) {
    _moved = false;
    StashHaptics.longPress();
    if (_slot.target?.holdStart() ?? false) {
      _previewing = true;
      return;
    }
    _scrub(d.localPosition);
  }

  void _stopPreview() {
    if (!_previewing) return;
    _previewing = false;
    _slot.target?.holdEnd();
  }

  /// Starts the scrub under the finger (no sprites: nothing).
  void _scrub(Offset local) {
    final CardScrub? scrub = widget.scrub;
    if (scrub == null) return;
    _at.value = _fraction(local);
    final int serial = ++_serial;
    scrub.load().then((CardFrames? f) {
      if (!mounted || serial != _serial || _at.value == null) {
        f?.dispose();
        return;
      }
      setState(() => _frames = f);
    }, onError: (Object _) {});
  }

  void _move(LongPressMoveUpdateDetails d) {
    final bool slid = d.offsetFromOrigin.dx.abs() > CardScrubRegion.slideSlop;
    if (_previewing) {
      if (!slid || widget.scrub == null) return;
      _stopPreview();
      _moved = true;
      _scrub(d.localPosition);
      return;
    }
    if (_at.value == null) return;
    if (slid) _moved = true;
    _at.value = _fraction(d.localPosition);
  }

  void _end(LongPressEndDetails d) {
    final bool still = !_moved && !_previewing;
    // D84.7: a started preview keeps playing after the finger lifts.
    _previewing = false;
    _reset();
    if (still) widget.onHoldStill?.call();
  }

  void _cancel() {
    _stopPreview();
    _reset();
  }

  void _reset() {
    _serial++;
    _at.value = null;
    final CardFrames? f = _frames;
    if (f != null) {
      setState(() => _frames = null);
      f.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory>{
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                duration: CardScrubRegion.holdDelay,
                debugOwner: this,
              ),
              (LongPressGestureRecognizer r) => r
                ..onLongPressStart = _start
                ..onLongPressMoveUpdate = _move
                ..onLongPressEnd = _end
                ..onLongPressCancel = _cancel,
            ),
      },
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _HoldSlotScope(slot: _slot, child: widget.child),
          ValueListenableBuilder<double?>(
            valueListenable: _at,
            builder: (BuildContext c, double? at, _) =>
                at == null || widget.scrub == null
                ? const SizedBox.shrink()
                : _ScrubOverlay(
                    fraction: at,
                    frames: _frames,
                    scrub: widget.scrub!,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ScrubOverlay extends StatelessWidget {
  const _ScrubOverlay({
    required this.fraction,
    required this.frames,
    required this.scrub,
  });

  final double fraction;
  final CardFrames? frames;
  final CardScrub scrub;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final CardFrames? f = frames;
    final Duration total = f?.duration ?? scrub.duration ?? Duration.zero;
    final Duration at = total * fraction;
    final int? index = f == null || f.count == 0 ? null : f.indexAt(at);
    return IgnorePointer(
      child: Stack(
        key: const ValueKey<String>('card-scrub'),
        fit: StackFit.expand,
        children: <Widget>[
          if (f != null && index != null)
            CustomPaint(
              key: ValueKey<String>('card-scrub-frame-$index'),
              painter: _FramePainter(
                frames: f,
                index: index,
                fill: StashTokens.mediaBackdrop,
              ),
            ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            height: StashTokens.ribbonCard,
            child: ColoredBox(
              color: p.ribbonTrack,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: fraction,
                child: ColoredBox(
                  key: const ValueKey<String>('card-scrub-line'),
                  color: p.action,
                ),
              ),
            ),
          ),
          if (total > Duration.zero)
            Positioned(
              left: 0,
              right: 0,
              bottom: StashTokens.ribbonCard + StashTokens.space2,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.mediaPill,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(StashTokens.space1),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: StashTokens.space2,
                      vertical: StashTokens.space1 / 2,
                    ),
                    child: Text(
                      scrub.timeLabel(at),
                      key: const ValueKey<String>('card-scrub-time'),
                      maxLines: 1,
                      style:
                          (Theme.of(context).textTheme.labelMedium ??
                                  const TextStyle())
                              .copyWith(
                                color: p.mediaInk,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Paints one frame fitted whole into the box, the rest filled with
/// [fill].
class _FramePainter extends CustomPainter {
  _FramePainter({required this.frames, required this.index, this.fill});

  final CardFrames frames;
  final int index;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Color? f = fill;
    if (f != null) canvas.drawRect(Offset.zero & size, Paint()..color = f);
    final double a = frames.aspect <= 0 ? size.aspectRatio : frames.aspect;
    final Size fitted = size.aspectRatio > a
        ? Size(size.height * a, size.height)
        : Size(size.width, size.width / a);
    final Rect dst = Alignment.center.inscribe(fitted, Offset.zero & size);
    frames.paint(canvas, dst, index);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.index != index || !identical(old.frames, frames) || old.fill != fill;
}

