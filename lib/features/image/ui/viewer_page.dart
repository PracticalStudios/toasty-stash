import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/viewer_zoom.dart';
import '../state/viewer_zoom_controller.dart';
import 'image_color_filtered.dart';
import 'viewer_clip.dart';
import 'viewer_image.dart';

/// One page of the viewer pager: the image fitted in the page, rotated by
/// [quarterTurns] (overlay buttons), zoomable only while [active] (the
/// page on screen). A pinch zooms 1–5×; one finger pans a zoomed image
/// (a fitted image leaves one-finger swipes to the pager). Taps (overlay)
/// and the double tap (zoom) are read above the pager by the viewer
/// (`image_viewer_body.dart`): the pager ignores pointers on its pages
/// while a swipe settles, which ate the first double tap after a swipe.
///
/// States drawn on the page (media rework step 3, D144 / D150): only
/// loading looks. A page of the list not loaded yet, or whose read failed,
/// shows the spinner (a failed read is retried quietly, [QuietListRetry]);
/// a picture that cannot be shown keeps its loading look while it is asked
/// for again ([ViewerImage]); an image with no file shows its thumbnail or
/// the placeholder. No failure text, no Retry, no toast. A video clip plays
/// through the player service ([ViewerClip]); if it cannot, it keeps the
/// loading look and opens again quietly (D199).
class ViewerPage extends StatefulWidget {
  const ViewerPage({
    super.key,
    required this.card,
    required this.loader,
    required this.active,
    required this.zoom,
    this.quarterTurns = 0,
    this.pageFailed = false,
    this.pageTimed = true,
    this.onRetryPage,
    this.onRetryTap,
    this.onStatus,
    this.colorMatrix,
    this.clipLoop = true,
    this.onClip,
    this.serverBack = 0,
    this.retryKey,
    this.retrySlot,
    this.reads,
  });

  /// Null while its page of the list is loading.
  final ImageCard? card;
  final SessionImageLoader? loader;
  final bool active;
  final ViewerZoomController zoom;
  final int quarterTurns;
  final bool pageFailed;

  /// The failed page is read again on a backoff; false when the server
  /// could not be reached (it waits for [serverBack] instead, R6).
  final bool pageTimed;
  final VoidCallback? onRetryPage;

  /// A tap on a failed page reads it again at once (like the theater
  /// grid's tap on a failed grid page), so a page in the 5-min lane need
  /// not wait for its timer once the server is fine again. The caller
  /// decides whether the pager has settled on this page; null: no tap.
  /// A failed page has no card, so there is no double-tap zoom or details
  /// overlay for this tap to compete with.
  final VoidCallback? onRetryTap;
  final ValueChanged<ViewerImageStatus>? onStatus;

  /// Color filter of the image on screen (fork image filters); null =
  /// none. Only applied while [active].
  final List<double>? colorMatrix;

  /// A video clip loops (no slideshow running).
  final bool clipLoop;

  /// Clip playback events of the page on screen (slideshow timing).
  final ValueChanged<ViewerClipEvent>? onClip;

  /// Bumped each time the server answers again: a failed page is read
  /// again at once (pictures retry through their loader).
  final int serverBack;

  /// Keeps a failed page's retry backoff across remounts (the list).
  final Object? retryKey;

  /// Which read of [retryKey] this page waits for (its list page): pages
  /// of one list page share tries, other list pages keep their own.
  final Object? retrySlot;

  /// Successful reads of this page's list page (since it failed); a
  /// change starts the backoff over.
  final int? reads;

  @override
  State<ViewerPage> createState() => _ViewerPageState();
}

class _ViewerPageState extends State<ViewerPage> {
  double _detail = 1;

  /// The page's pinch recognizer, kept to unlock it when a second finger
  /// lands (OC46).
  _PinchRecognizer? _scale;

  /// Fingers on the page; the zoom controller hears when none are left.
  final Set<int> _fingers = <int>{};

  void _fingerUp(int pointer) {
    _fingers.remove(pointer);
    if (_fingers.isEmpty) widget.zoom.fingersChanged(0);
  }

  @override
  void initState() {
    super.initState();
    widget.zoom.addListener(_onZoom);
  }

