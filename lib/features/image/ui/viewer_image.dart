import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../ui/media/media_decode_memory.dart';
import '../../../ui/ui.dart';

/// What the full image of a viewer page is doing (media rework step 3).
///
/// There is no failure status (D144 / D150): a picture that cannot be
/// shown stays [loading] while it is asked for again quietly. [gone] (a
/// confirmed own-server 404/410) also keeps the loading look; it only lets
/// the slideshow move on.
enum ViewerImageStatus { loading, shown, gone }

/// Decode of [url] for a box [box] logical px at [dpr], times [factor]:
/// fitted inside the box, never larger than the file (PERFORMANCE-BUDGETS
/// §4 "decode = displayed px"). Equal inputs give equal cache keys, so the
/// preloader, the flight and the page share one decode. [priority] steers
/// only the download, not the key; each holder brings its own want
/// (`StashPicture` claims it, the preloader attaches a read-ahead want).
ImageProvider<Object>? viewerDecodeProvider(
  SessionImageLoader? loader,
  String? url,
  Size box,
  double dpr, {
  double factor = 1,
  ImageFetchPriority priority = ImageFetchPriority.foreground,
}) {
  final ImageProvider<Object>? base = loader?.provider(url, priority: priority);
  if (base == null || box.isEmpty || !box.isFinite) return null;
  return ResizeImage(
    base,
    width: (box.width * dpr * factor).round(),
    height: (box.height * dpr * factor).round(),
    policy: ResizeImagePolicy.fit,
  );
}

/// The picture of one viewer page (fork `ImageLoadingPlaceholder` +
/// `ZoomableAsyncImage`): the thumbnail as the base layer, the full image
/// decoded at display size fading in over it, and, while zoomed, a sharper
/// copy decoded at [detailFactor] times the display size on top.
///
/// Until the thumbnail's own decode paints, a decode of the same picture
/// already in memory (the grid cell just tapped, R64) stands in under it,
/// so the page shows its picture on its first frame.
///
/// Media rework step 3: every layer is a [StashPicture], so each claims its
/// own picture (the page's full image is wanted by the page itself, never
/// borrowed from the opening flight: the gallery false error), keeps the
/// loading look after any failure and asks again quietly (D150: no
/// missing-file, offline or error state). The spinner shows while no layer
/// has painted. [onStatus] follows the full image (the slideshow waits for
/// it, with its own `loadTimeout`).
class ViewerImage extends StatefulWidget {
  const ViewerImage({
    super.key,
    required this.loader,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.box,
    required this.placeholderSeed,
    this.detailFactor = 1,
    this.onStatus,
  });

  final SessionImageLoader? loader;
  final String? imageUrl;
  final String? thumbnailUrl;

  /// Logical box the image is fitted into (the page, rotated).
  final Size box;
  final String placeholderSeed;

  /// > 1 adds the zoomed-detail layer.
  final double detailFactor;
  final ValueChanged<ViewerImageStatus>? onStatus;

  @override
  State<ViewerImage> createState() => _ViewerImageState();
}

class _ViewerImageState extends State<ViewerImage> {
  ImageProvider<Object>? _detail;

  /// The thumbnail layer's decode, an earlier decode of the same picture
  /// standing in for it, and whether the thumbnail has painted (then the
  /// stand-in goes).
  ImageProvider<Object>? _thumb;
  ImageProvider<Object>? _earlier;
  bool _thumbShown = false;

  /// The full layer's decode and whether it has painted.
  ImageProvider<Object>? _full;
  bool _fullShown = false;

  /// The decodes last recorded in [MediaDecodeMemory] (once per decode).
  ImageProvider<Object>? _recordedThumb;
  ImageProvider<Object>? _recordedFull;

  /// The thumbnail or the full layer failed and waits to ask again.
  bool _thumbFailing = false;
  bool _fullFailing = false;
  ViewerImageStatus _status = ViewerImageStatus.loading;

  /// What the page last reported (tests).
  @visibleForTesting
  ViewerImageStatus get debugStatus => _status;

