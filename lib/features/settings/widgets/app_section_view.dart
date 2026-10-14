import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/video_start_providers.dart';
import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/theme_setup.dart';
import '../../../data/media/video_start_cache.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/feedback/top_toast.dart';
import '../../edit/ui/toast_anchor.dart' show lastingToastContext;
import '../../foryou/ui/foryou_settings_panel.dart';
import '../../home/ui/front_page_editor.dart';
import '../../search/data/search_history.dart';
import '../catalog/setting_definitions.dart';
import '../catalog/settings_catalog.dart';
import '../catalog/settings_strings.dart';
import '../prefs/app_preferences.dart';
import '../settings_routes.dart';
import 'accent_panel.dart';
import 'app_field_tile.dart';
import 'caption_style_tile.dart';
import 'feed_reels_panel.dart';
import 'icon_style_panel.dart';
import 'section_views.dart' show SettingsGroupCard, SettingsSectionScroll;
import 'theme_panel.dart';

/// App-local category: rows apply immediately.
class AppSectionView extends ConsumerStatefulWidget {
  const AppSectionView({super.key, required this.section});
  final SettingsSectionId section;

  @override
  ConsumerState<AppSectionView> createState() => _AppSectionViewState();
}

class _AppSectionViewState extends ConsumerState<AppSectionView> {
  final Map<String, GlobalKey> _anchors = <String, GlobalKey>{};

  GlobalKey _anchor(String id) =>
      _anchors.putIfAbsent(id, () => GlobalKey(debugLabel: id));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    if (widget.section == SettingsSectionId.forYou) {
      // O-F22: the active server's "For you" knobs (the same panel as
      // the Feed settings sheet's shortcut).
      return SettingsSectionScroll(
        section: widget.section,
        anchors: _anchors,
        children: const <Widget>[ForYouSettingsPanel()],
      );
    }
    if (widget.section == SettingsSectionId.feedReels) {
      // D50: the Feed and Reels sheets' own choices, the same stored
      // values.
      return SettingsSectionScroll(
        section: widget.section,
        anchors: _anchors,
        children: <Widget>[FeedReelsPanel(anchor: _anchor)],
      );
    }
    final bool advanced = ref.watch(showAdvancedSettingsProvider);
    final List<Widget> groups = <Widget>[];
    if (widget.section == SettingsSectionId.appearance) {
      groups.addAll(
        themeAppearanceGroups(
          l,
          ref.watch(themeSetupProvider.select((ThemeSetup s) => s.mode)),
        ),
      );
      groups.add(
        KeyedSubtree(
          key: _anchor('iconStyle'),
          child: SettingsGroupCard(
            title: SettingsStrings.fieldLabel(l, 'iconStyle'),
            children: const <Widget>[IconStylePanel()],
          ),
        ),
      );
      groups.add(
        SettingsGroupCard(
          title: SettingsStrings.groupLabel(l, 'accent'),
          children: const <Widget>[AccentPanel()],
        ),
      );
    }
    for (final String group in settingsGroupOrder) {
      final List<AppFieldDef> fields = appFields
          .where(
            (AppFieldDef d) =>
                d.section == widget.section &&
                d.group == group &&
                (advanced || !d.advanced),
          )
          .toList();
      final Set<String> panels = <String>{};
      final List<Widget> rows = <Widget>[
        for (final AppFieldDef d in fields)
          if (d.panel == null)
            KeyedSubtree(
              key: _anchor(d.id),
              child: AppFieldTile(def: d),
            )
          else if (panels.add(d.panel!))
            KeyedSubtree(key: _anchor(d.panel!), child: _panel(d.panel!)),
        // D109 M3: the front-page row editor, also on the Home chip bar.
        if (group == 'generalMain')
          ListTile(
            key: const ValueKey<String>('settings-home-rows'),
            title: Text(l.settingsHomeRows),
            subtitle: Text(l.settingsHomeRowsDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showFrontPageEditor(context, ref),
          ),
        if (group == 'imageCache')
          ListTile(
            key: const ValueKey<String>('settings-clear-image-memory'),
            title: Text(l.settingsClearImageCache),
            trailing: OutlinedButton(
              onPressed: () {
                PaintingBinding.instance.imageCache
                  ..clear()
                  ..clearLiveImages();
                showStashToast(context, message: l.settingsClearImageCacheDone);
              },
              child: Text(l.settingsClear),
            ),
          ),
        if (group == 'videoStartCache') const ClearVideoStartCacheTile(),
        if (group == 'searchHistory') const ClearSearchHistoryTile(),
      ];
      if (rows.isEmpty) continue;
      groups.add(
        SettingsGroupCard(
          title: untitledGroups.contains(group)
              ? null
              : SettingsStrings.groupLabel(l, group),
          children: rows,
        ),
      );
    }
    if (widget.section == SettingsSectionId.advanced) {
      // D50.8: server administration, rarely changed from a phone.
      groups.add(
        SettingsGroupCard(
          title: SettingsStrings.groupLabel(l, 'advancedServer'),
          children: <Widget>[
            for (final SettingsSectionId id in const <SettingsSectionId>[
              SettingsSectionId.system,
              SettingsSectionId.services,
            ])
              ListTile(
                key: ValueKey<String>('settings-open-${id.name}'),
                leading: Icon(sectionDef(id).icon),
                title: Text(SettingsStrings.sectionLabel(l, id.name)),
                subtitle: Text(SettingsStrings.sectionDesc(l, id.name)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => SettingsRoutes.open(context, id),
              ),
          ],
        ),
      );
    }
    return SettingsSectionScroll(
      section: widget.section,
      anchors: _anchors,
      children: groups,
    );
  }

  Widget _panel(String id) => switch (id) {
    'captionStyle' => const CaptionStyleTile(),
    _ => const SizedBox.shrink(),
  };
}

/// Settings > Privacy & security > "Clear search history": removes the
/// active server's recent searches (matrix B7).
class ClearSearchHistoryTile extends ConsumerWidget {
  const ClearSearchHistoryTile({super.key});

