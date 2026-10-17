/// Seek feedback:
/// * [DoubleTapSeekOverlay] — double-tap seek (D63, `mockups/decisions/
///   seek-feedback.html` variant B, replacing the fork's mpvKt semicircle
///   with three triangles and "N seconds"): the modern YouTube feedback, a
///   compact "+10" / "−10" centred in the tapped outer third, adding up
///   (+20, +30…) while the taps continue on that side, with three compact
///   chevrons in the accent colour sliding in one after another. No bubble
///   or pill behind it: the number and chevrons sit on the video with a soft
///   shadow (D18). It hides 800 ms after the last double-tap; under
///   reduced motion it shows at once without the chevron animation.
/// * [SkipIndicator] — `SkipIndicator.kt`: a circular arrow that turns
///   270° in 800 ms with the skipped seconds in the middle, shown for
///   keyboard / D-pad skips while the controls are hidden, plus the thin
///   progress line at the bottom edge.
library;

import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Hide delay after the last double-tap (fork `delay(800L)`, D63).
const Duration doubleTapOverlayHide = Duration(milliseconds: 800);

/// Sizes and timings of the double-tap feedback (D63; seek-feedback page
/// "Timing & measurements", A / B column).
abstract final class SeekFeedbackLook {
  /// Chevrons beside the number.
  static const int chevrons = 3;

  /// Chevron box on the embedded video; fullscreen scales by [largeScale].
  static const Size chevron = Size(9, 15);
  static const double chevronStroke = 2.4;

  /// Chevrons overlap a little so they read as one compact group.
  static const double chevronGap = 1;

  /// Fullscreen draws the number and chevrons this much larger (page:
  /// 38 px against 31 px).
  static const double largeScale = 1.25;

  /// Gap between the label and the chevrons.
  static const double gap = 6;

  /// The label: 12 sp, weight 600 (compact, D224; was 28 sp / 800).
  static const double labelFont = 12;
  static const FontWeight labelWeight = FontWeight.w600;

  /// Appear fade and number pop-in.
  static const Duration appear = Duration(milliseconds: 120);
  static const Duration numberPop = Duration(milliseconds: 160);
  static const double numberPopFrom = 0.82;

  /// Chevron i starts at [chevronDelay] + i × [chevronStep] and slides
  /// outward over [chevronSlide] from [chevronTravel] dp back.
  static const Duration chevronDelay = Duration(milliseconds: 50);
  static const Duration chevronStep = Duration(milliseconds: 80);
  static const Duration chevronSlide = Duration(milliseconds: 400);
  static const double chevronTravel = 6;

  /// One run of the whole animation.
  static const Duration run = Duration(milliseconds: 610);

  /// The feedback is centred in the tapped outer third of the video (the tap
  /// zones are equal thirds, D119.1 / D220).
  static const double third = 1 / 3;
  static const double fullHeight = 1;

  /// The number's line box is its glyph height (centred with the chevrons).
  static const double lineHeight = 1;

  /// Soft shadow under the number and chevrons (no bubble, D63 / D18).
  static const double shadowBlur = 12;
  static const double chevronShadowBlur = 5;
  static const Offset shadowOffset = Offset(0, 2);
}

class DoubleTapSeekOverlay extends StatefulWidget {
  const DoubleTapSeekOverlay({
    super.key,
    required this.forward,
    required this.seconds,
    this.large = false,
  });

  final bool forward;

  /// Seconds added up on this side so far (10, 20, 30…).
  final int seconds;

  /// Fullscreen: the larger size.
  final bool large;

  static const ValueKey<String> overlayKey = ValueKey<String>(
    'player-double-tap-overlay',
  );
  static const ValueKey<String> numberKey = ValueKey<String>(
    'player-double-tap-seconds',
  );

  /// Key of chevron [i] (0 = nearest the number).
  static ValueKey<String> chevronKey(int i) =>
      ValueKey<String>('player-double-tap-chevron-$i');

  /// "Forward 10 s" / "Back 10 s" (and 20 s, 30 s after more taps; D240
  /// Q6 B replaced the signed number "+10" / "−10"). The screen reader
  /// speaks [spokenLabel] instead.
  static String label(
    AppLocalizations l,
    int seconds, {
    required bool forward,
  }) => forward
      ? l.playerSeekForwardLabel(seconds)
      : l.playerSeekBackLabel(seconds);

