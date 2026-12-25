/// Audio interruptions the app reacts to itself (R22, FEATURE-PARITY E7).
///
/// Audio focus is already handled natively: video_player_android builds
/// every ExoPlayer with `handleAudioFocus` on (no `mixWithOthers`), so
/// media3 pauses on a permanent loss (another app plays; no automatic
/// resume), pauses during a transient loss (a call, a navigation prompt)
/// and resumes when it ends, and lowers the volume for a "can duck" loss.
/// The pause reaches [PlayerSnapshot.playing] through video_player's
/// `isPlayingStateUpdate` events. The owner's fork (TV) sets no audio
/// attributes, so it has no focus handling to copy.
///
/// What media3 does not do here is pause when headphones are unplugged
/// (`setHandleAudioBecomingNoisy` is off and the plugin builds the
/// player). `MainActivity` forwards `AudioManager.ACTION_AUDIO_BECOMING_NOISY`
/// as `becomingNoisy` on [audioChannelName]; screens that play audible
/// sound listen to [AudioNoisyEvents.becomingNoisy] and pause.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform channel of `MainActivity` for audio events.
const String audioChannelName = 'toasty.stash/audio';

class AudioNoisyEvents {
  AudioNoisyEvents({this.channel = const MethodChannel(audioChannelName)}) {
    channel.setMethodCallHandler(_onCall);
  }

  final MethodChannel channel;
  final StreamController<void> _noisy = StreamController<void>.broadcast();

  /// Headphones unplugged / Bluetooth audio lost: sound is about to come
  /// out of the speaker.
  Stream<void> get becomingNoisy => _noisy.stream;

  /// Another app is playing, or a call is on: what the app would play now
  /// would be heard over it. False where the platform can't say.
  Future<bool> otherAudioActive() async {
    try {
      final bool? other = await channel
          .invokeMethod<bool>('otherAudioActive')
          // A platform that never answers must not keep the screen away.
          .timeout(const Duration(seconds: 1));
      return other ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<Object?> _onCall(MethodCall call) async {
    if (call.method == 'becomingNoisy' && !_noisy.isClosed) _noisy.add(null);
    return null;
  }

  void dispose() {
    channel.setMethodCallHandler(null);
    unawaited(_noisy.close());
  }
}

/// One listener on the audio channel for the whole app.
final Provider<AudioNoisyEvents> audioNoisyProvider =
    Provider<AudioNoisyEvents>((Ref ref) {
      final AudioNoisyEvents e = AudioNoisyEvents();
      ref.onDispose(e.dispose);
      return e;
    });
