import 'package:flutter/scheduler.dart';

import '../model/browse_item.dart';
import '../state/browse_controller.dart';

/// A sort or direction change keeps the old cards on screen until the new
/// order arrives (D177), then swaps it in. The swapped-in cards would start
/// from the loading fill; this remembers what each slot showed so a card
/// draws that picture under its own until it paints (crossfade, no blank
/// slot). Lives for [holdFor] (frame time) after the swap; later cards (a
/// scroll) start normally. Kept out of the list state so that file stays
/// under its cap.
class BrowseOrderHold {
  static const Duration holdFor = Duration(milliseconds: 700);

  BrowseListState? _last;
  BrowseListState? _from;
  int _swaps = 0;
  Duration _swappedAt = Duration.zero;
  bool _wasAtTop = true;

  /// The old list's scroll position, called just before the swap sends it
  /// back to the top. A slot at the top shows the cover the same slot
  /// showed; a list that was scrolled has no such match, so it gets no
  /// stand-in (never a picture that was not on screen).
  void leaving({required bool atTop}) => _wasAtTop = atTop;

  /// Called on every build with the current state. A build need not have
  /// seen the held state in between: the last built state is what the
  /// screen showed.
  void note(BrowseListState s) {
    if (s.orderSwaps != _swaps) {
      _swaps = s.orderSwaps;
      final BrowseListState? last = _last;
      _from =
          _wasAtTop &&
              last != null &&
              last.pages != null &&
              last.pages != s.pages
          ? last
          : null;
      _swappedAt = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    }
    _last = s;
  }

  /// Cover URL the card at [index] showed before the swap, if any. The
  /// picture itself is used only when it already painted and is still
  /// decoded ([MediaDecodeMemory.paintedOf] via [MediaImage.standIn]):
  /// nothing is fetched for a stand-in.
  String? urlAt(int index) => itemAt(index)?.imageUrl;

  /// The item the slot at [index] showed before the swap, within the hold
  /// window. A card resolves its cover from it the way the shown card did
  /// (a gallery's picked cover, not its raw one).
  BrowseItem? itemAt(int index) {
    final BrowseListState? from = _from;
    if (from == null) return null;
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    if (now - _swappedAt > holdFor) {
      _from = null;
      return null;
    }
    return from.itemAt(index);
  }

  void dispose() {
    _from = null;
    _last = null;
  }
}
