/// Play accounting wiring for the player screen (FEATURE-PARITY E4, D16):
/// the domain [PlayActivityTracker] runs on a timer, its commands go to the
/// server through `ServerSession.mutate` and the scene repository's
/// generated writes (`SceneSaveActivity`, `SceneAddPlay`). Nothing is sent
/// when the app's "save play history" setting or the server's "track
/// activity" setting is off. While offline the writes are blocked (never
/// faked): the resume point is kept on the device and the blocked writes
/// are kept and sent with the next write.
///
/// Everything kept on the device is keyed by server id (A10): a blocked
/// write is only ever sent to the server it was made on, and local resume
/// points of one server never apply to another.
///
/// Memory O(S) for S scenes with blocked writes (one merged entry each);
/// each tick O(1).
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/data_stamp.dart';
import '../../../core/result.dart';
import '../../../data/models/entities/scene.dart';
import '../../../data/models/server_info.dart';
import '../../feed/state/feed_play_record.dart';
import '../../settings/prefs/app_preferences.dart';
import '../domain/play_accounting.dart';
import '../queue/player_server_scope.dart';
import '../service/play_activity_sender.dart';

export '../service/play_activity_sender.dart';

// ------------------------------------------------------------------ writes

// The write seam [PlayActivityWriter] and [PlayActivitySender] live in
// `player/service/play_activity_sender.dart` (re-exported here).

/// [PlayActivityWriter] over the active session's scene repository
/// (generated operations): blocked with an offline failure while the
/// server can't be reached (O10).
class SessionPlayActivityWriter
    implements PlayActivityWriter, PlayActivityReader {
  SessionPlayActivityWriter(this.session, {this.onPlayCounted});

  final ServerSession session;

  /// Told each play the server counted, with the scene's new play count
  /// (D231: the For you index learns it at once, with no read back).
  final void Function(String sceneId, int playCount)? onPlayCounted;

  @override
  String get serverId => session.server.id;

  @override
  bool get isClosed => session.isDisposed;

  @override
  Future<Result<({double resumeTimeSeconds})?>> readActivity(
    String sceneId,
  ) async {
    final Result<SceneDetail?> r = await session.run(
      () => session.entities.scenes.detail(sceneId),
    );
    return r.map(
      (SceneDetail? d) => d == null
          ? null
          : (resumeTimeSeconds: d.card.resumeTimeSeconds ?? 0),
    );
  }

  @override
  Future<Result<void>> saveActivity(
    String sceneId, {
    required double resumeTimeSeconds,
    double? playDurationSeconds,
  }) => session.mutate(
    () => session.entities.scenes.saveActivity(
      sceneId,
      resumeTimeSeconds: resumeTimeSeconds,
      playDurationSeconds: playDurationSeconds,
    ),
  );

  @override
  Future<Result<void>> addPlay(String sceneId) async {
    final Result<int> r = await session.mutate(
      () => session.entities.scenes.addPlay(sceneId),
    );
    if (r case Ok<int>(:final int value)) onPlayCounted?.call(sceneId, value);
    return r.map((int _) {});
  }
}

/// Writer for the active session; null while no server is open.
final Provider<PlayActivityWriter?> playActivityWriterProvider =
    Provider<PlayActivityWriter?>((Ref ref) {
      final ServerSession? session = ref.watch(serverSessionProvider).value;
      if (session == null) return null;
      final String serverId = session.server.id;
      return SessionPlayActivityWriter(
        session,
        onPlayCounted: (String id, int count) =>
            unawaited(recordFeedPlay(ref, serverId, id, count)),
      );
    });

// ------------------------------------------------------------------ policy

/// The server side of the tracking rule plus the accounting config.
class PlayAccountingPolicy {
  const PlayAccountingPolicy({
    this.serverTrackActivity = true,
    this.config = const PlayAccountingConfig(),
  });

  final bool serverTrackActivity;
  final PlayAccountingConfig config;

