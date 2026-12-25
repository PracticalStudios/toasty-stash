/// Riverpod wiring of the Feed (P4.3): the per-server index, the local
/// first-paint store, the ranking runner, the clock and the preview
/// players. Tests override these.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../../data/connection/stash_server.dart';
import '../../player/service/player_pool.dart' show DeviceClass;
import '../../player/service/player_providers.dart';
import '../../player/service/player_service.dart';
import '../engine/feed_engine.dart';
import '../index/feed_index_database.dart';
import '../index/feed_index_store.dart';
import '../index/feed_user_store.dart';
import 'feed_files_hold.dart';
import 'feed_pipeline.dart';

/// The active server's index, opened from its own file on a background
/// isolate; closed when the server changes. Null without a server.
final FutureProvider<FeedIndexStore?> feedIndexStoreProvider =
    FutureProvider<FeedIndexStore?>((Ref ref) async {
      final StashServer? server = ref.watch(activeServerProvider);
      if (server == null) return null;
      // A merge of two saved servers replaces the files: closed meanwhile.
      if (ref.watch(feedFilesHeldProvider)) return null;
      final RedactingLogger log = ref.read(loggerProvider);
      // The user's own data first: opening it copies the state out of an
      // old index file before the index is opened (data safety).
      final FeedUserStore user = await openFeedUserStore(server.id, log: log);
      if (!ref.mounted) {
        await user.close();
        return null;
      }
      ref.onDispose(() => unawaited(closeFeedUserOnce(user)));
      final FeedIndexDatabase db = await openFeedIndexDatabase(
        server.id,
        log: log,
      );
      if (!ref.mounted) {
        await db.close();
        return null;
      }
      final FeedIndexStore store = FeedIndexStore(
        db,
        serverId: server.id,
        user: user,
        // D58.3: the background build writes on its own connection; it
        // shares the user store and never closes it.
        openSibling: () async => FeedIndexStore(
          await openFeedIndexDatabase(server.id, log: log),
          serverId: server.id,
          user: user,
        ),
      );
      ref.onDispose(() => unawaited(closeFeedStoreOnce(store)));
      return store;
    });

/// The active server's index store, but only once it is open: while the
/// next server's store opens, [feedIndexStoreProvider] still holds the
/// PREVIOUS server's store (L2 / W1), and a store of another server is never
/// handed out. Null then (and without a server); the caller shows its
/// loading view and is rebuilt when the store arrives (this watches it).
FeedIndexStore? settledFeedIndexStore(Ref ref) {
  final AsyncValue<FeedIndexStore?> v = ref.watch(feedIndexStoreProvider);
  if (v is! AsyncData<FeedIndexStore?>) return null;
  final FeedIndexStore? s = v.value;
  if (s == null) return null;
  final String? active = ref.read(activeServerProvider)?.id;
  return s.serverId == null || s.serverId == active ? s : null;
}

/// Device-local strings for [serverId] (the instant first-paint cache,
/// spec §11.3), under the server's preference prefix so deleting the
/// server removes them.
class FeedPrefsStore implements FeedKeyValueStore {
  FeedPrefsStore(this._prefs, this.serverId);

  final SharedPreferences _prefs;
  final String serverId;

  String _k(String key) => '${ServerRegistry.serverPrefix(serverId)}$key';

  @override
  String? getString(String key) => _prefs.getString(_k(key));

  @override
  void setString(String key, String value) {
    _prefs.setString(_k(key), value);
  }

  @override
  void remove(String key) {
    _prefs.remove(_k(key));
  }
}

/// The active server's device-local Feed strings; null without a server.
final FutureProvider<FeedKeyValueStore?> feedLocalStoreProvider =
    FutureProvider<FeedKeyValueStore?>((Ref ref) async {
      final StashServer? server = ref.watch(activeServerProvider);
      if (server == null) return null;
      return FeedPrefsStore(await SharedPreferences.getInstance(), server.id);
    });

/// Where ranking runs (off the UI isolate; tests run it inline).
final Provider<FeedRanker> feedRankerProvider = Provider<FeedRanker>(
  (Ref ref) => rankOffUiIsolate,
);

/// Feed clock (tests fix it).
final Provider<FeedClock> feedClockProvider = Provider<FeedClock>(
  (Ref ref) => const SystemFeedClock(),
);

/// Creates preview players (session relay and the shared native budget).
final FutureProvider<PlayerService Function()?> feedPlayerFactoryProvider =
    FutureProvider<PlayerService Function()?>(
      (Ref ref) => ref.watch(previewPlayerServiceFactoryProvider.future),
    );

/// Native players the Feed may hold at once: the device-class limit
/// shared with every player (ADR-08), unknown device → low (2).
final Provider<int> feedPlayerLimitProvider = Provider<int>((Ref ref) {
  final DeviceClass device =
      ref.watch(deviceClassProvider).value ?? DeviceClass.low;
  return device.liveControllerCap;
});
