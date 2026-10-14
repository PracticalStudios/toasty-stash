/// The tab the app opens on (D50.9), its stored name and the D132.1
/// conversion of old stored numbers.
library;

import 'package:shared_preferences/shared_preferences.dart';

enum StartTab {
  home(0),
  reels(1),
  feed(2),
  browse(3);

  const StartTab(this.value);

  /// In-memory `startTab` choice: the shell branch index (order D132.1:
  /// 0 Home, 1 Reels, 2 Feed, 3 Browse). Stored on the device by [name].
  final int value;

  static StartTab fromValue(num v) => switch (v.toInt()) {
    1 => reels,
    2 => feed,
    3 => browse,
    _ => home,
  };

  /// The tab stored under [name] (`StartTab.name`), or null when unknown.
  static StartTab? fromName(String name) {
    for (final StartTab t in values) {
      if (t.name == name) return t;
    }
    return null;
  }

  /// The tab a pre-D132.1 stored number meant (old order: 0 Home, 1 Browse,
  /// 2 Reels, 3 Feed), or null when it was never a valid value.
  static StartTab? fromLegacyValue(int v) => switch (v) {
    0 => home,
    1 => browse,
    2 => reels,
    3 => feed,
    _ => null,
  };
}

/// D132.1: `startTab` is stored by the tab's name (`StartTab.name`), so a
/// later reorder of the tabs cannot change its meaning. A stored number is
/// the pre-D132.1 value (old branch order): it is converted once and
/// rewritten as a name. Anything unknown is removed (default: Home).
/// Returns the stored tab, or null when nothing valid is stored.
Future<StartTab?> migrateStoredStartTab(
  SharedPreferences prefs,
  String key,
) async {
  final Object? stored = prefs.get(key);
  if (stored == null) return null;
  final StartTab? tab = switch (stored) {
    String s => StartTab.fromName(s),
    int n => StartTab.fromLegacyValue(n),
    _ => null,
  };
  if (tab == null) {
    await prefs.remove(key);
  } else if (stored is! String) {
    await prefs.setString(key, tab.name);
  }
  return tab;
}

/// D132.1: loads the stored `startTab` ([migrateStoredStartTab]) into
/// [values]: the in-memory choice is the tab's [StartTab.value].
Future<void> loadStartTabInto(
  SharedPreferences prefs,
  String key,
  Map<String, Object> values,
) async {
  final StartTab? tab = await migrateStoredStartTab(prefs, key);
  if (tab == null) {
    values.remove('startTab');
  } else {
    values['startTab'] = tab.value;
  }
}
