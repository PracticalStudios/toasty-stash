part of 'viewer_counter.dart';

/// The segment line: the filmstrip centred on [center] (0-based, fractional
/// while it slides or follows the finger), laid out as plain boxes (no
/// transforms or opacity layers: size and alpha are baked in), behind its
/// own repaint boundary. D89 G2a: the pressed progress [t] only makes the
/// segments taller ([LineMetrics.heightAt]); widths and gaps never change.
///
/// R77 (N2): the line's box ('viewer-segments') keeps its width, but the
/// segments are drawn across the whole [maxWidth] around it, fading out
/// near that area's edges ([LineMetrics.layout]'s edgeHalf). A strip that
/// slides or hangs to one side therefore ends in a soft fade, never a hard
/// cut, and never reaches under the side pane (N3).
class _SegmentLine extends StatelessWidget {
  const _SegmentLine({
    required this.center,
    required this.t,
    required this.activeIndex,
    required this.total,
    required this.active,
    required this.maxWidth,
    required this.metrics,
    required this.rtl,
  });

  /// Centre of the strip: the image drawn over the line's middle.
  final double center;

  /// Pressed progress, 0 at rest and 1 fully tall.
  final double t;

  /// Segments up to and including this image are drawn active.
  final int activeIndex;
  final int total;
  final Color active;

  /// The width the strip may be drawn in (the counter's area minus the
  /// side margins).
  final double maxWidth;

  /// D82.15: segment sizes for this screen.
  final LineMetrics metrics;

  /// Mirror the strip, as the pager flips in an RTL locale.
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final double w = metrics.boxWidth(total, t, maxWidth);
    final double h = metrics.heightAt(t);
    // The drawing area: the line's full available width, centred on the
    // box (never narrower than the box).
    final double area = math.max(w, maxWidth);
    final double shift = (area - w) / 2;
    final List<SegmentSpec> specs = metrics.layout(
      total,
      center,
      t: t,
      maxWidth: maxWidth,
      rtl: rtl,
      edgeHalf: area / 2,
    );
    return SizedBox(
      key: const ValueKey<String>('viewer-segments'),
      width: w,
      height: h,
      child: OverflowBox(
        minWidth: area,
        maxWidth: area,
        minHeight: h,
        maxHeight: h,
        // Isolates the line's frequent repaints from the photo.
        child: RepaintBoundary(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: <Widget>[
              for (final SegmentSpec s in specs)
                _segment(
                  s,
                  s.index <= activeIndex ? active : ViewerCounter.inactive,
                  h,
                  shift,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment(SegmentSpec s, Color color, double h, double shift) {
    final double sw = metrics.widthAt(t) * s.scale;
    final double sh = h * s.scale;
    return Positioned(
      key: ValueKey<String>('viewer-seg-${s.index}'),
      left: shift + s.center - sw / 2,
      top: (h - sh) / 2,
      width: sw,
      height: sh,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: color.a * s.opacity),
          borderRadius: BorderRadius.all(Radius.circular(sh / 2)),
          // A faint edge keeps pale segments visible over bright photos.
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: ViewerCounter.segmentShadow.withValues(
                alpha: 0.35 * s.opacity,
              ),
              blurRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}
