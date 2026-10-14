/// Double-tap seek feedback over a reel (D71.9): the player's own D63
/// feedback ([DoubleTapSeekOverlay]) — a compact "+10" / "−10" centred in the
/// tapped third with the accent chevrons, adding up (+20, +30…) while the
/// double taps continue on that side, hidden [doubleTapOverlayHide] after
/// the last one. A change of side starts the count again (the player's
/// rule).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/shell/window_class.dart';
import '../../player/ui/player_seek_feedback.dart';

/// Largest text scale of the feedback: the label must fit the tapped
/// third of a phone at 150 % text, the largest this layer allows (it is
/// also announced).
const double _maxTextScale = 1.5;

/// Where the feedback is asked for; the layer listens.
class ReelsSeekFeedback extends ChangeNotifier {
  Timer? _hide;
  bool _forward = true;
  int _seconds = 0;
  bool _visible = false;

  bool get forward => _forward;
  int get seconds => _seconds;
  bool get visible => _visible;

  /// A double tap seeked [secs] seconds, forward or back.
  void tapped({required bool forward, required int secs}) {
    _hide?.cancel();
    if (_forward != forward || !_visible) _seconds = 0;
    _forward = forward;
    _seconds += secs;
    _visible = true;
    notifyListeners();
    _hide = Timer(doubleTapOverlayHide, clear);
  }

  /// Hides the feedback now (a new reel, the screen hidden).
  void clear() {
    _hide?.cancel();
    if (!_visible) return;
    _visible = false;
    _seconds = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }
}

/// Draws the feedback over the reel; never takes touches. Phones use the
/// player's embedded size, tablets its fullscreen size.
class ReelsSeekFeedbackLayer extends StatelessWidget {
  const ReelsSeekFeedbackLayer({super.key, required this.feedback});

  final ReelsSeekFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final bool large =
        MediaQuery.sizeOf(context).shortestSide >= WindowBreakpoints.medium;
    return IgnorePointer(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _maxTextScale,
        child: ListenableBuilder(
          listenable: feedback,
          builder: (BuildContext context, _) => feedback.visible
              ? DoubleTapSeekOverlay(
                  // One widget per run of taps on a side: a further tap
                  // adds up and replays the chevrons (D63).
                  key: ValueKey<bool>(feedback.forward),
                  forward: feedback.forward,
                  seconds: feedback.seconds,
                  large: large,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
