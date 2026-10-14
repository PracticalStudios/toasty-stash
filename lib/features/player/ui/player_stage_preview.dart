part of 'player_stage.dart';

/// Player stage: the seek preview above the timeline (fullscreen) and the
/// embedded video's time bubble (D173 Q4 A).
extension _PlayerStagePreview on _PlayerStageState {
  /// While scrubbing: the time bubble on the embedded video (D173 Q4 A),
  /// the preview in fullscreen while the controls show.
  Widget _scrubFeedback(BuildContext context, PlayerSnapshot s, double w) {
    if (widget.model.inline) return _timeBubble(context, s, w);
    if (widget.model.controlsVisible) return _preview(context, s, w);
    return const SizedBox.shrink();
  }

  /// D173 Q4 A: while the embedded bar is dragged, a small dark pill with
  /// the time sits above the scrub point and moves with it (kept inside
  /// the video). No preview frame and no chapter name.
  Widget _timeBubble(BuildContext context, PlayerSnapshot s, double width) {
    final StashPalette p = StashPalette.of(context);
    final PlayerStageModel m = widget.model;
    final Duration at = m.scrubPosition!;
    final Duration total = s.duration > Duration.zero
        ? s.duration
        : m.durationHint;
    if (total <= Duration.zero) return const SizedBox.shrink();
    final double f = (at.inMicroseconds / total.inMicroseconds)
        .clamp(0.0, 1.0)
        .toDouble();
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Positioned(
      left: 0,
      right: 0,
      bottom: PlayerTokens.inlineBarHeight + StashTokens.space1,
      child: IgnorePointer(
        child: CustomSingleChildLayout(
          delegate: _BubbleLayout((rtl ? 1 - f : f) * width),
          child: DecoratedBox(
            key: const ValueKey<String>('player-seek-bubble'),
            decoration: BoxDecoration(
              color: p.mediaPill,
              borderRadius: const BorderRadius.all(
                Radius.circular(StashTokens.radiusSm),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space2,
                vertical: StashTokens.space1,
              ),
              child: Text(
                SceneFormat.duration(at.inMilliseconds / 1000),
                key: const ValueKey<String>('player-seek-time'),
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: p.mediaInk,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Fork `SeekPreviewImage`: the sprite frame (with a border) and the
  /// time under it, centred on the scrub point above the timeline. The
  /// chapter under the scrub point is named next to the time (D26).
  Widget _preview(BuildContext context, PlayerSnapshot s, double width) {
    final StashPalette p = StashPalette.of(context);
    final PlayerStageModel m = widget.model;
    final Duration at = m.scrubPosition!;
    final Duration total = s.duration > Duration.zero
        ? s.duration
        : m.durationHint;
    if (total <= Duration.zero) return const SizedBox.shrink();
    final RenderObject? barObject = _seekKey.currentContext?.findRenderObject();
    final RenderObject? stackObject = _stackKey.currentContext
        ?.findRenderObject();
    if (barObject is! RenderBox ||
        stackObject is! RenderBox ||
        !barObject.hasSize ||
        !barObject.attached) {
      return const SizedBox.shrink();
    }
    final Offset origin = barObject.localToGlobal(
      Offset.zero,
      ancestor: stackObject,
    );
    final double f = (at.inMicroseconds / total.inMicroseconds)
        .clamp(0.0, 1.0)
        .toDouble();
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double x = origin.dx + (rtl ? 1 - f : f) * barObject.size.width;
    final double frameHeight =
        width >= PlayerStage.wideButtonsWidth && !m.inline
        ? StashTokens.playerPreviewHeightWide
        : StashTokens.playerPreviewHeight;
    // The frame takes the tiles' own shape (portrait scenes too).
    final double frameWidth =
        frameHeight * (m.scrubber?.tileAspect ?? StashTokens.aspectLandscape);
    final SceneMarkerCard? near = _chaptersNow.at(at);
    final String time = SceneFormat.duration(at.inMilliseconds / 1000);
    final String label = near == null ? time : '$time · ${near.displayTitle}';
    final double left = (x - frameWidth / 2)
        .clamp(0.0, (width - frameWidth).clamp(0.0, double.infinity))
        .toDouble();
    final double textHeight =
        MediaQuery.textScalerOf(context)
            .scale(StashTokens.playerPreviewLabelLine) +
        StashTokens.space1;
    return Positioned(
      left: left,
      // The embedded video is short: the preview never leaves its top.
      top:
          (origin.dy -
                  textHeight -
                  (m.scrubber == null ? 0 : frameHeight + StashTokens.space1))
              .clamp(0.0, double.infinity)
              .toDouble(),
      width: frameWidth,
      child: IgnorePointer(
        child: Column(
          key: const ValueKey<String>('player-seek-preview'),
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (m.scrubber != null)
              Container(
                key: const ValueKey<String>('player-sprite-preview'),
                width: frameWidth,
                height: frameHeight,
                decoration: BoxDecoration(
                  color: StashTokens.playerBackground,
                  border: Border.all(
                    color: p.mediaInk,
                    width: StashTokens.playerPreviewBorder,
                  ),
                ),
                child: SpriteTile(scrubber: m.scrubber!, at: at),
              ),
            const SizedBox(height: StashTokens.space1),
            Text(
              label,
              key: const ValueKey<String>('player-seek-time'),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: p.mediaInk, shadows: _shadow(p)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centres the time bubble on [x] (the scrub point), kept inside the
/// width; its bottom on the slot's bottom.
class _BubbleLayout extends SingleChildLayoutDelegate {
  const _BubbleLayout(this.x);

  final double x;

  @override
  Size getSize(BoxConstraints constraints) => Size(constraints.maxWidth, 0);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final double maxLeft = (size.width - child.width)
        .clamp(0.0, double.infinity)
        .toDouble();
    final double left = (x - child.width / 2).clamp(0.0, maxLeft).toDouble();
    return Offset(left, -child.height);
  }

  @override
  bool shouldRelayout(_BubbleLayout old) => old.x != x;
}

/// Fork `PlaybackButton`: a round button on a 25 % black fill.
class _CircleButton extends StatelessWidget {
  const _CircleButton({
    super.key,
    required this.size,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.plain = false,
    this.glyph,
  });

  final double size;

  /// Glyph size; null: 55% of [size]. The transport sets it so its glyphs
  /// fill their circles like YouTube's (D52.5).
  final double? glyph;

  /// No fill behind the icon, only its shadow (mockup blend `.ib` in the
  /// top bar and the time row); the center buttons keep the fill.
  final bool plain;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.all(StashTokens.playerButtonGap),
      child: StashPressable(
        onTap: onPressed,
        semanticLabel: label,
        toggled: selected ? true : null,
        tooltip: label,
        borderRadius: BorderRadius.all(Radius.circular(size / 2)),
        minTarget: Size.square(size),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected && !plain
                ? p.actionSoft
                : plain
                ? null
                : p.mediaShadow.withValues(
                    alpha: PlayerTokens.transportCircleAlpha,
                  ),
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: size,
            // Icon swaps (play / pause, captions on / off) scale and fade
            // instead of popping (refinement pass, O-F25).
            child: AnimatedSwitcher(
              duration: StashMotion.of(context, StashTokens.durMicro),
              switchInCurve: StashTokens.easeSheet,
              switchOutCurve: StashTokens.easeOut,
              transitionBuilder: (Widget child, Animation<double> a) =>
                  FadeTransition(
                    opacity: a,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.75, end: 1).animate(a),
                      child: child,
                    ),
                  ),
              child: Icon(
                icon,
                key: ValueKey<IconData>(icon),
                color: selected ? p.action : p.mediaInk,
                size: glyph ?? size * 0.55,
                shadows: plain ? _shadow(p) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the stage itself shows from the player state: everything except
/// the position and the caption text (those rebuild smaller parts).
@immutable
class _StageView {
  const _StageView(this.s);

  final PlayerSnapshot s;

  @override
  bool operator ==(Object other) =>
      other is _StageView &&
      other.s.status == s.status &&
      other.s.playing == s.playing &&
      other.s.buffering == s.buffering &&
      other.s.completed == s.completed &&
      other.s.size == s.size &&
      other.s.duration == s.duration &&
      other.s.activeSource == s.activeSource &&
      other.s.activeCaption == s.activeCaption &&
      other.s.failure == s.failure &&
      identical(other.s.attempts, s.attempts) &&
      other.s.instanceId == s.instanceId;

  @override
  int get hashCode => Object.hash(
    s.status,
    s.playing,
    s.buffering,
    s.completed,
    s.size,
    s.duration,
    s.activeSource,
    s.activeCaption,
    s.failure,
    s.instanceId,
  );
}
