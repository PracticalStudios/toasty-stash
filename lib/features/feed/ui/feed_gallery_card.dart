/// A gallery card of the Feed (FEED-PORT-SPEC §17.1-§17.2, D100.2/.3):
/// the first batch of images (grid size, capped by the card width) laid
/// out by the theater's coverage-scored collage ([feedAlbumLayout]) in
/// the photos' own frame — 2:1 to 4:5, not a fixed 16:9 — on the surface
/// colour (D51.4); the layout is cached per post and width. The card is
/// sized and revealed in one piece (owner bug 2026-10-07): the quiet
/// placeholder until the collage and all its pictures are ready, never
/// the cover or a single cell first. A cell opens the image
/// viewer at that image, the rest of the frame and the image count open
/// the theater. No card for an empty gallery.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/sort.dart';
import '../../browse/hub/recent_galleries.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/sort_memory.dart';
import '../../browse/ui/gallery_card_actions.dart';
import '../../image/data/image_list_ref.dart';
import '../../image/ui/image_viewer_route.dart';
import '../../settings/prefs/app_preferences.dart';
import '../domain/feed_album_layout.dart';
import '../domain/feed_items.dart';
import '../state/feed_collage_cache.dart';
import '../state/feed_controller.dart';
import '../state/feed_gallery_batch.dart';
import '../state/feed_gallery_prep.dart';
import 'feed_card_parts.dart' show openFeedPage;
import 'feed_media_controls.dart';
import 'feed_scene_card.dart' show FeedCardFooter, FeedCardHeader;
import 'feed_theater.dart';
import 'feed_theater_motion.dart';

class FeedGalleryCard extends ConsumerStatefulWidget {
  const FeedGalleryCard({super.key, required this.item, required this.sort});

  final FeedItem item;
  final FeedSort sort;

  @override
  ConsumerState<FeedGalleryCard> createState() => _FeedGalleryCardState();
}

class _FeedGalleryCardState extends ConsumerState<FeedGalleryCard> {
  /// The media frame the theater grows out of and shrinks back into.
  final GlobalKey _media = GlobalKey(debugLabel: 'feed-gallery-media');

  /// Opens the post the way "Gallery posts open in" asks (D74): the
  /// theater (default), the regular gallery page pushed in the Feed
  /// stack, or the image viewer at the first image. Every mode records
  /// the gallery for the hub's "Recently played galleries" (D72.3).
  void _open() {
    ref.read(recentGalleriesProvider.notifier).record(widget.item.id);
    switch (ref.read(feedGalleryOpenProvider)) {
      case FeedGalleryOpen.galleryPage:
        openFeedPage(
          ref,
          BrowseKind.gallery,
          widget.item.id,
          widget.item.post.title,
        );
      case FeedGalleryOpen.images:
        GalleryCardActions.open(context, widget.item.id);
      case FeedGalleryOpen.theater:
        openGalleryTheater(
          context,
          ref,
          widget.item,
          origin: () => globalRectOf(_media),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final FeedItem item = widget.item;
    final int count = item.gallery?.imageCount ?? item.post.imageCount ?? 0;
    if (count == 0 && item.hydrated) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FeedCardHeader(
          item: item,
          sort: widget.sort,
          // O-F21: the header opens the theater, as the media does.
          onOpen: _open,
          openHint: l.feedOpenTheaterPageHint,
        ),
        _GalleryMedia(key: _media, item: item, onOpen: _open),
        FeedCardFooter(
          item: item,
          center: count > 0
              ? StashButton(
                  key: ValueKey<String>('feed-gallery-count-${item.key}'),
                  label: '$count',
                  icon: Icons.photo_library_outlined,
                  semanticLabel: l.feedOpenTheaterImages(count),
                  // D177: neutral (palette text on the neutral fill), like
                  // the other card badges, never the accent color.
                  variant: StashButtonVariant.tonal,
                  size: StashButtonSize.small,
                  onPressed: _open,
                )
              : null,
        ),
      ],
    );
  }
}

class _GalleryMedia extends ConsumerStatefulWidget {
  const _GalleryMedia({super.key, required this.item, required this.onOpen});

  final FeedItem item;

  /// Opens the theater from this frame.
  final VoidCallback onOpen;

  @override
  ConsumerState<_GalleryMedia> createState() => _GalleryMediaState();
}

class _GalleryMediaState extends ConsumerState<_GalleryMedia> {
  /// The frame width and height of the last build, for the hold below.
  double? _drawnWidth;
  double? _drawnHeight;

  /// The cells of the last build: what a layout landing between frames is
  /// looked up by (see [_shiftForLateHeight]).
  List<ImageCard> _drawnCells = const <ImageCard>[];

  /// A layout landed after the frame that missed it: draw it now (P1-A1).
  void _onLayoutReady() {
    if (!mounted) return;
    _shiftForLateHeight();
    setState(() {});
  }

