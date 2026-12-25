/// The viewer grid's geometry and its cell pictures (D99; moved from the
/// Feed theater, R64/D82.2 loading unchanged).
///
/// * [ViewerGridGeometry]: where a grid page sits on screen — under the
///   48 dp theater bar, between the side chevrons from 600 dp, each page's
///   frame ([theaterAlbumLayout], 90 % of the window height at most)
///   centered in the stage. The shared-element moves between the modes
///   read cell rects from here, so a photo lands exactly on its cell.
/// * [ViewerGridImage]: a cell's thumbnail decoded at the cell's size, and
///   with "Full resolution" the original decoded at cell × device pixels
///   swapped in over it once it paints.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../ui/ui.dart';
import '../../feed/domain/feed_album_layout.dart';

/// Where the grid's pages are drawn in a window of [window] with [safe]
/// insets. All rects are in the viewer's (full-window) coordinates.
class ViewerGridGeometry {
  ViewerGridGeometry(this.window, this.safe, {this.rtl = false});

  final Size window;
  final EdgeInsets safe;

  /// Right-to-left: each page's layout is mirrored (D99 r1 P3-8), so the
  /// first photo sits at the reading start, as the pages turn.
  final bool rtl;

  /// The theater bar's height.
  static const double barHeight = StashTokens.minTouchTarget;

  /// Side chevrons show from this window width; phones page by swiping.
  static const double chevronsFromWidth = 600;
  static const double chevronWidth = StashTokens.minTouchTarget;

  bool get chevrons => window.width >= chevronsFromWidth;

  /// The pages' area: under the bar, between the chevrons.
  Rect get stage {
    final double side = chevrons ? chevronWidth : 0;
    return Rect.fromLTRB(
      safe.left + side,
      safe.top + barHeight,
      math.max(safe.left + side, window.width - safe.right - side),
      math.max(safe.top + barHeight, window.height - safe.bottom),
    );
  }

  int get frameWidth => math.max(1, stage.width.floor());

  int get maxHeight => math.max(
    1,
    math.min(stage.height.floor(), theaterMaxHeight(window.height)),
  );

  /// Layout of one page of [cards] (cached; capped at
  /// [feedCollageCandidateCap] scores, ux-motion r1 P1-1: 9 photos
  /// ~1.4 ms instead of ~5 ms, 12 ~2 ms instead of ~50 ms on the host).
  AlbumLayout layoutOf(List<ImageCard> cards) =>
      ViewerGridLayouts.of(cards, frameWidth, maxHeight);

  /// Whether [cards]' layout at this size is already cached.
  bool hasLayout(List<ImageCard> cards) =>
      ViewerGridLayouts.cached(cards, frameWidth, maxHeight);

  /// The same window turned a quarter (a best guess of its insets: the
  /// status bar stays on top, the bottom inset stays at the bottom), so
  /// the grid can lay a page out for a rotation before it happens (P1-1).
  ViewerGridGeometry get rotated => ViewerGridGeometry(
    Size(window.height, window.width),
    EdgeInsets.only(top: safe.top, bottom: safe.bottom),
    rtl: rtl,
  );

  /// Top of a page's frame whose layout is [total] high (centered).
  double frameTop(int total) => stage.top + (stage.height - total) / 2;

  /// Cell [slot] of a page of [cards], in viewer coordinates.
  Rect? cellRect(List<ImageCard> cards, int slot) {
    if (slot < 0 || slot >= cards.length) return null;
    final AlbumLayout l = layoutOf(cards);
    if (slot >= l.cells.length) return null;
    final AlbumCell c = l.cells[slot];
    final Rect r = Rect.fromLTWH(
      stage.left + c.x + l.offsetX,
      frameTop(l.total) + c.y,
      c.w.toDouble(),
      c.h.toDouble(),
    );
    if (!rtl) return r;
    return Rect.fromLTWH(
      stage.left + stage.right - r.right,
      r.top,
      r.width,
      r.height,
    );
  }

  /// The slot of a page of [cards] under [point] (viewer coordinates).
  int? slotAt(List<ImageCard> cards, Offset point) {
    for (int i = 0; i < cards.length; i++) {
      if (cellRect(cards, i)?.contains(point) ?? false) return i;
    }
    return null;
  }
}

/// A small cache of page layouts, by the page's photo sizes and the frame.
/// O(16) layouts kept.
abstract final class ViewerGridLayouts {
  static final Map<String, AlbumLayout> _cache = <String, AlbumLayout>{};
  static const int _max = 16;

  static String _key(List<ImageCard> cards, int width, int maxHeight) {
    final StringBuffer key = StringBuffer('$width|$maxHeight');
    for (final ImageCard c in cards) {
      key.write('|${c.primaryFile?.width ?? 1}x${c.primaryFile?.height ?? 1}');
    }
    return key.toString();
  }

