import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart' show ImageFetchPriority;
import '../../../ui/ui.dart';
import 'image_color_filtered.dart';

/// The thumbnail decode of image [i] for the scrub layer, or null when it
/// has none (its card is not loaded, or it has no thumbnail). [priority]
/// steers only its download (not part of the image key), so an
/// implementation passes it on to the loader. The layer's claim on the
/// picture (media rework R1) moves to the next image as the gesture moves
/// on, so a passed thumbnail's download stops when nothing else wants it.
typedef ScrubImageOf = ImageProvider<Object>? Function(
  int i, {
  ImageFetchPriority priority,
});

/// A bare [ChangeNotifier] the viewer pings when something the scrub
/// layer shows became known later (an image's saved filter).
class ScrubRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// D89 G1: the photo itself scrubs. While a gesture on the gallery line
/// chooses an image ([index] non-null), this full-screen layer over the
/// pager shows that image's thumbnail (the same decode the page's base
/// layer uses: Stash's thumbnail at the page's size), fitted like the
/// page, on the viewer's wall, with the image's saved color filter. There
/// is no floating preview.
///
/// When the gesture settles ([index] back to null) the viewer has already
/// jumped to the chosen image, and this layer fades out over
/// [StashTokens.durImageFade] (260 ms, linear, as on the decision page),
/// so the full-quality photo underneath fades in. At once under reduced
/// motion.
///
/// A thumbnail that has not arrived yet keeps the last one on screen
/// (gapless); before the first one paints the layer draws nothing, so the
/// photo under it stays and the screen never goes blank. It takes no
/// input and is not read by screen readers.
///
/// How it drives a test: put a [ValueNotifier] in [index], give [imageOf]
/// a function returning a real [ImageProvider] per index (for example a
/// `MemoryImage` of a small PNG; the probe of round 1 returned none, so
/// the layer never mounted), set the notifier to an index and pump: the
/// widget with key `viewer-scrub-photo-image` then shows that provider.
/// Setting the notifier to null starts the fade (`viewer-scrub-photo`
/// holds a `FadeTransition`); after [StashTokens.durImageFade] the layer
/// is `viewer-scrub-off` again. Rapid changes are throttled, so a test
/// pumps [requestGap] between two indexes it wants both shown.
///
/// Cost (F3, a fling through a large gallery):
/// * requests are throttled: the first index of a burst is fetched at
///   once, then at most one new request per [requestGap] (the latest
///   index wins), so a maximum fling issues about 12 requests a second
///   instead of one per frame;
/// * a scrub thumbnail is a background download with its own cancel token;
///   the next request cancels the one before it, so at most one is in
///   flight and none is left running for an image already passed;
/// * the image the gesture ends on is asked for at foreground priority at
///   once (the page under it asks for the same picture and joins it);
/// * decoded memory stays bounded: the layer keeps at most
///   [ownedDecodes] decodes of its own in Flutter's image cache (at most
///   2 × 1.6 MB at thumbnail size) and evicts older ones, except those
///   [keeps] says the viewer's preloader holds, so scrubbing never pushes
///   the grid's thumbnails or the neighbours out of the cache.
class ViewerScrubPhoto extends StatefulWidget {
  const ViewerScrubPhoto({
    super.key,
    required this.index,
    required this.imageOf,
    this.matrixOf,
    this.refresh,
    this.keeps,
    this.requestGap = defaultRequestGap,
  });

  /// One request per this long while the selection keeps changing.
  static const Duration defaultRequestGap = Duration(milliseconds: 80);

  /// Decodes the layer holds in the shared image cache at once.
  static const int ownedDecodes = 2;

  /// The image being scrubbed to, or null when no gesture is choosing.
  final ValueListenable<int?> index;

  /// The thumbnail decode for image i, or null when it has none.
  final ScrubImageOf imageOf;

  /// The color matrix of image i's saved filter, or null for none (or not
  /// known yet: [refresh] then fires once it is).
  final List<double>? Function(int i)? matrixOf;

  /// Fires when [imageOf] or [matrixOf] may now answer differently for the
  /// index being shown (the image list got a page, a filter was read); the
  /// layer then looks again, so a card that arrives late replaces the
  /// stale photo (F4) and a filter that arrives late is applied (F5).
  final Listenable? refresh;

  /// Whether the viewer's preloader holds [decode] (never evicted here).
  final bool Function(ImageProvider<Object> decode)? keeps;

  final Duration requestGap;

  @override
  State<ViewerScrubPhoto> createState() => _ViewerScrubPhotoState();
}

