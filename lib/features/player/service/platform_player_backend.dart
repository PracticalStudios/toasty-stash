/// Native player backend straight over `VideoPlayerPlatform` (the
/// video_player plugin's platform interface; ExoPlayer on Android), with
/// no `VideoPlayerController` in between. The app's backend since the
/// watch-page start work (investigation watch-start-seek-20261004, F1 and
/// F2a; no plugin fork, D32).
///
/// Why not the controller: `VideoPlayerController` ignores `seekTo` and
/// `play` until the native player is READY, so a resumed video loaded 1 s
/// at 0, became ready, and only then sought to the resume point (a second
/// load) and asked to play (a round trip through Dart). The platform
/// interface takes both calls at any time once the player exists:
/// ExoPlayer applies a seek made while it prepares (it reads the index,
/// then loads from the keyframe before the target) and a play made before
/// READY is its play-when-ready. [BackendStartAt.initializeAt] uses that.
///
/// Everything else mirrors `VideoPlayerController` 2.14.0 so Feed, Reels
/// and the wall see the same values: `playing` is the play intent (true
/// from `play()`, then the native isPlaying events), the position is read
/// every 100 ms while playing (FirstFrameSignal counts on that cadence),
/// clamped to the duration, a position equal to the duration counts as
/// completed, the end pauses and seeks to the end, the app going to the
/// background pauses and coming back plays again, speed is applied only
/// while playing, errors turn the value into an error value.
///
/// One rule: the plugin's `init()` disposes every native player, so it is
/// called once per process here, and the app has no `VideoPlayerController`
/// (the old controller backend was deleted, review r1 S1): a controller's
/// first platform call would run `init()` again and dispose every player
/// made here. This is the only file that may use the plugin.
///
/// Buffer sizes (packet R15, fork `ReelsPlayerPool.kt:110-120`). The fork
/// builds its players with `DefaultLoadControl` 15 s min / 30 s max
/// buffer, 1.5 s to start, 3 s after a rebuffer, a 40 MB target and no
/// back buffer. video_player_android 2.12.2 builds the ExoPlayer itself
/// and takes one load-control option from Dart,
/// `VideoPlayerOptions.backBufferDurationMs` ([BackendCreateOptions.
/// backBuffer]; applied only above 0, then `DefaultLoadControl` keeps that
/// back buffer from the keyframe before it). The other values and the byte
/// target cannot be set without changing the plugin (D32: no plugin
/// forks), so every player runs media3 1.9.2's defaults: 50 s min / 50 s
/// max, 1 s to start, 2 s after a rebuffer, no back buffer unless asked,
/// and a byte target summed from the renderers (125 MiB video + 12.5 MiB
/// audio for a typical scene) instead of 40 MB.
library;

import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../../core/playback_activity.dart';
import 'player_backend.dart';
import 'player_types.dart';

class PlatformPlayerBackend implements PlayerBackend {
  /// [platform]: the plugin instance (tests pass a fake); default
  /// `VideoPlayerPlatform.instance`.
  PlatformPlayerBackend([this._platform]);

  final VideoPlayerPlatform? _platform;

  VideoPlayerPlatform get platform => _platform ?? VideoPlayerPlatform.instance;

  /// The plugin's one-time `init()` per platform instance (it disposes
  /// every native player, so never twice).
  static final Expando<Future<void>> _inits = Expando<Future<void>>();

  /// The plugin's "mix with others" switch per platform instance (off until
  /// set). It is one global value, read when a native player is made.
  static final Expando<bool> _mix = Expando<bool>();

  /// Sets the switch for the player made next. Call it right before the
  /// create, with no await between: both calls then reach the platform in
  /// this order, so no other player's create can land in between.
  void _setMix(bool mix) {
    final VideoPlayerPlatform p = platform;
    if ((_mix[p] ?? false) == mix) return;
    _mix[p] = mix;
    unawaited(p.setMixWithOthers(mix).catchError((Object _) {}));
  }

  Future<void> _ready() {
    final VideoPlayerPlatform p = platform;
    return _inits[p] ??= p.init().catchError((Object _) {});
  }

  @override
  BackendPlayer create(
    Uri uri,
    BackendFormat format, {
    BackendCreateOptions options = const BackendCreateOptions(),
  }) => PlatformPlayer._(this, uri, format, options);

  @override
  Widget buildView(BackendPlayer player) =>
      _PlatformView(player: player as PlatformPlayer);
}

