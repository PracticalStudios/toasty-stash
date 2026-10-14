part of 'image_overlay.dart';

/// The glass overlay's frame (D60.1): a soft dim over the photo (a light
/// frost plus a top-weighted black gradient, and a top and bottom band
/// that fade the letterbox surface into the photo so neither edge is a
/// hard line; a sideways gradient behind the side pane on expanded
/// windows), the scrolling details, and the back-arrow close pinned at the
/// top start — in reach at any scroll position. The scroll area fades out
/// under the pinned row instead of colliding with it, and above the bottom
/// zone that holds the gallery counter (D64), which stays on top and
/// readable.
///
/// Ways out (R30 / O-F36, f6eef08): back (the viewer's pop scope), the
/// pinned close, a tap on empty space (controls keep their own taps: the
/// innermost tap wins) and a pull down — on the list past its top, or on
/// the pinned row. The content follows the finger 1:1 while pulled (the
/// dim thinning out), springs back when let go short, and carries on down
/// when let go past [pull] or flung. Opening settles the content up into
/// place while the viewer fades the layer in. Under reduced motion
/// nothing animates: the content still follows the finger (direct
/// manipulation), but appears, settles and leaves at once.
class _GlassFrame extends StatefulWidget {
  const _GlassFrame({
    required this.sidePane,
    required this.closeLabel,
    required this.onClose,
    required this.onDismiss,
    required this.body,
    this.gridLabel = '',
    this.onGrid,
    this.bottomReserve = 0,
    this.topReserve = 0,
    this.band = 0,
  });

  final bool sidePane;

  /// Zone at the window's bottom the text must stay clear of (dp from
  /// the bottom edge): the gallery counter's (D64).
  final double bottomReserve;

  /// D106.2: zone at the window's top the pinned close row and the text
  /// must stay clear of (dp from the top edge) when the gallery counter is
  /// mirrored to the top.
  final double topReserve;

  /// Half the letterbox bars around the fitted image (dp; 0 when the
  /// photo fills the window). The bands are opaque up to here so the
  /// surface under the photo meets it along a soft ramp, not a hard line.
  final double band;
  final String closeLabel;

  /// The pinned close (pops through the viewer's pop scope).
  final VoidCallback onClose;

  /// D99.3 A: the grid button pinned top right, opposite the close; no
  /// button when null.
  final VoidCallback? onGrid;
  final String gridLabel;

  /// Hides the overlay (tap on empty space, pull down).
  final VoidCallback onDismiss;
  final Widget body;

  /// Pull past the top that closes the overlay when let go (px).
  static const double pull = 64;

  /// A downward fling faster than this closes it from any pull (px/s).
  static const double flingVelocity = 700;

  /// Pull over which the dim fades out completely (px).
  static const double fadeDistance = 320;

  /// Opening: the content rises this far into place (dp).
  static const double rise = 24;
  static const Duration openDuration = Duration(milliseconds: 320);
  static const Duration closeDuration = Duration(milliseconds: 240);

  /// Frost under the dim (compact and medium windows).
  static const double blurSigma = 5;

  /// Dim at the top and at the bottom of the window.
  static const Color dimTop = Color(0x9E000000);
  static const Color dimBottom = Color(0x80000000);

  /// Length over which each top / bottom band eases from the surface
  /// colour to clear (dp). The band is opaque for [band] and fades here,
  /// so the photo's top and bottom edges ramp into the letterbox.
  static const double bandFade = 80;

  /// Height of the scroll area's fade under the pinned row.
  static const double edgeFade = StashTokens.space4;

  /// Fade of the scroll area above the bottom zone (dp).
  static const double bottomRamp = StashTokens.space5;

  @override
  State<_GlassFrame> createState() => _GlassFrameState();
}

