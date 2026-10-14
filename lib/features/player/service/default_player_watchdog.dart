part of 'default_player_service.dart';

/// Hang protection of [DefaultPlayerService] (R01): every native call is
/// bounded by [DefaultPlayerService.callTimeout], and a play that shows no
/// progress within [DefaultPlayerService.firstFrameTimeout] fails (the
/// screen then retries the original quietly). Players only prepared (never
/// asked to play) are never watched. A file whose video cannot be decoded
/// but whose sound plays is not a failure: it plays its sound behind the
/// poster and ring indefinitely (D193, D199; no other stream exists).
/// O(1) compute and memory per call.
extension _HangProtection on DefaultPlayerService {
  /// Disposes [p]; the native player counts as released at the call
  /// (budget), and a dispose that hangs never holds the caller.
  Future<void> _safeDispose(BackendPlayer p) async {
    try {
      await p.dispose().timeout(callTimeout);
    } catch (_) {
      // Native player already gone, or its release is slow.
    }
  }

  /// Awaits a native call on the open path for at most [callTimeout];
  /// errors and time-outs are logged, never thrown.
  Future<void> _bounded(Future<void> call, String what) async {
    try {
      await call.timeout(callTimeout);
    } on TimeoutException {
      _log.warn('Player $what took over ${callTimeout.inSeconds} s');
    } catch (e) {
      _log.warn('Player $what failed: ${DefaultPlayerService._errorText(e)}');
    }
  }

  void _armWatchdog(int gen, Duration at) {
    _watchdog?.cancel();
    if (_disposed || gen != _generation) return;
    _watchdog = Timer(firstFrameTimeout, () => _onWatchdog(gen, at));
  }

  void _onWatchdog(int gen, Duration at) {
    final PlaybackSource? source = _source;
    if (gen != _generation || _disposed || _player == null || source == null) {
      return;
    }
    final PlayerSnapshot s = _state.value;
    if (s.status != PlayerStatus.ready || s.completed) return;
    final Duration moved = s.position - at;
    if (moved.abs() > const Duration(milliseconds: 200)) return;
    unawaited(_stalled(source, s.position));
  }

  /// The source never showed a frame: the failure (nothing else is tried).
  Future<void> _stalled(PlaybackSource source, Duration at) async {
    if (_recovering || _disposed) return;
    _recovering = true;
    try {
      final int gen = _generation;
      final Result<PlaybackSource> next = await _onSourceFailed(
        source,
        'No video within ${firstFrameTimeout.inSeconds} s',
        kind: PlayerErrorKind.stalled,
      );
      if (gen != _generation || _disposed) return;
      if (next case Ok<PlaybackSource>(:final PlaybackSource value)) {
        await _openChain(value, at, ++_generation, true);
      }
    } finally {
      _recovering = false;
    }
  }
}

/// Releasing native players on the open/seek/stop paths: the current one
/// before a terminal failure or a new open, and one still preparing for a
/// superseded open or seek.
extension _PlayerRelease on DefaultPlayerService {
  /// Releases the current native player after a terminal failure, so no
  /// stale or broken player keeps running behind the failure state.
  void _dropPlayer() {
    final BackendPlayer? p = _player;
    _poll?.cancel();
    _player = null;
    _source = null;
    if (p == null) return;
    p.removeListener(_onValue);
    unawaited(_safeDispose(p));
  }

  /// Disposes the player still preparing for a superseded open or seek
  /// right away, so k quick seeks never hold k native decoders (E9).
  void _abandonOpening() {
    final BackendPlayer? p = _opening;
    _opening = null;
    if (p != null) unawaited(_safeDispose(p));
  }

  /// Releases the current player before a new one is created (at the
  /// native live-player cap, E11). The surface shows black until the new
  /// player is swapped in.
  void _releaseCurrent() {
    final BackendPlayer? p = _player;
    if (p == null) return;
    _poll?.cancel();
    p.removeListener(_onValue);
    _player = null;
    unawaited(_safeDispose(p));
    // The surface drops the released view.
    _set(_state.value.copyWith(instanceId: 0));
  }
}