/// One native player. Created natively by the first [initialize] or
/// [initializeAt] (like `VideoPlayerController.initialize`).
class PlatformPlayer extends ChangeNotifier
    implements BackendPlayer, BackendVolume, BackendStartAt {
  PlatformPlayer._(this._backend, this.uri, this.format, this.options);

  final PlatformPlayerBackend _backend;
  final Uri uri;
  final BackendFormat format;
  final BackendCreateOptions options;

  VideoPlayerPlatform get _p => _backend.platform;

  /// Native id; null until created.
  int? _playerId;
  Completer<void>? _creating;

  /// The wait for ready of [_start]; ended with an error by [dispose].
  Completer<void>? _ready;
  StreamSubscription<VideoEvent>? _events;
  Timer? _timer;
  _Lifecycle? _lifecycle;
  bool _disposed = false;

  bool _initialized = false;
  bool _playing = false;

  /// [pause] was the last of play/pause asked, so a start asked for when
  /// the player was made no longer applies.
  bool _pauseAsked = false;
  bool _buffering = false;
  bool _completed = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Size _size = Size.zero;
  int _rotation = 0;
  String? _error;
  double _volume = 1;
  double _speed = 1;
  bool _looping = false;

  /// Position polls while playing (video_player's cadence).
  static const Duration positionTick = Duration(milliseconds: 100);

  @override
  int get id => identityHashCode(this);

  /// Native id once created (the render view needs it).
  int? get playerId => _playerId;

  /// Degrees the picture is turned for display (video_player's rotation
  /// correction).
  int get rotation => _rotation;

  @override
  BackendValue get value => BackendValue(
    initialized: _initialized,
    playing: _playing,
    buffering: _buffering,
    completed: _completed,
    position: _position,
    duration: _duration,
    size: _size,
    error: _error,
  );

  /// Like video_player: removing a listener after dispose is a no-op.
  @override
  void removeListener(VoidCallback listener) {
    if (!_disposed) super.removeListener(listener);
  }

  void _notify() {
    _reportPlaying();
    if (!_disposed) notifyListeners();
  }

  /// What [playbackActivity] last heard from this player.
  bool _reportedPlaying = false;

  /// Tells [playbackActivity] when this player opens or closes (playing or
  /// paused, not failed). Multi-address: an address switch waits while one is
  /// open.
  void _reportPlaying() {
    // Review S3: a paused player counts too (an address switch rebuilds the
    // session and closes the media relay its stream URL points at); only a
    // closed or failed one does not.
    final bool now =
        !_disposed && _error == null && (_initialized || _playing);
    if (now == _reportedPlaying) return;
    _reportedPlaying = now;
    playbackActivity.report(playing: now);
  }

  @override
  bool get startsAtPoint => true;

  @override
  Future<void> initialize() => _start(Duration.zero, play: false);

  @override
  Future<void> initializeAt(Duration at, {required bool play}) =>
      _start(at < Duration.zero ? Duration.zero : at, play: play);

  Future<void> _start(Duration at, {required bool play}) async {
    _lifecycle = _Lifecycle(this)..attach();
    final Completer<void> creating = _creating = Completer<void>();
    final int ms = options.backBuffer.inMilliseconds;
    int? id;
    try {
      await _backend._ready();
      _backend._setMix(options.mixWithOthers);
      id = await _p.createWithOptions(
        VideoCreationOptions(
          dataSource: DataSource(
            sourceType: DataSourceType.network,
            uri: uri.toString(),
            formatHint: switch (format) {
              BackendFormat.hls => VideoFormat.hls,
              BackendFormat.dash => VideoFormat.dash,
              BackendFormat.other => VideoFormat.other,
            },
            // Deliberately no headers: the relay adds ApiKey per request.
          ),
          viewType: VideoViewType.textureView,
          videoPlayerOptions: ms > 0
              ? VideoPlayerOptions(backBufferDurationMs: ms)
              : null,
        ),
      );
    } finally {
      creating.complete();
    }
    if (id == null) throw StateError('The native player was not created');
    _playerId = id;
    // Disposed while being created: dispose() (waiting for the creation)
    // releases the native player.
    if (_disposed) throw StateError('Player disposed');
    _notify();
    final Completer<void> ready = _ready = Completer<void>();
    // A dispose before anyone awaits it must not be an uncaught error.
    unawaited(ready.future.then<void>((_) {}, onError: (Object _) {}));
    _events = _p
        .videoEventsFor(id)
        .listen(
          (VideoEvent e) => _onEvent(e, ready),
          onError: (Object e) {
            final String msg = e is PlatformException
                ? (e.message ?? 'Unknown player error')
                : e.toString();
            _timer?.cancel();
            _toError(msg);
            if (!ready.isCompleted) ready.completeError(StateError(msg));
          },
        );
    // Settings asked for before the player existed apply from the first
    // frame.
    if (_volume != 1) await _p.setVolume(id, _volume);
    if (_looping) await _p.setLooping(id, true);
    if (at > Duration.zero) {
      // Sought while preparing: the first frame is the start point's and
      // nothing is loaded at 0 beyond the file's index.
      await _p.seekTo(id, at);
      _position = at;
    }
    // Play-when-ready: frames flow as soon as the player is ready. A
    // play() asked before the player existed applies now too (as the
    // controller applies it at ready).
    if ((play || _playing) && !_pauseAsked) {
      _playing = true;
      await _p.play(id);
    }
    return ready.future;
  }

  void _onEvent(VideoEvent e, Completer<void> ready) {
    if (_disposed) return;
    switch (e.eventType) {
      case VideoEventType.initialized:
        _duration = e.duration ?? Duration.zero;
        _size = e.size ?? Size.zero;
        _rotation = e.rotationCorrection ?? 0;
        _initialized = e.duration != null;
        _error = null;
        _completed = false;
        if (_position > _duration) _position = _duration;
        if (!ready.isCompleted) ready.complete();
        if (_playing) {
          _startTicks();
          unawaited(_applySpeed());
        }
      case VideoEventType.completed:
        // As video_player: pause, then sit on the last frame.
        unawaited(pause().then((_) => seekTo(_duration)));
        _completed = true;
      case VideoEventType.bufferingStart:
        _buffering = true;
      case VideoEventType.bufferingEnd:
        _buffering = false;
      case VideoEventType.isPlayingStateUpdate:
        final bool on = e.isPlaying ?? false;
        _playing = on;
        if (on) _completed = false;
      case VideoEventType.bufferingUpdate:
      case VideoEventType.unknown:
        return;
    }
    _notify();
  }

  /// video_player's erroneous value: everything reset but the error.
  void _toError(String message) {
    _initialized = false;
    _playing = false;
    _buffering = false;
    _completed = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    _size = Size.zero;
    _error = message;
    _notify();
  }

  void _startTicks() {
    _timer?.cancel();
    _timer = Timer.periodic(positionTick, (_) async {
      if (_disposed) return;
      final Duration? at = await rawPosition();
      if (at == null || _disposed) return;
      _updatePosition(at);
    });
  }

  void _updatePosition(Duration at) {
    final Duration p = at > _duration ? _duration : at;
    _position = p;
    _completed = p == _duration;
    _notify();
  }

  @override
  Future<Duration?> rawPosition() async {
    final int? id = _playerId;
    if (_disposed || id == null) return null;
    return _p.getPosition(id);
  }

  @override
  Future<void> play() async {
    final int? id = _playerId;
    if (_initialized && _position == _duration) await seekTo(Duration.zero);
    final bool was = _playing;
    _pauseAsked = false;
    _playing = true;
    _notify();
    if (id == null || _disposed) return;
    await _p.play(id);
    if (!_initialized) return; // play-when-ready; ticks start at ready
    if (!was || _timer == null || !_timer!.isActive) _startTicks();
    await _applySpeed();
  }

  @override
  Future<void> pause() async {
    final int? id = _playerId;
    _pauseAsked = true;
    // A pause asked while the app is away wins over going on at return.
    _lifecycle?._wasPlaying = false;
    _playing = false;
    _timer?.cancel();
    _notify();
    if (id == null || _disposed) return;
    await _p.pause(id);
  }

  @override
  Future<void> seekTo(Duration position) async {
    final int? id = _playerId;
    if (id == null || _disposed) return;
    Duration to = position < Duration.zero ? Duration.zero : position;
    if (_initialized && to > _duration) to = _duration;
    await _p.seekTo(id, to);
    if (_initialized) {
      _updatePosition(to);
    } else {
      _position = to;
      _notify();
    }
  }

  @override
  Future<void> setPlaybackSpeed(double speed) async {
    if (speed <= 0) {
      throw ArgumentError.value(speed, 'speed', 'must be above 0');
    }
    _speed = speed;
    await _applySpeed();
  }

  /// As video_player: the speed is applied only while playing.
  Future<void> _applySpeed() async {
    final int? id = _playerId;
    if (id == null || _disposed || !_initialized || !_playing) return;
    await _p.setPlaybackSpeed(id, _speed);
  }

  @override
  Future<void> setLooping(bool looping) async {
    _looping = looping;
    final int? id = _playerId;
    if (id == null || _disposed) return;
    await _p.setLooping(id, looping);
  }

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    final int? id = _playerId;
    if (id == null || _disposed) return;
    await _p.setVolume(id, _volume);
  }

  @override
  Future<List<AudioTrackInfo>> audioTracks() async {
    final int? id = _playerId;
    if (id == null || _disposed || !_p.isAudioTrackSupportAvailable()) {
      return const <AudioTrackInfo>[];
    }
    final List<VideoAudioTrack> tracks = await _p.getAudioTracks(id);
    return <AudioTrackInfo>[
      for (final VideoAudioTrack t in tracks)
        AudioTrackInfo(
          id: t.id,
          label: t.label,
          language: t.language,
          selected: t.isSelected,
        ),
    ];
  }

  @override
  Future<void> selectAudioTrack(String trackId) async {
    final int? id = _playerId;
    if (_disposed) return; // As the controller: nothing after dispose.
    if (id == null) throw StateError('No audio track $trackId');
    await _p.selectAudioTrack(id, trackId);
  }

  @override
  Future<List<VideoTrackInfo>> videoTracks() async {
    final int? id = _playerId;
    if (id == null || _disposed || !_p.isVideoTrackSupportAvailable()) {
      return const <VideoTrackInfo>[];
    }
    final List<VideoTrack> tracks = await _p.getVideoTracks(id);
    return <VideoTrackInfo>[
      for (final VideoTrack t in tracks)
        VideoTrackInfo(
          id: t.id,
          width: t.width,
          height: t.height,
          bitrate: t.bitrate,
          selected: t.isSelected,
        ),
    ];
  }

  @override
  Future<void> selectVideoTrack(String? trackId) async {
    final int? id = _playerId;
    if (_disposed) return; // As the controller: nothing after dispose.
    if (id == null) throw StateError('No video track $trackId');
    if (trackId == null) return _p.selectVideoTrack(id, null);
    final List<VideoTrack> tracks = await _p.getVideoTracks(id);
    final VideoTrack? match = tracks
        .where((VideoTrack t) => t.id == trackId)
        .firstOrNull;
    if (match == null) throw StateError('No video track $trackId');
    return _p.selectVideoTrack(id, match);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _reportPlaying();
    _timer?.cancel();
    _lifecycle?.detach();
    // A wait for ready ends now (initialize never hangs on a disposed
    // player).
    final Completer<void>? ready = _ready;
    if (ready != null && !ready.isCompleted) {
      ready.completeError(StateError('Player disposed'));
    }
    await _creating?.future;
    await _events?.cancel();
    final int? id = _playerId;
    if (id != null) await _p.dispose(id);
    super.dispose();
  }
}

