import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/media/session_images.dart';
import '../features/connection/connection_routes.dart';
import '../features/player/service/player_providers.dart'
    show mediaRelayWarmUp;
import '../features/settings/prefs/app_preferences.dart';
import '../features/settings/prefs/preference_effects.dart';
import '../features/settings/prefs/privacy_shield.dart';
import '../l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'session/image_providers.dart';
import 'theme/accent_controller.dart';
import 'theme/app_theme.dart';
import 'theme/theme_scrub.dart';
import '../ui/foundation/defer_load_scroll.dart';

/// The app router, provided so tests and features can override/extend it.
///
/// Start-route gate (P1.4): the app opens on the connection start route,
/// which sends the user to first-run "Add server" when no server is saved
/// and to the shell otherwise. Connection screens are top-level routes
/// outside the five-destination shell.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final GoRouter router = buildAppRouter(
    initialLocation: ConnectionRoutes.start,
    overlayRoutes: connectionRoutes(),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Root widget: theme from the live accent, localized strings, restorable
/// router (INFORMATION-ARCHITECTURE §1 AppRoot).
class ChampApp extends ConsumerStatefulWidget {
  const ChampApp({super.key});

  @override
  ConsumerState<ChampApp> createState() => _ChampAppState();
}

class _ChampAppState extends ConsumerState<ChampApp> {
  /// False while the saved look has not been painted yet (r2 P2-3).
  bool _savedThemeApplied = false;
  bool _savedThemeApplyScheduled = false;

  @override
  Widget build(BuildContext context) {
    // The media relay starts with the session, not on the first play
    // (watch-start F10; on only where main.dart turns it on).
    ref.listen<void>(mediaRelayWarmUp, (_, _) {});
    // Loads saved app preferences (accent etc.) at start, not only when
    // Settings is first opened.
    final bool prefsLoaded = ref.watch(
      appPreferencesProvider.select((AppPreferences p) => p.loaded),
    );
    final ThemeData theme = ref.watch(themeProvider);
    final GoRouter router = ref.watch(appRouterProvider);
    // r2 P2-3: until the saved look has been painted once, the theme must
    // change in a single frame. Otherwise the first destination frame after
    // the start gate blends from the default look (Toasty) into the saved
    // one, which is a visible cream-to-dark flash on a light phone.
    final bool skipStartupBlend = !prefsLoaded || !_savedThemeApplied;
    if (prefsLoaded && !_savedThemeApplied && !_savedThemeApplyScheduled) {
      _savedThemeApplyScheduled = true;
      // Restore the 200 ms blend only after this frame has been painted.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _savedThemeApplyScheduled = false;
        if (mounted && !_savedThemeApplied) {
          setState(() => _savedThemeApplied = true);
        }
      });
    }
    return ValueListenableBuilder<bool>(
      valueListenable: themeSliderDragging,
      builder: (BuildContext context, bool dragging, Widget? _) =>
          _app(theme, router, dragging || skipStartupBlend),
    );
  }

  Widget _app(ThemeData theme, GoRouter router, bool dragging) {
    return MaterialApp.router(
      // ux-motion r1 P2-9: a theme slider's drag applies each step at
      // once; other theme changes keep the default 200 ms lerp. The switch
      // from the default to the saved look (preferences loading) is also
      // instant, so cold start never fades from a wrong look (r2 P2-3).
      themeAnimationDuration: dragging
          ? Duration.zero
          : kThemeAnimationDuration,
      builder: (BuildContext c, Widget? child) => StashSystemBars(
        child: PreferenceEffects(
          child: PrivacyShield(child: _LoadSpeedScope(child: child!)),
        ),
      ),
      onGenerateTitle: (BuildContext c) => AppLocalizations.of(c).appTitle,
      restorationScopeId: 'app',
      scrollBehavior: const StashScrollBehavior(),
      theme: theme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      localizationsDelegates: const <LocalizationsDelegate<Object>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

/// Lists keep loading pictures through a normal scroll while the session's
/// picture link is fast ([DeferLoadSpeed], thumbnail-speed fix 4). Reads
/// the loader only when a list asks and only if it exists already, so the
/// first frame creates no session provider (startup budget).
class _LoadSpeedScope extends ConsumerStatefulWidget {
  const _LoadSpeedScope({required this.child});

  final Widget child;

  @override
  ConsumerState<_LoadSpeedScope> createState() => _LoadSpeedScopeState();
}

class _LoadSpeedScopeState extends ConsumerState<_LoadSpeedScope> {
  double _screensPerSecond() {
    if (!mounted || !ref.exists(sessionImageLoaderProvider)) return 1;
    final SessionImageLoader? loader = ref.read(sessionImageLoaderProvider);
    return loader?.scrollLoadScreensPerSecond() ?? 1;
  }

  @override
  Widget build(BuildContext context) => DeferLoadSpeed(
    screensPerSecond: _screensPerSecond,
    child: widget.child,
  );
}
