/// Reels sub-routes: the performer / studio / tag pages opened from the
/// info overlay live in the Reels stack (`/reels/<kind>/<id>`), so back
/// returns to the same reel (INFORMATION-ARCHITECTURE §2).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../app/router/push_transition.dart';
import '../../browse/browse_routes.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_detail_screen.dart';

abstract final class ReelsRoutes {
  /// Kinds the info overlay opens.
  static const List<BrowseKind> detailKinds = <BrowseKind>[
    BrowseKind.performer,
    BrowseKind.studio,
    BrowseKind.tag,
  ];

  static String detail(
    String kindSegment,
    String id, {
    String? title,
    String? tab,
  }) {
    final Map<String, String> query = <String, String>{
      if (title != null && title.isNotEmpty) 'title': title,
      AppRoutes.chipTabParam: ?tab,
    };
    return Uri(
      path: '${AppRoutes.reels}/$kindSegment/$id',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}

List<RouteBase> reelsRoutes() => <RouteBase>[
  for (final BrowseKind kind in ReelsRoutes.detailKinds)
    GoRoute(
      path: '${kind.segment}/:id',
      pageBuilder: (BuildContext context, GoRouterState state) {
        final String id = state.pathParameters['id'] ?? '';
        return StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId:
              'reels-${browseDetailRestorationId(kind, id, state.pageKey)}',
          child: BrowseDetailScreen(
            kind: kind,
            id: id,
            title: state.uri.queryParameters['title'],
            tab: state.uri.queryParameters[AppRoutes.chipTabParam],
          ),
        );
      },
    ),
];
