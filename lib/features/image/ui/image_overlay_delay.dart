part of 'image_overlay.dart';

/// The Slideshow circle's hold (D160 Q3 A): the circle's own long press
/// opens the delay row; this follows the same finger afterwards, so
/// sliding it sideways moves the delay and letting go ends the hold. A
/// raw pointer listener, so it never competes with the circle's tap or
/// long press.
class _HoldForDelay extends StatefulWidget {
  const _HoldForDelay({required this.controller, required this.child});

  final SlideshowDelayRowController controller;
  final Widget child;

  @override
  State<_HoldForDelay> createState() => _HoldForDelayState();
}

class _HoldForDelayState extends State<_HoldForDelay> {
  /// The pointer on the circle and where the hold began (null: no hold
  /// yet).
  int? _pointer;
  double? _from;

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    _from = null;
    widget.controller.holdPointerDown = true;
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final SlideshowDelayRowController c = widget.controller;
    if (!c.holding) return;
    // The hold began at the first move seen after the row opened.
    final double from = _from ??= e.position.dx;
    double dx = e.position.dx - from;
    if (Directionality.of(context) == TextDirection.rtl) dx = -dx;
    c.holdMove(dx);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    _from = null;
    widget.controller.holdPointerDown = false;
    widget.controller.holdEnd();
  }

  @override
  void dispose() {
    widget.controller.holdPointerDown = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: widget.child,
  );
}

/// Where the delay row slides open, under the action row and inside its
/// block: nothing while closed.
class _DelaySlot extends StatelessWidget {
  const _DelaySlot({
    required this.controller,
    required this.seconds,
    required this.enabled,
  });

  final SlideshowDelayRowController controller;
  final int seconds;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Duration slide = StashMotion.of(context, StashTokens.durStripIn);
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final Widget child = controller.isOpen
            ? Padding(
                padding: const EdgeInsets.only(top: StashTokens.space2),
                child: _DelayRow(
                  controller: controller,
                  seconds: seconds,
                  enabled: enabled,
                ),
              )
            : const SizedBox(width: double.infinity);
        // Reduced motion: a zero-duration AnimatedSize re-dirties itself
        // during its own layout, so return the child directly (the same
        // pattern player_settings_menu.dart uses).
        if (slide == Duration.zero) return child;
        return ClipRect(
          child: AnimatedSize(
            duration: slide,
            curve: StashTokens.easeEmphasized,
            alignment: AlignmentDirectional.topStart,
            child: child,
          ),
        );
      },
    );
  }
}

/// One slim row on the glass (D160 Q3 A, D168.1): "Delay" and the value
/// ("5 s") over one slider of 1–60 s in whole seconds, pulled gently
/// toward 1, 3, 5, 10, 15, 30 and 60 s, and the slider's ends under it.
/// Same glass surface as the menu: no card, no shadow, no chips, no text
/// field. Arrow keys move it a second at a time; Enter or Escape closes
/// it.
class _DelayRow extends StatefulWidget {
  const _DelayRow({
    required this.controller,
    required this.seconds,
    required this.enabled,
  });

  final SlideshowDelayRowController controller;
  final int seconds;
  final bool enabled;

  /// Thumb radius (a 16 dp thumb) and track height.
  static const double thumbRadius = 8;
  static const double trackHeight = 4;

  /// Height of the slider's touch band (the 48 dp target; the track
  /// itself stays 4 dp).
  static const double touchHeight = StashTokens.minTouchTarget;

  @override
  State<_DelayRow> createState() => _DelayRowState();
}

