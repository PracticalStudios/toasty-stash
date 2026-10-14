import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/ui.dart' show StashHaptics;
import 'app_preferences.dart';
import 'screen_security.dart';

/// Applies app preferences that act outside any one screen (D50): the
/// Haptics switch ([StashHaptics.enabled]), Block screenshots
/// (`FLAG_SECURE` through [screenSecurityProvider]) and, on Android 13+,
/// "Hide in app switcher" (`setRecentsScreenshotEnabled`, the applied
/// answer recorded in [recentsScreenshotNativeProvider]). Place it once
/// near the app root.
class PreferenceEffects extends ConsumerStatefulWidget {
  const PreferenceEffects({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PreferenceEffects> createState() => _PreferenceEffectsState();
}

class _PreferenceEffectsState extends ConsumerState<PreferenceEffects> {
  /// Last value sent to the window; the flag starts off.
  bool _secure = false;

  /// Last "Hide in app switcher" value sent; null before the first send so
  /// the stored setting is applied at start.
  bool? _hideInSwitcher;

  @override
  Widget build(BuildContext context) {
    StashHaptics.enabled = ref.watch(hapticsProvider);
    final bool secure = ref.watch(blockScreenshotsProvider);
    if (secure != _secure) {
      _secure = secure;
      ref.read(screenSecurityProvider).setSecure(secure);
    }
    // Android 13+ hides the app-switcher snapshot natively, so the shield
    // need not cover the app (a system popup would otherwise blank it).
    final bool hide = ref.watch(blurInAppSwitcherProvider);
    if (hide != _hideInSwitcher) {
      _hideInSwitcher = hide;
      final RecentsScreenshotNativeController native = ref.read(
        recentsScreenshotNativeProvider.notifier,
      );
      ref.read(screenSecurityProvider).setRecentsScreenshot(hide).then((
        bool applied,
      ) {
        if (mounted) native.set(applied);
      });
    }
    return widget.child;
  }
}
