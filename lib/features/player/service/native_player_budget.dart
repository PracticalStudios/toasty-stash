/// Counts live native players across every player service that shares one
/// backend, so the ADR-08 live-player cap (low 2 / mid 3 / high 5) holds
/// for native decoders, not only for services (E11).
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'player_backend.dart';
import 'player_types.dart';

/// Who a native player is for. When the user explicitly starts playback
/// (the player screen, [foreground]) and the device is at its live-player
/// cap, players of lower priority ([preview]: Feed, wall and Reels
/// players) are stopped to make room, so previews can never keep the
/// player from starting.
enum PlayerPriority { preview, foreground }

/// The owner of native players created through a [NativePlayerBudget].
abstract interface class BudgetOwner {
  PlayerPriority get priority;

  /// Frees the owner's native player now (it may prepare again later).
  /// The player must be disposed synchronously within this call.
  void preempt();
}

/// Wraps a [PlayerBackend] and counts the native players it has created
/// and not yet disposed. A service that is about to create a player while
/// [atCap] releases its current one first (break before make); a
/// [PlayerPriority.foreground] service then stops lower-priority owners
/// ([reclaimFor]), so the count stays at [cap] whenever it can.
///
/// The count is the set of live players itself, so it can never drift
/// from the native players really alive: a player leaves the set when it
/// is disposed, whatever path disposes it.
class NativePlayerBudget implements PlayerBackend {
  NativePlayerBudget(this.inner, {required this.cap}) : assert(cap >= 1);

  final PlayerBackend inner;

  /// Most native players alive at once.
  final int cap;

  /// Live players and their owners (insertion order = age).
  final Map<_CountedPlayer, BudgetOwner?> _players =
      <_CountedPlayer, BudgetOwner?>{};
  int _peak = 0;
  int _preempted = 0;

  /// Native players created and not disposed.
  int get live => _players.length;

  /// Highest [live] seen.
  int get peak => _peak;

  /// Players stopped by [reclaimFor] so far (diagnostics, tests).
  int get preempted => _preempted;

  /// A new player now would exceed [cap].
  bool get atCap => live >= cap;

  /// Live players owned by [owner] (tests).
  int liveOf(BudgetOwner owner) =>
      _players.values.where((BudgetOwner? o) => identical(o, owner)).length;

  @override
  BackendPlayer create(
    Uri uri,
    BackendFormat format, {
    BackendCreateOptions options = const BackendCreateOptions(),
  }) => createFor(uri, format, null, options: options);

  /// A player for [owner] (null: an owner that cannot be pre-empted).
  BackendPlayer createFor(
    Uri uri,
    BackendFormat format,
    BudgetOwner? owner, {
    BackendCreateOptions options = const BackendCreateOptions(),
  }) {
    final BackendPlayer p = inner.create(uri, format, options: options);
    late final _CountedPlayer counted;
    counted = _CountedPlayer(p, () => _players.remove(counted));
    _players[counted] = owner;
    _peak = math.max(_peak, live);
    return counted;
  }

  /// Makes room for [owner] at the cap: stops owners of lower priority,
  /// lowest priority and oldest first, until below the cap or none is
  /// left. Returns how many were stopped. O(live) per stop.
  int reclaimFor(BudgetOwner owner) {
    int stopped = 0;
    final Set<BudgetOwner> tried = <BudgetOwner>{};
    while (atCap) {
      BudgetOwner? victim;
      for (final PlayerPriority level in PlayerPriority.values) {
        if (level.index >= owner.priority.index) break;
        for (final BudgetOwner? o in _players.values) {
          if (o != null &&
              !identical(o, owner) &&
              o.priority == level &&
              !tried.contains(o)) {
            victim = o;
            break;
          }
        }
        if (victim != null) break;
      }
      if (victim == null) break;
      tried.add(victim);
      final int before = live;
      victim.preempt();
      if (live < before) {
        stopped++;
        _preempted++;
      }
    }
    return stopped;
  }

  @override
  Widget buildView(BackendPlayer player) =>
      inner.buildView(player is _CountedPlayer ? player.inner : player);
}

class _CountedPlayer implements BackendPlayer, BackendVolume, BackendStartAt {
  _CountedPlayer(this.inner, this._onDispose);

  final BackendPlayer inner;
  final void Function() _onDispose;
  bool _disposed = false;

  @override
  int get id => inner.id;

  @override
  BackendValue get value => inner.value;

  @override
  void addListener(VoidCallback listener) => inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => inner.removeListener(listener);

  @override
  Future<void> initialize() => inner.initialize();

  @override
  bool get startsAtPoint {
    final BackendPlayer p = inner;
    return p is BackendStartAt && (p as BackendStartAt).startsAtPoint;
  }

  /// The inner player's own start at a point; a player without one
  /// prepares at 0, seeks, then plays (what the service did before).
  @override
  Future<void> initializeAt(Duration at, {required bool play}) async {
    final BackendPlayer p = inner;
    if (p is BackendStartAt) {
      return (p as BackendStartAt).initializeAt(at, play: play);
    }
    await p.initialize();
    if (at > Duration.zero) await p.seekTo(at);
    if (play) await p.play();
  }

  @override
  Future<Duration?> rawPosition() => inner.rawPosition();

  @override
  Future<void> play() => inner.play();

  @override
  Future<void> pause() => inner.pause();

  @override
  Future<void> seekTo(Duration position) => inner.seekTo(position);

  @override
  Future<void> setPlaybackSpeed(double speed) => inner.setPlaybackSpeed(speed);

  @override
  Future<void> setLooping(bool looping) => inner.setLooping(looping);

  @override
  Future<void> setVolume(double volume) async {
    final BackendPlayer p = inner;
    if (p is BackendVolume) await (p as BackendVolume).setVolume(volume);
  }

  @override
  Future<List<AudioTrackInfo>> audioTracks() => inner.audioTracks();

  @override
  Future<void> selectAudioTrack(String id) => inner.selectAudioTrack(id);

  @override
  Future<List<VideoTrackInfo>> videoTracks() => inner.videoTracks();

  @override
  Future<void> selectVideoTrack(String? id) => inner.selectVideoTrack(id);

  /// Counted as gone at the call: the decoder is being released and no
  /// longer belongs to anyone.
  @override
  Future<void> dispose() {
    if (!_disposed) {
      _disposed = true;
      _onDispose();
    }
    return inner.dispose();
  }
}
