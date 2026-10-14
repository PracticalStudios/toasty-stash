part of 'player_screen.dart';

/// Player screen: the settings window's lists that open from the first
/// one (D60.3): audio track, quality and stream, speed, video scale and
/// caption style.
extension _PlayerScreenMenuPages on _PlayerScreenState {
  /// Audio tracks (read from the player when the list opens).
  PlayerMenuPage _audioPage() {
    final AppLocalizations l = AppLocalizations.of(context);
    return PlayerMenuPage(
      id: 'audio',
      title: l.playerAudio,
      emptyMessage: l.playerNoAudioTracks,
      items: () async {
        final PlayerService? svc = _service;
        if (svc == null) return const <PlayerMenuItem>[];
        final List<AudioTrackInfo> tracks =
            (await svc.audioTracks()).valueOrNull ?? const <AudioTrackInfo>[];
        if (tracks.length < 2) return const <PlayerMenuItem>[];
        return <PlayerMenuItem>[
          for (int i = 0; i < tracks.length; i++)
            PlayerMenuItem.option(
              id: 'audio-${tracks[i].id}',
              label: _PlayerScreenPickers._audioLabel(l, tracks[i], i),
              selected: tracks[i].selected,
              onTap: () => unawaited(svc.selectAudioTrack(tracks[i].id)),
            ),
        ];
      },
    );
  }

  /// Quality: the open stream's own video tracks with Auto (offered only
  /// when there are two or more). Main has no stream or transcode choice
  /// (D193). Built at once from the tracks read when the stream became
  /// ready, so it never waits.
  PlayerMenuPage _qualityPage() {
    final AppLocalizations l = AppLocalizations.of(context);
    return PlayerMenuPage(
      id: 'quality',
      title: l.playerSettingsQuality,
      items: () {
        final PlayerService? svc = _service;
        if (svc == null || !identical(_choice.tracksOf, svc)) {
          return const <PlayerMenuItem>[];
        }
        final List<VideoTrackInfo> tracks = _choice.tracks;
        final bool anySelected = tracks.any((VideoTrackInfo t) => t.selected);
        return <PlayerMenuItem>[
          PlayerMenuItem.option(
            id: 'quality-auto',
            label: l.playerQualityAuto,
            selected: !anySelected,
            onTap: () => unawaited(svc.selectVideoTrack(null)),
          ),
          for (final VideoTrackInfo t in tracks)
            PlayerMenuItem.option(
              id: 'quality-${t.id}',
              label: t.height == null ? t.id : l.playerQualityHeight(t.height!),
              selected: t.selected,
              onTap: () => unawaited(svc.selectVideoTrack(t.id)),
            ),
        ];
      },
    );
  }

  /// Speed: the fine control (0.05 steps, applied as it moves) over the
  /// fork's presets.
  PlayerMenuPage _speedPage() {
    final AppLocalizations l = AppLocalizations.of(context);
    return PlayerMenuPage(
      id: 'speed',
      title: l.playerSpeed,
      header: SpeedStepper(
        initial: _currentSpeed,
        onChanged: (double v) {
          _rebuild(() => _speed = v);
          unawaited(_service?.setPlaybackSpeed(v));
        },
      ),
      items: () {
        final double current = _currentSpeed;
        final List<double> options = <double>{
          ..._PlayerScreenSettings.speedOptions,
          current,
        }.toList()..sort();
        return <PlayerMenuItem>[
          for (final double v in options)
            PlayerMenuItem.option(
              id: 'speed-${speedText(v)}',
              label: l.playerSpeedOption(speedText(v)),
              selected: v == current,
              onTap: () {
                _rebuild(() => _speed = v);
                unawaited(_service?.setPlaybackSpeed(v));
              },
            ),
        ];
      },
    );
  }

  /// Caption style: text size and background (YouTube caption options).
  PlayerMenuPage _captionStylePage() {
    final AppLocalizations l = AppLocalizations.of(context);
    void set(CaptionStyle st) =>
        ref.read(playerSessionPrefsProvider.notifier).setCaptionStyle(st);
    return PlayerMenuPage(
      id: 'caption-style',
      title: l.playerCaptionStyle,
      items: () {
        final CaptionStyle st = ref
            .read(playerSessionPrefsProvider)
            .captionStyle;
        return <PlayerMenuItem>[
          PlayerMenuItem.heading(l.playerCaptionSize),
          for (final double v in PlayerTokens.captionScales)
            PlayerMenuItem.option(
              id: 'caption-size-${(v * 100).round()}',
              label: l.playerCaptionSizeOption((v * 100).round()),
              selected: v == st.scale,
              onTap: () => set(st.copyWith(scale: v)),
            ),
          PlayerMenuItem.heading(l.playerCaptionBackground),
          for (final (CaptionBackground b, String label)
              in <(CaptionBackground, String)>[
                (CaptionBackground.box, l.playerCaptionBgBox),
                (CaptionBackground.opaque, l.playerCaptionBgOpaque),
                (CaptionBackground.none, l.playerCaptionBgNone),
              ])
            PlayerMenuItem.option(
              id: 'caption-bg-${b.name}',
              label: label,
              selected: b == st.background,
              onTap: () => set(st.copyWith(background: b)),
            ),
        ];
      },
    );
  }
}
