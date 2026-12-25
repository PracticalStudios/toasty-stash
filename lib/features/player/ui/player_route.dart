import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/tokens.dart';
import '../../playlists/state/playlist_playback.dart';
import '../mini/mini_player.dart';
import 'player_launch.dart';
import 'player_open_motion.dart';
import '../upnext/up_next_feed.dart';
import 'player_screen.dart';

/// Player overlay route (`/player/scene/:id?t=<seconds>`), above the
/// active destination stack so closing it returns to the exact page below
/// (INFORMATION-ARCHITECTURE §2–3).
GoRoute scenePlayerRoute() => GoRoute(
  path: AppRoutes.playerScenePattern,
  pageBuilder: (BuildContext context, GoRouterState state) {
    final String? t = state.uri.queryParameters['t'];
    final String id = state.pathParameters['id'] ?? '';
    // Growing out of the mini player (D52.8): no page transition, and the
    // app stays visible under the page while the video grows.
    final ProviderContainer c = ProviderScope.containerOf(
      context,
      listen: false,
    );
    final bool expanding = c.read(miniPlayerProvider).expandingTo(id);
    // D83.1 / D83.3: the tap that opened this page picks its motion
    // (fixed for this page, whatever later taps record).
    final PlayerLaunch? launch = c
        .read(playerLaunchesProvider)
        .forPage(state.pageKey, id);
    final Duration motion = playerOpenStyle(launch).duration;
    return PlayerTransitionPage<void>(
      key: state.pageKey,
      restorationId: 'player-scene-${state.pageKey.value}',
      opaque: !expanding,
      transitionDuration: expanding ? Duration.zero : motion,
      reverseTransitionDuration: motion,
      transitionsBuilder: playerOpenTransitions(launch),
      child: PlayerRouteBody(
        sceneId: id,
        startSeconds: t == null ? null : double.tryParse(t),
        askResume:
            state.uri.queryParameters[AppRoutes.playerResumeParam] ==
            AppRoutes.playerResumeAsk,
        fullscreen:
            state.uri.queryParameters[AppRoutes.playerFullscreenParam] == '1',
      ),
    );
  },
);

/// The player route's page: the [PlayerScreen] under the key that lets it
/// move to the mini player and back (D52.8, [MiniPlayerSlot]). It adopts
/// the mini player's screen when it opens for the docked scene with no
/// start point; any other scene replaces the mini player.
class PlayerRouteBody extends ConsumerStatefulWidget {
  const PlayerRouteBody({
    super.key,
    required this.sceneId,
    this.startSeconds,
    this.askResume = false,
    this.fullscreen = false,
  });

  final String sceneId;
  final double? startSeconds;
  final bool askResume;
  final bool fullscreen;

  @override
  ConsumerState<PlayerRouteBody> createState() => _PlayerRouteBodyState();
}

class _PlayerRouteBodyState extends ConsumerState<PlayerRouteBody>
    with RestorationMixin {
  /// This page has been on screen; read back after Android killed the app.
  final RestorableBool _opened = RestorableBool(false);

  /// The page is one the system restored, not one the user just opened.
  bool _restored = false;

  @override
  String? get restorationId => 'player';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_opened, 'opened');
    if (initialRestore) _restored = _opened.value;
    _opened.value = true;
  }

  late final MiniPlayerController _ctl = ref.read(miniPlayerProvider);
  late final MiniPlayerSlot _slot;

  /// The docked page was covered by a pushed page (its dock landed while
  /// that page was being opened, OC131); the empty route leaves by
  /// itself once it is on top again.
  bool _covered = false;

  /// The leave above is under way (no second pop while it animates).
  bool _leaving = false;

  /// This page handed its screen to the mini player: it never builds the
  /// screen again. A later expand takes the slot into a NEW route; this
  /// one may still be on its way out (its reverse transition, or covered
  /// by a pushed page), and building the slot's key here too would put
  /// the same [GlobalKey] in two places (expand under reduced motion
  /// right after a dock: "Multiple widgets used the same GlobalKey").
  bool _handedOff = false;

  @override
  void initState() {
    super.initState();
    // D260: a "Play all" tap's request belongs to the page it opened: held
    // by this page (a failed load can be retried), gone with it. A later
    // plain tap never finds it.
    final PlaylistPlayRequests requests = ref.read(
      playlistPlayRequestProvider.notifier,
    );
    final PlaylistPlayRequest? pending = requests.pendingList;
    final PlaylistPlayRequest? list = pending?.sceneId == widget.sceneId
        ? pending
        : null;
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => requests.drop(pending),
      );
    }
    final MiniPlayerSlot? adopted = widget.startSeconds == null && list == null
        ? _ctl.takeExpanding(widget.sceneId)
        : null;
    _slot =
        adopted ??
        MiniPlayerSlot(
          sceneId: widget.sceneId,
          // Each player has its own Up next list: a second player pushed
          // over this one (and popped again) never touches it, and the
          // list moves with the screen to the mini player and back.
          child: UpNextScope(
            upNextKey: UpNextKey(),
            child: PlayerScreen(
              sceneId: widget.sceneId,
              startSeconds: widget.startSeconds,
              askResume: widget.askResume,
              listRequest: list,
              fullscreen: widget.fullscreen,
              restored: () => _restored,
            ),
          ),
        );
    if (adopted == null && _ctl.docked != null) {
      // Another video while one is docked: it replaces the mini player
      // (closed after this frame; the pushed page already covers it).
      WidgetsBinding.instance.addPostFrameCallback((_) => _ctl.close());
    }
    _ctl.addListener(_changed);
    // The screen watches the scene's lookup from its first build: the
    // tap's hold on it (preparePlayerLaunch) can end after this frame.
    final PlayerLaunches launches = ref.read(playerLaunchesProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => launches.releaseHold());
  }

  @override
  void dispose() {
    _ctl.removeListener(_changed);
    _opened.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Docked: the screen lives in the shell now (or, after an expand, in
    // a newer route); this page, on its way out, stays empty.
    if (identical(_ctl.docked, _slot)) _handedOff = true;
    if (_handedOff) {
      final bool onTop = ModalRoute.isCurrentOf(context) ?? false;
      if (!onTop) {
        _covered = true;
      } else if (_covered && !_leaving) {
        // The page pushed over the docked player is gone: this empty
        // route pops itself (a normal pop, so the router stays in step).
        _leaving = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final ModalRoute<Object?>? route = ModalRoute.of(context);
          if (route != null && route.isCurrent) Navigator.of(context).pop();
        });
      }
      return const SizedBox.shrink();
    }
    Widget page = PlayerPresentation(
      mini: false,
      controller: _ctl,
      slot: _slot,
      child: KeyedSubtree(key: _slot.key, child: _slot.child),
    );
    // D96.3C: in a light look the watch page stays in the chosen dark look.
    final ThemeData? cinema = ref.watch(playerThemeProvider);
    if (cinema != null) page = Theme(data: cinema, child: page);
    return page;
  }
}

/// Overlay enter/exit: scale from 0.96 plus fade (INTERACTION-MOTION-SPEC
/// §3 overlay row). Instant under reduced motion.
Widget overlayTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondary,
  Widget child,
) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  final Animation<double> curved = CurvedAnimation(
    parent: animation,
    curve: StashTokens.easeSheet,
    reverseCurve: StashTokens.easeOut.flipped,
  );
  return FadeTransition(
    opacity: curved,
    child: ScaleTransition(
      scale: Tween<double>(begin: _overlayStartScale, end: 1).animate(curved),
      child: child,
    ),
  );
}

const double _overlayStartScale = 0.96;
