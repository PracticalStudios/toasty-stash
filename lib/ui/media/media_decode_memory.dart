import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../core/image_view_tracking.dart';

/// Which decode of each picture was last painted (R32).
///
/// A [MediaImage] decodes its picture at its box × device pixel ratio
/// (R26). When the box changes (a rotation, a column change) the new size
/// is a new image-cache entry: the bytes are read and decoded again, and
/// until then the card showed the grey loading fill (seen for 3 s after a
/// rotation on a loaded phone emulator). With this memory a [MediaImage]
/// whose exact decode is not ready:
/// * uses an earlier decode of the same picture that is at least as large
///   and still in the image cache (no new decode at all; a smaller box
///   draws the larger decode scaled down);
/// * otherwise draws the earlier decode under the new one until the new
///   one's first frame, instead of the grey fill.
///
/// Memory: one small entry (two provider references) per picture, at
/// most [capacity] pictures (least recently painted dropped first); the
/// decoded pixels stay owned by the image cache.
abstract final class MediaDecodeMemory {
  static const int capacity = 512;

  static final LinkedHashMap<Object, ResizeImage> _painted =
      LinkedHashMap<Object, ResizeImage>();

  /// [image] (a sized decode) has painted a frame.
  ///
  /// The stored decode is BARE (media rework R1 (1)): a provider carrying
  /// a holder's want is stored without it, so a stand-in handed out later
  /// never resolves through a released want.
  static void painted(ImageProvider<Object> image) {
    if (image is! ResizeImage) return;
    final ResizeImage bare = bareImage(image) as ResizeImage;
    final Object source = bare.imageProvider;
    _painted.remove(source);
    _painted[source] = bare;
    if (_painted.length > capacity) _painted.remove(_painted.keys.first);
  }

  /// Bumped when [paintedFull] records a full for a photo with no
  /// thumbnail, so a grid cell built earlier can pick it up (blip round 15).
  static final ValueNotifier<int> fullRecorded = ValueNotifier<int>(0);

  /// [full] (a sized decode) of a photo with NO thumbnail has painted:
  /// recorded as the photo's painted decode, and [fullRecorded] fires.
  static void paintedFull(ImageProvider<Object> full) {
    if (full is! ResizeImage) return;
    painted(full);
    fullRecorded.value++;
  }

  /// [decode] (a sized decode of another picture of the same photo, e.g.
  /// its full image) has painted, and [stands] (the photo's thumbnail) has
  /// no finished decode (cached or live): the thumbnail's grid cell may
  /// draw [decode] until its own paints (blip round 6). Never replaces a
  /// thumbnail decode that has finished (cached or live); one that is only
  /// started (pending) is replaced, it would paint nothing.
  static void paintedAsStandFor(
    ImageProvider<Object> stands,
    ImageProvider<Object> decode,
  ) {
    if (decode is! ResizeImage) return;
    final Object source = stands is ResizeImage ? stands.imageProvider : stands;
    final ResizeImage? prev = _painted[source];
    if (prev != null && _inCache(prev)) return; // painted: kept
    _painted.remove(source);
    _painted[source] = bareImage(decode) as ResizeImage;
    if (_painted.length > capacity) _painted.remove(_painted.keys.first);
  }

  /// The earlier decode of [want]'s picture to draw, when it differs from
  /// [want] and is still decoded in the image cache; null otherwise.
  static ResizeImage? earlier(ImageProvider<Object> want) {
    if (want is! ResizeImage) return null;
    final ResizeImage? prev = _painted[want.imageProvider];
    if (prev == null || prev == want || !_inCache(prev)) return null;
    return prev;
  }

  /// The decode of [image]'s picture last painted anywhere, when still in
  /// the image cache ([image] sized or not); null otherwise. The open's
  /// flying picture draws it (D71.5 r1): no new decode, painted at once.
  static ResizeImage? paintedOf(ImageProvider<Object> image) {
    final Object source = image is ResizeImage ? image.imageProvider : image;
    final ResizeImage? prev = _painted[source];
    if (prev == null || !_inCache(prev)) return null;
    return prev;
  }