class _ViewerScrubPhotoState extends State<ViewerScrubPhoto>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: StashTokens.durImageFade,
  )..addStatusListener(_onFade);

  /// The picture on screen (or on its way) and the image it belongs to.
  ImageProvider<Object>? _image;
  int? _shownIndex;
  List<double>? _matrix;

  /// The latest image the gesture chose; the one [_image] was last asked
  /// for and whether it had a provider then.
  int? _want;
  int? _requestedFor;
  bool _resolved = false;

  /// The throttle: a timer while a request was made less than
  /// [ViewerScrubPhoto.requestGap] ago, and whether a newer index waits.
  Timer? _gap;
  bool _pending = false;

  /// Decodes this layer asked the image cache for, oldest first.
  final List<ImageProvider<Object>> _owned = <ImageProvider<Object>>[];

  @override
  void initState() {
    super.initState();
    widget.index.addListener(_onIndex);
    widget.refresh?.addListener(_onRefresh);
  }

  @override
  void didUpdateWidget(ViewerScrubPhoto old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      old.index.removeListener(_onIndex);
      widget.index.addListener(_onIndex);
    }
    if (old.refresh != widget.refresh) {
      old.refresh?.removeListener(_onRefresh);
      widget.refresh?.addListener(_onRefresh);
    }
  }

  @override
  void dispose() {
    widget.index.removeListener(_onIndex);
    widget.refresh?.removeListener(_onRefresh);
    _gap?.cancel();
    _releaseOwned();
    _fade.dispose();
    super.dispose();
  }

  void _onIndex() {
    if (!mounted) return;
    final int? i = widget.index.value;
    if (i != null) {
      _want = i;
      _fade.value = 1;
      return _throttled();
    }
    // The gesture settled: no more requests for passed images. The image
    // it ended on is asked for at foreground priority if it is not the
    // one already requested.
    _gap?.cancel();
    _gap = null;
    _pending = false;
    final int? w = _want;
    if (w != null && !(w == _requestedFor && _resolved)) {
      _request(w, foreground: true);
    }
    if (_image == null) return;
    _fade.duration = StashMotion.of(context, StashTokens.durImageFade);
    if (_fade.duration == Duration.zero) {
      _fade.value = 0;
    } else {
      _fade.reverse();
    }
  }

  /// Leading and trailing throttle on the fetch of the wanted image.
  void _throttled() {
    final int? w = _want;
    if (w == null || (w == _requestedFor && _resolved)) return;
    if (_gap != null) {
      _pending = true;
      return;
    }
    _request(w);
    // A card that is not loaded issues nothing to throttle: a late arrival
    // ([refresh]) may then be fetched at once.
    if (_resolved) _startGap();
  }

  void _startGap() {
    _gap = Timer(widget.requestGap, () {
      _gap = null;
      if (!mounted || !_pending) return;
      _pending = false;
      if (widget.index.value == null) return;
      _throttled();
    });
  }

  /// The image list or a filter lookup answered: look again at what is on
  /// screen (F4, F5).
  void _onRefresh() {
    if (!mounted) return;
    if (widget.index.value != null) {
      _throttled();
    }
    final int? shown = _shownIndex;
    if (_image == null || shown == null) return;
    final List<double>? m = widget.matrixOf?.call(shown);
    if (listEquals(m, _matrix)) return;
    _matrix = m;
    _rebuild();
  }

  /// Asks for image [i]'s thumbnail: at background priority while the
  /// gesture moves (the next request moves the layer's claim off it), or,
  /// for the image the gesture ended on, at foreground priority (the page
  /// that shows it claims it at foreground too).
  void _request(int i, {bool foreground = false}) {
    final ImageProvider<Object>? next = widget.imageOf(
      i,
      priority: foreground
          ? ImageFetchPriority.foreground
          : ImageFetchPriority.background,
    );
    _requestedFor = i;
    _resolved = next != null;
    if (next != null) {
      _image = next;
      _shownIndex = i;
      _matrix = widget.matrixOf?.call(i);
      _own(next);
    }
    _rebuild();
  }

  /// Bounds the layer's own decodes in the shared image cache: the newest
  /// [ViewerScrubPhoto.ownedDecodes] stay, older ones are evicted unless
  /// the preloader keeps them (the eviction never blanks what is drawn:
  /// the widget holds its own reference to the picture on screen).
  void _own(ImageProvider<Object> decode) {
    _owned
      ..remove(decode)
      ..add(decode);
    while (_owned.length > ViewerScrubPhoto.ownedDecodes) {
      _evict(_owned.removeAt(0));
    }
  }

  void _evict(ImageProvider<Object> decode) {
    if (decode == _image) return;
    if (widget.keeps?.call(decode) ?? false) return;
    unawaited(decode.evict());
  }

  void _releaseOwned() {
    final List<ImageProvider<Object>> all = List<ImageProvider<Object>>.of(
      _owned,
    );
    _owned.clear();
    for (final ImageProvider<Object> d in all) {
      if (widget.keeps?.call(d) ?? false) continue;
      unawaited(d.evict());
    }
  }

  void _onFade(AnimationStatus s) {
    if (s != AnimationStatus.dismissed || widget.index.value != null) return;
    _image = null;
    _shownIndex = null;
    _matrix = null;
    _requestedFor = null;
    _resolved = false;
    _want = null;
    _releaseOwned();
    _rebuild();
  }

  /// Rebuilds now, or after this frame when the index changed during a
  /// build (the counter ends a scrub when the viewer changes image under
  /// it, from its own update).
  void _rebuild() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _rebuild());
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object>? image = _image;
    if (image == null) {
      return const SizedBox.shrink(key: ValueKey<String>('viewer-scrub-off'));
    }
    final Color wall = StashPalette.of(context).wall;
    final List<double>? matrix = _matrix;
    return IgnorePointer(
      key: const ValueKey<String>('viewer-scrub-photo'),
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _fade,
          // Media rework step 3: StashPicture claims the thumbnail (the
          // claim moves on with the gesture), keeps the last image under a
          // new one until it paints (gapless across pictures) and shows
          // nothing after a failure (the photo under it stays, D150).
          child: StashPicture(
            key: const ValueKey<String>('viewer-scrub-photo-image'),
            image: image,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            frameBuilder:
                (BuildContext context, Widget child, int? frame, bool sync) {
                  final bool loaded = frame != null || sync;
                  return loaded
                      ? ColoredBox(
                          color: wall,
                          child: MaybeColorFiltered(
                            matrix: matrix,
                            child: child,
                          ),
                        )
                      : const SizedBox.shrink();
                },
          ),
        ),
      ),
    );
  }
}
