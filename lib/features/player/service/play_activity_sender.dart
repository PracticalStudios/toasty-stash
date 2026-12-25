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

import '../../../core/data_stamp.dart';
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

/// Reads a scene's stored activity, so a resume point another device set
/// is seen before waiting writes go out. A writer without it sends them
/// unchecked.
abstract interface class PlayActivityReader {
  /// The session is gone: nothing sent through this writer goes out any
  /// more.
  bool get isClosed;

  /// The stored resume point; `Ok(null)`: the server has no such scene.
  Future<Result<({double resumeTimeSeconds})?>> readActivity(String sceneId);
}

class _Pending {
  double? resume;
  double duration = 0;
  bool hasSave = false;
  int plays = 0;

  /// A write of this entry was blocked: the server is read before the next.
  bool blocked = false;

  /// Resume points of blocked writes (any of them may have arrived).
  final List<double> tried = <double>[];
}

/// What the server last held for a scene, as far as this device knows, and
/// when that was learned ([nextDataStamp]).
class _Known {
  double resume = 0;
  int stamp = 0;

  /// Learned during the watch going on now.
  bool current = false;

  /// Resume points of saves that timed out: each may reach the server at
  /// any later time. The last [_keptLate].
  final List<double> late = <double>[];
}

const int _keptLate = 8;

bool _sameSecond(double a, double b) => (a - b).abs() < 0.01;

