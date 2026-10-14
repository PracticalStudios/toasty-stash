import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show ScrollCacheExtent, SliverConstraints, SliverLayoutDimensions;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../image/state/image_paged_list.dart';
import '../domain/justified_layout.dart';
import 'gallery_parts.dart';

/// Target row height for a window: portrait phones get the smaller rows,
/// tablets and landscape the larger ones (O-F29).
double justifiedTargetHeight(Size window) =>
    window.shortestSide >= 600 || window.width > window.height
    ? StashTokens.justifiedRowWide
    : StashTokens.justifiedRowPhone;

/// Scroll cache area of the gallery page's scroll views (R64): one screen
/// above and below the visible one is laid out, so the thumbnails of the
/// next screen of rows are asked for (and usually decoded) before they
/// scroll in, instead of 250 px ahead (Flutter's default, about one row).
///
/// Cost: the extra rows' cells are built and their thumbnails stay
/// decoded while in the area, at their shown size: at most 2 screens of
/// pixels more, about 2 × 10.4 MB on a 1080×2400 phone and 2 × 16.4 MB on
/// a 2560×1600 tablet (ARGB, 4 bytes per pixel), and the thumbnail
/// requests of one screen ahead (Stash thumbnails: ~15–60 KB each).
const ScrollCacheExtent galleryScrollCacheExtent = ScrollCacheExtent.viewport(
  1,
);

/// The gallery page's images as a card-less justified gallery (owner
/// finding O-F29; Google Photos / Flickr style, [JustifiedLayout]): no
/// frame, no box, no text; each image keeps its shape and every full row
/// fills the width exactly with 3 dp gaps.
///
/// * Sizes come from the list data already loaded (no extra requests);
///   rows are broken again per arriving page only ([ImagePagedList]
///   page listener).
/// * A rotation or resize lays the rows out again and keeps the image at
///   the top of the screen where it was.
/// * A tap opens the viewer at that image; a long press opens the image's
///   menu. Thumbnails decode at their displayed size ([MediaImage]).
/// * Only the rows on screen are built (a varied-extent sliver list), plus
///   the page's scroll cache area (a screen above and below, set by the
///   gallery page, R64), so the next rows' thumbnails load before they
///   scroll in.
/// * A thumbnail still downloading when its cell leaves the cache area (a
///   fast fling on a slow network) is given up: its download stops and
///   the cells now on screen get the slots ([_ThumbFetches], R64).
class GalleryJustifiedGrid extends ConsumerStatefulWidget {
  const GalleryJustifiedGrid({
    super.key,
    required this.images,
    required this.actions,
  });

  final ImagePagedList images;
  final GalleryActions actions;

  @override
  ConsumerState<GalleryJustifiedGrid> createState() =>
      _GalleryJustifiedGridState();
}

class _GalleryJustifiedGridState extends ConsumerState<GalleryJustifiedGrid> {
  JustifiedLayout? _layout;
  ImagePagedList? _listening;
  int _generation = -1;
  SliverConstraints? _constraints;

  /// The rows sliver of the last layout, and the layout and width it was
  /// made for. The sliver layout builder runs on every scrolled frame
  /// (the scroll offset is part of its constraints); handing back the same
  /// widget then keeps every built row as it is (O-F16/O-F17: a new list
  /// each frame rebuilt every built row, 127 → 313 widget builds per
  /// frame on a phone).
  Widget? _rows;
  JustifiedLayout? _rowsLayout;
  double? _rowsWidth;
  int _rowsCount = -1;

  /// Bumped when a page of sizes arrives and the layout was broken again;
  /// the rows sliver is then made anew for the changed layout. The loader
  /// the last sliver's rows were built with is remembered too.
  int _layoutRevision = 0;
  int _rowsRevision = -1;
  SessionImageLoader? _rowsLoader;

  /// Built rows by index, kept while the layout and their images are the
  /// same. A new rows sliver (a page of sizes, a count change) hands back
  /// the old widget for every unchanged row, so only the rows a page
  /// actually changes are rebuilt (O-F17: a page arriving mid-scroll used
  /// to rebuild every built row, 817 widgets in one frame).
  final Map<int, _CachedRow> _rowCache = <int, _CachedRow>{};