/// Pauses with the app in the background and plays again when it comes
/// back (video_player's `_VideoAppLifeCycleObserver`).
class _Lifecycle with WidgetsBindingObserver {
  _Lifecycle(this._player);

  final PlatformPlayer _player;
  bool _wasPlaying = false;
  bool _attached = false;

  void attach() {
    if (_attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      final bool was = _player._playing;
      unawaited(_player.pause());
      _wasPlaying = was;
    } else if (state == AppLifecycleState.resumed && _wasPlaying) {
      unawaited(_player.play());
    }
  }
}

/// The player's texture once it exists, turned by its rotation
/// correction (video_player's `VideoPlayer` widget).
class _PlatformView extends StatefulWidget {
  const _PlatformView({required this.player});

  final PlatformPlayer player;

  @override
  State<_PlatformView> createState() => _PlatformViewState();
}

class _PlatformViewState extends State<_PlatformView> {
  late int? _id = widget.player.playerId;
  late int _rotation = widget.player.rotation;

  void _changed() {
    final int? id = widget.player.playerId;
    final int r = widget.player.rotation;
    if (id != _id || r != _rotation) {
      setState(() {
        _id = id;
        _rotation = r;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    widget.player.addListener(_changed);
  }

  @override
  void didUpdateWidget(_PlatformView old) {
    super.didUpdateWidget(old);
    if (!identical(old.player, widget.player)) {
      old.player.removeListener(_changed);
      widget.player.addListener(_changed);
      _id = widget.player.playerId;
      _rotation = widget.player.rotation;
    }
  }

  @override
  void dispose() {
    widget.player.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int? id = _id;
    if (id == null) return Container();
    final Widget view = widget.player._p.buildViewWithOptions(
      VideoViewOptions(playerId: id),
    );
    return _rotation == 0
        ? view
        : RotatedBox(quarterTurns: _rotation ~/ 90, child: view);
  }
}
