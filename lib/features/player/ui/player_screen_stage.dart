part of 'player_screen.dart';

/// Player screen: the stage's model and callbacks.
extension _PlayerScreenStage on _PlayerScreenState {
  Widget _stage(
    BuildContext context,
    AppLocalizations l, {
    required SceneDetailState st,
    required UpNextState upNext,
    required PlaybackPreferences prefs,
    required AsyncValue<PlayerLease?> lease,
    required bool fullscreen,
    required bool inline,
    required PlayerActionData actions,
  }) {
    _followFullscreen(fullscreen); // D168.3, before the model reads it.
    // D194: the pager's warm players follow the list after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _pagerSync());
    final SceneDetail? detail = st.detail;
    final PlayerLease? leaseValue = lease.value;
    final PlayerSessionPrefs session = ref.watch(playerSessionPrefsProvider);
    final double? startSeconds = _firstScene ? widget.startSeconds : null;
    if (lease.hasError && !lease.isLoading) _retryLease();
    // D199: a scene that could not be loaded (gone, no network) shows the
    // loading look while it is loaded again quietly (`_retryDetail`).
    if (st.phase == SceneDetailPhase.notFound ||
        st.phase == SceneDetailPhase.error) {
      _retryDetail();
    }
    final String? placeholderMessage = switch (st.phase) {
      SceneDetailPhase.noServer => l.playerNoServer,
      // The player service could not start (relay): D150, the loading
      // look while it is tried again quietly (`_retryLease`).
      _ => lease.hasValue && leaseValue == null ? l.playerNoServer : null,
    };
    // A Feed card's player shows (picture, time) from the first frame,
    // before the screen adopts it (review r1 P3-2: "0:00 / 0:00").
    // D194: after a pager move the old video is not shown any more.
    final bool pager = fullscreen && _pagerOn;
    final PlayerService? shown =
        _peekLive() ??
        (_pg.blank == _sceneId && _openedId != _sceneId ? null : _service);
    final PlayerLaunch? launch = ref.read(playerLaunchesProvider).of(_sceneId);
    final List<SceneMarkerCard> markers =
        detail?.markers ?? const <SceneMarkerCard>[];

    final PlayerStage stage = PlayerStage(
      key: _stageKey,
      surfaceKey: _surfaceKey,
      service: shown,
      model: PlayerStageModel(
        title: detail?.card.displayTitle ?? '',
        subtitle: detail == null ? null : _studioAndPerformers(detail.card),
        skipBackSeconds: prefs.skipBackSeconds,
        skipForwardSeconds: prefs.skipForwardSeconds,
        controlsVisible: _controlsVisible,
        controlsInstant: _controlsInstant,
        durationHint: _durationHint,
        markers: markers,
        scrubber: _sprites.value,
        scrubPosition: _scrub,
        placeholderMessage: placeholderMessage,
        // D177: never from Feed (its player route is the only one opened
        // fullscreen); the watch page keeps "Starts at" for a `?t=` jump.
        startsAt: !widget.fullscreen && startSeconds != null && startSeconds > 0
            ? l.scenePlayerStartsAt(SceneFormat.duration(startSeconds))
            : null,
        awaitingStart: _resumeAsk != null,
        captionsAvailable: _service?.captionOptions.isNotEmpty ?? false,
        oCount: _oCount ?? detail?.card.oCounter ?? 0,
        oSaving: _oSaving,
        scale: _scale,
        debugLines: _debugLines(l),
        debugLinesSpoken: _debugLines(l, spoken: true),
        skipIndicatorSeconds: _skipSeconds,
        skipIndicatorSerial: _skipSerial,
        fullscreen: fullscreen,
        holding: _holding,
        flash: _flash,
        captionStyle: session.captionStyle,
        autoplayAvailable: upNext.hasNext || upNext.loading,
        autoplayNext: session.autoplayNext,
        liked: actions.liked,
        inline: inline,
        actionRow: actions,
        // Before the scene is loaded: the tapped card's picture (D71.5).
        poster:
            switch (detail?.card.paths.screenshot ??
                launch?.posterUrl ??
                (_pg.blank == _sceneId ? _pg.blankPoster : null)) {
              final String url when url.isNotEmpty =>
                ref.watch(sessionImageLoaderProvider)?.provider(url),
              _ => null,
            } ??
            launch?.poster,
      ),
      actions: PlayerStageActions(
        togglePlay: _togglePlay,
        seekBy: _seekBy,
        toggleControls: _toggleControls,
        scrubStart: _scrubStart,
        scrubUpdate: _scrubUpdate,
        scrubEnd: _scrubEnd,
        captions: _pickCaptions,
        settings: _settings,
        captionsAnchor: _menu.captions,
        settingsAnchor: _menu.gear,
        more: _more,
        addO: _addO,
        close: () => unawaited(_minimise()),
        closeLabel: _canDock ? l.playerMinimize : null,
        // D194: in the Feed's full screen the drag is the pager's.
        pullDown: pager
            ? _pageDrag
            : _pullsToDock(fullscreen)
            ? _pullDown
            : null,
        pullEnd: pager
            ? _pageEnd
            : _pullsToDock(fullscreen)
            ? (double dy, double vy) => unawaited(_pullEnd(dy, vy))
            : null,
        skipIndicatorDone: () {
          if (mounted) _rebuild(() => _skipSeconds = 0);
        },
        previous: _previousOrRestart,
        next: upNext.hasNext ? _next : null,
        toggleFullscreen: _toggleFullscreen,
        swipe: _onSwipe,
        hold: _hold,
        scaleToFit: () => _rebuild(() => _scale = VideoScale.fit),
        toggleAutoplay: _toggleAutoplay,
        chapters: markers.isEmpty ? null : () => unawaited(_chapters()),
        sideSwipe: _sideSwipe(fullscreen),
        upNext: fullscreen ? _showUpNext : null,
      ),
    );
    return _withLevels(
      pager ? _pagerSlide(stage) : stage,
      fullscreen: fullscreen,
    );
  }

