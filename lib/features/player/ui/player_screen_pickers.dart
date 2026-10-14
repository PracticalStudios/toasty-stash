part of 'player_screen.dart';

/// Player screen: the "More" sheet (the settings lists are in the
/// settings window, `player_screen_menu.dart`).
extension _PlayerScreenPickers on _PlayerScreenState {
  // -------------------------------------------------------------- pickers

  Future<T?> _sheet<T>(Future<T?> Function() open) async {
    _hideTimer?.cancel();
    _sheetOpen = true;
    try {
      return await open();
    } finally {
      _sheetOpen = false;
      if (mounted) _scheduleHide();
    }
  }

  static String _audioLabel(AppLocalizations l, AudioTrackInfo t, int i) {
    final String? label = t.label?.trim().isNotEmpty ?? false ? t.label : null;
    final String? lang = t.language?.trim().isNotEmpty ?? false
        ? t.language!.toUpperCase()
        : null;
    if (label != null && lang != null) return '$label ($lang)';
    return label ?? lang ?? l.playerAudioTrackN(i + 1);
  }

  /// Fork "More" button: Markers, Details, Add marker here (P3.3: a new
  /// marker at the current position) and the transcode info toggle. (D75.5:
  /// no Up next row; the list is already under / beside the video. Video
  /// filters are not ported; see the packet report.) R22 adds the web UI's
  /// loop rows (loop this chapter; A-B loop) and "Set cover from current
  /// frame" when the server offers it.
  Future<void> _more() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final SceneCoverWriter? cover = ref.read(sceneCoverWriterProvider);
    final List<SceneMarkerCard> markers = _currentMarkers();
    // Add tag (D93 1 B): one row after Details; greyed offline.
    final bool canTag = ref.read(editSourceProvider) != null;
    final bool online =
        ref.read(connectivityProvider) == ConnectivityState.online;
    final PlayerChoice<String>? c = await _sheet(
      () => showPlayerOptions<String>(
        context,
        title: l.playerMore,
        sections: <PlayerOptionSection<String>>[
          PlayerOptionSection<String>(
            options: <PlayerOption<String>>[
              if (markers.isNotEmpty)
                PlayerOption<String>(
                  id: 'more-markers',
                  label: l.playerMarkersCount(markers.length),
                  value: 'markers',
                ),
              PlayerOption<String>(
                id: 'more-details',
                label: l.playerSceneDetails,
                value: 'details',
              ),
              if (canTag)
                PlayerOption<String>(
                  id: 'more-add-tag',
                  label: l.cardMenuAddTag,
                  value: 'add-tag',
                  enabled: online,
                ),
              PlayerOption<String>(
                id: 'more-add-marker',
                label: l.playerAddMarker,
                value: 'add-marker',
              ),
              if (cover != null)
                PlayerOption<String>(
                  id: 'more-cover-from-frame',
                  label: l.playerCoverFromFrame,
                  value: 'cover',
                ),
            ],
          ),
        ],
      ),
    );
    if (c == null || !mounted) return;
    switch (c.value) {
      case 'markers':
        await _chapters();
      case 'details':
        await _details();
      case 'add-tag':
        await _sheet(
          () => editItemTags(
            context,
            kind: editKindOf(BrowseKind.scene),
            id: _sceneId,
          ),
        );
      case 'add-marker':
        _addMarker();
      case 'cover':
        if (cover != null) await _coverFromFrame(cover);
    }
  }

  /// Opens the marker editor for a new marker at the current position;
  /// playback pauses meanwhile. Once the marker is saved the scene is read
  /// again so the seek bar shows it.
  void _addMarker() {
    final PlayerService? svc = _service;
    final Duration at = svc?.state.value.position ?? Duration.zero;
    unawaited(svc?.pause());
    final String sceneId = _sceneId;
    late final ProviderSubscription<EditEvent?> sub;
    sub = ref.listenManual<EditEvent?>(editEventsProvider, (
      EditEvent? _,
      EditEvent? e,
    ) {
      if (e == null || e.type != EditEventType.created) return;
      if (e.kind != editKindOf(BrowseKind.marker)) return;
      sub.close();
      if (mounted) {
        unawaited(
          ref.read(sceneDetailControllerProvider(sceneId).notifier).refresh(),
        );
      }
    });
    openEntityEditor(
      context,
      EditTarget.create(
        editKindOf(BrowseKind.marker),
        sceneId: sceneId,
        startSeconds: at.inMilliseconds / 1000,
      ),
    );
  }

  // ------------------------------------------------- loop and cover (R22)

  Duration get _now => _service?.state.value.position ?? Duration.zero;

  static String _clock(Duration d) =>
      SceneFormat.duration(d.inMilliseconds / 1000);

  /// The scene's markers as loaded now (a marker added here shows at once).
  List<SceneMarkerCard> _currentMarkers() =>
      ref.read(sceneDetailControllerProvider(_sceneId)).detail?.markers ??
      _detail?.markers ??
      const <SceneMarkerCard>[];

  /// Gear row next to Loop (D109 M5): "Loop this chapter" while a chapter
  /// plays and no loop is on. Null otherwise.
  PlayerMenuItem? _loopChapterItem(AppLocalizations l) {
    final List<SceneMarkerCard> markers = _currentMarkers();
    if (markers.isEmpty || _ab.range.active) return null;
    final SceneMarkerCard? chapter = PlayerChapters(markers).at(_now);
    if (chapter == null) return null;
    return PlayerMenuItem.option(
      id: 'settings-loop-chapter',
      label: l.playerLoopChapter,
      detail: chapter.displayTitle,
      onTap: () => _loopChapter(markers),
    );
  }

  /// Gear › More row (D109 M5): the A-B loop sets A, then B, then stops.
  PlayerMenuItem _abLoopItem(AppLocalizations l) {
    final AbRange r = _ab.range;
    final Duration? a = r.start, b = r.end;
    return PlayerMenuItem.option(
      id: 'settings-ab-loop',
      label: a == null
          ? l.playerAbSetStart
          : b == null
          ? l.playerAbSetEnd
          : l.playerAbClear,
      detail: a == null
          ? null
          : b == null
          ? l.playerAbStartAt(_clock(a))
          : l.playerAbRange(_clock(a), _clock(b)),
      onTap: _cycleAbLoop,
    );
  }

  /// Repeats the chapter playing now (its marker's range) from its start.
  void _loopChapter(List<SceneMarkerCard> markers) {
    final PlayerChapters chapters = PlayerChapters(markers);
    final SceneMarkerCard? m = chapters.at(_now);
    if (m == null) return;
    final ({Duration start, Duration end})? r = markerLoopRange(
      m,
      chapters.markers,
      _service?.state.value.duration ?? Duration.zero,
    );
    if (r == null) return;
    _ab.loopRange(r.start, r.end);
    _seekTo(r.start);
    _showFlash(
      Icons.repeat_one_rounded,
      AppLocalizations.of(context).playerLoopingChapter(m.displayTitle),
    );
  }

  /// The A-B control (web UI `abLoopPlugin`): A → B (loop) → off.
  void _cycleAbLoop() {
    final AppLocalizations l = AppLocalizations.of(context);
    final AbStep step = _ab.cycle(_now);
    final AbRange r = _ab.range;
    switch (step) {
      case AbStep.setStart:
        _showFlash(Icons.repeat_rounded, l.playerAbStartAt(_clock(r.start!)));
      case AbStep.looping:
        _showFlash(
          Icons.repeat_on_rounded,
          l.playerAbRange(_clock(r.start!), _clock(r.end!)),
        );
      case AbStep.cleared:
        _showFlash(Icons.repeat_rounded, l.playerAbOff);
    }
  }

  /// "Set cover from current frame": asks the server for a screenshot at
  /// the current position and confirms with a toast.
  Future<void> _coverFromFrame(SceneCoverWriter writer) async {
    final Duration at = _now;
    final String sceneId = _sceneId;
    final Result<String> r = await writer.coverFromFrame(
      sceneId,
      at.inMilliseconds / 1000,
    );
    if (!mounted) return;
    final AppLocalizations l = AppLocalizations.of(context);
    showStashToast(
      context,
      message: r.isOk
          ? l.playerCoverGenerating(_clock(at))
          : l.playerCoverFailed,
    );
  }
}
