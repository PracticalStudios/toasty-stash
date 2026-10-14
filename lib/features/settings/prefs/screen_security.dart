/// Settings > Privacy & security > Block screenshots (SECURITY-PRIVACY §7,
/// D50.6): sets `FLAG_SECURE` on the app window over the app's own
/// `toasty.stash/window` channel (MainActivity; no plugin, D32).
/// Screenshots and screen recording then show a black screen, and the
/// app-switcher snapshot is blank too.
///
/// The same channel hides the app-switcher snapshot for "Hide in app
/// switcher" on Android 13+ through `Activity.setRecentsScreenshotEnabled`,
/// so [PrivacyShield] need not cover the app (which used to blank it behind
/// system popups). The answer is kept in
/// [recentsScreenshotNativeProvider].
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging.dart';

class ScreenSecurity {
  const ScreenSecurity({
    this.channel = const MethodChannel('toasty.stash/window'),
  });

  final MethodChannel channel;

  /// Turns `FLAG_SECURE` on or off. Unknown platforms (tests, desktop)
  /// ignore it.
  Future<void> setSecure(bool secure) async {
    try {
      await channel.invokeMethod<void>('setSecure', <String, Object?>{
        'secure': secure,
      });
    } on MissingPluginException {
      // Not Android.
    } on PlatformException catch (e) {
      logger.warn('Block screenshots could not be set: ${e.code}');
    }
  }

  /// Hides (`hide` true) or shows the app-switcher snapshot through
  /// `Activity.setRecentsScreenshotEnabled` (Android 13+). Answers whether
  /// the platform applied it; older platforms (and tests, desktop) answer
  /// false and [PrivacyShield] draws its own cover instead.
  Future<bool> setRecentsScreenshot(bool hide) async {
    try {
      final bool? applied = await channel.invokeMethod<bool>(
        'setRecentsScreenshot',
        <String, Object?>{'hide': hide},
      );
      return applied ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      logger.warn('Hide in app switcher could not be set: ${e.code}');
      return false;
    }
  }
}

/// The window channel; tests override it.
final Provider<ScreenSecurity> screenSecurityProvider =
    Provider<ScreenSecurity>((Ref ref) => const ScreenSecurity());

/// Whether hiding the app-switcher snapshot is handled natively (Android
/// 13+). When true [PrivacyShield] never draws its own cover; when false
/// (older Android, tests, desktop) it draws the cover on `hidden`/`paused`.
/// Set from the result of [ScreenSecurity.setRecentsScreenshot].
class RecentsScreenshotNativeController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool applied) {
    if (state != applied) state = applied;
  }
}

final NotifierProvider<RecentsScreenshotNativeController, bool>
recentsScreenshotNativeProvider =
    NotifierProvider<RecentsScreenshotNativeController, bool>(
      RecentsScreenshotNativeController.new,
    );
