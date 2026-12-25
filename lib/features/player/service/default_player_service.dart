/// [PlayerService] state machine over a [PlayerBackend] and a
/// [MediaRouter] (the loopback relay). Backend-neutral: the video_player
/// binding lives in `platform_player_backend.dart`.
///
/// Spike-proven behavior carried here (evidence/spikes/player.md):
/// * server MP4/WEBM transcodes report a ~1 ms duration and the backend
///   clamps position to it, so duration comes from scene metadata, position
///   is polled from the unclamped native position plus the start offset,
///   and seeking reopens the stream with `start=<seconds>`;
/// * captions are sidecar files only, parsed here and timed on this
///   service's position;
/// * errors arrive as text and are classified by `classifyPlayerError`.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../image/state/screen_wake.dart' show ScreenWake;
import '../domain/stream_fallback.dart';
import '../domain/stream_models.dart';
import '../domain/stream_selection.dart';
import '../relay/media_relay.dart'
    show MediaRouter, StartCacheRouter, UpstreamStatusRouter;
import 'caption_style.dart';
import 'captions.dart';
import 'error_mapping.dart';
import 'first_frame_signal.dart';
import 'native_player_budget.dart';
import 'player_backend.dart';
import 'player_service.dart';
import 'read_ahead.dart';
import 'sprite_scrubber.dart';
import 'video_activity.dart';
import 'stream_transport.dart';

export 'stream_transport.dart';

part 'default_player_missing_file.dart';
part 'default_player_poll.dart';
part 'default_player_play_intent.dart';
part 'default_player_watchdog.dart';
part 'default_player_watch.dart';
part 'default_player_wake.dart';

sealed class _OpenOutcome {
  const _OpenOutcome();
}

final class _Opened extends _OpenOutcome {
  const _Opened({this.playing = false});

  /// Already asked to play (a watch-mode start): no play call follows.
  final bool playing;
}

final class _OpenFailed extends _OpenOutcome {
  const _OpenFailed(this.message, {this.stalled = false});
  final String message;

  /// The source never became ready in time (not a native error).
  final bool stalled;
}

final class _Stale extends _OpenOutcome {
  const _Stale();
}

