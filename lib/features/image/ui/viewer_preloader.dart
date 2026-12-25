import 'package:flutter/widgets.dart';

import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../ui/media/media_decode_memory.dart';
import '../state/image_paged_list.dart';
import 'viewer_image.dart';

/// Neighbor preloading of the viewer (fork: full images of the pages next
/// to the current one, thumbnails a little further), with a hard bound on
/// decoded images (R63):
///
/// * both neighbors (±1) are decoded ahead at display size, so a swipe
///   either way (forward, or back to the image just seen) shows the full
///   image on its first frame; at rest at most 3 full images are decoded:
///   the current one and its two neighbors;
/// * the thumbnails of ±1 are decoded ahead at the viewer's thumbnail size
///   (the page's base layer: at most 640 px, ≤ 1.6 MB each), so even a
///   neighbor whose full image is still downloading shows its picture at
///   once instead of an empty page;
/// * the file bytes of the full image two pages ahead in the direction of
///   travel and of the thumbnails at ±2 are fetched into the disk cache
///   (no decode) through read-ahead tickets that the next settle releases
///   when it no longer wants them (media rework R1/R2: read-ahead is a
///   low-priority want, never a canceller; a download stops only when
///   nothing else wants it, and the page on screen raises its own picture
///   ahead of every warm-up through its foreground display want);
/// * every other decode the preloader made is evicted from Flutter's image
///   cache on each settle, compared by image key, not by page index (M02):
///   after a rotation the old-size decode of the same page is a different
///   key and goes too, and a decode-ahead still downloading for a page no
///   longer kept is cancelled.
///
/// Per settle: O(K) key comparisons with K ≤ 6 tracked decodes, O(1)
/// requests (a steady flip asks the network for 2 new files: the full image
/// at +2 and the thumbnail at +2; the rest is on disk or decoded already).
/// Memory at rest: 3 display-size full decodes (a 1080×2400 phone: ≤ 3 ×
/// 10.4 MB; a 2560×1600 tablet: ≤ 3 × 16.4 MB) + 3 thumbnail decodes
/// (≤ 3 × 1.6 MB), plus bytes on disk.
///
/// [settle]'s `neighbors` flag (setting "Preload nearby images"): `true`
/// (Normal, the default) is every behaviour above; `false` (Off) keeps and
/// decodes only the current image, with no neighbor decode-ahead and no
/// downloads ahead, and cancels whatever a previous settle warmed.
class ViewerPreloader {
  /// Full-image decodes the preloader keeps, by image key.
  final Map<ImageProvider<Object>, _Held> _decoded =
      <ImageProvider<Object>, _Held>{};

  /// Thumbnail (base layer) decodes the preloader keeps, by image key.
  final Map<ImageProvider<Object>, _Held> _thumbs =
      <ImageProvider<Object>, _Held>{};

  /// Byte warm-ups of the latest settle.
  List<ImageFetchTicket> _warm = <ImageFetchTicket>[];

  /// Indexes whose full decode is kept (tests).
  Set<int> get decodedIndexes => <int>{
    for (final _Held h in _decoded.values) h.index,
  };

  /// Keys of the full decodes kept (tests).
  Set<ImageProvider<Object>> get decodedKeys => _decoded.keys.toSet();

  /// Indexes whose thumbnail decode is kept (tests).
  Set<int> get thumbnailIndexes => <int>{
    for (final _Held h in _thumbs.values) h.index,
  };

  /// Whether [decode] is a thumbnail or full decode this preloader keeps
  /// (by image key): the gallery line's scrub photo never evicts these
  /// from Flutter's image cache. O(1).
  bool keeps(ImageProvider<Object> decode) =>
      _thumbs.containsKey(decode) || _decoded.containsKey(decode);

