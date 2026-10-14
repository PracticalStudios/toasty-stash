part of 'player_stage.dart';

/// Player stage: the controls layer of the "Proposed blend" (D43, player
/// mockup `index.html` variant "blend"):
///
/// * top: close, (fullscreen) title with studio and performers, the
///   autoplay switch, captions and settings;
/// * center: previous, play / pause, next;
/// * bottom: the time (tap: elapsed / remaining) with the chapter title,
///   (fullscreen) zoom and the fullscreen button, the seek bar, and
///   (fullscreen) the action row. On the embedded video the actions sit
///   under the video instead, and the bar is not part of the controls
///   ([_edgeBar], D173): the panel keeps its place above the bar's touch
///   zone, so the time row sits where it did.
///
/// While scrubbing everything but the bar row and the preview fades out
/// (mockup `.scrubbing`).
extension _PlayerStageControls on _PlayerStageState {
  Widget _controls(
    BuildContext context,
    AppLocalizations l,
    PlayerSnapshot s,
    double width, {
    required bool ready,
  }) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final PlayerStageModel m = widget.model;
    final PlayerStageActions a = widget.actions;
    // The "Up next" card replaces the controls while it shows.
    final bool visible = m.controlsVisible;
    final bool scrubbing = m.scrubPosition != null;
    // D167 / D168: the quick fade the watch page shares with the Feed;
    // none when full screen was entered or left (D168.3).
    final Duration anim = StashMotion.controls(
      context,
      instant: m.controlsInstant,
    );
    final Curve curve = visible ? StashTokens.easeSheet : StashTokens.easeOut;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool full = !m.inline;
    final bool big = full && width >= PlayerStage.wideButtonsWidth;
    final double button = big
        ? StashTokens.playerButtonWide
        : StashTokens.minTouchTarget;
    Duration totalOf(PlayerSnapshot v) =>
        v.duration > Duration.zero ? v.duration : m.durationHint;
    final TextStyle? timeStyle = (full ? t.labelLarge : t.labelMedium)
        ?.copyWith(
          color: p.mediaInk,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          shadows: _shadow(p),
        );

    Widget btn(
      String key,
      IconData icon,
      String label,
      VoidCallback? onPressed, {
      double? size,
      double? glyph,
    }) => _CircleButton(
      key: ValueKey<String>(key),
      size: size ?? PlayerTokens.transportButton,
      glyph:
          glyph ??
          (big ? PlayerTokens.transportGlyphWide : PlayerTokens.transportGlyph),
      icon: icon,
      label: label,
      onPressed: onPressed,
    );

    // Fades a group out while scrubbing (the bar row stays).
    Widget scrubFade(Widget child) => AnimatedOpacity(
      opacity: scrubbing ? 0 : 1,
      duration: anim,
      child: IgnorePointer(ignoring: scrubbing, child: child),
    );

