import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import 'image_color_filtered.dart';

/// What the slideshow's crossfade (D196) fades out: the photo that was on
/// screen, as the very decode its page painted ([imageOf] gets the page's
/// box and returns the same provider the page's full layer used, so the
/// image cache answers at once) and its saved color filter.
class ViewerFadeRequest {
  ViewerFadeRequest({required this.imageOf, this.matrix});

  final ImageProvider<Object>? Function(Size box) imageOf;
  final List<double>? matrix;

  /// Whether the full-quality picture has painted on the layer. False means
  /// it was not ready and the move is a plain cut (never a thumbnail).
  bool painted = false;

  /// Set by the viewer when the wait for the new photo ran out: the layer
  /// goes at once (a plain cut), it never fades to a thumbnail or the wall.
  bool cut = false;
}

/// D196 Q1 B: the old photo, full quality, drawn over the pager exactly as
/// its page drew it (same box, same fit, same filter, on the wall), then
/// faded out over [StashTokens.durImageFade] so the new photo shows
/// through. Set [request] to a value to draw it (opaque); set it back to
/// null to start the fade. At once under reduced motion. It takes no input
/// and is not read by screen readers.
class ViewerFadeOut extends StatefulWidget {
  const ViewerFadeOut({super.key, required this.request});

  final ValueListenable<ViewerFadeRequest?> request;

  @override
  State<ViewerFadeOut> createState() => _ViewerFadeOutState();
}

class _ViewerFadeOutState extends State<ViewerFadeOut>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: StashTokens.durImageFade,
  )..addStatusListener(_onFade);

  ViewerFadeRequest? _shown;

  @override
  void initState() {
    super.initState();
    widget.request.addListener(_onRequest);
  }

  @override
  void didUpdateWidget(ViewerFadeOut old) {
    super.didUpdateWidget(old);
    if (old.request != widget.request) {
      old.request.removeListener(_onRequest);
      widget.request.addListener(_onRequest);
    }
  }

  @override
  void dispose() {
    widget.request.removeListener(_onRequest);
    _fade.dispose();
    super.dispose();
  }

  void _onRequest() {
    final ViewerFadeRequest? r = widget.request.value;
    if (r != null) {
      _fade.value = 1;
      setState(() => _shown = r);
      return;
    }
    final ViewerFadeRequest? s = _shown;
    if (s == null) return;
    if (!s.painted || s.cut) {
      _fade.value = 0;
      return;
    }
    _fade.duration = StashMotion.of(context, StashTokens.durImageFade);
    if (_fade.duration == Duration.zero) {
      _fade.value = 0;
    } else {
      _fade.reverse();
    }
  }

  void _onFade(AnimationStatus s) {
    if (s != AnimationStatus.dismissed || widget.request.value != null) return;
    if (mounted) setState(() => _shown = null);
  }

  @override
  Widget build(BuildContext context) {
    final ViewerFadeRequest? r = _shown;
    if (r == null) {
      return const SizedBox.shrink(key: ValueKey<String>('viewer-fade-off'));
    }
    final Color wall = StashPalette.of(context).wall;
    return IgnorePointer(
      key: const ValueKey<String>('viewer-fade-out'),
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _fade,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final Size box = c.biggest;
              final ImageProvider<Object>? image = r.imageOf(box);
              // Only a decode already in the image cache is claimed: the
              // layer never starts work for a photo it would then drop.
              if (image == null || !_inCache(image)) {
                return const SizedBox.shrink();
              }
              return StashPicture(
                key: const ValueKey<String>('viewer-fade-out-image'),
                image: image,
                fit: BoxFit.contain,
                width: box.width,
                height: box.height,
                frameBuilder:
                    (
                      BuildContext context,
                      Widget child,
                      int? frame,
                      bool sync,
                    ) {
                      if (frame == null && !sync) {
                        return const SizedBox.shrink();
                      }
                      // Relied on: this build (frame N) sets [painted]; the
                      // viewer reads it in frame N's post-frame callback,
                      // after the layer was built, to choose fade or cut.
                      r.painted = true;
                      return ColoredBox(
                        color: wall,
                        child: MaybeColorFiltered(
                          matrix: r.matrix,
                          child: child,
                        ),
                      );
                    },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Whether [image]'s decode is in the image cache now, on screen (live) or
/// kept alive. The key of a sized session image is known at once (a
/// synchronous future); any provider whose key is not counts as not cached.
bool _inCache(ImageProvider<Object> image) {
  bool cached = false;
  image.obtainKey(ImageConfiguration.empty).then<void>((Object key) {
    final ImageCacheStatus status = PaintingBinding.instance.imageCache
        .statusForKey(key);
    cached = status.keepAlive || status.live;
  }, onError: (Object _) {});
  return cached;
}