  /// The rows sliver, for the position counter (D52.10).
  final GlobalKey _rowsKey = GlobalKey();

  /// Downloads of the built cells' thumbnails (R64).
  final _ThumbFetches _fetches = _ThumbFetches();

  /// Last image of [row] (the counter counts images, not rows).
  int _lastOfRow(int row) {
    final JustifiedLayout? l = _layout;
    if (l == null || row >= l.rowCount) return row;
    return l.rowStart(row) + l.rowLength(row) - 1;
  }

  @override
  void dispose() {
    _listening?.removePageListener(_onPage);
    super.dispose();
  }

  void _onPage(int start, List<ImageCard> items) {
    final JustifiedLayout? l = _layout;
    if (l == null) return;
    l.setCount(widget.images.length);
    l.setAspects(start, <(num, num)>[
      for (final ImageCard c in items)
        (c.primaryFile?.width ?? 0, c.primaryFile?.height ?? 0),
    ]);
    _layoutRevision++;
    // A page listener's replay (addPageListener) runs inside the sliver
    // builder's layout pass, where setState is not allowed.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  /// Reads the page after the last image the build area can show, so its
  /// sizes usually arrive before its cells are built: placeholders then
  /// do not turn into cards inside rows that are already built (each such
  /// page arrival rebuilds the rows it changes, and prefetching keeps
  /// that off the steady scroll).
  void _prefetch(JustifiedLayout l, SliverConstraints c) {
    if (l.rowCount == 0) return;
    final int row = l.rowAt(c.scrollOffset + c.remainingCacheExtent);
    final int last = l.rowStart(row) + l.rowLength(row) - 1;
    widget.images.ensure(last + widget.images.list.perPage);
  }

  JustifiedLayout _layoutFor(double width, double target) {
    final ImagePagedList images = widget.images;
    JustifiedLayout? l = _layout;
    final bool fresh =
        l == null ||
        !identical(images, _listening) ||
        images.generation != _generation;
    if (fresh) {
      _listening?.removePageListener(_onPage);
      l = JustifiedLayout(
        width: width,
        targetHeight: target,
        gap: StashTokens.justifiedGap,
        minAspect: StashTokens.justifiedMinAspect,
        maxAspect: StashTokens.justifiedMaxAspect,
      )..setCount(images.length);
      _layout = l;
      _listening = images;
      _generation = images.generation;
      images.addPageListener(_onPage);
      return l;
    }
    if (l.width != width || l.targetHeight != target) {
      _keepAnchor(l);
      l = l.resized(width: width, targetHeight: target);
      _layout = l;
    }
    l.setCount(images.length);
    return l;
  }

  /// Before a relayout: remember the image at the top of the viewport and
  /// how far into its row the top was; after it, scroll so the same image
  /// sits there again.
  void _keepAnchor(JustifiedLayout old) {
    final SliverConstraints? c = _constraints;
    if (c == null || c.scrollOffset <= 0 || old.rowCount == 0) return;
    final int row = old.rowAt(c.scrollOffset);
    final int image = old.rowStart(row);
    final double step = old.rowHeight(row) + old.gap;
    final double into = step <= 0
        ? 0
        : ((c.scrollOffset - old.rowTop(row)) / step).clamp(0.0, 1.0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final JustifiedLayout? l = _layout;
      final SliverConstraints? now = _constraints;
      if (!mounted || l == null || now == null || l.rowCount == 0) return;
      final ScrollPosition pos = Scrollable.of(context).position;
      final int r = l.rowOf(image);
      final double want =
          now.precedingScrollExtent +
          l.rowTop(r) +
          into * (l.rowHeight(r) + l.gap);
      pos.jumpTo(want.clamp(pos.minScrollExtent, pos.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) {
    final SessionImageLoader? loader = ref.watch(sessionImageLoaderProvider);
    final double target = justifiedTargetHeight(MediaQuery.sizeOf(context));
    PositionCounter.maybeOf(context)?.track(_rowsKey, lastIndexOf: _lastOfRow);
    return SliverLayoutBuilder(
      builder: (BuildContext context, SliverConstraints c) {
        final double width = c.crossAxisExtent;
        if (width <= 0) return const SliverToBoxAdapter();
        // The anchor is read from the last layout's constraints.
        final JustifiedLayout l = _layoutFor(width, target);
        _constraints = c;
        _prefetch(l, c);
        final Widget? kept = _rows;
        if (kept != null &&
            identical(l, _rowsLayout) &&
            width == _rowsWidth &&
            l.rowCount == _rowsCount &&
            _layoutRevision == _rowsRevision &&
            identical(loader, _rowsLoader)) {
          return kept;
        }
        if (!identical(loader, _rowsLoader)) _rowCache.clear();
        _rowsLayout = l;
        _rowsWidth = width;
        _rowsCount = l.rowCount;
        _rowsRevision = _layoutRevision;
        _rowsLoader = loader;
        return _rows = KeyedSubtree(
          key: _rowsKey,
          child: SliverVariedExtentList.builder(
            key: const ValueKey<String>('gallery-images-grid'),
            itemCount: l.rowCount,
            itemExtentBuilder: (int row, SliverLayoutDimensions _) =>
                row < l.rowCount ? l.rowHeight(row) + l.gap : null,
            itemBuilder: (BuildContext context, int row) =>
                _rowCached(context, l, row, loader),
          ),
        );
      },
    );
  }

  /// The row at [row], reusing the widget built before when its geometry
  /// and its cells did not change, so a rows sliver made anew (a page of
  /// sizes, a count change) rebuilds only the rows the page changed.
  Widget _rowCached(
    BuildContext context,
    JustifiedLayout l,
    int row,
    SessionImageLoader? loader,
  ) {
    final String signature = _rowSignature(l, row);
    final _CachedRow? cached = _rowCache[row];
    if (cached != null && cached.signature == signature) {
      return cached.widget;
    }
    final Widget widget = _row(context, l, row, loader);
    if (_rowCache.length >= 512) {
      _rowCache.removeWhere((int r, _) => (r - row).abs() > 128);
      if (_rowCache.length >= 512) _rowCache.clear();
    }
    _rowCache[row] = _CachedRow(signature, widget);
    return widget;
  }

  /// What [row]'s widget is made of: the row index, its height and every
  /// cell's shape, card and thumbnail. The same signature means the same
  /// widget.
  String _rowSignature(JustifiedLayout l, int row) {
    final int start = l.rowStart(row);
    final int n = l.rowLength(row);
    final StringBuffer b = StringBuffer()
      ..write(row)
      ..write(':')
      ..write(l.rowHeight(row).toStringAsFixed(3))
      ..write(':')
      ..write(n);
    for (int k = 0; k < n; k++) {
      final int i = start + k;
      b
        ..write('|')
        ..write(l.aspectAt(i).toStringAsFixed(4));
      final ImageCard? c = widget.images.itemAt(i);
      if (c == null) {
        b.write(widget.images.isFailedAt(i) ? '#f' : '#p');
      } else {
        b
          ..write('#')
          ..write(c.id)
          ..write('~')
          ..write(c.displayTitle)
          ..write('~')
          ..write(c.thumbnailUrl ?? '');
      }
    }
    return b.toString();
  }

  Widget _row(
    BuildContext context,
    JustifiedLayout l,
    int row,
    SessionImageLoader? loader,
  ) {
    final List<double> widths = l.rowWidths(row);
    final int start = l.rowStart(row);
    return Padding(
      key: ValueKey<String>('gallery-row-$row'),
      padding: EdgeInsets.only(bottom: l.gap),
      child: SizedBox(
        height: l.rowHeight(row),
        child: Row(
          children: <Widget>[
            for (int k = 0; k < widths.length; k++) ...<Widget>[
              if (k > 0) SizedBox(width: l.gap),
              SizedBox(
                width: widths[k],
                child: _cell(context, start + k, loader),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, int i, SessionImageLoader? loader) {
    final ImagePagedList images = widget.images;
    final ImageCard? card = images.itemAt(i);
    if (card == null) {
      return KeyedSubtree(
        key: ValueKey<String>('gallery-cell-$i'),
        child: images.isFailedAt(i)
            ? Center(
                child: StashIconButton(
                  icon: Icons.refresh_rounded,
                  semanticLabel: AppLocalizations.of(context).browseRetry,
                  onPressed: () => images.retry(i),
                ),
              )
            : const MediaPlaceholder(),
      );
    }
    final GalleryActions a = widget.actions;
    final void Function(int, ImageCard)? menu = a.imageMenu;
    return StashPressable(
      key: ValueKey<String>('gallery-image-${card.id}'),
      onTap: () => a.openImage(i, card),
      onLongPress: menu == null ? null : () => menu(i, card),
      semanticLabel: BrowseItem.fromImage(card).title,
      pressScale: StashTokens.pressScaleCard,
      borderRadius: BorderRadius.zero,
      minTarget: Size.zero,
      child: _GridThumb(
        key: ValueKey<String?>(card.thumbnailUrl),
        loader: loader,
        url: card.thumbnailUrl,
        seed: card.id,
        fetches: _fetches,
      ),
    );
  }
}

/// One built row kept for reuse while its geometry and cells are the same
/// ([_GalleryJustifiedGridState._rowCached]).
class _CachedRow {
  const _CachedRow(this.signature, this.widget);

  final String signature;
  final Widget widget;
}

/// The thumbnail of one grid cell. Its download carries the cancel token
/// its URL shares with every built cell of that URL ([_ThumbFetches]).
class _GridThumb extends StatefulWidget {
  const _GridThumb({
    super.key,
    required this.loader,
    required this.url,
    required this.seed,
    required this.fetches,
  });

  final SessionImageLoader? loader;
  final String? url;
  final String seed;
  final _ThumbFetches fetches;

  @override
  State<_GridThumb> createState() => _GridThumbState();
}

class _GridThumbState extends State<_GridThumb> {
  late final String? _url = widget.url;
  late final ImageFetchCancel? _cancel = _url == null
      ? null
      : widget.fetches.acquire(_url);

  /// The decode this cell gave up on before it painted.
  ImageProvider<Object>? _abandoned;

  @override
  void dispose() {
    final String? url = _url;
    if (url != null) widget.fetches.release(url, _abandoned);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaImage(
    placeholderSeed: widget.seed,
    image: widget.loader?.provider(_url, cancel: _cancel),
    onAbandon: (ImageProvider<Object> p) => _abandoned = p,
  );
}

/// The built grid cells' thumbnail downloads, one cancel token per URL
/// with a count of the cells that want it (R64).
///
/// A cell takes the URL's token when it is built and gives it back when
/// it is disposed (scrolled out of the cache area). When the last cell of
/// a URL gives it back, the token is cancelled: a download still queued
/// or running stops (the loader aborts it once no other caller waits for
/// it, e.g. the viewer's copy of the same file), and each decode a cell
/// abandoned before it painted is dropped from Flutter's image cache while
/// still pending, so a cell built again later loads it anew instead of
/// finding a cancelled load. A finished decode stays cached. O(1) per
/// cell; memory O(built cells).
class _ThumbFetches {
  final Map<String, _ThumbWant> _wants = <String, _ThumbWant>{};

  ImageFetchCancel acquire(String url) => (_wants[url] ??= _ThumbWant()).take();

  void release(String url, ImageProvider<Object>? abandoned) {
    final _ThumbWant? w = _wants[url];
    if (w == null) return;
    if (abandoned != null) w.abandoned.add(abandoned);
    if (--w.count > 0) return;
    _wants.remove(url);
    w.cancel.cancel();
    for (final ImageProvider<Object> p in w.abandoned) {
      _evictPending(p);
    }
  }

  static void _evictPending(ImageProvider<Object> p) {
    final ImageCache cache = PaintingBinding.instance.imageCache;
    // A session image's key is known at once (a synchronous future).
    p.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
      if (cache.statusForKey(key).pending) cache.evict(key);
    }, onError: (Object _) {});
  }
}

class _ThumbWant {
  final ImageFetchCancel cancel = ImageFetchCancel();
  final List<ImageProvider<Object>> abandoned = <ImageProvider<Object>>[];
  int count = 0;

  ImageFetchCancel take() {
    count++;
    return cancel;
  }
}
