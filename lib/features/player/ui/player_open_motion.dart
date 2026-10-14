/// How the player page opens (owner picks D83.1 / D83.3, repair r2 of
/// D71.5; [PageOpenMotion]):
///
/// * a Feed tap (fullscreen, the card's live player handed over): the
///   fullscreen page itself fades and scales in from the card in 100 ms,
///   in one piece, with the handed-over player playing on it from its
///   first frame (D83.1 B);
/// * any other opening (a Home or Browse card, Up next, a link): the whole
///   watch page — player with the card's picture as its poster, title,
///   Up next with its card slots — slides up as one panel in 160 ms
///   (D83.3 C).
///
/// Close runs the same motion back; reduced motion is instant. The
/// widgets around the page never change with the window size, so a
/// rotation during the open changes nothing but the pop's focal point
/// (review r2 N1).
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/ui.dart' show OpenPageRoute, PageOpenMotion, PageOpenStyle;
import 'player_launch.dart';

/// The open motion of a player page opened by [launch].
PageOpenStyle playerOpenStyle(PlayerLaunch? launch) =>
    (launch?.fullscreen ?? false) ? PageOpenStyle.pop : PageOpenStyle.slide;

/// Route transition of the player page opened by [launch].
RouteTransitionsBuilder playerOpenTransitions(PlayerLaunch? launch) {
  final PageOpenStyle style = playerOpenStyle(launch);
  return (
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return PageOpenMotion(
      animation: animation,
      style: style,
      origin: launch?.origin,
      originWindow: launch?.window,
      child: child,
    );
  };
}

/// The player route's page: a [CustomTransitionPage] whose route keeps
/// the page below painted while the open is still moving
/// ([OpenPageRoute]).
class PlayerTransitionPage<T> extends CustomTransitionPage<T> {
  const PlayerTransitionPage({
    required super.child,
    required super.transitionsBuilder,
    super.transitionDuration,
    super.reverseTransitionDuration,
    super.opaque,
    super.key,
    super.restorationId,
  });

  @override
  Route<T> createRoute(BuildContext context) {
    late final OpenPageRoute<T> route;
    CustomTransitionPage<T> page() => route.settings as CustomTransitionPage<T>;
    route = OpenPageRoute<T>(
      settings: this,
      pageOpaque: opaque,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      pageBuilder: (BuildContext _) => page().child,
      transitionsBuilder: (
        BuildContext c,
        Animation<double> a,
        Animation<double> s,
        Widget child,
      ) => page().transitionsBuilder(c, a, s, child),
    );
    return route;
  }
}
