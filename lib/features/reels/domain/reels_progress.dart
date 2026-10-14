/// Reels scrub bar display rules. D51.2 (owner pick B3,
/// `mockups/reels/round2.html`) replaces the fork's 9 / 18 / 24 dp bar
/// (`ReelsProgressBar.kt`, REELS-PORT-SPEC §10) with a conventional scrub
/// bar: a thin track that thickens while dragged, a thumb, the time while
/// paused and a time bubble (with a preview frame when the scene has one)
/// while dragging.
library;

/// Track thickness (mockup `.ptrack`).
enum ReelsProgressBarSize {
  /// Playing or paused: 3 dp.
  thin(3),

  /// Dragging the bar: 6 dp.
  dragging(6);

  const ReelsProgressBarSize(this.heightDp);

  final double heightDp;
}

/// Everything the scrub bar shows, derived from its inputs.
class ReelsProgressView {
  const ReelsProgressView._({
    required this.size,
    required this.showTimeRow,
    required this.showScrubber,
    required this.showBubble,
    required this.positionMs,
    required this.durationMs,
    required this.fraction,
    required this.markerFractions,
  });

  /// While the bar is dragged it shows [scrubPositionMs] (where the finger
  /// is), otherwise the sampled [positionMs].
  factory ReelsProgressView.from({
    required int positionMs,
    required int durationMs,
    required List<int> markerPositionsMs,
    required bool isPaused,
    required bool isFocused,
    required bool isDragging,
    int scrubPositionMs = 0,
  }) {
    final shown = isDragging ? scrubPositionMs : positionMs;
    return ReelsProgressView._(
      size: isDragging
          ? ReelsProgressBarSize.dragging
          : ReelsProgressBarSize.thin,
      // Mockup: the time shows while paused; the bubble replaces it while
      // dragging.
      showTimeRow: (isPaused || isFocused) && !isDragging,
      showScrubber: isPaused || isFocused || isDragging,
      showBubble: isDragging,
      positionMs: shown,
      durationMs: durationMs,
      fraction: fractionOf(shown, durationMs),
      markerFractions: durationMs > 0
          ? [for (final m in markerPositionsMs) fractionOf(m, durationMs)]
          : const [],
    );
  }

  final ReelsProgressBarSize size;
  final bool showTimeRow;
  final bool showScrubber;

  /// The time bubble (and preview frame) above the thumb.
  final bool showBubble;
  final int positionMs;
  final int durationMs;

  /// Filled share, 0..1.
  final double fraction;

  /// Marker positions, 0..1; none when the duration is unknown.
  final List<double> markerFractions;

  String get positionText => formatReelsTime(positionMs);
  String get durationText => formatReelsTime(durationMs);

  /// `position / duration` clamped to 0..1; 0 when the duration is not
  /// positive (`ReelsProgressBar.kt:66-70`).
  static double fractionOf(int positionMs, int durationMs) {
    if (durationMs <= 0) return 0;
    return (positionMs / durationMs).clamp(0.0, 1.0);
  }
}

/// Fixed sizes of the scrub strip (mockup `.prog`, `.ptrack`, `.pthumb`,
/// `.bubble`).
abstract final class ReelsProgressStyle {
  /// Touch height of the strip (the mockup's 40 dp strip, raised to the
  /// 48 dp touch rule).
  static const double touchTargetDp = 48;

  /// Track inset from the strip's sides and bottom.
  static const double trackSideDp = 12;
  static const double trackBottomDp = 12;

  /// Thumb diameter.
  static const double thumbDp = 14;

  /// Paused time label: 14 dp from the start, 10 dp above the track.
  static const double timeStartDp = 14;
  static const double timeGapDp = 7;
  static const double timeTextSp = 12;

  /// Bubble: preview frame 128 x 72 (tile shape when known), 2 dp white
  /// border, 8 dp corners; its bottom sits 21 dp above the track; its
  /// centre never closer than 72 dp to a side.
  static const double previewWidthDp = 128;
  static const double previewHeightDp = 72;
  static const double bubbleGapDp = 21;
  static const double bubbleEdgeDp = 72;
  static const double bubbleTimeSp = 14;

  /// Position refresh period while the settled player plays
  /// (`ReelsPage.kt:349-361`).
  static const Duration positionPollInterval = Duration(milliseconds: 250);
}

/// `m:ss`, or `h:mm:ss` from 60 minutes; zero or negative is "0:00"
/// (`ReelsProgressBar.kt:175-187`).
String formatReelsTime(int millis) {
  if (millis <= 0) return '0:00';
  final totalSeconds = millis ~/ 1000;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  if (minutes >= 60) {
    return '${minutes ~/ 60}:${two(minutes % 60)}:${two(seconds)}';
  }
  return '$minutes:${two(seconds)}';
}

/// Seek target for a horizontal position: `clamp(x / width, 0, 1) ×
/// duration`, truncated (`ReelsPage.kt:537-543`,
/// `ReelsProgressBar.kt:112-113`).
int reelsSeekFraction(double fraction, int durationMs) {
  final f = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
  return (f * durationMs).truncate();
}