  /// Reads `configuration.ui` (`trackActivity`, `minimumPlayPercent`). A
  /// missing `trackActivity` means on (servers from 0.26 default to on).
  factory PlayAccountingPolicy.fromUi(Map<String, dynamic>? ui) =>
      PlayAccountingPolicy(
        serverTrackActivity: serverTracksActivity(ui, serverAtLeast0_26: true),
        config: PlayAccountingConfig.fromServer(uiConfig: ui),
      );
}

/// Policy of the active server. When the configuration can't be read the
/// server defaults apply (tracking on, no minimum play percent).
final FutureProvider<PlayAccountingPolicy> playAccountingPolicyProvider =
    FutureProvider<PlayAccountingPolicy>((Ref ref) async {
      final ServerSession? session = await ref.watch(
        serverSessionProvider.future,
      );
      if (session == null) return const PlayAccountingPolicy();
      final Result<ServerConfigSnapshot> r = await session.run(
        session.system.configuration,
      );
      final ServerConfigSnapshot? c = switch (r) {
        Ok<ServerConfigSnapshot>(:final ServerConfigSnapshot value) => value,
        Err<ServerConfigSnapshot>(
          failure: PartialDataFailure(
            partialData: final ServerConfigSnapshot p,
          ),
        ) =>
          p,
        _ => null,
      };
      return PlayAccountingPolicy.fromUi(c?.ui);
    });

/// Clock for the accounting tracker (milliseconds); tests override it.
final Provider<NowMs> playAccountingClockProvider = Provider<NowMs>(
  (Ref ref) =>
      () => DateTime.now().millisecondsSinceEpoch,
);

// ---------------------------------------------------------- local resume

/// Key of the server-less bucket (tests without a server).
const String _noServer = '';

/// Resume points saved on this device during this run: server id -> scene
/// id -> seconds. They survive blocked (offline) writes, so reopening a
/// scene resumes where it stopped even when the server did not get the
/// value. A server removed from the server list loses its entries.
///
/// A point the server has ([markSent]) gives way to a detail read after
/// that ([serverHasNewer]); an unsent one stays.
///
/// Memory O(S) for S scenes played this run; a save copies only that
/// server's map.
class LocalResumeStore extends Notifier<Map<String, Map<String, double>>> {
  @override
  Map<String, Map<String, double>> build() {
    ref.listen<Set<String>?>(knownServerIdsProvider, (
      Set<String>? _,
      Set<String>? known,
    ) {
      if (known == null) return;
      final Map<String, Map<String, double>> kept =
          <String, Map<String, double>>{
            for (final MapEntry<String, Map<String, double>> e in state.entries)
              if (e.key == _noServer || known.contains(e.key)) e.key: e.value,
          };
      if (kept.length != state.length) state = kept;
    });
    return const <String, Map<String, double>>{};
  }

  /// (server id, scene id) -> when the kept point reached the server.
  final Map<(String, String), int> _sentAt = <(String, String), int>{};

  void markSent(String? serverId, String sceneId, double seconds) {
    final String key = serverId ?? _noServer;
    if (state[key]?[sceneId] != seconds) return; // A newer one is waiting.
    _sentAt[(key, sceneId)] = nextDataStamp();
  }

  /// Drops the unsent point [seconds] (the server's is newer).
  void giveWay(String? serverId, String sceneId, double seconds) {
    final String key = serverId ?? _noServer;
    if (state[key]?[sceneId] != seconds) return;
    state = <String, Map<String, double>>{
      ...state,
      key: <String, double>{...?state[key]}..remove(sceneId),
    };
  }

  /// Whether [detail] was read after the kept point reached the server, so
  /// its resume point is as new or newer (watched on another device since).
  bool serverHasNewer(String? serverId, String sceneId, Object detail) {
    final int? sent = _sentAt[(serverId ?? _noServer, sceneId)];
    final int? read = dataStamps[detail];
    return sent != null && read != null && read > sent;
  }