  /// Whether [prev] is at least as large as [want] on every side [want]
  /// bounds (and bounds no side [want] leaves free), with the same resize
  /// policy: then [prev] can stand for [want] with no new decode.
  static bool covers(ResizeImage prev, ResizeImage want) {
    if (prev.policy != want.policy ||
        prev.allowUpscaling != want.allowUpscaling) {
      return false;
    }
    bool side(int? p, int? w) => w == null ? p == null : p != null && p >= w;
    return side(prev.width, want.width) && side(prev.height, want.height);
  }

  /// Whether [image] has a FINISHED decode (cached or held live). A decode
  /// that is only started is not: a stand drawn from it would paint nothing
  /// (blip round 7). The name is historic: it means "finished and still
  /// held" ([isDecoded]), not merely "tracked by the image cache".
  static bool _inCache(ResizeImage image) => isDecoded(image);

  /// Cache keys of decodes a widget draws as reused painted decodes
  /// ([hold]), with how many widgets hold each. O(cells showing one).
  static final Map<Object, int> _held = <Object, int>{};

  static Object? _keyOf(ImageProvider<Object> image) {
    Object? out;
    image.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
      out = key;
    }, onError: (Object _) {});
    return out;
  }

  /// A widget draws [image] (a finished decode it did not start: a grid
  /// cell reusing the viewer's painted full, blip round 17) for as long as
  /// it shows it; [release] the returned key when it stops. While held, an
  /// owner evicting that decode ([evictUnlessHeld]) keeps it tracked as
  /// live, so it stays [isDecoded] and the next flight finds it.
  static Object? hold(ImageProvider<Object> image) {
    final Object? key = _keyOf(image);
    if (key != null) _held[key] = (_held[key] ?? 0) + 1;
    return key;
  }

  /// Ends one [hold] of [key].
  static void release(Object? key) {
    if (key == null) return;
    final int n = (_held[key] ?? 0) - 1;
    if (n > 0) {
      _held[key] = n;
    } else {
      _held.remove(key);
      keepFinished(key);
    }
  }

  /// Number of distinct decodes currently [hold]-held (0 when nothing is).
  @visibleForTesting
  static int get heldCount => _held.length;

  /// Total [hold]s outstanding, counting every widget (two cells on one
  /// decode give 2, [heldCount] 1).
  @visibleForTesting
  static int get holdTotal => _held.values.fold(0, (int a, int b) => a + b);

  /// Returns the finished decode [key] to the image cache's keep-alive LRU
  /// when it is tracked only as live (blip round 18). The landing clear
  /// takes a held decode out of the keep-alive cache while a grid cell
  /// shows it; once the last cell is gone (a page swipe away and back, the
  /// viewer closed and reopened, a grid size change) the decode would be
  /// freed with its last listener and a rebuilt cell would find no painted
  /// full. Re-touching it while a listener still keeps it live puts it back
  /// in the LRU, which bounds it by the cache's own byte cap and evicts it
  /// whole as any decode; the preloader's next eviction of it (it is no
  /// longer held) frees it at once. Nothing else is done: no load starts.
  static void keepFinished(Object? key) {
    if (key == null) return;
    final ImageCache cache = PaintingBinding.instance.imageCache;
    final ImageCacheStatus s = cache.statusForKey(key);
    if (s.pending || s.keepAlive || !s.live) return;
    // A live entry is re-touched into the keep-alive cache; the loader is
    // never called (guarded above).
    cache.putIfAbsent(
      key,
      () => throw StateError('keepFinished: no live decode'),
      onError: (Object _, StackTrace? _) {},
    );
    // Bounded (blip round 19): at most [maxKept] such decodes (window-size,
    // about 10.4 MB each on a 1080x2400 phone, 24.8 MB on a 3048x2032
    // tablet: at most about 31 MB / 74 MB, the viewer's 3-full bound R63).
    // The oldest goes whole on overflow; [evictKept] ends them all.
    _kept.remove(key);
    _kept.add(key);
    // A held or pending key is skipped and stays tracked (it is evicted
    // by a later overflow or [evictKept] once released), so the list
    // exceeds [maxKept] only by the decodes cells still show.
    while (_kept.length > maxKept) {
      final int i = _kept.indexWhere(_canEvict);
      if (i < 0) break;
      _evictKey(_kept.removeAt(i));
    }
  }

  /// Most decodes [keepFinished] keeps at once.
  static const int maxKept = 3;

  /// Keys [keepFinished] re-touched, oldest first.
  static final List<Object> _kept = <Object>[];

  /// Number of decodes [keepFinished] currently keeps.
  @visibleForTesting
  static int get keptCount => _kept.length;

  /// Ends every decode [keepFinished] kept (the viewer closed): each leaves
  /// the keep-alive cache whole, unless a widget [hold]s it.
  static void evictKept() {
    // Held or pending keys stay tracked so a later [evictKept] ends them.
    for (final Object k in List<Object>.of(_kept)) {
      if (!_canEvict(k)) continue;
      _kept.remove(k);
      _evictKey(k);
    }
  }

  static bool _canEvict(Object key) =>
      !_held.containsKey(key) &&
      !PaintingBinding.instance.imageCache.statusForKey(key).pending;

  static void _evictKey(Object key) {
    if (_held.containsKey(key)) return;
    final ImageCache cache = PaintingBinding.instance.imageCache;
    if (cache.statusForKey(key).pending) return;
    cache.evict(key, includeLive: false);
  }

  /// Evicts [image]'s decode from the image cache. A FINISHED decode a
  /// widget [hold]s stays tracked as live (blip round 17): evicting it
  /// would not free its pixels (the widget's stream listener keeps them)
  /// but the cache would forget them, and the next resolve of the key (the
  /// flight from that grid cell) would fetch and decode it again. It leaves
  /// the keep-alive cache at once and its memory goes with the last widget
  /// showing it. Anything else (and any pending decode) is evicted whole,
  /// live entry included, as [ImageProvider.evict] does.
  static void evictUnlessHeld(ImageProvider<Object> image) {
    final ImageCache cache = PaintingBinding.instance.imageCache;
    image.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
      final bool keepLive =
          _held.containsKey(key) && !cache.statusForKey(key).pending;
      cache.evict(key, includeLive: !keepLive);
    }, onError: (Object _) {});
  }

  /// Whether the FINISHED decode [prev] has, in real pixels, at least the
  /// sides [want] asks for, whatever the two resize policies (blip round
  /// 17): a window-size `fit` decode standing for a cell-size `exact` one.
  /// A `fit` decode smaller than its box on both bounded sides is the whole
  /// source (no upscaling), so it covers any [want] of that source. False
  /// for another picture or a decode not finished ([decodedSize]); no load
  /// starts.
  static bool coversInPixels(ResizeImage prev, ResizeImage want) {
    if (prev.imageProvider != want.imageProvider) return false;
    final Size? px = decodedSize(prev);
    if (px == null || px.isEmpty) return false;
    final bool whole =
        prev.policy == ResizeImagePolicy.fit &&
        !prev.allowUpscaling &&
        (prev.width == null || px.width < prev.width!) &&
        (prev.height == null || px.height < prev.height!);
    if (whole) return true;
    final int? w = want.width, h = want.height;
    return (w == null || px.width >= w) && (h == null || px.height >= h);
  }

  /// Whether [image] (exactly this decode) has FINISHED decoding, in the
  /// image cache or held live by a widget: a widget resolving it paints on
  /// its first frame. A decode that is only started is not (the cache tracks
  /// a key as live from the call that creates its completer; `pending` is
  /// the not-finished flag). False when its key is not known at once.
  static bool isDecoded(ImageProvider<Object> image) {
    bool decoded = false;
    image.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
      final ImageCacheStatus s = PaintingBinding.instance.imageCache
          .statusForKey(key);
      decoded = !s.pending && (s.keepAlive || s.live);
    }, onError: (Object _) {});
    return decoded;
  }

  /// The real decoded size in pixels of [image] when it has finished
  /// decoding (see [isDecoded]); null otherwise. A fit decode never
  /// upscales, so this can be far smaller than the box it was asked for.
  /// Read from the finished image the cache holds: no load starts.
  static Size? decodedSize(ImageProvider<Object> image) {
    if (!isDecoded(image)) return null;
    Size? size;
    final ImageStream stream = image.resolve(ImageConfiguration.empty);
    final ImageStreamListener listener = ImageStreamListener((
      ImageInfo info,
      bool _,
    ) {
      size = Size(info.image.width.toDouble(), info.image.height.toDouble());
      info.dispose();
    });
    stream.addListener(listener);
    stream.removeListener(listener);
    return size;
  }

  @visibleForTesting
  static void debugClear() => _painted.clear();
}
