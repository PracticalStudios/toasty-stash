part of 'image_overlay.dart';

/// What the details overlay can ask the viewer to do.
class ImageOverlayActions {
  const ImageOverlayActions({
    required this.close,
    required this.hide,
    required this.rotate,
    required this.zoomBy,
    required this.resetView,
    required this.toggleSlideshow,
    required this.sort,
    required this.more,
    required this.rate,
    required this.addO,
    required this.oMenu,
    required this.open,
    required this.remove,
    required this.openPhotographer,
    required this.showDetails,
    required this.retryDetail,
    required this.filters,
    this.grid,
  });

  final VoidCallback close;

  /// Hides the overlay (a tap on its empty space, a swipe down).
  final VoidCallback hide;

  /// Quarter turns to add (-1 left, 1 right).
  final ValueChanged<int> rotate;
  final ValueChanged<double> zoomBy;
  final VoidCallback resetView;
  final VoidCallback toggleSlideshow;
  final VoidCallback sort;
  final VoidCallback more;
  final ValueChanged<int> rate;
  final VoidCallback addO;
  final VoidCallback oMenu;

  /// Opens an entity (studio, performer, tag, gallery) from a chip.
  final void Function(BrowseKind kind, String id, String name) open;

  /// Long press on a tag or performer chip.
  final void Function(BrowseKind kind, EntityRef item) remove;
  final ValueChanged<String> openPhotographer;
  final ValueChanged<String> showDetails;
  final VoidCallback retryDetail;

  /// Opens the color filters (still images).
  final VoidCallback filters;

  /// D99.3 A: back to the grid (a gallery's photos); null: no button.
  final VoidCallback? grid;
}

/// Ink of the glass overlay: light text on the dimmed photo with a two
/// layer media shadow — the web UI's tight `0 0 3px #000` (D18) plus a
/// soft wide halo that keeps it legible over bright, busy photos.
abstract final class _GlassInk {
  /// Muted text (labels, secondary facts) as a share of the ink.
  static const double mutedAlpha = 0.74;

  /// Glass fill and edge of chips, pills and the round buttons.
  static const Color fill = Color(0x2EFFFFFF);
  static const Color edge = Color(0x38FFFFFF);
  static const Color roundFill = Color(0x59000000);

  /// Hairlines above and below the action row (D160 Q2 A).
  static const Color rule = Color(0x20FFFFFF);

  /// Fill of a performer pill with a portrait (D160 Q2 A).
  static const Color personFill = Color(0x44000000);

  static List<Shadow> shadows(StashPalette p) => <Shadow>[
    Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur),
    Shadow(
      color: p.mediaShadow.withValues(alpha: 0.55),
      offset: const Offset(0, 1),
      blurRadius: 8,
    ),
  ];
}

/// The overlay's action row (owner finding O-F32): at most four compact,
/// labeled buttons (a gallery's image adds a fifth, the Like heart, D184):
/// rotate and slideshow (still images; Filters lives in More, D225), sort and
/// More (D71.2), like the player's controls and Google Photos' bottom
/// bar. Rotation and reset view also live in the More sheet (D160 Q1 A;
/// pinch and double tap zoom on the image itself). The buttons share the
/// row evenly when each gets at least [ImageOverlayButton.minWidth]
/// (phones, the side pane), else they wrap at [ImageOverlayButton.width].
/// D160 Q2 A: the row sits between two hairlines; Q3 A: holding the
/// Slideshow circle slides the delay row open under it, inside the same
/// block (no card, no shadow, no window).
class _OverlayControls extends ConsumerWidget {
  const _OverlayControls({
    required this.card,
    required this.slideshowOn,
    required this.actions,
    this.delayRow,
    this.delaySeconds = 5,
    this.delayEnabled = true,
    this.galleryId,
  });

  final ImageCard card;
  final bool slideshowOn;
  final ImageOverlayActions actions;

  /// The delay row's state; null: no row and no hold.
  final SlideshowDelayRowController? delayRow;
  final int delaySeconds;

  /// The delay can be saved (writes are possible).
  final bool delayEnabled;

  /// The image's gallery (D184): its Feed like is the heart at the end of
  /// the bar. Null: no heart.
  final String? galleryId;

  /// Width of one button column. The row is as wide as its buttons (five,
  /// six with the gallery's Like heart), so they keep their share on wide
  /// windows instead of spreading across a landscape screen.
  static const double columnWidth = 88.0;

