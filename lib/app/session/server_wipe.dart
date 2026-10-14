import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/result.dart';
import '../../data/connection/server_registry.dart';
import '../../data/local/json_snapshot_store.dart'
    show
        JsonSnapshotStore,
        forgetSignInSnapshots,
        unwipeSnapshotServer,
        wipedSnapshotsGone;
import 'feed_index_wipe.dart'
    show serverFeedFileLeft, serverFeedFilesGone, wipeServerFeedIndex;
import 'image_providers.dart' show wipeServerImages;
import 'snapshot_providers.dart' show jsonSnapshotStoreProvider;
import 'video_start_providers.dart' show wipeServerVideoStarts;

// D221: a server deleted with "wipe local data" leaves nothing that could
// show its content again. What is wiped, per server id:
//  - preferences under `servers/<id>/` (ServerRegistry.wipeServerData):
//    Feed instant cache, play queue, sort memory, hub modules, recent
//    galleries / scenes, search history, edit drafts, recent tags, image
//    filters, playlists, reels settings, moved-server fingerprint, the
//    D222 identity record;
//  - snapshot files (wipedSnapshotNames): home-foryou, favorites,
//    task-sends, task-pairs, gallery-covers, folder-tree, library-counts;
//  - the image cache (images/<id>/), the video-start cache
//    (video_start/<id>/), the Feed index and user files (feed/).
// The server's id stays in ServerRegistry.wipedKey until it is added
// again or one start sweep wiped it and saw its snapshot and Feed files
// gone: a write that lands after the wipe
// (a Feed torn down late, the background Feed work in its own isolate, an
// app killed half way) is wiped again at the next start and before the
// server is added again. After a start no session of it exists, and the
// background Feed work re-checks the server before every write
// (`feedWorkServerWanted`), so nothing writes for it any more.

/// Wipes [serverId]'s files (snapshots, images, video starts, Feed files).
/// Never throws; false when it could not run to the end. True does NOT
/// mean every file is gone: each wipe inside swallows its own errors (a
/// file that would not delete). [serverFilesGone] checks that.
Future<bool> wipeServerFiles(Ref ref, String serverId) async {
  try {
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    await Future.wait(<Future<void>>[
      forgetSignInSnapshots(store, serverId, wipe: true),
      wipeServerImages(ref, serverId),
      wipeServerVideoStarts(ref, serverId),
      wipeServerFeedIndex(ref, serverId),
    ]);
    return true;
  } catch (_) {
    // Disposed meanwhile: the next start wipes again.
    return false;
  }
}

/// Whether the files of [serverId] that can be checked are gone after a
/// wipe: its snapshot files ([wipedSnapshotsGone]) and its Feed index and
/// user files with their companions ([serverFeedFilesGone]). The image and
/// video-start caches are NOT checked here. Never throws; false when a
/// check could not be made.
Future<bool> serverFilesGone(Ref ref, String serverId) async {
  try {
    return await wipedSnapshotsGone(
          ref.read(jsonSnapshotStoreProvider),
          serverId,
        ) &&
        await serverFeedFilesGone(ref, serverId);
  } catch (_) {
    return false;
  }
}

/// At start: wipes again what a wiped server may have left behind (see
/// above), then drops it from the wiped list (N2) when the preferences
/// wipe went through, the file wipe ran to the end and the snapshot and
/// Feed files are seen to be gone ([serverFilesGone]); otherwise it stays
/// listed for the next start. An id that is a saved server again (its
/// delete did not go through) leaves the wiped list.
///
/// Every step, that one included, asks the registry afresh whether the id
/// is still listed and whether it is saved: a save and a delete wait for
/// this sweep, and [servers] (the start-time copy) is never acted on. A
/// server list that cannot be read leaves the id as it is.
Future<void> finishServerWipes(
  Ref ref,
  ServerRegistry registry,
  ServerRegistryState servers,
) async {
  // Null: not listed any more, or the server list could not be read.
  Future<bool?> savedNow(String id) async {
    if (!(await registry.wipedIds()).contains(id)) return null;
    final ServerRegistryState? now = (await registry.load()).valueOrNull;
    return now == null ? null : now.byId(id) != null;
  }

  Future<bool> stillWiped(String id) async => await savedNow(id) == false;
  for (final String id in await registry.wipedIds()) {
    final bool? saved = await savedNow(id);
    if (saved == null) continue;
    if (saved) {
      await registry.unmarkWiped(id);
      continue;
    }
    final Result<void> prefs = await registry.wipeServerData(id);
    if (!await stillWiped(id)) continue;
    final bool files = await wipeServerFiles(ref, id);
    if (prefs.isOk &&
        files &&
        await serverFilesGone(ref, id) &&
        await stillWiped(id)) {
      await registry.unmarkWiped(id);
    }
  }
}

/// [serverId] is being saved: when it was deleted with its local data, all
/// of that is wiped again first (D221), then it takes writes once more.
/// An Err leaves it in the wiped list and the save must stop: a failed
/// preferences wipe, or a Feed file seen to be still on disk after the
/// file wipe ([serverFeedFileLeft]). The image and video-start caches and
/// the snapshot files are not checked here.
///
/// [sweep] is the start sweep ([finishServerWipes]) still running: it is
/// waited for first, so it never wipes or marks a server saved meanwhile.
Future<Result<void>> wipeBeforeAddingBack(
  Ref ref,
  ServerRegistry registry,
  String serverId, {
  Future<void>? sweep,
}) async {
  if (sweep != null) {
    try {
      await sweep;
    } catch (_) {
      // A failed sweep leaves the id listed: wiped below.
    }
  }
  final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
  if (!(await registry.wipedIds()).contains(serverId)) {
    unwipeSnapshotServer(store, serverId);
    return const Ok<void>(null);
  }
  final Result<void> prefs = await registry.wipeServerData(serverId);
  if (prefs case Err<void>(:final failure)) return Err<void>(failure);
  await wipeServerFiles(ref, serverId);
  // The added-back server opens its Feed files at once: one that is seen
  // to be still there (its delete failed quietly) would show the old
  // likes, For you learning or index. "Cannot check" lets the save go on.
  // A snapshot needs no such gate: one that cannot be deleted is emptied.
  if (await serverFeedFileLeft(ref, serverId)) {
    return const Err<void>(
      UnknownFailure('Could not wipe local server data (a Feed file is left)'),
    );
  }
  final Result<bool> unmarked = await registry.unmarkWiped(serverId);
  if (unmarked case Err<bool>(:final failure)) return Err<void>(failure);
  unwipeSnapshotServer(store, serverId);
  return const Ok<void>(null);
}
