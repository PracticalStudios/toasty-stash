/// Screen brightness and media volume for the full-screen player's swipes
/// (D67, YouTube with ReVanced Extended): `MainActivity`'s
/// `toasty.stash/levels` channel, no plugin.
///
/// * Brightness is this app window's own (`screenBrightness`), never the
///   system setting; [PlayerLevels.setBrightness] with null gives the
///   screen back to the system value.
/// * Volume is the media (music) stream, set without the system volume
///   panel.
///
/// Every call answers null / does nothing where the channel is missing
/// (tests, platforms without it). Cost: one small platform message per
/// change (a swipe sends at most one per frame).
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform channel of `MainActivity` for brightness and volume.
const String levelsChannelName = 'toasty.stash/levels';

/// Reads and sets the window brightness and the media volume (0..1).
class PlayerLevels {
  const PlayerLevels({this.channel = const MethodChannel(levelsChannelName)});

  final MethodChannel channel;

  /// This window's brightness (the system's while it has none); null when
  /// unknown.
  Future<double?> brightness() => _read('brightness');

  /// Overrides this window's brightness; null restores the system value.
  Future<void> setBrightness(double? value) =>
      _call('setBrightness', <String, Object?>{'value': value});

  /// The media stream's level; null when unknown.
  Future<double?> volume() => _read('volume');

  /// Sets the media stream's level (no system volume panel).
  Future<void> setVolume(double value) =>
      _call('setVolume', <String, Object?>{'value': value});

  Future<double?> _read(String method) async {
    try {
      final num? v = await channel.invokeMethod<num>(method);
      return v?.toDouble().clamp(0.0, 1.0);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> _call(String method, Map<String, Object?> args) async {
    try {
      await channel.invokeMethod<Object?>(method, args);
    } on PlatformException {
      // Not allowed right now (do not disturb, policy): nothing changes.
    } on MissingPluginException {
      // No channel here.
    }
  }
}

/// The app's one [PlayerLevels]; tests override it with a fake.
final Provider<PlayerLevels> playerLevelsProvider = Provider<PlayerLevels>(
  (Ref ref) => const PlayerLevels(),
);

/// The brightness a swipe set this app session (D89.3b, Y6): every
/// fullscreen opens at it until the app starts again. Held in memory only,
/// so a fresh app start goes back to the system brightness.
class PlayerSessionBrightness {
  /// The last brightness a swipe set, null until the first one.
  double? value;
}

/// The app session's [PlayerSessionBrightness] (one holder per app run).
final Provider<PlayerSessionBrightness> playerSessionBrightnessProvider =
    Provider<PlayerSessionBrightness>((Ref ref) => PlayerSessionBrightness());
