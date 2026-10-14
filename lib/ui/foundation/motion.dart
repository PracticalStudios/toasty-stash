import 'package:flutter/widgets.dart';

import '../../app/theme/tokens.dart';

/// Reduced-motion aware durations (MOTION-SPEC §5 rule 4: when the platform
/// asks for reduced motion every duration collapses to zero while the end
/// state stays visible).
abstract final class StashMotion {
  /// True when the platform asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero under reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// D167 / D168: the quick fade of the video controls shared by the
  /// watch page and the Feed ([StashTokens.durControlsFade], ~100 ms in
  /// and out). [instant]: no fade at all (D168.3: entering or leaving full
  /// screen hides the controls at once). Reduced motion: zero.
  static Duration controls(BuildContext context, {bool instant = false}) =>
      instant ? Duration.zero : of(context, StashTokens.durControlsFade);
}
