part of 'feed_scene_card.dart';

// The scene card media's overlays (studio, specs, picture, playing
// strip), moved out of feed_scene_card.dart unchanged (R27 size headroom).

/// The studio name at the top end (D18 studio overlay).
class _StudioText extends StatelessWidget {
  const _StudioText({
    required this.item,
    required this.style,
    required this.width,
  });

  final FeedItem item;
  final TextStyle style;
  final double width;

  @override
  Widget build(BuildContext context) {
    final NamedRef? studio = item.post.studio;
    if (studio == null) return const SizedBox.shrink();
    final StashPalette p = StashPalette.of(context);
    return Stack(
      children: <Widget>[
        PositionedDirectional(
          top: StashTokens.mediaOverlayInset,
          end: StashTokens.mediaOverlayInset,
          start: width * (1 - StashTokens.overlayMaxFraction),
          child: Text(
            studio.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: style.copyWith(
              fontWeight: FontWeight.w900,
              color: p.mediaInk.withValues(
                alpha: StashTokens.mediaLabelOpacity,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Resolution and duration at the bottom end (D18 specs overlay).
class _SpecsText extends StatelessWidget {
  const _SpecsText({required this.item, required this.style});

  final FeedItem item;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final MediaFileInfo? f = item.scene?.primaryFile;
    final String? resolution = f == null || f.width <= 0 || f.height <= 0
        ? null
        : BrowseStrings.resolution(f.width < f.height ? f.width : f.height);
    final double? duration = item.post.duration;
    final bool hasDuration = duration != null && duration > 0;
    if (resolution == null && !hasDuration) return const SizedBox.shrink();
    return Stack(
      children: <Widget>[
        PositionedDirectional(
          end: StashTokens.mediaOverlayInset,
          bottom: StashTokens.mediaOverlayBottom,
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                if (resolution != null)
                  TextSpan(
                    text: resolution.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                if (resolution != null && hasDuration)
                  const TextSpan(text: ' '),
                if (hasDuration)
                  TextSpan(text: BrowseStrings.duration(duration)),
              ],
            ),
            style: style,
          ),
        ),
      ],
    );
  }
}

/// The player's picture, best-fitted in the frame, crossfading in over
/// the poster once a frame is really on the surface ([FirstFrameGate],
/// D71.5): the surface is built as soon as the player has a size, hidden,
/// and shows only when its texture has a frame, so the poster never fades
/// to the surface's black backdrop first.
class _Surface extends StatefulWidget {
  const _Surface({required this.slot, required this.snap});

  final FeedPreviewSlot slot;
  final PlayerSnapshot snap;

  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  final FirstFrameGate _gate = FirstFrameGate();
  ValueListenable<PlayerSnapshot>? _state;

  @override
  void initState() {
    super.initState();
    _listen();
    _gate.addListener(_changed);
  }

  @override
  void didUpdateWidget(_Surface old) {
    super.didUpdateWidget(old);
    if (!identical(old.slot.service, widget.slot.service)) _listen();
  }

  void _listen() {
    _state?.removeListener(_snapshot);
    _state = widget.slot.service.state;
    _state!.addListener(_snapshot);
    // A player given back by the app's player is playing already (D71.5).
    _gate.attach(_state!.value, service: widget.slot.service);
  }

  void _snapshot() => _gate.update(_state!.value);

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _state?.removeListener(_snapshot);
    _gate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlayerSnapshot s = widget.snap;
    final bool built = feedHasPicture(s);
    return AnimatedOpacity(
      opacity: built && _gate.open ? 1 : 0,
      duration: StashMotion.of(context, StashTokens.durPosterFade),
      curve: StashTokens.easeSheet,
      child: built
          ? Center(
              child: AspectRatio(
                aspectRatio: s.size.width / s.size.height,
                child: widget.slot.service.buildSurface(
                  key: ValueKey<int>(s.instanceId),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// The playing card without its controls (X): the time left at the
/// bottom start, the mute toggle at the bottom end, and the progress
/// along the bottom edge (D26 marker segments).
class _PlayingStrip extends StatelessWidget {
  const _PlayingStrip({
    required this.slot,
    required this.shown,
    required this.fade,
    required this.onMute,
  });

  /// Its player's position is read live: only the time left and the
  /// progress rebuild on a position tick, not the card around them.
  final FeedPreviewSlot slot;

  /// False while the controls show (they carry the same items).
  final bool shown;

  /// The controls' fade, which this strip trades places with (D167).
  final Duration fade;
  final VoidCallback onMute;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String key = slot.key;
    final List<RibbonMarker> markers = feedMarkers(slot.detail);
    final TextStyle timeStyle = TextStyle(
      color: p.mediaInk,
      fontSize: StashTokens.mediaOverlayFontSize,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      shadows: feedMediaShadow(p),
    );
    Widget live(Widget Function(PlayerSnapshot s, int d) b) =>
        ValueListenableBuilder<PlayerSnapshot>(
          valueListenable: slot.service.state,
          builder: (BuildContext c, PlayerSnapshot s, Widget? _) =>
              b(s, s.duration.inMilliseconds),
        );
    return IgnorePointer(
      ignoring: !shown,
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: fade,
        curve: shown ? StashTokens.easeSheet : StashTokens.easeOut,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            live(
              (PlayerSnapshot s, int d) => d <= 0
                  ? const SizedBox.shrink()
                  : PositionedDirectional(
                      start: StashTokens.mediaOverlayInset,
                      bottom: StashTokens.mediaOverlayBottom,
                      child: IgnorePointer(
                        child: Text(
                          formatClock(
                            s.duration > s.position
                                ? s.duration - s.position
                                : Duration.zero,
                          ),
                          key: ValueKey<String>('feed-left-$key'),
                          style: timeStyle,
                        ),
                      ),
                    ),
            ),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: FeedMediaButton(
                key: ValueKey<String>('feed-mute-$key'),
                icon: slot.muted
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                label: slot.muted ? l.feedUnmute : l.feedMute,
                backdrop: true,
                onTap: onMute,
              ),
            ),
            live(
              (PlayerSnapshot s, int d) => Align(
                alignment: Alignment.bottomCenter,
                child: IgnorePointer(
                  child: MetadataRibbon(
                    progress: d <= 0 ? 0 : s.position.inMilliseconds / d,
                    markers: markers,
                    semanticLabel: l.feedTimeOf(
                      BrowseStrings.duration(s.position.inSeconds.toDouble()),
                      BrowseStrings.duration(s.duration.inSeconds.toDouble()),
                    ),
                    placement: RibbonPlacement.feed,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