class _GlassFrameState extends State<_GlassFrame>
    with TickerProviderStateMixin {
  /// 0 → 1 as the overlay opens.
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: _GlassFrame.openDuration,
  );

  /// How far the content is pulled down (px).
  late final AnimationController _pull = AnimationController.unbounded(
    vsync: this,
  );
  bool _leaving = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (StashMotion.reduced(context)) {
      _enter.value = 1;
    } else {
      unawaited(_enter.forward());
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _pull.dispose();
    super.dispose();
  }

  /// Leaves through [exit], the content carrying on down meanwhile (the
  /// outgoing overlay keeps animating while the viewer fades it out).
  void _leave(VoidCallback exit, {bool slide = false}) {
    if (_leaving) return;
    _leaving = true;
    if (slide && !StashMotion.reduced(context)) {
      unawaited(
        _pull.animateTo(
          _pull.value + _GlassFrame.fadeDistance / 2,
          duration: _GlassFrame.closeDuration,
          curve: StashTokens.easeSheet,
        ),
      );
    }
    setState(() {});
    exit();
  }

  void _dismiss() => _leave(widget.onDismiss);

  void _dragBy(double dy) {
    if (_leaving) return;
    _pull.stop();
    _pull.value = math.max(0, _pull.value + dy);
  }

  void _release(double velocity) {
    if (_leaving) return;
    final double pulled = _pull.value;
    if (pulled <= 0) return;
    if (pulled >= _GlassFrame.pull || velocity >= _GlassFrame.flingVelocity) {
      _leave(widget.onDismiss, slide: true);
      return;
    }
    if (StashMotion.reduced(context)) {
      _pull.value = 0;
    } else {
      unawaited(
        _pull.animateTo(
          0,
          duration: StashTokens.durState,
          curve: StashTokens.easeSheet,
        ),
      );
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification) {
      _pull.stop();
    } else if (n is OverscrollNotification && n.dragDetails != null) {
      // Only a finger counts, never momentum reaching the top.
      if (n.overscroll < 0) _dragBy(-n.overscroll);
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      final double d = n.scrollDelta ?? 0;
      if (n.metrics.pixels < n.metrics.minScrollExtent && d < 0) {
        _dragBy(-d);
      } else if (d > 0 && _pull.value > 0) {
        // Pushed back up: the content returns first.
        _dragBy(-d);
      }
    } else if (n is ScrollEndNotification) {
      _release(n.dragDetails?.primaryVelocity ?? 0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Size window = MediaQuery.sizeOf(context);
    final bool side = widget.sidePane;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Color ink = viewerMediaInk(p);

    // Content insets: the window's safe area (the side pane only meets
    // the end edge) plus the gutter; the side pane leaves its dim's
    // lead-in free at the start.
    final double gutter = !side && window.width >= StashTokens.roomyContentWidth
        ? StashTokens.gutterRoomy
        : StashTokens.gutterCompact;
    final double startSafe = side ? 0 : (rtl ? safe.right : safe.left);
    final double endSafe = rtl ? safe.left : safe.right;
    final double start = startSafe + (side ? _GlassPane.leadIn : gutter);
    final double end = endSafe + gutter;
    // D106.2: with the gallery line at the top, the pinned row and the
    // text start below the counter's zone.
    final double barTop =
        math.max(safe.top, widget.topReserve) + StashTokens.space2;
    const double bar = StashTokens.minTouchTarget;

    final Widget close = StashPressable(
      key: const ValueKey<String>('image-close'),
      onTap: () => _leave(widget.onClose),
      semanticLabel: widget.closeLabel,
      tooltip: widget.closeLabel,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _GlassInk.roundFill,
          border: Border.all(color: _GlassInk.edge),
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(
          dimension: StashTokens.minTouchTarget,
          child: Icon(
            Icons.arrow_back_rounded,
            size: StashTokens.iconMd,
            color: ink,
          ),
        ),
      ),
    );

    final VoidCallback? onGrid = widget.onGrid;
    final Widget? grid = onGrid == null
        ? null
        : StashPressable(
            key: const ValueKey<String>('image-grid'),
            onTap: () => _leave(onGrid),
            semanticLabel: widget.gridLabel,
            tooltip: widget.gridLabel,
            excludeSemantics: true,
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _GlassInk.roundFill,
                border: Border.all(color: _GlassInk.edge),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: StashTokens.minTouchTarget,
                child: Icon(
                  Icons.grid_view_rounded,
                  size: StashTokens.iconMd,
                  color: ink,
                ),
              ),
            ),
          );

    // The pinned row also takes a pull down.
    final Widget pinned = GestureDetector(
      key: const ValueKey<String>('image-overlay-bar'),
      behavior: HitTestBehavior.translucent,
      onVerticalDragUpdate: (DragUpdateDetails d) => _dragBy(d.delta.dy),
      onVerticalDragEnd: (DragEndDetails d) => _release(d.primaryVelocity ?? 0),
      onVerticalDragCancel: () => _release(0),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: start - StashTokens.space1,
          end: end,
          top: barTop,
        ),
        child: Row(children: <Widget>[close, const Spacer(), ?grid]),
      ),
    );

    // The text is gone by the top of the bottom zone (the gallery
    // counter's, D64, or the system inset) after a short ramp.
    final double clear = math.max(safe.bottom, widget.bottomReserve);
    const double ramp = _GlassFrame.bottomRamp;
    final Widget scroll = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (Rect r) {
          final double h = math.max(1, r.height);
          final double top = (_GlassFrame.edgeFade / h).clamp(0.0, 0.5);
          final double gone = (clear / h).clamp(0.0, 0.5);
          final double full = ((clear + ramp) / h).clamp(gone, 0.6);
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const <Color>[
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
              Color(0x00000000),
            ],
            stops: <double>[0, top, 1 - full, 1 - gone, 1],
          ).createShader(r);
        },
        child: SingleChildScrollView(
          key: const ValueKey<String>('image-overlay-scroll'),
          // A short list still takes the pull-down that closes it.
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.only(
            start: start,
            end: end,
            top: _GlassFrame.edgeFade,
            bottom: clear + ramp + StashTokens.space2,
          ),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ImageOverlay.contentMaxWidth,
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(shadows: _GlassInk.shadows(p)),
                child: IconTheme.merge(
                  data: IconThemeData(shadows: _GlassInk.shadows(p)),
                  child: widget.body,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final Widget content = Stack(
      key: const ValueKey<String>('image-overlay-content'),
      fit: StackFit.expand,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(top: barTop + bar),
          child: scroll,
        ),
        Positioned(top: 0, left: 0, right: 0, child: pinned),
      ],
    );

    final Animation<double> enter = CurvedAnimation(
      parent: _enter,
      curve: StashTokens.easeSheet,
    );
    final Widget moving = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_enter, _pull]),
      builder: (BuildContext context, Widget? child) => Transform.translate(
        offset: Offset(0, _pull.value + (1 - enter.value) * _GlassFrame.rise),
        child: child,
      ),
      child: content,
    );

    // The dim thins out as the content is pulled away.
    final Widget dim = AnimatedBuilder(
      key: const ValueKey<String>('image-overlay-dim'),
      animation: _pull,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: (1 - _pull.value / _GlassFrame.fadeDistance).clamp(0.0, 1.0),
        child: child,
      ),
      child: side ? const _GlassPane() : _GlassDim(band: widget.band),
    );

    final Widget layer = Stack(
      fit: StackFit.expand,
      children: <Widget>[dim, moving],
    );

    return IgnorePointer(
      ignoring: _leaving,
      child: GestureDetector(
        key: const ValueKey<String>('image-overlay-dismiss'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _dismiss,
        child: layer,
      ),
    );
  }
}

