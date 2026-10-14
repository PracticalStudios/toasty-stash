part of 'player_stage.dart';

/// YouTube's autoplay switch (owner finding O-F33): a small track with a
/// play / pause thumb in the top bar. A tap flips it at once — no sheet,
/// no dialog, no tooltip — and a short plain-text hint ("Autoplay is on")
/// fades in under it for [PlayerTokens.flashDwell], never taking input.
class _AutoplaySwitch extends StatefulWidget {
  const _AutoplaySwitch({
    required this.on,
    required this.label,
    required this.onTap,
  });

  final bool on;

  /// The state in words ("Autoplay is on / off"): the hint's text.
  final String label;
  final VoidCallback onTap;

  @override
  State<_AutoplaySwitch> createState() => _AutoplaySwitchState();
}

class _AutoplaySwitchState extends State<_AutoplaySwitch> {
  bool _hint = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tap() {
    widget.onTap();
    _timer?.cancel();
    setState(() => _hint = true);
    _timer = Timer(PlayerTokens.flashDwell, () {
      if (mounted) setState(() => _hint = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Duration d = StashMotion.of(context, StashTokens.durState);
    final bool on = widget.on;
    final Widget toggle = StashPressable(
      key: const ValueKey<String>('player-autoplay'),
      onTap: _tap,
      semanticLabel: AppLocalizations.of(context).playerAutoplay,
      toggled: on,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.minTouchTarget / 2),
      ),
      minTarget: const Size.square(StashTokens.minTouchTarget),
      child: SizedBox.fromSize(
        size: const Size.square(StashTokens.minTouchTarget),
        child: Center(
          child: AnimatedContainer(
            duration: d,
            curve: StashTokens.easeEmphasized,
            width: PlayerTokens.autoplayTrack.width,
            height: PlayerTokens.autoplayTrack.height,
            decoration: BoxDecoration(
              color: on ? p.actionSoft : p.mediaScrim,
              borderRadius: BorderRadius.all(
                Radius.circular(PlayerTokens.autoplayTrack.height / 2),
              ),
            ),
            child: AnimatedAlign(
              duration: d,
              curve: StashTokens.easeEmphasized,
              alignment: on
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: PlayerTokens.autoplayThumb,
                height: PlayerTokens.autoplayThumb,
                decoration: BoxDecoration(
                  color: on ? p.action : p.textPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  on ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  size: PlayerTokens.autoplayThumb * 0.75,
                  color: on ? p.onAction : p.wall,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The hint hangs under the switch without moving anything.
    return Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentDirectional.topEnd,
      children: <Widget>[
        toggle,
        PositionedDirectional(
          top: StashTokens.minTouchTarget - StashTokens.space1,
          end: StashTokens.space1,
          child: IgnorePointer(
            child: Semantics(
              liveRegion: _hint,
              label: _hint ? widget.label : null,
              child: ExcludeSemantics(
                child: AnimatedOpacity(
                  key: const ValueKey<String>('player-autoplay-hint'),
                  opacity: _hint ? 1 : 0,
                  duration: StashMotion.of(context, StashTokens.durFade),
                  curve: _hint ? StashTokens.easeSheet : StashTokens.easeOut,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: p.mediaInk, shadows: _shadow(p)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