class DefaultPlayerService
    implements
        PlayerService,
        PlayerVolumeControl,
        PlayerReadAhead,
        PlayerWatchMode,
        PlayerHeldOpen,
        BudgetOwner {
  DefaultPlayerService({
    required this.backend,
    required this.router,
    RedactingLogger? log,
    this.initTimeout = const Duration(seconds: 20),
    this.firstFrameTimeout = const Duration(seconds: 20),
    this.callTimeout = const Duration(seconds: 5),
    this.positionPollInterval = const Duration(milliseconds: 250),
    this.priority = PlayerPriority.foreground,
    this.wake,
    this.appHidden = _appHidden,
  }) : _log = log ?? logger;

  /// Who this player is for: [PlayerPriority.foreground] (the player
  /// screen) stops [PlayerPriority.preview] players (Feed, wall, Reels)
  /// at the native live-player cap instead of waiting for them.
  @override
  PlayerPriority priority;

  /// This service's hold on the screen-on flag (`default_player_wake.dart`);
  /// null in tests.
  final ScreenWake? wake;
  bool _awake = false;
  Timer? _awakeStall;

  /// Longest the screen stays on for a video that is only loading.
  static const Duration awakeStallLimit = Duration(seconds: 30);

  /// The app is in the background or the screen is locked: nothing starts.
  /// `inactive` (shade, split screen, a system window) is not hidden.
  final bool Function() appHidden;

  static bool _appHidden() {
    final AppLifecycleState? s;
    try {
      s = WidgetsBinding.instance.lifecycleState;
    } catch (_) {
      return false; // No binding (plain unit tests).
    }
    return s == AppLifecycleState.hidden ||
        s == AppLifecycleState.paused ||
        s == AppLifecycleState.detached;
  }

  /// The latest [play] (true) or [pause] (false) asked since the latest
  /// [open]; null when neither was. The last wish decides how an open still
  /// running ends.
  bool? _wish;
  bool _openHeld = false;

  @override
  bool get openHeld => _openHeld;

  bool _starts(bool autoPlay) => (_wish ?? autoPlay) && !appHidden();

  /// A preview that never has sound: its native player takes no audio
  /// focus, so another app's music goes on.
  bool silent = false;

  /// Native player factory (video_player on Android; a fake in tests).
  final PlayerBackend backend;

  /// Loopback relay: player URLs and key-scoped side-file fetches.
  final MediaRouter router;
  final RedactingLogger _log;

  /// Longest wait for one source to prepare. The first source that
  /// doesn't prepare in time is replaced by the next one of the fallback
  /// chain once; a second one is a failure shown with Retry.
  final Duration initTimeout;

  /// Watchdog: a source opened to play whose position has not moved this
  /// long after it was ready counts as stalled, with the same rule as
  /// [initTimeout] (one fallback, then a failure shown with Retry).
  final Duration firstFrameTimeout;

  /// Longest wait for one native call (pause the old player, play, pause,
  /// seek, dispose, on the open path and on explicit controls alike): a
  /// stuck platform call never holds the caller.
  final Duration callTimeout;

  /// Position poll period for server transcodes.
  final Duration positionPollInterval;

  final ValueNotifier<PlayerSnapshot> _state = ValueNotifier<PlayerSnapshot>(
    const PlayerSnapshot(),
  );
  final StreamController<MediaFailure> _failures =
      StreamController<MediaFailure>.broadcast();

  BackendPlayer? _player;

  /// Player being prepared (not yet swapped in). A newer open or seek
  /// disposes it at once instead of waiting for its prepare to end (E9).
  BackendPlayer? _opening;

  /// Latest transcode seek target not yet opened; newer seeks replace it.
  Duration? _pendingSeek;

  /// The running seek burst (one reopen chain at a time).
  Future<Result<void>>? _seeking;

  /// Whether playback resumes after the current seek burst.
  bool? _seekResume;
  PlaybackSource? _source;
  StreamFallbackTracker? _tracker;
  Duration? _metadataDuration;
  bool _progressive = false;
  Duration _offset = Duration.zero;
  Timer? _poll;

  /// Position at which a paused transcode stopped being polled.
  Duration? _quietAt;
  List<CaptionCue> _cues = const <CaptionCue>[];
  int _generation = 0;
  int _initCount = 0;
  bool _recovering = false;
  bool _disposed = false;

  /// Playback speed set by the user; applied to every player this service
  /// swaps in (seek reopens, fallback sources).
  double _speed = 1;

  /// Repeat asked through [setLooping]; kept like [_speed].
  bool _looping = false;

  /// Volume asked through [setVolume]; applied to every player this
  /// service creates, before it prepares (no loud first frame).
  double _volume = 1;

  /// A looping item that ended anyway is being restarted from 0.
  bool _loopRestarting = false;

  /// Start cache key and direct URL of the scene being played (D44), and
  /// whether this open already reopened a changed file from byte 0.
  String? _startKey;
  String? _directUrl;
  bool _startReopened = false;

  /// Relay URL of the latest start-cached open of the direct file: the
  /// relay keeps its stale-byte guard per such URL (review r2 N-1), and
  /// every open gets a new one.
  Uri? _startUrl;

  /// Read-ahead cap of the start-cached opens (D71.5 r3 B1).
  late final ReadAheadDriver readAhead = ReadAheadDriver(router, _state);

  @override
  void setReadAhead(ReadAhead policy) => readAhead.policy = policy;

  /// Watch mode (`default_player_watch.dart`) and the back buffer of the
  /// latest open.
  bool _watch = false;
  Duration _backBuffer = Duration.zero;

  @override
  void setWatchMode(bool on) => _watch = on;

  /// Source of the latest open attempt (the one [stop] remembers).
  PlaybackSource? _target;

  /// First-frame watchdog of the latest open (see [firstFrameTimeout]).
  Timer? _watchdog;

  /// Play intent (`default_player_play_intent.dart`): the user's play
  /// state, kept through native rebuffers (seeks, slow network/decoder).
  bool _playIntent = false;
  int _intentIdle = 0;
  Timer? _intentTimer;

  /// How often a native "not playing" against the intent is re-checked.
  static const Duration playIntentCheck = Duration(milliseconds: 500);

  @override
  ValueListenable<PlayerSnapshot> get state => _state;

  @override
  Stream<MediaFailure> get failures => _failures.stream;

  /// The live backend player (the surface widget renders it).
  BackendPlayer? get activePlayer => _player;

  /// [PlayerSnapshot.firstFrame] of every published snapshot.
  late final FirstFrameSignal _frames = FirstFrameSignal(
    onSettled: () {
      if (!_disposed) _state.value = _frames.apply(_state.value);
    },
  );

  void _set(PlayerSnapshot s) {
    if (_disposed) return;
    _state.value = _frames.apply(s);
    // The index build waits for audible video (D201: not muted clips).
    VideoActivity.shared.report(this, s, volume: _volume);
    _syncWake();
  }

  void _emit(MediaFailure f) {
    if (!_failures.isClosed) _failures.add(f);
  }

  // ----------------------------------------------------------------- opening

  @override
  Future<Result<PlaybackSource>> open(PlayerOpenRequest request) async {
    if (_disposed) return const Err<PlaybackSource>(CancelledFailure());
    final int gen = ++_generation;
    _wish = null;
    _openHeld = false;
    _pendingSeek = null;
    _watchdog?.cancel();
    _endPlayIntent();
    _abandonOpening();
    final BackendPlayer? previous = _player;
    if (previous != null) await _bounded(previous.pause(), 'pause');
    if (gen != _generation || _disposed) {
      return const Err<PlaybackSource>(CancelledFailure());
    }
    _tracker = StreamFallbackTracker(scene: request.scene);
    _startKey = request.scene.startKey;
    _directUrl = request.scene.streamUrl;
    _startReopened = false;
    _startUrl = null;
    final int? ms = request.scene.durationMs;
    _metadataDuration = ms == null ? null : Duration(milliseconds: ms);
    _backBuffer = _watch ? watchBackBuffer(request.scene) : Duration.zero;
    _set(
      _state.value.copyWith(
        status: PlayerStatus.opening,
        clearFailure: true,
        attempts: const <FailedAttempt>[],
        completed: false,
        position: request.startAt,
      ),
    );
    return _openChain(request.first, request.startAt, gen, request.autoPlay);
  }

  Future<Result<PlaybackSource>> _openChain(
    PlaybackSource first,
    Duration at,
    int gen,
    bool autoPlay,
  ) async {
    PlaybackSource source = first;
    while (true) {
      final _OpenOutcome outcome = await _openOne(source, at, gen, autoPlay);
      switch (outcome) {
        case _Stale():
          return const Err<PlaybackSource>(CancelledFailure());
        case _Opened(:final bool playing):
          if (_starts(autoPlay)) {
            final BackendPlayer? p = _player;
            // Asked to play while preparing and paused since: ask again.
            if (p != null && (!playing || !p.value.playing)) {
              await _bounded(p.play(), 'play');
            }
            if (_starts(autoPlay)) _armWatchdog(gen, at);
          } else if (autoPlay) {
            _openHeld = true;
          }
          return Ok<PlaybackSource>(source);
        case _OpenFailed(:final String message, :final bool stalled):
          final PlayerErrorKind? kind = stalled
              ? PlayerErrorKind.stalled
              : null;
          final Result<PlaybackSource> next = await _onSourceFailed(
            source,
            message,
            kind: kind,
          );
          if (gen != _generation || _disposed) {
            return const Err<PlaybackSource>(CancelledFailure());
          }
          switch (next) {
            case Ok<PlaybackSource>(:final PlaybackSource value):
              source = value;
            case Err<PlaybackSource>(:final Failure failure):
              return Err<PlaybackSource>(failure);
          }
      }
    }
  }

  /// Records a failed source. Returns the same source when the relay asks
  /// for a fresh start (a changed file), else the failure that ends the
  /// open (already published); nothing else is ever tried (D193).
  Future<Result<PlaybackSource>> _onSourceFailed(
    PlaybackSource source,
    String message, {
    PlayerErrorKind? kind,
  }) async {
    // The relay refused to join a changed file to its cached start (D44
    // review P2-1): the same source reopened (under a new start URL, so a
    // new guard) reads the file from byte 0.
    final MediaRouter r = router;
    final Uri? startUrl = _startUrl;
    if (!_startReopened &&
        startUrl != null &&
        r is StartCacheRouter &&
        source.url == _directUrl &&
        (r as StartCacheRouter).takeStartMismatch(startUrl)) {
      _startReopened = true;
      _log.info('Player reopening "${source.label}": file changed on server');
      return Ok<PlaybackSource>(source);
    }
    kind ??= classifyPlayerError(message);
    final MediaFailure attempt = failureForAttempt(kind, source.label, message);
    final List<FailedAttempt> attempts = <FailedAttempt>[
      ..._state.value.attempts,
      FailedAttempt(source.label, attempt),
    ];
    _log.warn('Player source failed: ${attempt.id} ${attempt.message}');
    final MediaFailure terminal = _withCause(
      _tracker!.onError(kind, currentLabel: source.label),
      attempt,
    );
    _emit(terminal);
    _dropPlayer();
    _set(
      _state.value.copyWith(
        status: PlayerStatus.failed,
        failure: terminal,
        attempts: attempts,
        playing: false,
        buffering: false,
      ),
    );
    unawaited(_explainMissingFile(terminal));
    return Err<PlaybackSource>(terminal);
  }

  static MediaFailure _withCause(MediaFailure f, MediaFailure cause) =>
      switch (f) {
        MediaSourceFailure() => MediaSourceFailure(f.message, cause),
        MediaDecodeFailure() => MediaDecodeFailure(f.message, cause),
        MediaTrackFailure() => MediaTrackFailure(f.message, cause),
      };

  Future<_OpenOutcome> _openOne(
    PlaybackSource source,
    Duration at,
    int gen,
    bool autoPlay,
  ) async {
    final bool progressive = isProgressiveTranscode(source);
    final Uri? upstream = Uri.tryParse(source.url);
    if (upstream == null || !upstream.hasScheme) {
      return const _OpenFailed('Invalid source URL');
    }
    final Uri target = progressive
        ? withStartParameter(upstream, at)
        : upstream;
    _target = source;
    // At the live-player cap the current player goes first (E11).
    final PlayerBackend b = backend;
    if (b is NativePlayerBudget && b.atCap) {
      _releaseCurrent();
      // Still full: an explicit play takes the room of previews.
      if (b.atCap && priority == PlayerPriority.foreground) {
        final int n = b.reclaimFor(this);
        if (n > 0) _log.info('Player stopped $n preview player(s) for room');
      }
    }
    final Uri routed = _routeFor(source, target, progressive);
    final BackendCreateOptions options = BackendCreateOptions(
      backBuffer: progressive ? Duration.zero : _backBuffer,
      mixWithOthers: silent,
    );
    final BackendPlayer p = b is NativePlayerBudget
        ? b.createFor(routed, backendFormatFor(source), this, options: options)
        : backend.create(routed, backendFormatFor(source), options: options);
    _opening = p;
    if (_volume != 1) await _applyVolume(p);
    // Watch mode: sought while it prepares and playing once ready (F2a).
    final bool direct = _startsAt(p, progressive);
    final bool startNow = _starts(autoPlay);
    try {
      await (direct
              ? (p as BackendStartAt).initializeAt(at, play: startNow)
              : p.initialize())
          .timeout(_prepareTimeout(direct, at));
      final String? err = p.value.error;
      if (err != null) throw StateError(err);
    } catch (e) {
      if (identical(_opening, p)) _opening = null;
      await _safeDispose(p);
      if (gen != _generation || _disposed) return const _Stale();
      return e is TimeoutException
          ? _OpenFailed(
              'Source did not prepare within ${_prepareTimeout(direct, at).inSeconds} s',
              stalled: true,
            )
          : _OpenFailed(_errorText(e));
    }
    if (gen != _generation || _disposed) {
      if (identical(_opening, p)) _opening = null;
      await _safeDispose(p);
      return const _Stale();
    }
    // D71.5: the start point is sought before the player is shown, so its
    // first picture is the start's (not a frame at 0, then a jump).
    if (!progressive && !direct && at > Duration.zero) {
      await _bounded(p.seekTo(at), 'seek');
      if (gen != _generation || _disposed) {
        if (identical(_opening, p)) _opening = null;
        await _safeDispose(p);
        return const _Stale();
      }
    }
    if (identical(_opening, p)) _opening = null;
    await _swapIn(p, source, progressive, at);
    return _Opened(playing: direct && startNow);
  }

  /// Relay URL for [target]. The scene's direct file goes through the
  /// video start cache when the scene carries a start key (D44); server
  /// transcodes never do (their bytes differ between requests).
  Uri _routeFor(PlaybackSource source, Uri target, bool progressive) {
    final MediaRouter r = router;
    final String? key = _startKey;
    if (r is StartCacheRouter &&
        key != null &&
        !progressive &&
        !source.isTranscode &&
        source.url == _directUrl) {
      final Uri url = _startUrl = (r as StartCacheRouter).routeStart(
        target,
        key,
      );
      readAhead.opened(url, duration: _metadataDuration);
      return url;
    }
    return r.route(target);
  }

  static String _errorText(Object e) {
    final String s = e is StateError ? e.message : e.toString();
    return scrubRelayUrls(s);
  }

  Future<void> _swapIn(
    BackendPlayer p,
    PlaybackSource source,
    bool progressive,
    Duration at,
  ) async {
    final BackendPlayer? old = _player;
    old?.removeListener(_onValue);
    _poll?.cancel();
    _quietAt = null;
    _player = p;
    _source = source;
    _progressive = progressive;
    _offset = progressive ? at : Duration.zero;
    _initCount++;
    p.addListener(_onValue);
    final BackendValue v = p.value;
    final Duration position = progressive ? at : v.position;
    _set(
      _state.value.copyWith(
        status: PlayerStatus.ready,
        activeSource: source,
        duration: progressive
            ? (_metadataDuration ?? Duration.zero)
            : v.duration,
        position: position,
        size: v.size,
        playing: _playingOf(v),
        buffering: v.buffering,
        completed: false,
        caption: captionAt(_cues, position),
        instanceId: p.id,
        initCount: _initCount,
        speed: _speed,
      ),
    );
    if (_speed != 1) await _applySpeed(p);
    if (_looping) await _applyLooping(p);
    if (progressive) {
      _poll = Timer.periodic(positionPollInterval, (_) => _pollPosition(p));
    }
    if (old != null) await _safeDispose(old);
  }

  void _onValue() {
    final BackendPlayer? p = _player;
    final PlaybackSource? source = _source;
    if (p == null || source == null || _disposed) return;
    final BackendValue v = p.value;
    final String? err = v.error;
    if (err != null) {
      if (!_recovering) _recover(source, err);
      return;
    }
    if (_progressive) {
      _set(
        _state.value.copyWith(
          playing: _playingOf(v),
          buffering: v.buffering,
          size: v.size,
        ),
      );
      return;
    }
    if (v.completed && _looping) {
      unawaited(_restartLoop());
      return;
    }
    _set(
      _state.value.copyWith(
        playing: _playingOf(v),
        buffering: v.buffering,
        completed: v.completed,
        position: v.position,
        duration: v.duration,
        size: v.size,
        caption: captionAt(_cues, v.position),
      ),
    );
  }

  /// A runtime error after the source started: the open ends (the screen
  /// retries quietly), except for a changed file, reopened at once.
  Future<void> _recover(PlaybackSource source, String err) async {
    _recovering = true;
    try {
      final bool wasPlaying = _state.value.playing;
      final Duration at = _state.value.position;
      final int gen = _generation;
      final Result<PlaybackSource> next = await _onSourceFailed(
        source,
        scrubRelayUrls(err),
      );
      if (gen != _generation || _disposed) return;
      if (next case Ok<PlaybackSource>(:final PlaybackSource value)) {
        await _openChain(value, at, _generation, wasPlaying);
      } else {
        final BackendPlayer? p = _player;
        if (p != null) await _bounded(p.pause(), 'pause');
      }
    } finally {
      _recovering = false;
    }
  }

  // ---------------------------------------------------------------- controls

  /// Explicit play (a prepared-paused Feed/Reels preview, the play button,
  /// a resume after pause): the same protection as an autoplay open. The
  /// native call is bounded by [callTimeout], and the first-frame/stall
  /// watchdog is armed before it, so a play that never completes or never
  /// advances ends in the fallback/failure path within [firstFrameTimeout]
  /// (R01). Players that are only prepared (never asked to play) are never
  /// watched, so paused preloads cannot stall.
  @override
  Future<void> play() async {
    if (_disposed || appHidden()) return;
    _wish = true;
    if (_state.value.status == PlayerStatus.stopped) return _resumeStopped();
    final BackendPlayer? p = _player;
    if (p == null) return;
    _armWatchdog(_generation, _state.value.position);
    await _bounded(p.play(), 'play');
  }

  @override
  Future<void> stop() async {
    if (_disposed) return;
    if (_player == null && _opening == null) return;
    _generation++;
    _pendingSeek = null;
    _watchdog?.cancel();
    _endPlayIntent();
    _abandonOpening();
    _poll?.cancel();
    final BackendPlayer? p = _player;
    _player = null;
    p?.removeListener(_onValue);
    _set(
      _state.value.copyWith(
        status: PlayerStatus.stopped,
        playing: false,
        buffering: false,
        instanceId: 0,
      ),
    );
    if (p != null) await _safeDispose(p);
  }

  /// [play] after [stop]: prepares the remembered source at the stopped
  /// position and plays.
  Future<void> _resumeStopped() async {
    final PlaybackSource? source = _target;
    if (source == null) return;
    final int gen = ++_generation;
    _set(_state.value.copyWith(status: PlayerStatus.opening));
    await _openChain(source, _state.value.position, gen, true);
  }

  @override
  double get volume => _volume;

  @override
  Future<void> setVolume(double volume) async {
    if (_disposed) return;
    _volume = volume.isNaN ? 0 : volume.clamp(0.0, 1.0);
    VideoActivity.shared.report(this, _state.value, volume: _volume);
    _syncWake();
    final BackendPlayer? p = _player;
    if (p != null) await _applyVolume(p);
  }

  Future<void> _applyVolume(BackendPlayer p) async {
    if (p is! BackendVolume) return;
    try {
      await (p as BackendVolume).setVolume(_volume);
    } catch (e) {
      _log.warn('Player volume could not be set: ${_errorText(e)}');
    }
  }

  @override
  Future<void> setLooping(bool looping) async {
    if (_disposed) return;
    _looping = looping;
    final BackendPlayer? p = _player;
    if (p != null) await _applyLooping(p);
  }

  /// Native loop on [p], except for a transcode opened at `start=`: its
  /// native loop would restart at the offset, so it ends and is reopened
  /// at 0 by [_restartLoop].
  Future<void> _applyLooping(BackendPlayer p) async {
    final bool native = _looping && !(_progressive && _offset > Duration.zero);
    try {
      await p.setLooping(native);
    } catch (e) {
      _log.warn('Player loop could not be set: ${_errorText(e)}');
    }
  }

  /// A looping item ended (the native loop did not apply): back to 0 and
  /// on playing. A transcode is reopened at 0 (then loops natively).
  Future<void> _restartLoop() async {
    if (_loopRestarting || _disposed) return;
    _loopRestarting = true;
    try {
      if (_progressive) _seekResume = true;
      await seekTo(Duration.zero);
      final BackendPlayer? p = _player;
      if (!_disposed && !_progressive && p != null) {
        await _bounded(p.play(), 'play');
      }
    } finally {
      _loopRestarting = false;
    }
  }

  @override
  Future<void> pause() async {
    if (_disposed) return;
    // Paused on purpose: not a stall, and the play intent ends.
    _watchdog?.cancel();
    _endPlayIntent();
    _wish = false;
    // A player still preparing may already be set to play once ready.
    final BackendPlayer? opening = _opening;
    if (opening != null) unawaited(_bounded(opening.pause(), 'pause'));
    final BackendPlayer? p = _player;
    if (p != null) await _bounded(p.pause(), 'pause');
  }

  @override
  Future<Result<void>> seekTo(Duration position) async {
    final BackendPlayer? p = _player;
    final PlaybackSource? source = _source;
    if (_disposed || p == null || source == null) {
      return const Err<void>(MediaSourceFailure('Nothing is playing'));
    }
    Duration target = position < Duration.zero ? Duration.zero : position;
    final Duration total = _state.value.duration;
    if (total > Duration.zero && target > total) target = total;
    if (!_progressive) {
      await _bounded(p.seekTo(target), 'seek');
      if (_disposed || !identical(_player, p)) return const Ok<void>(null);
      _set(
        _state.value.copyWith(
          position: target,
          completed: false,
          caption: captionAt(_cues, target),
        ),
      );
      // A watched play keeps being watched from the new position (the
      // jump itself is not progress).
      if (_watchdog?.isActive ?? false) _armWatchdog(_generation, target);
      return const Ok<void>(null);
    }
    // Server transcode: reopen the same stream at start=<target>. Seeks
    // are coalesced: while one reopen runs, a newer target replaces the
    // pending one and the preparing player is dropped at once (E9).
    _seekResume ??= _state.value.playing || p.value.playing;
    _set(
      _state.value.copyWith(
        position: target,
        completed: false,
        caption: captionAt(_cues, target),
      ),
    );
    _pendingSeek = target;
    _generation++;
    _abandonOpening();
    return _seeking ??= _drainSeeks(source);
  }

  /// Opens the latest pending seek target until none is left; every
  /// caller of the burst gets the result of the last one.
  Future<Result<void>> _drainSeeks(PlaybackSource source) async {
    Result<void> last = const Ok<void>(null);
    try {
      while (_pendingSeek != null && !_disposed) {
        final Duration target = _pendingSeek!;
        _pendingSeek = null;
        final int gen = ++_generation;
        final Result<PlaybackSource> r = await _openChain(
          _source ?? source,
          target,
          gen,
          _seekResume ?? false,
        );
        if (_pendingSeek == null) last = r.map((_) {});
      }
    } finally {
      _seeking = null;
      _seekResume = null;
    }
    return last;
  }

  // ------------------------------------------------------------------ speed

  /// Speeds the player offers (fork `speedOptions`).
  static const double minSpeed = 0.25;
  static const double maxSpeed = 2;

  @override
  Future<Result<void>> setPlaybackSpeed(double speed) async {
    if (_disposed) {
      return const Err<void>(MediaSourceFailure('Nothing is playing'));
    }
    if (!(speed >= minSpeed && speed <= maxSpeed)) {
      return Err<void>(MediaTrackFailure('Speed $speed is not offered'));
    }
    _speed = speed;
    _set(_state.value.copyWith(speed: speed));
    final BackendPlayer? p = _player;
    if (p == null) return const Ok<void>(null);
    return _applySpeed(p);
  }

  Future<Result<void>> _applySpeed(BackendPlayer p) async {
    try {
      await p.setPlaybackSpeed(_speed);
      return const Ok<void>(null);
    } catch (e) {
      final MediaTrackFailure f = MediaTrackFailure(
        'Speed $_speed could not be set: ${_errorText(e)}',
      );
      _log.warn('Player speed failure: ${f.message}');
      return Err<void>(f);
    }
  }

  // ------------------------------------------------------------------ tracks

  @override
  Future<Result<List<AudioTrackInfo>>> audioTracks() async {
    final BackendPlayer? p = _player;
    if (p == null) return const Ok<List<AudioTrackInfo>>(<AudioTrackInfo>[]);
    try {
      return Ok<List<AudioTrackInfo>>(await p.audioTracks());
    } catch (e) {
      return Err<List<AudioTrackInfo>>(
        _trackFailure('Audio tracks unavailable', e),
      );
    }
  }

  @override
  Future<Result<void>> selectAudioTrack(String id) async {
    final BackendPlayer? p = _player;
    if (p == null) return Err<void>(_trackFailure('No audio track $id', null));
    try {
      final List<AudioTrackInfo> tracks = await p.audioTracks();
      if (!tracks.any((AudioTrackInfo t) => t.id == id)) {
        return Err<void>(_trackFailure('No audio track $id', null));
      }
      await p.selectAudioTrack(id);
      return const Ok<void>(null);
    } catch (e) {
      return Err<void>(
        _trackFailure('Audio track $id could not be selected', e),
      );
    }
  }

  @override
  Future<Result<List<VideoTrackInfo>>> videoTracks() async {
    final BackendPlayer? p = _player;
    if (p == null) return const Ok<List<VideoTrackInfo>>(<VideoTrackInfo>[]);
    try {
      return Ok<List<VideoTrackInfo>>(await p.videoTracks());
    } catch (e) {
      return Err<List<VideoTrackInfo>>(
        _trackFailure('Video tracks unavailable', e),
      );
    }
  }

  @override
  Future<Result<void>> selectVideoTrack(String? id) async {
    final BackendPlayer? p = _player;
    if (p == null) return Err<void>(_trackFailure('No video track $id', null));
    try {
      if (id != null) {
        final List<VideoTrackInfo> tracks = await p.videoTracks();
        if (!tracks.any((VideoTrackInfo t) => t.id == id)) {
          return Err<void>(_trackFailure('No video track $id', null));
        }
      }
      await p.selectVideoTrack(id);
      return const Ok<void>(null);
    } catch (e) {
      return Err<void>(
        _trackFailure('Video track $id could not be selected', e),
      );
    }
  }

  MediaTrackFailure _trackFailure(String message, Object? cause) {
    final MediaTrackFailure f = MediaTrackFailure(
      cause == null ? message : '$message: ${_errorText(cause)}',
    );
    _emit(f);
    _log.warn('Player track failure: ${f.message}');
    return f;
  }

  // ---------------------------------------------------------------- captions

  @override
  List<SubtitleSource> get captionOptions =>
      _source?.subtitles ?? const <SubtitleSource>[];

  @override
  Future<Result<void>> selectCaption(SubtitleSource? caption) async {
    if (caption == null) {
      _cues = const <CaptionCue>[];
      _set(_state.value.copyWith(caption: '', clearCaption: true));
      return const Ok<void>(null);
    }
    final Result<Uint8List> bytes = await router.fetch(caption.uri);
    switch (bytes) {
      case Err<Uint8List>(:final Failure failure):
        final MediaTrackFailure f = MediaTrackFailure(
          'Captions "${caption.languageCode}" could not be loaded',
          failure,
        );
        _emit(f);
        return Err<void>(f);
      case Ok<Uint8List>(:final Uint8List value):
        final List<CaptionCue> cues = parseCaptions(
          utf8.decode(value, allowMalformed: true),
        );
        _cues = cues;
        final Duration pos = _state.value.position;
        _set(
          _state.value.copyWith(
            activeCaption: caption,
            caption: captionAt(cues, pos),
          ),
        );
        return const Ok<void>(null);
    }
  }

  // --------------------------------------------------------------- scrubber

  @override
  Future<Result<SpriteScrubber>> loadScrubber(Uri vttUrl) =>
      loadSpriteScrubber(router.fetch, vttUrl);

  // ----------------------------------------------------------------- surface

  @override
  Widget buildSurface({Key? key}) => _PlayerSurface(key: key, service: this);

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _generation++;
    _pendingSeek = null;
    _watchdog?.cancel();
    _endPlayIntent();
    _abandonOpening();
    _poll?.cancel();
    readAhead.dispose();
    final BackendPlayer? p = _player;
    _player = null;
    p?.removeListener(_onValue);
    _state.value = _frames.apply(
      _state.value.copyWith(
        status: PlayerStatus.disposed,
        playing: false,
        buffering: false,
      ),
    );
    _frames.dispose();
    VideoActivity.shared.end(this);
    _setAwake(false);
    _disposed = true;
    if (p != null) await _safeDispose(p);
    await _failures.close();
  }

  // ---------------------------------------------------------------- budget

  /// Stopped to make room for an explicit play (budget pre-emption). The
  /// native player is released within this call; [play] prepares it again.
  @override
  void preempt() => unawaited(stop());
}

