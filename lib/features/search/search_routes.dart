/// Global search routes: search is a page of the Home or Browse stack
/// (`/home/search`, `/browse/search`), so closing it returns to the exact
/// page below and a result's page opens above it (NAV-BUG-10). The stack
/// names where a result's page opens.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/tokens.dart';
import '../home/ui/item_open.dart';
import '../player/ui/player_route.dart' show overlayTransition;
import 'ui/search_screen.dart';

/// Where search was opened from.
enum SearchOrigin {
  home('home', ItemStack.home),
  browse('browse', ItemStack.browse);

  const SearchOrigin(this.wire, this.stack);
  final String wire;

  /// The stack a result's page opens in.
  final ItemStack stack;

  static SearchOrigin fromWire(String? s) => s == browse.wire ? browse : home;
}

abstract final class SearchRoutes {
  /// Old overlay path (before NAV-BUG-10); redirected by
  /// [legacySearchRoute].
  static const String path = '/search';

  /// Sub-route of the Home and Browse destinations.
  static const String segment = 'search';

  /// `/home/search` or `/browse/search`; with [q], `?q=` opens the page
  /// searching those words (Browse's "Search everything for …", D140
  /// Q3 B).
  static String location(SearchOrigin from, {String? q}) {
    final String path = '/${from.wire}/$segment';
    final String words = q?.trim() ?? '';
    return words.isEmpty
        ? path
        : Uri(
            path: path,
            queryParameters: <String, String>{'q': words},
          ).toString();
  }

  /// The words a search location asks for (`?q=`), or null.
  static String? queryOf(GoRouterState state) {
    final String? q = state.uri.queryParameters['q']?.trim();
    return q == null || q.isEmpty ? null : q;
  }
}

/// Search as a page of the stack it was opened from (`/home/search`,
/// `/browse/search`): a result's page is pushed above it in the same stack
/// and back returns to the results with their words and scroll position,
/// as on YouTube (NAV-BUG-10).
GoRoute searchRoute(SearchOrigin origin) => GoRoute(
  path: SearchRoutes.segment,
  pageBuilder: (BuildContext context, GoRouterState state) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        restorationId: 'search-${origin.wire}',
        transitionDuration: StashTokens.durPop,
        reverseTransitionDuration: StashTokens.durState,
        transitionsBuilder: overlayTransition,
        child: SearchScreen(
          origin: origin,
          initialQuery: SearchRoutes.queryOf(state),
        ),
      ),
);

/// `/search?from=home|browse` (the old overlay, restored or linked) →
/// the search page of that stack.
GoRoute legacySearchRoute() => GoRoute(
  path: SearchRoutes.path,
  redirect: (BuildContext context, GoRouterState state) =>
      SearchRoutes.location(
        SearchOrigin.fromWire(state.uri.queryParameters['from']),
      ),
);
