/// Sizes, durations and thresholds of the player's YouTube-parity features
/// (owner finding O-F10). Shared app tokens stay in `StashTokens`; these
/// are used by the player alone.
library;

import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';

abstract final class PlayerTokens {
  // ------------------------------------------------------------ gestures

  /// Press-and-hold playback speed (YouTube: 2x while held).
  static const double holdSpeed = 2;

  /// A vertical swipe counts past this distance ...
  static const double swipeDistance = 56;

  /// ... or this fling speed (logical px per second).
  static const double swipeVelocity = 700;

  /// A swipe is vertical when |dy| is this many times |dx| or more.
  static const double swipeVerticalRatio = 1.2;

  /// The video follows a vertical swipe by this share of the finger
  /// travel, up to [swipeFollowMax].
  static const double swipeFollow = 0.3;
  static const double swipeFollowMax = 48;

  // ----------------------------------------------------------------- zoom

  /// Largest zoom, as a multiple of the "fill" zoom.
  static const double zoomMaxFactor = 3;

  /// A pinch that ends within this share of "fill" snaps to it.
  static const double zoomSnapTolerance = 0.08;

  /// Snap animation after a pinch (MOTION-SPEC micro motion, sheet curve).
  static const Duration zoomSettle = Duration(milliseconds: 220);

  /// How long the zoom / mute / speed indicator stays.
  static const Duration flashDwell = Duration(milliseconds: 900);

  // -------------------------------------------------------------- up next

  /// D213 Q1 D: the one Up next swap after a move (old rows cross-fade
  /// into the re-ranked ones, ~0.25 s).
  static const Duration upNextSwap = Duration(milliseconds: 250);

  // --------------------------------------------------------------- badges

  /// Long-press 2x badge: in 180 ms spring, out 140 ms (MOTION-SPEC §4).
  static const Duration badgeIn = Duration(milliseconds: 180);
  static const Duration badgeOut = Duration(milliseconds: 140);

  /// Badges sit this far below the top safe area.
  static const double badgeTop = 56;

  // ------------------------------------------------------------- controls

  /// Controls fade and rise (MOTION-SPEC §4 Player: fade + 6 px rise).
  /// D167 / D168.2: the quick fade the watch page shares with the Feed
  /// ([StashTokens.durControlsFade], ~100 ms; was 200 ms).
  static const Duration controlsFade = StashTokens.durControlsFade;
  static const double controlsRise = 6;

  /// Transport sizes measured against YouTube (D58.7 / D60.2, round3
  /// legend): play / pause a 56 dp glyph in a 72 dp circle; previous /
  /// next 40 dp glyphs in 56 dp circles. The same on the embedded video
  /// and in fullscreen (was 40 in 60–64 and 32–36 in 48–56, R52.5).
  static const double playButton = 72;
  static const double playButtonWide = 72;
  static const double playGlyph = 56;
  static const double transportButton = 56;
  static const double transportGlyph = 40;
  static const double transportGlyphWide = 40;

  /// The transport circles are subtle: black at this alpha over the dim
  /// (round3 legend: rgba(0,0,0,.35)).
  static const double transportCircleAlpha = 0.35;

  /// The controls dim: one light, even black wash over the whole video
  /// (YouTube, D52.5), no top / bottom vignette. Text on it keeps its
  /// shadow.
  static const double controlsDim = 0.4;

  /// Seek bar thumb (D52.6): a round accent dot on the bar, larger while
  /// dragging (YouTube).
  static const double seekThumb = 12;
  static const double seekThumbDragging = 18;

  /// Autoplay switch in the top bar.
  static const Size autoplayTrack = Size(36, 20);
  static const double autoplayThumb = 16;

  // --------------------------------------------------------------- resume

  /// Resume prompt card (O-F35; player mockup `.resume .card`): at most
  /// this wide, over the bottom of the video.
  static const double resumeCardWidth = 400;

  /// Height of the card's watched-share bar (mockup `.bar2`).
  static const double resumeBarHeight = 3;

  /// Card enter: fade plus a small rise, like the controls.
  static const double resumeRise = 12;

  // ------------------------------------------------------------- chapters

  static const double chapterThumbWidth = 96;

  // ----------------------------------------------------------------- speed

  static const double speedMin = 0.25;
  static const double speedMax = 2;
  static const double speedStep = 0.05;

  // ------------------------------------------------------------ surround

  /// The interface around the video (D43, player mockup "Proposed
  /// blend"): action pills under the video, Up next rows, the tablet side
  /// panel. The video itself has square corners in every layout
  /// (D58.5); only thumbnails keep their rounding.
  ///
  /// Pills are YouTube-sized (D52.7): 32 dp tall, 12 dp side padding,
  /// 18 dp glyphs; the touch target stays 48 dp through padding.
  static const double pillHeight = 32;
  static const double pillPadding = 12;
  static const double pillGlyph = 18;

  /// The tablet landscape Up next column: one column of the same big
  /// cards as under the video (D71.1).
  static const double sidePanelWidth = 360;
  static const double surroundGap = 24;
  static const double avatarSize = 32;

  /// Fullscreen side sheets (Up next, chapters, details) on wide windows.
  static const double sideSheetWidth = 400;

  /// D180 / D91.2: the watch page ↔ full screen morph. The video's box
  /// grows from its place on the page to the window (and back) in this
  /// time: between the D168 quick fades and the D158 dock release (350 ms),
  /// like the 240 ms state changes plus a little for the longer travel.
  static const Duration fullscreenMorph = Duration(milliseconds: 280);

  /// Its curve: Material 3 emphasized decelerate (fast start, a soft
  /// landing), the same curve both ways, so the box always lands slowly.
  static const Cubic fullscreenMorphCurve = Cubic(0.05, 0.7, 0.1, 1);

  /// The page around the video (title, pills, Up next, the side panel)
  /// is gone by this share of the way to full screen, and comes back over
  /// the last part of the way back.
  static const double fullscreenChromeShare = 0.6;

  /// D173 Q1 A: the watch page's one seek bar at rest (controls hidden)
  /// is a rail this thick inside the video's bottom edge; with the
  /// controls shown or while dragging it is [StashTokens.seekTrack] (4 dp,
  /// Q2 A). Was the separate thin line (mockup `.thinbar`).
  static const double seekRestTrack = 2;

  /// The embedded seek bar's touch zone along the video's bottom edge
  /// (D173 Q3 A): a drag that starts in it scrubs, even with the controls
  /// hidden; its rail sits on the edge.
  static const double inlineBarHeight = 24;

  /// The same touch zone while the controls are hidden (nothing else sits
  /// over the video's bottom edge then): a full Material touch target,
  /// growing upward from the rail on the edge. Drawing is unchanged.
  static const double inlineBarTouchHeight = 48;

  /// Captions rise above the controls: embedded video, fullscreen.
  static const double captionLiftInline = 56;
  static const double captionLiftFullscreen = 120;

  // -------------------------------------------------------------- captions

  /// Caption text sizes offered (share of the default size).
  static const List<double> captionScales = <double>[0.5, 0.75, 1, 1.5, 2];

  /// Captions rise above the controls panel by at least this much while
  /// the controls are shown (scaled with the text size).
  static const double captionControlsLift = 150;
}
