/// D242: where the per-server pending queues ([FeedPendingQueues]) are kept
/// on the device: one entry per server in the app's snapshot store
/// ([feedPendingSnapshotName]; one JSON file per server under the app
/// support folder's `snapshots/`, written to a temporary file and renamed,
/// so a killed app never leaves half a file). Like the other snapshot
/// files it stays on the device: never sent anywhere, and the app's data
/// is not backed up (`android:allowBackup="false"`). Deleted with its
/// server ([FeedPendingQueues.clearServer]); a wiped server's entry takes
/// no write (D221).
///
/// Cost: written after a change of a queue (a like, edit or replay of a
/// server whose saved state could not be read or saved), one write for the
/// changes of one moment (encoded on the UI isolate: a few ms at the
/// cap), read once per server per app run. The cap (200 own edits, 200
/// items or For you edits) counts one item's like / Meh steps as one, and
/// those steps are not capped: a file grows by about 1 KB per like or Meh
/// step (each keeps the card's light post) made while the state cannot be
/// read or saved, so its size is paced by the user, not bounded; up to
/// about twice that while taken entries wait for their save; usually a
/// few KB.
library;

import '../../../data/local/json_snapshot_store.dart';
import 'feed_pending_codec.dart';
import 'feed_pending_queues.dart';

/// Keeps the queues of a server on the device.
abstract interface class FeedPendingDisk {
  /// The edits kept for [serverId], in order (none when missing or
  /// damaged, D150). Throws when the file is there and could not be read
  /// (D242 r1 F5: the queues then leave it untouched until a read works).
  Future<List<PendingStateEdit>> load(String serverId);

  /// Replaces what is kept for [serverId] with [edits]. Throws when that
  /// is not known to have worked (D242 r1 F1).
  Future<void> save(String serverId, List<PendingStateEdit> edits);

  /// Removes what is kept for [serverId]. Throws when it may still be
  /// there (D242 r1 F1).
  Future<void> delete(String serverId);
}

/// [FeedPendingDisk] in a [JsonSnapshotStore] (its writes of one entry
/// run in order). Unlike the store's other users it hears of a write, a
/// delete or a read that failed: through [CheckedJsonSnapshotStore] (the
/// app's file store, whose plain calls stay quiet), or the store's own
/// throw (a test's fake).
class SnapshotFeedPendingDisk implements FeedPendingDisk {
  SnapshotFeedPendingDisk(this.store);

  final JsonSnapshotStore store;

  @override
  Future<List<PendingStateEdit>> load(String serverId) async {
    await snapshotWritesDone(store, feedPendingSnapshotName, serverId);
    final JsonSnapshotStore s = store;
    final Object? json = s is CheckedJsonSnapshotStore
        ? await s.readChecked(feedPendingSnapshotName, serverId)
        : await s.read(feedPendingSnapshotName, serverId);
    try {
      return decodePendingFile(json);
    } catch (_) {
      return const <PendingStateEdit>[]; // damaged (D150)
    }
  }

  @override
  Future<void> save(String serverId, List<PendingStateEdit> edits) {
    final String text = encodePendingFile(edits);
    final JsonSnapshotStore s = store;
    return queueSnapshotWriteChecked(
      s,
      feedPendingSnapshotName,
      serverId,
      () => s is CheckedJsonSnapshotStore
          ? s.writeChecked(feedPendingSnapshotName, serverId, EncodedJson(text))
          : s.write(feedPendingSnapshotName, serverId, EncodedJson(text)),
    );
  }

  @override
  Future<void> delete(String serverId) =>
      deleteSnapshotChecked(store, feedPendingSnapshotName, serverId);
}
