import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/router/push_transition.dart';

export '../../app/router/push_transition.dart' show stashPushTransition;

import '../playlists/ui/playlist_screen.dart';
import '../playlists/ui/saved_screen.dart';
import 'model/browse_kind.dart';
import 'state/browse_controller.dart';
import 'state/browse_query.dart';
import 'ui/browse_detail_screen.dart';
import 'ui/browse_grid_screen.dart';

/// Compatibility name for callers of the original Browse helper.
const browsePushTransition = stashPushTransition;

/// Browse sub-routes (INFORMATION-ARCHITECTURE §3), all inside the Browse
/// branch so they live in its own stack:
/// * `/browse/grid/<kind>?savedFilterId=&preset=` — the user's list;
/// * `/browse/grid/<kind>?query=<json>` — a list opened with a preset
///   query ("See all"; [BrowseQuery.toJson]), its own page and state;
/// * `/browse/<kind>/<id>?title=&list=&tab=` — entity detail; `list` is set
///   on a scene opened from a list, so its Play plays that list (D27.1);
///   `tab` is the chip a performer page opens on (OC100).
abstract final class BrowseRoutes {
  static String grid(
    BrowseKind kind, {
    String? savedFilterId,
    BrowsePreset? preset,
  }) {
    final Map<String, String> query = <String, String>{
      'savedFilterId': ?savedFilterId,
      'preset': ?preset?.wire,
    };
    return Uri(
      path: '${AppRoutes.browse}/grid/${kind.segment}',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// The Saved screen: Watch later and the playlists (D104 4 A).
  static String saved() => '${AppRoutes.browse}/saved';

  /// A playlist's page (D104); [title] shows until its name is read.
  static String playlist(String id, {String? title}) => Uri(
    path: '${AppRoutes.browse}/playlist/$id',
    queryParameters: title == null || title.isEmpty
        ? null
        : <String, String>{'title': title},
  ).toString();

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
      path: '${AppRoutes.browse}/${kind.segment}/$id',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}

/// Page key shared by every grid location: switching the entity kind
/// (`/browse/grid/scene` → `/browse/grid/tag`) updates the same page in
/// place — no push animation, the screen's state and scroll positions are
/// kept.
const ValueKey<String> browseGridPageKey = ValueKey<String>('browse-grid');

/// The preset query carried by a grid location (`query=<json>`), or null
/// when there is none, it does not parse, or it lists another kind.
BrowseQuery? browseGridQueryOf(GoRouterState state, BrowseKind kind) {
  final String? raw = state.uri.queryParameters['query'];
  if (raw == null || raw.isEmpty) return null;
  try {
    final BrowseQuery? q = BrowseQuery.fromJson(jsonDecode(raw));
    return q != null && q.kind == kind ? q : null;
  } on FormatException {
    return null;
  }
}

/// Restoration id of a detail page: kind, entity id and the page key, so
/// pages of one kind stacked on each other (tag → parent tag, even A → B →
/// A) never share one.
String browseDetailRestorationId(
  BrowseKind kind,
  String id,
  LocalKey pageKey,
) => 'browse-${kind.segment}-detail-$id-${_keyText(pageKey)}';

/// Restoration id of a grid opened with a preset query: a stable hash of
/// the query and the page key.
String browseQueryGridRestorationId(BrowseListId list, LocalKey pageKey) =>
    'browse-grid-q-${list.presetHash}-${_keyText(pageKey)}';

String _keyText(LocalKey key) =>
    key is ValueKey<String> ? key.value : key.toString();

List<RouteBase> browseRoutes() => <RouteBase>[
  GoRoute(
    path: 'saved',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId: 'browse-saved',
          child: const SavedScreen(),
        ),
  ),
  GoRoute(
    path: 'playlist/:id',
    pageBuilder: (BuildContext context, GoRouterState state) {
      final String id = state.pathParameters['id'] ?? '';
      return StashPushPage<void>(
        context: context,
        key: state.pageKey,
        restorationId: 'browse-playlist-$id',
        child: PlaylistScreen(
          listId: id,
          title: state.uri.queryParameters['title'],
        ),
      );
    },
  ),
  GoRoute(
    path: 'grid/:kind',
    pageBuilder: (BuildContext context, GoRouterState state) {
      final BrowseKind kind =
          BrowseKind.fromSegment(state.pathParameters['kind']) ??
          BrowseKind.scene;
      final String? savedFilterId = state.uri.queryParameters['savedFilterId'];
      final BrowsePreset? preset = BrowsePreset.fromWire(
        state.uri.queryParameters['preset'],
      );
      final BrowseQuery? query = browseGridQueryOf(state, kind);
      if (query != null) {
        // "See all": a page of its own (own key, own list state) above
        // whatever is below; the user's list of this kind is not touched.
        // `at` opens the list at that item index (D186: the shelf's place).
        final BrowseListId list = BrowseListId.preset(
          query,
          instance: _keyText(state.pageKey),
        );
        return StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId: browseQueryGridRestorationId(list, state.pageKey),
          child: BrowseGridScreen(
            key: ValueKey<BrowseListId>(list),
            kind: kind,
            list: list,
            savedFilterId: savedFilterId,
            preset: preset,
            initialIndex: int.tryParse(
              state.uri.queryParameters['at'] ?? '',
            ),
          ),
        );
      }
      return StashPushPage<void>(
        context: context,
        key: browseGridPageKey,
        restorationId: 'browse-grid',
        child: BrowseGridScreen(
          kind: kind,
          savedFilterId: savedFilterId,
          preset: preset,
        ),
      );
    },
  ),
  for (final BrowseKind kind in BrowseKind.values)
    GoRoute(
      path: '${kind.segment}/:id',
      pageBuilder: (BuildContext context, GoRouterState state) {
        final String id = state.pathParameters['id'] ?? '';
        return StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId: browseDetailRestorationId(kind, id, state.pageKey),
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
