part of 'player_screen.dart';

/// The D150 quiet retries of a failed video (the original again) and of a
/// player service that could not start, and the open stream's video tracks.
class _Choice {
  Timer? retry;
  int retries = 0;
  Timer? leaseRetry;
  int leaseRetries = 0;

  /// D199 quiet reload of a scene detail that failed, for [detailFor].
  Timer? detailRetry;
  int detailRetries = 0;
  String? detailFor;

  /// A lease whose pool was already gone when the lost player was opened
  /// again on it ([_PlayerScreenRetry._openWhenReady]); the next one is
  /// tried.
  PlayerLease? deadLease;

  /// The lost player's scene, position, caption and whether it played,
  /// for its reopen ([_PlayerScreenRetry._takeReopen]).
  _Reopen? reopen;

  /// Whether the player played (or a drag had paused it) when it was lost.
  bool? lostPlaying;

  /// The lost player's caption, selected again once an open of its scene
  /// succeeds ([_PlayerScreenRetry._captionsAfterOpen]).
  ({String id, SubtitleSource pick})? caption;

  /// Video tracks of [tracksOf]'s stream, read in the background once it is
  /// ready (the settings never wait for them).
  List<VideoTrackInfo> tracks = const <VideoTrackInfo>[];
  PlayerService? tracksOf;

  void cancel() {
    retry?.cancel();
    leaseRetry?.cancel();
    detailRetry?.cancel();
  }
}

typedef _Reopen = ({String id, Duration at, bool? play});

/// Player screen: the quiet retry of a failed video (D150).
extension _PlayerScreenRetry on _PlayerScreenState {
  /// Opens the scene once its detail and a player lease are there. Also
  /// opens it again when the player it holds was disposed under it: the
  /// session's pool is replaced (the relay restarts after its worker died,
  /// a new API key or login, sign-out, a server edit) and disposes every
  /// player, the one on screen included. The reopen goes to the new lease
  /// at the same position, playing as before, with the loading look and no
  /// text meanwhile (D199); without a lease (signed out, server gone) the
  /// loading look stays until one comes back. Called from the build.
  void _openWhenReady(SceneDetailState st, PlayerLease? lease) {
    if (st.detail == null || lease == null) return;
    if (identical(lease, _choice.deadLease)) return;
    if (_openedId == _sceneId && !_playerLost) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final SceneDetail? d = st.detail;
      if (!mounted || _disposed || d == null) return;
      if (identical(lease, _choice.deadLease)) return;
      if (_openedId == _sceneId && _playerLost) {
        _openedId = _serviceId = null;
        final PlayerSnapshot was = _service!.state.value;
        _choice.reopen = (
          id: _sceneId,
          at: was.position,
          play: _choice.lostPlaying ?? _last.playing,
        );
        final SubtitleSource? cc = was.activeCaption;
        _choice
          ..lostPlaying = null
          ..caption = cc == null ? null : (id: _sceneId, pick: cc);
        _service?.state.removeListener(_onSnapshot);
        _failureSub?.cancel();
        // The same lease (its pool still open) gave the player up; its
        // hold on it ends here so the reopen's hold is the only one.
        if (identical(lease, _lease)) unawaited(lease.release(_sceneId));
        _service = null;
      }
      if (_openedId == _sceneId) return;
      final _Reopen? keep = _choice.reopen;
      try {
        _ensureOpen(lease, d);
      } on StateError {
        // That lease's pool is closed too: wait for the next lease.
        _openedId = null;
        _choice
          ..deadLease = lease
          ..reopen = keep;
        // A Feed player taken for this open goes back to its card (or is
        // forgotten when it died with its pool), never left playing unseen.
        final LivePlayer? live = _live.player;
        if (live != null && !identical(live.service, _service)) {
          _live.player = null;
          _stopWaitingReady(live.service);
          live.service.state.value.status == PlayerStatus.disposed
              ? live.dropped?.call()
              : live.giveBack();
        }
      }
    });
  }

  /// The reopen saved for the scene now opening, taken once (null for a
  /// normal open).
  _Reopen? _takeReopen() {
    final _Reopen? r = _choice.reopen;
    _choice.reopen = null;
    if (_choice.caption?.id != _sceneId) _choice.caption = null;
    return r?.id == _sceneId ? r : null;
  }

  /// After an open of [scene] on [svc]: a lost player's caption is
  /// selected again only once an open succeeded ([ok]); until then it is
  /// kept for the quiet retry that does (D199: a failed open never asks
  /// the relay for a caption, so no track toast over the loading look).
  /// Otherwise the default captions.
  void _captionsAfterOpen(PlayerService svc, PlayableScene scene, bool ok) {
    final ({String id, SubtitleSource pick})? keep = _choice.caption;
    if (keep == null || keep.id != scene.id) {
      unawaited(_captionsByDefault(svc, scene));
    } else if (ok && svc.state.value.status != PlayerStatus.failed) {
      _choice.caption = null;
      unawaited(svc.selectCaption(keep.pick));
    }
  }

  /// The player held for the scene was disposed under the page (its pool
  /// was replaced or closed).
  bool get _playerLost => _service?.state.value.status == PlayerStatus.disposed;

  /// D150: a video that failed shows the loading look and its original is
  /// tried again quietly after 5, 15, 30 and 60 s, then every 60 s, at
  /// most [quietRetryLimit] times per scene (an invisible cap that saves
  /// data). Leaving or Next stops it.
  void _scheduleQuietRetry() {
    _choice.retry?.cancel();
    if (_choice.retries >= quietRetryLimit) return;
    final String sceneId = _sceneId;
    _choice.retry = Timer(quietRetryDelay(_choice.retries), () {
      _choice.retry = null;
      if (!mounted || _disposed || _sceneId != sceneId) return;
      if (_service?.state.value.status != PlayerStatus.failed &&
          _localFailure == null) {
        return;
      }
      _choice.retries++;
      unawaited(_retry());
    });
  }

  /// D150: the player service could not start (the local relay): the
  /// loading look stays and the service is started again quietly on the
  /// same pauses, at most [quietRetryLimit] times. Called from the build;
  /// it only arms a timer.
  void _retryLease() {
    if (_choice.leaseRetry?.isActive ?? false) return;
    if (_choice.leaseRetries >= quietRetryLimit) return;
    _choice.leaseRetry = Timer(quietRetryDelay(_choice.leaseRetries), () {
      if (!mounted || _disposed) return;
      _choice.leaseRetries++;
      ref
        ..invalidate(mediaRelayProvider)
        ..invalidate(playerLeaseProvider);
    });
  }

  /// D199: the scene's detail could not be loaded (a deleted scene, no
  /// network as the page opened): the loading look stays and the detail
  /// is loaded again quietly on the same pauses, at most [quietRetryLimit]
  /// times per scene; after that the loading look simply stays. Called
  /// from the build; it only arms a timer.
  void _retryDetail() {
    final String id = _sceneId;
    if (_choice.detailFor != id) {
      _choice.detailRetry?.cancel();
      _choice
        ..detailRetry = null
        ..detailRetries = 0
        ..detailFor = id;
    }
    if (_choice.detailRetry?.isActive ?? false) return;
    if (_choice.detailRetries >= quietRetryLimit) return;
    _choice.detailRetry = Timer(quietRetryDelay(_choice.detailRetries), () {
      _choice.detailRetry = null;
      if (!mounted || _disposed || _sceneId != id) return;
      _choice.detailRetries++;
      unawaited(ref.read(sceneDetailControllerProvider(id).notifier).retry());
    });
  }
}
