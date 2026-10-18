import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../ui/foundation/motion.dart';
import '../shell/window_class.dart';
import '../theme/tokens.dart';

/// D91.P1 / D182: one end-edge push and quarter-width outgoing drift.
/// Both curves reverse on Back; reduced motion has no transform.
Widget stashPushTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondary,
  Widget child,
) => _PushMotion(animation: animation, secondary: secondary, child: child);

/// Declarative pages retain their keys and restoration identities.
class StashPushPage<T> extends CustomTransitionPage<T> {
  StashPushPage({
    required BuildContext context,
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    this.instantOnWide = false,
    this.instant = false,
  }) : super(
         transitionDuration: instant
             ? Duration.zero
             : StashMotion.of(context, StashTokens.durPush),
         reverseTransitionDuration: StashMotion.of(context, StashTokens.durPop),
         transitionsBuilder: stashPushTransition,
       );

  /// On non-compact windows, when this page replaces a page showing the same
  /// screen type (two-pane Settings: one section after another, or after
  /// the Settings root), the change is in place: no incoming slide and no
  /// drift of the page under it, so the category pane stays where it is.
  /// Compact windows, and pushes over another tab's page, keep the D91 push.
  final bool instantOnWide;

  /// The page appears with no transition: the start gate's hop to the
  /// first destination (owner 2026-10-18, no slide at launch;
  /// `LaunchReveal.hopExtra`). Every other push keeps the D91 slide.
  final bool instant;

  @override
  Route<T> createRoute(BuildContext context) => _StashPageRoute<T>(this);
}

/// The route of a [StashPushPage]. It drifts out a quarter width only under
/// another D91 push. Under anything else (the player and its morph, the
/// image viewer, dialogs) it stays put: the shell page is a [StashPushPage],
/// and a shell parked a quarter width aside under the Watch page put the
/// mini window's dock target 97.5 dp off (D158 first dock).
class _StashPageRoute<T> extends PageRoute<T> {
  _StashPageRoute(StashPushPage<T> page) : super(settings: page);

  StashPushPage<T> get _page => settings as StashPushPage<T>;

  @override
  Color? get barrierColor => _page.barrierColor;

  @override
  String? get barrierLabel => _page.barrierLabel;

  @override
  bool get barrierDismissible => _page.barrierDismissible;

  @override
  Duration get transitionDuration => _page.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _page.reverseTransitionDuration;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  bool get opaque => _page.opaque;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      (nextRoute is StashPushRoute || nextRoute.settings is StashPushPage) &&
      !_instantHere(nextRoute);

  Route<dynamic>? _previous;

  @override
  void didChangePrevious(Route<dynamic>? previousRoute) {
    _previous = previousRoute;
    super.didChangePrevious(previousRoute);
  }

  /// See [StashPushPage.instantOnWide].
  bool get _inPlace {
    if (!_page.instantOnWide) return false;
    final RouteSettings? below = _previous?.settings;
    if (below is! Page<Object?>) return false;
    final Widget? under = below is CustomTransitionPage<Object?>
        ? below.child
        : null;
    if (under == null || under.runtimeType != _page.child.runtimeType) {
      return false;
    }
    final NavigatorState? nav = navigator;
    return nav != null && _wide(nav.context);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: _page.child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _inPlace
      // In place: only the drift under a later push remains.
      ? _page.transitionsBuilder(
          context,
          kAlwaysCompleteAnimation,
          secondaryAnimation,
          child,
        )
      : _page.transitionsBuilder(context, animation, secondaryAnimation, child);
}

/// Imperative/restorable pushes keep Material's route semantics, results,
/// fullscreen-dialog flag, and Hero support, with the same shared motion.
class StashPushRoute<T> extends MaterialPageRoute<T> {
  StashPushRoute({
    required BuildContext context,
    required super.builder,
    super.settings,
    super.fullscreenDialog,
    super.maintainState,
    super.requestFocus,
  }) : _push = StashMotion.of(context, StashTokens.durPush),
       _pop = StashMotion.of(context, StashTokens.durPop);

  final Duration _push;
  final Duration _pop;

  @override
  Duration get transitionDuration => _push;

  @override
  Duration get reverseTransitionDuration => _pop;

  // Material normally suppresses the previous page for fullscreen dialogs.
  // These are full-screen editors, but still use the paired D91 push.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      !_instantHere(nextRoute) &&
      (nextRoute is StashPushRoute ||
          nextRoute.settings is StashPushPage ||
          super.canTransitionTo(nextRoute));

  @override
  DelegatedTransitionBuilder get delegatedTransition =>
      (context, animation, secondary, allowSnapshotting, child) => child == null
      ? null
      : stashPushTransition(
          context,
          kAlwaysCompleteAnimation,
          secondary,
          child,
        );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => stashPushTransition(context, animation, secondaryAnimation, child);
}

class _PushMotion extends StatefulWidget {
  const _PushMotion({
    required this.animation,
    required this.secondary,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondary;
  final Widget child;

  @override
  State<_PushMotion> createState() => _PushMotionState();
}

class _PushMotionState extends State<_PushMotion> {
  late CurvedAnimation _incoming;
  late CurvedAnimation _outgoing;

  @override
  void initState() {
    super.initState();
    _incoming = _curve(widget.animation);
    _outgoing = _curve(widget.secondary);
  }

  static CurvedAnimation _curve(Animation<double> animation) => CurvedAnimation(
    parent: animation,
    curve: StashTokens.easeSheet,
    reverseCurve: StashTokens.easeSheet.flipped,
  );

  @override
  void didUpdateWidget(_PushMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _incoming.dispose();
      _incoming = _curve(widget.animation);
    }
    if (oldWidget.secondary != widget.secondary) {
      _outgoing.dispose();
      _outgoing = _curve(widget.secondary);
    }
  }

  @override
  void dispose() {
    _incoming.dispose();
    _outgoing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    textDirection: Directionality.of(context),
    position: StashMotion.reduced(context)
        ? const AlwaysStoppedAnimation<Offset>(Offset.zero)
        : Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(_incoming),
    child: SlideTransition(
      textDirection: Directionality.of(context),
      position: StashMotion.reduced(context)
          ? const AlwaysStoppedAnimation<Offset>(Offset.zero)
          : Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.25, 0),
            ).animate(_outgoing),
      child: widget.child,
    ),
  );
}

bool _wide(BuildContext context) =>
    classifyWindow(MediaQuery.sizeOf(context)) != WindowClass.compact;

/// True when [route] is a [StashPushPage.instantOnWide] page changing in
/// place, so the page under it must not drift.
bool _instantHere(TransitionRoute<dynamic> route) =>
    route is _StashPageRoute && route._inPlace;
