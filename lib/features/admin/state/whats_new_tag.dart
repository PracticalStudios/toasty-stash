import 'package:flutter/services.dart' show appBuildName;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The version this app reports (`pubspec.yaml` `version:` name part);
/// overridden in tests.
final Provider<String?> installedVersionProvider = Provider<String?>(
  (Ref ref) => appBuildName,
);

/// Preferences source for the tag; overridden in tests.
final Provider<Future<SharedPreferences> Function()> whatsNewPrefsProvider =
    Provider<Future<SharedPreferences> Function()>(
      (Ref ref) => SharedPreferences.getInstance,
    );

/// Preferences key holding the version whose "What's new" was last opened.
const String whatsNewSeenKey = 'app.whatsNewSeenVersion';

/// True while the installed version's "What's new" has not been opened
/// (D103 Q6 B: a small "New" tag on the About row until opened).
///
/// Nothing stored yet (first run, or this build predates the tag) counts as
/// seen and records the current version, so a fresh install shows no tag;
/// the in-app updater also records the version it is about to replace, so
/// the tag shows after the update.
class WhatsNewTag extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final String? current = ref.read(installedVersionProvider);
      if (current == null) return;
      final SharedPreferences prefs = await ref.read(whatsNewPrefsProvider)();
      final String? seen = prefs.getString(whatsNewSeenKey);
      if (seen == null) {
        await prefs.setString(whatsNewSeenKey, current);
        return;
      }
      if (seen != current && ref.mounted) state = true;
    } catch (_) {
      // No preferences on this platform: no tag.
    }
  }

  /// The page was opened: the tag goes away.
  Future<void> markSeen() async {
    state = false;
    try {
      final String? current = ref.read(installedVersionProvider);
      if (current == null) return;
      final SharedPreferences prefs = await ref.read(whatsNewPrefsProvider)();
      await prefs.setString(whatsNewSeenKey, current);
    } catch (_) {}
  }

  /// Called before an update is installed: when nothing is recorded yet,
  /// remember the running version so the new one shows the tag.
  Future<void> recordBeforeUpdate() async {
    try {
      final String? current = ref.read(installedVersionProvider);
      if (current == null) return;
      final SharedPreferences prefs = await ref.read(whatsNewPrefsProvider)();
      if (prefs.getString(whatsNewSeenKey) == null) {
        await prefs.setString(whatsNewSeenKey, current);
      }
    } catch (_) {}
  }
}

final NotifierProvider<WhatsNewTag, bool> whatsNewTagProvider =
    NotifierProvider<WhatsNewTag, bool>(WhatsNewTag.new);
