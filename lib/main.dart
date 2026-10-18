import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/launch/launch_reveal.dart';
import 'app/session/server_identity.dart';
import 'app/session/session_providers.dart';
import 'app/session/snapshot_providers.dart';
import 'features/feed/work/feed_index_worker.dart';
import 'features/player/service/player_providers.dart'
    show mediaRelayWarmUpEnabledProvider;
import 'ui/media/image_cache_budget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Owner 2026-10-18: the splash stays until the first screen is ready
  // (at most LaunchReveal.holdCap longer), then reveals it in place.
  LaunchReveal.hold();
  // D71.5 r3 B5: the decoded-image cache sized from the display.
  ImageCacheBudget.apply();
  runApp(
    ProviderScope(
      overrides: [
        // B2-8: schema probe answers survive a cold start.
        schemaSnapshotStoreProvider.overrideWithValue(appSchemaSnapshotStore()),
        // Bandwidth r1 #6: the last Home page and favorites survive a start.
        jsonSnapshotStoreProvider.overrideWithValue(appJsonSnapshotStore()),
        // B2-2 (ADR-09): Feed index work continues in the background.
        feedWorkSchedulerProvider.overrideWithValue(WorkmanagerFeedScheduler()),
        // Watch-start F10: the media relay starts with the session.
        mediaRelayWarmUpEnabledProvider.overrideWithValue(true),
        // D222: a server's identity is read from the server itself.
        serverIdentityProbeProvider.overrideWith(
          (Ref ref) => HttpServerIdentityProbe(
            ref.watch(serverHttpClientFactoryProvider),
          ),
        ),
      ],
      child: const ChampApp(),
    ),
  );
}