    final bool ended = s.completed;
    final double playSize = big
        ? PlayerTokens.playButtonWide
        : PlayerTokens.playButton;
    final double gap = full ? StashTokens.space6 : StashTokens.space4;
    final Widget center = Row(
      key: const ValueKey<String>('player-controls-center'),
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        btn(
          'player-previous',
          Icons.skip_previous_rounded,
          l.playerPrevious,
          // Never trap: Previous works while opening or failing too.
          a.previous,
        ),
        SizedBox(width: gap),
        if (!ready || (s.buffering && s.playing))
          // Loading: the ring at the center speaks for it; the slot keeps
          // its size so the row never jumps (O-F25).
          SizedBox.square(
            key: const ValueKey<String>('player-play-pause-loading'),
            dimension: playSize + 2 * StashTokens.playerButtonGap,
          )
        else
          btn(
            'player-play-pause',
            ended
                ? Icons.replay_rounded
                : s.playing
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
            ended
                ? l.playerPlayAgain
                : s.playing
                ? l.playerPause
                : l.playerPlay,
            ready ? a.togglePlay : null,
            size: playSize,
            glyph: PlayerTokens.playGlyph,
          ),
        SizedBox(width: gap),
        btn(
          'player-next',
          Icons.skip_next_rounded,
          l.playerNext,
          // Next skips a failing video too, like Up next (Q4 B).
          a.next,
        ),
      ],
    );

    final Widget bar = _positioned(
      s,
      active: visible,
      builder: (BuildContext context, PlayerSnapshot v) {
        final Duration total = totalOf(v);
        final Duration shown = m.scrubPosition ?? v.position;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _timeRow(
              context,
              l,
              shown: shown,
              total: total,
              style: timeStyle,
              full: full,
              scrubbing: scrubbing,
              button: button,
            ),
            if (full)
              _seekBar(l, v, total: total, ready: ready, visible: visible)
            else
              // D173: the embedded bar is drawn by [_edgeBar] over the
              // video's bottom edge; its touch zone keeps this room.
              const SizedBox(height: PlayerTokens.inlineBarHeight),
          ],
        );
      },
    );

    final PlayerActionData? row = m.actionRow;
    final Widget panel = Padding(
      padding: full
          ? EdgeInsets.fromLTRB(
              StashTokens.space4 + safe.left,
              0,
              StashTokens.space4 + safe.right,
              StashTokens.space1 + safe.bottom,
            )
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          bar,
          if (full && row != null)
            scrubFade(
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: PlayerActionRow(
                    data: row,
                    order: playerFullscreenOrder,
                    style: PlayerActionStyle.onVideo,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    // Hidden controls never take a tap: during a playing run every tap on
    // the video belongs to the run (D84.13, Y2). Pause controls that were
    // on screen before a paused run always win over it, so Play, Close
    // and the seek bar work right after a paused skip (review r3 P1).
    // Pause controls the run itself revealed (paused, hidden, then a
    // double-tap; OC93) stay tap-through until the run's window ends: the
    // user started on a bare video, so the run's next tap must not press
    // a button that just appeared under the finger (review r4 P2-1).
    return IgnorePointer(
      ignoring: !visible || (_tapRevealed && _tapLive),
      child: ExcludeSemantics(
        excluding: !visible,
        child: Stack(
          key: const ValueKey<String>('player-controls'),
          fit: StackFit.expand,
          children: <Widget>[
            // YouTube's light, even dim so white controls read on any
            // frame (D52.5): one wash, no vignette.
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: anim,
                child: DecoratedBox(
                  key: const ValueKey<String>('player-controls-dim'),
                  decoration: BoxDecoration(
                    color: p.mediaShadow.withValues(
                      alpha: PlayerTokens.controlsDim,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedOpacity(
              key: const ValueKey<String>('player-controls-top'),
              opacity: visible ? 1 : 0,
              duration: anim,
              curve: curve,
              child: scrubFade(_topBar(context, l, safe)),
            ),
            Center(
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: anim,
                curve: curve,
                child: scrubFade(
                  FittedBox(fit: BoxFit.scaleDown, child: center),
                ),
              ),
            ),
            // MOTION-SPEC §4 Player: fade + 6 px rise.
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedOpacity(
                key: const ValueKey<String>('player-controls-panel'),
                opacity: visible ? 1 : 0,
                duration: anim,
                curve: curve,
                child: AnimatedContainer(
                  duration: anim,
                  curve: curve,
                  transform: Matrix4.translationValues(
                    0,
                    visible ? 0 : PlayerTokens.controlsRise,
                    0,
                  ),
                  child: panel,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The one [PlayerSeekBar] of the stage. [ready] / [visible]: the
  /// player is ready; the controls show.
  Widget _seekBar(
    AppLocalizations l,
    PlayerSnapshot v, {
    required Duration total,
    required bool ready,
    required bool visible,
    bool edge = false,
    bool resting = false,
    bool dragOnly = false,
    Duration lookChange = Duration.zero,
  }) {
    final PlayerStageModel m = widget.model;
    final PlayerStageActions a = widget.actions;
    String fmt(Duration d) => SceneFormat.duration(d.inMilliseconds / 1000);
    return PlayerSeekBar(
      key: _seekKey,
      position: v.position,
      duration: ready ? total : Duration.zero,
      scrubbing: m.scrubPosition,
      markers: _markerFractions(m.markers, total),
      semanticLabel: l.playerSeek,
      valueLabel: (Duration d) => l.playerPositionOf(fmt(d), fmt(total)),
      step: Duration(seconds: m.skipForwardSeconds),
      gliding: visible && v.playing && !v.buffering,
      onScrubStart: a.scrubStart,
      onScrub: a.scrubUpdate,
      onScrubEnd: ready ? a.scrubEnd : null,
      edge: edge,
      resting: resting,
      dragOnly: dragOnly,
      lookChange: lookChange,
    );
  }

  /// D173: the embedded video's one seek bar, always on the video's bottom
  /// edge and never moving with the controls. At rest a thin rail (Q1 A);
  /// while the controls show the same bar thickens and gains its thumb in
  /// place (Q2 A). Its touch zone grows upward to 48 dp when hidden and
  /// takes a drag without showing the controls; a tap there
  /// reaches the video (toggles the controls) unless the controls show, when
  /// the bar takes taps as it did inside them.
  Widget _edgeBar(
    BuildContext context,
    AppLocalizations l,
    PlayerSnapshot s, {
    required bool ready,
  }) {
    final PlayerStageModel m = widget.model;
    final bool visible = m.controlsVisible;
    // The controls' own fade, so the thumb and rail change with them; none
    // when full screen was left with the controls up (D168.3, D179): the
    // bar is at rest on the very next frame.
    final Duration anim = StashMotion.controls(
      context,
      instant: m.controlsInstant,
    );
    // As the controls: while a double-tap run that revealed them is live
    // they let taps through (r4 P2-1), and so does the bar.
    final bool takesTaps = visible && !(_tapRevealed && _tapLive);
    final Widget bar = _positioned(
      s,
      active: true,
      builder: (BuildContext context, PlayerSnapshot v) => _seekBar(
        l,
        v,
        total: v.duration > Duration.zero ? v.duration : m.durationHint,
        ready: ready,
        visible: true,
        edge: true,
        resting: !visible,
        dragOnly: !takesTaps,
        lookChange: anim,
      ),
    );
    return Positioned(
      key: const ValueKey<String>('player-edge-bar'),
      left: 0,
      right: 0,
      bottom: 0,
      // Controls hidden: the full 48 dp target (no control to cover). Shown:
      // the 24 dp the controls panel keeps clear, so its row stays tappable.
      height: visible
          ? PlayerTokens.inlineBarHeight
          : PlayerTokens.inlineBarTouchHeight,
      // Before the player is ready the bar comes and goes with the
      // controls, as it did inside them; once ready it stays.
      child: ready
          ? bar
          : AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: anim,
              child: bar,
            ),
    );
  }
}
