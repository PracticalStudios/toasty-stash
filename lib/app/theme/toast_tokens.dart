import 'package:flutter/widgets.dart';

/// Tokens for the raised confirmation toast (D162, owner answers D165.2
/// and D166.1; approved drawing `mockups/decisions/animated-toasts.html` Q1 A
/// "Raised companion").
///
/// The toast itself takes its colors from the live theme through
/// `StashPalette` (raised surface, theme text, theme accent), so only the
/// fixed brand artwork and the motion numbers live here. There is no
/// plain or white look (D177).
abstract final class StashToastTokens {
  // ------------------------------------------------------------------
  // Geometry — the mockup's `.banner` grid and its `.art` badge.
  // ------------------------------------------------------------------

  /// Badge box on the raised toast (mockup `.banner .art` 40×40).
  static const double sliceSize = 40;

  /// Badge plate corners (mockup `.art` radius 12).
  static const double slicePlateRadius = 12;

  /// Shadow under the raised toast (mockup `.banner` `0 5px 14px #0003`).
  static const Color raisedShadow = Color(0x33000000);

  /// Raised toast shadow blur (mockup 14 px).
  static const double raisedShadowBlur = 14;

  /// Raised toast shadow drop (mockup 5 px).
  static const double raisedShadowDy = 5;

  /// Hairline around the raised toast, so its edge reads on a light
  /// theme where the shadow alone is faint (mockup `border: 1px`).
  static const double raisedBorder = 1;

  /// Gap between the badge and the words (mockup `.banner` gap 7).
  static const double badgeGap = 7;

  /// Raised toast padding (mockup `.banner` 8/6/8/10).
  static const EdgeInsetsGeometry raisedPadding =
      EdgeInsetsDirectional.fromSTEB(10, 8, 6, 8);

  /// Bottom of [raisedPadding] (mockup 8).
  static const double raisedPaddingBottom = 8;

  /// Raised toast padding when it has an action: the bottom padding is
  /// taken by the lower part of the action's 48 dp touch target, which
  /// keeps the toast near the drawn height (mockup `.banner` with
  /// `.action`).
  static const EdgeInsetsGeometry raisedPaddingWithAction =
      EdgeInsetsDirectional.fromSTEB(10, 8, 6, 0);

  /// Line height of the message and the action (mockup `.words`
  /// `line-height:1.4`).
  static const double wordsLineHeight = 1.4;

  /// The action's touch target, both ways (Material minimum, 48 dp). The
  /// word sits near its top-start corner instead of its centre, so it
  /// lines up with the message's start, at the drawn spot below it.
  static const double actionTarget = 48;

  /// Space from the message down to the action word, as drawn: the
  /// mockup's `.action` sits 1 px under the message in a 36 px box with
  /// the word centred in it, which puts the word about 9 px below. Here
  /// the word sits at the top of its 48 dp target at that same spot.
  static const double actionGap = 9;

  /// Extra touch area after the action word, so a short word ("View",
  /// "Undo") still gets a comfortable target to its end.
  static const double actionEndPad = 8;

  // ------------------------------------------------------------------
  // The pop (mockup `@keyframes pop`, `--duration` 1.2 s). One shot:
  // the slice rises, tilts, settles and rests. Nothing repeats.
  // ------------------------------------------------------------------

  /// One pop of the slice, then rest.
  static const Duration durSlicePop = Duration(milliseconds: 1200);

  /// Lift at the peak of the pop (mockup `pop` 24% keyframe, −7 px).
  static const double popLift = 7;

  /// Tilt at the peak of the pop (mockup `pop` 24% keyframe, −7°).
  static const double popTilt = 0.1221730476396039;

  /// Settle just past the peak (mockup `pop` 48% keyframe, +1 px).
  static const double popSettleLift = 1;

  /// Settle just past the peak (mockup `pop` 48% keyframe, +3°).
  static const double popSettleTilt = 0.05235987755982988;

  /// Curve of each stretch of the pop. CSS applies `animation: pop …
  /// ease-out` between every pair of keyframes, not across the whole
  /// animation, so the rise, the settle and the return each ease out.
  static const Curve popCurve = Curves.easeOut;

  /// Keyframe stops of the pop as fractions of [durSlicePop] (mockup
  /// `pop` 24% / 48% / 70%): the peak at 288 ms, the settle at 576 ms,
  /// at rest from 840 ms.
  static const double popPeakAt = 0.24;

  /// See [popPeakAt].
  static const double popSettleAt = 0.48;

  /// See [popPeakAt].
  static const double popRestAt = 0.70;

  // ------------------------------------------------------------------
  // Dismiss by swipe (D166.1 Q3 B, "swipe only"): a flick left, right,
  // up or down clears the toast at any time. There is no close button.
  // ------------------------------------------------------------------

  /// Drag distance that dismisses on its own, from the press point. Any
  /// axis counts, so a diagonal flick works.
  static const double swipeDismiss = 56;

  /// Flick speed that dismisses without reaching [swipeDismiss], so a
  /// quick short swipe works on a shallow toast.
  static const double swipeFling = 700;

  /// How far into a drag the surface starts to fade and lift, so a
  /// released drag that missed the threshold animates back instead of
  /// vanishing.
  static const double swipeFadeFrom = 0.35;

  // ------------------------------------------------------------------
  // Face-slice brand ink (mockup `FACE`, the same slice as in
  // `branding/`). Fixed in every theme: it is artwork, not a role.
  // ------------------------------------------------------------------

  /// Bread crust.
  static const Color sliceCrust = Color(0xFF8A5A2B);

  /// Toasted centre.
  static const Color sliceCrumb = Color(0xFFF0C778);

  /// Eyes and smile.
  static const Color sliceFace = Color(0xFF3A2A1E);
}