  @override
  void didUpdateWidget(ViewerPage old) {
    super.didUpdateWidget(old);
    if (old.zoom != widget.zoom) {
      old.zoom.removeListener(_onZoom);
      widget.zoom.addListener(_onZoom);
    }
    if (old.card?.id != widget.card?.id) _detail = 1;
    if (!widget.active && _detail != 1) _detail = 1;
  }

  @override
  void dispose() {
    widget.zoom.removeListener(_onZoom);
    super.dispose();
  }

  /// Picks the zoomed-detail decode in half steps (1×, 1.5×, 2×, 2.5×,
  /// 3×), so a pinch re-decodes a few times, not every frame.
  void _onZoom() {
    if (!widget.active || !mounted) return;
    final Size fit = widget.zoom.fit;
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final double f = ViewerZoom.detailScale(
      widget.zoom.value.scale,
      Size(fit.width * dpr, fit.height * dpr),
    );
    final double step = f <= 1 ? 1 : (f * 2).floorToDouble() / 2;
    if (step != _detail) setState(() => _detail = step);
  }

  void _onStatus(ViewerImageStatus s) => widget.onStatus?.call(s);

  Size? _intrinsic(ImageCard c) {
    final MediaFileInfo? f = c.primaryFile;
    if (f == null || f.width <= 0 || f.height <= 0) return null;
    final Size s = Size(f.width.toDouble(), f.height.toDouble());
    return widget.quarterTurns.isOdd ? s.flipped : s;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    // D172 Q4 C: while the page's card is read, its spinner waits 0.3 s,
    // then stays at least 0.5 s (the shared spinner rule).
    return SpinnerGate(
      loading: widget.card == null,
      waiting: _pending(l, spin: false),
      spinner: _pending(l, spin: true),
      builder: (BuildContext context) => _page(context, l, widget.card!),
    );
  }

  /// The page's loading look while its card is read: the spinner (or, in
  /// the first 0.3 s, nothing), quietly read again after a failure.
  Widget _pending(AppLocalizations l, {required bool spin}) {
    final Widget spinner = spin
        ? Center(
            child: Semantics(
              label: l.imageLoadingSemantic,
              child: const StashSpinner(),
            ),
          )
        : const SizedBox.expand();
    if (!widget.pageFailed) return spinner;
    // D144.3 / D150: a page whose read failed keeps the loading look and
    // is read again quietly (R6); a tap reads it again at once (no
    // failure UI: nothing on screen changes).
    final VoidCallback? tap = widget.onRetryTap;
    return QuietListRetry(
      key: const ValueKey<String>('viewer-page-retry'),
      onRetry: widget.onRetryPage,
      timed: widget.pageTimed,
      serverBack: widget.serverBack,
      retryKey: widget.retryKey,
      retrySlot: widget.retrySlot,
      reads: widget.reads,
      child: tap == null
          ? spinner
          : GestureDetector(
              key: const ValueKey<String>('viewer-page-retry-tap'),
              behavior: HitTestBehavior.opaque,
              onTap: tap,
              child: spinner,
            ),
    );
  }