/// Sends tracker commands in order, app-wide (one per app, so writes
/// blocked in one player session are still sent after it closed). A
/// blocked (offline) write is merged into one pending entry per server and
/// scene — latest resume point, summed play duration, the number of plays
/// — and sent before the next write.
///
/// A write that was sent and not answered in time may still be applied, at
/// a time nobody knows: its play and its watched time are never sent again.
/// Its resume point is (the same value twice does no harm), after the read.
/// A write that never connected was not sent: all of it waits.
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
    this.onResumeSent,
    this.onServerNewer,
    this.onWaiting,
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

  /// The server now holds the resume point kept on the device.
  final void Function(String? serverId, String sceneId, double seconds)?
  onResumeSent;

  /// Another device moved the resume point after this one last saved it:
  /// the device's unsent [seconds] give way.
  final void Function(String? serverId, String sceneId, double seconds)?
  onServerNewer;

  /// Writes are left waiting: blocked, for another server, or the session
  /// closed under them.
  final void Function()? onWaiting;

  /// (server id, scene id) -> what the server last held.
  final Map<(String?, String), _Known> _known = <(String?, String), _Known>{};

  /// A new watch of a scene begins: what was known from before no longer
  /// says where the server is now. With writes waiting it stays.
  void startWatch(String? serverId, String sceneId) {
    if (_pending.containsKey((serverId, sceneId))) return;
    _known[(serverId, sceneId)]?.current = false;
  }

  /// The values of a scene as read from the server at [stamp]. An older
  /// read than what is already known is ignored.
  void noteServer(
    String? serverId,
    String sceneId, {
    required double? resumeTimeSeconds,
    required int stamp,
  }) {
    // With writes waiting, what was known before them stays the reference.
    if (_pending.containsKey((serverId, sceneId))) return;
    final _Known had = _known.putIfAbsent((serverId, sceneId), _Known.new);
    if (had.stamp > stamp) return;
    had
      ..resume = resumeTimeSeconds ?? 0
      ..stamp = stamp
      ..current = true;
    // A timed-out save turned out to have arrived.
    if (isTimedOut(serverId, sceneId, had.resume)) {
      onResumeSent?.call(serverId, sceneId, had.resume);
    }
  }

  /// Whether [seconds] is the point of a save of this device that timed
  /// out: a server that holds it took that save late, nobody else moved it.
  bool isTimedOut(String? serverId, String sceneId, double? seconds) =>
      seconds != null &&
      (_known[(serverId, sceneId)]?.late.any(
            (double t) => _sameSecond(t, seconds),
          ) ??
          false);

  /// Sends what is waiting, when play history is still allowed.
  Future<Set<String>> sendWaiting() => _pending.isEmpty || !allowed()
      ? Future<Set<String>>.value(const <String>{})
      : retry();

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
      if (key.$1 != server) {
        onWaiting?.call();
        continue;
      }
      final _Pending? p = _pending[key];
      if (p == null) continue;
      final String id = key.$2;
      // A write through a closed session is dropped unsent: what waits
      // stays for the server's next session.
      bool closed() {
        if (w case final PlayActivityReader r when r.isClosed) {
          onWaiting?.call();
          return true;
        }
        return false;
      }

      if (p.blocked && p.hasSave) {
        if (w case final PlayActivityReader reader) {
          final Result<({double resumeTimeSeconds})?> now = await reader
              .readActivity(id);
          if (closed()) return saved;
          if (now case Err(:final Failure failure)
              when isConnectivityFailure(failure)) {
            return saved;
          }
          if (now.valueOrNull case final value?) {
            _reconcile(key, p, value.resumeTimeSeconds);
          }
        }
        p.blocked = false;
      }
      if (closed()) return saved;
      // What is sent is taken out of the entry before the write goes out,
      // so commands merged while it is on the wire (a close or pause during
      // a tick's save) stay in the entry and go out next (R3-3).
      // The point was sent and not answered: this round ends after the play.
      bool unanswered = false;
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
          p.blocked = true;
          if (_unanswered(r)) {
            // The server may still add the play time: only the point goes
            // again.
            if (!isTimedOut(key.$1, id, resume)) {
              final List<double> late = _known
                  .putIfAbsent(key, _Known.new)
                  .late;
              late.add(resume);
              if (late.length > _keptLate) late.removeAt(0);
            }
          } else {
            p.tried.add(resume);
            p.duration += duration;
          }
          // Put it back: a newer resume point merged meanwhile wins.
          if (!p.hasSave) {
            p.hasSave = true;
            p.resume = resume;
          }
          // A play not sent yet still goes out now, not behind a point
          // that a slow server never answers in time.
          if (!_unanswered(r)) return saved;
          unanswered = true;
        }
        if (r.isOk) {
          saved.add(id);
          _known.putIfAbsent(key, _Known.new)
            ..resume = resume
            ..stamp = nextDataStamp()
            ..current = true;
          if (!p.hasSave) onResumeSent?.call(key.$1, id, resume);
        }
      }
      while (p.plays > 0) {
        if (closed()) return saved;
        p.plays--;
        final Result<void> r = await w.addPlay(id);
        if (_blocked(r)) {
          p.blocked = true;
          if (!_unanswered(r)) p.plays++;
          _removeIfEmpty(key, p);
          return saved;
        }
      }
      _removeIfEmpty(key, p);
      if (unanswered) return saved;
    }
    return saved;
  }

  void _removeIfEmpty((String?, String) key, _Pending p) {
    if (!p.hasSave && p.plays == 0 && identical(_pending[key], p)) {
      _pending.remove(key);
    }
  }

  /// Fits a blocked entry to what the server holds now: a resume point
  /// another device set after this one's last save stays.
  void _reconcile((String?, String) key, _Pending p, double serverResume) {
    final _Known? had = _known[key];
    if (had == null || !had.current) return;
    if (_sameSecond(serverResume, had.resume) ||
        p.tried.any((double t) => _sameSecond(t, serverResume)) ||
        isTimedOut(key.$1, key.$2, serverResume)) {
      return;
    }
    // Only the watched time is still added, at the server's point.
    final double mine = p.resume ?? 0;
    p.resume = serverResume;
    onServerNewer?.call(key.$1, key.$2, mine);
  }

  /// Sent, and no answer in time: the server may or may not carry it out.
  static bool _unanswered(Result<void> r) => switch (r.failureOrNull) {
    TimeoutFailure(neverSent: false) => true,
    _ => false,
  };

  /// True when the write was blocked (entry kept for later). Other
  /// failures are logged and dropped.
  bool _blocked(Result<void> r) {
    switch (r) {
      case Ok<void>():
        return false;
      case Err<void>(:final Failure failure):
        if (isConnectivityFailure(failure)) {
          _log.info('Play history write blocked: ${failure.id}');
          onWaiting?.call();
          return true;
        }
        _log.warn('Play history write failed: ${failure.id}');
        return false;
    }
  }
}
