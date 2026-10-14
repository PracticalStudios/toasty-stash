part of 'player_stage.dart';

/// Player stage: the time row (time / remaining, current chapter,
/// fullscreen), the top bar (close, title, autoplay switch, captions,
/// settings), the caption line and the "Up next" card.
extension _PlayerStageTimeline on _PlayerStageState {
  /// Marker positions as fractions of the duration, sorted once per
  /// marker list and duration (the seek bar's chapter segments).
  List<double> _markerFractions(List<SceneMarkerCard> markers, Duration total) {
    if (identical(markers, _fractionsOf) && total == _fractionsTotal) {
      return _fractions;
    }
    _fractionsOf = markers;
    _fractionsTotal = total;
    _fractions = total <= Duration.zero || markers.isEmpty
        ? const <double>[]
        : (<double>[
            for (final SceneMarkerCard mk in markers)
              (mk.seconds * 1000 / total.inMilliseconds)
                  .clamp(0.0, 1.0)
                  .toDouble(),
          ]..sort());
    return _fractions;
  }

  /// Chapters of the current markers (sorted once per marker list).
  PlayerChapters get _chaptersNow {
    final List<SceneMarkerCard> markers = widget.model.markers;
    if (!identical(_chapters.source, markers)) {
      _chapters = markers.isEmpty
          ? PlayerChapters.none
          : PlayerChapters(markers);
    }
    return _chapters;
  }

