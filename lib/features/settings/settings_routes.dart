import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/router/tab_pages.dart';
import '../../app/shell/window_class.dart';
import '../../app/router/push_transition.dart';
import 'catalog/setting_definitions.dart';
import 'catalog/settings_catalog.dart';
import 'settings_root_screen.dart';

/// Settings sub-routes inside the Settings branch (INFORMATION-ARCHITECTURE
/// §3: `/settings/:section`).
abstract final class SettingsRoutes {
  static String section(SettingsSectionId id) =>
      '${AppRoutes.settings}/${id.name}';

  /// Opens section [id], from inside Settings (Advanced > System, About >
  /// What's new) or from another tab (Reels > Filter > "More filter
  /// settings", the player's resume hint, a finished task's "Details").
  /// On phones the section is pushed, so Back returns. On two-pane
  /// layouts, inside the Settings tab it is shown in the detail pane (no
  /// history step, as before); from another tab it is pushed onto that
  /// tab's stack, and a section opened from there swaps that pushed page,
  /// so Back returns to where the jump was made from ([showTabPageInPlace]).
  static void open(BuildContext context, SettingsSectionId id) => _open(
    GoRouter.of(context),
    id,
    compact: classifyWindow(MediaQuery.sizeOf(context)) == WindowClass.compact,
  );

  /// [open] without a widget context (a toast action that may outlive its
  /// screen): the window size is read from the root navigator.
  static void openWith(GoRouter router, SettingsSectionId id) {
    final BuildContext? root =
        router.routerDelegate.navigatorKey.currentContext;
    _open(
      router,
      id,
      compact:
          root == null ||
          classifyWindow(MediaQuery.sizeOf(root)) == WindowClass.compact,
    );
  }

  static void _open(
    GoRouter router,
    SettingsSectionId id, {
    required bool compact,
  }) {
    if (compact) {
      openTabPage(router, section(id));
    } else {
      showTabPageInPlace(router, section(id));
    }
  }
}

/// Routes nested under `/settings`. An unknown section shows the root.
List<RouteBase> settingsRoutes() => <RouteBase>[
  GoRoute(
    path: ':section',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        StashPushPage<void>(
          context: context,
          key: state.pageKey,
          restorationId: 'settings-${state.pathParameters['section']}',
          // Two-pane layouts change the section in place (instant, as before
          // D180); phones keep the shared push.
          instantOnWide: true,
          child: SettingsRootScreen(
            section: _openable(state.pathParameters['section']),
          ),
        ),
  ),
];

/// The section named in the route when it has its own page here (not a
/// link); otherwise null (the root).
SettingsSectionId? _openable(String? name) {
  final SettingsSectionId? id = SettingsSectionId.tryParse(name);
  if (id == null || !sectionShown(id)) return null;
  return sectionDef(id).kind != SectionKind.link ? id : null;
}
