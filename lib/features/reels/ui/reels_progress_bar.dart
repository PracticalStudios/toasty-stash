/// Reels scrub bar (D51.2, owner pick B3, `mockups/reels/round2.html`
/// `.prog`): a conventional scrub bar across the bottom. A 3 dp track
/// (white 28 %, the accent fill) that grows to 6 dp while dragged, a
/// 14 dp thumb while paused or dragged, the time just above the track
/// while paused, and while dragging a bubble above the thumb with the
/// preview frame (the scene's sprite, when it has one), the marker name
/// near a marker (D26.2) and the time. Drag or tap anywhere on the 48 dp
/// strip to seek. Markers split the track into segments (D26).
library;

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../player/service/sprite_scrubber.dart';
import '../domain/reels_domain.dart';
import 'reels_chrome.dart';

/// One marker for the bubble: position 0–1 and its name.
class ReelsBarMarker {
  const ReelsBarMarker(this.fraction, this.label);
  final double fraction;
  final String label;
}

class ReelsProgressBar extends StatelessWidget {
  const ReelsProgressBar({
    super.key,
    required this.view,
    required this.onDragStart,
    required this.onDragMove,
    required this.onDragEnd,
    this.markers = const <ReelsBarMarker>[],
    this.scrubber,
    this.gliding = false,
  });

  /// Playing and not dragged: the fill glides between the player's
  /// position reports (ux-motion r1 P2-6, [ProgressGlide]).
  final bool gliding;

  final ReelsProgressView view;

  /// Marker names for the bubble (D26.2).
  final List<ReelsBarMarker> markers;

  /// The scene's sprite frames, when loaded (the bubble's preview).
  final SpriteScrubber? scrubber;
  final VoidCallback onDragStart;
  final ValueChanged<double> onDragMove;
  final VoidCallback onDragEnd;

  static const Duration _grow = Duration(milliseconds: 150);

  /// Bubble column width; its centre stays this far from the sides.
  static const double _bubbleWidth = 2 * ReelsProgressStyle.bubbleEdgeDp;

