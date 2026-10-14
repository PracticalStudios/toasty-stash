/// Player choices YouTube keeps from video to video: autoplay of the next
/// video, the caption look and mute (the user's explicit sound choice,
/// shared with the Feed, D75.2). Autoplay and the caption look are
/// app preferences now (Settings > Playback, D50), so they survive an app
/// restart; mute lasts for the app session.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/prefs/app_preferences.dart';
import '../service/caption_style.dart';

@immutable
class PlayerSessionPrefs {
  const PlayerSessionPrefs({
    this.autoplayNext = true,
    this.captionStyle = const CaptionStyle(),
    this.muted = false,
    this.soundChosen = false,
  });

  /// At the end of a scene the next one plays after the "Up next"
  /// countdown; off = the card waits for a tap.
  final bool autoplayNext;
  final CaptionStyle captionStyle;
  final bool muted;

  /// The user chose the sound with a mute control ([muted] is their
  /// choice; D75.2): the choice holds for every video and Feed card of
  /// the session. Before any choice a video opened to watch plays with
  /// sound and Feed previews stay muted.
  final bool soundChosen;

  /// Feed inline previews play with sound only after the user explicitly
  /// unmuted (D75.2).
  bool get previewsMuted => !soundChosen || muted;

  PlayerSessionPrefs copyWith({
    bool? autoplayNext,
    CaptionStyle? captionStyle,
    bool? muted,
    bool? soundChosen,
  }) => PlayerSessionPrefs(
    autoplayNext: autoplayNext ?? this.autoplayNext,
    captionStyle: captionStyle ?? this.captionStyle,
    muted: muted ?? this.muted,
    soundChosen: soundChosen ?? this.soundChosen,
  );

  @override
  bool operator ==(Object other) =>
      other is PlayerSessionPrefs &&
      other.autoplayNext == autoplayNext &&
      other.captionStyle == captionStyle &&
      other.muted == muted &&
      other.soundChosen == soundChosen;

  @override
  int get hashCode =>
      Object.hash(autoplayNext, captionStyle, muted, soundChosen);
}

/// Stored caption background value (`captionBackground` preference).
int captionBackgroundValue(CaptionBackground b) => switch (b) {
  CaptionBackground.box => 0,
  CaptionBackground.opaque => 1,
  CaptionBackground.none => 2,
};

CaptionBackground _background(int v) => switch (v) {
  1 => CaptionBackground.opaque,
  2 => CaptionBackground.none,
  _ => CaptionBackground.box,
};

class PlayerSessionPrefsNotifier extends Notifier<PlayerSessionPrefs> {
  /// Mute is not stored; kept here across preference changes.
  bool _muted = false;
  bool _chosen = false;

  @override
  PlayerSessionPrefs build() {
    final (bool autoplay, int size, int background) = ref.watch(
      appPreferencesProvider.select(
        (AppPreferences p) =>
            (p.autoplayNext, p.captionSize, p.captionBackground),
      ),
    );
    return PlayerSessionPrefs(
      autoplayNext: autoplay,
      captionStyle: CaptionStyle(
        scale: size / 100,
        background: _background(background),
      ),
      muted: _muted,
      soundChosen: _chosen,
    );
  }

  AppPreferencesController get _prefs =>
      ref.read(appPreferencesProvider.notifier);

  void setAutoplayNext(bool on) {
    state = state.copyWith(autoplayNext: on);
    _prefs.set('autoplayNext', on);
  }

  void setCaptionStyle(CaptionStyle style) {
    state = state.copyWith(captionStyle: style);
    _prefs.set('captionSize', (style.scale * 100).round());
    _prefs.set('captionBackground', captionBackgroundValue(style.background));
  }

  /// The user muted or unmuted with a mute control (player or Feed):
  /// their choice for the rest of the session (D75.2).
  void setMuted(bool muted) {
    _muted = muted;
    _chosen = true;
    state = state.copyWith(muted: muted, soundChosen: true);
  }
}

final NotifierProvider<PlayerSessionPrefsNotifier, PlayerSessionPrefs>
playerSessionPrefsProvider =
    NotifierProvider<PlayerSessionPrefsNotifier, PlayerSessionPrefs>(
      PlayerSessionPrefsNotifier.new,
    );
