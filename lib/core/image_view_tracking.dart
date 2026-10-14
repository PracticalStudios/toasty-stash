import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// An image provider that wants to know which widgets are showing it, so a
/// download nobody looks at any more can stop (bandwidth: cancel on move).
///
/// [beginView] is called when a widget starts wanting the image; the
/// returned callback is called once when that widget lets go (disposed or
/// showing another image), with the decode it was still waiting for when
/// it never painted (null once a frame painted). A provider that is not
/// tracked (an explicit cancel token, a fake) returns null.
abstract interface class ViewTrackedImage {
  void Function(ImageProvider<Object>? abandoned)? beginView();
}

/// An image provider that may carry a holder's want (media rework R1).
/// [bare] is the same picture without it: what long-lived stores keep, so
/// a released want is never resolved again through them.
abstract interface class WantCarryingImage {
  ImageProvider<Object> get bare;
}

/// An image provider whose equality includes more than the picture it
/// shows (a loader generation, a freshness version). [pictureIdentity] is
/// the picture alone (its URL): a widget that keeps a failure look for the
/// same picture (D150.1) compares this, so a session or credential change,
/// or an invalidation of the same URL, is not "another picture".
abstract interface class IdentifiedImage {
  Object get pictureIdentity;
}

/// A provider whose claim is a want the provider can carry (media rework
/// R1): the claim's [ImageViewClaim.attachTo] puts that want on the
/// provider the widget actually resolves, so the decode it creates is
/// owned by the claim (stoppable) instead of pinned.
abstract interface class WantedImage {
  /// Starts a claim, or null when this provider is not claimed (it already
  /// carries a want or a token).
  ImageViewClaim? beginClaim();
}

/// What a failed decode of a claimed picture means for the widget showing
/// it (media rework R3/R4), decided by the claim's loader:
/// * [cancelled]: stopped (nothing wanted it): ask again on the next frame;
/// * [dead]: the loader closed: wait for a new provider;
/// * [retryLater]: the loader tracks the failure and bumps
///   [ImageViewClaim.retrySignal] when a retry is due;
/// * [retrySoon]: the loader does not track it (an error thrown while
///   resolving): the widget retries on its own short backoff;
/// * [gone]: confirmed gone; the loader bumps the signal if it comes back.
enum PictureFailure { cancelled, dead, retryLater, retrySoon, gone }

/// One live claim of a [WantedImage].
abstract interface class ImageViewClaim {
  /// Bumped when the claimed picture should be asked for again (R4a).
  ValueListenable<int> get retrySignal;

  /// Sorts [error], a failure of [key] (the decode this widget resolved),
  /// and tells the loader about it (R4a: [key] is evicted before the next
  /// retry).
  PictureFailure failure(Object error, ImageProvider<Object> key);

  /// [image] (the claimed picture, possibly inside [ResizeImage]s) carrying
  /// this claim's want; any other provider is returned unchanged.
  ImageProvider<Object> attachTo(ImageProvider<Object> image);

  /// Ends the claim; [abandoned] is the decode that never painted.
  void end(ImageProvider<Object>? abandoned);
}

/// [image] without any want, looking through [ResizeImage] (same decode
/// size and policy). Equal to [image] (wants are not part of `==`).
ImageProvider<Object> bareImage(ImageProvider<Object> image) {
  if (image is ResizeImage) {
    final ImageProvider<Object> inner = image.imageProvider;
    final ImageProvider<Object> b = bareImage(inner);
    if (identical(b, inner)) return image;
    return ResizeImage(
      b,
      width: image.width,
      height: image.height,
      policy: image.policy,
      allowUpscaling: image.allowUpscaling,
    );
  }
  return image is WantCarryingImage ? (image as WantCarryingImage).bare : image;
}

/// One widget's claim on a [ViewTrackedImage]: [begin] when it starts
/// showing an image, [end] when it goes away or shows another one.
///
/// Wrappers such as [ResizeImage] are looked through. Calling [begin]
/// again for the same picture (a rebuild) keeps the claim. O(1) per call.
class ImageViewTracker {
  void Function(ImageProvider<Object>? abandoned)? _end;
  Object? _base;
  ImageViewClaim? _claim;

  /// The live claim, when the picture's provider carries wants
  /// ([WantedImage]); null otherwise.
  ImageViewClaim? get claim => _claim;

  /// [image] carrying the current claim's want when the claim can carry
  /// one ([WantedImage]); else [image] itself. Use it for the provider the
  /// widget resolves.
  ImageProvider<Object> attach(ImageProvider<Object> image) =>
      _claim?.attachTo(image) ?? image;

  /// Starts (or moves) the claim to [image]. [abandoned] is the decode
  /// still waiting for its first frame when the claim moves off an
  /// earlier, different picture.
  void begin(ImageProvider<Object>? image, {ImageProvider<Object>? abandoned}) {
    Object? p = image;
    while (p is ResizeImage) {
      p = p.imageProvider;
    }
    if (_end != null && p == _base) return;
    end(abandoned);
    if (p is WantedImage) {
      final ImageViewClaim? c = p.beginClaim();
      if (c != null) {
        _claim = c;
        _end = c.end;
        _base = p;
        return;
      }
    }
    if (p is ViewTrackedImage) {
      _end = p.beginView();
      _base = p;
    }
  }

  /// Ends the claim. [abandoned] is the decode still waiting for its first
  /// frame, or null when the image painted.
  void end(ImageProvider<Object>? abandoned) {
    final void Function(ImageProvider<Object>?)? e = _end;
    _end = null;
    _base = null;
    _claim = null;
    e?.call(abandoned);
  }
}
