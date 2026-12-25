/// Riverpod wiring of the background For you build (D58.3): one
/// [FeedIndexBackground] per connected server. Kept alive by the app shell
/// while a session is open (`ServerVersionWatch`), so the build starts
/// right after connect on any screen, [feedBackgroundStartDelay] later.
/// A server switch disposes it (the run stops within one chunk) and makes
/// the new server's.
library;

import 'dart:async';

import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../player/service/video_activity.dart' show waitForVideoIdle;
import '../data/feed_source.dart';
import '../index/feed_index_store.dart';
import '../index/feed_index_sync.dart' show FeedCancelled;
import '../state/feed_files_hold.dart' show feedFilesHeldProvider;
import '../state/feed_providers.dart';
import 'feed_background_build.dart';
import 'feed_index_worker.dart';
import 'feed_ui_yield.dart';

/// The active server's background build; null without a server.
final Provider<FeedIndexBackground?> feedIndexBackgroundProvider =
    Provider<FeedIndexBackground?>((Ref ref) {
      final FeedSource? source = ref.watch(feedSourceProvider);
      if (source == null) return null;
      // A merge of two saved servers replaces the files: no build meanwhile.
      if (ref.watch(feedFilesHeldProvider)) return null;
      final ServerSession? session = ref.read(serverSessionProvider).value;
      // First-load fix: the screens' own network work goes first.
      bool foregroundBusy() {
        if (session?.foregroundTraffic.busy ?? false) return true;
        if (!ref.mounted || !ref.exists(sessionImageLoaderProvider)) {
          return false;
        }
        return ref.read(sessionImageLoaderProvider)?.foregroundBusy ?? false;
      }

      Future<FeedIndexStore?> readers() async =>
          ref.mounted ? ref.read(feedIndexStoreProvider.future) : null;
      final FeedIndexBackground bg = FeedIndexBackground(
        serverId: source.serverId,
        readers: readers,
        openWriter: () => openFeedIndexWriter(readers),
        remote: source.indexRemote,
        work: ref.read(feedWorkSchedulerProvider),
        librarySize: () => feedLibrarySize(source),
        // Repair r2 (P2-4): the next chunk waits for an idle UI; first-load
        // fix: and before that for the screens' requests to be answered;
        // perf/reels-feed-load: and first for no video to be playing or
        // preparing (Reels, Feed, watch page), so they get the link alone.
        yieldToUi: (FeedCancelled stopped) async {
          await waitForVideoIdle(stopped);
          if (stopped()) return;
          await feedYieldToForeground(foregroundBusy, stopped);
          if (!stopped()) await feedYieldToUi(stopped);
        },
      );
      ref.onDispose(() => unawaited(bg.dispose()));

      // App in the background: hand over to WorkManager (B2-2).
      AppLifecycleListener? life;
      try {
        life = AppLifecycleListener(
          onStateChange: (AppLifecycleState s) => switch (s) {
            AppLifecycleState.paused ||
            AppLifecycleState.detached => bg.appBackgrounded(),
            AppLifecycleState.resumed => bg.appResumed(),
            _ => null,
          },
        );
      } catch (_) {
        life = null; // No binding (plain unit tests).
      }
      ref.onDispose(() => life?.dispose());

      // Back online after being away: refresh (coalesced).
      if (session != null) {
        bool away = session.connectivity.state != ConnectivityState.online;
        final StreamSubscription<ConnectivityState> sub = session
            .connectivity
            .changes
            .listen((ConnectivityState s) {
              if (s != ConnectivityState.online) {
                away = true;
              } else if (away) {
                away = false;
                unawaited(bg.request(FeedBuildTrigger.reconnect));
              }
            });
        ref.onDispose(sub.cancel);
      }

      final Timer start = Timer(
        feedBackgroundStartDelay,
        () => unawaited(bg.request(FeedBuildTrigger.connect)),
      );
      ref.onDispose(start.cancel);
      return bg;
    });

/// The build's write connection: a second connection to the index file
/// (WAL: readers on the first never wait for it), or the readers' own
/// connection for an in-memory index. Null without an index.
Future<FeedIndexWriter?> openFeedIndexWriter(
  Future<FeedIndexStore?> Function() readers,
) async {
  final FeedIndexStore? shared = await readers();
  if (shared == null) return null;
  final Future<FeedIndexStore> Function()? sibling = shared.openSibling;
  if (sibling != null) {
    try {
      final FeedIndexStore own = await sibling();
      return FeedIndexWriter(own, close: own.close);
    } catch (_) {
      // Fall back to the shared connection.
    }
  }
  return FeedIndexWriter(shared, close: () async {});
}

/// Scenes and galleries on the server: two one-item reads (≈ 1 KB).
Future<FeedLibrarySize?> feedLibrarySize(FeedSource source) async {
  final (
    Result<EntityPage<SceneCard>> s,
    Result<EntityPage<GalleryCard>> g,
  ) = await (
    source.scenes(page: 1, perPage: 1, sort: 'id', direction: 'ASC'),
    source.galleries(page: 1, perPage: 1, sort: 'id', direction: 'ASC'),
  ).wait;
  final EntityPage<SceneCard>? sp = s.valueOrNull;
  final EntityPage<GalleryCard>? gp = g.valueOrNull;
  if (sp == null || gp == null) return null;
  return FeedLibrarySize(sp.count, gp.count);
}