  /// "0:32 / 24:18" (tap: "-23:46 / 24:18", mockup blend `remtoggle`),
  /// then "· Chapter title ›" (YouTube: opens the chapter list; nothing
  /// without markers, D27.3), then fullscreen.
  Widget _timeRow(
    BuildContext context,
    AppLocalizations l, {
    required Duration shown,
    required Duration total,
    required TextStyle? style,
    required bool full,
    required bool scrubbing,
    required double button,
  }) {
    final StashPalette p = StashPalette.of(context);
    final PlayerStageActions a = widget.actions;
    final PlayerStageModel m = widget.model;
    String fmt(Duration d) => SceneFormat.duration(d.inMilliseconds / 1000);
    final Duration remaining = total > shown ? total - shown : Duration.zero;
    final SceneMarkerCard? chapter = _chaptersNow.at(shown);
    final Duration fade = StashMotion.of(context, PlayerTokens.controlsFade);
    final String current = _showRemaining
        ? l.playerRemaining(fmt(remaining))
        : fmt(shown);
    final Widget time = StashPressable(
      key: const ValueKey<String>('player-time-toggle'),
      onTap: _toggleRemaining,
      semanticLabel: l.playerPositionOf(fmt(shown), fmt(total)),
      semanticHint: l.playerTimeToggleHint,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusSm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              current,
              key: const ValueKey<String>('player-time'),
              style: style,
            ),
            Text(
              ' / ${fmt(total)}',
              key: const ValueKey<String>('player-duration'),
              style: style?.copyWith(color: p.mediaInk),
            ),
          ],
        ),
      ),
    );
    Widget onScrubFade(Widget child) => AnimatedOpacity(
      opacity: scrubbing ? 0 : 1,
      duration: fade,
      child: IgnorePointer(ignoring: scrubbing, child: child),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: full ? 0 : StashTokens.space1),
      child: Row(
        children: <Widget>[
          time,
          if (chapter != null)
            Expanded(
              // Too narrow for even the chevron (the first frame of a portrait
              // video's turn, or 200 % text on a 360 dp phone): no chapter.
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) =>
                    c.maxWidth < StashTokens.iconSm + StashTokens.space1
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: onScrubFade(
                          StashPressable(
                            key: const ValueKey<String>('player-chapter'),
                            onTap: a.chapters,
                            semanticLabel: l.playerChapterOpen(
                              chapter.displayTitle,
                            ),
                            excludeSemantics: true,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(StashTokens.radiusSm),
                            ),
                            minTarget: const Size.square(
                              StashTokens.minTouchTarget,
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: StashTokens.space1,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      '· ${chapter.displayTitle}',
                                      key: const ValueKey<String>(
                                        'player-chapter-title',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: style,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: p.mediaInk,
                                    size: StashTokens.iconSm,
                                    shadows: _shadow(p),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            )
          else
            const Spacer(),
          if (a.toggleFullscreen != null)
            onScrubFade(
              _CircleButton(
                key: const ValueKey<String>('player-fullscreen'),
                size: button,
                plain: true,
                icon: m.fullscreen
                    ? Icons.fullscreen_exit_rounded
                    : Icons.fullscreen_rounded,
                label: m.fullscreen
                    ? l.playerExitFullscreen
                    : l.playerFullscreen,
                onPressed: a.toggleFullscreen,
              ),
            ),
        ],
      ),
    );
  }

  /// Close at the top start; in fullscreen the title with studio and
  /// performers under it (mockup blend `toptitle`); the autoplay switch
  /// (when there is an Up next), captions and settings at the end.
  Widget _topBar(BuildContext context, AppLocalizations l, EdgeInsets safe) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final PlayerStageModel m = widget.model;
    final PlayerStageActions a = widget.actions;
    final bool full = !m.inline;
    final PlayerSnapshot s =
        widget.service?.state.value ?? const PlayerSnapshot();
    final bool ready = s.status == PlayerStatus.ready;
    Widget btn(
      String key,
      IconData icon,
      String label,
      VoidCallback? on, {
      bool selected = false,
    }) => _CircleButton(
      key: ValueKey<String>(key),
      size: StashTokens.minTouchTarget,
      icon: icon,
      label: label,
      selected: selected,
      plain: true,
      onPressed: on,
    );
    final double side = full ? StashTokens.space3 : StashTokens.space1;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: safe.top + (full ? StashTokens.space2 : 0),
        start: safe.left + side,
        end: safe.right + side,
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Row(
          children: <Widget>[
            btn(
              'player-close',
              Icons.keyboard_arrow_down_rounded,
              a.closeLabel ?? l.scenePlayerClose,
              a.close,
            ),
            if (full)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: StashTokens.space1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        m.title,
                        key: const ValueKey<String>('player-title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleMedium?.copyWith(
                          color: p.mediaInk,
                          fontWeight: FontWeight.w500,
                          shadows: _shadow(p),
                        ),
                      ),
                      if (m.subtitle case final String sub when sub.isNotEmpty)
                        Text(
                          sub,
                          key: const ValueKey<String>('player-subtitle'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall?.copyWith(
                            color: p.mediaInk,
                            shadows: _shadow(p),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              const Spacer(),
            if (m.autoplayAvailable && a.toggleAutoplay != null)
              _AutoplaySwitch(
                on: m.autoplayNext,
                label: m.autoplayNext
                    ? l.playerAutoplayOn
                    : l.playerAutoplayOff,
                onTap: a.toggleAutoplay!,
              ),
            // D109 M6: no CC button when the scene has no captions.
            if (m.captionsAvailable)
              _anchored(
                a.captionsAnchor,
                btn(
                  'player-captions',
                  s.activeCaption == null
                      ? Icons.closed_caption_off_outlined
                      : Icons.closed_caption_rounded,
                  l.playerCaptions,
                  ready ? a.captions : null,
                  selected: s.activeCaption != null,
                ),
              ),
            _anchored(
              a.settingsAnchor,
              btn(
                'player-settings',
                Icons.settings_rounded,
                l.playerSettings,
                // Never trap: the settings work while a video opens or
                // fails too (video-stream-choice Q2 B).
                a.settings,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// [child] carrying [anchor], so a window can hang under it (D60.3).
  static Widget _anchored(AnchoredWindowAnchor? anchor, Widget child) =>
      anchor == null ? child : anchor.wrap(child);

  /// The caption line, drawn outside the zoom so zooming never pushes it
  /// off screen: at the bottom of the visible video, lifted above the
  /// controls while they show (YouTube).
  Widget _captionLayer(BuildContext context, Size box, double aspect) {
    final PlayerService service = widget.service!;
    final PlayerStageModel m = widget.model;
    final double fittedHeight = box.width / box.height > aspect
        ? box.height
        : box.width / aspect;
    final double lift = m.controlsVisible
        ? MediaQuery.textScalerOf(context).scale(
            m.inline
                ? PlayerTokens.captionLiftInline
                : PlayerTokens.captionLiftFullscreen,
          )
        : MediaQuery.paddingOf(context).bottom;
    final Duration d = StashMotion.of(context, PlayerTokens.controlsFade);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _zoom,
        child: SnapshotSelect<String>(
          listenable: service.state,
          select: (PlayerSnapshot s) => s.caption,
          builder: (BuildContext context, String caption) => CaptionLine(
            caption,
            key: const ValueKey<String>('player-caption'),
            style: m.captionStyle,
          ),
        ),
        builder: (BuildContext context, Widget? line) {
          final double videoBottom =
              (box.height + fittedHeight * _zoom.scale) / 2 +
              _zoom.pan.dy +
              _zoom.drag;
          final double belowVideo = (box.height - videoBottom)
              .clamp(0.0, box.height)
              .toDouble();
          return AnimatedPadding(
            padding: EdgeInsets.only(
              bottom: belowVideo > lift ? belowVideo : lift,
            ),
            duration: d,
            curve: StashTokens.easeSheet,
            child: line,
          );
        },
      ),
    );
  }
}
