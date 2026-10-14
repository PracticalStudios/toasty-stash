part of 'gallery_detail_view.dart';

/// The gallery page's loading look (D172): the real layout's shapes so
/// nothing jumps when the details land. The header (D208: the
/// performer-sized cover card with the title, "N images · date", a
/// performer row and the studio chip beside it), the rating row, the
/// one-line details row, the photo grid's header and its first rows; side
/// by side or in the expanded two-pane layout where the real page is.
class _GalleryDetailSkeleton extends StatelessWidget {
  const _GalleryDetailSkeleton({
    required this.headerHeight,
    required this.sortLabel,
  });

  /// The grid header's sort bubble text (see [_expectedSortLabel]).
  final String sortLabel;

  /// This gallery's header height as last laid out at this width and text
  /// size; null: the default stand-in (see [_GalleryHeroSkeleton]).
  final double? headerHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final Size window = MediaQuery.sizeOf(context);
      final double width = box.hasBoundedWidth ? box.maxWidth : window.width;
      final WindowClass cls = windowClassOf(context);
      final bool compact = cls == WindowClass.compact;
      if (cls == WindowClass.expanded) {
        const double gutter = StashTokens.gutterRoomy;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: GalleryLayout.identityPaneWidth,
              child: Padding(
                padding: const EdgeInsets.all(gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _hero(rounded: true),
                    const SizedBox(height: StashTokens.space4),
                    _actions(context),
                    const SizedBox(height: StashTokens.space4),
                    _detailsRow(context),
                  ],
                ),
              ),
            ),
            // The rows may be taller than a short window: they scroll
            // (never by the user) instead of overflowing.
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: _grid(context, gutter, sortLabel),
              ),
            ),
          ],
        );
      }
      final double gutter = width < StashTokens.roomyContentWidth
          ? StashTokens.gutterCompact
          : StashTokens.gutterRoomy;
      final bool side =
          width >=
          (compact
              ? GalleryLayout.compactSideBySideMinWidth
              : GalleryLayout.sideBySideMinWidth);
      final bool rounded = side || !compact;
      final Widget top;
      if (side) {
        top = Padding(
          padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: GalleryLayout.heroFlex,
                child: _hero(rounded: true),
              ),
              const SizedBox(width: StashTokens.space5),
              Expanded(
                flex: GalleryLayout.identityFlex,
                child: _actions(context),
              ),
            ],
          ),
        );
      } else {
        top = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: rounded
                  ? EdgeInsets.fromLTRB(gutter, gutter, gutter, 0)
                  : EdgeInsets.zero,
              child: _hero(rounded: rounded),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                StashTokens.space4,
                gutter,
                0,
              ),
              child: _actions(context),
            ),
          ],
        );
      }
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            top,
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                StashTokens.space4,
                gutter,
                0,
              ),
              child: _detailsRow(context),
            ),
            _grid(context, gutter, sortLabel),
          ],
        ),
      );
    },
  );

  Widget _hero({required bool rounded}) =>
      _GalleryHeroSkeleton(rounded: rounded, height: headerHeight);

  /// The rating stars: the real widget, hidden, so the row is exactly as
  /// tall as the real one (48 dp touch targets; D208 Q3: no View images
  /// button any more).
  static Widget _actions(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: _skeletonShaped(
      SceneRatingInput(
        controlKey: const ValueKey<String>('gallery-skeleton-rating'),
        rating100: null,
        onChanged: (int _) {},
      ),
      inset: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      radius: StashTokens.radiusSm,
    ),
  );

  /// The collapsed details panel: one row, at least 48 dp, rounded.
  static Widget _detailsRow(BuildContext context) => _skeletonShaped(
    ConstrainedBox(
      constraints: const BoxConstraints(minHeight: StashTokens.minTouchTarget),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          ' ',
          maxLines: 1,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    ),
  );

  /// The photo grid's header (the real header's widgets, hidden, with a
  /// bar over the title) and its first rows.
  static Widget _grid(BuildContext context, double gutter, String sortLabel) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            gutter,
            StashTokens.sectionHeadingTop,
            gutter - StashTokens.space2,
            StashTokens.sectionHeadingBottom,
          ),
          child: Stack(
            children: <Widget>[
              ExcludeSemantics(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: SectionHeader(
                            title: l.browseKindImages,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        GallerySortBubble(
                          label: sortLabel,
                          semanticLabel: sortLabel,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SkeletonBox(
                    width: 96,
                    height: MediaQuery.textScalerOf(context).scale(
                      Theme.of(context).textTheme.titleMedium?.fontSize ?? 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: const GalleryImagesSkeleton(rows: 3),
        ),
      ],
    );
  }
}

/// The header's loading look ([GalleryHero]'s geometry, D208): the cover
/// card at the performer photo size, then beside it the title, the
/// "N images · date" line, a performer row and the studio chip.
///
/// With a remembered [height] the header takes exactly that height (the
/// bars inside are clipped). Without one, the column is the real
/// widgets' text and touch-target sizes, hidden: a two-line title, the
/// count line, a one-performer row (48 dp) and the studio chip, so the
/// default follows the text size; a gallery with a one-line title or no
/// performers or studio is shorter, but only where the column is taller
/// than the cover card (large text sizes).
class _GalleryHeroSkeleton extends StatelessWidget {
  const _GalleryHeroSkeleton({required this.rounded, this.height});

  final bool rounded;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final bool wide =
        MediaQuery.sizeOf(context).width >= EntityChannelLayout.wideMinWidth;
    final Size card = EntityChannelLayout.performerCardSize(wide: wide);
    final Widget info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _skeletonShaped(
          Text(
            ' \n ',
            maxLines: GalleryLayout.heroTitleLines,
            style: (t.headlineSmall ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          inset: const EdgeInsets.symmetric(vertical: 4),
        ),
        FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 0.6,
          child: _skeletonShaped(
            Text(' ', maxLines: 1, style: t.bodyMedium),
            inset: const EdgeInsets.symmetric(vertical: 3),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: StashTokens.space1),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 0.7,
            child: _skeletonShaped(
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: GalleryHeaderPerformers.pitch,
                ),
                child: Text(
                  ' ',
                  maxLines: 1,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              inset: const EdgeInsets.symmetric(vertical: 6),
              radius: GalleryHeaderPerformers.pitch / 2,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: StashTokens.space2),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _skeletonShaped(
              const StashChip(
                label: '        ',
                icon: Icons.business_outlined,
              ),
              radius: StashTokens.radiusLg,
            ),
          ),
        ),
      ],
    );
    final Widget row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SkeletonBox(
          width: card.width,
          height: card.height,
          radius: EntityChannelLayout.performerCardRadius,
        ),
        SizedBox(width: wide ? StashTokens.space4 : StashTokens.space3),
        Expanded(child: info),
      ],
    );
    final Widget body = Padding(
      // As the real header: full-bleed placement (phone) keeps the gutters.
      padding: rounded
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(
              StashTokens.gutterCompact,
              StashTokens.space3,
              StashTokens.gutterCompact,
              0,
            ),
      child: row,
    );
    final double? h = height;
    if (h == null) return body;
    return SizedBox(
      height: h,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: double.infinity,
          child: body,
        ),
      ),
    );
  }
}

/// A skeleton box exactly as big as [real] (laid out, never painted or
/// touched): the placeholder takes its size from the real widget, so no
/// text size, label length or wrapping can make the page jump when the
/// real one lands. [inset] shrinks the drawn box inside (a button's touch
/// target is taller than its look).
Widget _skeletonShaped(
  Widget real, {
  EdgeInsets inset = EdgeInsets.zero,
  double radius = StashTokens.radiusMd,
}) => Stack(
  children: <Widget>[
    ExcludeSemantics(
      child: IgnorePointer(child: Opacity(opacity: 0, child: real)),
    ),
    Positioned.fill(
      child: Padding(
        padding: inset,
        child: SkeletonBox(radius: radius),
      ),
    ),
  ],
);
