/// What the player screen needs from the service layer: a way to get a
/// [PlayerService] for a scene (the session pool) and the device's direct
/// play support for the stream decision.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../service/default_player_service.dart';
import '../service/native_player_budget.dart';
import '../service/player_pool.dart';
import '../service/player_providers.dart';
import '../service/player_service.dart';

/// Hands out player services by scene id. The real one is the session
/// [PlayerPool]; tests pass fakes.
abstract interface class PlayerLease {
  /// Service for [sceneId] (created when missing).
  PlayerService acquire(String sceneId);

  /// Disposes the service of [sceneId].
  Future<void> release(String sceneId);

  /// Holds of [sceneId] right now (0 when none). A screen closing reads it
  /// before it releases, to tell whether another screen still holds it.
  int holders(String sceneId);
}

/// A lease that can take in a player already playing the scene (the
/// Feed's inline preview handed to the full player, D71.5).
abstract interface class PlayerLeaseAdopt {
  /// Makes [live] the service of [sceneId], held like one that was
  /// acquired.
  PlayerService adopt(String sceneId, PlayerService live);

  /// Ends one hold of [sceneId] like [PlayerLease.release], but hands the
  /// service out undisposed when it was the last hold (to give a Feed
  /// card its player back); null when others still hold it.
  PlayerService? detach(String sceneId);
}

/// [PlayerLease] over the session pool (live-player cap per device class).
class PoolPlayerLease implements PlayerLease, PlayerLeaseAdopt {
  PoolPlayerLease(this.pool);

  final PlayerPool pool;

  /// Holders per scene id. The same scene can be held by two player
  /// screens at once (closed one still saving, new one opened on the same
  /// scene): the pool hands both the same service, so it is disposed only
  /// when the last holder releases it. Without this the closing screen's
  /// late release disposed the new screen's player (it never played).
  final Map<String, int> _holds = <String, int>{};

  @override
  PlayerService acquire(String sceneId) {
    pool.currentId = sceneId;
    _holds[sceneId] = (_holds[sceneId] ?? 0) + 1;
    return pool.acquire(sceneId);
  }

  @override
  PlayerService adopt(String sceneId, PlayerService live) {
    pool.currentId = sceneId;
    _holds[sceneId] = (_holds[sceneId] ?? 0) + 1;
    if (live is DefaultPlayerService) {
      // It was a preview: now an explicit play (the budget's pre-emption
      // must not stop it for another preview).
      live.priority = PlayerPriority.foreground;
    }
    return pool.adopt(sceneId, live);
  }

  @override
  PlayerService? detach(String sceneId) {
    final int left = (_holds[sceneId] ?? 1) - 1;
    if (left > 0) {
      _holds[sceneId] = left;
      return null;
    }
    _holds.remove(sceneId);
    return pool.take(sceneId);
  }

  @override
  int holders(String sceneId) => _holds[sceneId] ?? 0;

  @override
  Future<void> release(String sceneId) {
    final int left = (_holds[sceneId] ?? 1) - 1;
    if (left > 0) {
      _holds[sceneId] = left;
      return Future<void>.value();
    }
    _holds.remove(sceneId);
    return pool.release(sceneId);
  }
}

/// Lease for the active session; null without a server.
final FutureProvider<PlayerLease?> playerLeaseProvider =
    FutureProvider<PlayerLease?>((Ref ref) async {
      final PlayerPool? pool = await ref.watch(playerPoolProvider.future);
      return pool == null ? null : PoolPlayerLease(pool);
    });
