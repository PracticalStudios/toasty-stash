import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'server_field_tile.dart';

/// Menu entries the Stash web interface knows (`interface.menuItems`), in
/// the server's default order.
const List<String> knownMenuItems = <String>[
  'scenes',
  'images',
  'groups',
  'markers',
  'galleries',
  'performers',
  'studios',
  'tags',
];

String menuItemLabel(AppLocalizations l, String id) => switch (id) {
  'scenes' => l.settingsMenuItemScenes,
  'images' => l.settingsMenuItemImages,
  'groups' => l.settingsMenuItemGroups,
  'markers' => l.settingsMenuItemMarkers,
  'galleries' => l.settingsMenuItemGalleries,
  'performers' => l.settingsMenuItemPerformers,
  'studios' => l.settingsMenuItemStudios,
  'tags' => l.settingsMenuItemTags,
  _ => id,
};

/// Menu visibility: one switch per entry. Turning an entry on keeps the
/// order of the others and adds it at its default position; entries the
/// app does not know are kept as they are.
class MenuItemsEditor extends StatelessWidget {
  const MenuItemsEditor({
    super.key,
    required this.label,
    required this.desc,
    required this.items,
    required this.edited,
    required this.error,
    required this.revert,
    required this.onChanged,
  });

  final String label;
  final String? desc;
  final List<String> items;
  final bool edited;
  final String? error;
  final Widget? revert;
  final ValueChanged<Object?> onChanged;

  static List<String> toggled(List<String> items, String id, bool on) {
    if (!on) return List<String>.of(items)..remove(id);
    if (items.contains(id)) return items;
    final List<String> next = List<String>.of(items);
    final int rank = knownMenuItems.indexOf(id);
    int at = next.length;
    for (int i = 0; i < next.length; i++) {
      final int r = knownMenuItems.indexOf(next[i]);
      if (r > rank) {
        at = i;
        break;
      }
    }
    return next..insert(at, id);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<String> all = <String>[
      ...knownMenuItems,
      for (final String i in items)
        if (!knownMenuItems.contains(i)) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ListTile(
          title: Wrap(
            spacing: StashTokens.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[Text(label), if (edited) const EditedMark()],
          ),
          subtitle: desc == null ? null : Text(desc!),
          trailing: revert,
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        for (final String id in all)
          SwitchListTile(
            key: ValueKey<String>('menu-item-$id'),
            dense: true,
            title: Text(menuItemLabel(l, id)),
            value: items.contains(id),
            onChanged: (bool on) => onChanged(toggled(items, id, on)),
          ),
      ],
    );
  }
}
