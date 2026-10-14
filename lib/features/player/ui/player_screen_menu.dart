part of 'player_screen.dart';

/// The settings window's state: which control it hangs from and the list
/// it opened with (null = closed).
class _PlayerMenu {
  final AnchoredWindowAnchor gear = AnchoredWindowAnchor(
    debugLabel: 'player-settings-anchor',
  );
  final AnchoredWindowAnchor captions = AnchoredWindowAnchor(
    debugLabel: 'player-captions-anchor',
  );
  AnchoredWindowAnchor? at;
  PlayerMenuPage? root;

  bool get open => root != null;
}

/// Player screen: the settings window (D58.8 / D60.3, YouTube): the gear
/// opens Quality, Playback speed, Captions, Loop and More in a small
/// window anchored under it; the captions button opens the captions list
/// the same way under itself. Nothing here is a bottom sheet.
extension _PlayerScreenMenu on _PlayerScreenState {
  void _openMenu(AnchoredWindowAnchor at, PlayerMenuPage root) {
    _hideTimer?.cancel();
    _rebuild(() {
      _menu
        ..at = at
        ..root = root;
      _sheetOpen = true;
    });
  }

  void _closeMenu() {
    if (!_menu.open) return;
    _rebuild(() {
      _menu.root = null;
      _sheetOpen = false;
    });
    _scheduleHide();
  }

