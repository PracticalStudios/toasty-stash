import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart'
    show
        OpenPageRoute,
        PageOpenMotion,
        PageOpenStyle,
        StashMotion,
        TappedThumbnail,
        TappedThumbnailRecord;
import '../../feed/ui/feed_theater_motion.dart'
    show TheaterOrigin, TheaterRoute;
import '../../player/ui/player_route.dart' show overlayTransition;
import '../data/image_list_ref.dart';
import '../data/viewer_open.dart';
import 'image_viewer_screen.dart';

export 'image_viewer_screen.dart' show ViewerSeed;

/// Opens the viewer at [list]'s position as a full-screen overlay above the
/// whole shell (INFORMATION-ARCHITECTURE §2: media overlays hide the bar
/// and rail and return to the exact page below on close). The route is
/// restorable: its argument is the list reference, so after process death
/// the viewer comes back on the same image of the same list.
///
/// Opened by a card tap, the viewer comes in the way a Feed video goes
/// fullscreen (D83.1 B): the whole viewer fades and scales in from the
/// card in 100 ms, in one piece, over the page it was opened from; close
/// runs it back ([PageOpenMotion]). Rotating during the open is harmless
/// (review r2 N1).
///
/// D99: with [grid] the viewer opens in grid mode (a Feed gallery post set
/// to "Grid"), growing out of [origin] (the post's media) in 160 ms and
/// shrinking back into it on close, over the Feed ([TheaterRoute]); the
/// grid bar shows [title]. [seed] (the post's collage photos) draws the
/// first page before the list is read; [onSingle] runs when a photo is
/// opened from the grid. The mode, the list and the grid page are
/// restored after process death; [origin], [seed] and [onSingle] are not.
/// [slideshow] (D260) starts the viewer's slideshow once the list is read
/// (not restored either).
void openImageViewer(
  BuildContext context,
  ImageListRef list, {
  bool grid = false,
  String? title,
  TheaterOrigin? origin,
  ViewerSeed? seed,
  VoidCallback? onSingle,
  bool slideshow = false,
}) {
  _pending = _PendingOpen(
    tapped: TappedThumbnail.take(),
    origin: origin,
    seed: seed,
    onSingle: onSingle,
    slideshow: slideshow,
  );
  try {
    Navigator.of(context, rootNavigator: true).restorablePush<void>(
      _imageViewerRoute,
      arguments: ViewerOpen(list, grid: grid, title: title).encode(),
    );
  } finally {
    _pending = null;
  }
}

/// What the open now hands the route builder, which the push calls at
/// once (a restored route has none).
class _PendingOpen {
  const _PendingOpen({
    required this.tapped,
    required this.origin,
    required this.seed,
    required this.onSingle,
    required this.slideshow,
  });

  final TappedThumbnailRecord? tapped;
  final TheaterOrigin? origin;
  final ViewerSeed? seed;
  final VoidCallback? onSingle;
  final bool slideshow;
}

_PendingOpen? _pending;

@pragma('vm:entry-point')
Route<void> _imageViewerRoute(BuildContext context, Object? arguments) {
  final ViewerOpen open =
      ViewerOpen.decode(arguments is String ? arguments : null) ??
      ViewerOpen(ImageListRef.single(''));
  final _PendingOpen? pending = _pending;
  _pending = null;
  final TappedThumbnailRecord? tapped = pending?.tapped;
  Widget screen(BuildContext context) => ImageViewerScreen(
    list: open.list,
    grid: open.grid,
    title: open.title,
    seed: pending?.seed,
    onSingle: pending?.onSingle,
    slideshow: pending?.slideshow ?? false,
    // Black-blip fix: the card's picture under the first page until it
    // paints its own (single view only; the grid draws its own cells).
    standIn: open.grid ? null : tapped?.image,
  );
  if (open.grid) {
    // D99: grid mode grows out of the Feed post like the theater did, the
    // Feed painted under it.
    return TheaterRoute<void>(
      settings: const RouteSettings(name: imageViewerRouteName),
      builder: screen,
      origin: pending?.origin,
      reduceMotion: StashMotion.reduced(context),
    );
  }
  // OpenPageRoute: the grid stays painted under the viewer until it is
  // in.
  return OpenPageRoute<void>(
    settings: const RouteSettings(name: imageViewerRouteName),
    transitionDuration: tapped == null
        ? StashTokens.durPop
        : PageOpenStyle.pop.duration,
    reverseTransitionDuration: tapped == null
        ? StashTokens.durState
        : PageOpenStyle.pop.duration,
    transitionsBuilder: tapped == null
        ? overlayTransition
        : (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            return PageOpenMotion(
              animation: animation,
              style: PageOpenStyle.pop,
              origin: tapped.rect,
              originWindow: tapped.window,
              child: child,
            );
          },
    pageBuilder: screen,
  );
}

/// Name of the viewer overlay route (tests and route observers).
const String imageViewerRouteName = 'image-viewer';

/// `/browse/image/<id>?list=<token>` as a route (deep links, entity links
/// that go through the router): the same full-screen overlay as a tap in a
/// list — on the root navigator above the shell, so no bar or rail shows,
/// with the overlay transition. `list` is an [ImageListRef] token; without
/// it the image opens alone.
GoRoute imageViewerOverlayRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
    GoRoute(
      path: 'image/:id',
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (BuildContext context, GoRouterState state) {
        final String id = state.pathParameters['id'] ?? '';
        final ImageListRef list =
            ImageListRef.decode(
              state.uri.queryParameters['list'],
              imageId: id,
            ) ??
            ImageListRef.single(id);
        return CustomTransitionPage<void>(
          key: state.pageKey,
          name: imageViewerRouteName,
          restorationId: 'image-viewer-$id',
          transitionDuration: StashTokens.durPop,
          reverseTransitionDuration: StashTokens.durState,
          transitionsBuilder: overlayTransition,
          child: ImageViewerScreen(list: list),
        );
      },
    );