  static const Key buttonKey = ValueKey<String>(
    'settings-clear-search-history',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool empty = ref.watch(
      searchHistoryProvider.select((List<String> h) => h.isEmpty),
    );
    return ListTile(
      title: Text(l.settingsClearSearchHistory),
      subtitle: Text(l.settingsClearSearchHistoryDesc),
      trailing: OutlinedButton(
        key: buttonKey,
        onPressed: empty
            ? null
            : () {
                ref.read(searchHistoryProvider.notifier).clear();
                showStashToast(context, message: l.searchHistoryCleared);
              },
        child: Text(l.settingsClear),
      ),
    );
  }
}

/// Settings > Data & storage > "Clear video start cache" (D44.3): deletes
/// the stored video starts of every server (one serialized pass over the
/// shared index, O(entries)). Disabled without an open server.
class ClearVideoStartCacheTile extends ConsumerWidget {
  const ClearVideoStartCacheTile({super.key});

  static const Key buttonKey = ValueKey<String>(
    'settings-clear-video-start-cache',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final VideoStartCache? cache = ref.watch(videoStartCacheProvider);
    return ListTile(
      title: Text(l.settingsClearVideoStartCache),
      subtitle: Text(l.settingsClearVideoStartCacheDesc),
      trailing: OutlinedButton(
        key: buttonKey,
        onPressed: cache == null
            ? null
            : () async {
                final BuildContext toast =
                    lastingToastContext(context) ?? context;
                try {
                  await cache.clearAll();
                } catch (_) {
                  // Files already gone.
                }
                if (toast.mounted) {
                  showStashToast(
                    toast,
                    message: l.settingsClearVideoStartCacheDone,
                  );
                }
              },
        child: Text(l.settingsClear),
      ),
    );
  }
}
