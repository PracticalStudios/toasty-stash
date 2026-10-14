/// Feed sub-routes: the pages a Feed card links to (scene or gallery
/// title, studio, performers, tags) live in the Feed stack
/// (`/feed/<kind>/<id>`), so back returns to the same card
/// (INFORMATION-ARCHITECTURE §2). Images open the full-screen viewer
/// overlay instead.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/router/push_transition.dart';
import '../browse/browse_routes.dart';
import '../browse/model/browse_kind.dart';
import '../browse/ui/browse_detail_screen.dart';

abstract final class FeedRoutes {
  /// Kinds a Feed card links to.
  static const List<BrowseKind> detailKinds = <BrowseKind>[
    BrowseKind.scene,
    BrowseKind.gallery,
    BrowseKind.performer,
    BrowseKind.studio,
    BrowseKind.tag,
  ];

  /// `/feed/<kind>/<id>?title=&list=&tab=`; `tab` is the chip a performer
  /// page opens on (OC100).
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
      path: '${AppRoutes.feed}/${kind.segment}/$id',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}

List<RouteBase> feedRoutes() => <RouteBase>[
  for (final BrowseKind kind in FeedRoutes.detailKinds)
    GoRoute(
      path: '${kind.segment}/:id',
      pageBuilder: (BuildContext context, GoRouterState state) {
        final String id = state.pathParameters['id'] ?? '';
        return StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId:
              'feed-${browseDetailRestorationId(kind, id, state.pageKey)}',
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
