/// The thumbnail a card tap just came from (D71.5): where it was on screen
/// and its picture, so what the tap opens (the player, a gallery) can grow
/// out of it and show that picture from its first frame.
///
/// A card records it right before running its tap action; the action
/// reads it with [TappedThumbnail.take]. A record is valid for [maxAge]
/// and read once, so an opening that did not come from this tap (a link, a
/// button elsewhere) never grows out of an old card.
///
/// Memory: one record. Compute: one render box transform per tap.
library;

import 'package:flutter/widgets.dart';

/// One card tap's thumbnail.
@immutable
class TappedThumbnailRecord {
  const TappedThumbnailRecord({
    required this.rect,
    required this.window,
    this.image,
  });

  /// The thumbnail's rect in global coordinates.
  final Rect rect;

  /// The window size at the tap (the rect is only valid in it).
  final Size window;

  /// The picture the thumbnail showed (already decoded in the image cache).
  final ImageProvider<Object>? image;
}

abstract final class TappedThumbnail {
  /// How long a record stays valid: a tap's action runs in the same event.
  static const Duration maxAge = Duration(milliseconds: 500);

  static TappedThumbnailRecord? _record;
  static final Stopwatch _age = Stopwatch();

  /// Records [thumbnail] (a laid-out widget's context) and its [image].
  static void record(BuildContext thumbnail, {ImageProvider<Object>? image}) {
    final Rect? rect = globalRectOf(thumbnail);
    if (rect == null) {
      _record = null;
      return;
    }
    _record = TappedThumbnailRecord(
      rect: rect,
      window: MediaQuery.sizeOf(thumbnail),
      image: image,
    );
    _age
      ..reset()
      ..start();
  }

  /// The record of the tap being handled, once; null when there is none
  /// or it is older than [maxAge].
  static TappedThumbnailRecord? take() {
    final TappedThumbnailRecord? r = _record;
    _record = null;
    if (r == null || _age.elapsed > maxAge) return null;
    return r;
  }

  /// Drops the recorded picture but keeps where the thumbnail was (the
  /// open still grows out of the card): for a card whose picture is not
  /// what the opened page shows first (a gallery card showing D97.1's
  /// portrait pick opens the viewer at the gallery's first image), so
  /// that page never draws the card's picture and then a different one.
  static void forgetImage() {
    final TappedThumbnailRecord? r = _record;
    if (r == null || r.image == null) return;
    _record = TappedThumbnailRecord(rect: r.rect, window: r.window);
  }

  /// Global rect of [context]'s render box, or null when it is not laid
  /// out (or no longer mounted).
  static Rect? globalRectOf(BuildContext? context) {
    if (context == null || !context.mounted) return null;
    final RenderObject? r = context.findRenderObject();
    if (r is! RenderBox || !r.attached || !r.hasSize) return null;
    return MatrixUtils.transformRect(
      r.getTransformTo(null),
      Offset.zero & r.size,
    );
  }

  @visibleForTesting
  static void debugClear() => _record = null;
}
