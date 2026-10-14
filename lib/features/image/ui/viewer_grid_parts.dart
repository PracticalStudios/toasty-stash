part of 'viewer_grid.dart';

// The grid's bar, ground and pages (split from viewer_grid.dart, 800-line
// rule).

/// The grid's top bar: close, title, then the page counter and Options.
/// Plain shadowed text on the dark ground (D18).
class _GridBar extends StatelessWidget {
  const _GridBar({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.onClose,
    this.trailing,
  });

  final String title;
  final String closeLabel;
  final VoidCallback onClose;
  final List<Widget>? trailing;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return IconTheme(
      data: IconThemeData(color: p.mediaInk, shadows: feedMediaShadow(p)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: StashTokens.space1),
        child: Row(
          children: <Widget>[
            StashIconButton(
              key: const ValueKey<String>('feed-theater-close'),
              icon: Icons.close_rounded,
              semanticLabel: closeLabel,
              onPressed: onClose,
            ),
            const SizedBox(width: StashTokens.space1),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: p.mediaInk, shadows: feedMediaShadow(p)),
              ),
            ),
            const SizedBox(width: StashTokens.space2),
            ...?trailing,
          ],
        ),
      ),
    );
  }
}

/// The grid's ground (O-F26.3): a clean near-black center easing into
/// black at the edges. No image is ever drawn behind the grid.
class _GridGround extends StatelessWidget {
  const _GridGround();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    key: ValueKey<String>('feed-theater-ground'),
    decoration: BoxDecoration(
      gradient: RadialGradient(
        radius: 1.1,
        colors: <Color>[
          StashTokens.theaterVignetteCenter,
          StashTokens.theaterVignetteEdge,
        ],
      ),
    ),
  );
}

/// One grid page: its photos in the page's layout, each a cell that opens
/// it; a spinner until every photo of the page is in memory.
class _GridPage extends StatefulWidget {
  const _GridPage({
    super.key,
    required this.cards,
    required this.failed,
    required this.onRetry,
    required this.geometry,
    required this.first,
    required this.fullRes,
    required this.loader,
    required this.hidden,
    required this.onOpen,
    this.retryKey,
    this.retrySlot,
    this.timed = true,
    this.serverBack = 0,
    this.reads,
  });

  final List<ImageCard>? cards;

  /// Keeps a failed page's retry backoff across remounts (the grid).
  final Object? retryKey;

  /// Which grid page this is: its own tries and reads (QuietListRetry).
  final Object? retrySlot;

  /// A failed page is read again on a backoff; false when the server could
  /// not be reached: it waits for [serverBack] (R6).
  final bool timed;
  final int serverBack;

  /// Successful reads of this page's list pages; a change starts the
  /// backoff over.
  final int? reads;
  final bool failed;
  final VoidCallback onRetry;
  final ViewerGridGeometry geometry;

  /// List position of the page's first photo.
  final int first;
  final bool fullRes;
  final SessionImageLoader? loader;
  final int? hidden;
  final void Function(int index, Rect cell)? onOpen;

  @override
  State<_GridPage> createState() => _GridPageState();
}

class _GridPageState extends State<_GridPage> {
  // B4 / R64: each cell claims its thumbnail (and full image) through
  // StashPicture; a page swiped or faded away releases those claims, so
  // the downloads still loading stop unless something else wants them.

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    // D172 Q4 C: while the page's photos are read, its spinner waits
    // 0.3 s, then stays at least 0.5 s (the shared spinner rule).
    return SpinnerGate(
      loading: widget.cards == null,
      waiting: _pending(l, spin: false),
      spinner: _pending(l, spin: true),
      builder: (BuildContext context) => _cells(context, widget.cards!),
    );
  }

  /// The page's loading look while its photos are read: the spinner (in
  /// the first 0.3 s nothing), quietly read again after a failure.
  Widget _pending(AppLocalizations l, {required bool spin}) {
    final Widget spinner = spin
        ? Center(child: StashSpinner(semanticLabel: l.feedPreviewLoading))
        : const SizedBox.expand();
    if (!widget.failed) return spinner;
    // D144.3 / D150: a page of photos whose read failed keeps the loading
    // look and is read again quietly (R6); a tap on it reads it again at
    // once (the grid's backdrop tap).
    return QuietListRetry(
      key: const ValueKey<String>('feed-theater-page-retry'),
      onRetry: widget.onRetry,
      timed: widget.timed,
      serverBack: widget.serverBack,
      retryKey: widget.retryKey,
      retrySlot: widget.retrySlot,
      reads: widget.reads,
      child: spinner,
    );
  }

  Widget _cells(BuildContext context, List<ImageCard> cards) {
    final ViewerGridGeometry g = widget.geometry;
    final Offset origin = g.stage.topLeft;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Center(
            child: SizedBox(
              key: const ValueKey<String>('feed-theater-grid-frame'),
              width: g.frameWidth.toDouble(),
              height: g.layoutOf(cards).total.toDouble(),
            ),
          ),
        ),
        for (int i = 0; i < cards.length; i++)
          if (g.cellRect(cards, i) case final Rect cell)
            Positioned.fromRect(
              rect: cell.shift(-origin),
              child: widget.hidden == widget.first + i
                  ? const SizedBox.shrink()
                  : StashPressable(
                      key: ValueKey<String>('feed-theater-cell-$i'),
                      semanticLabel: cards[i].displayTitle,
                      pressScale: StashTokens.pressScaleCard,
                      borderRadius: BorderRadius.zero,
                      minTarget: Size.zero,
                      onTap: widget.onOpen == null
                          ? null
                          : () => widget.onOpen!(widget.first + i, cell),
                      child: ViewerGridImage(
                        thumb: widget.loader?.provider(cards[i].thumbnailUrl),
                        full: widget.fullRes
                            ? widget.loader?.provider(cards[i].imageUrl)
                            : null,
                        size: cell.size,
                      ),
                    ),
            ),
      ],
    );
  }
}