  /// [page] with the window's host (the window itself floats in the root
  /// overlay, over the page and the video).
  Widget _withMenu(BuildContext context, Widget page) {
    final AnchoredWindowAnchor at = _menu.at ?? _menu.gear;
    final PlayerMenuPage? root = _menu.root;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        page,
        AnchoredWindowHost(
          open: root != null,
          shown: !_isMini,
          link: at.link,
          anchorKey: at.key,
          windowKey: PlayerMenuLook.windowKey,
          barrierKey: PlayerMenuLook.barrierKey,
          maxWidth: PlayerMenuLook.maxWidth,
          semanticLabel: AppLocalizations.of(context).playerSettings,
          onDismiss: _closeMenu,
          child: root == null
              ? null
              : PlayerSettingsMenu(
                  key: ValueKey<String>('player-menu-${root.id}'),
                  root: root,
                  onClose: _closeMenu,
                ),
        ),
      ],
    );
  }

  /// The gear.
  void _settings() => _openMenu(_menu.gear, _rootPage());

  /// The open stream's video tracks for the Quality row and page, read in
  /// the background once it is ready (bounded; the settings never wait).
  void _readTracks() {
    final PlayerService? svc = _service;
    _choice
      ..tracks = const <VideoTrackInfo>[]
      ..tracksOf = null;
    if (svc == null || svc.state.value.status != PlayerStatus.ready) return;
    unawaited(
      svc.videoTracks().timeout(const Duration(seconds: 2)).then((
        Result<List<VideoTrackInfo>> r,
      ) {
        if (!mounted || _service != svc) return;
        _choice
          ..tracks = r.valueOrNull ?? const <VideoTrackInfo>[]
          ..tracksOf = svc;
      }, onError: (Object _) {}),
    );
  }

  /// The captions button (and the C key): the captions list under it.
  void _pickCaptions() {
    if (_service == null) return;
    _openMenu(_menu.captions, _captionsPage());
  }

  PlayerMenuPage _rootPage() {
    final AppLocalizations l = AppLocalizations.of(context);
    return PlayerMenuPage(
      id: 'root',
      title: l.playerSettings,
      items: () {
        final PlayerSnapshot s =
            _service?.state.value ?? const PlayerSnapshot();
        final double speed = _currentSpeed;
        return <PlayerMenuItem>[
          // Only the stream's own video tracks are a choice (D193: no
          // stream or transcode choice); the row shows when there are two.
          if (identical(_choice.tracksOf, _service) &&
              _choice.tracks.length >= 2)
            PlayerMenuItem.link(
              id: 'settings-quality',
              icon: Icons.tune_rounded,
              label: l.playerSettingsQuality,
              page: _qualityPage,
            ),
          PlayerMenuItem.link(
            id: 'settings-speed',
            icon: Icons.slow_motion_video_rounded,
            label: l.playerSpeed,
            detail: speed == 1
                ? l.playerSpeedNormal
                : l.playerSpeedOption(speedText(speed)),
            page: _speedPage,
          ),
          // D109 M6: no Captions row when the scene has no captions.
          if (_service?.captionOptions.isNotEmpty ?? false)
            PlayerMenuItem.link(
              id: 'settings-captions',
              icon: Icons.closed_caption_outlined,
              label: l.playerCaptions,
              detail: s.activeCaption == null
                  ? l.playerCaptionsOff
                  : s.activeCaption!.languageCode.toUpperCase(),
              page: _captionsPage,
            ),
          PlayerMenuItem.toggle(
            id: 'settings-loop',
            icon: Icons.repeat_rounded,
            label: l.playerLoop,
            on: _loop,
            onTap: () => unawaited(_setLoop(!_loop)),
          ),
          ?_loopChapterItem(l),
          PlayerMenuItem.link(
            id: 'settings-more',
            icon: Icons.settings_outlined,
            label: l.playerSettingsMore,
            page: _morePage,
          ),
        ];
      },
    );
  }

  /// More: audio track, caption style, stats for nerds, A-B loop, the
  /// swipe switches (D67).
  PlayerMenuPage _morePage() {
    final AppLocalizations l = AppLocalizations.of(context);
    return PlayerMenuPage(
      id: 'more',
      title: l.playerSettingsMore,
      items: () {
        final bool captions = _service?.captionOptions.isNotEmpty ?? false;
        final CaptionStyle style = ref
            .read(playerSessionPrefsProvider)
            .captionStyle;
        return <PlayerMenuItem>[
          PlayerMenuItem.link(
            id: 'settings-audio',
            icon: Icons.audiotrack_outlined,
            label: l.playerAudio,
            page: _audioPage,
          ),
          if (captions)
            PlayerMenuItem.link(
              id: 'settings-caption-style',
              icon: Icons.text_fields_rounded,
              label: l.playerCaptionStyle,
              detail: l.playerCaptionSizeOption((style.scale * 100).round()),
              page: _captionStylePage,
            ),
          PlayerMenuItem.toggle(
            id: 'settings-stats',
            icon: Icons.query_stats_rounded,
            label: l.playerStats,
            on: _showDebug,
            onTap: () => _rebuild(() => _showDebug = !_showDebug),
          ),
          _abLoopItem(l),
          ..._levelItems(l),
          // D89.2 (option B): the way out to the full Playback settings,
          // the same page opener a performer uses.
          PlayerMenuItem.navigate(
            id: 'settings-more-player',
            icon: Icons.settings_outlined,
            label: l.playerMoreSettings,
            onTap: _openPlayerSettings,
          ),
        ];
      },
    );
  }

  /// "More player settings" (D89.2): closes the player and opens
  /// Settings › Playback.
  void _openPlayerSettings() {
    final NavIntents nav = ref.read(navIntentsProvider);
    _close();
    nav.push(SettingsRoutes.section(SettingsSectionId.playback));
  }

  /// Captions: off, then each caption file of the scene.
  PlayerMenuPage _captionsPage() {
    final AppLocalizations l = AppLocalizations.of(context);
    return PlayerMenuPage(
      id: 'captions',
      title: l.playerCaptions,
      emptyMessage: l.playerNoCaptions,
      items: () {
        final PlayerService? svc = _service;
        final List<SubtitleSource> options =
            svc?.captionOptions ?? const <SubtitleSource>[];
        if (svc == null || options.isEmpty) return const <PlayerMenuItem>[];
        final SubtitleSource? active = svc.state.value.activeCaption;
        return <PlayerMenuItem>[
          PlayerMenuItem.option(
            id: 'caption-off',
            label: l.playerCaptionsOff,
            selected: active == null,
            onTap: () => unawaited(_selectCaption(svc, null)),
          ),
          for (final SubtitleSource o in options)
            PlayerMenuItem.option(
              id: 'caption-${o.languageCode}-${o.captionType}',
              label: l.playerCaptionOption(
                o.languageCode.toUpperCase(),
                o.captionType,
              ),
              selected: active?.uri == o.uri,
              onTap: () => unawaited(_selectCaption(svc, o)),
            ),
        ];
      },
    );
  }

  Future<void> _selectCaption(PlayerService svc, SubtitleSource? c) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Result<void> r = await svc.selectCaption(c);
    if (!r.isOk && mounted) {
      showStashToast(context, message: l.playerCaptionsFailed);
    }
  }
}
