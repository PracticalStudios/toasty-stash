import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/launch/launch_reveal.dart';
import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../settings/prefs/app_preferences.dart';
import 'connection_routes.dart';

/// Where the app should go once the saved servers are known: with an
/// active server, the tab chosen in Settings > General > Open app on
/// (D50.9, Home by default).
String startDestination(
  ServersState servers, {
  StartTab startTab = StartTab.home,
}) {
  if (servers.servers.isEmpty) return ConnectionRoutes.addServer;
  if (servers.active == null) return ConnectionRoutes.servers;
  return AppRoutes.destinationRoots[startTab.value];
}

/// App start: waits for the saved server list and the app preferences,
/// then routes to first-run setup (no server), the server list (servers but
/// none active), or the shell's start tab (active server).
///
/// D57.7–8: with an active server the app opens at once, with no wait for
/// the server and no "not answering" screen. Pages show what is saved and
/// load quietly once the server answers (the session's quiet retry).
///
/// P2-3 (toasty-themes r2): the saved look arrives with the preferences, a
/// moment after the first frame. Until then the gate paints the splash
/// charcoal ([StashTokens.splashCharcoal], D137) and never the default
/// theme, so no wrong-theme frame is shown; `ChampApp` applies the saved look without a
/// blend on that first switch.
class StartGateScreen extends ConsumerStatefulWidget {
  const StartGateScreen({super.key});

  @override
  ConsumerState<StartGateScreen> createState() => _StartGateScreenState();
}

class _StartGateScreenState extends ConsumerState<StartGateScreen> {
  bool _routed = false;

  void _route(ServersState servers, StartTab startTab) {
    if (_routed) return;
    _routed = true;
    final String destination = startDestination(servers, startTab: startTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Owner 2026-10-18: the first destination appears with no slide
      // (LaunchReveal.hopExtra). Home tells the splash when it is ready
      // (For you); any other first page is ready once it is built.
      context.go(destination, extra: LaunchReveal.hopExtra);
      if (destination != AppRoutes.home) {
        LaunchReveal.readyAfterFrame(destination);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ServersState> servers = ref.watch(serversProvider);
    final AppPreferences prefs = ref.watch(appPreferencesProvider);
    if (servers case AsyncData<ServersState>(:final value) when prefs.loaded) {
      _route(value, prefs.startTab);
    }
    return Scaffold(
      backgroundColor: prefs.loaded ? null : StashTokens.splashCharcoal,
      body: SafeArea(
        child: Center(
          child: Semantics(
            label: AppLocalizations.of(context).connectionStartLoading,
            child: CircularProgressIndicator(
              color: prefs.loaded ? null : StashTokens.splashCream,
            ),
          ),
        ),
      ),
    );
  }
}
