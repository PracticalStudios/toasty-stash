import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/router/tab_pages.dart';
import '../../app/shell/window_class.dart';
import '../../app/theme/tokens.dart';
import '../../ui/foundation/pane_crossfade.dart';
import '../../l10n/app_localizations.dart';
import '../connection/connection_routes.dart';
import 'catalog/setting_definitions.dart';
import 'catalog/settings_strings.dart';
import 'settings_routes.dart';
import 'state/settings_providers.dart';
import 'widgets/category_list.dart';
import 'widgets/section_views.dart';
import '../../app/shell/auto_hide_bars.dart';

/// Settings destination (INFORMATION-ARCHITECTURE §2; ADAPTIVE-LAYOUT-SPEC
/// §2 Settings row).
///
/// One widget serves `/settings` ([section] null) and `/settings/:section`:
/// * compact: category list at the root, the section as a pushed page;
/// * medium: categories (300, or 216 without descriptions under 720 wide)
///   + detail;
/// * expanded: categories + detail + help pane (300).
///
/// The route decides what is selected and the window decides how it is
/// laid out, so crossing 600/840 keeps the same selection, and unsaved
/// edits live in the draft provider, never in widget state.
class SettingsRootScreen extends ConsumerWidget {
  const SettingsRootScreen({super.key, this.section});

  final SettingsSectionId? section;

  static const double categoryPaneWidth = 300;
  static const double narrowCategoryPaneWidth = 216;

  /// Below this window width medium layouts use the narrow category pane.
  static const double tightMediumWidth = 720;

  /// The least width the page's own box needs for two panes: the narrow
  /// category pane, the divider and a detail pane that still holds a
  /// settings row. A box narrower than this (a page kept under the top
  /// route that was last laid out at phone width) is laid out as one pane.
  static const double minTwoPaneBoxWidth = narrowCategoryPaneWidth + 1 + 240;

  /// The least box width for the wide category pane: the wide pane, the
  /// divider and a 240 px detail pane. A two-pane box narrower than this
  /// gets the narrow pane even when the window itself is wide (review r1).
  static const double minWideCategoryBoxWidth = categoryPaneWidth + 1 + 240;

  void _open(
    BuildContext context,
    WidgetRef ref,
    SettingsSectionId id, {
    String? fieldId,
    required bool twoPane,
  }) {
    if (fieldId != null) {
      ref.read(focusedSettingProvider.notifier).set(fieldId);
      ref.read(settingJumpProvider.notifier).jumpTo(fieldId);
    }
    if (twoPane) {
      // In the Settings tab a `go` (the detail pane changes in place); on
      // a Settings page opened from another tab that page is swapped, so
      // Back still returns to that tab's page (cross-tab jumps).
      if (id != section) {
        showTabPageInPlace(GoRouter.of(context), SettingsRoutes.section(id));
      }
    } else {
      context.push(SettingsRoutes.section(id));
    }
  }

  /// The heading of an open section. The Support page keeps its own title;
  /// its row in the list says "Support the app".
  static String _title(AppLocalizations l, SettingsSectionId id) =>
      id == SettingsSectionId.support
      ? l.supportTitle
      : SettingsStrings.sectionLabel(l, id.name);

  // D39: the bottom bar auto-hides on this screen too.
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AutoHideBarsRegion(
        reserveBar: true,
        // The pane layout also follows the box this page is really laid
        // out in. A page kept alive under the top route is rebuilt with
        // the new window size but laid out again only when it is shown,
        // against the box it had before; two panes squeezed into a phone
        // width left the detail pane ~90 px wide and every field row's
        // trailing value "consumed the entire tile width".
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) =>
              _page(context, ref, box.maxWidth),
        ),
      );

  Widget _page(BuildContext context, WidgetRef ref, double boxWidth) {
    final AppLocalizations l = AppLocalizations.of(context);
    final Size window = MediaQuery.sizeOf(context);
    final WindowClass cls = classifyWindow(window);
    final bool twoPane =
        cls != WindowClass.compact && boxWidth >= minTwoPaneBoxWidth;
    // D109 M8: the tablet opens on General (no empty "choose" pane).
    final SettingsSectionId? current =
        section ?? (twoPane ? SettingsSectionId.general : null);

    void openServers() => context.push(ConnectionRoutes.servers);

    if (!twoPane) {
      if (current == null) {
        return Scaffold(
          key: const ValueKey<String>('settings-compact-root'),
          appBar: AppBar(title: Text(l.settingsTitle)),
          body: SettingsCategoryList(
            selected: null,
            onOpen: (SettingsSectionId id, {String? fieldId}) =>
                _open(context, ref, id, fieldId: fieldId, twoPane: false),
            onOpenServers: openServers,
          ),
        );
      }
      return Scaffold(
        key: const ValueKey<String>('settings-compact-section'),
        appBar: AppBar(
          title: Text(_title(l, current)),
        ),
        body: SettingsSectionDetail(section: current),
      );
    }

    // The window rule keeps real windows as they were; the box rule covers a
    // page kept underneath and laid out again in a narrower box (review r1).
    final bool narrow =
        window.width < tightMediumWidth ||
        boxWidth < minWideCategoryBoxWidth;
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      key: const ValueKey<String>('settings-two-pane'),
      appBar: AppBar(
        // Opened from another tab (Reels > Filter > "More filter
        // settings"): a back arrow returns there. In its own tab the
        // two-pane page has none, as before.
        automaticallyImplyLeading: isGuestPage(context, AppRoutes.settings),
        title: Text(l.settingsTitle),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            key: const ValueKey<String>('settings-category-pane'),
            width: narrow ? narrowCategoryPaneWidth : categoryPaneWidth,
            child: SettingsCategoryList(
              selected: current,
              showDescriptions: !narrow,
              onOpen: (SettingsSectionId id, {String? fieldId}) =>
                  _open(context, ref, id, fieldId: fieldId, twoPane: true),
              onOpenServers: openServers,
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            // D91 P7: another section swaps the detail pane with a 150 ms
            // crossfade.
            child: StashPaneCrossfade(
              contentKey: current?.name ?? '',
              expand: true,
              child: Column(
                key: const ValueKey<String>('settings-detail-pane'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (current != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        StashTokens.space5,
                        StashTokens.space4,
                        StashTokens.space5,
                        0,
                      ),
                      child: Semantics(
                        header: true,
                        child: Text(
                          _title(l, current),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                  Expanded(
                    child: current == null
                        ? const SizedBox.shrink()
                        : SettingsSectionDetail(section: current),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
