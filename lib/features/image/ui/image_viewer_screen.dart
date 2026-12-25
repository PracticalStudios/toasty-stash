import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show DoubleTapGestureRecognizer, TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/session/server_back.dart';
import '../../../app/session/server_session.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart';
import '../../../ui/media/media_decode_memory.dart';
import '../../../data/models/settings/server_settings.dart' show SettingTarget;
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../data/repos/settings/settings_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../app/session/session_providers.dart';
import '../../../ui/ui.dart';
import '../../home/ui/item_open.dart' show entityLocation;
import '../../browse/domain/criterion.dart';
import '../../browse/domain/criterion_modifier.dart';
import '../../browse/domain/filter_entity.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/domain/sort.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/state/browse_query.dart';
import '../../common/detail/detail_loading.dart'
    show detailSessionOpeningProvider;
import '../../connection/auth_recovery.dart';
import '../../edit/data/edit_source.dart' show EditPick;
import '../../edit/ui/edit_entry.dart';
import '../../edit/ui/link_picker.dart' show showLinkPicker;
import '../../edit/ui/tag_picker.dart' show editItemTags;
import '../../entities/domain/entity_related.dart' show relatedListLocation;
import '../../browse/ui/browse_sheet.dart' show showBrowseSheet;
import '../../browse/ui/browse_strings.dart';
import '../../feed/domain/feed_album_layout.dart'
    show feedGridSizes, resolvedGridSize;
import '../../feed/engine/feed_engine.dart' show FeedSettings;
import '../../feed/state/feed_controller.dart'
    show FeedControllerControls, feedControllerProvider;
import '../../foryou/state/foryou_settings.dart' show forYouSettingsProvider;
import '../../settings/prefs/app_preferences.dart'
    show PreloadImages, galleryLineTopProvider, preloadImagesProvider;
import '../../settings/state/settings_providers.dart'
    show
        LoadedServerSettings,
        serverSettingsProvider,
        settingsRepositoryFactoryProvider;
import '../data/image_list_ref.dart';
import '../data/image_source.dart';
import '../domain/image_color_filter.dart' show ImageColorFilter;
import '../domain/slideshow_delay.dart';
import '../domain/viewer_zoom.dart';
import '../state/image_paged_list.dart';
import '../state/image_slideshow.dart';
import '../data/image_filter_store.dart';
import '../state/image_filter_controller.dart';
import '../state/image_viewer_controller.dart';
import '../state/screen_wake.dart';
import '../state/slideshow_delay_row.dart';
import '../state/viewer_zoom_controller.dart';
import 'image_filter_sheet.dart';
import 'image_overlay.dart';
import 'image_sheets.dart';
import 'viewer_clip.dart';
import 'viewer_counter.dart';
import 'viewer_flight.dart';
import 'viewer_grid.dart';
import 'viewer_grid_cell.dart';
import 'viewer_fade_out.dart';
import 'viewer_image.dart';
import 'viewer_keys.dart';
import 'viewer_open_stand_in.dart';
import 'viewer_page.dart';
import 'viewer_preloader.dart';
import 'viewer_scrub_photo.dart';

part 'image_viewer_actions.dart';
part 'image_viewer_body.dart';
part 'image_viewer_modes.dart';

/// Full-screen image viewer (P3.1, D27: fork `ImagePage` swipe gallery,
/// adapted from TV to touch; D-pad and keyboard kept for tablets).
///
/// * Swipe left / right moves through the list it was opened from (a
///   gallery, a Browse list, or a single image); the list is read a page
///   at a time around the current image.
/// * Tap shows / hides the details overlay; double tap zooms in at the tap
///   or back to fit; pinch zooms 1–5×; one finger pans a zoomed image.
///   While zoomed or while the overlay is open the pager does not swipe.
/// * Back (system gesture, Escape) first closes the overlay, then returns a
///   zoomed image to fit, then closes the viewer.
/// * Rotation / window resize keep the current image and its rotation and
///   return the zoom to fit; moving to another image resets zoom and
///   rotation.
/// * The list reference, the current position, the overlay and the
///   rotation survive process death (restoration bucket), and so do the
///   mode and the grid page (D99).
/// * D99: a gallery's photos also have a grid mode (the Feed's theater);
///   see `image_viewer_modes.dart`.
class ImageViewerScreen extends ConsumerStatefulWidget {
  const ImageViewerScreen({
    super.key,
    required this.list,
    this.grid = false,
    this.title,
    this.seed,
    this.onSingle,
    this.standIn,
    this.slideshow = false,
  });

