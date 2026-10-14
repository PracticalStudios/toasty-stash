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

  static bool _inCache(ResizeImage image) {
    bool cached = false;
    // The key of a sized session image is known at once (a synchronous
    // future); any provider whose key is not is simply not reused.
    image.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
      cached = PaintingBinding.instance.imageCache.containsKey(key);
    }, onError: (Object _) {});
    return cached;
  }

  @visibleForTesting
  static void debugClear() => _painted.clear();
}
