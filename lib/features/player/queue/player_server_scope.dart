/// Which server the player's local state belongs to (FEATURE-PARITY A10):
/// the play queue, local resume points and blocked play-history writes are
/// all kept per server id, so nothing crosses from one server to another.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../data/connection/stash_server.dart';

/// Id of the active server, or null when none is open. Tests override it.
final Provider<String?> playbackServerIdProvider = Provider<String?>(
  (Ref ref) => ref.watch(activeServerProvider)?.id,
);

/// Ids of the configured servers, or null while the list is not loaded.
/// Player state kept for a server that is no longer listed (deleted) is
/// dropped.
final Provider<Set<String>?> knownServerIdsProvider = Provider<Set<String>?>((
  Ref ref,
) {
  final List<StashServer>? servers = ref.watch(
    serversProvider.select((AsyncValue<ServersState> s) => s.value?.servers),
  );
  return servers == null
      ? null
      : <String>{for (final StashServer s in servers) s.id};
});
