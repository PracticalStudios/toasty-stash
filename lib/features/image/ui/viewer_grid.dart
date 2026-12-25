/// Grid mode of the image viewer (D99; the Feed's old theater, O-F26):
/// the gallery's photos in pages that fill the screen by the theater's
/// coverage-scored layout, under the theater bar (close, title,
/// "page n / N", Options), with side chevrons from 600 dp.
///
/// * Pages move sideways with the viewer's paging physics (D99.4b A);
///   buttons, chevrons and keys slide on the sheet curve, instant under
///   reduced motion.
/// * A tap on a photo opens it in single mode (the viewer grows it out of
///   its cell, [onOpen]); a pinch out on a photo does the same with the
///   photo following the fingers ([onPinch]). A pinch in does nothing
///   (the old grid magnifier is gone, D99.4a A).
/// * A swipe down follows the finger (the grid shrinks, the ground thins)
///   and, let go past [dragClose] or flung, closes the viewer into the
///   Feed post it came from ([onClose]); short, it springs back (D99.2 A).
/// * A tap on the empty dark space closes it too (O-F26.1); a tap on a
///   photo, or where a loading page's photos will be, never does.
///
/// The photos come from the viewer's paged list ([itemAt]); a page whose
/// photos are not all in memory shows a spinner until they arrive.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/media/media_decode_memory.dart';
import '../../../ui/ui.dart';
import '../../feed/ui/feed_media_controls.dart' show feedMediaShadow;
import 'viewer_grid_cell.dart';

part 'viewer_grid_parts.dart';

/// A pinch out on a grid photo, as it moves (D99.4a A).
class ViewerGridPinch {
  const ViewerGridPinch({
    required this.index,
    required this.cell,
    required this.scale,
    required this.shift,
  });

  /// The photo (list position) and its cell (viewer coordinates).
  final int index;
  final Rect cell;

  /// Finger spread since the pinch started (1 = none) and the fingers'
  /// movement.
  final double scale;
  final Offset shift;
}

class ViewerGrid extends StatefulWidget {
  const ViewerGrid({
    super.key,
    required this.geometry,
    required this.initialPage,
    required this.size,
    required this.total,
    required this.itemAt,
    required this.title,
    required this.fullRes,
    required this.loader,
    required this.onOpen,
    required this.onPageChanged,
    required this.onClose,
    required this.onOptions,
    required this.onPinch,
    required this.onPinchEnd,
    this.failedAt,
    this.offlineAt,
    this.onRetry,
    this.serverBack = 0,
    this.reads,
    this.readsAt,
    this.hidden,
    this.enabled = true,
  });

  final ViewerGridGeometry geometry;
  final int initialPage;

  /// Photos per page.
  final int size;

  /// Photos in the list.
  final int total;
  final ImageCard? Function(int index) itemAt;
  final bool Function(int index)? failedAt;

  /// Whether the failed read of the page holding this position could not
  /// reach the server: that page waits for [serverBack], not a timer (R6).
  final bool Function(int index)? offlineAt;

  /// A failed page is read again: called with the grid page's first
  /// position. The caller reads again every failed read of the positions
  /// [i, i + [size]) (`ImagePagedList.retryFailedIn`): a grid page can
  /// span two list pages, and the failed one need not hold its first photo.
  final ValueChanged<int>? onRetry;

  /// Bumped each time the server answers again: failed pages are read
  /// again at once.
  final int serverBack;

  /// The list's successful reads; a change starts a failed page's backoff
  /// over. Ignored when [readsAt] is given.
  final int? reads;

  /// Successful reads of the list page holding a position (since it
  /// failed); a grid page's backoff starts over only when a read of one
  /// of its own list pages succeeded, never on a read its retry did not
  /// ask for (review media-rework-step3-r2 P1-1).
  final int Function(int index)? readsAt;
  final String title;
  final bool fullRes;
  final SessionImageLoader? loader;

  /// The photo at this list position is drawn by the viewer's move
  /// between the modes, so its cell stays empty.
  final int? hidden;

