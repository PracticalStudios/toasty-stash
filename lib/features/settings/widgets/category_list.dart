import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/connection/stash_server.dart';
import '../../../l10n/app_localizations.dart';
import '../../connection/server_chooser.dart' show ServerAvatar;
import '../catalog/setting_definitions.dart';
import '../catalog/settings_catalog.dart';
import '../catalog/settings_strings.dart';
import '../prefs/app_preferences.dart';
import '../state/settings_draft.dart';
import '../state/settings_providers.dart';

/// One search hit: a category or a single setting inside it.
class SettingsSearchHit {
  const SettingsSearchHit(
    this.section,
    this.fieldId,
    this.title,
    this.subtitle,
  );
  final SettingsSectionId section;
  final String? fieldId;
  final String title;
  final String subtitle;
}

/// Case-insensitive search over category names/descriptions and setting
/// labels/descriptions (hidden advanced settings are skipped). Nested
/// sections (System, DLNA, …) and the rows a panel draws are included, so
/// a moved setting is still found. O(S + F) per keystroke with S = 21
/// categories and F = 140 settings.
List<SettingsSearchHit> searchSettings(
  AppLocalizations l,
  String query, {
  required bool advanced,
  ServerCapabilities? caps,
}) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return const <SettingsSearchHit>[];
  bool hit(String a, String? b) =>
      a.toLowerCase().contains(q) || (b?.toLowerCase().contains(q) ?? false);
  final List<SettingsSearchHit> hits = <SettingsSearchHit>[];
  for (final SectionDef s in settingsSections) {
    if (!sectionShown(s.id)) continue;
    final String name = SettingsStrings.sectionLabel(l, s.id.name);
    final String desc = SettingsStrings.sectionDesc(l, s.id.name);
    if (hit(name, desc)) hits.add(SettingsSearchHit(s.id, null, name, desc));
  }
  final Set<String> panels = <String>{};
  void row(SettingsSectionId section, String id) {
    final String label = SettingsStrings.fieldLabel(l, id);
    if (hit(label, SettingsStrings.fieldDesc(l, id))) {
      hits.add(
        SettingsSearchHit(
          section,
          id,
          label,
          SettingsStrings.sectionLabel(l, section.name),
        ),
      );
    }
  }

  for (final AppFieldDef d in appFields) {
    if (d.section == null || (d.advanced && !advanced)) continue;
    final String? panel = d.panel;
    if (panel != null) {
      // One hit for the row that edits several values.
      if (panels.add(panel)) row(d.section!, panel);
      continue;
    }
    row(d.section!, d.id);
  }
  for (final MapEntry<String, SettingsSectionId> e in panelRows.entries) {
    row(e.value, e.key);
  }
  for (final ServerFieldDef d in serverFields) {
    if (d.advanced && !advanced) continue;
    if (!serverFieldSupported(d, caps)) continue;
    final String label = SettingsStrings.fieldLabel(l, d.id);
    if (hit(label, SettingsStrings.fieldDesc(l, d.id))) {
      hits.add(
        SettingsSearchHit(
          d.section,
          d.id,
          label,
          SettingsStrings.sectionLabel(l, d.section.name),
        ),
      );
    }
  }
  return hits;
}

/// Category pane: search, the advanced switch, and the grouped categories
/// (or search results while a query is typed).
class SettingsCategoryList extends ConsumerStatefulWidget {
  const SettingsCategoryList({
    super.key,
    required this.selected,
    required this.onOpen,
    required this.onOpenServers,
    this.showDescriptions = true,
  });

  /// Highlighted category (two-pane layouts); null on phones.
  final SettingsSectionId? selected;
  final void Function(SettingsSectionId section, {String? fieldId}) onOpen;
  final VoidCallback onOpenServers;
  final bool showDescriptions;

  @override
  ConsumerState<SettingsCategoryList> createState() =>
      _SettingsCategoryListState();
}

