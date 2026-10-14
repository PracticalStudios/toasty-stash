part of 'player_screen.dart';

/// Player screen: the end of a scene and the autoplay switch (YouTube
/// autoplay, owner finding O-F10).
///
/// D71.6: no end-of-scene "Up next" card and no countdown. At the end of
/// a scene, or on a skip forward past its end, the first Up next scene
/// (For you, D45.5) plays at once when autoplay is on; with autoplay off
/// (or nothing next) the scene stays ended with the controls and "Play
/// again". Up next only moves when the next scene really plays, and an
/// auto-advance never shows the resume prompt. The end-of-scene writes
/// are sent at the end, not when the next scene starts. Loop video never
/// ends, so it never advances.
extension _PlayerScreenUpNext on _PlayerScreenState {
  /// This player's Up next list.
  UpNextKey get _upNextKey => UpNextScope.of(context);

  Future<void> _onEnded() async {
    final PlayAccountingRun? run = _run;
    if (run != null) {
      // The end-of-scene writes are queued in order by the sender at this
      // call; the next scene does not wait for the server.
      unawaited(run.onEnded());
      run.release();
      if (identical(_run, run)) _run = null;
    }
    if (!mounted) return;
    // A hold still down at the end is over (the speed goes back).
    _hold(false);
    if (ref.read(playerSessionPrefsProvider).autoplayNext) {
      _advance();
      return;
    }
    // The mini player keeps its own overlay; the scene stays ended (play
    // starts over).
    if (!_isMini) _showControls(schedule: false);
  }

  /// A skip forward that reaches the end (D71.6) ends the scene now and
  /// plays the next one, as the end itself would; false when it should
  /// just seek (autoplay off, nothing next, a loop).
  bool _skipEnds(Duration target, Duration total) {
    if (total <= Duration.zero || target < total) return false;
    if (_loop || _ab.active) return false;
    if (!ref.read(playerSessionPrefsProvider).autoplayNext) return false;
    final SceneCard? next = ref.read(upNextFeedProvider(_upNextKey)).next;
    if (next == null || next.id == _sceneId) return false;
    unawaited(_onEnded());
    return true;
  }

  /// Plays the first Up next scene after an ended one.
  void _advance() {
    final UpNextFeed feed = ref.read(upNextFeedProvider(_upNextKey).notifier);
    final SceneCard? next = feed.advance(_sceneId);
    if (next == null) {
      _showControls(schedule: false);
      return;
    }
    feed.start(next);
    _switchTo(next.id, saveCurrent: false);
  }

  void _toggleAutoplay() {
    // O-F33: a direct toggle; the switch shows its own small hint (no
    // sheet, no dialog, no badge over the video).
    final bool on = !ref.read(playerSessionPrefsProvider).autoplayNext;
    ref.read(playerSessionPrefsProvider.notifier).setAutoplayNext(on);
    _showControls();
  }

  /// The chapter list (markers as chapters); a pick seeks there and hides
  /// the controls (fork marker row behaviour).
  Future<void> _chapters() async {
    final List<SceneMarkerCard> markers =
        ref.read(sceneDetailControllerProvider(_sceneId)).detail?.markers ??
        _detail?.markers ??
        const <SceneMarkerCard>[];
    if (markers.isEmpty) return;
    final SceneMarkerCard? m = await _sheet(
      () => showChapterList(
        context,
        chapters: PlayerChapters(markers),
        position: _service?.state.value.position ?? Duration.zero,
      ),
    );
    if (m == null || !mounted) return;
    _ab.jumpedTo(_seconds(m.seconds)); // outside the loop turns it off
    _seekTo(_seconds(m.seconds));
    _hideControls();
  }

  /// The next scene made ready while this one plays ([NextScenePrefetch],
  /// investigation F5). The container, not `ref`: also called from
  /// dispose.
  NextScenePrefetch _makeNextPrefetch() => NextScenePrefetch(
    load: (String id) => loadNextSceneDetail(_container, id),
    // Only a relay that is already running (this scene plays through it).
    prefetcher: () => _container.exists(mediaRelayProvider)
        ? _container.read(mediaRelayProvider).value
        : null,
    nextId: () =>
        mounted ? ref.read(upNextFeedProvider(_upNextKey)).nextId : null,
    allowed: () =>
        mounted && _container.read(preloadNextProvider) != PreloadVideos.off,
  );

  /// The player moves to [id]: its detail, when made ready, is used.
  void _seedPrefetched(String id) {
    final SceneDetail? d = _nextPre.take(id);
    if (d != null) seedNextSceneDetail(_container, d);
  }
}