  /// Whether a page's layout is cached (no layout runs).
  static bool cached(List<ImageCard> cards, int width, int maxHeight) =>
      _cache.containsKey(_key(cards, width, maxHeight));

  static AlbumLayout of(List<ImageCard> cards, int width, int maxHeight) {
    final String k = _key(cards, width, maxHeight);
    final AlbumLayout? hit = _cache.remove(k);
    if (hit != null) return _cache[k] = hit;
    final AlbumLayout l = theaterAlbumLayout(
      <AlbumImageSize>[
        for (final ImageCard c in cards)
          AlbumImageSize(c.primaryFile?.width ?? 1, c.primaryFile?.height ?? 1),
      ],
      width,
      maxHeight,
      candidateCap: feedCollageCandidateCap,
    );
    if (_cache.length >= _max) _cache.remove(_cache.keys.first);
    return _cache[k] = l;
  }
}

/// Background thumbnail fetches of [list] into the disk cache (the grid's
/// neighbor pages, R64/D82.2): read-ahead tickets (media rework R2) the
/// caller releases when it no longer wants them.
List<ImageFetchTicket> warmGridThumbs(
  SessionImageLoader loader,
  Iterable<ImageCard> list,
) {
  final List<ImageFetchTicket> out = <ImageFetchTicket>[];
  for (final ImageCard c in list) {
    final Uri? u = Uri.tryParse(c.thumbnailUrl ?? '');
    if (u == null || !u.hasScheme) continue;
    final ImageFetchTicket t = loader.fetchTicket(u);
    t.bytes.ignore();
    out.add(t);
  }
  return out;
}

/// Plain read-ahead wants on the thumbnails of a page the grid just left,
/// by page, taken at once on a move. A want starts no request of its own;
/// it only keeps a running download going, so a thumbnail still
/// downloading for a cell that scrolls away is not aborted and asked again
/// by the neighbor warm-up 150 ms later (media step 3, finding 2). The
/// warm-up's tickets replace them. O(page) wants.
class GridPageHold {
  final Map<int, List<ImageWant>> _held = <int, List<ImageWant>>{};

  /// Holds [thumbs] of [page] (once per page while held).
  void hold(SessionImageLoader loader, int page, Iterable<String?> thumbs) {
    if (_held.containsKey(page)) return;
    _held[page] = <ImageWant>[
      for (final String? t in thumbs)
        if (Uri.tryParse(t ?? '') case final Uri u when u.hasScheme)
          loader.want(
            u,
            priority: ImageFetchPriority.background,
            kind: WantKind.readAhead,
          ),
    ];
  }

  /// Lets go of the pages [which] picks.
  void releaseWhere(bool Function(int page) which) {
    _held.removeWhere((int page, List<ImageWant> wants) {
      if (!which(page)) return false;
      for (final ImageWant w in wants) {
        w.release();
      }
      return true;
    });
  }
}

/// One grid cell's picture (R64/D82.2): the thumbnail decoded at the
/// cell's size (reusing a decode of the same picture on hand, so the tile
/// paints on its first frame), and with full resolution the original
/// decoded at cell × device pixels — never at the file's size — drawn
/// over it once its first frame is ready (gapless).
class ViewerGridImage extends StatelessWidget {
  const ViewerGridImage({
    super.key,
    required this.thumb,
    required this.full,
    required this.size,
    this.thumbIsFull = false,
  });

  final ImageProvider<Object>? thumb;
  final ImageProvider<Object>? full;

  /// [thumb] is the full photo of a card with no thumbnail, whose
  /// window-size decode already painted: the cell draws that decode itself
  /// ([MediaImage.reusePainted]), holding it live while it shows it, so it
  /// stays the photo's painted decode for the next flight and nothing is
  /// fetched or decoded again at the cell's size (blip round 17).
  final bool thumbIsFull;

  /// The cell's display size in logical pixels.
  final Size size;

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object>? f = full;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        MediaImage(
          key: const ValueKey<String>('feed-theater-thumb'),
          image: thumb,
          reusePainted: thumbIsFull,
        ),
        if (f != null)
          // Media rework step 3: the full image is claimed by the cell
          // (StashPicture), kept off screen until it paints and never
          // replaced by a failure look (the thumbnail stays, D150).
          StashPicture(
            key: const ValueKey<String>('feed-theater-full'),
            image: MediaDecodeSize.forBox(
              size,
              MediaQuery.devicePixelRatioOf(context),
            ).apply(f),
            fit: BoxFit.cover,
            frameBuilder:
                (BuildContext c, Widget child, int? frame, bool sync) =>
                    AnimatedOpacity(
                      opacity: sync || frame != null ? 1 : 0,
                      duration: StashMotion.of(c, StashTokens.durImageFade),
                      curve: StashTokens.easeSheet,
                      child: child,
                    ),
          ),
      ],
    );
  }
}