  /// False while a move between the modes runs (no taps, no swipes).
  final bool enabled;

  final void Function(int index, Rect cell) onOpen;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onClose;
  final VoidCallback onOptions;
  final ValueChanged<ViewerGridPinch> onPinch;

  /// The pinch ended; [velocity] is the fingers' spread speed.
  final ValueChanged<double> onPinchEnd;

  /// A swipe down this far (dp) closes the grid when let go (D99.2 A).
  static const double dragClose = 80;

  /// A downward fling this fast closes it from any distance (dp/s).
  static const double flingClose = 700;

  /// At full pull the ground is down to this opacity.
  static const double groundAtPull = 0.35;

  @override
  State<ViewerGrid> createState() => ViewerGridState();
}

class ViewerGridState extends State<ViewerGrid>
    with SingleTickerProviderStateMixin {
  late PageController _pager = PageController(
    initialPage: _clampPage(widget.initialPage),
  );
  final List<PageController> _retired = <PageController>[];
  late int _page = _clampPage(widget.initialPage);
  int _pagerSize = 0;

  /// The pages moved since the grid was built (a swipe, a chevron, a key).
  /// Until then a longer list (the placeholder count replaced by the real
  /// one, after a restore) puts the grid back on [ViewerGrid.initialPage].
  bool _moved = false;

  /// A pinch out has grown its photo past the cell (D99 r1 P3-1: a pinch
  /// in never lifts it).
  bool _pinchGrew = false;

  /// Fingers down on the stage (two or more lock the paging).
  int _pointers = 0;

  // A gesture on the stage: one finger down = a pull down, two = a pinch.
  Offset _startFocal = Offset.zero;
  bool _pinching = false;
  int? _pinchIndex;
  Rect? _pinchCell;
  bool _dragging = false;

  /// The swipe-down pull (dp), animated back when let go short.
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  );
  bool _closing = false;

  /// Neighbor pages' thumbnail warm-ups (read-ahead tickets, media rework
  /// R2), released on the next move; [_warmGen] stops the layout warm-up
  /// of an older move.
  List<ImageFetchTicket> _warm = <ImageFetchTicket>[];
  int _warmGen = 0;

  void _releaseWarm() {
    for (final ImageFetchTicket t in _warm) {
      t.release();
    }
    _warm = <ImageFetchTicket>[];
    _held.releaseWhere((_) => true);
  }

  /// The page just left keeps its thumbnail downloads (step-3 finding 2).
  final GridPageHold _held = GridPageHold();

  void _holdLeft(int left) {
    final SessionImageLoader? loader = widget.loader;
    if (loader != null && (left - _page).abs() == 1) {
      final int start = left * widget.size;
      final int end = math.min(widget.total, start + widget.size);
      // The page was on screen, so its cards are usually in memory. After a
      // delete the list may have dropped it; itemAt then schedules one read,
      // which is harmless (de-duplicated, and the neighbor the warm-up
      // wants anyway).
      _held.hold(loader, left, <String?>[
        for (int i = start; i < end; i++) widget.itemAt(i)?.thumbnailUrl,
      ]);
    }
    _held.releaseWhere((int page) => (page - _page).abs() != 1);
  }

  Timer? _warmTimer;

  int get _pages => widget.size <= 0
      ? 1
      : math.max(1, (widget.total + widget.size - 1) ~/ widget.size);

  int _clampPage(int p) => p.clamp(0, math.max(0, _pagesFor(widget) - 1));

  static int _pagesFor(ViewerGrid w) =>
      w.size <= 0 ? 1 : math.max(1, (w.total + w.size - 1) ~/ w.size);

  /// The page on screen.
  int get page => _page;

  @override
  void initState() {
    super.initState();
    _pagerSize = widget.size;
    _scheduleWarm();
  }

  @override
  void didUpdateWidget(ViewerGrid oldWidget) {
    final ViewerGrid old = oldWidget;
    super.didUpdateWidget(old);
    if (old.size != widget.size) {
      // A new grid size: the page holding this page's first photo, in a
      // new pager (the old one keeps its fading copy).
      final int first = _page * old.size;
      _page = _clampPage(widget.size <= 0 ? 0 : first ~/ widget.size);
      _retired.removeWhere((PageController c) {
        if (c.hasClients) return false;
        c.dispose();
        return true;
      });
      _retired.add(_pager);
      _pager = PageController(initialPage: _page);
      _pagerSize = widget.size;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPageChanged(_page);
      });
      _scheduleWarm();
    } else if (old.total != widget.total) {
      // D99 r1 P2-1: the list arrived (or changed length). Not moved yet:
      // the page asked for (restored after process death) now exists.
      final int want = _clampPage(_moved ? _page : widget.initialPage);
      if (want != _page) {
        _page = want;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pager.hasClients) _pager.jumpToPage(want);
        });
        _scheduleWarm();
      }
    }
  }

  @override
  void dispose() {
    _warmTimer?.cancel();
    _releaseWarm();
    _drag.dispose();
    _pager.dispose();
    for (final PageController p in _retired) {
      p.dispose();
    }
    super.dispose();
  }

  /// Moves [delta] pages (buttons, chevrons, keys): a 240 ms slide on the
  /// sheet curve (D99 r1 P3-5, the page's timing; D91: 400 ms is slow),
  /// instant under reduced motion. False at either end.
  bool go(int delta) {
    final int target = _page + delta;
    if (target < 0 || target >= _pages || !_pager.hasClients) return false;
    _moved = true;
    if (StashMotion.reduced(context)) {
      _pager.jumpToPage(target);
    } else {
      unawaited(
        _pager.animateToPage(
          target,
          duration: StashTokens.durState,
          curve: StashTokens.easeSheet,
        ),
      );
    }
    return true;
  }

  void _onPageChanged(int p) {
    if (p == _page) return;
    _moved = true;
    final int left = _page;
    setState(() => _page = p);
    widget.onPageChanged(p);
    _holdLeft(left);
    _scheduleWarm();
  }

  List<ImageCard>? _cardsOf(int page) {
    final int start = page * widget.size;
    final int end = math.min(widget.total, start + widget.size);
    if (start >= end) return null;
    final List<ImageCard> out = <ImageCard>[];
    for (int i = start; i < end; i++) {
      final ImageCard? c = widget.itemAt(i);
      if (c == null) return null;
      out.add(c);
    }
    return out;
  }

  /// Bandwidth (D84.12): the settled page's thumbnails go first; the
  /// neighbor pages' thumbnails are fetched to disk 150 ms after a move,
  /// in the background, and a newer move cancels them. O(page) requests.
  void _scheduleWarm() {
    final SessionImageLoader? loader = widget.loader;
    if (loader == null) return;
    final List<ImageCard>? here = _cardsOf(_page);
    // The settled page's cells claim their thumbnails at foreground (their
    // display wants raise them ahead of any warm-up, R2).
    _warmTimer?.cancel();
    final int gen = ++_warmGen;
    _warmTimer = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      final List<ImageFetchTicket> previous = _warm;
      final List<ImageFetchTicket> warmth = _warm = <ImageFetchTicket>[];
      final List<List<ImageCard>> pages = <List<ImageCard>>[];
      for (final int p in <int>[_page + 1, _page - 1]) {
        if (p < 0 || p >= _pages) continue;
        // Asks the list for the page's photos when they are not in memory.
        final List<ImageCard>? cards = _cardsOf(p);
        if (cards == null) continue;
        warmth.addAll(warmGridThumbs(loader, cards));
        pages.add(cards);
      }
      // Released after the new ones, so what both moves want goes on.
      for (final ImageFetchTicket t in previous) {
        t.release();
      }
      _held.releaseWhere((_) => true);
      _warmLayouts(<List<ImageCard>>[?here, ...pages], gen);
    });
  }

  /// D99 r1 P3-7 / ux-motion r1 P1-1: lays the neighbor pages out (and
  /// this page and the neighbors for the other orientation, so a rotation
  /// finds them cached), one layout per timer turn so no single frame
  /// pays for more than one (~1-2 ms on the host at the capped search).
  /// A newer move (a newer [gen]) stops it. O(pages × 2) layouts.
  void _warmLayouts(List<List<ImageCard>> pages, int gen) {
    final ViewerGridGeometry g = widget.geometry;
    final List<(ViewerGridGeometry, List<ImageCard>)> todo =
        <(ViewerGridGeometry, List<ImageCard>)>[
          for (final List<ImageCard> c in pages.skip(1)) (g, c),
          for (final List<ImageCard> c in pages) (g.rotated, c),
        ];
    void next() {
      while (todo.isNotEmpty) {
        if (!mounted || gen != _warmGen) return;
        final (ViewerGridGeometry at, List<ImageCard> cards) = todo.removeAt(0);
        if (at.hasLayout(cards)) continue;
        at.layoutOf(cards);
        _warmTimer = Timer(const Duration(milliseconds: 16), next);
        return;
      }
    }

    next();
  }

  // ------------------------------------------------------------ gestures

  void _scaleStart(ScaleStartDetails d) {
    _startFocal = d.focalPoint;
    _pinching = false;
    _pinchGrew = false;
    _dragging = false;
    _pinchIndex = null;
    _drag.stop();
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    if (!widget.enabled || _closing) return;
    if (d.pointerCount >= 2 && !_dragging) {
      if (!_pinching) {
        _pinching = true;
        final List<ImageCard>? cards = _cardsOf(_page);
        final int? slot = cards == null
            ? null
            : widget.geometry.slotAt(cards, _startFocal);
        if (slot != null) {
          _pinchIndex = _page * widget.size + slot;
          _pinchCell = widget.geometry.cellRect(cards!, slot);
        }
      }
      final int? i = _pinchIndex;
      final Rect? cell = _pinchCell;
      // Only a pinch OUT lifts the photo; a pinch in does nothing.
      if (d.scale > 1) _pinchGrew = true;
      if (i != null && cell != null && _pinchGrew) {
        widget.onPinch(
          ViewerGridPinch(
            index: i,
            cell: cell,
            scale: math.max(1, d.scale),
            shift: d.focalPoint - _startFocal,
          ),
        );
      }
      return;
    }
    if (_pinching) return;
    final double dy = d.focalPoint.dy - _startFocal.dy;
    if (!_dragging && dy <= 0) return;
    _dragging = true;
    _drag.value = math.max(0, dy);
  }

  void _scaleEnd(ScaleEndDetails d) {
    if (_pinching) {
      _pinching = false;
      if (_pinchIndex != null && _pinchGrew) {
        widget.onPinchEnd(d.scaleVelocity);
      }
      _pinchGrew = false;
      _pinchIndex = null;
      return;
    }
    if (!_dragging) return;
    _dragging = false;
    final double v = d.velocity.pixelsPerSecond.dy;
    if (_drag.value >= ViewerGrid.dragClose || v >= ViewerGrid.flingClose) {
      // The pull stays as it is while the route shrinks into the post.
      _closing = true;
      widget.onClose();
      return;
    }
    if (StashMotion.reduced(context)) {
      _drag.value = 0;
    } else {
      unawaited(
        _drag.animateTo(
          0,
          duration: StashTokens.durState,
          curve: StashTokens.easeSheet,
        ),
      );
    }
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ViewerGridGeometry g = widget.geometry;
    final Rect stage = g.stage;
    Widget chevron(String key, IconData icon, String label, int delta) =>
        SizedBox(
          width: ViewerGridGeometry.chevronWidth,
          child: Center(
            child: StashIconButton(
              key: ValueKey<String>(key),
              icon: icon,
              semanticLabel: label,
              onPressed:
                  widget.enabled && _page + delta >= 0 && _page + delta < _pages
                  ? () => go(delta)
                  : null,
            ),
          ),
        );
    final Widget bar = _GridBar(
      key: const ValueKey<String>('feed-theater-chrome'),
      title: widget.title,
      closeLabel: l.imageGridClose,
      onClose: widget.onClose,
      trailing: <Widget>[
        Semantics(
          label: l.imageGridPageSemantic(_page + 1, _pages),
          excludeSemantics: true,
          child: Text(
            l.feedTheaterPage(_page + 1, _pages),
            key: const ValueKey<String>('feed-theater-counter'),
            style: TextStyle(
              color: p.mediaInk.withValues(
                alpha: StashTokens.mediaLabelOpacity,
              ),
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
        StashIconButton(
          key: const ValueKey<String>('feed-theater-options'),
          icon: Icons.tune_rounded,
          semanticLabel: l.imageGridOptions,
          onPressed: widget.onOptions,
        ),
      ],
    );
    final Widget pages = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _pointers++;
        if (_pointers == 2) setState(() {});
      },
      onPointerUp: (_) => _pointerGone(),
      onPointerCancel: (_) => _pointerGone(),
      child: GestureDetector(
        key: const ValueKey<String>('feed-theater-stage'),
        behavior: HitTestBehavior.translucent,
        onScaleStart: _scaleStart,
        onScaleUpdate: _scaleUpdate,
        onScaleEnd: _scaleEnd,
        child: AnimatedSwitcher(
          key: const ValueKey<String>('feed-theater-grid'),
          duration: StashMotion.of(context, StashTokens.durState),
          switchInCurve: StashTokens.easeSheet,
          switchOutCurve: StashTokens.easeOut,
          child: PageView.builder(
            key: ValueKey<String>('feed-theater-pager-$_pagerSize'),
            controller: _pager,
            physics: _pointers >= 2 || !widget.enabled
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: _pages,
            onPageChanged: _onPageChanged,
            itemBuilder: (BuildContext context, int page) => _GridPage(
              key: ValueKey<String>('page-${page * widget.size}'),
              retryKey: this,
              retrySlot: (widget.size, page),
              cards: _cardsOf(page),
              failed: _pageFailed(page),
              timed: !_pageOffline(page),
              serverBack: widget.serverBack,
              reads: _pageReads(page),
              onRetry: () => widget.onRetry?.call(page * widget.size),
              geometry: g,
              first: page * widget.size,
              fullRes: widget.fullRes,
              loader: widget.loader,
              hidden: widget.hidden,
              onOpen: _openCell,
            ),
          ),
        ),
      ),
    );
    final Size window = g.window;
    return AnimatedBuilder(
      animation: _drag,
      builder: (BuildContext context, Widget? child) {
        final double dy = _drag.value;
        final double pull = (dy / (window.height * 0.3)).clamp(0.0, 1.0);
        final double k =
            1 - math.min(0.4, dy / math.max(1, window.height) * 0.6);
        return Stack(
          key: const ValueKey<String>('viewer-grid'),
          fit: StackFit.expand,
          children: <Widget>[
            Opacity(
              opacity: 1 - (1 - ViewerGrid.groundAtPull) * pull,
              child: const _GridGround(),
            ),
            Transform(
              transform: Matrix4.identity()
                ..translateByDouble(0, dy * 0.65, 0, 1)
                ..translateByDouble(window.width / 2, window.height / 2, 0, 1)
                ..scaleByDouble(k, k, 1, 1)
                ..translateByDouble(
                  -window.width / 2,
                  -window.height / 2,
                  0,
                  1,
                ),
              child: child,
            ),
          ],
        );
      },
      child: GestureDetector(
        // The empty dark space closes the grid (O-F26.1); the bar's buttons
        // and the photos keep their own taps.
        key: const ValueKey<String>('feed-theater-backdrop'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: widget.enabled ? _backdropTap : null,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: g.safe.left,
              right: g.safe.right,
              top: g.safe.top,
              height: ViewerGridGeometry.barHeight,
              child: bar,
            ),
            if (g.chevrons) ...<Widget>[
              // Previous at the reading start, next at its end (RTL too).
              PositionedDirectional(
                start: g.rtl ? g.safe.right : g.safe.left,
                top: stage.top,
                bottom: window.height - stage.bottom,
                child: chevron(
                  'feed-theater-prev',
                  Icons.chevron_left_rounded,
                  l.feedTheaterPrevious,
                  -1,
                ),
              ),
              PositionedDirectional(
                end: g.rtl ? g.safe.left : g.safe.right,
                top: stage.top,
                bottom: window.height - stage.bottom,
                child: chevron(
                  'feed-theater-next',
                  Icons.chevron_right_rounded,
                  l.feedTheaterNext,
                  1,
                ),
              ),
            ],
            Positioned.fromRect(rect: stage, child: pages),
          ],
        ),
      ),
    );
  }

  /// A cell's tap. Every cell is always armed and the move gate is read
  /// when the tap lands, never when the page was built: a page the
  /// [PageView] kept from an earlier build can never hand a photo's tap to
  /// the dismiss tap behind it (owner bug 2026-10-01: after a pinch to the
  /// grid and a page turn, every photo tap closed the viewer).
  void _openCell(int index, Rect cell) {
    if (widget.enabled) widget.onOpen(index, cell);
  }

  /// A tap that reached the dark ground behind the cells. Only the empty
  /// space closes the grid (O-F26.1):
  /// * on a photo of the settled page it opens that photo (the cell missed
  ///   it, e.g. it was hidden for a move);
  /// * on the stage of a page still loading, or while the pages slide, it
  ///   does nothing: a photo is (about to be) drawn there; on a page whose
  ///   read failed it reads that page again at once (the manual "retry
  ///   now", R6: the grid's swipe down closes it, so no pull-to-refresh).
  void _backdropTap(TapUpDetails d) {
    if (!widget.enabled || _closing) return;
    final Offset at = d.localPosition;
    final ViewerGridGeometry g = widget.geometry;
    if (g.stage.contains(at)) {
      final double? shown = _pager.hasClients ? _pager.page : null;
      if (shown == null || (shown - _page).abs() > 0.01) return;
      final List<ImageCard>? cards = _cardsOf(_page);
      if (cards == null) {
        if (_pageFailed(_page)) widget.onRetry?.call(_page * widget.size);
        return;
      }
      final int? slot = g.slotAt(cards, at);
      if (slot != null) {
        final Rect? cell = g.cellRect(cards, slot);
        if (cell != null) widget.onOpen(_page * widget.size + slot, cell);
        return;
      }
    }
    widget.onClose();
  }

  /// A failed position of [page] could not reach the server.
  bool _pageOffline(int page) {
    final bool Function(int)? f = widget.offlineAt;
    if (f == null) return false;
    final int start = page * widget.size;
    final int end = math.min(widget.total, start + widget.size);
    for (int i = start; i < end; i++) {
      if (f(i)) return true;
    }
    return false;
  }

  /// Successful reads of [page]'s list pages ([ViewerGrid.readsAt]; a sum
  /// that grows when any of them grows), or the list's [ViewerGrid.reads].
  /// O(grid page size).
  int? _pageReads(int page) {
    final int Function(int)? f = widget.readsAt;
    if (f == null) return widget.reads;
    final int start = page * widget.size;
    final int end = math.min(widget.total, start + widget.size);
    int n = 0;
    for (int i = start; i < end; i++) {
      n += f(i);
    }
    return n;
  }

  bool _pageFailed(int page) {
    final bool Function(int)? f = widget.failedAt;
    if (f == null) return false;
    final int start = page * widget.size;
    final int end = math.min(widget.total, start + widget.size);
    for (int i = start; i < end; i++) {
      if (f(i)) return true;
    }
    return false;
  }

  void _pointerGone() {
    if (_pointers == 0) return;
    _pointers--;
    if (_pointers == 1) setState(() {});
  }
}