class _SettingsCategoryListState extends ConsumerState<SettingsCategoryList> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(settingsSearchProvider),
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String query = ref.watch(settingsSearchProvider);
    if (query != _search.text) _search.text = query;
    final bool advanced = ref.watch(showAdvancedSettingsProvider);

    final List<Widget> body = query.trim().isEmpty
        ? _categories(l)
        : _results(
            l,
            searchSettings(
              l,
              query,
              advanced: advanced,
              caps: ref.watch(capabilitiesProvider).value?.valueOrNull,
            ),
          );

    final Widget list = ListView(
      key: const PageStorageKey<String>('settings-categories'),
      padding: const EdgeInsets.only(bottom: StashTokens.space4),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space3,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: TextField(
            key: const ValueKey<String>('settings-search'),
            controller: _search,
            onChanged: ref.read(settingsSearchProvider.notifier).set,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.settingsSearchHint,
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.settingsSearchClear,
                      icon: const Icon(Icons.close),
                      onPressed: () =>
                          ref.read(settingsSearchProvider.notifier).set(''),
                    ),
            ),
          ),
        ),
        ...body,
      ],
    );
    // D47: while a search is typed, back clears it first (one step).
    return PopScope<Object?>(
      canPop: query.isEmpty,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (didPop) return;
        FocusManager.instance.primaryFocus?.unfocus();
        ref.read(settingsSearchProvider.notifier).set('');
      },
      child: list,
    );
  }

  List<Widget> _results(AppLocalizations l, List<SettingsSearchHit> hits) {
    if (hits.isEmpty) {
      return <Widget>[
        ListTile(
          key: const ValueKey<String>('settings-search-empty'),
          title: Text(l.settingsSearchNoResults),
          subtitle: Text(l.settingsSearchNoResultsHint),
        ),
      ];
    }
    return <Widget>[
      for (final SettingsSearchHit h in hits)
        ListTile(
          key: ValueKey<String>(
            'settings-hit-${h.section.name}-${h.fieldId ?? ''}',
          ),
          leading: Icon(
            h.fieldId == null ? sectionDef(h.section).icon : Icons.tune,
          ),
          title: Text(h.title),
          subtitle: Text(
            h.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            if (h.section == SettingsSectionId.servers) {
              widget.onOpenServers();
            } else {
              widget.onOpen(h.section, fieldId: h.fieldId);
            }
          },
        ),
    ];
  }

  List<Widget> _categories(AppLocalizations l) {
    final SettingsDraft draft = ref.watch(settingsDraftProvider);
    final StashServer? active = ref.watch(activeServerProvider);
    final List<Widget> out = <Widget>[];
    // Nested sections open from their parent, which stays highlighted.
    final SettingsSectionId? selected = switch (widget.selected) {
      final SettingsSectionId id => sectionDef(id).parent ?? id,
      null => null,
    };
    for (final SectionGroup group in SectionGroup.values) {
      if (group == SectionGroup.nested) continue;
      final String? heading = switch (group) {
        SectionGroup.app => l.settingsGroupApp,
        SectionGroup.server => l.settingsGroupServer,
        SectionGroup.activity => l.settingsGroupActivity,
        SectionGroup.bottom || SectionGroup.nested => null,
      };
      if (heading == null) {
        out.add(const SizedBox(height: StashTokens.space3));
      } else {
        out.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space1,
            ),
            child: Semantics(
              header: true,
              child: Text(
                heading,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: StashPalette.of(context).textMuted),
              ),
            ),
          ),
        );
      }
      for (final SectionDef s in settingsSections.where(
        (SectionDef d) => d.group == group && sectionShown(d.id),
      )) {
        final bool dirty = draft.dirtyIn(s.id).isNotEmpty;
        final String? subtitle = switch (s.kind) {
          SectionKind.link =>
            active == null
                ? l.settingsNoActiveServer
                : l.settingsActiveServer(active.name),
          _ =>
            widget.showDescriptions
                ? SettingsStrings.sectionDesc(l, s.id.name)
                : null,
        };
        out.add(
          ListTile(
            key: ValueKey<String>('settings-section-${s.id.name}'),
            selected: selected == s.id,
            // The server chooser entry shows the active server's avatar
            // (O-F6).
            leading: s.kind == SectionKind.link && active != null
                ? ServerAvatar(server: active, size: 32)
                : Icon(s.icon),
            title: Text(SettingsStrings.sectionLabel(l, s.id.name)),
            subtitle: subtitle == null ? null : Text(subtitle),
            trailing: dirty
                ? Chip(
                    key: ValueKey<String>('settings-unsaved-${s.id.name}'),
                    avatar: const Icon(Icons.edit, size: 14),
                    label: Text(l.settingsUnsavedBadge),
                    visualDensity: VisualDensity.compact,
                  )
                : (s.kind == SectionKind.link
                      ? const Icon(Icons.open_in_new, size: 18)
                      : null),
            onTap: () => s.kind == SectionKind.link
                ? widget.onOpenServers()
                : widget.onOpen(s.id),
          ),
        );
      }
    }
    return out;
  }
}