/// Full-window dim: a light frost of the photo under a top-weighted black
/// gradient (the text starts at the top), plus a top and a bottom band in
/// the window's surface colour that are opaque across the letterbox and
/// ease to clear over [_GlassFrame.bandFade] dp, so neither the photo's
/// top nor its bottom edge is a hard line across the dim.
class _GlassDim extends StatelessWidget {
  const _GlassDim({required this.band});

  /// Half the letterbox bars around the fitted image (dp; 0 = fills).
  final double band;

  /// One band: the surface colour over the letterbox, ramping to clear.
  /// It sits under [tint] (unlike a plain scrim), so its opaque part is
  /// exactly the letterbox's colour and the two are seamless.
  Widget _edge(BuildContext context, {required bool top}) {
    final Color wall = StashPalette.of(context).wall;
    final double height = band + _GlassFrame.bandFade;
    final double hold = band <= 0.5 ? 0 : (band / height).clamp(0.0, 0.9);
    const Color clear = Color(0x00000000);
    return Positioned(
      top: top ? 0 : null,
      bottom: top ? null : 0,
      left: 0,
      right: 0,
      height: height,
      child: DecoratedBox(
        key: ValueKey<String>(
          top ? 'image-overlay-top-band' : 'image-overlay-bottom-band',
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
            end: top ? Alignment.bottomCenter : Alignment.topCenter,
            colors: band <= 0.5
                ? <Color>[wall, clear]
                : <Color>[wall, wall, clear],
            stops: band <= 0.5 ? null : <double>[0, hold, 1],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Widget tint = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_GlassFrame.dimTop, _GlassFrame.dimBottom],
        ),
      ),
    );
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: _GlassFrame.blurSigma,
          sigmaY: _GlassFrame.blurSigma,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _edge(context, top: true),
            _edge(context, top: false),
            tint,
          ],
        ),
      ),
    );
  }
}

/// Side-pane dim (expanded windows): clear at the pane's start, easing to
/// the full dim under the text, so the photo beside it stays untouched.
class _GlassPane extends StatelessWidget {
  const _GlassPane();

  /// Clear lead-in before the text starts (dp).
  static const double leadIn = 72;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
          end: rtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: const <Color>[
            Color(0x00000000),
            Color(0x94000000),
            Color(0xB3000000),
          ],
          stops: const <double>[0, 0.3, 1],
        ),
      ),
    );
  }
}
