import 'package:flutter/widgets.dart';

import '../../app/theme/tokens.dart';
import 'motion.dart';

/// Swaps [child] for another one with a 150 ms crossfade of the changing
/// part only (D91 P7): the new content is at full strength at once and the
/// old content fades out on top of it, linearly, then is dropped. The old
/// content ignores touches and is hidden from screen readers while it
/// fades. [contentKey] tells a new pane from a rebuild of the same one.
/// Under reduced motion the content changes in one frame.
class StashPaneCrossfade extends StatelessWidget {
  const StashPaneCrossfade({
    super.key,
    required this.contentKey,
    required this.child,
    this.expand = false,
    this.duration = StashTokens.durPaneFade,
  });

  /// Identity of what is shown; a change starts the crossfade.
  final Object contentKey;
  final Widget child;

  /// Fill the space the parent gives (a pane) instead of sizing to the
  /// larger of the old and new content (a list of sections).
  final bool expand;

  /// Length of the fade (150 ms by default; Up next's one list swap is
  /// longer, D213).
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final Widget keyed = KeyedSubtree(
      key: ValueKey<Object>(contentKey),
      child: child,
    );
    if (StashMotion.reduced(context)) return keyed;
    return AnimatedSwitcher(
      duration: duration,
      // The incoming content is opaque from its first frame; only the
      // outgoing one runs down the linear reverse curve.
      switchInCurve: const Threshold(0),
      switchOutCurve: Curves.linear,
      transitionBuilder: (Widget c, Animation<double> a) => AnimatedBuilder(
        animation: a,
        builder: (BuildContext context, Widget? _) {
          final bool leaving = a.status == AnimationStatus.reverse;
          return IgnorePointer(
            ignoring: leaving,
            child: ExcludeSemantics(
              excluding: leaving,
              child: FadeTransition(opacity: a, child: c),
            ),
          );
        },
      ),
      // The new content underneath, the fading old content on top.
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        fit: expand ? StackFit.expand : StackFit.loose,
        alignment: AlignmentDirectional.topStart,
        children: <Widget>[?current, ...previous],
      ),
      child: keyed,
    );
  }
}