  /// Marker within 2 % of [fraction], if any.
  String? _markerAt(double fraction) {
    String? best;
    double bestD = 0.02;
    for (final ReelsBarMarker m in markers) {
      final double d = (m.fraction - fraction).abs();
      if (d <= bestD) {
        bestD = d;
        best = m.label;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      slider: true,
      label: l.playerSeek,
      value: l.reelsTimeOf(view.positionText, view.durationText),
      child: SizedBox(
        height: ReelsProgressStyle.touchTargetDp,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final double w = box.maxWidth;
            const double side = ReelsProgressStyle.trackSideDp;
            final double track = (w - 2 * side).clamp(1.0, double.infinity);
            double frac(double dx) {
              final double f = ((dx - side) / track).clamp(0.0, 1.0);
              return rtl ? 1 - f : f;
            }

            return GestureDetector(
              key: const ValueKey<String>('reels-progress'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (DragStartDetails d) {
                onDragStart();
                onDragMove(frac(d.localPosition.dx));
              },
              onHorizontalDragUpdate: (DragUpdateDetails d) =>
                  onDragMove(frac(d.localPosition.dx)),
              onHorizontalDragEnd: (_) => onDragEnd(),
              onHorizontalDragCancel: onDragEnd,
              onTapUp: (TapUpDetails d) {
                onDragStart();
                onDragMove(frac(d.localPosition.dx));
                onDragEnd();
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: view.size.heightDp),
                duration: StashMotion.of(context, _grow),
                curve: ReelsLook.ease,
                builder: (BuildContext context, double h, _) => ProgressGlide(
                  position: Duration(milliseconds: view.positionMs),
                  duration: Duration(milliseconds: view.durationMs),
                  gliding: gliding && !view.showBubble,
                  builder: (BuildContext context, Duration at) => _strip(
                    context,
                    l,
                    w,
                    track,
                    h,
                    rtl,
                    ReelsProgressView.fractionOf(
                      at.inMilliseconds,
                      view.durationMs,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _strip(
    BuildContext context,
    AppLocalizations l,
    double w,
    double track,
    double h,
    bool rtl,
    double fraction,
  ) {
    const double side = ReelsProgressStyle.trackSideDp;
    const double bottom = ReelsProgressStyle.trackBottomDp;
    const double dot = ReelsProgressStyle.thumbDp;
    final bool dragging = view.showBubble;
    final double x = side + (rtl ? 1 - fraction : fraction) * track;
    // The painter box: the track plus room for the segment under the
    // thumb to grow while dragging (D26).
    final double boxH = dragging ? h + 2 : h;
    final String time = l.reelsTimeOf(view.positionText, view.durationText);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          left: side,
          right: side,
          bottom: bottom + (h - boxH) / 2,
          height: boxH,
          child: CustomPaint(
            key: const ValueKey<String>('reels-progress-rail'),
            painter: SeekRailPainter(
              fraction: fraction,
              buffered: 0,
              markers: view.markerFractions,
              thickness: h,
              rail: ReelsLook.track,
              bufferedColor: ReelsLook.track,
              fill: Theme.of(context).colorScheme.primary,
              rtl: rtl,
              growActive: dragging,
            ),
          ),
        ),
        if (view.showScrubber)
          Positioned(
            left: x - dot / 2,
            bottom: bottom + h / 2 - dot / 2,
            width: dot,
            height: dot,
            child: const DecoratedBox(
              key: ValueKey<String>('reels-scrubber'),
              decoration: BoxDecoration(
                color: ReelsLook.onMedia,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(color: ReelsLook.shadow, blurRadius: 4),
                ],
              ),
            ),
          ),
        PositionedDirectional(
          start: ReelsProgressStyle.timeStartDp,
          bottom: bottom + h + ReelsProgressStyle.timeGapDp,
          child: IgnorePointer(
            child: AnimatedOpacity(
              key: const ValueKey<String>('reels-time-row'),
              opacity: view.showTimeRow ? 1 : 0,
              duration: StashMotion.of(context, _grow),
              child: Text(
                time,
                style: const TextStyle(
                  color: ReelsLook.onMedia,
                  fontSize: ReelsProgressStyle.timeTextSp,
                  fontWeight: FontWeight.w600,
                  shadows: ReelsLook.textShadow,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
        if (dragging)
          Positioned(
            left:
                x.clamp(
                  ReelsProgressStyle.bubbleEdgeDp,
                  (w - ReelsProgressStyle.bubbleEdgeDp).clamp(
                    ReelsProgressStyle.bubbleEdgeDp,
                    double.infinity,
                  ),
                ) -
                _bubbleWidth / 2,
            width: _bubbleWidth,
            bottom: bottom + h + ReelsProgressStyle.bubbleGapDp,
            child: IgnorePointer(
              child: _Bubble(
                time: time,
                marker: _markerAt(view.fraction),
                scrubber: scrubber,
                at: Duration(milliseconds: view.positionMs),
              ),
            ),
          ),
      ],
    );
  }
}

/// The bubble above the thumb while dragging: preview frame (when the
/// scene has sprites), marker name, time.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.time,
    required this.marker,
    required this.scrubber,
    required this.at,
  });

  final String time;
  final String? marker;
  final SpriteScrubber? scrubber;
  final Duration at;

  @override
  Widget build(BuildContext context) {
    final SpriteScrubber? s = scrubber;
    final double aspect =
        s?.tileAspect ??
        ReelsProgressStyle.previewWidthDp / ReelsProgressStyle.previewHeightDp;
    final double pw = (ReelsProgressStyle.previewHeightDp * aspect).clamp(
      40.0,
      ReelsProgressStyle.previewWidthDp,
    );
    const TextStyle label = TextStyle(
      color: ReelsLook.onMedia,
      fontSize: ReelsProgressStyle.bubbleTimeSp,
      fontWeight: FontWeight.w600,
      fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    );
    return Column(
      key: const ValueKey<String>('reels-scrub-bubble'),
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (s != null && s.cues.isNotEmpty) ...<Widget>[
          Container(
            key: const ValueKey<String>('reels-scrub-preview'),
            width: pw,
            height: ReelsProgressStyle.previewHeightDp,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ReelsLook.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ReelsLook.onMedia, width: 2),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: ReelsLook.shadow,
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: SpriteTile(scrubber: s, at: at),
          ),
          const SizedBox(height: 6),
        ],
        if (marker != null) ...<Widget>[
          Text(
            marker!,
            key: const ValueKey<String>('reels-scrub-marker'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: label.copyWith(fontSize: 13, shadows: ReelsLook.textShadow),
          ),
          const SizedBox(height: 4),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: ReelsLook.bubble,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            time,
            key: const ValueKey<String>('reels-scrub-time'),
            maxLines: 1,
            style: label,
          ),
        ),
      ],
    );
  }
}
