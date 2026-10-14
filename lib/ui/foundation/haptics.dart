/// The app's own haptic feedback (Settings > General > Haptics, D50.3):
/// likes, long presses, chip picks and pull to refresh. On Android each
/// call is a `View.performHapticFeedback`, so the system "Touch feedback"
/// setting is respected as well; with the app switch off nothing is sent.
library;

import 'dart:async';

import 'package:flutter/services.dart';

abstract final class StashHaptics {
  /// Mirrors the Haptics preference (set by the app root; tests reset it).
  static bool enabled = true;

  /// A like, a toggle, a refresh.
  static void light() {
    if (enabled) unawaited(HapticFeedback.lightImpact());
  }

  /// A chip or option picked.
  static void selection() {
    if (enabled) unawaited(HapticFeedback.selectionClick());
  }

  /// A long press recognized (a menu or a scrub starts).
  static void longPress() {
    if (enabled) unawaited(HapticFeedback.vibrate());
  }
}
