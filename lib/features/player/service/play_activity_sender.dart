/// Play-activity writes (FEATURE-PARITY E4, D16): the server write seam
/// [PlayActivityWriter] and the app-wide [PlayActivitySender] that sends
/// tracker commands in order, merging writes blocked while offline. Used
/// by the player screen and the Reels players; the Riverpod wiring lives
/// in `player/ui/player_accounting.dart`.
///
/// Memory O(S) for S scenes with blocked writes (one merged entry each).
library;

import 'dart:async';
import 'dart:collection';

import '../../../core/logging.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../domain/play_accounting.dart';

/// Server writes for play accounting. The real one is
/// [SessionPlayActivityWriter]; tests pass fakes.
abstract interface class PlayActivityWriter {
  /// Server the writes go to (null only in tests without a server).
  String? get serverId;

  /// `sceneSaveActivity(id, resume_time, playDuration)`.
  Future<Result<void>> saveActivity(
    String sceneId, {
    required double resumeTimeSeconds,
    double? playDurationSeconds,
  });

  /// `sceneAddPlay(id)`.
  Future<Result<void>> addPlay(String sceneId);
}

class _Pending {
  double? resume;
  double duration = 0;
  bool hasSave = false;
  int plays = 0;
}

/// Sends tracker commands in order, app-wide (one per app, so writes
/// blocked in one player session are still sent after it closed). A
/// blocked (offline) write is merged into one pending entry per server and
/// scene — latest resume point, summed play duration, the number of plays
/// — and sent before the next write.
///
/// Server rule (A10): an entry is only sent through a writer of the server
/// it was made on. Entries of another server wait until that server is
/// open again; entries of a server that is no longer configured (deleted)
/// are dropped.
class PlayActivitySender {
  PlayActivitySender({
    required this.writer,
    required this.allowed,
    required this.onLocalResume,
    Set<String>? Function()? knownServers,
    RedactingLogger? log,
  }) : _knownServers = knownServers ?? _unknown,
       _log = log ?? logger;

  static Set<String>? _unknown() => null;

  /// Current writer (null without a session).
  final PlayActivityWriter? Function() writer;

  /// App "save play history" + server "track activity", read at send time.
  final bool Function() allowed;

  /// Keeps the resume point on the device.
  final void Function(String? serverId, String sceneId, double seconds)
  onLocalResume;

  /// Configured server ids (null = not known yet: nothing is dropped).
  final Set<String>? Function() _knownServers;
  final RedactingLogger _log;

  /// (server id, scene id) -> merged writes, oldest first.
  final LinkedHashMap<(String?, String), _Pending> _pending =
      LinkedHashMap<(String?, String), _Pending>();
  Future<Set<String>> _chain = Future<Set<String>>.value(const <String>{});

  /// Scenes with writes still waiting (blocked offline), any server.
  Set<String> get pendingScenes => <String>{
    for (final (String?, String) k in _pending.keys) k.$2,
  };

  /// Scenes of [serverId] with writes still waiting.
  Set<String> pendingFor(String? serverId) => <String>{
    for (final (String?, String) k in _pending.keys)
      if (k.$1 == serverId) k.$2,
  };

  /// Queues [commands] made on [serverId] and tries to send everything
  /// pending for the open server. Completes with the scenes whose writes
  /// reached the server in this attempt.
  Future<Set<String>> send(
    List<PlayActivityCommand> commands, {
    required String? serverId,
  }) {
    if (commands.isEmpty || !allowed()) {
      return Future<Set<String>>.value(const <String>{});
    }
    for (final PlayActivityCommand c in commands) {
      final _Pending p = _pending.putIfAbsent((
        serverId,
        c.sceneId,
      ), _Pending.new);
      switch (c) {
        case SaveSceneActivity(
          :final double resumeTimeSeconds,
          :final double? playDurationSeconds,
        ):
          p.hasSave = true;
          p.resume = resumeTimeSeconds;
          p.duration += playDurationSeconds ?? 0;
          onLocalResume(serverId, c.sceneId, resumeTimeSeconds);
        case AddScenePlay():
          p.plays++;
      }
    }
    return retry();
  }

  /// Tries the pending writes again (no new commands).
  Future<Set<String>> retry() =>
      _chain = _chain.then((_) => _flush(), onError: (Object _) => _flush());

  Future<Set<String>> _flush() async {
    final Set<String> saved = <String>{};
    final Set<String>? known = _knownServers();
    if (known != null) {
      _pending.removeWhere(
        ((String?, String) k, _Pending _) =>
            k.$1 != null && !known.contains(k.$1),
      );
    }
    final PlayActivityWriter? w = writer();
    if (w == null) return saved;
    final String? server = w.serverId;
    for (final (String?, String) key in _pending.keys.toList()) {
      if (key.$1 != server) continue;
      final _Pending? p = _pending[key];
      if (p == null) continue;
      final String id = key.$2;
      // What is sent is taken out of the entry before the write goes out,
      // so commands merged while it is on the wire (a close or pause during
      // a tick's save) stay in the entry and go out next (R3-3).
      if (p.hasSave) {
        final double resume = p.resume ?? 0;
        final double duration = p.duration;
        p.hasSave = false;
        p.duration = 0;
        final Result<void> r = await w.saveActivity(
          id,
          resumeTimeSeconds: resume,
          playDurationSeconds: duration >= 0.001 ? duration : null,
        );
        if (_blocked(r)) {
          // Put it back: a newer resume point merged meanwhile wins, the
          // play time adds up.
          if (!p.hasSave) {
            p.hasSave = true;
            p.resume = resume;
          }
          p.duration += duration;
          return saved;
        }
        if (r.isOk) saved.add(id);
      }
      while (p.plays > 0) {
        p.plays--;
        final Result<void> r = await w.addPlay(id);
        if (_blocked(r)) {
          p.plays++;
          return saved;
        }
      }
      if (!p.hasSave && p.plays == 0 && identical(_pending[key], p)) {
        _pending.remove(key);
      }
    }
    return saved;
  }

  /// True when the write was blocked (entry kept for later). Other
  /// failures are logged and dropped.
  bool _blocked(Result<void> r) {
    switch (r) {
      case Ok<void>():
        return false;
      case Err<void>(:final Failure failure):
        if (isConnectivityFailure(failure)) {
          _log.info('Play history write blocked: ${failure.id}');
          return true;
        }
        _log.warn('Play history write failed: ${failure.id}');
        return false;
    }
  }
}
