/// Riverpod wiring of the video start cache (D44.3): one cache object per
/// active server (its own folder under one app-wide budget root) and the
/// size setting applied live. The app is local-only (D61), so pre-fetches
/// are never throttled by the network.
library;

import 'dart:async';
import 'dart:io' show Directory;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/media/image_disk_cache.dart';
import '../../data/media/network_metering.dart';
import '../../data/media/video_start_cache.dart';
import '../../features/settings/prefs/app_preferences.dart'
    show videoStartCacheLimitBytesProvider;
import 'session_providers.dart';

/// Root of the video start caches under the platform cache directory
/// (`video_start/<serverId>/`). Tests override it with a temp directory.
final Provider<Future<Directory> Function()> videoStartCacheRootProvider =
    Provider<Future<Directory> Function()>(
      (Ref ref) =>
          () async => Directory(
            '${(await getApplicationCacheDirectory()).path}/video_start',
          ),
    );

/// Network cost reader (tests override it).
final Provider<NetworkMetering> networkMeteringProvider =
    Provider<NetworkMetering>((Ref ref) => NetworkMetering());

/// Video start cache of the active server; null without a server. The
/// size setting (default 250 MB, 0 = off) applies at once without a
/// rebuild; a lower size evicts now. Closed when the server changes.
final Provider<VideoStartCache?> videoStartCacheProvider =
    Provider<VideoStartCache?>((Ref ref) {
      final String? server = ref.watch(
        activeServerProvider.select((s) => s?.id),
      );
      if (server == null) return null;
      final Future<Directory> Function() root = ref.watch(
        videoStartCacheRootProvider,
      );
      final int limit = ref.read(videoStartCacheLimitBytesProvider);
      final VideoStartCache cache = VideoStartCache(
        directory: () async =>
            ImageDiskCache.serverDirectory(await root(), server),
        budgetRoot: root,
        maxBytes: limit,
      );
      // Off (0 MB) at start: the cache is never opened for use, so empty
      // what an earlier run stored now (review P2-4).
      if (limit == 0) {
        unawaited(cache.setMaxBytes(0).catchError((Object _) {}));
      }
      ref.listen<int>(videoStartCacheLimitBytesProvider, (int? _, int bytes) {
        unawaited(cache.setMaxBytes(bytes).catchError((Object _) {}));
      });
      ref.onDispose(cache.close);
      return cache;
    });

/// Always true: the video start cache always pre-fetches, metered network
/// or not (D61: the app is local-only). Kept for the media relay's
/// pre-fetch wiring.
final Provider<Future<bool> Function()> videoStartPrefetchAllowedProvider =
    Provider<Future<bool> Function()>((Ref ref) => () async => true);

/// Deletes the cached video starts of [serverId] (server deleted with its
/// local data); later writes of its closed cache objects are dropped
/// (R06). Never throws.
Future<void> wipeServerVideoStarts(Ref ref, String serverId) async {
  try {
    final Directory root = await ref.read(videoStartCacheRootProvider)();
    await VideoStartCache.wipeServer(root, serverId);
  } catch (_) {
    // No cache directory on this platform / in this test.
  }
}