  void put(String? serverId, String sceneId, double seconds) {
    final String key = serverId ?? _noServer;
    _sentAt.remove((key, sceneId));
    state = <String, Map<String, double>>{
      ...state,
      key: <String, double>{...?state[key], sceneId: seconds},
    };
  }
}

/// The local resume point of [sceneId] on [serverId], or null.
double? localResumeOf(
  Map<String, Map<String, double>> store,
  String? serverId,
  String sceneId,
) => store[serverId ?? _noServer]?[sceneId];

final NotifierProvider<LocalResumeStore, Map<String, Map<String, double>>>
localResumeProvider =
    NotifierProvider<LocalResumeStore, Map<String, Map<String, double>>>(
      LocalResumeStore.new,
    );

// ----------------------------------------------------------------- sender

/// [read], or [fallback] once the app's provider container is gone (a
/// write finishing after the app closed). Riverpod 3 throws its
/// `UnmountedRefException` for a ref used after its provider was
/// disposed; that type is not exported by flutter_riverpod, so the guard
/// checks the same condition ([Ref.mounted]) before reading. Older paths
/// throw a [StateError].
T _orIfClosed<T>(Ref ref, T Function() read, T fallback) {
  if (!ref.mounted) return fallback;
  try {
    return read();
  } on StateError {
    return fallback;
  }
}

/// The app-wide sender, reading the session writer, the settings, the
/// server policy and the server list at send time. What is waiting goes
/// out when the server comes back, or its next session opens.
final Provider<PlayActivitySender>
playActivitySenderProvider = Provider<PlayActivitySender>((Ref ref) {
  ProviderSubscription<int>? back;
  ProviderSubscription<AsyncValue<PlayAccountingPolicy>>? opened;
  late final PlayActivitySender sender;
  sender = PlayActivitySender(
    writer: () => _orIfClosed<PlayActivityWriter?>(
      ref,
      () => ref.read(playActivityWriterProvider),
      null,
    ),
    allowed: () => _orIfClosed<bool>(
      ref,
      () => trackingAllowed(
        savePlayHistory: ref.read(playbackPreferencesProvider).savePlayHistory,
        policy: ref.read(playAccountingPolicyProvider).value,
      ),
      false,
    ),
    onLocalResume: (String? server, String id, double s) {
      void write() => _orIfClosed<void>(
        ref,
        () => ref.read(localResumeProvider.notifier).put(server, id, s),
        null,
      );
      // A screen's dispose releases its tracker while the frame builds
      // or unmounts the tree (Reels left by a route rebuild), where
      // Riverpod forbids changing a provider: the write then lands
      // right after the frame, still before any later user action.
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        scheduleMicrotask(write);
      } else {
        write();
      }
    },
    knownServers: () => _orIfClosed<Set<String>?>(
      ref,
      () => ref.read(knownServerIdsProvider),
      null,
    ),
    onResumeSent: (String? server, String id, double s) => _orIfClosed<void>(
      ref,
      () => ref.read(localResumeProvider.notifier).markSent(server, id, s),
      null,
    ),
    onServerNewer: (String? server, String id, double s) => _orIfClosed<void>(
      ref,
      () => ref.read(localResumeProvider.notifier).giveWay(server, id, s),
      null,
    ),
    // Followed from the first write that has to wait, on the container: a
    // provider nobody watches is paused. The policy loads anew for every
    // session (another server and back, another address, a new sign-in).
    onWaiting: () => _orIfClosed<void>(ref, () {
      back ??= ref.container.listen<int>(
        serverBackCountProvider,
        (int? _, int _) => unawaited(sender.sendWaiting()),
      );
      opened ??= ref.container.listen<AsyncValue<PlayAccountingPolicy>>(
        playAccountingPolicyProvider,
        (_, AsyncValue<PlayAccountingPolicy> next) {
          if (!next.isLoading) unawaited(sender.sendWaiting());
        },
      );
    }, null),
    log: ref.read(loggerProvider),
  );
  ref.onDispose(() {
    back?.close();
    opened?.close();
  });
  return sender;
});

