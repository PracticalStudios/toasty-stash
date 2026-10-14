import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart';
import '../../../data/connection/stash_server.dart' show StashServer;
import '../../../data/local/json_snapshot_store.dart' show JsonSnapshotStore;
import '../data/folder_tree_cache.dart';

/// The credentials revision re-exposed as a dependency. The cache provider
/// watches this instead of [credentialsRevisionProvider] itself: a provider
/// cannot listen to a provider it also watches directly (the watched rebuild
/// swallows the listener), and the cache provider must listen to drop the
/// stored tree on a credentials change.
final Provider<int> _credentialsRevisionDependencyProvider = Provider<int>(
  (Ref ref) => ref.watch(credentialsRevisionProvider),
);

/// The folder tree cache of the active server (D107 task scope picker): in
/// memory for the session, and the last tree on disk per server.
///
/// The provider is rebuilt when the active server changes and when saved
/// credentials change (delete, sign-out), so the new state starts empty and
/// one server's tree is never served for another. The disk entry is read
/// by [FolderTreeCache.hydrate] each time the picker opens.
///
/// Kept alive (not autoDispose) so the credentials listener below also
/// clears the disk copy when the picker is not open; it holds no levels
/// then: the picker calls [FolderTreeCache.release] when it closes, which
/// writes what changed and drops the levels from memory (r1 P2-2).
final Provider<FolderTreeCache> folderTreeCacheProvider =
    Provider<FolderTreeCache>((Ref ref) {
      final String? server = ref.watch(
        activeServerProvider.select((StashServer? s) => s?.id),
      );
      ref.watch(_credentialsRevisionDependencyProvider);
      final JsonSnapshotStore store = ref.watch(jsonSnapshotStoreProvider);
      final FolderTreeCache cache = FolderTreeCache(
        store: store,
        serverId: server,
      );
      // A credentials change (sign-out, key regenerated) rebuilds this
      // cache for the same server: the old session's listings must not stay
      // on disk for the new (empty) cache to hydrate. A server switch leaves
      // the revision alone, so its snapshot is kept (the point of per-server
      // persistence).
      ref.listen<int>(credentialsRevisionProvider, (int? _, int _) {
        cache.discard();
      });
      ref.onDispose(cache.close);
      return cache;
    });

/// D118.3: whether the task pages and the picker fetch the whole folder tree
/// in the background ([FolderTreeCache.crawl]). On in the app; tests of the
/// opened-levels behaviour turn it off.
final Provider<bool> folderTreeCrawlProvider = Provider<bool>(
  (Ref ref) => true,
);
