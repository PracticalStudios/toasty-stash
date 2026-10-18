import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/browse/browse_root_screen.dart';
import '../../features/browse/browse_routes.dart';
import '../../features/browse/model/browse_kind.dart';
import '../../features/feed/feed_root_screen.dart';
import '../../features/feed/feed_routes.dart';
import '../../features/home/home_root_screen.dart';
import '../../features/home/home_routes.dart';
import '../../features/image/ui/image_viewer_route.dart';
import '../../features/reels/reels_root_screen.dart';
import '../../features/search/search_routes.dart';
import '../../features/reels/ui/reels_routes.dart';
import '../../features/player/ui/player_route.dart';
import '../../features/settings/settings_root_screen.dart';
import '../../features/settings/settings_routes.dart';
import '../launch/launch_reveal.dart';
import '../shell/adaptive_shell.dart';
import 'routes.dart';
import 'push_transition.dart';

/// Extra routes contributed by feature packets, keyed by destination index
/// (0 Home … 4 Settings). Each list is appended under that branch so pushed
/// screens live inside the destination's own stack (D2).
typedef BranchRoutes = Map<int, List<RouteBase>>;

/// Branch index of the Home destination.
const int homeBranchIndex = 0;

/// Branch index of the Reels destination.
const int reelsBranchIndex = 1;

/// Branch index of the Feed destination.
const int feedBranchIndex = 2;

/// Branch index of the Browse destination.
const int browseBranchIndex = 3;

/// Branch index of the Settings destination.
const int settingsBranchIndex = 4;

/// Builds the app router: one [StatefulShellRoute.indexedStack] with exactly
/// five branches, each with its own navigator (ADR-03). The root and every
/// branch carry restoration ids so stacks survive process death.
GoRouter buildAppRouter({
  String initialLocation = AppRoutes.home,
  BranchRoutes extraRoutes = const <int, List<RouteBase>>{},
  List<RouteBase> overlayRoutes = const <RouteBase>[],
  GlobalKey<NavigatorState>? rootNavigatorKey,
}) {
  final List<Widget Function()> roots = <Widget Function()>[
    () => const HomeRootScreen(),
    () => const ReelsRootScreen(),
    () => const FeedRootScreen(),
    () => const BrowseRootScreen(),
    () => const SettingsRootScreen(),
  ];

  final GlobalKey<NavigatorState> rootKey =
      rootNavigatorKey ?? GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    restorationScopeId: 'router',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        restorationScopeId: 'shell',
        // The shell's page needs a fixed restoration id. With `builder:`
        // go_router makes the page itself and uses its page key as the id,
        // and a shell route's page key is the route object's hash code — a
        // new number every time the router is built. After a real process
        // restart (new router) the shell's restoration data was then
        // filed under an id nobody claims, so the location came back but
        // no state inside any tab did.
        pageBuilder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => StashPushPage<void>(
              context: context,
              key: state.pageKey,
              restorationId: 'shell-page',
              // Owner 2026-10-18: no slide from the start gate.
              instant: LaunchReveal.isHop(state.extra),
              child: AdaptiveShell(navigationShell: navigationShell),
            ),
        branches: <StatefulShellBranch>[
          for (int i = 0; i < AppRoutes.destinationRoots.length; i++)
            StatefulShellBranch(
              // Stable per destination (D132.1): positional ids would file
              // one tab's stack under another's after a reorder.
              restorationScopeId:
                  'branch-${AppRoutes.destinationRoots[i].replaceFirst('/', '')}',
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.destinationRoots[i],
                  pageBuilder: (BuildContext context, GoRouterState state) =>
                      StashPushPage<void>(
                        context: context,
                        key: state.pageKey,
                        name: state.name ?? state.path,
                        arguments: <String, String>{
                          ...state.pathParameters,
                          ...state.uri.queryParameters,
                        },
                        restorationId: state.pageKey.value,
                        child: roots[i](),
                      ),
                  routes: <RouteBase>[
                    ...extraRoutes[i] ?? const <RouteBase>[],
                    // Pages opened from Home rows (P4.1): /home/<kind>/:id,
                    // and /home/image/:id as the image viewer overlay
                    // (NAV-BUG-04).
                    if (i == homeBranchIndex) ...<RouteBase>[
                      ...homeRoutes(),
                      imageViewerOverlayRoute(rootKey),
                    ],
                    // Search in the stack it was opened from, so a result's
                    // page opens above it and back returns to the results
                    // (NAV-BUG-10): /home/search, /browse/search.
                    if (i == homeBranchIndex) searchRoute(SearchOrigin.home),
                    if (i == browseBranchIndex)
                      searchRoute(SearchOrigin.browse),
                    // Browse lists and entity details (P2.1): /browse/grid/:kind,
                    // /browse/<kind>/:id.
                    if (i == browseBranchIndex) ..._browseRoutes(rootKey),
                    // Pages opened from the Reels info overlay (P4.4b):
                    // /reels/<performer|studio|tag>/:id.
                    if (i == reelsBranchIndex) ...reelsRoutes(),
                    // Pages a Feed card links to (P4.3):
                    // /feed/<scene|gallery|performer|studio|tag>/:id.
                    if (i == feedBranchIndex) ...feedRoutes(),
                    // Settings categories (P5.1): /settings/:section.
                    if (i == settingsBranchIndex) ...settingsRoutes(),
                  ],
                ),
              ],
            ),
        ],
      ),
      // Player overlay (P2.3 placeholder): /player/scene/:id?t=<seconds>,
      // above the active destination stack.
      scenePlayerRoute(),
      // Old search locations (/search?from=home|browse, restored or
      // linked) lead to the search page in that stack.
      legacySearchRoute(),
      ...overlayRoutes,
    ],
  );
}

/// Browse sub-routes, with `/browse/image/<id>` as the full-screen image
/// viewer overlay on the root navigator (no bar or rail), the same as a
/// tap on an image in a list (P3.1 follow-up).
List<RouteBase> _browseRoutes(GlobalKey<NavigatorState> rootKey) {
  final String imagePath = '${BrowseKind.image.segment}/:id';
  return <RouteBase>[
    for (final RouteBase r in browseRoutes())
      if (!(r is GoRoute && r.path == imagePath)) r,
    imageViewerOverlayRoute(rootKey),
  ];
}