  double get _dpr => MediaQuery.devicePixelRatioOf(context);

  @override
  void didUpdateWidget(ViewerImage old) {
    super.didUpdateWidget(old);
    if (old.detailFactor != widget.detailFactor && _detail != null) {
      // The sharper copy is only kept while zoomed (memory bound).
      unawaited(_detail!.evict());
      _detail = null;
    }
  }

  @override
  void dispose() {
    final ImageProvider<Object>? d = _detail;
    if (d != null) unawaited(d.evict());
    super.dispose();
  }

  /// Records [s] from the full layer; the page hears it after the frame.
  void _onFullStatus(PictureStatus s) {
    final ViewerImageStatus v = switch (s) {
      PictureStatus.loading ||
      PictureStatus.retrying => ViewerImageStatus.loading,
      PictureStatus.shown => ViewerImageStatus.shown,
      PictureStatus.gone => ViewerImageStatus.gone,
    };
    final bool shown = s == PictureStatus.shown;
    final bool failing = s == PictureStatus.retrying || s == PictureStatus.gone;
    if ((shown != _fullShown || failing != _fullFailing) && mounted) {
      setState(() {
        _fullShown = shown;
        _fullFailing = failing;
      });
    }
    if (v == _status) return;
    _status = v;
    widget.onStatus?.call(v);
  }

  /// One picture layer, keyed by [role] so each layer keeps its element
  /// (and its claim) when the ones under it come and go. [onShown] hears
  /// its first frame.
  Widget _layer(
    String role,
    ImageProvider<Object> image, {
    bool fade = true,
    VoidCallback? onShown,
    ValueChanged<PictureStatus>? onStatus,
  }) => StashPicture(
    key: ValueKey<String>('viewer-layer-$role'),
    image: image,
    fit: BoxFit.contain,
    width: widget.box.width,
    height: widget.box.height,
    onStatus: onStatus,
    frameBuilder: (BuildContext context, Widget child, int? frame, bool sync) {
      if (sync || frame != null) onShown?.call();
      if (sync || !fade) {
        return frame == null && !sync ? const SizedBox.shrink() : child;
      }
      return AnimatedOpacity(
        opacity: frame == null ? 0 : 1,
        duration: StashMotion.of(context, StashTokens.durImageFade),
        curve: StashTokens.easeSheet,
        child: child,
      );
    },
  );

  /// The earlier decode drawn under a changed full when the card has no
  /// thumbnail (blip round 15).
  ImageProvider<Object>? _earlierFull;

  /// The thumbnail decode already on hand (the grid cell just tapped, or
  /// any card of the same picture) while [thumb] itself still loads: drawn
  /// under it so the page shows its picture on its first frame instead of
  /// an empty page (R64). Checked once per thumbnail, when it changes.
  ImageProvider<Object>? _earlierFor(ImageProvider<Object>? thumb) {
    if (thumb != _thumb) {
      _thumb = thumb;
      _thumbShown = false;
      _thumbFailing = false;
      _earlier = thumb == null ? null : MediaDecodeMemory.earlier(thumb);
    }
    return _thumbShown ? null : _earlier;
  }

  /// Blip round 10: what this page paints is recorded as the photo's
  /// painted decode, so a move to the grid (whatever the quarter turn) always
  /// has a painted picture of the photo to fly and to land on. The thumbnail
  /// decode is recorded as it is; the full only stands in when the thumbnail
  /// has no finished decode ([MediaDecodeMemory.paintedAsStandFor]).
  void _recordThumb(ImageProvider<Object> thumb) {
    if (_recordedThumb == thumb) return;
    _recordedThumb = thumb;
    MediaDecodeMemory.painted(thumb);
  }

  void _recordFull(ImageProvider<Object> full, ImageProvider<Object>? thumb) {
    if (_recordedFull == full) return;
    _recordedFull = full;
    if (thumb != null) {
      MediaDecodeMemory.paintedAsStandFor(thumb, full);
    } else {
      MediaDecodeMemory.paintedFull(full);
    }
  }