  /// The action row / pills (D43): Like, O-count, Chapters, Details, More.
  /// Up next is not here: under the video the list is already shown
  /// (D75.5); in fullscreen a swipe up opens it (D80.1).
  PlayerActionData _actionData(SceneDetail? detail) {
    final SaveActions save = _save(detail);
    return PlayerActionData(
      liked: ref.watch(feedLikedProvider(feedSceneKey(_sceneId))),
      oCount: _oCount ?? detail?.card.oCounter ?? 0,
      oSaving: _oSaving,
      hasChapters: detail?.markers.isNotEmpty ?? false,
      saved: save.saved,
      onSave: save.onTap,
      onSaveMenu: save.onLongPress,
      onLike: () => ref
          .read(feedLikesProvider.notifier)
          .toggle(
            feedLikePostOfScene(
              _sceneId,
              card: detail?.card,
              title: detail?.card.displayTitle ?? '',
            ),
          ),
      onAddO: _addO,
      onChapters: () => unawaited(_chapters()),
      onDetails: () => unawaited(_details()),
      onMore: _more,
    );
  }

  /// The Save button's state and actions (D104 4 D): a tap saves to the
  /// last list used, a long press opens "Save to…".
  SaveActions _save(SceneDetail? detail) => saveActionsFor(
    ref,
    context,
    _sceneId,
    cardGroups: <String>[
      for (final SceneGroupLink g in detail?.card.groups ?? const [])
        g.group.id,
    ],
  );

  /// "Studio · Performer, Performer" under the fullscreen title (mockup
  /// blend `.ttl .s`).
  static String? _studioAndPerformers(SceneCard c) {
    final String line = <String>[
      if (c.studio != null) c.studio!.name,
      if (c.performers.isNotEmpty)
        c.performers.map((PerformerRef p) => p.name).take(3).join(', '),
    ].join(' · ');
    return line.isEmpty ? null : line;
  }

  /// Shows [text] with [icon] briefly over the video.
  void _showFlash(IconData icon, String text) =>
      _rebuild(() => _flash = PlayerFlash(icon, text, ++_flashSerial));
}
