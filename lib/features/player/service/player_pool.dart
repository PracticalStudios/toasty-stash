/// Player pool: preload depth D=5 kept as ids, with a cap on live native
/// players chosen by device class (ADR-08: low ≤2, mid ≤3, high ≤5;
/// "preload depth is not the decoder budget").
library;

import 'dart:async';
import 'dart:io';

import 'native_player_budget.dart';
import 'player_service.dart';

/// Device class for the live-player cap.
enum DeviceClass {
  low(2),
  mid(3),
  high(5);

  const DeviceClass(this.liveControllerCap);

  /// Most native players prepared at once on this class.
  final int liveControllerCap;
}

/// Total-memory limits separating the classes. Configuration constants
/// (ADR-08 rollback note); to be confirmed on the baseline emulators.
class DeviceClassThresholds {
  const DeviceClassThresholds({
    this.lowBelowBytes = 4 * _gib,
    this.midBelowBytes = 8 * _gib,
  });

  static const int _gib = 1024 * 1024 * 1024;

  /// Below this total memory the device is [DeviceClass.low].
  final int lowBelowBytes;

  /// Below this (and not low) the device is [DeviceClass.mid].
  final int midBelowBytes;
}

/// Class from total device memory; unknown memory counts as low (safest).
DeviceClass classifyDeviceMemory(
  int? totalBytes, [
  DeviceClassThresholds t = const DeviceClassThresholds(),
]) {
  if (totalBytes == null || totalBytes <= 0) return DeviceClass.low;
  if (totalBytes < t.lowBelowBytes) return DeviceClass.low;
  if (totalBytes < t.midBelowBytes) return DeviceClass.mid;
  return DeviceClass.high;
}

/// `MemTotal` from `/proc/meminfo` in bytes (Android/Linux runtime memory
/// info), or null when unavailable. [text] replaces the file (tests).
Future<int?> readTotalMemoryBytes({String? text}) async {
  String content;
  if (text != null) {
    content = text;
  } else {
    try {
      content = await File('/proc/meminfo').readAsString();
    } catch (_) {
      return null;
    }
  }
  final RegExpMatch? m = RegExp(
    r'^MemTotal:\s+(\d+)\s*kB',
    multiLine: true,
  ).firstMatch(content);
  if (m == null) return null;
  return int.parse(m[1]!) * 1024;
}

/// Keeps at most [liveCap] prepared players, keyed by scene id.
///
/// Memory: O(Q) ids for the queue (held by the caller) + O(D) ids for the
/// preload window + at most [liveCap] native players. Each [sync] is
/// O(D + L) for L live players.
class PlayerPool {
  PlayerPool({
    required this.liveCap,
    required this.create,
    this.preloadDepth = defaultPreloadDepth,
    this.budget,
  }) : assert(liveCap >= 1);

  /// Native-player count shared by the services (E11); null in tests that
  /// use fake services.
  final NativePlayerBudget? budget;

  /// Native players alive now (services may briefly hold none while
  /// swapping, never two at the cap).
  int? get nativeLive => budget?.live;

  /// Handoff §5.6 preload depth.
  static const int defaultPreloadDepth = 5;

  final int liveCap;
  final int preloadDepth;

  /// Creates one player service.
  final PlayerService Function() create;

  /// Live players, least recently used first.
  /// Insertion-ordered (Dart map literals keep insertion order).
  final Map<String, PlayerService> _live = <String, PlayerService>{};

  /// The id that is playing; it is never evicted.
  String? currentId;
  bool _disposed = false;

  List<String> get liveIds => List<String>.unmodifiable(_live.keys);
  int get liveCount => _live.length;

  /// The ids after [current] in [queue] to keep ready (up to
  /// [preloadDepth]). Ids only; nothing is prepared by this call.
  List<String> preloadWindow(List<String> queue, int current) {
    if (current < 0 || current >= queue.length) return const <String>[];
    final int end = (current + 1 + preloadDepth).clamp(0, queue.length);
    return queue.sublist(current + 1, end);
  }

  /// Ids that get a live player: the current one first, then the nearest
  /// preload ids, capped at [liveCap].
  List<String> liveTargets(List<String> queue, int current) {
    if (current < 0 || current >= queue.length) return const <String>[];
    return <String>{
      queue[current],
      ...preloadWindow(queue, current),
    }.take(liveCap).toList();
  }

  /// Makes the live set equal [liveTargets]: players outside it are
  /// disposed, missing ones are created. Returns the targets in order.
  Future<List<String>> sync(List<String> queue, int current) async {
    if (_disposed) return const <String>[];
    final List<String> targets = liveTargets(queue, current);
    currentId = targets.isEmpty ? null : targets.first;
    final Set<String> keep = targets.toSet();
    final List<PlayerService> drop = <PlayerService>[
      for (final String id in _live.keys.toList())
        if (!keep.contains(id)) _live.remove(id)!,
    ];
    for (final String id in targets) {
      acquire(id);
    }
    await Future.wait(drop.map((PlayerService p) => p.dispose()));
    return targets;
  }

  /// Player for [id], created when missing and marked most recently used.
  /// When over [liveCap], the least recently used player that is not the
  /// current one (and not [id]) is disposed.
  PlayerService acquire(String id) {
    if (_disposed) throw StateError('PlayerPool disposed');
    final PlayerService? existing = _live.remove(id);
    final PlayerService p = existing ?? create();
    _live[id] = p;
    while (_live.length > liveCap) {
      final String? victim = _live.keys
          .where((String k) => k != id && k != currentId)
          .firstOrNull;
      if (victim == null) break;
      unawaited(_live.remove(victim)!.dispose());
    }
    return p;
  }

  /// Live player for [id] without creating one.
  PlayerService? peek(String id) => _live[id];

  /// Takes [id]'s live player out of this pool without disposing it (a
  /// Feed preview handed to the full player, D71.5); null when there is
  /// none. The caller owns it now.
  PlayerService? take(String id) {
    final PlayerService? p = _live.remove(id);
    if (p != null && currentId == id) currentId = null;
    return p;
  }

  /// Makes [live] (a player already playing, taken from another pool)
  /// [id]'s player here, most recently used; a different player held for
  /// [id] is disposed, and the cap is kept as [acquire] keeps it.
  PlayerService adopt(String id, PlayerService live) {
    if (_disposed) throw StateError('PlayerPool disposed');
    final PlayerService? old = _live.remove(id);
    if (old != null && !identical(old, live)) unawaited(old.dispose());
    _live[id] = live;
    while (_live.length > liveCap) {
      final String? victim = _live.keys
          .where((String k) => k != id && k != currentId)
          .firstOrNull;
      if (victim == null) break;
      unawaited(_live.remove(victim)!.dispose());
    }
    return live;
  }

  Future<void> release(String id) async {
    final PlayerService? p = _live.remove(id);
    if (currentId == id) currentId = null;
    await p?.dispose();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final List<PlayerService> all = _live.values.toList();
    _live.clear();
    await Future.wait(all.map((PlayerService p) => p.dispose()));
  }
}
