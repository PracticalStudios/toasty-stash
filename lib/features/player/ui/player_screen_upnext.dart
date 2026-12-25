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

  /// Up next is a video list ("Play all", D260).
  bool get _playsList =>
      ref.read(upNextFeedProvider(_upNextKey).notifier).isList;

  /// In a video list, a video whose file is missing is passed over (D260):
  /// the next one plays, at most twice in a row (the third shows its
  /// notice, as does the last video of the list).
  void _skipMissing() {
    if (!_playsList) return;
    final String id = _sceneId;
    final UpNextKey key = _upNextKey;
    void skip() {
      if (!mounted || _sceneId != id) return;
      final SceneCard? next = ref.read(upNextFeedProvider(key)).next;
      if (!_missing.onError(hasNext: next != null)) return;
      _advance();
      ref.read(upNextFeedProvider(key).notifier).forget(id);
    }

    // Not from a build; and the list may still be on its way.
    ProviderSubscription<bool>? wait;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      wait = ref.listenManual<bool>(
        upNextFeedProvider(key).select((UpNextState s) => s.loading),
        (bool? _, bool loading) {
          if (loading) return;
          wait?.close();
          WidgetsBinding.instance.addPostFrameCallback((_) => skip());
          WidgetsBinding.instance.scheduleFrame();
        },
      );
      if (!ref.read(upNextFeedProvider(key)).loading) {
        wait?.close();
        skip();
      }
    });
    WidgetsBinding.instance.scheduleFrame();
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

  /// A row of the playing list's opened list: that video plays now, and the
  /// list goes on after it.
  void _pickListRow(SceneCard card, int place, int position) {
    final UpNextFeed feed = ref.read(upNextFeedProvider(_upNextKey).notifier);
    final SceneCard? c = feed.jumpTo(card, place, position, _sceneId);
    if (c == null) return;
    feed.start(c);
    _switchTo(c.id, saveCurrent: true, ask: true);
  }

  /// A suggestion beside a playing list opens like a card anywhere else: a
  /// player of its own over this one, which waits, paused. Back returns.
  void _openSuggestion(SceneCard card) {
    _sh.suggesting = true;
    SceneCardActions.play(context, ref, card.id);
  }

  /// [page], the suggestion's player, opened over this one: the video here
  /// waits (also one still opening, when it would start).
  void _coveredBy(Object page) {
    _sh.suggesting = false;
    _sh.over = page;
    final PlayerService? svc = _service;
    if (svc == null) return;
    _sh.resume = svc.state.value.playing;
    _sh.resumeFor = _serviceId;
    _holdCovered(svc);
  }

  /// Whether a video being opened starts playing: not under another page,
  /// where it starts on the way back instead.
  bool _playsNow(bool wanted) {
    if (_sh.over == null) return wanted;
    // The video already held, opened again (its player was dropped under
    // the other page): it was paused here, so it still resumes.
    _sh.resume = _sh.resumeFor == _sceneId ? _sh.resume || wanted : wanted;
    _sh.resumeFor = _sceneId;
    return false;
  }

  /// Keeps [svc] paused while this page is covered, one it opens meanwhile
  /// included (a tapped video whose details came after the tap).
  void _holdCovered(PlayerService svc) {
    if (_sh.over == null) return;
    final VoidCallback? last = _sh.hold;
    if (last != null) _sh.held?.state.removeListener(last);
    void hold() {
      if (!svc.state.value.playing) return;
      _sh.resume = true;
      scheduleMicrotask(() {
        if (_sh.over != null) unawaited(svc.pause());
      });
    }

    _sh.held = svc;
    _sh.hold = hold;
    svc.state.addListener(hold);
    hold();
  }

  /// Unregisters this screen; the list player under a suggestion's page is
  /// told it is on top again.
  void _unregisterScreen() {
    _openScreens.remove(this);
    _release();
    for (final _PlayerScreenState o in _openScreens) {
      if (identical(o._sh.over, this)) {
        // After this page is gone (it restores the system bars and the
        // orientation as it goes).
        scheduleMicrotask(o._uncovered);
      }
    }
  }

  void _release() {
    final VoidCallback? hold = _sh.hold;
    if (hold != null) _sh.held?.state.removeListener(hold);
    _sh.hold = null;
    _sh.held = null;
    _sh.over = null;
  }

  void _uncovered() {
    if (!mounted || _disposed) return;
    final bool resume = _sh.resume;
    _release();
    _sh.resume = false;
    if (resume) unawaited(_service?.play());
    if (_lock != _OrientationLock.none) _lockTo(_lock);
    _rebuild(() => _immersiveApplied = null);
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
