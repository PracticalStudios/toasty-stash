import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/push_transition.dart';

import 'add_server_screen.dart';
import 'server_list_screen.dart';
import 'start_gate_screen.dart';

/// Top-level connection routes (outside the five-destination shell).
abstract final class ConnectionRoutes {
  /// App start: decides between first-run setup and the shell.
  static const String start = '/start';

  /// First-run / add-server flow (the one-time setup, O-F6).
  static const String addServer = '/connect';

  /// Server chooser (switch / add / edit / sign out / delete).
  static const String servers = '/servers';

  /// Edit flow for [serverId]; [signIn] opens it on the credentials step
  /// (the server rejected the saved sign-in, E13).
  static String editServer(String serverId, {bool signIn = false}) =>
      '/servers/edit/$serverId${signIn ? '?step=signin' : ''}';

  /// Edit flow for [serverId] that checks the saved server straight away,
  /// so a server whose database needs an update opens the migration
  /// branch (A7; the shell's migration banner).
  static String migrateServer(String serverId) =>
      '/servers/edit/$serverId?step=migrate';
}

/// Routes contributed to the app router as overlay (top-level) routes.
List<RouteBase> connectionRoutes() => <RouteBase>[
  GoRoute(
    path: ConnectionRoutes.start,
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
          child: const StartGateScreen(),
        ),
  ),
  GoRoute(
    path: ConnectionRoutes.addServer,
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
          child: const AddServerScreen(),
        ),
  ),
  GoRoute(
    path: ConnectionRoutes.servers,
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
          child: const ServerListScreen(),
        ),
    routes: <RouteBase>[
      GoRoute(
        path: 'edit/:id',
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
              child: AddServerScreen(
                editServerId: state.pathParameters['id'],
                signIn: state.uri.queryParameters['step'] == 'signin',
                checkNow: state.uri.queryParameters['step'] == 'migrate',
              ),
            ),
      ),
    ],
  ),
];
