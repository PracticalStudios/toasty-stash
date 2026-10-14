/// The round play / pause indicator the app draws over a playing video
/// (the Feed's inline control, D163: Reels uses the very same one).
///
/// A 52 dp black-60 % circle with a ~31 dp rounded play or pause glyph in
/// the on-media ink; the glyph swaps with a 160 ms fade and scale (both
/// drop to zero under reduced motion). It draws only — who reacts to a tap
/// is the caller's business, so the Feed wraps it in a `StashPressable`
/// and Reels shows it as a flash over the video.
library;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';

/// The visual of the app's play / pause indicator: [playing] picks the
/// glyph (pause while the video plays, play while it is paused).
class MediaPlayPauseIndicator extends StatelessWidget {
  const MediaPlayPauseIndicator({
    super.key,
    required this.playing,
    this.glyphIn,
  });

  /// True while the video plays (the pause glyph), false while it is
  /// paused (the play glyph).
  final bool playing;

  /// When set, the glyph is drawn without the swap and instead fades and
  /// scales in (0.7 to 1) as this animation runs 0 to 1: a flash that shows
  /// the indicator fresh each time (Reels, D163). The Feed leaves it null.
  final Animation<double>? glyphIn;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    const double size = StashTokens.inlinePlayButton;
    final Animation<double>? pop = glyphIn;
    final Widget glyph = Icon(
      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
      key: ValueKey<bool>(playing),
      size: size * 0.6,
      color: p.mediaInk,
    );
    if (pop != null) {
      return DecoratedBox(
        decoration: BoxDecoration(color: p.mediaPill, shape: BoxShape.circle),
        child: SizedBox.square(
          dimension: size,
          child: FadeTransition(
            opacity: pop,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.7, end: 1).animate(pop),
              child: glyph,
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(color: p.mediaPill, shape: BoxShape.circle),
      child: SizedBox.square(
        dimension: size,
        child: AnimatedSwitcher(
          duration: StashMotion.of(context, StashTokens.durMicro),
          switchInCurve: StashTokens.easeSheet,
          switchOutCurve: StashTokens.easeOut,
          transitionBuilder: (Widget child, Animation<double> a) =>
              FadeTransition(
                opacity: a,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.7, end: 1).animate(a),
                  child: child,
                ),
              ),
          child: glyph,
        ),
      ),
    );
  }
}
