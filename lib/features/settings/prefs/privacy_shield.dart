import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import 'app_preferences.dart';
import 'screen_security.dart';

/// Covers the app with an opaque screen when it is truly leaving the
/// foreground, so the app-switcher snapshot shows no library content
/// (SECURITY-PRIVACY §7, "Hide in app switcher", default on).
///
/// On Android 13+ the platform hides the snapshot itself
/// (`setRecentsScreenshotEnabled`, [recentsScreenshotNativeProvider]) and
/// no cover is drawn. Without it (older Android, tests, desktop) the cover
/// is drawn only for [AppLifecycleState.hidden] and
/// [AppLifecycleState.paused]: `inactive`, which a system popup such as the
/// low-battery warning or the notification shade causes, must not blank the
/// app behind the popup.
///
/// Place it around the router output (e.g. `MaterialApp.router(builder:)`).
class PrivacyShield extends ConsumerStatefulWidget {
  const PrivacyShield({super.key, required this.child});

  final Widget child;

  static const Key coverKey = ValueKey<String>('privacy-shield-cover');

  @override
  ConsumerState<PrivacyShield> createState() => _PrivacyShieldState();
}

class _PrivacyShieldState extends ConsumerState<PrivacyShield>
    with WidgetsBindingObserver {
  bool _backgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `inactive` is not "away": a system popup or the notification shade
    // causes it while the app is still visible, and must not be covered.
    final bool away =
        state == AppLifecycleState.hidden || state == AppLifecycleState.paused;
    if (away != _backgrounded) setState(() => _backgrounded = away);
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = ref.watch(blurInAppSwitcherProvider);
    final bool native = ref.watch(recentsScreenshotNativeProvider);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        if (enabled && !native && _backgrounded)
          ColoredBox(
            key: PrivacyShield.coverKey,
            color: StashPalette.of(context).wall,
            child: Center(
              child: Icon(
                Icons.lock_outline,
                size: StashTokens.iconState,
                color: StashPalette.of(context).textMuted,
              ),
            ),
          ),
      ],
    );
  }
}
