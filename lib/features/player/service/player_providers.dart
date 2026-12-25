/// Riverpod wiring for the player (ADR-02, ADR-08 Amendment 1). The relay,
/// the service factory and the pool are session-scoped: they rebuild when
/// the active [ServerSession] changes and are closed/disposed with it.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/video_start_providers.dart';
import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../../data/connection/tls_trust.dart';
import '../../../data/media/video_start_cache.dart';
import '../../image/state/screen_wake.dart';
import '../domain/stream_fallback.dart';
import '../relay/media_relay.dart';
import 'default_player_service.dart';
import 'native_player_budget.dart';
import 'platform_player_backend.dart';
import 'player_backend.dart';
import 'player_pool.dart';
import 'player_service.dart';

/// Native player backend (the video_player plugin's platform interface,
/// ExoPlayer on Android; `platform_player_backend.dart`). Override with a
/// fake in tests.
final Provider<PlayerBackend> playerBackendProvider = Provider<PlayerBackend>(
  (Ref ref) => PlatformPlayerBackend(),
);

/// Device class from runtime memory info; decides the live-player cap.
final FutureProvider<DeviceClass> deviceClassProvider =
    FutureProvider<DeviceClass>(
      (Ref ref) async => classifyDeviceMemory(await readTotalMemoryBytes()),
    );

/// Every service shares one counting backend, so the device-class cap
/// holds for native players, not only for services (E11).
final FutureProvider<NativePlayerBudget> nativePlayerBudgetProvider =
    FutureProvider<NativePlayerBudget>((Ref ref) async {
      final DeviceClass device = await ref.watch(deviceClassProvider.future);
      return NativePlayerBudget(
        ref.watch(playerBackendProvider),
        cap: device.liveControllerCap,
      );
    });

/// Loopback media relay for the active session, or null when no session is
/// open. Closed when the session closes (server switch, delete, sign-out).
final FutureProvider<MediaRelay?> mediaRelayProvider =
    FutureProvider<MediaRelay?>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null || session.isDisposed) return null;
      MediaRelay? relay;
      ref.onDispose(() => relay?.close());
      final Result<String?> key = session.keyWithheld
          ? const Ok<String?>(null)
          : await ref
                .read(credentialStoreProvider)
                .readApiKey(session.server.id);
      if (!ref.mounted) return null;
      final RedactingLogger log = ref.read(loggerProvider);
      final VideoStartCache? startCache = ref.read(videoStartCacheProvider);
      // The start cache's index is read now, so a player open knows a
      // miss without asking (investigation F7).
      unawaited(startCache?.warm());
      relay = await MediaRelay.start(
        sessionBase: session.server.address.base,
        apiKey: key.valueOrNull,
        proxyHeaders: session.proxyHeaders,
        trust: trustFor(
          session.server.address.base,
          session.server.trustedCertSha256,
        ),
        log: log,
        // D44.3: the active server's video start cache (its own folder).
        startCache: startCache,
        prefetchAllowed: ref.read(videoStartPrefetchAllowedProvider),
      );
      if (!ref.mounted || session.isDisposed) {
        await relay.close();
        return null;
      }
      // A relay whose worker died is replaced, so playback never stays
      // broken for the rest of the session.
      final MediaRelay started = relay;
      unawaited(
        started.died.then((_) {
          if (!started.isClosed && ref.mounted) {
            log.warn('Media relay stopped; starting a new one');
            ref.invalidateSelf();
          }
        }),
      );
      return relay;
    }, retry: (int count, Object error) =>
        // Like Riverpod's default: a dependency's cached error
        // (ProviderException) and programming errors are not retried.
        error is Error || error is ProviderException
            ? null
            : quietRetryDelay(count));

/// Whether the relay starts when a session opens ([mediaRelayWarmUp]).
/// The app turns it on (`main.dart`); tests leave it off so no relay
/// isolate starts unless a test asks for one.
final Provider<bool> mediaRelayWarmUpEnabledProvider = Provider<bool>(
  (Ref ref) => false,
);

/// Starts the session's relay (and reads its start cache index) as soon
/// as the session opens, instead of on the first play (investigation F10:
/// 50-250 ms off the first play of a session). Listened to by the app for
/// its whole life; a new session starts a new relay. Cost: one idle
/// isolate (about 2-4 MB) per open session.
final Provider<void> mediaRelayWarmUp = Provider<void>((Ref ref) {
  if (!ref.watch(mediaRelayWarmUpEnabledProvider)) return;
  ref.listen<AsyncValue<MediaRelay?>>(mediaRelayProvider, (_, _) {});
});

/// Creates player services bound to the session relay; null without a
/// session.
final FutureProvider<PlayerService Function()?> playerServiceFactoryProvider =
    FutureProvider<PlayerService Function()?>((Ref ref) async {
      final MediaRelay? relay = await ref.watch(mediaRelayProvider.future);
      if (relay == null) return null;
      final PlayerBackend backend = await ref.watch(
        nativePlayerBudgetProvider.future,
      );
      final RedactingLogger log = ref.read(loggerProvider);
      final ScreenWakeHolds screen = ref.read(screenWakeHoldsProvider);
      return () => DefaultPlayerService(
        backend: backend,
        router: relay,
        log: log,
        wake: screen.hold(),
      );
    });

/// Session-scoped player pool with the device-class live-player cap and
/// preload depth D=5. Every player is disposed with the session.
final FutureProvider<PlayerPool?> playerPoolProvider =
    FutureProvider<PlayerPool?>((Ref ref) async {
      final PlayerService Function()? create = await ref.watch(
        playerServiceFactoryProvider.future,
      );
      if (create == null) return null;
      final DeviceClass device = await ref.watch(deviceClassProvider.future);
      final PlayerPool pool = PlayerPool(
        liveCap: device.liveControllerCap,
        create: create,
        budget: await ref.watch(nativePlayerBudgetProvider.future),
      );
      ref.onDispose(pool.dispose);
      return pool;
    });

/// [playerServiceFactoryProvider] for preview players (Feed, wall and
/// Reels): their native players give way when the user starts playback
/// in the player screen at the device's live-player cap.
final FutureProvider<PlayerService Function()?>
previewPlayerServiceFactoryProvider =
    FutureProvider<PlayerService Function()?>((Ref ref) async {
      final PlayerService Function()? create = await ref.watch(
        playerServiceFactoryProvider.future,
      );
      if (create == null) return null;
      return () => asPreviewPlayer(create());
    });

/// [previewPlayerServiceFactoryProvider] for previews that never have
/// sound (cards, the wall): they leave other apps' audio playing.
final FutureProvider<PlayerService Function()?>
previewPlayerServiceFactoryProviderNoFocus =
    FutureProvider<PlayerService Function()?>((Ref ref) async {
      final PlayerService Function()? create = await ref.watch(
        previewPlayerServiceFactoryProvider.future,
      );
      if (create == null) return null;
      return () {
        final PlayerService s = create();
        if (s is DefaultPlayerService) s.silent = true;
        return s;
      };
    });

/// Marks [s] as a preview player (pre-empted by an explicit play).
PlayerService asPreviewPlayer(PlayerService s) {
  if (s is DefaultPlayerService) s.priority = PlayerPriority.preview;
  return s;
}
