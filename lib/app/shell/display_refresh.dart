/// Highest display refresh rate (D36.7): on Android the app asks for the
/// display mode with the highest refresh rate at the current resolution
/// (`MainActivity.kt` does it when the activity starts; this asks again
/// once the app's shell is up, and reports what was chosen). Elsewhere,
/// and on older engines without the channel, it does nothing.
///
/// Cost: one platform call per app start.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The mode the platform chose.
@immutable
class DisplayRefreshMode {
  const DisplayRefreshMode(this.modeId, this.refreshRate);

  final int modeId;

  /// Frames per second (for example 120).
  final double refreshRate;
}

class DisplayRefresh {
  const DisplayRefresh({
    this.channel = defaultChannel,
    this.isAndroid = _isAndroid,
  });

  static const MethodChannel defaultChannel = MethodChannel(
    'toasty.stash/display',
  );

  static bool _isAndroid() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final MethodChannel channel;

  /// Whether the platform call applies (Android only).
  final bool Function() isAndroid;

  /// Asks for the highest refresh rate; the chosen mode, or null when
  /// there is no choice, the platform has no such call, or it failed.
  Future<DisplayRefreshMode?> requestHighest() async {
    if (!isAndroid()) return null;
    try {
      final Map<Object?, Object?>? r = await channel
          .invokeMapMethod<Object?, Object?>('requestHighRefreshRate');
      final Object? id = r?['modeId'];
      final Object? rate = r?['refreshRate'];
      if (id is! int || rate is! num) return null;
      return DisplayRefreshMode(id, rate.toDouble());
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