  /// Likes (when [liked] is false) or unlikes the gallery. A like carries
  /// the gallery's studio, performers and tags for the For you ranking
  /// ([galleryLikePostProvider]); if they are not ready within a second it
  /// goes out with the id alone (the like itself is never lost).
  static Future<void> _toggleLike(WidgetRef ref, String gid, bool liked) async {
    StashHaptics.light();
    final FeedLikes likes = ref.read(feedLikesProvider.notifier);
    if (liked) {
      likes.set(feedLikePostOfGallery(gid), liked: false);
      return;
    }
    final Future<FeedPost> post = ref.read(galleryLikePostProvider(gid).future);
    FeedPost p;
    try {
      p = await post.timeout(const Duration(seconds: 1));
    } catch (_) {
      p = feedLikePostOfGallery(gid);
    }
    likes.set(p, liked: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ImageCard c = card;
    // D184: the gallery's Feed like (the same like as Feed and Reels).
    final String? gid = galleryId;
    final bool liked =
        gid != null && ref.watch(feedLikedProvider(feedGalleryKey(gid)));
    // Warm the like's ranking data while the bar shows (one read at most).
    if (gid != null) ref.watch(galleryLikePostProvider(gid));
    final List<ImageOverlayButton> buttons = <ImageOverlayButton>[
      if (!c.isVideo) ...<ImageOverlayButton>[
        ImageOverlayButton(
          key: const ValueKey<String>('image-rotate-right'),
          icon: Icons.rotate_right_rounded,
          label: l.imageActionRotate,
          semanticLabel: l.imageRotateRight,
          onPressed: () => actions.rotate(1),
        ),
      ],
      ImageOverlayButton(
        key: const ValueKey<String>('image-slideshow'),
        icon: slideshowOn ? Icons.pause_rounded : Icons.slideshow_rounded,
        label: l.imageActionSlideshow,
        semanticLabel: slideshowOn
            ? l.imageSlideshowStop
            : l.imageSlideshowStart,
        semanticHint: delayRow == null ? null : l.imageSlideshowHoldHint,
        selected: slideshowOn,
        onPressed: actions.toggleSlideshow,
        onLongPress: delayRow == null
            ? null
            : () {
                // A TalkBack long press never puts a finger down, so it
                // would never get the matching holdEnd and stay open
                // forever: open the More way instead (2 s timer, focus).
                final SlideshowDelayRowController c = delayRow!;
                if (c.holdPointerDown) {
                  c.openFromHold(delaySeconds);
                } else {
                  c.openFromMore(delaySeconds);
                }
              },
      ),
      ImageOverlayButton(
        key: const ValueKey<String>('image-sort'),
        icon: Icons.sort_rounded,
        label: l.imageActionSort,
        semanticLabel: l.imageSortTitle,
        onPressed: actions.sort,
      ),
      ImageOverlayButton(
        key: const ValueKey<String>('image-more'),
        icon: Icons.more_horiz_rounded,
        label: l.imageMore,
        onPressed: actions.more,
      ),
      if (gid != null)
        ImageOverlayButton(
          key: const ValueKey<String>('image-like'),
          icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          label: l.feedLike,
          semanticLabel: l.feedLike,
          toggled: liked,
          iconColor: liked ? p.like : null,
          onPressed: () => unawaited(_toggleLike(ref, gid, liked)),
        ),
    ];
    Widget place(ImageOverlayButton b) => b.onLongPress == null
        ? b
        : _HoldForDelay(controller: delayRow!, child: b);
    final SlideshowDelayRowController? row = delayRow;
    final Widget block = LayoutBuilder(
      key: const ValueKey<String>('image-controls'),
      builder: (BuildContext context, BoxConstraints box) {
        const double gap = StashTokens.space1;
        final int n = buttons.length;
        final double share = (box.maxWidth - gap * (n - 1)) / n;
        // Each column must fit its whole label (large text sizes).
        final double need = math.max(
          ImageOverlayButton.minWidth,
          ImageOverlayButton.labelWidth(context, buttons) + StashTokens.space2,
        );
        if (share >= need) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < n; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: gap),
                Expanded(child: place(buttons[i])),
              ],
            ],
          );
        }
        // D184: the six buttons of a gallery's photo on a phone (360-390
        // dp, 100 % text) stay in one row too: each column is as wide as
        // its own label (never under the 48 dp touch target) and the spare
        // width is shared in proportion. Larger text wraps, as before.
        final List<double> mins = <double>[
          for (final ImageOverlayButton b in buttons)
            math.max(
              StashTokens.minTouchTarget,
              ImageOverlayButton.labelWidth(context, <ImageOverlayButton>[b]) +
                  StashTokens.space1,
            ),
        ];
        if (mins.fold<double>(0, (double a, double b) => a + b) <=
            box.maxWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < n; i++)
                Expanded(
                  flex: (mins[i] * 100).round(),
                  child: place(buttons[i]),
                ),
            ],
          );
        }
        return Wrap(
          spacing: gap,
          runSpacing: StashTokens.space2,
          children: <Widget>[
            for (int i = 0; i < n; i++)
              SizedBox(
                width: math.min(
                  box.maxWidth,
                  math.max(
                    ImageOverlayButton.width,
                    mins[i] - StashTokens.space1 + StashTokens.space2,
                  ),
                ),
                child: place(buttons[i]),
              ),
          ],
        );
      },
    );
    const BorderSide rule = BorderSide(color: _GlassInk.rule);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: columnWidth * buttons.length),
        child: DecoratedBox(
          key: const ValueKey<String>('image-actions-block'),
          decoration: const BoxDecoration(
            border: Border(top: rule, bottom: rule),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: StashTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                block,
                if (row != null)
                  _DelaySlot(
                    controller: row,
                    seconds: delaySeconds,
                    enabled: delayEnabled,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A large overlay button on the photo: a 48 dp dark glass circle (24 dp
/// glyph; the accent's soft fill when on) with a short shadowed label
/// under it; the whole column is the touch target and takes the width it
/// is given.
class ImageOverlayButton extends StatelessWidget {
  const ImageOverlayButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.semanticHint,
    this.selected = false,
    this.onLongPress,
    this.iconColor,
    this.toggled,
  });

  /// Width of one button column when the row wraps.
  static const double width = 72;

  /// Narrowest share of an evenly split row.
  static const double minWidth = 60;

  final IconData icon;
  final String label;
  final String? semanticLabel;
  final String? semanticHint;
  final VoidCallback? onPressed;

  /// Touch and hold (the Slideshow circle: the delay row, D160 Q3 A).
  final VoidCallback? onLongPress;
  final bool selected;

  /// The glyph's colour when not [selected] (default: the bar's ink).
  final Color? iconColor;

  /// The semantic toggled state when [selected] does not set it (a like).
  final bool? toggled;

  static TextStyle _labelStyle(BuildContext context) =>
      (Theme.of(context).textTheme.labelMedium ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w500,
      );

  /// Width of the widest label of [buttons] at the current text size
  /// (one text layout per button; five at most).
  static double labelWidth(
    BuildContext context,
    List<ImageOverlayButton> buttons,
  ) {
    final TextStyle style = _labelStyle(context);
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection dir = Directionality.of(context);
    double widest = 0;
    for (final ImageOverlayButton b in buttons) {
      final TextPainter tp = TextPainter(
        text: TextSpan(text: b.label, style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, tp.width);
      tp.dispose();
    }
    return widest.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color ink = viewerMediaInk(p);
    return StashPressable(
      onTap: onPressed,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel ?? label,
      semanticHint: semanticHint,
      toggled: selected ? true : toggled,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(
        Radius.circular(StashTokens.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: StashTokens.space1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? p.actionSoft : _GlassInk.roundFill,
                border: Border.all(
                  color: selected ? p.action : _GlassInk.edge,
                  width: 1,
                ),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: StashTokens.minTouchTarget,
                child: Icon(
                  icon,
                  size: StashTokens.iconMd,
                  color: selected ? p.action : (iconColor ?? ink),
                ),
              ),
            ),
            const SizedBox(height: StashTokens.space1 + 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: _labelStyle(context)
                  .copyWith(color: ink, shadows: _GlassInk.shadows(p)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A performer / tag / gallery link on the photo: a glass pill (white
/// 18% fill, 22% edge) with a small icon and the shadowed name, centred
/// in a 48 dp target. Long press (performers, tags) offers removal.
class _GlassChip extends StatelessWidget {
  const _GlassChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return StashPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      isLink: true,
      semanticLabel: label,
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: _GlassPill(icon: icon, label: label),
    );
  }
}

/// The glass pill shared by the chips and the O-count.
class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  /// Visual height at 100% text (the 48 dp target is around it).
  static const double height = 34;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color ink = viewerMediaInk(p);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _GlassInk.fill,
        border: Border.all(color: _GlassInk.edge),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: height),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space3,
            vertical: StashTokens.space1,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: StashTokens.iconXs,
                color: ink.withValues(alpha: _GlassInk.mutedAlpha),
              ),
              const SizedBox(width: StashTokens.space1 + 2),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (Theme.of(context).textTheme.labelLarge ??
                              const TextStyle())
                          .copyWith(
                            color: ink,
                            fontWeight: FontWeight.w500,
                            shadows: _GlassInk.shadows(p),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label over value (fork `TitleValueText`), shadowed on the photo; a
/// tappable value is an accent link with a 48 dp target.
class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    this.onTap,
    this.spoken,
  });

  final String label;
  final String value;

  /// What a screen reader says for [value] when it differs (D240).
  final String? spoken;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme tt = Theme.of(context).textTheme;
    final Color ink = viewerMediaInk(p);
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: (tt.labelSmall ?? const TextStyle()).copyWith(
            shadows: _GlassInk.shadows(p),
            color: ink.withValues(alpha: _GlassInk.mutedAlpha),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Builder(
          builder: (BuildContext context) {
            final Widget text = Text(
              value,
              style: (tt.bodyMedium ?? const TextStyle()).copyWith(
                shadows: _GlassInk.shadows(p),
                color: onTap == null ? ink : p.link,
                fontWeight: FontWeight.w600,
              ),
            );
            final String? say = spoken;
            return say == null ? text : Spoken(label: say, child: text);
          },
        ),
      ],
    );
    if (onTap == null) {
      // Same 48 dp row as a linked fact, so a row of facts lines up.
      return Semantics(
        container: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: body,
          ),
        ),
      );
    }
    return StashPressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: '$label: $value',
      excludeSemantics: true,
      pressScale: StashTokens.pressScaleRow,
      child: body,
    );
  }
}
