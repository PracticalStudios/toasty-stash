/// A play the app reported, written into the Feed index at once (D231).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../index/feed_index_store.dart';
import 'feed_providers.dart';

/// The server just counted a play of [sceneId] on [serverId] and answered
/// with [playCount]: the row in that server's Feed index gets the count
/// and the time, so the next For you start ranks with it (the profile
/// reads played scenes from the index) without waiting for a play sync.
///
/// Only into an index that is open and is [serverId]'s: nothing is opened
/// or created for it (a server being deleted keeps no new file, D221), and
/// a play of another server's scene never lands here. A scene the index
/// does not hold, a busy or closed index: skipped, the play sync brings it.
/// One statement by primary key; nothing on screen is told.
Future<void> recordFeedPlay(
  Ref ref,
  String serverId,
  String sceneId,
  int playCount,
) async {
  final int? id = int.tryParse(sceneId);
  if (id == null) return;
  try {
    if (!ref.mounted || !ref.exists(feedIndexStoreProvider)) return;
    final FeedIndexStore? store = await ref.read(feedIndexStoreProvider.future);
    if (store == null || !ref.mounted) return;
    // Like `settledFeedIndexStore`: a store without an id is a test's.
    if (store.serverId != null && store.serverId != serverId) return;
    await store.recordPlay(
      id,
      playCount,
      DateTime.fromMillisecondsSinceEpoch(
        ref.read(feedClockProvider).nowMs(),
        isUtc: true,
      ),
    );
  } catch (_) {
    // Busy, closed or gone: the play sync reads it from the server.
  }
}
