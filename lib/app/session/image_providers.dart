import 'dart:async';
import 'dart:io' show Directory;

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../core/result.dart';
import '../../data/connection/tls_trust.dart';
import '../../data/media/image_disk_cache.dart';
import '../../data/media/session_images.dart';
import '../../data/models/edit/edit_snapshot.dart' show EditEntity;
import '../../features/edit/state/edit_events.dart';
import '../../features/settings/prefs/app_preferences.dart'
    show imageCacheLimitBytesProvider;
import 'server_back.dart';
import 'server_session.dart';
import 'session_providers.dart';

/// Root of the image disk caches under the platform cache directory; each
/// server has its own folder below it (A10). Tests override it with a
/// temp directory.
final Provider<Future<Directory> Function()> imageCacheRootProvider =
    Provider<Future<Directory> Function()>(
      (Ref ref) =>
          () async => Directory(
            '${(await getApplicationCacheDirectory()).path}/images',
          ),
    );

/// Image disk cache of the active server, in that server's own folder
/// (`images/<serverId>/`), so thumbnails never cross servers and deleting
/// a server with its data removes them. The least-recently-used budget
/// (Settings > Cache, default 250 MB, D44) is one for the whole app: it
/// covers every server's folder and
/// the oldest thumbnails go first whichever server they belong to (R3-9).
/// Null without a server. Tests override it (a temp directory or null).
final Provider<ImageDiskCache?>
imageDiskCacheProvider = Provider<ImageDiskCache?>((Ref ref) {
  final String? server = ref.watch(activeServerProvider.select((s) => s?.id));
  if (server == null) return null;
  final Future<Directory> Function() root = ref.watch(imageCacheRootProvider);
  final ImageDiskCache cache = ImageDiskCache(
    directory: () async {
      final Directory r = await root();
      await ImageDiskCache.dropUnscopedFiles(r);
      return ImageDiskCache.serverDirectory(r, server);
    },
    maxBytes: ref.read(imageCacheLimitBytesProvider),
    budgetRoot: root,
    // R64: full images may fill at most 60% of a full cache, so viewing
    // many camera photos keeps the grids' thumbnails on disk.
    largeEntryBytes: kImageDiskLargeEntryBytes,
  );
  // The index scan runs now, while the first screens load, not in front
  // of the first image written (review r1 #8).
  unawaited(cache.warm());
  // Settings > Cache > Image cache size (D44: default 250 MB, max 500 MB)
  // applies at once without rebuilding the cache (and so the image
  // loader, whose keys would change, R03): a lower size evicts now.
  ref.listen<int>(imageCacheLimitBytesProvider, (int? _, int bytes) {
    unawaited(cache.setMaxBytes(bytes).catchError((Object _) {}));
  });
  return cache;
});

/// Deletes the cached images of [serverId] (server deleted with its local
/// data). Never throws: a cache that can't be reached has nothing to wipe.
Future<void> wipeServerImages(Ref ref, String serverId) async {
  try {
    final Directory root = await ref.read(imageCacheRootProvider)();
    await ImageDiskCache.wipeServer(root, serverId);
  } catch (_) {
    // No cache directory on this platform / in this test.
  }
}

/// Image loader for the active session; null when no server is open.
/// Tests override it with null (placeholders) or a loader over a fake
/// client.
///
/// One loader per session/credential generation (R03): a reconnect or a
/// credential change builds a new loader whose image keys never match the
/// old one's, so no card is served by a closed loader's pending stream.
/// The disk cache (per server) is shared, so offline thumbnails survive.
///
/// An edit of an item that has a picture (scene cover, performer, studio,
/// tag or group image) invalidates that item's images (R04): the next load
/// asks the server instead of the disk copy, since the file can change
/// behind an unchanged URL. O(1) per edited item; nothing else is dropped.
///
/// Media rework R4a: the loader's retries follow the session's
/// reachability (no timer retries while offline), everything failing is
/// asked for again when the server comes back, and retries pause while
/// the app is in the background.
final Provider<SessionImageLoader?> sessionImageLoaderProvider =
    Provider<SessionImageLoader?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      if (session == null) return null;
      // Pictures keep idle sockets 60 s; GraphQL stays at 15 s. A test
      // factory override applies to both.
      final ServerHttpClientFactory base = ref.read(
        serverHttpClientFactoryProvider,
      );
      final http.Client client =
          (identical(base, createServerHttpClient)
          ? createPictureHttpClient
          : base)(
            trust: trustFor(
              session.server.address.base,
              session.server.trustedCertSha256,
            ),
          );
      Future<String?>? key;
      final SessionImageLoader loader = SessionImageLoader(
        media: session.entities.media,
        client: client,
        diskCache: ref.watch(imageDiskCacheProvider),
        serverOrigins: session.server.allOrigins,
        proxyHeaders: session.proxyHeaders,
        apiKey: () => key ??= session.keyWithheld
            ? Future<String?>.value()
            : ref
                  .read(credentialStoreProvider)
                  .readApiKey(session.server.id)
                  .then((Result<String?> r) => r.valueOrNull),
        isOnline: () => session.connectivity.isOnline,
      );
      ref.onDispose(loader.close);
      ref.listen<int>(serverBackCountProvider, (int? _, int _) {
        loader.serverBack();
      });
      final AppLifecycleListener? life = _lifecycleFor(loader);
      if (life != null) ref.onDispose(life.dispose);
      ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
        if (e == null || e.type != EditEventType.updated) return;
        final String? path = imagePathOf(e.kind);
        if (path == null) return;
        for (final String id in e.ids.isEmpty ? <String>{e.id} : e.ids) {
          loader.invalidateEntity(path, id);
        }
      });
      return loader;
    });

/// First path segment of the server's image URLs of [kind]
/// (`/performer/<id>/image`, `/scene/<id>/screenshot`, …), or null for
/// kinds whose pictures an edit does not change.
String? imagePathOf(EditEntity kind) => switch (kind) {
  EditEntity.scene => 'scene',
  EditEntity.performer => 'performer',
  EditEntity.studio => 'studio',
  EditEntity.tag => 'tag',
  EditEntity.group => 'group',
  EditEntity.gallery || EditEntity.image || EditEntity.marker => null,
};

/// Pauses [loader]'s retries while the app is hidden or paused and resumes
/// them (asking for what failed again) when it is back (N2-7). Null where
/// no widgets binding exists (plain unit tests).
AppLifecycleListener? _lifecycleFor(SessionImageLoader loader) {
  try {
    return AppLifecycleListener(
      onHide: loader.pauseRetries,
      onPause: loader.pauseRetries,
      onResume: loader.resumeRetries,
    );
  } catch (_) {
    return null;
  }
}
