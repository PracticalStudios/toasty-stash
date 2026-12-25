/// Riverpod wiring of the Reels screen (packet P4.4b).
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../connection/auth_recovery.dart' show isAuthRecoveryFailure;
import '../../feed/domain/feed_items.dart';
import '../../foryou/engine/foryou_engine.dart';
import '../../foryou/state/foryou_service.dart';
import '../../foryou/state/foryou_scope.dart';
import '../../player/domain/play_accounting.dart' show NowMs;
import '../../player/service/player_pool.dart' show DeviceClass;
import '../../../data/media/video_start_cache.dart' show VideoStartPrefetch;
import '../../player/service/player_providers.dart';
import '../../player/service/player_service.dart';
import '../../settings/prefs/app_preferences.dart';
import '../data/reels_prefs_store.dart';
import '../data/reels_source.dart';
import '../domain/reels_pool_policy.dart';
import '../domain/reels_state.dart';
import 'reels_runtime.dart';

/// Creates the Reels players (session relay, native budget). Tests pass
/// fakes.
final FutureProvider<PlayerService Function()?> reelsPlayerFactoryProvider =
    FutureProvider<PlayerService Function()?>(
      (Ref ref) => ref.watch(previewPlayerServiceFactoryProvider.future),
    );

/// Most Reels players holding a native player at once: the device-class
/// limit shared with every player (ADR-08), at most 3. Unknown device
/// counts as low (2). D61: "Preload next videos" Off keeps only the
/// current reel live (1), which also stops the pool preloading
/// neighbours; device caps are 2–5, so 1 can only come from that setting.
/// Tests override.
final Provider<int> reelsMaxLivePlayersProvider = Provider<int>((Ref ref) {
  if (ref.watch(preloadNextProvider) == PreloadVideos.off) return 1;
  final DeviceClass device =
      ref.watch(deviceClassProvider).value ?? DeviceClass.low;
  return device.liveControllerCap < ReelsPoolPolicy.poolSize
      ? device.liveControllerCap
      : ReelsPoolPolicy.poolSize;
});

/// Clock of the controls auto-hide timer (milliseconds); tests override.
final Provider<NowMs> reelsClockProvider = Provider<NowMs>(
  (Ref ref) =>
      () => DateTime.now().millisecondsSinceEpoch,
);

/// Reels of the active server. Kept for the app run so the list, sort,
/// filter and position survive leaving the screen; a server switch
/// starts a new one (prefs are stored per server).
final Provider<ReelsRuntime> reelsRuntimeProvider = Provider<ReelsRuntime>((
  Ref ref,
) {
  final StashServer? server = ref.watch(activeServerProvider);
  final ReelsRuntime runtime = ReelsRuntime(
    source: () => ref.read(reelsSourceProvider),
    store: server == null ? null : ReelsPrefsStore(server.id),
    now: ref.read(reelsClockProvider),
    log: ref.read(loggerProvider),
    forYou: (ReelsPageRequest req) =>
        reelsForYouPage(ref.read(forYouServiceProvider), req),
    prefetch: () => _sessionRelay(ref),
  );
  // Kept across sessions of a server, so a rejected sign-in is read again
  // when the next session opens (a new sign-in). Nothing else reloads.
  ref.listen<ReelsSource?>(reelsSourceProvider, (_, ReelsSource? next) {
    // While the next session opens, the source is still the old one's.
    if (next == null || ref.read(serverSessionProvider).isLoading) return;
    final Failure? failed = runtime.loadFailure;
    if (failed != null && isAuthRecoveryFailure(failed)) {
      unawaited(runtime.retry());
    }
  });
  // The runtime's dispose leaves the screen (watch tracker, players). That
  // reaches providers again (the activity sender reads its writer, settings
  // and policy), which Riverpod forbids inside a life-cycle: run it right
  // after the one that disposed this provider.
  ref.onDispose(() {
    unawaited(Future<void>.microtask(runtime.dispose));
  });
  return runtime;
});

/// The session relay for video start pre-fetches (D44.3) when the player
/// wiring has made one; never started from here (Reels opens it through
/// its player factory), and null once this provider is gone.
VideoStartPrefetch? _sessionRelay(Ref ref) {
  try {
    return ref.exists(mediaRelayProvider)
        ? ref.read(mediaRelayProvider).value
        : null;
  } catch (_) {
    return null; // Disposed (screen left while a pass was running).
  }
}

/// A Reels page from the shared "For you" engine (D36.3): scenes only,
/// [ReelsPageRequest.perPage] of them; a full load starts over.
Future<Result<List<SceneCard>>> reelsForYouPage(
  ForYouService? service,
  ReelsPageRequest req,
) async {
  if (service == null) return const Err<List<SceneCard>>(CancelledFailure());
  // The saved filter, quick toggles and picks reach the server through the
  // scope, so every page comes from matching scenes only.
  final ForYouScope scope = ForYouScope(
    sceneFilter: req.sceneFilterInput,
    ids: req.ids,
  );
  if (scope.active && service is! ForYouScopedService) {
    // Only test fakes lack scope support; they get unfiltered pages.
    debugPrint('reelsForYouPage: service cannot take a scope; filters ignored');
  }
  final Result<List<FeedItem>> r =
      service is ForYouScopedService && scope.active
      ? await (service as ForYouScopedService).nextScoped(
          ForYouConsumer.reels,
          pageSize: req.perPage,
          scope: scope,
          restart: !req.append,
        )
      : await service.next(
          ForYouConsumer.reels,
          pageSize: req.perPage,
          restart: !req.append,
        );
  return r.map(
    (List<FeedItem> items) => <SceneCard>[
      for (final FeedItem i in items) ?i.scene,
    ],
  );
}