  void settle({
    required BuildContext context,
    required ImagePagedList images,
    required int index,
    required int direction,
    required SessionImageLoader? loader,
    required Size box,
    bool neighbors = true,
  }) {
    if (loader == null) return;
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final int travel = direction < 0 ? -1 : 1;
    final List<ImageFetchTicket> warmth = <ImageFetchTicket>[];
    void warm(String? url) {
      if (!neighbors) return;
      final Uri? u = url == null ? null : Uri.tryParse(url);
      if (u == null || !(u.isScheme('http') || u.isScheme('https'))) return;
      final ImageFetchTicket t = loader.fetchTicket(u);
      t.bytes.ignore();
      warmth.add(t);
    }

    final ImageCard? cur = images.itemAt(index);

    final Map<ImageProvider<Object>, _Held> keep =
        <ImageProvider<Object>, _Held>{};
    final Map<ImageProvider<Object>, _Held> keepThumbs =
        <ImageProvider<Object>, _Held>{};

    // Keeps the decode of [url] for page [at]: the one already held, or
    // (when [ahead]) a new background decode-ahead. The page on screen
    // decodes its own ([ahead] false): only its key is held, with the
    // read-ahead want of a decode-ahead it took over.
    void hold(
      Map<ImageProvider<Object>, _Held> held,
      Map<ImageProvider<Object>, _Held> into,
      String? url,
      int at, {
      required bool ahead,
    }) {
      final ImageProvider<Object>? probe = viewerDecodeProvider(
        loader,
        url,
        box,
        dpr,
      );
      if (probe == null || into.containsKey(probe)) return;
      final _Held? was = held[probe];
      if (was != null || !ahead) {
        into[probe] = _Held(at, was?.want);
        return;
      }
      // A decode-ahead is a read-ahead want riding on its provider (R1):
      // its completer is owned by it, and releasing it never stops a
      // download the page on screen also wants.
      final ImageWant want = loader.want(
        Uri.parse(url!),
        priority: ImageFetchPriority.background,
        kind: WantKind.readAhead,
      );
      final ImageProvider<Object> decode = _withWant(
        viewerDecodeProvider(
          loader,
          url,
          box,
          dpr,
          priority: ImageFetchPriority.background,
        )!,
        want,
      );
      into[decode] = _Held(at, want);
      precacheImage(decode, context, onError: (Object _, StackTrace? _) {});
    }

    if (cur != null) {
      if (!cur.isVideo) hold(_decoded, keep, cur.imageUrl, index, ahead: false);
      hold(_thumbs, keepThumbs, cur.thumbnailUrl, index, ahead: false);
    }
    if (neighbors) {
      // Travel side first: the likelier next page queues first.
      for (final int d in <int>[travel, -travel]) {
        final ImageCard? c = images.itemAt(index + d);
        if (c == null) continue;
        hold(_thumbs, keepThumbs, c.thumbnailUrl, index + d, ahead: true);
        if (!c.isVideo) {
          hold(_decoded, keep, c.imageUrl, index + d, ahead: true);
        }
      }

      // Bytes only, into the disk cache.
      final ImageCard? far = images.itemAt(index + 2 * travel);
      if (far != null && !far.isVideo) warm(far.imageUrl);
      for (final int d in <int>[2 * travel, -2 * travel]) {
        warm(images.itemAt(index + d)?.thumbnailUrl);
      }
    }
    // Released after the new warm-ups, so work both settles want goes on.
    for (final ImageFetchTicket t in _warm) {
      t.release();
    }
    _warm = warmth;

    _replace(_decoded, keep);
    _replace(_thumbs, keepThumbs);
  }

  /// Releases the want of, and evicts, every decode of [held] that [keep]
  /// does not keep, then makes [keep] the held set.
  static void _replace(
    Map<ImageProvider<Object>, _Held> held,
    Map<ImageProvider<Object>, _Held> keep,
  ) {
    for (final MapEntry<ImageProvider<Object>, _Held> e in held.entries) {
      if (keep.containsKey(e.key)) continue;
      e.value.want?.release(abandoned: e.key);
      // A decode a grid cell holds as its picture stays live (blip round 17).
      MediaDecodeMemory.evictUnlessHeld(e.key);
    }
    held
      ..clear()
      ..addAll(keep);
  }

  /// Drops every decode and warm-up but the decodes of [card]'s own
  /// thumbnail and full (blip rounds 6-7: a cold move to the grid, whose
  /// flight paints that thumbnail and full, finds them still decoded or
  /// pending instead of starting them again under a held single view that
  /// still owns the full). Kept by SOURCE, at any box: after a device
  /// rotation at rest the preloader still holds the keys of its last settle's
  /// window, which is the box a turned page and flight use (blip round 13),
  /// so no guess about the box is made. Only other cards' decodes go.
  /// [clear] drops the rest after the landing.
  void clearExceptCurrent({
    required ImageCard card,
    required SessionImageLoader? loader,
  }) {
    for (final ImageFetchTicket t in _warm) {
      t.release();
    }
    _warm = <ImageFetchTicket>[];
    Map<ImageProvider<Object>, _Held> only(
      Map<ImageProvider<Object>, _Held> held,
      String? url,
    ) {
      final Object? source = loader?.provider(url)?.pictureIdentityOrNull;
      return <ImageProvider<Object>, _Held>{
        if (source != null)
          for (final MapEntry<ImageProvider<Object>, _Held> e in held.entries)
            if (_sourceOf(e.key) == source) e.key: e.value,
      };
    }

    _replace(_decoded, only(_decoded, card.isVideo ? null : card.imageUrl));
    _replace(_thumbs, only(_thumbs, card.thumbnailUrl));
  }

  /// The source (the picture identity) of a held decode, whatever its box.
  static Object? _sourceOf(ImageProvider<Object> key) {
    final ImageProvider<Object> inner = key is ResizeImage
        ? key.imageProvider
        : key;
    return inner.pictureIdentityOrNull;
  }

  /// Drops every decode and warm-up (viewer closed, list replaced).
  void clear() {
    for (final ImageFetchTicket t in _warm) {
      t.release();
    }
    _warm = <ImageFetchTicket>[];
    _replace(_decoded, <ImageProvider<Object>, _Held>{});
    _replace(_thumbs, <ImageProvider<Object>, _Held>{});
  }
}

/// One kept decode: its page and, for a decode-ahead, its read-ahead want.
class _Held {
  const _Held(this.index, this.want);
  final int index;
  final ImageWant? want;
}

/// [decode] (a [ResizeImage] of a session image) carrying [want] (R1).
ImageProvider<Object> _withWant(ImageProvider<Object> decode, ImageWant want) {
  if (decode is! ResizeImage) return decode;
  final ImageProvider<Object> inner = decode.imageProvider;
  if (inner is! SessionNetworkImage) return decode;
  return ResizeImage(
    inner.withWant(want),
    width: decode.width,
    height: decode.height,
    policy: decode.policy,
    allowUpscaling: decode.allowUpscaling,
  );
}

extension on ImageProvider<Object> {
  /// The source of this provider (a session image's URL), else null.
  Object? get pictureIdentityOrNull {
    final ImageProvider<Object> self = this;
    return self is SessionNetworkImage ? self.pictureIdentity : null;
  }
}