  @override
  void dispose() {
    forgetFeedCollageWaiter(_onLayoutReady);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final FeedItem item = widget.item;
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    // The order every gallery starts in (D49, OC184): the collage and the
    // viewer it opens share it, so a cell's index is the viewer's index.
    final SortSpec sort = ref.watch(galleryImagesDefaultSortProvider);
    final int grid = ref.watch(
      feedControllerProvider.select((s) => s.settings.gridSize),
    );
    final FeedPreparedGalleries prepared = ref.watch(
      feedPreparedGalleriesProvider,
    );
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusThumb),
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int size = effectiveBatchSize(
          grid,
          c.maxWidth,
          window: MediaQuery.sizeOf(context),
        );
        final int count = item.gallery?.imageCount ?? item.post.imageCount ?? 0;
        // Owner bug 2026-10-07: the page brought this gallery's first
        // images with it ([prepareFeedGalleries]) and laid its collage out
        // at this width, so the card has its final height on its first
        // frame. Otherwise (a failed read, another width, a new image
        // order) the card reads them itself.
        final List<ImageCard>? ready = item.hydrated
            ? prepared.batch(item.id, sort, size, count)
            : null;
        // D99 r1 P1-2: the read covers the viewer grid's first page too
        // (6 on a phone while the card draws 4), so a tap opens the grid
        // already filled: a few more cards in the same query, no images.
        final int fetch = feedGalleryReadSize(
          grid,
          c.maxWidth,
          MediaQuery.sizeOf(context),
        );
        final Result<List<ImageCard>>? batch = ready == null && item.hydrated
            ? ref.watch(feedGalleryBatchProvider((item.id, fetch))).value
            : null;
        final List<ImageCard> cells =
            (ready ?? batch?.valueOrNull ?? const <ImageCard>[])
                .take(size)
                .toList();
        // D100.2: the frame takes the collage's own shape, 2:1 to 4:5.
        // Until its layout is ready (never computed in build, P1-A1) the
        // quiet placeholder holds the place at the cover's shape, clamped
        // the same way (P1-A2). No picture shows before the collage: not
        // the cover, not a single cell (owner bug 2026-10-07).
        final AlbumCollage? collage = cells.isEmpty
            ? null
            : feedCollageFor(item.key, cells, c.maxWidth, _onLayoutReady);
        final double height =
            collage?.height.toDouble() ??
            feedGalleryPlaceholderHeight(
              item.gallery?.coverWidth,
              item.gallery?.coverHeight,
              c.maxWidth,
            );
        _drawnCells = cells;
        _holdScroll(c.maxWidth, height);
        return SizedBox(
          width: c.maxWidth,
          height: height,
          child: ClipRRect(
            borderRadius: radius,
            child: StashPressable(
              key: ValueKey<String>('feed-media-${item.key}'),
              semanticLabel: item.post.title,
              semanticHint: l.feedOpenTheaterHint,
              pressScale: 1,
              borderRadius: radius,
              minTarget: Size.zero,
              onTap: widget.onOpen,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (collage == null)
                    MediaPlaceholder(
                      key: ValueKey<String>('feed-gallery-pending-${item.key}'),
                    )
                  else
                    // The collage sits on the surface colour (D51.4); its
                    // pictures load hidden under the placeholder until the
                    // reveal.
                    ColoredBox(
                      key: ValueKey<String>('feed-collage-${item.key}'),
                      color: StashSurface.colorOf(context),
                      child: _Collage(
                        key: ValueKey<(AlbumCollage, String)>((
                          collage,
                          <String>[for (final ImageCard i in cells) i.id]
                              .join(','),
                        )),
                        item: item,
                        images: cells,
                        collage: collage,
                        sort: sort,
                        loader: images,
                      ),
                    ),
                  if (item.post.studio != null)
                    PositionedDirectional(
                      top: StashTokens.mediaOverlayInset,
                      end: StashTokens.mediaOverlayInset,
                      start: c.maxWidth * (1 - StashTokens.overlayMaxFraction),
                      child: IgnorePointer(
                        child: Text(
                          item.post.studio!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: p.mediaInk.withValues(
                              alpha: StashTokens.mediaLabelOpacity,
                            ),
                            fontSize: StashTokens.mediaOverlayFontSize,
                            fontWeight: FontWeight.w900,
                            letterSpacing:
                                StashTokens.mediaOverlayLetterSpacing,
                            shadows: feedMediaShadow(p),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// A collage landed between frames: if the frame this card draws next is
  /// taller or shorter than the one drawn, a card fully above the viewport
  /// has pushed the post at the top down (or pulled it up). Shift the
  /// offset by the same amount now, before that frame is laid out, so the
  /// post at the top stays at the top on the very frame the new height
  /// shows (P1-A2) — including when the layout was computed for the width
  /// a rotation just changed to.
  void _shiftForLateHeight() {
    final double? width = _drawnWidth;
    final double? was = _drawnHeight;
    if (width == null || was == null || _drawnCells.isEmpty) return;
    final AlbumCollage? made = cachedFeedCollage(
      widget.item.key,
      _drawnCells,
      width,
    );
    if (made == null) return;
    final double height = made.height.toDouble();
    if (height == was) return;
    final ScrollController? c = Scrollable.maybeOf(context)?.widget.controller;
    // The list's own resize, not new content: a held reflow anchor stays.
    if (c is AnchoredScrollController) c.noteOwnResize();
    final ScrollPosition? pos = Scrollable.maybeOf(context)?.position;
    final RenderObject? ro = context.findRenderObject();
    if (pos == null || ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    if (!pos.hasPixels || !pos.hasContentDimensions) return;
    final RenderAbstractViewport? vp = RenderAbstractViewport.maybeOf(ro);
    if (vp == null) return;
    final double top = vp.getOffsetToReveal(ro, 0).offset;
    // The card a rotation keeps at the top, cut by the top edge: it keeps
    // the same share cut when its final height lands (it was drawn at the
    // placeholder's height at the new width), the share the reflow put
    // back, so the reader stays on the same part of the post.
    final RenderBox? held = c is AnchoredScrollController
        ? c.heldAnchorBox(context)
        : null;
    if (c is AnchoredScrollController &&
        held != null &&
        held.attached &&
        held.hasSize &&
        held.size.height > 0) {
      final double cardTop = vp.getOffsetToReveal(held, 0).offset;
      final double cardHeight = held.size.height;
      if (pos.pixels > cardTop && pos.pixels < cardTop + cardHeight) {
        _drawnHeight = height;
        c.nudge((pos.pixels - cardTop) / cardHeight * (height - was));
        return;
      }
    }
    // Otherwise only a card fully above the viewport before the change: a
    // visible card's own top is what the reader is looking at, it must not
    // move.
    if (pos.pixels < top + was + 1) return;
    final double delta = height - was;
    _drawnHeight = height;
    // In two columns a card above the viewport moves only its own column:
    // while a rotation holds a card of the other column at the top, the
    // offset stays (shifting it would move the held card instead).
    if (c is AnchoredScrollController && !c.canMoveHeldAnchor(ro)) return;
    if (c is AnchoredScrollController) {
      c.nudge(delta);
    } else {
      pos.jumpTo(pos.pixels + delta);
    }
  }

  /// A frame whose height changed while its card sits above the viewport
  /// pushes every row below it down: shift the scroll offset by the same
  /// amount so the reader stays where they were (P1-A2). Skipped while the
  /// width changes too (a reflow: the anchored list re-anchors the top
  /// card by itself) and when the offset already moved this frame (that
  /// re-anchor, or the user's hand).
  void _holdScroll(double width, double height) {
    final double? wasWidth = _drawnWidth;
    final double? wasHeight = _drawnHeight;
    _drawnWidth = width;
    _drawnHeight = height;
    if (wasHeight == null || wasHeight == height || wasWidth != width) return;
    final double delta = height - wasHeight;
    final ScrollPosition? atBuild = Scrollable.maybeOf(context)?.position;
    final double? pixels = atBuild != null && atBuild.hasPixels
        ? atBuild.pixels
        : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || pixels == null) return;
      final RenderObject? ro = context.findRenderObject();
      final ScrollPosition? pos = Scrollable.maybeOf(context)?.position;
      if (ro is! RenderBox || !ro.attached || !ro.hasSize || pos == null) {
        return;
      }
      if (!pos.hasPixels || !pos.hasContentDimensions) return;
      if ((pos.pixels - pixels).abs() > 0.5) return;
      final RenderAbstractViewport? vp = RenderAbstractViewport.maybeOf(ro);
      if (vp == null) return;
      final double top = vp.getOffsetToReveal(ro, 0).offset;
      if (pos.pixels >= top + wasHeight + 1) {
        pos.jumpTo(pos.pixels + delta);
      }
    });
  }
}

/// Longest a collage waits for its last picture before it shows anyway
/// (a picture that never comes keeps its own loading look in its cell,
/// D150; the others are not held back by it forever).
const Duration feedGalleryRevealCap = Duration(seconds: 3);

/// The collage of a gallery post: the theater's coverage-scored layout
/// ([theaterAlbumLayout], D100.3) in the post's own frame (D100.2), cells
/// drawn where the layout put them, on the surface colour (D51.4).
///
/// Owner bug 2026-10-07: the whole collage appears at once. Its pictures
/// load under the quiet placeholder ([MediaPlaceholder], no text, D189);
/// when every one of them is decoded the collage fades in as ONE piece
/// ([StashTokens.durImageFade], instant under reduced motion), never cell
/// by cell. Pictures all decoded already (scrolling back) show on the
/// first frame, without a fade.
class _Collage extends ConsumerStatefulWidget {
  const _Collage({
    super.key,
    required this.item,
    required this.images,
    required this.collage,
    required this.sort,
    required this.loader,
  });

  final FeedItem item;
  final List<ImageCard> images;
  final AlbumCollage collage;

  /// The order the collage (and so the viewer it opens) is in (OC184).
  final SortSpec sort;
  final SessionImageLoader? loader;

  @override
  ConsumerState<_Collage> createState() => _CollageState();
}

class _CollageState extends ConsumerState<_Collage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: StashTokens.durImageFade,
  );

  /// The fade's curve: the picture fade's (MediaImage, D172 Q3 C).
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _fade,
    curve: StashTokens.easeSheet,
  );

  /// Cells whose picture is decoded.
  final Set<int> _shown = <int>{};

  /// Every picture reported so far was decoded already when first built.
  bool _allSync = true;

  /// Still inside the first build (cells report synchronously then).
  bool _firstBuild = true;

  /// The reveal started.
  bool _revealing = false;

  /// The collage is fully shown: the placeholder under it is gone.
  bool _revealed = false;

  Timer? _cap;

  /// Reduced motion as of the last build (read there, not from a cell's
  /// callback inside another widget's build).
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    _fade.addStatusListener((AnimationStatus s) {
      if (s == AnimationStatus.completed) _dropPlaceholder();
    });
    if (widget.loader == null) {
      // No pictures to wait for (no session loader): show at once.
      _revealing = true;
      _revealed = true;
      _fade.value = 1;
    } else {
      _cap = Timer(feedGalleryRevealCap, _reveal);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _firstBuild = false);
  }