  Widget _page(BuildContext context, AppLocalizations l, ImageCard card) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final Size viewport = c.biggest;
        final Size fit = ViewerZoom.fitted(_intrinsic(card), viewport);
        if (widget.active) widget.zoom.layout(viewport, fit);
        final bool odd = widget.quarterTurns.isOdd;
        final Size box = odd ? viewport.flipped : viewport;
        final Widget picture = SizedBox.fromSize(
          size: box,
          child: _picture(l, card, box),
        );
        final Widget rotated = Center(
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: AnimatedRotation(
              turns: widget.quarterTurns / 4,
              duration: StashMotion.of(context, StashTokens.durState),
              curve: StashTokens.easeEmphasized,
              child: picture,
            ),
          ),
        );
        // D99: a photo pulled toward the grid (pinch in, swipe down)
        // follows the fingers on top of its zoom.
        final Widget shown = widget.active
            ? ValueListenableBuilder<ViewerPull>(
                valueListenable: widget.zoom.pull,
                builder:
                    (BuildContext context, ViewerPull pull, Widget? child) =>
                        Transform(
                          key: const ValueKey<String>('viewer-pull'),
                          transform: pull.matrix(viewport),
                          child: child,
                        ),
                child: ValueListenableBuilder<ViewerTransform>(
                  valueListenable: widget.zoom,
                  builder:
                      (
                        BuildContext context,
                        ViewerTransform t,
                        Widget? child,
                      ) => Transform(
                        transform: widget.zoom.drawn.matrix(viewport),
                        child: child,
                      ),
                  child: rotated,
                ),
              )
            : rotated;
        return RestartScaleGesture(
          restart: (List<int> pointers) {
            // OC46: the page's scale recognizer was rejected when the pager
            // claimed the first finger; a second finger means a pinch, so re-track
            // both pointers and try again.
            _scale?.unlock(pointers);
          },
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (PointerDownEvent e) => _fingers.add(e.pointer),
            onPointerUp: (PointerUpEvent e) => _fingerUp(e.pointer),
            onPointerCancel: (PointerCancelEvent e) => _fingerUp(e.pointer),
            child: RawGestureDetector(
              key: ValueKey<String>('viewer-page-${card.id}'),
              behavior: HitTestBehavior.opaque,
              gestures: <Type, GestureRecognizerFactory>{
                _PinchRecognizer:
                    GestureRecognizerFactoryWithHandlers<_PinchRecognizer>(
                      _PinchRecognizer.new,
                      (_PinchRecognizer i) {
                        _scale = i;
                        i
                          ..onStart = widget.active
                              ? widget.zoom.scaleStart
                              : null
                          ..onUpdate = widget.active
                              ? widget.zoom.scaleUpdate
                              : null
                          ..onEnd = widget.active ? widget.zoom.scaleEnd : null;
                      },
                    ),
              },
              child: ClipRect(child: shown),
            ),
          ),
        );
      },
    );
  }

  Widget _picture(AppLocalizations l, ImageCard card, Size box) {
    final String? url = card.imageUrl;
    if (card.isVideo) {
      final Widget poster = ViewerImage(
        loader: widget.loader,
        imageUrl: null,
        thumbnailUrl: card.thumbnailUrl,
        box: box,
        placeholderSeed: 'image-${card.id}',
      );
      // Only the page on screen plays; its neighbors show the poster.
      if (!widget.active) return poster;
      return ViewerClip(
        key: ValueKey<String>('viewer-clip-${card.id}'),
        id: card.id,
        url: url,
        poster: poster,
        loop: widget.clipLoop,
        onEvent: widget.onClip,
      );
    }
    if (url == null || url.isEmpty) {
      // D150.5: no "This image has no file" text: the thumbnail (or the
      // placeholder) stays, like a page still loading.
      return ViewerImage(
        key: const ValueKey<String>('viewer-no-file'),
        loader: widget.loader,
        imageUrl: null,
        thumbnailUrl: card.thumbnailUrl,
        box: box,
        placeholderSeed: 'image-${card.id}',
      );
    }
    return MaybeColorFiltered(
      key: const ValueKey<String>('viewer-color-filter'),
      matrix: widget.active ? widget.colorMatrix : null,
      child: ViewerImage(
        key: ValueKey<String>('viewer-image-${card.id}'),
        loader: widget.loader,
        imageUrl: url,
        thumbnailUrl: card.thumbnailUrl,
        box: box,
        placeholderSeed: 'image-${card.id}',
        detailFactor: widget.active ? _detail : 1,
        onStatus: _onStatus,
      ),
    );
  }
}

/// Lets an ancestor (the viewer's second-finger listener, OC46) unlock the
/// page's pinch after the pager has claimed the first finger.
class RestartScaleGesture extends InheritedWidget {
  const RestartScaleGesture({
    super.key,
    required this.restart,
    required super.child,
  });

  final void Function(List<int> pointers) restart;

  static RestartScaleGesture? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RestartScaleGesture>();

  @override
  bool updateShouldNotify(RestartScaleGesture oldWidget) => false;
}

/// [ScaleGestureRecognizer] that can be re-armed after the pager rejected it,
/// so a second finger turns a claimed swipe into a pinch (OC46).
class _PinchRecognizer extends ScaleGestureRecognizer {
  /// Re-tracks [pointers] (its routes were removed when the pager won the
  /// arena) and forces this recognizer into the started state.
  void unlock(List<int> pointers) {
    for (final int p in pointers) {
      startTrackingPointer(p);
      acceptGesture(p);
    }
  }
}
