part of 'player_screen.dart';

/// Player screen: speed, scale and loop state behind the settings window
/// (`player_screen_menu.dart`), Up next, details and the pages they open.
extension _PlayerScreenSettings on _PlayerScreenState {
  /// Fork `speedOptions` (the presets under the fine control).
  static const List<double> speedOptions = <double>[
    0.25,
    0.5,
    0.75,
    1,
    1.25,
    1.5,
    2,
  ];

  double get _currentSpeed {
    final double s =
        _speed ?? ref.read(playbackPreferencesProvider).defaultSpeed;
    return s >= PlayerTokens.speedMin && s <= PlayerTokens.speedMax ? s : 1;
  }

  /// Loop video: the native player repeats the scene (no end, so no "Up
  /// next"); kept for every scene of this player.
  Future<void> _setLoop(bool on) async {
    _rebuild(() => _loop = on);
    await _service?.setLooping(on);
  }

  /// Fullscreen Up next (D80.1: a swipe up on the middle of the video,
  /// or the video's TalkBack action): a side panel (wide) or a sheet. A
  /// pick plays that scene. Under the video the list is already shown
  /// (D75.5).
  void _showUpNext() => unawaited(_upNextPanel());

  Future<void> _upNextPanel() async {
    final AppLocalizations l = AppLocalizations.of(context);
    // What to do once the panel is gone.
    final VoidCallback? picked = await _sheet(
      () => showPlayerPanel<VoidCallback>(
        context,
        title: l.playerUpNext,
        // D52.1: no Up next title; it stays the panel's TalkBack label.
        showTitle: false,
        body: (BuildContext sheet) => CustomScrollView(
          key: const ValueKey<String>('player-up-next-sheet'),
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              sliver: UpNextSliver(
                side: true,
                onPick: (SceneCard c) =>
                    Navigator.of(sheet).pop(() => _pickUpNext(c)),
                onRow: (SceneCard c, int place, int position) =>
                    Navigator.of(sheet)
                        .pop(() => _pickListRow(c, place, position)),
                onSuggestion: (SceneCard c) =>
                    Navigator.of(sheet).pop(() => _openSuggestion(c)),
                // D66.1: the circle opens the performer; the panel closes
                // first, then the player (the opener's path).
                onPerformer: (PerformerRef pr) {
                  Navigator.of(sheet).pop();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _openPerformerPage(pr);
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) picked();
  }

  /// Fork "Details" (`SceneDetailsOverlay`): pauses, shows the scene's
  /// description, performers, tags, studio and files; playback resumes
  /// when it closes. A performer, tag, the studio or "Open scene page"
  /// closes the player and opens that page (owner finding O-F7).
  Future<void> _details() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final SceneDetail? d = _detail;
    if (d == null) return;
    final PlayerService? svc = _service;
    final bool wasPlaying = svc?.state.value.playing ?? false;
    if (wasPlaying) await svc?.pause();
    if (!mounted) return;
    final _PageTarget? open = await _sheet(
      () => showPlayerPanel<_PageTarget>(
        context,
        title: l.playerSceneDetails,
        body: (BuildContext sheet) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            0,
            StashTokens.space4,
            StashTokens.space4,
          ),
          child: PlayerSceneDetails(
            detail: d,
            onOpen: (BrowseKind? kind, String id, String name) =>
                Navigator.of(sheet).pop(_PageTarget(kind, id, name)),
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (open != null) {
      _openPage(open.kind, open.id, open.name);
      return;
    }
    if (wasPlaying) unawaited(_service?.play());
  }

  /// Closes the player (its close saves the resume point as usual) and
  /// opens a page on the stack below: the entity [kind] [id], or the
  /// playing scene's page when [kind] is null.
  void _openPage(BrowseKind? kind, String id, String name) {
    final NavIntents nav = ref.read(navIntentsProvider);
    _close();
    nav.push(
      BrowseRoutes.detail(
        kind ?? BrowseKind.scene,
        id,
        title: name,
        // A performer opened from the player (its row or an Up next card)
        // opens on Videos (OC100).
        tab: kind == BrowseKind.performer ? EntityChannelChip.videos.id : null,
      ),
    );
  }

  /// Opens a performer's page from a performer chip or an Up next card's
  /// circle (D66.1), the same path as [PlayerSceneHeader.onPerformer].
  void _openPerformerPage(PerformerRef pr) =>
      _openPage(BrowseKind.performer, pr.id, pr.name);
}

/// A page picked in the details.
class _PageTarget {
  const _PageTarget(this.kind, this.id, this.name);
  final BrowseKind? kind;
  final String id;
  final String name;
}
