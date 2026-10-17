part of 'player_stage.dart';

/// Player stage: the placeholder, the debug lines and the skip feedback.
/// There is no error panel (D150): a failing video shows the loading look.
extension _PlayerStageOverlays on _PlayerStageState {
  /// D80.1: the fullscreen Up next panel opens with a swipe up; TalkBack
  /// reaches it through this custom action on the video instead.
  Map<CustomSemanticsAction, VoidCallback>? _upNextAction(
    AppLocalizations l,
    PlayerStageActions a,
  ) {
    final VoidCallback? open = a.upNext;
    if (open == null) return null;
    return <CustomSemanticsAction, VoidCallback>{
      CustomSemanticsAction(label: l.playerUpNext): open,
    };
  }

  /// The video surface in the chosen scale.
  Widget _surface(PlayerSnapshot s) {
    final Widget surface = CaptionStyleScope(
      style: widget.model.captionStyle,
      surfaceDraws: false,
      child: widget.service!.buildSurface(
        key: widget.surfaceKey ?? const ValueKey<String>('player-surface'),
      ),
    );
    final VideoScale scale = widget.model.scale;
    if (scale == VideoScale.fit || s.size.isEmpty) return surface;
    return ClipRect(
      child: FittedBox(
        key: ValueKey<String>('player-scale-${scale.name}'),
        fit: scale == VideoScale.crop ? BoxFit.cover : BoxFit.fill,
        child: SizedBox(
          width: s.size.width,
          height: s.size.height,
          child: surface,
        ),
      ),
    );
  }

  // ------------------------------------------------------------ placeholder

  Widget _placeholder(
    BuildContext context,
    AppLocalizations l,
    PlayerStageModel m,
  ) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String? message = m.placeholderMessage;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Center(
        key: const ValueKey<String>('player-placeholder'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(StashTokens.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Loading shows the poster and the buffering ring (the
              // stage's), nothing here.
              if (message != null)
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: p.mediaInk),
                ),
              if (m.startsAt != null) ...<Widget>[
                const SizedBox(height: StashTokens.space2),
                Text(
                  m.startsAt!,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: p.mediaInk),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Fork "Show transcode info" (`PlaybackDebugInfo`), as plain shadowed
  /// text (D18) instead of the fork's half-black boxes.
  Widget _debug(
    BuildContext context,
    List<String> lines,
    List<String> spoken,
  ) {
    final StashPalette p = StashPalette.of(context);
    return PositionedDirectional(
      top: MediaQuery.paddingOf(context).top + StashTokens.minTouchTarget,
      start: StashTokens.space2,
      child: IgnorePointer(
        child: Column(
          key: const ValueKey<String>('player-debug'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int i = 0; i < lines.length; i++)
              Spoken(
                label: spoken.length == lines.length ? spoken[i] : lines[i],
                child: Text(
                  lines[i],
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: p.mediaInk, shadows: _shadow(p)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Fork: SkipIndicator at the bottom centre (70 dp up) plus a 3 dp
  /// progress line on the bottom edge.
  List<Widget> _skipFeedback(BuildContext context, PlayerSnapshot s) {
    final StashPalette p = StashPalette.of(context);
    final PlayerStageModel m = widget.model;
    double fraction(PlayerSnapshot v) {
      final Duration total = v.duration > Duration.zero
          ? v.duration
          : m.durationHint;
      return total > Duration.zero
          ? (v.position.inMicroseconds / total.inMicroseconds)
                .clamp(0.0, 1.0)
                .toDouble()
          : 0;
    }

    return <Widget>[
      Positioned(
        left: 0,
        right: 0,
        bottom: StashTokens.playerSkipIndicatorBottom,
        child: Center(
          child: SkipIndicator(
            key: ValueKey<int>(m.skipIndicatorSerial),
            deltaSeconds: m.skipIndicatorSeconds,
            onFinish: widget.actions.skipIndicatorDone,
          ),
        ),
      ),
      PositionedDirectional(
        start: 0,
        bottom: 0,
        height: StashTokens.playerSkipProgressHeight,
        child: IgnorePointer(
          child: _positioned(
            s,
            active: true,
            builder: (BuildContext context, PlayerSnapshot v) => SizedBox(
              key: const ValueKey<String>('player-skip-progress'),
              width: MediaQuery.sizeOf(context).width * fraction(v),
              child: ColoredBox(color: p.action),
            ),
          ),
        ),
      ),
    ];
  }
}
