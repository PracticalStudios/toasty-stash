import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/connection/server_registry.dart';
import '../../features/settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;
import 'session_providers.dart';

/// Which server version's "too old" notice the user dismissed on the active
/// server. Kept on this device per server (under [ServerRegistry.serverPrefix],
/// so wiping the server's data removes it). Dismissing hides the notice only
/// for that exact version: another too-old version, or another server, shows
/// it again.
class TooOldDismissal {
  const TooOldDismissal({this.loaded = false, this.version});

  /// False until the stored value has been read (the notice waits for it).
  final bool loaded;

  /// The version string whose notice was dismissed; null when none.
  final String? version;

  /// Whether the notice for [serverVersion] is hidden.
  bool hides(String? serverVersion) =>
      loaded && version != null && version == (serverVersion ?? '');
}

String _key(String serverId) =>
    '${ServerRegistry.serverPrefix(serverId)}tooOldDismissedVersion';

class TooOldDismissalNotifier extends Notifier<TooOldDismissal> {
  /// Counts every rebuild (server switch, removal, re-add) and every dismiss.
  /// A stored-choice read applies only if the count is still the one it
  /// started with: a late read for another server, or one overtaken by the
  /// user's own press, is dropped.
  int _epoch = 0;

  @override
  TooOldDismissal build() {
    final String? id = ref.watch(activeServerProvider)?.id;
    _epoch++;
    if (id == null) return const TooOldDismissal(loaded: true);
    _load(id, _epoch);
    return const TooOldDismissal();
  }

  Future<void> _load(String id, int epoch) async {
    String? stored;
    try {
      final SharedPreferences prefs = await ref.read(
        appPreferencesStorageProvider,
      )();
      stored = prefs.getString(_key(id));
    } catch (_) {
      // No preferences: the notice shows.
    }
    if (!ref.mounted || epoch != _epoch) return;
    state = TooOldDismissal(loaded: true, version: stored);
  }

  /// The user dismissed the notice for [serverVersion] on the active server.
  Future<void> dismiss(String? serverVersion) async {
    final String? id = ref.read(activeServerProvider)?.id;
    if (id == null) return;
    _epoch++;
    state = TooOldDismissal(loaded: true, version: serverVersion ?? '');
    try {
      final SharedPreferences prefs = await ref.read(
        appPreferencesStorageProvider,
      )();
      await prefs.setString(_key(id), serverVersion ?? '');
    } catch (_) {}
  }
}

final NotifierProvider<TooOldDismissalNotifier, TooOldDismissal>
tooOldDismissalProvider =
    NotifierProvider<TooOldDismissalNotifier, TooOldDismissal>(
      TooOldDismissalNotifier.new,
    );