  @override
  void dispose() {
    _cap?.cancel();
    _fade.dispose();
    super.dispose();
  }

  /// Cell [i]'s picture is decoded ([sync]: it already was when built).
  /// Runs during build: only the fade's own value changes here (its render
  /// object repaints; no widget is rebuilt).
  void _onShown(int i, bool sync) {
    if (!sync) _allSync = false;
    if (!_shown.add(i) || _revealing) return;
    if (_shown.length < widget.collage.cells.length) return;
    _reveal(instant: _firstBuild && _allSync);
  }

  void _reveal({bool instant = false}) {
    if (!mounted || _revealing) return;
    _revealing = true;
    _cap?.cancel();
    if (instant || _reduced) {
      _fade.value = 1;
    } else {
      _fade.forward();
    }
  }

  /// The collage is fully in: the placeholder under it goes. A reveal
  /// without a fade completes inside a build, so that one waits for the
  /// end of the frame.
  void _dropPlaceholder() {
    void drop() {
      if (mounted && !_revealed) setState(() => _revealed = true);
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => drop());
    } else {
      drop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final FeedItem item = widget.item;
    final AlbumCollage collage = widget.collage;
    final List<ImageCard> images = widget.images;
    final SessionImageLoader? loader = widget.loader;
    _reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // D214: the waiting look takes the collage's exact final box (its
        // cells' bounding box, full planned height, square corners), so
        // nothing changes size or position at the reveal.
        if (!_revealed)
          Positioned(
            left: collage.boxLeft.toDouble(),
            top: 0,
            width: collage.boxWidth.toDouble(),
            height: collage.height.toDouble(),
            child: const MediaPlaceholder(),
          ),
        FadeTransition(
          opacity: _opacity,
          child: ColoredBox(
            color: StashSurface.colorOf(context),
            child: Stack(
              children: <Widget>[
                for (int i = 0; i < collage.cells.length; i++)
                  Positioned(
                    left: collage.cells[i].x.toDouble(),
                    top: collage.cells[i].y.toDouble(),
                    width: collage.cells[i].w.toDouble(),
                    height: collage.cells[i].h.toDouble(),
                    child: StashPressable(
                      key: ValueKey<String>('feed-cell-${item.key}-$i'),
                      semanticLabel: images[i].displayTitle,
                      pressScale: StashTokens.pressScaleCard,
                      borderRadius: BorderRadius.zero,
                      minTarget: Size.zero,
                      onTap: () {
                        ref
                            .read(feedControllerProvider.notifier)
                            .galleryOpened(item);
                        openImageViewer(
                          context,
                          ImageListRef.gallery(
                            item.id,
                            sort: widget.sort,
                            index: i,
                            imageId: images[i].id,
                          ),
                        );
                      },
                      child: MediaImage(
                        image: loader?.provider(images[i].thumbnailUrl),
                        fadeIn: false,
                        onShown: (bool sync) => _onShown(i, sync),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
