import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/load_shape.dart';
import '../../../app/session/server_back.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../home/ui/item_open.dart' show entityLocation;
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/server_support.dart';
import '../../browse/state/sort_memory.dart';
import '../../browse/ui/browse_strings.dart';
import '../../connection/auth_recovery.dart';
import '../../edit/ui/edit_entry.dart';
import '../../edit/ui/gallery_manage.dart';
import '../../edit/ui/item_tag_actions.dart' show canEditTags;
import '../../entities/ui/entity_channel_header.dart' show EntityChannelLayout;
import '../../entities/ui/entity_format.dart';
import '../../entities/ui/entity_sections.dart' show EntityAbout;
import '../../image/data/image_list_ref.dart';
import '../../image/data/image_source.dart';
import '../../image/state/image_paged_list.dart';
import '../../image/ui/image_viewer_route.dart';
import '../../scene/ui/scene_facts.dart';
import '../../scene/ui/scene_rating.dart' show SceneRatingInput;
import '../data/gallery_source.dart';
import '../state/gallery_detail_controller.dart';
import 'gallery_images_grid.dart';
import 'gallery_header_people.dart' show GalleryHeaderPerformers;
import 'gallery_justified_grid.dart' show galleryScrollCacheExtent;
import 'gallery_parts.dart';
import 'gallery_sort_bubble.dart';

part 'gallery_detail_layouts.dart';
part 'gallery_detail_skeleton.dart';

/// What the page's app bar asks of the gallery view below it.
class GalleryViewHandle {
  /// Opens the first photo of the order on screen, slideshow on (D260).
  VoidCallback? slideshow;
}

final galleryViewHandleProvider = Provider.autoDispose
    .family<GalleryViewHandle, String>((Ref ref, String id) => GalleryViewHandle());

/// Gallery detail body (P3.1, matrix D9/D10; fork `GalleryPage`,
/// prototype `buildGallery`) for `/browse/gallery/<id>`; the Browse detail
/// frame supplies the app bar.
///
/// Header (a cover card the size of the performer page's photo that opens
/// the viewer, with the title, "N images · date", performers and studio
/// beside it; D208), rating (with undo), then one summary line over every
/// detail (D83.7, "12 tags"): a tap expands in place — photographer / code, performers and tags, description,
/// chapters (each opens the viewer at its first image), linked scenes,
/// details, file info and More — so collapsed the images grid (D22) whose
/// cards open the viewer at that image of the grid's order starts right
/// under the header.
///
/// * Compact: one scrolling column; a landscape phone puts hero and
///   identity side by side.
/// * Medium: hero and identity side by side from 720 wide.
/// * Expanded: identity pane (440) + the images grid beside it.
///
/// The loaded gallery and the grid's list live outside the layout, so
/// rotation and resize keep both; the grid sort and the More section
/// survive process death.
class GalleryDetailView extends ConsumerStatefulWidget {
  const GalleryDetailView({super.key, required this.id});

  final String id;

  @override
  ConsumerState<GalleryDetailView> createState() => _GalleryDetailViewState();
}

