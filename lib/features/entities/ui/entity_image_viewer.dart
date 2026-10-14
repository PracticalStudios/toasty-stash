import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../ui/foundation/motion.dart';
import '../../../ui/media/stash_picture.dart';

/// Opens a header or banner image full screen (OC26): a black backdrop, the
/// picture with pinch-zoom, closed by a tap, system back or a downward
/// swipe. [heroTag] must match the `Hero` wrapped around the tapped image
/// so the picture flies out of the banner.
void openEntityImageViewer(
  BuildContext context, {
  required String url,
  required String heroTag,
  ImageProvider<Object>? standIn,
}) {
  Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: entityImageViewerRouteName),
      // D182 Q3 B: the black backdrop fades in under the flying picture and
      // out again as it flies back (close mirrors open). The route stays
      // opaque: while it moves the page below is still drawn (a route is
      // never opaque mid-transition), and once it has landed the page
      // below is not drawn. Reduced motion: no flight and no fade.
      transitionDuration: StashMotion.of(context, StashTokens.durPush),
      reverseTransitionDuration: StashMotion.of(context, StashTokens.durPop),
      pageBuilder: (_, _, _) =>
          EntityImageViewer(url: url, heroTag: heroTag, standIn: standIn),
    ),
  );
}

/// Name of the entity image overlay route (tests and route observers).
const String entityImageViewerRouteName = 'entity-image-viewer';

/// The full-screen view of one entity image: black, pinch-zoom 1–5×, a tap
/// anywhere or a downward swipe closes it. While zoomed the picture pans
/// instead, so a swipe only closes at fit.
class EntityImageViewer extends ConsumerStatefulWidget {
  const EntityImageViewer({
    super.key,
    required this.url,
    required this.heroTag,
    this.standIn,
  });

  final String url;
  final String heroTag;

  /// The opener's decode of the same picture (the performer card's, at
  /// its size; ux-motion r1 P2-8): drawn during the flight in, so no full
  /// decode lands while the page opens; the full picture is decoded once
  /// the route has settled and drawn over it as soon as it is ready.
  final ImageProvider<Object>? standIn;

  static const Key viewerKey = ValueKey<String>('entity-image-viewer');
  static const Key imageKey = ValueKey<String>('entity-image-viewer-image');

  @override
  ConsumerState<EntityImageViewer> createState() => _EntityImageViewerState();
}

class _EntityImageViewerState extends ConsumerState<EntityImageViewer> {
  final TransformationController _zoom = TransformationController();
  bool _zoomed = false;
  bool _closing = false;

  /// Whether the full picture is asked for yet (after the open).
  bool _full = false;
  Animation<double>? _route;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(_onZoom);
    _full = widget.standIn == null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_full) return;
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    final Animation<double>? a = route?.animation;
    if (a == null) {
      // No route (e.g. shown inline): nothing will complete; go straight to
      // full.
      _full = true;
      return;
    }
    if (!route!.offstage && a.isCompleted) {
      // On screen with its transition already over: go straight to full.
      _full = true;
      return;
    }
    // While a pushed route is offstage (its first frame) the animation is a
    // proxy over kAlwaysCompleteAnimation, so "completed" here only means the
    // route has not landed: listen and let the real controller finish the
    // transition before asking for the full picture.
    if (_route != null) return;
    _route = a..addStatusListener(_routeStatus);
  }

  void _routeStatus(AnimationStatus s) {
    if (s != AnimationStatus.completed || !mounted) return;
    _route?.removeStatusListener(_routeStatus);
    _route = null;
    setState(() => _full = true);
  }

  @override
  void dispose() {
    _route?.removeStatusListener(_routeStatus);
    _zoom
      ..removeListener(_onZoom)
      ..dispose();
    super.dispose();
  }

  void _onZoom() {
    final bool z = _zoom.value.getMaxScaleOnAxis() > 1.001;
    if (z != _zoomed) setState(() => _zoomed = z);
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).maybePop();
  }

  void _onDragEnd(DragEndDetails d) {
    if (_zoomed) return;
    if ((d.primaryVelocity ?? 0) > 250) _close();
  }

  @override
  Widget build(BuildContext context) {
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final ImageProvider<Object>? full = images?.provider(widget.url);
    final ImageProvider<Object>? standIn = widget.standIn;
    final ImageProvider<Object>? image = standIn != null && !_full
        ? standIn
        : full;
    final Widget picture = image == null
        ? const SizedBox.shrink()
        : SizedBox.expand(
            child: InteractiveViewer(
              transformationController: _zoom,
              minScale: 1,
              maxScale: 5,
              panEnabled: _zoomed,
              child: Center(
                // Step 2: claimed, asked for again quietly, no failure look
                // (D150: no "gone" toast either). Gapless: the stand-in stays
                // until the full picture's first frame; if the full picture
                // fails, the stand-in stays (endless loading at worst).
                child: StashPicture(
                  key: EntityImageViewer.imageKey,
                  image: image,
                  fit: BoxFit.contain,
                  failure: standIn == null
                      ? null
                      : (BuildContext c) =>
                            StashPicture(image: standIn, fit: BoxFit.contain),
                ),
              ),
            ),
          );
    return Scaffold(
      key: EntityImageViewer.viewerKey,
      backgroundColor: Colors.transparent,
      body: _Backdrop(
        route: StashMotion.reduced(context)
            ? null
            : ModalRoute.of(context)?.animation,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _close,
          onVerticalDragEnd: _onDragEnd,
          child: SafeArea(
            child: Hero(tag: widget.heroTag, child: picture),
          ),
        ),
      ),
    );
  }
}

/// The viewer's black ground (D182 Q3 B). It follows the route's own
/// animation: it fades in as the route opens, under the flying picture,
/// and out as it closes while the picture flies back (close mirrors open,
/// never instant). With no animation (reduced motion, or the viewer shown
/// outside a route) it is plain black.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.route, required this.child});

  final Animation<double>? route;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const Color black = StashTokens.playerBackground;
    final Animation<double>? a = route;
    if (a == null) return ColoredBox(color: black, child: child);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        FadeTransition(
          opacity: a,
          child: const ColoredBox(color: black),
        ),
        child,
      ],
    );
  }
}
