/// Pages of one tab opened from another tab (cross-tab jumps): Reels >
/// Filter > "More filter settings" opens Settings › Feed & Reels, a Home
/// or Feed "See all" opens a Browse list, the player's "More player
/// settings" opens Settings › Playback.
///
/// Such a page is PUSHED onto the stack of the tab shown now (go_router
/// keeps an imperative push of another branch's location inside the
/// active branch: the tab stays selected and the page sits on its stack).
/// So:
/// * Back (system Back, the app's back arrow, the D47 ladder's "pop the
///   tab's stack" step) returns to the page the jump was made from;
/// * the other tab's own stack is untouched (tab history: opening that
///   tab later shows what it showed before the jump);
/// * a `go` is never used for a jump, because it replaces the whole
///   location: no way back, and the user is moved to the other tab.
///
/// A page of a tab cannot sit above a full-screen overlay on the root
/// navigator (the player, the image viewer): go_router would put a second
/// copy of the tab shell above the overlay (two pages with the same key,
/// an assertion) or the page would open under the overlay. Such overlays
/// are closed first, the same as the player and the viewer already do
/// for their own links.
///
/// Cost: one route match (a few string compares) per jump.
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'routes.dart';

/// Branch index (shell order, `AppRoutes.destinationRoots`) of the tab
/// [location] belongs to, or null for a location outside the tabs
/// (`/player/…`, `/servers`, …).
int? branchOfLocation(String location) {
  final List<String> segments = Uri.parse(location).pathSegments;
  if (segments.isEmpty) return null;
  final int i = AppRoutes.destinationRoots.indexOf('/${segments.first}');
  return i < 0 ? null : i;
}

ShellRouteMatch? _shellOf(RouteMatchList cfg) {
  for (final RouteMatchBase m in cfg.matches) {
    if (m is ShellRouteMatch) return m;
  }
  return null;
}

/// The tab shown now: the branch at the bottom of the shell's stack. A
/// page pushed from another tab sits in this stack, so it does not change
/// the tab. Null when no tab is shown (start gate, server pages).
int? activeBranch(GoRouter router) {
  final ShellRouteMatch? shell = _shellOf(
    router.routerDelegate.currentConfiguration,
  );
  if (shell == null || shell.matches.isEmpty) return null;
  return branchOfLocation(shell.matches.first.matchedLocation);
}

/// The tab the top page of the shown tab's stack belongs to when that
/// page was pushed from another tab (a guest page); null otherwise.
int? _guestOnTop(GoRouter router, int? active) {
  final ShellRouteMatch? shell = _shellOf(
    router.routerDelegate.currentConfiguration,
  );
  if (shell == null || shell.matches.isEmpty) return null;
  final RouteMatchBase top = shell.matches.last;
  if (top is! ImperativeRouteMatch) return null;
  final int? branch = branchOfLocation(top.matches.uri.path);
  return branch == active ? null : branch;
}

/// True when [location] is a page drawn inside a tab (the tab's own
/// navigator), not a full-screen overlay on the root navigator (the image
/// viewer's `/home/image/:id`, `/browse/image/:id`, the player).
bool _drawnInTab(GoRouter router, String location) {
  if (branchOfLocation(location) == null) return false;
  final RouteMatchList match = router.configuration.findMatch(
    Uri.parse(location),
  );
  if (match.isError || match.matches.isEmpty) return false;
  final RouteBase route = match.last.route;
  return !(route is GoRoute &&
      route.parentNavigatorKey != null &&
      identical(route.parentNavigatorKey, router.routerDelegate.navigatorKey));
}

/// Closes what covers the tabs on the root navigator (the player, the
/// image viewer, a dialog), so a tab page opened next is seen and the
/// shell is never stacked twice. A docked player is not a route (the
/// mini player stays).
void closeOverlaysAboveTabs(GoRouter router) {
  final ShellRouteMatch? shell = _shellOf(
    router.routerDelegate.currentConfiguration,
  );
  final NavigatorState? root = router.routerDelegate.navigatorKey.currentState;
  if (shell == null || root == null || !root.canPop()) return;
  root.popUntil(
    (Route<dynamic> r) =>
        r.isFirst ||
        (r.settings is Page<Object?> &&
            (r.settings as Page<Object?>).key == shell.pageKey),
  );
}

/// Location of the page on top of the stack now (an imperative push or the
/// current configuration). Path + query: `extra` is ignored (nothing
/// pushes with `extra` today). While a full-screen overlay (the player)
/// covers the tabs this is the overlay: close it first
/// ([closeOverlaysAboveTabs]) to get the tab's own top page.
String topLocation(GoRouter router) {
  final RouteMatchList cfg = router.routerDelegate.currentConfiguration;
  final RouteMatchBase last = cfg.last;
  if (last is ImperativeRouteMatch) return last.matches.uri.toString();
  return cfg.uri.toString();
}

/// Opens [location] on top of the tab shown now, so Back returns here
/// (see the library comment). Used for every forward push of a tab page,
/// cross-tab or not ([NavIntents.push]).
void openTabPage(GoRouter router, String location) {
  // Overlays first, so the top page compared below is the tab's own (the
  // player on top would hide a section under it).
  if (_drawnInTab(router, location)) closeOverlaysAboveTabs(router);
  // Already on top: nothing to do (a second copy would claim the same
  // restoration bucket and throw).
  if (location == topLocation(router)) return;
  router.push(location);
}

/// Shows [location] in place of the page on top: a two-pane screen's
/// selection (Settings sections on a tablet, the kind of a Browse list).
/// * In its own tab: a `go`, as before (the selection changes, no new
///   history step).
/// * On a page pushed from another tab: the pushed page is swapped
///   ([GoRouter.replace]), so Back still returns to where the jump was
///   made from and the user stays in that tab.
/// * From another tab: pushed ([openTabPage]).
void showTabPageInPlace(GoRouter router, String location) {
  final int? target = branchOfLocation(location);
  final int? active = activeBranch(router);
  if (target == null || active == null) {
    router.go(location);
    return;
  }
  // Overlays first (see [openTabPage]); then the top page is the tab's own.
  if (_drawnInTab(router, location)) closeOverlaysAboveTabs(router);
  final int? guest = _guestOnTop(router, active);
  if (location == topLocation(router)) return;
  if (guest == target) {
    router.replace(location);
  } else if (target == active && guest == null) {
    router.go(location);
  } else {
    openTabPage(router, location);
  }
}

/// True when [context] is on a page shown in a tab other than the tab
/// rooted at [tabRoot] (`AppRoutes.settings`, …): a page of that tab
/// opened from another tab, pushed onto that tab's stack. Such a page
/// shows a back arrow even where its own tab has none (Settings on a
/// tablet).
bool isGuestPage(BuildContext context, String tabRoot) {
  final int branch = AppRoutes.destinationRoots.indexOf(tabRoot);
  final StatefulNavigationShellState? shell = StatefulNavigationShell.maybeOf(
    context,
  );
  final NavigatorState? nav = Navigator.maybeOf(context);
  if (branch < 0 || shell == null || nav == null) return false;
  final List<StatefulShellBranch> branches = shell.widget.route.branches;
  if (branch >= branches.length) return false;
  return !identical(branches[branch].navigatorKey.currentState, nav);
}