  /// The slideshow starts once the list is read (D260; not restored).
  final bool slideshow;

  final ImageListRef list;

  /// Opens in grid mode (D99; a Feed gallery post set to "Grid").
  final bool grid;

  /// The grid bar's title (the gallery's).
  final String? title;

  /// The gallery's first photos already on hand (not restored).
  final ViewerSeed? seed;

  /// A photo was opened from the grid (the Feed counts the gallery as
  /// opened; not restored).
  final VoidCallback? onSingle;

  /// The tapped card's painted picture, drawn under the first page until
  /// that page shows its own ([ViewerOpenStandIn]; not restored).
  final ImageProvider<Object>? standIn;

  @override
  ConsumerState<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends ConsumerState<ImageViewerScreen>
    with RestorationMixin, TickerProviderStateMixin {
  final RestorableStringN _savedRef = RestorableStringN(null);
  final RestorableBool _overlay = RestorableBool(false);
  final RestorableInt _turns = RestorableInt(0);

  /// D99: grid mode on screen; single mode returns to the grid (it was
  /// shown); the grid page last on screen (-1: the current photo's).
  late final RestorableBool _grid = RestorableBool(widget.grid);
  late final RestorableBool _gridBelow = RestorableBool(widget.grid);
  final RestorableInt _gridPage = RestorableInt(-1);

  /// The move between the modes in progress ([ViewerFlight]).
  ViewerFlight? _flight;

  /// False while a move to the grid waits for its photo's first paint (the
  /// single view stays drawn); [_holdTimer] ends a wait that never ends.
  bool _flightPainted = true;
  Timer? _holdTimer;
  late final AnimationController _flightCtl = AnimationController(vsync: this)
    ..addStatusListener(_flightStatus);
  late final Animation<double> _flightT = CurvedAnimation(
    parent: _flightCtl,
    curve: ViewerModeMotion.curve,
  );

  /// A pinch out on a grid photo is drawing it ([_flight] follows the
  /// fingers), grown from [_pinchCell].
  bool _pinchHero = false;

  /// The pinched photo's rect and ground as the fingers move (D99 r1 P2-3:
  /// only the moving photo repaints).
  final ValueNotifier<ViewerFlight?> _pinchLive = ValueNotifier<ViewerFlight?>(
    null,
  );

  /// Back during the open is running the photo back into its cell (P3-3).
  bool _reversing = false;
  Rect? _pinchCell;

  /// A grid photo tapped while its list page was still being read: it
  /// opens when the page arrives ([_openPendingCell]).
  int? _pendingCell;
  GlobalKey<ViewerGridState> _gridKey = GlobalKey<ViewerGridState>();

  /// Grid settings changed in the grid's Options this visit.
  int? _gridSizeOverride;
  bool? _fullResOverride;

  late final ViewerZoomController _zoom = ViewerZoomController(vsync: this);
  late final ImageSlideshow _slideshow = ImageSlideshow(advance: _advance)
    ..onEnded = _onSlideshowEnded;

  /// D160 Q3 A: the glass menu's slideshow delay row; a changed value is
  /// saved to the shared server setting.
  late final SlideshowDelayRowController _delayRow =
      SlideshowDelayRowController()
        ..onCommit = (int s) => unawaited(_saveDelay(s));

  /// A delay just chosen in the viewer, shown and used until the server's
  /// settings read back (null: the server's value).
  int? _pendingDelay;

  /// The delay (seconds) in use, as of the last build.
  int _delayNow = SlideshowDelay.fallback;

  /// The screen stays on only while the slideshow runs (D27, fork parity).
  late final SlideshowWakeLock _wake;
  final ViewerKeys _keys = ViewerKeys();
  final ViewerPreloader _preloader = ViewerPreloader();
  final FocusNode _focus = FocusNode(debugLabel: 'image-viewer');

  ImageViewerController? _ctl;
  ImageFilterController? _filterCtl;
  ImageSource? _source;
  PageController? _pager;
  int _pagerGeneration = -1;
  int _direction = 1;
  bool _wasZoomed = false;

  /// Fingers currently down on the viewer (OC46): two or more mean a pinch,
  /// which must never be taken for a page swipe.
  int _pointers = 0;

  /// The pointers behind [_pointers], to re-arm the page's pinch (OC46).
  final Set<int> _downPointers = <int>{};

  /// Where the photo's double tap went down (pager coordinates, which are
  /// the page's: every page fills the pager).
  Offset _doubleTapAt = Offset.zero;

  /// D89 G1: the image the gallery line is scrubbing to (the photo shows
  /// it, [ViewerScrubPhoto]); null when no line gesture is choosing.
  final ValueNotifier<int?> _scrubPhoto = ValueNotifier<int?>(null);

  /// D196: the photo the slideshow's crossfade fades out ([ViewerFadeOut]).
  final ValueNotifier<ViewerFadeRequest?> _fadeOut =
      ValueNotifier<ViewerFadeRequest?>(null);

  /// Pinged when a saved filter of an image the scrub photo showed became
  /// known (F5), so the thumbnail takes it on.
  final ScrubRefresh _scrubRefresh = ScrubRefresh();

  /// [ImageViewerScreen.standIn] while the first page has no picture of
  /// its own yet, and the index it stands in for (set at the first ready
  /// build). [_standInEnd] drops it once the full image has faded in.
  ImageProvider<Object>? _standIn;
  int? _standInAt;
  Timer? _standInEnd;

  @override
  String? get restorationId => 'image-viewer';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_savedRef, 'list');
    registerForRestoration(_overlay, 'overlay');
    registerForRestoration(_turns, 'turns');
    registerForRestoration(_grid, 'grid');
    registerForRestoration(_gridBelow, 'gridBelow');
    registerForRestoration(_gridPage, 'gridPage');
  }

  @override
  void initState() {
    super.initState();
    _zoom
      ..addListener(_onZoom)
      ..onPullEnd = _onPullEnd;
    _zoom.pull.addListener(_onPull);
    _slideshow.addListener(_rebuild);
    _wake = SlideshowWakeLock(
      _slideshow,
      ref.read(screenWakeHoldsProvider).hold(),
    );
    _standIn = widget.grid ? null : widget.standIn;
  }

  @override
  void dispose() {
    _standInEnd?.cancel();
    _holdTimer?.cancel();
    _zoom.pull.removeListener(_onPull);
    _zoom
      ..removeListener(_onZoom)
      ..dispose();
    _flightCtl.dispose();
    _pinchLive.dispose();
    _wake.dispose();
    _slideshow
      ..removeListener(_rebuild)
      ..dispose();
    _delayRow
      ..onCommit = null
      ..dispose();
    _ctl
      ?..removeListener(_onController)
      ..dispose();
    _filterCtl
      ?..removeListener(_rebuild)
      ..dispose();
    _pager?.dispose();
    _preloader.clear();
    // The re-kept grid fulls go with the viewer (blip round 19).
    MediaDecodeMemory.evictKept();
    _scrubPhoto.dispose();
    _fadeCap?.cancel();
    _fadeOut.dispose();
    _scrubRefresh.dispose();
    _focus.dispose();
    _savedRef.dispose();
    _overlay.dispose();
    _turns.dispose();
    _grid.dispose();
    _gridBelow.dispose();
    _gridPage.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// [setState] for the part file's extension.
  void _rebuildWith(VoidCallback fn) => setState(fn);

  /// A pull starting or ending shows / drops the grid under the photo.
  bool _pulled = false;
  void _onPull() {
    final bool p = _zoom.pull.value.active;
    if (p != _pulled) {
      _pulled = p;
      _rebuild();
    }
  }

  void _flightStatus(AnimationStatus s) {
    final ViewerFlight? f = _flight;
    if (f == null) return;
    if (s == AnimationStatus.dismissed && _reversing) {
      // Back during the open: the photo is in its cell again (P3-3).
      _reversing = false;
      _flight = null;
      _preloader.clear();
      _rebuild();
      return;
    }
    if (s != AnimationStatus.completed) return;
    _flight = null;
    _flightLanded(f);
  }

  /// The single pager is made again at the current photo (mode change).
  void _dropPager() {
    final PageController? old = _pager;
    _pager = null;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  void _onZoom() {
    final bool z = _zoom.isZoomed;
    if (z != _wasZoomed) {
      _wasZoomed = z;
      if (z) _dropStandIn();
      _rebuild();
    }
  }

  /// Color filters of the image on screen, saved per image and gallery on
  /// this device for the active server (fork image filters).
  ImageFilterController get _filters => _filterCtl ??= ImageFilterController(
    store: ref.read(imageFilterStoreProvider),
    galleryId: _startList.galleryId,
  )..addListener(_rebuild);

  /// The list to open: the restored one when there is one.
  ImageListRef get _startList =>
      ImageListRef.decode(_savedRef.value) ?? widget.list;

  ImageViewerController? _controllerFor(ImageSource? source) {
    if (source == null) return _ctl;
    final ImageViewerController? existing = _ctl;
    if (existing != null) {
      if (!identical(source, _source)) existing.rebind(source);
      _source = source;
      return existing;
    }
    _source = source;
    final ImageViewerController c = ImageViewerController(
      source: source,
      list: _startList,
    )..addListener(_onController);
    _ctl = c;
    unawaited(c.start());
    return c;
  }

  /// [ImageViewerScreen.slideshow] still to start.
  late bool _slideshowDue = widget.slideshow;

  void _onController() {
    final ImageViewerController? c = _ctl;
    if (c == null || !mounted) return;
    final String encoded = c.currentRef.encode();
    final bool ready = c.images.phase == ImageListPhase.ready;
    if (ready && _savedRef.value != encoded) {
      _savedRef.value = encoded;
    }
    // Before the list is read there is no next photo to move to.
    if (ready && _slideshowDue) {
      _slideshowDue = false;
      _slideshow.start();
    }
    // N1: opened straight on a photo in single mode (First image, a gallery
    // card, a restore), read the grid page holding it as soon as the list is
    // ready, so a pinch in has its cell.
    if (ready && !_grid.value) _ensureGridPage(c);
    if (ready && _standIn != null) {
      _standInAt ??= c.index;
      _dropStandInIfMoved(c);
    }
    // N2: a flight that fell back to the center re-aims at the real cell once
    // that page has arrived.
    _reaimFlight(c);
    _openPendingCell(c);
    final ImageCard? current = c.current;
    if (current != null) unawaited(_filters.show(current.id));
    _rebuild();
  }

  // ------------------------------------------------------------ paging

  void _onPageChanged(int i) {
    final ImageViewerController? c = _ctl;
    if (c == null) return;
    _direction = i >= c.index ? 1 : -1;
    // Another image: the close fades instead of shrinking into the card
    // the viewer opened from (review r1 P3-3).
    if (i != c.index) PageOpenMotion.leaveOrigin(context);
    _zoom.reset(animate: false);
    if (_turns.value != 0) _turns.value = 0;
    c.settle(i);
    _dropStandInIfMoved(c);
    _slideshow
      ..clipCleared()
      ..pulse();
    _schedulePreload();
    // D99 r1 P2-2: the grid page holding this photo stays readable.
    _ensureGridPage(c);
  }

  void _schedulePreload() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ImageViewerController? c = _ctl;
      if (!mounted || c == null) return;
      _preloader.settle(
        context: context,
        images: c.images,
        index: c.index,
        direction: _direction,
        loader: ref.read(sessionImageLoaderProvider),
        box: MediaQuery.sizeOf(context),
        neighbors: ref.read(preloadImagesProvider) != PreloadImages.off,
      );
    });
  }

  /// Moves [delta] images; false (and a toast) at either end.
  bool _go(int delta, {bool crossfade = false}) {
    final ImageViewerController? c = _ctl;
    final PageController? pager = _pager;
    if (c == null || pager == null || !pager.hasClients) return false;
    final int target = c.index + delta;
    if (!crossfade) _endFade(cut: true);
    if (target < 0 || target >= c.images.length) {
      final AppLocalizations l = AppLocalizations.of(context);
      showStashToast(
        context,
        message: target < 0 ? l.imageAtStart : l.imageAtEnd,
      );
      return false;
    }
    if (StashMotion.reduced(context)) {
      pager.jumpToPage(target);
    } else if (crossfade && _canCrossfade(c, target)) {
      _crossfadeTo(pager, c.images.itemAt(c.index)!, target);
    } else {
      unawaited(
        pager.animateToPage(
          target,
          duration: StashTokens.durPush,
          curve: StashTokens.easeSheet,
        ),
      );
    }
    return true;
  }

  bool _advance() {
    final ImageViewerController? c = _ctl;
    if (c == null || c.index + 1 >= c.images.length) return false;
    // D196 Q1 B: an automatic advance crossfades; swiping by hand and the
    // arrow keys still slide ([_go] without [crossfade]).
    return _go(1, crossfade: true);
  }

  /// D196: whether the photo on screen can be faded out as drawn: a still
  /// photo with a file, fitted (not zoomed, not turned), advancing to a
  /// still with a file as well. A clip plays through the player and a page
  /// without a file never reports a picture (B3): neither may sit under the
  /// held old photo, so they take the plain slide.
  bool _canCrossfade(ImageViewerController c, int to) {
    final ImageCard? card = c.images.itemAt(c.index);
    final String? url = card?.imageUrl;
    final ImageCard? next = c.images.itemAt(to);
    final String? nextUrl = next?.imageUrl;
    return card != null &&
        !card.isVideo &&
        url != null &&
        url.isNotEmpty &&
        next != null &&
        !next.isVideo &&
        nextUrl != null &&
        nextUrl.isNotEmpty &&
        !_zoom.isZoomed &&
        _turns.value == 0 &&
        // At rest: no finger down, no pull toward the grid, no move of the
        // pager; otherwise the old slide continues from where the photo is
        // (no frame jumps).
        _pointers == 0 &&
        !_zoom.pull.value.active &&
        _pager != null &&
        _pager!.hasClients &&
        ((_pager!.page ?? -1) - c.index).abs() < 0.001;
  }

  /// D196: the photo on screen stays, at full quality (the very decode its
  /// page painted, from the image cache), on the fade layer while the pager
  /// jumps to [to]; the layer then fades out over
  /// [StashTokens.durImageFade], the new photo showing through. A photo
  /// that is not ready on the layer means a plain cut, never a thumbnail.
  void _crossfadeTo(PageController pager, ImageCard from, int to) {
    final SessionImageLoader? loader = ref.read(sessionImageLoaderProvider);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    _fadeOut.value = ViewerFadeRequest(
      imageOf: (Size box) =>
          viewerDecodeProvider(loader, from.imageUrl, box, dpr),
      matrix: _filters.current.matrix(),
    );
    final ViewerFadeRequest request = _fadeOut.value!;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _fadeOut.value != request) return;
      // [painted] was set while the layer built in the frame just drawn.
      if (!request.painted || !pager.hasClients) {
        if (pager.hasClients) pager.jumpToPage(to);
        _endFade(cut: true);
        return;
      }
      // Hold the old photo up, opaque, until the new page reports its full
      // image shown ([_onStatus]); a wait that runs out ends in a cut.
      _fadeHold = request;
      _fadeCap = Timer(_fadeWait, () => _endFade(cut: true));
      pager.jumpToPage(to);
    });
  }

  /// How long the old photo waits for the new one to show (D196).
  static const Duration _fadeWait = Duration(seconds: 2);
  ViewerFadeRequest? _fadeHold;
  Timer? _fadeCap;

  /// Lets the fade layer go: a fade, or at once when [cut].
  void _endFade({bool cut = false}) {
    _fadeCap?.cancel();
    _fadeCap = null;
    _fadeHold = null;
    final ViewerFadeRequest? r = _fadeOut.value;
    if (r == null) return;
    r.cut = cut;
    _fadeOut.value = null;
  }

  void _onSlideshowEnded() {
    if (!mounted) return;
    showStashToast(context, message: AppLocalizations.of(context).imageAtEnd);
  }

  void _onStatus(ViewerImageStatus s) {
    // B3: a picture that is gone, like one that showed, ends the wait; the
    // layer never sits out the 2 s cap for a page that has nothing coming.
    // B4: gone never painted its picture, so it is a cut, never a fade.
    if ((s == ViewerImageStatus.shown || s == ViewerImageStatus.gone) &&
        _fadeHold != null) {
      _endFade(cut: s == ViewerImageStatus.gone);
    }
    if (s == ViewerImageStatus.loading) {
      _slideshow.imageLoading();
    } else {
      _slideshow.imageShown();
      // D150: a page that is gone keeps the stand-in (the loading look);
      // only a shown picture ends it, after its fade.
      if (s == ViewerImageStatus.shown) _endStandIn(fade: true);
    }
  }

  /// The first page shows its own picture now: the open's stand-in goes,
  /// after the full image's fade-in ([fade]) so nothing shows through it.
  void _endStandIn({bool fade = false}) {
    if (_standIn == null || !mounted) return;
    if (!fade) {
      _standInEnd?.cancel();
      setState(() => _standIn = null);
      return;
    }
    if (_standInEnd != null) return;
    final Duration wait =
        StashMotion.of(context, StashTokens.durImageFade) +
        const Duration(milliseconds: 50);
    _standInEnd = Timer(wait, () {
      if (mounted && _standIn != null) setState(() => _standIn = null);
    });
  }

  /// Drops the stand-in at once (no setState: callers are listeners or
  /// event handlers that rebuild next).
  void _dropStandIn() {
    _standIn = null;
    _standInEnd?.cancel();
    _standInEnd = null;
  }

  /// The page moved off the one the stand-in stands for.
  void _dropStandInIfMoved(ImageViewerController c) {
    final int? at = _standInAt;
    if (_standIn != null && at != null && c.index != at) _dropStandIn();
  }

  /// The stand-in layer for the single view, or null when it is gone (the
  /// page changed, the photo was zoomed, the grid or a move is showing).
  Widget? _standInLayer(ImageViewerController c, Size window) {
    final ImageProvider<Object>? image = _standIn;
    if (image == null) return null;
    if (_flight != null) return null;
    return ViewerOpenStandIn(
      image: image,
      card: c.images.itemAt(c.index),
      window: window,
    );
  }

  void _onClip(ViewerClipEvent e) {
    _endStandIn();
    _onClipEvent(e);
  }

  void _onClipEvent(ViewerClipEvent e) => switch (e) {
    ViewerClipEvent.playing => _slideshow.clipPlaying(),
    ViewerClipEvent.ended => _slideshow.clipEnded(),
    ViewerClipEvent.failed => _slideshow.clipEnded(),
  };

  // ------------------------------------------------------------ overlay

  void _setOverlay(bool show) {
    if (_overlay.value == show) return;
    setState(() => _overlay.value = show);
    // The delay row goes with the menu (a moved value is saved).
    if (!show) _delayRow.collapse();
    show ? _slideshow.pause() : _slideshow.resume();
    if (!show) _focus.requestFocus();
  }

  // ------------------------------------------------------------ keys

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (_grid.value) return _gridKeyEvent(e);
    final ViewerKeyAction a = _keys.handle(
      e,
      zoomed: _zoom.isZoomed,
      overlay: _overlay.value,
    );
    const double pan = ViewerZoom.keyPanStep;
    switch (a) {
      case ViewerKeyAction.none:
        return KeyEventResult.ignored;
      case ViewerKeyAction.previous:
        _go(-1);
      case ViewerKeyAction.next:
        _go(1);
      case ViewerKeyAction.panLeft:
        _zoom.panBy(const Offset(pan, 0));
      case ViewerKeyAction.panRight:
        _zoom.panBy(const Offset(-pan, 0));
      case ViewerKeyAction.panUp:
        _zoom.panBy(const Offset(0, pan));
      case ViewerKeyAction.panDown:
        _zoom.panBy(const Offset(0, -pan));
      case ViewerKeyAction.zoomIn:
        _zoom.zoomBy(ViewerZoom.buttonStep);
      case ViewerKeyAction.zoomOut:
        _zoom.zoomBy(-ViewerZoom.buttonStep);
      case ViewerKeyAction.holdZoomIn:
        _zoom.zoomBy(ViewerZoom.holdStep, animate: false);
      case ViewerKeyAction.holdZoomOut:
        _zoom.zoomBy(-ViewerZoom.holdStep, animate: false);
      case ViewerKeyAction.resetZoom:
        _zoom.reset();
      case ViewerKeyAction.showOverlay:
        _setOverlay(true);
      case ViewerKeyAction.hideOverlay:
        _setOverlay(false);
      case ViewerKeyAction.close:
        unawaited(Navigator.of(context).maybePop());
    }
    // A handled key restarts the slideshow wait (fork pulseSlideshow).
    _slideshow.pulse();
    return KeyEventResult.handled;
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    _zoom.reduceMotion = StashMotion.reduced(context);
    _slideshow.interval = _slideshowInterval();
    final ImageViewerController? c = _controllerFor(
      ref.watch(imageSourceProvider),
    );
    _watchGridSettings();
    final bool gridOk = c != null && _gridAvailable(c);
    // D99: pinch in / swipe down on the fitted photo pull it to the grid.
    // With the details open (the tablet side pane leaves the photo in
    // reach) a swipe down closes them first and is not drawn; a pinch in
    // zooms as usual (D99 r1 P3-2).
    _zoom
      ..pullPinch = gridOk && !_grid.value && !_overlay.value
      ..pullDown = gridOk && !_grid.value
      ..pullQuiet = _overlay.value;
    final Widget body;
    if (c == null) {
      // D172 Q4 C: the session spinner waits 0.3 s, then stays 0.5 s.
      body = SpinnerGate(
        loading: ref.watch(detailSessionOpeningProvider),
        // D182 Q2 A: the spinner and "no server" crossfade.
        swap: true,
        spinner: const Center(child: StashSpinner()),
        builder: (BuildContext context) => StateBlock(
          key: const ValueKey<String>('viewer-no-server'),
          kind: StateBlockKind.empty,
          icon: Icons.dns_outlined,
          title: l.sceneNoServerTitle,
          message: l.sceneNoServerBody,
        ),
      );
    } else {
      _listenForEdits(c);
      // D57.7–8: a list that couldn't reach the server loads again,
      // quietly, once it answers.
      ref.listen<int>(serverBackCountProvider, (int? before, int now) {
        if (c.images.phase == ImageListPhase.error) {
          unawaited(c.images.retry());
        }
      });
      body = _content(context, l, c);
    }
    // Back steps one level: details, zoom, single, grid, out (D99.2).
    final bool toGrid = gridOk && _gridBelow.value;
    return PopScope(
      canPop: _grid.value
          ? _flight == null
          : !_overlay.value && !_zoom.isZoomed && !toGrid && _flight == null,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (didPop) return;
        // Back during the open runs the photo back into its cell (P3-3);
        // during a move to the grid (held or moving) it lands on the grid at
        // once (one press; a second press leaves the viewer).
        if (_flight != null) {
          if (!_reverseOpen()) _cutHold();
          return;
        }
        if (_grid.value) return;
        if (_overlay.value) {
          _setOverlay(false);
        } else if (_zoom.isZoomed) {
          _zoom.reset();
        } else if (toGrid) {
          _backToGrid();
        }
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Material(
            key: const ValueKey<String>('image-viewer'),
            // Neutral dark, not black (owner's uncommitted fork change: a
            // black screen before anything loads reads as a flash). The
            // grid draws its own ground over the page below (D99).
            color: _grid.value ? Colors.transparent : p.wall,
            // D182 Q2 A: no session and the viewer crossfade.
            child: StashStateSwap(phase: c == null, child: body),
          ),
        ),
      ),
    );
  }
}
