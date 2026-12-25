import 'package:flutter/foundation.dart';

/// Whether any video is open and not failed (playing or paused), over every
/// native player of the app
/// (the player, Feed and Reels share one backend). Multi-address (spec 2.3):
/// a switch to another address of the server never interrupts a healthy
/// stream; it waits until none is left (a failed or closed player does not
/// count; a paused one does, review S3).
///
/// Cost: one int and a listener call per play / pause of a player.
class PlaybackActivity extends ChangeNotifier {
  int _playing = 0;

  bool get anyPlaying => _playing > 0;

  /// A player started ([playing] true) or stopped playing. Each player
  /// reports each change once.
  void report({required bool playing}) {
    final bool before = anyPlaying;
    _playing += playing ? 1 : -1;
    if (_playing < 0) _playing = 0;
    if (anyPlaying != before) notifyListeners();
  }
}

/// The app's one [PlaybackActivity].
final PlaybackActivity playbackActivity = PlaybackActivity();
