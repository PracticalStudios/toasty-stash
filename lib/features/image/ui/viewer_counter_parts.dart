part of 'viewer_counter.dart';

/// The counter's drawn line, touch band and dead strip (split out of
/// [_ViewerCounterState] to keep each file short).
extension _ViewerCounterParts on _ViewerCounterState {
  /// The drawn line: the segments stay pinned to the bottom edge of the
  /// [StashTokens.minTouchTarget] row they always used, so the pill and the
  /// line do not move as the segments grow taller (G2a: they grow upward
  /// from a fixed bottom edge). D106.2: at the top they pin to the top of
  /// the row and grow downward from a fixed top edge. It takes no input
  /// itself.
  Widget _visualLine(Color ink) {
    return SizedBox(
      width: _m.boxWidth(widget.total, _t, _maxLineWidth),
      height: StashTokens.minTouchTarget,
      child: Align(
        alignment: widget.top ? Alignment.topCenter : Alignment.bottomCenter,
        child: ExcludeSemantics(
          child: _SegmentLine(
            center: _drawCenter,
            t: _t,
            activeIndex: _selected,
            total: widget.total,
            active: ink,
            maxWidth: _maxLineWidth,
            metrics: _m,
            rtl: _rtl,
          ),
        ),
      ),
    );
  }

  /// D89 G3b: the line's touch band: the full width of the counter's area
  /// (the screen, or the space beside the details side pane), and
  /// [SegmentWindow.touchHeight] tall, from the pill's top up to 42 dp
  /// above the resting line. It never covers the pill, so a tap there
  /// still opens the details. It sits over the pager, so a gesture that
  /// starts here never pages the images — only the line. The
  /// [SegmentWindow.deadZone] strip goes directly above it.
  Widget _hitBand(AppLocalizations l, double pillHeight) {
    final int selected = _selected;
    final int up = (selected + 1).clamp(0, widget.total - 1);
    final int down = (selected - 1).clamp(0, widget.total - 1);
    return Positioned(
      left: _areaLeft,
      width: _areaWidth,
      // D106.2: the band sits directly above the pill at the bottom, or
      // directly below it at the top (the mirrored column).
      top: widget.top ? pillHeight : null,
      bottom: widget.top ? null : pillHeight,
      height: SegmentWindow.touchHeight,
      child: Semantics(
        key: const ValueKey<String>('viewer-counter-slider'),
        container: true,
        slider: true,
        enabled: _interactive,
        value: l.imageCounterSemantic(selected + 1, widget.total),
        increasedValue: l.imageCounterSemantic(up + 1, widget.total),
        decreasedValue: l.imageCounterSemantic(down + 1, widget.total),
        onIncrease: _interactive ? () => _nudge(1) : null,
        onDecrease: _interactive ? () => _nudge(-1) : null,
        excludeSemantics: true,
        child: _interactive ? _gestures() : null,
      ),
    );
  }

  /// The band's input: raw moves before the drag wins follow the finger;
  /// a tap selects the image under it; a drag scrubs, from touch-down,
  /// after [ViewerCounter.touchSlop] of travel.
  Widget _gestures() => Listener(
    onPointerDown: (PointerDownEvent e) => _pointer ??= e.pointer,
    onPointerMove: _pointerMove,
    onPointerUp: _pointerEnd,
    onPointerCancel: _pointerEnd,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(
        gestureSettings: const DeviceGestureSettings(
          touchSlop: ViewerCounter.touchSlop,
        ),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        // D82.4: the drag counts from touch-down (slop included).
        dragStartBehavior: DragStartBehavior.down,
        onTapUp: (_) => _tapUp(),
        onTapCancel: _tapCancel,
        onHorizontalDragDown: (DragDownDetails d) => _down(d.globalPosition.dx),
        onHorizontalDragStart: (_) => _dragStart(),
        onHorizontalDragUpdate: (DragUpdateDetails d) =>
            _dragUpdate(d.primaryDelta ?? d.delta.dx),
        onHorizontalDragEnd: (DragEndDetails d) =>
            _dragEnd(d.primaryVelocity ?? 0),
        onHorizontalDragCancel: _dragCancel,
      ),
    ),
  );

  /// D89 G3b: the full-width dead strip between the touch band and the
  /// image pager: it takes no input and swallows pointers, so a gesture
  /// there can neither page the image nor scrub the line. It stays inside
  /// the counter's area (never over the details side pane). Only present
  /// while the line is interactive; when the controls hide, the image
  /// takes the whole screen again.
  Widget _deadBand(double pillHeight) => Positioned(
    left: _areaLeft,
    width: _areaWidth,
    top: widget.top ? pillHeight + SegmentWindow.touchHeight : null,
    bottom: widget.top ? null : pillHeight + SegmentWindow.touchHeight,
    height: SegmentWindow.deadZone,
    child: const AbsorbPointer(key: ValueKey<String>('viewer-counter-dead')),
  );
}