class _DelayRowState extends State<_DelayRow> {
  late final FocusNode _node = FocusNode(
    debugLabel: 'image-delay-slider',
    onKeyEvent: _key,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.controller.takeFocusRequest()) {
        _node.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  int get _value => widget.controller.draft ?? widget.seconds;

  /// Whether a real finger is dragging the slider (a TalkBack step never
  /// puts a finger down).
  bool _sliderDrag = false;

  /// The finger left the slider: [Slider.onChangeEnd] runs in the same
  /// frame, so the drag flag clears afterwards and release still sees it.
  void _sliderPointerUp(PointerEvent _) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _sliderDrag = false);
  }

  /// An accessibility increase/decrease step: through the snap values
  /// (1, 3, 5, 10, 15, 30, 60) rather than the slider's default jump,
  /// which lands between them.
  void _stepSnap(int dir) {
    if (!widget.enabled) return;
    final int snapped = SlideshowDelay.snap(_value.toDouble());
    int? next;
    if (dir > 0) {
      for (final int n in SlideshowDelay.snaps) {
        if (n > snapped) {
          next = n;
          break;
        }
      }
    } else {
      for (final int n in SlideshowDelay.snaps) {
        if (n < snapped) next = n;
      }
    }
    if (next != null) widget.controller.change(next);
  }

  KeyEventResult _key(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey k = e.logicalKey;
    int step = 0;
    if (k == LogicalKeyboardKey.arrowUp) step = 1;
    if (k == LogicalKeyboardKey.arrowDown) step = -1;
    if (k == LogicalKeyboardKey.arrowRight) step = rtl ? -1 : 1;
    if (k == LogicalKeyboardKey.arrowLeft) step = rtl ? 1 : -1;
    if (step != 0) {
      if (widget.enabled) {
        final int next = (SlideshowDelay.position(_value).round() + step).clamp(
          SlideshowDelay.min,
          SlideshowDelay.max,
        );
        widget.controller.change(next);
      }
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.escape) {
      widget.controller.collapse();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme tt = Theme.of(context).textTheme;
    final Color ink = viewerMediaInk(p);
    final Color muted = ink.withValues(alpha: _GlassInk.mutedAlpha);
    final SlideshowDelayRowController c = widget.controller;
    final int value = _value;
    final int snapped = SlideshowDelay.snap(value.toDouble());
    int? snapUp;
    for (final int n in SlideshowDelay.snaps) {
      if (n > snapped) {
        snapUp = n;
        break;
      }
    }
    int? snapDown;
    for (final int n in SlideshowDelay.snaps) {
      if (n < snapped) snapDown = n;
    }
    final TextStyle small = (tt.labelMedium ?? const TextStyle()).copyWith(
      color: muted,
      shadows: _GlassInk.shadows(p),
    );
    final TextStyle ends = (tt.labelSmall ?? const TextStyle()).copyWith(
      color: muted,
      shadows: _GlassInk.shadows(p),
    );
    return Column(
      key: const ValueKey<String>('image-delay-row'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Expanded(
              child: ExcludeSemantics(
                child: Text(l.imageDelayLabel, style: small),
              ),
            ),
            ExcludeSemantics(
              child: Text(
                l.imageDelaySeconds(value),
                key: const ValueKey<String>('image-delay-value'),
                style: (tt.labelLarge ?? const TextStyle()).copyWith(
                  color: p.action,
                  fontWeight: FontWeight.w600,
                  shadows: _GlassInk.shadows(p),
                ),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            // The track runs the row's width less the thumb's overhang.
            c.trackWidth = math.max(
              0,
              box.maxWidth - 2 * _DelayRow.thumbRadius,
            );
            return SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: _DelayRow.trackHeight,
                activeTrackColor: p.action,
                inactiveTrackColor: _GlassInk.edge,
                disabledActiveTrackColor: ink.withValues(alpha: 0.4),
                disabledInactiveTrackColor: _GlassInk.edge,
                thumbColor: ink,
                disabledThumbColor: muted,
                overlayColor: p.action.withValues(alpha: 0.16),
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: _DelayRow.thumbRadius,
                  elevation: 0,
                  pressedElevation: 0,
                ),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                trackShape: const RoundedRectSliderTrackShape(),
                showValueIndicator: ShowValueIndicator.never,
              ),
              // A tight height: the slider's touch band (it is only as
              // tall as its thumb otherwise); the track stays 4 dp.
              child: SizedBox(
                height: _DelayRow.touchHeight,
                child: Listener(
                  onPointerDown: (_) => _sliderDrag = true,
                  onPointerUp: _sliderPointerUp,
                  onPointerCancel: _sliderPointerUp,
                  // The Slider's own semantics always offer increase and
                  // decrease (Flutter sets both whenever it is enabled), so
                  // merging them left a dead step at either end. The node
                  // below speaks for the slider alone; the Slider's own is
                  // excluded.
                  child: ListenableBuilder(
                    listenable: _node,
                    builder: (BuildContext context, Widget? child) => Semantics(
                      container: true,
                      slider: true,
                      enabled: widget.enabled,
                      focusable: widget.enabled,
                      focused: _node.hasFocus,
                      textDirection: Directionality.of(context),
                      label: l.imageSlideshowDelay,
                      value: l.imageDelaySemantic(snapped),
                      increasedValue: snapUp == null
                          ? null
                          : l.imageDelaySemantic(snapUp),
                      decreasedValue: snapDown == null
                          ? null
                          : l.imageDelaySemantic(snapDown),
                      // TalkBack steps move through the snap values. At
                      // either end the step beyond it is dropped entirely
                      // (a null value with a set action is a framework
                      // assertion).
                      onIncrease: snapUp == null || !widget.enabled
                          ? null
                          : () => _stepSnap(1),
                      onDecrease: snapDown == null || !widget.enabled
                          ? null
                          : () => _stepSnap(-1),
                      child: ExcludeSemantics(child: child),
                    ),
                    child: Slider(
                      key: const ValueKey<String>('image-delay-slider'),
                      value: SlideshowDelay.position(value),
                      min: SlideshowDelay.min.toDouble(),
                      max: SlideshowDelay.max.toDouble(),
                      focusNode: _node,
                      padding: const EdgeInsets.symmetric(
                        horizontal: _DelayRow.thumbRadius,
                      ),
                      semanticFormatterCallback: (double v) =>
                          l.imageDelaySemantic(SlideshowDelay.snap(v)),
                      onChangeStart: widget.enabled ? (_) => c.touch() : null,
                      onChanged: widget.enabled
                          ? (double v) => c.change(SlideshowDelay.snap(v))
                          : null,
                      onChangeEnd: widget.enabled
                          ? (_) {
                              // A TalkBack step also reports drag-ended;
                              // only a real finger drag saves and closes,
                              // steps just restart the 2 s timer.
                              if (_sliderDrag) {
                                c.release();
                              } else {
                                c.touch();
                              }
                            }
                          : null,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              Text(l.imageDelaySeconds(SlideshowDelay.min), style: ends),
              Expanded(
                child: Text(
                  l.imageDelayUnit,
                  textAlign: TextAlign.center,
                  style: ends,
                ),
              ),
              Text(l.imageDelaySeconds(SlideshowDelay.max), style: ends),
            ],
          ),
        ),
      ],
    );
  }
}