  /// What the screen reader says: "Back 10 seconds" / "Forward 10 seconds".
  static String spokenLabel(
    AppLocalizations l,
    int seconds, {
    required bool forward,
  }) => forward ? l.playerSkipForward(seconds) : l.playerSkipBack(seconds);

  @override
  State<DoubleTapSeekOverlay> createState() => _DoubleTapSeekOverlayState();
}

class _DoubleTapSeekOverlayState extends State<DoubleTapSeekOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SeekFeedbackLook.run,
  );

  /// Past the first appear: later runs keep the group fully shown.
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (StashMotion.reduced(context)) {
      _c.value = 1;
    } else if (_c.value == 0 && !_c.isAnimating) {
      unawaited(_c.forward());
    }
  }

  @override
  void didUpdateWidget(DoubleTapSeekOverlay old) {
    super.didUpdateWidget(old);
    // Each further double-tap pops the number and runs the chevrons
    // again; the group itself stays in view (no fade in again).
    if (old.seconds != widget.seconds && !StashMotion.reduced(context)) {
      _shown = true;
      unawaited(_c.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progress (0..1) of the part that starts at [start] and lasts [length].
  double _part(Duration start, Duration length) {
    final double t = _c.value * SeekFeedbackLook.run.inMicroseconds;
    return ((t - start.inMicroseconds) / length.inMicroseconds)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool atEnd = widget.forward != rtl;
    final double k = widget.large ? SeekFeedbackLook.largeScale : 1;
    final TextStyle base =
        Theme.of(context).textTheme.headlineMedium ?? const TextStyle();
    final TextStyle style = base.copyWith(
      color: p.mediaInk,
      fontWeight: SeekFeedbackLook.labelWeight,
      height: SeekFeedbackLook.lineHeight,
      fontSize: SeekFeedbackLook.labelFont * k,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      shadows: <Shadow>[
        Shadow(
          color: p.mediaShadow,
          blurRadius: SeekFeedbackLook.shadowBlur,
          offset: SeekFeedbackLook.shadowOffset,
        ),
      ],
    );
    return IgnorePointer(
      child: Align(
        alignment: atEnd ? Alignment.centerRight : Alignment.centerLeft,
        // Centred in the tapped outer third.
        child: FractionallySizedBox(
          widthFactor: SeekFeedbackLook.third,
          heightFactor: SeekFeedbackLook.fullHeight,
          child: Center(
            child: Semantics(
              liveRegion: true,
              label: DoubleTapSeekOverlay.spokenLabel(
                l,
                widget.seconds,
                forward: widget.forward,
              ),
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (BuildContext context, _) {
                    final double appear = _shown
                        ? 1
                        : Curves.easeOut.transform(
                            _part(Duration.zero, SeekFeedbackLook.appear),
                          );
                    final double pop = Curves.easeOut.transform(
                      _part(Duration.zero, SeekFeedbackLook.numberPop),
                    );
                    final Widget number = Transform.scale(
                      scale: lerpDouble(SeekFeedbackLook.numberPopFrom, 1, pop),
                      child: Text(
                        DoubleTapSeekOverlay.label(
                          l,
                          widget.seconds,
                          forward: widget.forward,
                        ),
                        key: DoubleTapSeekOverlay.numberKey,
                        style: style,
                      ),
                    );
                    final List<Widget> chevrons = <Widget>[
                      for (int i = 0; i < SeekFeedbackLook.chevrons; i++)
                        _chevron(p, i, k, atEnd),
                    ];
                    final Widget gap = SizedBox(
                      width: SeekFeedbackLook.gap * k,
                    );
                    return Opacity(
                      key: DoubleTapSeekOverlay.overlayKey,
                      opacity: appear,
                      // The compact group (~59 dp at x1, ~73 dp at x1.25)
                      // fits a phone-portrait third (~120 to 137 dp), so it
                      // does not shrink there. This is a safety net for a
                      // narrower third: shrink to fit only then, never grow
                      // (same size where it fits).
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          textDirection: TextDirection.ltr,
                          children: atEnd
                              ? <Widget>[number, gap, ...chevrons]
                              : <Widget>[...chevrons.reversed, gap, number],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Chevron [i] (0 nearest the number), sliding outward as it fades in.
  Widget _chevron(StashPalette p, int i, double k, bool pointRight) {
    final double t = Curves.easeOutCubic.transform(
      _part(
        SeekFeedbackLook.chevronDelay + SeekFeedbackLook.chevronStep * i,
        SeekFeedbackLook.chevronSlide,
      ),
    );
    final double dx =
        (1 - t) * SeekFeedbackLook.chevronTravel * (pointRight ? -1 : 1);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SeekFeedbackLook.chevronGap,
      ),
      child: Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: CustomPaint(
            key: DoubleTapSeekOverlay.chevronKey(i),
            size: SeekFeedbackLook.chevron * k,
            painter: SeekChevronPainter(
              color: p.action,
              shadow: p.mediaShadow,
              pointRight: pointRight,
              stroke: SeekFeedbackLook.chevronStroke * k,
            ),
          ),
        ),
      ),
    );
  }
}

/// One compact chevron ("›" or "‹") with a soft shadow under it.
class SeekChevronPainter extends CustomPainter {
  const SeekChevronPainter({
    required this.color,
    required this.shadow,
    required this.pointRight,
    required this.stroke,
  });

  final Color color;
  final Color shadow;
  final bool pointRight;
  final double stroke;

  @override
  void paint(Canvas canvas, Size s) {
    final double inset = stroke / 2;
    final double back = pointRight ? inset : s.width - inset;
    final double tip = pointRight ? s.width - inset : inset;
    final Path path = Path()
      ..moveTo(back, inset)
      ..lineTo(tip, s.height / 2)
      ..lineTo(back, s.height - inset);
    Paint line(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c;
    canvas
      ..drawPath(
        path.shift(SeekFeedbackLook.shadowOffset),
        line(shadow)
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            SeekFeedbackLook.chevronShadowBlur,
          ),
      )
      ..drawPath(path, line(color));
  }

  @override
  bool shouldRepaint(SeekChevronPainter old) =>
      old.color != color ||
      old.shadow != shadow ||
      old.pointRight != pointRight ||
      old.stroke != stroke;
}

/// Keyboard / D-pad skip feedback (fork `SkipIndicator`): rotates 270° in
/// 800 ms, then [onFinish].
class SkipIndicator extends StatefulWidget {
  const SkipIndicator({
    super.key,
    required this.deltaSeconds,
    required this.onFinish,
  });

  /// Negative = backward.
  final int deltaSeconds;
  final VoidCallback onFinish;

  static const Duration duration = Duration(milliseconds: 800);
  static const double size = 55;

  @override
  State<SkipIndicator> createState() => _SkipIndicatorState();
}

class _SkipIndicatorState extends State<SkipIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SkipIndicator.duration,
  );

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(SkipIndicator old) {
    super.didUpdateWidget(old);
    if (old.deltaSeconds != widget.deltaSeconds) _run();
  }

  void _run() {
    _c.duration = SkipIndicator.duration;
    unawaited(
      _c.forward(from: 0).whenComplete(() {
        if (mounted && _c.isCompleted) widget.onFinish();
      }),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final bool back = widget.deltaSeconds < 0;
    final bool reduced = StashMotion.reduced(context);
    return SizedBox.square(
      key: const ValueKey<String>('player-skip-indicator'),
      dimension: SkipIndicator.size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? child) => Transform.rotate(
              angle: reduced ? 0 : (back ? -1 : 1) * _c.value * 4.712389,
              child: child,
            ),
            child: Transform.flip(
              flipX: back,
              child: Icon(
                Icons.refresh_rounded,
                size: SkipIndicator.size,
                color: p.mediaInk,
                shadows: <Shadow>[Shadow(color: p.mediaShadow, blurRadius: 4)],
              ),
            ),
          ),
          Text(
            '${widget.deltaSeconds.abs()}',
            style: TextStyle(
              color: p.mediaInk,
              fontSize: StashTokens.playerSkipIndicatorFontSize,
              fontWeight: FontWeight.w700,
              shadows: <Shadow>[Shadow(color: p.mediaShadow, blurRadius: 3)],
            ),
          ),
        ],
      ),
    );
  }
}