/// Renders the active native player plus the caption line. Rebuilding it
/// in another route or size reuses the same native player.
///
/// Split so position ticks (every 250 ms on transcodes) rebuild nothing
/// heavy (E19): the video part rebuilds only when the native player, its
/// aspect ratio or the disposed state changes; the caption line only when
/// the caption text changes.
class _PlayerSurface extends StatelessWidget {
  const _PlayerSurface({super.key, required this.service});
  final DefaultPlayerService service;

  @override
  Widget build(BuildContext context) {
    return _SnapshotSelect<(int?, double, bool)>(
      listenable: service.state,
      select: (PlayerSnapshot s) => (
        service.activePlayer?.id,
        s.aspectRatio,
        s.status == PlayerStatus.disposed,
      ),
      builder: (BuildContext context, (int?, double, bool) v) {
        final BackendPlayer? p = service.activePlayer;
        if (p == null || v.$3) {
          return const ColoredBox(color: StashTokens.playerBackground);
        }
        return ColoredBox(
          color: StashTokens.playerBackground,
          child: Center(
            child: AspectRatio(
              aspectRatio: v.$2,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  KeyedSubtree(
                    key: ValueKey<int>(p.id),
                    child: service.backend.buildView(p),
                  ),
                  if (CaptionStyleScope.maybeOf(context)?.surfaceDraws ?? true)
                    _SnapshotSelect<String>(
                      listenable: service.state,
                      select: (PlayerSnapshot s) => s.caption,
                      builder: (BuildContext context, String caption) =>
                          CaptionLine(caption),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Rebuilds [builder] only when [select] of the snapshot changes.
class _SnapshotSelect<T> extends StatefulWidget {
  const _SnapshotSelect({
    super.key,
    required this.listenable,
    required this.select,
    required this.builder,
  });

  final ValueListenable<PlayerSnapshot> listenable;
  final T Function(PlayerSnapshot s) select;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<_SnapshotSelect<T>> createState() => _SnapshotSelectState<T>();
}

class _SnapshotSelectState<T> extends State<_SnapshotSelect<T>> {
  late T _value = widget.select(widget.listenable.value);

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(_SnapshotSelect<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.listenable, widget.listenable)) {
      old.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
    _value = widget.select(widget.listenable.value);
  }

  void _changed() {
    final T next = widget.select(widget.listenable.value);
    if (next != _value) setState(() => _value = next);
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
