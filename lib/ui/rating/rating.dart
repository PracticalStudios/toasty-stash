import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/empty_value.dart';
import '../foundation/haptics.dart';

/// Rating step for [RatingStars] editing (Stash rating precision, the
/// server's `ratingSystemOptions.starPrecision`).
enum RatingPrecision {
  full(1),
  half(0.5),
  quarter(0.25),
  tenth(0.1);

  const RatingPrecision(this.stars);

  /// One step in stars.
  final double stars;

  /// One step on the 0–100 `rating100` scale (20, 10, 5 or 2).
  int get step => (RatingStars.perStar * stars).round();
}

/// Five-star rating on Stash's 0–100 scale with its number beside it
/// (D153 / D164.5: Q2 A).
///
/// Display mode ([onChanged] null): stars with partial fill at the
/// [precision], unlit stars as outlines (shape cue) in the `starEmpty`
/// tone, then the number on the star scale ("4.3"; "–" unrated).
///
/// Edit mode (D164.5 Q3 A, Q4 A): each star sits in a 48 dp box and the
/// whole row is one slide surface. Pressing or sliding across the stars
/// sets the value under the finger: over a star picture the fill follows
/// the finger, rounded to the [precision] step (at least one step into the
/// star); the gaps between two pictures hold the whole value; past the last
/// star is 5. The start-side gap of the first box (12 dp for a 24 dp star)
/// and anything before it is the clear zone ("–", saved as 0). While the
/// finger slides a bubble above it shows the value, each step change gives
/// a light haptic tick, and lifting saves; a tap saves at once. Pressing
/// the current value no longer clears it. Screen readers get one
/// adjustable slider node that announces the value and steps by one
/// precision step.
///
/// States: display, editable, sliding (bubble), disabled ([enabled] false
/// while editable → dimmed, touches ignored).
class RatingStars extends StatefulWidget {
  const RatingStars({
    super.key,
    required this.rating100,
    required this.semanticLabel,
    required this.valueLabelBuilder,
    this.onChanged,
    this.precision = RatingPrecision.full,
    this.size = StashTokens.iconSm,
    this.enabled = true,
    this.showNumber = true,
    this.tapAgainClears = false,
    this.numberColor,
  });

  /// 0–100 (Stash `rating100`); null or 0 = unrated.
  final int? rating100;

  /// Caller text naming the control, for example "Rating".
  final String semanticLabel;

  /// Caller text for a value, for example `(v) => '${v / 20} of 5'`.
  final String Function(int rating100) valueLabelBuilder;

  final ValueChanged<int>? onChanged;
  final RatingPrecision precision;
  final double size;
  final bool enabled;

  /// Show the number after the stars (D153). On by default.
  final bool showNumber;

  /// Filter-style rows: tapping the star that already holds the value
  /// clears it (the pre-D153 behaviour). Off for the rating input.
  final bool tapAgainClears;

  /// Colour of the number; the palette's primary text by default (pass the
  /// media ink on a glass surface over a picture).
  final Color? numberColor;

  static const int stars = 5;

  /// One whole star on the 0–100 scale.
  static const int perStar = 100 ~/ stars;