class _GalleryDetailViewState extends ConsumerState<GalleryDetailView>
    with RestorationMixin {
  final RestorableStringN _sort = RestorableStringN(null);
  final RestorableBool _moreOpen = RestorableBool(false);

  /// The details panel's performer list, scrolled to by the header's "+X"
  /// (D208 Q5 A).
  final GlobalKey _performersAnchor = GlobalKey(debugLabel: 'performers');

  /// The header, measured for the next skeleton (D172).
  final GlobalKey _heroBox = GlobalKey(debugLabel: 'gallery-hero-box');

  /// The last header height written to the shape memory, its key and
  /// when (see [_GalleryDetailLayouts._rememberHeaderHeight]).
  String? _headerKey;
  double _headerHeight = 0;
  Duration _headerAt = Duration.zero;
  bool _startQueued = false;
  ImagePagedList? _images;
  ImageSource? _imageSource;
  ImageListPhase? _seenPhase;
  int _seenCount = -1;

  @override
  String? get restorationId => 'gallery-detail-${widget.id}';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_sort, 'sort');
    registerForRestoration(_moreOpen, 'more-open');
  }

  @override
  void dispose() {
    _images
      ?..removeListener(_rebuild)
      ..dispose();
    _sort.dispose();
    _moreOpen.dispose();
    super.dispose();
  }

  /// The page only depends on the list's phase and total. A page of
  /// images arriving mid-scroll is the grid's own business ([
  /// GalleryJustifiedGrid] rebuilds just the rows it changes); rebuilding
  /// the whole page for it rebuilt every built row (O-F17: 817 widget
  /// builds in one frame).
  void _rebuild() {
    final ImagePagedList? l = _images;
    if (!mounted || l == null) return;
    if (l.phase == _seenPhase && l.count == _seenCount) return;
    _seenPhase = l.phase;
    _seenCount = l.count;
    setState(() {});
  }

  GalleryDetailController get _ctl =>
      ref.read(galleryDetailControllerProvider(widget.id).notifier);

  /// Grid sort: this visit's choice ("key direction"), else the default
  /// for every gallery (D49: file name, natural order, until the user
  /// picks another with "Use as default").
  SortSpec get _gridSort {
    final String? raw = _sort.value;
    // P2-B1 (D106.5): the resolved default (session-seeded random), the
    // same order the Feed collage and the theater use.
    if (raw == null) return ref.read(galleryImagesDefaultSortProvider);
    final List<String> parts = raw.split(' ');
    return SortSpec.parse(
      parts.first,
      parts.length > 1 ? SortDirection.fromWire(parts[1]) : null,
    );
  }

  ImagePagedList? _imagesFor(ImageSource? source, {required bool ready}) {
    if (source == null) return _images;
    final ImagePagedList? existing = _images;
    // The default order is read from the device first (one small read).
    if (existing == null && _sort.value == null && !ready) return null;
    if (existing != null) {
      if (!identical(source, _imageSource)) {
        _imageSource = source;
        unawaited(existing.replace(existing.list.at(0), source: source));
      }
      return existing;
    }
    _imageSource = source;
    final ImagePagedList list = ImagePagedList(
      source: source,
      list: ImageListRef.gallery(widget.id, sort: _gridSort),
      window: 8,
    )..addListener(_rebuild);
    _images = list;
    _seenPhase = list.phase;
    _seenCount = list.count;
    unawaited(list.start());
    return list;
  }

  void _queueStart() {
    if (_startQueued) return;
    _startQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQueued = false;
      if (mounted) unawaited(_ctl.start());
    });
  }

  /// [setState] for the part file's extension.
  void _rebuildWith(VoidCallback fn) => setState(fn);

  // ------------------------------------------------------------ actions

  /// A link opens its page in the stack shown now (NAV-BUG-06). A performer
  /// in the gallery's chips opens on Galleries (OC100).
  void _open(BrowseKind kind, String id, String name) => ref
      .read(navIntentsProvider)
      .push(
        entityLocation(
          ref,
          kind,
          id,
          title: name,
          fromCard: BrowseKind.gallery,
        ),
      );

  /// D208 Q5 A: "+X" expands the details panel in place and scrolls to its
  /// full performer list once the panel has grown.
  void _showPerformers() {
    ref.read(galleryDetailsOpenProvider.notifier).set(widget.id, true);
    final Duration grow = StashMotion.of(context, StashTokens.durState);
    unawaited(
      Future<void>.delayed(grow, () {
        final BuildContext? target = _performersAnchor.currentContext;
        if (!mounted || target == null || !target.mounted) return;
        unawaited(
          Scrollable.ensureVisible(
            target,
            duration: StashMotion.of(context, StashTokens.durState),
            curve: StashTokens.easeSheet,
          ),
        );
      }),
    );
  }

  void _viewImages({bool slideshow = false}) => openImageViewer(
    context,
    ImageListRef.gallery(widget.id, sort: _images?.list.sort ?? _gridSort),
    slideshow: slideshow,
  );

  /// Chapter image indexes count in the gallery order (1-based).
  void _openChapter(GalleryChapterInfo ch) => openImageViewer(
    context,
    ImageListRef.gallery(
      widget.id,
      index: ch.imageIndex > 0 ? ch.imageIndex - 1 : 0,
    ),
  );

  void _openImage(int index, ImageCard card) {
    final ImagePagedList? images = _images;
    if (images == null) return;
    openImageViewer(context, images.list.at(index, imageId: card.id));
  }

  /// An image's menu (D9): its gallery position is known only while the
  /// grid shows the gallery order (chapters count in that order).
  void _imageMenu(GalleryDetail d, int index, ImageCard card) {
    final ImagePagedList? images = _images;
    final bool galleryOrder =
        images == null ||
        (images.list.sort.sortKey == ImageListRef.galleryImageSort.sortKey &&
            images.list.sort.direction ==
                ImageListRef.galleryImageSort.direction);
    unawaited(
      showGalleryImageActions(
        context,
        galleryId: widget.id,
        imageId: card.id,
        imageTitle: BrowseItem.fromImage(card).title,
        imageCount: d.card.imageCount,
        position: galleryOrder ? index + 1 : null,
        previousCoverId: d.cover?.id,
      ),
    );
  }

  void _chapterMenu(GalleryDetail d, GalleryChapterInfo ch) => unawaited(
    showGalleryChapterActions(
      context,
      galleryId: widget.id,
      chapter: ChapterRecord(
        id: ch.id,
        title: ch.title,
        imageIndex: ch.imageIndex,
      ),
      imageCount: d.card.imageCount,
    ),
  );

  Future<void> _sortImages() async {
    final ImagePagedList? images = _images;
    if (images == null) return;
    await showGallerySortWindow(
      context,
      current: images.list.sort,
      galleryDefault: true,
      onChanged: _applyGridSort,
    );
  }

  /// A pick in the sort window (D72.4): this visit's order is stored and
  /// the grid reads the images in it again.
  void _applyGridSort(SortSpec next) {
    final ImagePagedList? images = _images;
    if (images == null || !mounted) return;
    final ImageListRef list = images.list.withSort(next);
    _rebuildWith(
      () => _sort.value = '${list.sort.sortKey} ${list.sort.direction.wire}',
    );
    unawaited(images.replace(list));
  }

  Future<void> _rate(int value) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final GallerySource? source = ref.read(gallerySourceProvider);
    final String id = widget.id;
    final DetailChange<int?> change = await _ctl.setRating(value);
    if (!mounted) return;
    switch (change) {
      case DetailChangeSaved<int?>(:final int? saved, :final int? previous):
        showStashToast(
          context,
          message: saved == null ? l.sceneRatingCleared : l.sceneRatingSaved,
          actionLabel: l.sceneUndo,
          onAction: () => unawaited(_undoRating(l, source, id, previous)),
        );
      case DetailChangeNotSaved<int?>(:final Failure failure):
        _reportAuth(failure);
        showStashToast(context, message: _ratingFailureText(l, failure));
    }
  }

  Future<void> _undoRating(
    AppLocalizations l,
    GallerySource? source,
    String id,
    int? previous,
  ) async {
    if (!mounted) {
      await source?.setRating(id, previous);
      return;
    }
    final DetailChange<int?> change = await _ctl.setRating(previous);
    if (!mounted) return;
    showStashToast(
      context,
      message: switch (change) {
        DetailChangeSaved<int?>() => l.sceneRatingRestored,
        DetailChangeNotSaved<int?>(:final Failure failure) =>
          _ratingFailureText(l, failure),
      },
    );
  }

  static String _ratingFailureText(AppLocalizations l, Failure f) =>
      isConnectivityFailure(f) ? l.sceneWriteOffline : l.sceneRatingFailed;

  void _reportAuth(Failure f) =>
      ref.read(authRecoveryProvider.notifier).report(f);

  Future<void> _refresh() async {
    final ImagePagedList? images = _images;
    await Future.wait(<Future<void>>[
      _ctl.refresh(),
      if (images != null) images.replace(images.list.at(0)),
    ]);
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final DetailState<GalleryDetail> st = ref.watch(
      galleryDetailControllerProvider(widget.id),
    );
    ref.watch(galleryViewHandleProvider(widget.id)).slideshow = () =>
        _viewImages(slideshow: true);
    final String kindName = BrowseStrings.kindOne(
      l,
      BrowseKind.gallery,
    ).toLowerCase();
    if (st.phase == DetailPhase.loading) _queueStart();
    ref.listen(galleryDetailControllerProvider(widget.id), (
      DetailState<GalleryDetail>? prev,
      DetailState<GalleryDetail> next,
    ) {
      final Failure? f = next.refreshFailure;
      if (f == null || f == prev?.refreshFailure) return;
      _reportAuth(f);
      // D57.7–8: an unreachable server keeps the details quietly; only a
      // real refresh error gets one short line.
      if (!isConnectivityFailure(f) && !isAuthRecoveryFailure(f)) {
        showStashToast(
          context,
          message: AppLocalizations.of(context).sceneRefreshFailed,
        );
      }
    });
    // Saved in the editor or changed by a content edit (images, cover,
    // chapters): show it, images included.
    listenForItemEdits(
      ref,
      kind: BrowseKind.gallery,
      id: widget.id,
      onSaved: () => unawaited(_refresh()),
    );
    // Images deleted (the viewer stays open on the next one, owner bug
    // 2026-10-01): they leave this page's grid too.
    ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
      if (e == null ||
          e.type != EditEventType.deleted ||
          e.kind != editKindOf(BrowseKind.image)) {
        return;
      }
      final ImagePagedList? images = _images;
      if (images == null) return;
      for (final String id in e.ids.isEmpty ? <String>[e.id] : e.ids) {
        images.remove(id);
      }
    });

    // D172: one reveal for the whole page. The loading look is the real
    // layout's skeleton (hero, actions, details row, photo rows); the page
    // appears as a unit once the hero's cover is in (at most 0.5 s after
    // the details), and every other state fades in over it.
    Widget reveal(Widget? content) => LoadReveal(
      key: const ValueKey<String>('gallery-reveal'),
      placeholder: SkeletonRegion(
        key: const ValueKey<String>('gallery-skeleton'),
        semanticLabel: l.entityLoading(kindName),
        child: _GalleryDetailSkeleton(
          headerHeight: _expectedHeaderHeight(),
          sortLabel: _expectedSortLabel(l),
        ),
      ),
      // D182 Q2 A: a swap between two shown states (an error and the
      // page) crossfades; the arrival from the skeleton is the reveal's.
      child: content == null ? null : StashStateSwap(child: content),
    );
    switch (st.phase) {
      case DetailPhase.loading:
        return reveal(null);
      case DetailPhase.noServer:
        return reveal(
          StateBlock(
            key: const ValueKey<String>('gallery-no-server'),
            kind: StateBlockKind.empty,
            icon: Icons.dns_outlined,
            title: l.sceneNoServerTitle,
            message: l.sceneNoServerBody,
          ),
        );
      case DetailPhase.notFound:
        return reveal(
          StateBlock(
            key: const ValueKey<String>('gallery-not-found'),
            kind: StateBlockKind.empty,
            icon: Icons.search_off_rounded,
            title: l.entityNotFoundTitle(kindName),
            message: l.entityNotFoundBody,
          ),
        );
      case DetailPhase.error:
        final Failure f = st.failure ?? const UnknownFailure('');
        if (isAuthRecoveryFailure(f)) {
          return reveal(
            AuthRecoveryBlock(
              key: const ValueKey<String>('gallery-error'),
              failure: f,
            ),
          );
        }
        if (isConnectivityFailure(f)) {
          // D57.7–8: the quiet placeholder; the page loads when the server
          // answers, or on a pull.
          return reveal(
            QuietPlaceholder(
              key: const ValueKey<String>('gallery-quiet'),
              onRefresh: _ctl.retry,
            ),
          );
        }
        return reveal(
          StateBlock(
            key: const ValueKey<String>('gallery-error'),
            kind: StateBlockKind.error,
            title: l.entityErrorTitle(kindName),
            message: l.entityErrorBody,
            actionLabel: l.browseRetry,
            onAction: _ctl.retry,
          ),
        );
      case DetailPhase.ready:
        break;
    }

    final GalleryDetail d = st.detail!;
    _rememberHeaderHeight();
    final ImagePagedList? images = _imagesFor(
      ref.watch(imageSourceProvider),
      ready: ref.watch(sortMemoryProvider.select((s) => s.loaded)),
    );
    final GalleryActions actions = GalleryActions(
      viewImages: _viewImages,
      openChapter: _openChapter,
      openImage: _openImage,
      open: _open,
      rate: (int v) => unawaited(_rate(v)),
      sortImages: () => unawaited(_sortImages()),
      writesEnabled: !st.writing,
      imageMenu: (int i, ImageCard card) => _imageMenu(d, i, card),
      chapterMenu: (GalleryChapterInfo ch) => _chapterMenu(d, ch),
      showPerformers: _showPerformers,
    );
    final Widget content = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double width = box.maxWidth;
        final double gutter = width < StashTokens.roomyContentWidth
            ? StashTokens.gutterCompact
            : StashTokens.gutterRoomy;
        return switch (windowClassOf(context)) {
          WindowClass.expanded => _expanded(l, d, actions, images),
          WindowClass.medium ||
          WindowClass.compact => _column(l, d, actions, images, width, gutter),
        };
      },
    );
    return reveal(content);
  }
}