// ---------------------------------------------------------------- session

/// Accounting for one scene while it is open in the player: the tracker,
/// its timer, and the player events it needs.
class PlayAccountingRun {
  PlayAccountingRun({
    required String sceneId,
    required double? durationSeconds,
    required PlayAccountingConfig config,
    required NowMs now,
    required PositionMs position,
    required this.sender,
    required this.serverId,
    this.onSaved,
    PlayAccountingCarry? carry,
    int keepResumeMs = 0,
  }) : _config = config,
       tracker = PlayActivityTracker(
         sceneId: sceneId,
         sceneDurationSeconds: durationSeconds,
         config: config,
         now: now,
         currentPosition: position,
         carriedPlayMs: carry?.playedMs ?? 0,
         playCounted: carry?.counted ?? false,
         keepResumeMs: keepResumeMs,
       ) {
    _timer = Timer(_config.initialDelay, () {
      if (tracker.isReleased) return;
      _tick();
      _timer = Timer.periodic(_config.tickInterval, (_) => _tick());
    });
  }

  final PlayAccountingConfig _config;
  final PlayActivityTracker tracker;
  final PlayActivitySender sender;

  /// Server the scene was opened on; its writes go only there.
  final String? serverId;

  /// Scenes whose writes reached the server.
  final void Function(Set<String> sceneIds)? onSaved;
  Timer? _timer;
  bool? _playing;

  String get sceneId => tracker.sceneId;

  Future<Set<String>> _send(List<PlayActivityCommand> commands) async {
    final Set<String> saved = await sender.send(commands, serverId: serverId);
    if (saved.isNotEmpty) onSaved?.call(saved);
    return saved;
  }

  void _tick() => unawaited(_send(tracker.tick()));

  /// Forward the player's playing flag (only changes matter).
  void onPlaying(bool playing) {
    if (_playing == playing) return;
    _playing = playing;
    unawaited(_send(tracker.onIsPlayingChanged(playing)));
  }

  /// Playback reached the end.
  Future<Set<String>> onEnded() {
    _playing = false;
    return _send(tracker.onEnded());
  }

  /// Stop and save [positionMs] (close, or a switch in the middle).
  Future<Set<String>> closeAt(int positionMs) {
    _timer?.cancel();
    return _send(tracker.releaseAt(positionMs));
  }

  /// Stop without a save (after the end was already saved).
  void release() {
    _timer?.cancel();
    tracker.release();
  }

  /// Another player screen goes on with this run's playback (a reopen
  /// over the docked copy, same player): the pending playing time is
  /// saved now at the live position, this run sends nothing more, and
  /// what it counted goes on in the new run. A run already stopped hands
  /// over what it had counted when it stopped.
  PlayAccountingCarry handOver() {
    _timer?.cancel();
    if (!tracker.isReleased) {
      unawaited(_send(tracker.releaseAt(tracker.currentPosition())));
    }
    return (
      playedMs: tracker.totalPlayMs,
      counted: tracker.playCountIncremented,
    );
  }
}

/// Playing time and play count one run hands to the next on the same
/// continuous watch ([PlayAccountingRun.handOver]).
typedef PlayAccountingCarry = ({int playedMs, bool counted});

/// Whether writes are allowed right now for the app ([savePlayHistory])
/// and the server policy ([policy], null while loading = server default).
bool trackingAllowed({
  required bool savePlayHistory,
  required PlayAccountingPolicy? policy,
}) => shouldTrackActivity(
  appSavePlayHistory: savePlayHistory,
  serverTrackActivity:
      (policy ?? const PlayAccountingPolicy()).serverTrackActivity,
  isMarkerQueue: false,
);