  /// The number on the star scale, exact for every stored value: "4.3"
  /// for 86, "4.25" for 85, "4.35" for 87; a whole-star control shows "4";
  /// "None" for no rating. Finer precisions keep one decimal ("4.0") so the
  /// number keeps its width while sliding.
  static String text(int rating100, RatingPrecision precision) {
    if (rating100 <= 0) return emptyValueText;
    String s = (rating100.clamp(0, 100) / perStar).toStringAsFixed(2);
    final int keep = precision == RatingPrecision.full ? 0 : 1;
    final int dot = s.indexOf('.');
    while (s.length > dot + 1 + keep && s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  /// The value under a finger at [x] (logical px from the row's start
  /// edge) on an edit row of [box]-wide boxes holding [glyph]-sized
  /// pictures. Pure; the slide and the tap both use it.
  static int valueAt(
    double x, {
    required double box,
    required double glyph,
    required RatingPrecision precision,
  }) {
    final double pad = (box - glyph) / 2;
    if (x < pad) return 0;
    if (x >= box * stars) return 100;
    final int i = (x / box).floor().clamp(0, stars - 1);
    final double local = x - i * box;
    final int base = i * perStar;
    if (local < pad) return base;
    if (local >= pad + glyph) return base + perStar;
    final int step = precision.step;
    final int perStarSteps = perStar ~/ step;
    final double f = (local - pad) / glyph;
    final int steps = (f * perStarSteps).round().clamp(1, perStarSteps);
    return base + steps * step;
  }

  @override
  State<RatingStars> createState() => _RatingStarsState();
}

class _RatingStarsState extends State<RatingStars> {
  final OverlayPortalController _bubble = OverlayPortalController();
  final LayerLink _link = LayerLink();

  /// The value under the finger while it slides; null at rest.
  int? _live;

  /// Finger position from the row's left edge, for the bubble.
  double _fingerX = 0;

  int get _stored => (widget.rating100 ?? 0).clamp(0, 100);

  double get _box => widget.size > StashTokens.minTouchTarget
      ? widget.size
      : StashTokens.minTouchTarget;

  bool get _editable => widget.onChanged != null && widget.enabled;

  @override
  void didUpdateWidget(RatingStars old) {
    super.didUpdateWidget(old);
    if (!_editable && _live != null) {
      // Writes were switched off mid-slide: drop the slide, save nothing.
      _live = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _live == null && _bubble.isShowing) _bubble.hide();
      });
    }
  }

  /// Fill shown for a star filled [fill] (0–1): the prototype's quarter
  /// look for full and half steps, else the precision's own steps.
  double _shown(double fill) {
    switch (widget.precision) {
      case RatingPrecision.full:
      case RatingPrecision.half:
        return fill >= 0.75
            ? 1
            : fill >= 0.25
            ? 0.5
            : 0;
      case RatingPrecision.quarter:
      case RatingPrecision.tenth:
        final double s = widget.precision.stars;
        return ((fill / s).round() * s).clamp(0.0, 1.0).toDouble();
    }
  }

  int _valueAt(double dx) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double width = _box * RatingStars.stars;
    return RatingStars.valueAt(
      rtl ? width - dx : dx,
      box: _box,
      glyph: widget.size,
      precision: widget.precision,
    );
  }

  void _move(double dx) {
    if (!_editable || !mounted) return;
    final int v = _valueAt(dx);
    final int old = _live ?? _stored;
    // Approved rule: tick only when the whole-star count changes, and not
    // inside the clear zone.
    final bool tick =
        v > 0 && (v ~/ RatingStars.perStar) != (old ~/ RatingStars.perStar);
    setState(() {
      _fingerX = dx;
      _live = v;
    });
    if (!_bubble.isShowing) _bubble.show();
    if (tick) StashHaptics.selection();
  }

  void _end({required bool commit}) {
    final int? v = _live;
    if (_bubble.isShowing) _bubble.hide();
    if (mounted) setState(() => _live = null);
    if (commit && v != null && v != _stored && _editable) {
      widget.onChanged!(v);
    }
  }

  void _tap(double dx) {
    if (!_editable) return;
    final int v = _valueAt(dx);
    StashHaptics.selection();
    if (v != _stored) {
      widget.onChanged!(v);
    } else if (widget.tapAgainClears && v > 0) {
      widget.onChanged!(0);
    }
  }

  Widget _glyph(BuildContext context, StashPalette p, int value, int i) {
    final double fill = ((value / RatingStars.perStar) - i)
        .clamp(0.0, 1.0)
        .toDouble();
    final double shown = _shown(fill);
    final double size = widget.size;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: <Widget>[
          Icon(Icons.star_outline_rounded, size: size, color: p.starEmpty),
          if (shown > 0)
            ClipRect(
              clipper: _StartClipper(
                shown,
                Directionality.of(context) == TextDirection.rtl,
              ),
              child: Icon(Icons.star_rounded, size: size, color: p.star),
            ),
        ],
      ),
    );
  }

  /// The number, in a slot as wide as the widest value of this precision
  /// (and the stored value, and the word for no rating), so sliding or
  /// setting the first rating never shifts a centred row.
  Widget _number(BuildContext context, StashPalette p, int value) {
    final TextStyle? style = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: widget.numberColor ?? p.textPrimary);
    final String widest = switch (widget.precision) {
      RatingPrecision.full => '0',
      RatingPrecision.quarter => '0.00',
      _ => '0.0',
    };
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection dir = Directionality.of(context);
    double widthOf(String s) {
      final TextPainter tp = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final double w = tp.width;
      tp.dispose();
      return w;
    }

    final String shown = RatingStars.text(value, widget.precision);
    final double slot = <double>[
      widthOf(widest),
      widthOf(emptyValueText),
      widthOf(RatingStars.text(_stored, widget.precision)),
      widthOf(shown),
    ].reduce((double a, double b) => a > b ? a : b);
    return SizedBox(
      width: slot.ceilToDouble(),
      child: Text(
        shown,
        key: const ValueKey<String>('rating-stars-number'),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: style,
      ),
    );
  }

  /// [lead] then the number. With a bounded width the number shrinks to
  /// fit (200 % text on a narrow phone) instead of overflowing; the stars
  /// keep their boxes unless even those cannot fit with a visible number.
  /// In that case the whole row scales down, including its gesture surface.
  Widget _withNumber(
    List<Widget> lead,
    Widget number, {
    required double leadWidth,
  }) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      if (c.hasBoundedWidth && c.maxWidth < leadWidth + StashTokens.space4) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[...lead, number],
          ),
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ...lead,
          if (c.hasBoundedWidth)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: number,
              ),
            )
          else
            number,
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final int value = _live ?? _stored;
    final String valueLabel = widget.valueLabelBuilder(_stored);

    if (widget.onChanged == null) {
      return Semantics(
        label: widget.semanticLabel,
        value: valueLabel,
        excludeSemantics: true,
        child: !widget.showNumber
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < RatingStars.stars; i++)
                    _glyph(context, p, value, i),
                ],
              )
            : _withNumber(
                <Widget>[
                  for (int i = 0; i < RatingStars.stars; i++)
                    _glyph(context, p, value, i),
                  const SizedBox(width: StashTokens.space1),
                ],
                _number(context, p, value),
                leadWidth: widget.size * RatingStars.stars + StashTokens.space1,
              ),
      );
    }

    final int step = widget.precision.step;
    final int up = (_stored + step).clamp(0, 100);
    final int down = (_stored - step).clamp(0, 100);
    final bool editable = _editable;
    final Widget stars = CompositedTransformTarget(
      link: _link,
      child: GestureDetector(
        key: const ValueKey<String>('rating-stars-surface'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onTapUp: editable ? (TapUpDetails d) => _tap(d.localPosition.dx) : null,
        onHorizontalDragStart: editable
            ? (DragStartDetails d) => _move(d.localPosition.dx)
            : null,
        onHorizontalDragUpdate: editable
            ? (DragUpdateDetails d) => _move(d.localPosition.dx)
            : null,
        onHorizontalDragEnd: editable
            ? (DragEndDetails _) => _end(commit: true)
            : null,
        onHorizontalDragCancel: editable ? () => _end(commit: false) : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < RatingStars.stars; i++)
              SizedBox.square(
                key: ValueKey<String>('rating-star-$i'),
                dimension: _box,
                child: Center(child: _glyph(context, p, value, i)),
              ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      slider: true,
      enabled: editable,
      label: widget.semanticLabel,
      value: valueLabel,
      increasedValue: widget.valueLabelBuilder(up),
      decreasedValue: widget.valueLabelBuilder(down),
      onIncrease: editable && up != _stored
          ? () => widget.onChanged!(up)
          : null,
      onDecrease: editable && down != _stored
          ? () => widget.onChanged!(down)
          : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: widget.enabled ? 1 : StashTokens.disabledOpacity,
        child: OverlayPortal(
          controller: _bubble,
          overlayChildBuilder: (BuildContext c) =>
              _live == null ? const SizedBox.shrink() : _bubbleAt(c, p, _live!),
          child: widget.showNumber
              ? _withNumber(
                  <Widget>[stars],
                  _number(context, p, value),
                  leadWidth: _box * RatingStars.stars,
                )
              : stars,
        ),
      ),
    );
  }

  /// The value bubble above the finger (sliding only).
  Widget _bubbleAt(BuildContext context, StashPalette p, int value) {
    final double inset = (_box - widget.size) / 2;
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        offset: Offset(_fingerX, inset - StashTokens.space1),
        child: FractionalTranslation(
          translation: const Offset(-0.5, -1),
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: DecoratedBox(
                key: const ValueKey<String>('rating-stars-bubble'),
                decoration: BoxDecoration(
                  color: p.inverseSurface,
                  borderRadius: BorderRadius.circular(StashTokens.radiusSm),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: StashTokens.space2,
                    vertical: StashTokens.space1,
                  ),
                  child: Text(
                    RatingStars.text(value, widget.precision),
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: p.onInverseSurface),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StartClipper extends CustomClipper<Rect> {
  _StartClipper(this.fraction, this.rtl);
  final double fraction;
  final bool rtl;

  @override
  Rect getClip(Size size) => rtl
      ? Rect.fromLTWH(
          size.width * (1 - fraction),
          0,
          size.width * fraction,
          size.height,
        )
      : Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_StartClipper old) =>
      old.fraction != fraction || old.rtl != rtl;
}