  void _onThumbStatus(PictureStatus s) {
    final bool failing = s == PictureStatus.retrying || s == PictureStatus.gone;
    if (failing != _thumbFailing && mounted) {
      setState(() => _thumbFailing = failing);
    }
  }

  /// The thumbnail painted: the stand-in under it goes (after this frame;
  /// the thumbnail covers it meanwhile).
  void _onThumbShown() {
    if (_thumbShown) return;
    _thumbShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final double dpr = _dpr;
    final ImageProvider<Object>? thumb = viewerDecodeProvider(
      widget.loader,
      widget.thumbnailUrl,
      widget.box,
      dpr,
    );
    final ImageProvider<Object>? full = viewerDecodeProvider(
      widget.loader,
      widget.imageUrl,
      widget.box,
      dpr,
    );
    if (full != _full) {
      // A new full picture (also the first): loading, reported after the
      // frame even when it already was, so the slideshow arms its
      // loadTimeout for every page, as before.
      _full = full;
      _fullShown = false;
      // A card with no thumbnail whose full changes decode size (a turn):
      // the earlier decode of the same photo, when still on hand, is drawn
      // until the new one paints (blip round 15).
      _earlierFull = thumb == null && full != null
          ? MediaDecodeMemory.earlier(full)
          : null;
      // The previous picture's failure is not this one's (r1 P3: it showed
      // the spinner for a frame on a page change).
      _fullFailing = false;
      _status = ViewerImageStatus.loading;
      final ValueChanged<ViewerImageStatus>? report = widget.onStatus;
      if (report != null && full != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _status == ViewerImageStatus.loading) {
            report(ViewerImageStatus.loading);
          }
        });
      }
    }
    if (widget.detailFactor > 1) {
      _detail ??= viewerDecodeProvider(
        widget.loader,
        widget.imageUrl,
        widget.box,
        dpr,
        factor: widget.detailFactor,
      );
    }
    final ImageProvider<Object>? detail = widget.detailFactor > 1
        ? _detail
        : null;
    final ImageProvider<Object>? earlierThumb = _earlierFor(thumb);
    final ImageProvider<Object>? earlierFull = _fullShown ? null : _earlierFull;
    final ImageProvider<Object>? earlier = earlierThumb ?? earlierFull;
    // The loading look while no layer has painted (P2-1: by what painted,
    // not by whether a provider exists): the spinner shows while nothing
    // painted and the thumbnail cannot cover for it (none, or it failed and
    // waits to ask again), so a page is never a still blank.
    final bool nothingShown =
        earlier == null &&
        !_thumbShown &&
        !_fullShown &&
        (thumb == null || _thumbFailing || _fullFailing);
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.center,
      children: <Widget>[
        if (earlier != null)
          _layer('earlier', earlier, fade: false)
        else if (thumb == null && !_fullShown)
          MediaPlaceholder(
            key: const ValueKey<String>('viewer-layer-placeholder'),
            seed: widget.placeholderSeed,
          ),
        if (thumb != null)
          _layer(
            'thumb',
            thumb,
            fade: false,
            onShown: () {
              _recordThumb(thumb);
              _onThumbShown();
            },
            onStatus: _onThumbStatus,
          ),
        if (full != null)
          _layer(
            'full',
            full,
            onShown: () => _recordFull(full, thumb),
            onStatus: _onFullStatus,
          ),
        if (detail != null && _fullShown) _layer('detail', detail, fade: false),
        // D172 Q4 C: shown only once nothing has painted for 0.3 s, then
        // at least 0.5 s (it never flashes over a photo that lands).
        SpinnerGate(
          // One gate per picture: a page that changes to another photo
          // never carries the old one's spinner over.
          key: ValueKey<String>('viewer-layer-spinner-gate-${widget.imageUrl}'),
          loading: nothingShown && full != null,
          spinner: const Center(
            key: ValueKey<String>('viewer-layer-spinner'),
            child: StashSpinner(),
          ),
          builder: (BuildContext context) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}
