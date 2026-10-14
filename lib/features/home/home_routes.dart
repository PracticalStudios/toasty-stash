/// Home sub-routes: a page opened from a Home row (or from search opened
/// on Home) lives in the Home stack (`/home/<kind>/<id>`), so back returns
/// to the same row and scroll position (INFORMATION-ARCHITECTURE §2).
/// Images open the full-screen viewer overlay instead.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/router/push_transition.dart';
import '../browse/browse_routes.dart';
import '../browse/model/browse_kind.dart';
import '../browse/ui/browse_detail_screen.dart';

abstract final class HomeRoutes {
  /// Kinds with a page in the Home stack.
  static final List<BrowseKind> detailKinds = <BrowseKind>[
    for (final BrowseKind k in BrowseKind.values)
      if (k != BrowseKind.image) k,
  ];

  /// `/home/<kind>/<id>?title=&list=&tab=`; `list` is a scene's list
  /// handoff token (its Play continues through the row, D27.1); `tab` is
  /// the chip a performer page opens on (OC100).
  static String detail(
    BrowseKind kind,
    String id, {
    String? title,
    String? listToken,
    String? tab,
  }) {
    final Map<String, String> query = <String, String>{
      if (title != null && title.isNotEmpty) 'title': title,
      'list': ?listToken,
      AppRoutes.chipTabParam: ?tab,
    };
    return Uri(
      path: '${AppRoutes.home}/${kind.segment}/$id',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}

List<RouteBase> homeRoutes() => <RouteBase>[
  for (final BrowseKind kind in HomeRoutes.detailKinds)
    GoRoute(
      path: '${kind.segment}/:id',
      pageBuilder: (BuildContext context, GoRouterState state) {
        final String id = state.pathParameters['id'] ?? '';
        return StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId:
              'home-${browseDetailRestorationId(kind, id, state.pageKey)}',
          child: BrowseDetailScreen(
            kind: kind,
            id: id,
            title: state.uri.queryParameters['title'],
            listToken: state.uri.queryParameters['list'],
            tab: state.uri.queryParameters[AppRoutes.chipTabParam],
          ),
        );
      },
    ),
];
