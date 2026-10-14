/// A video opened from a tapped card (D71.5): what the player can use
/// before it has loaded anything itself.
///
/// The tap records a [PlayerLaunch] — where the card's thumbnail was on
/// screen (a Feed open pops in from it, `player_open_motion.dart`) and its
/// picture (the stage shows it from the first frame instead of a black
/// stage) — and starts the scene's lookup right away, so the player's
/// preparation runs during the open animation instead of after it:
/// * a card that already holds the scene (a Feed card whose preview
///   loaded it) hands it over: no request at all;
/// * any other card starts the one `findScene` request at the tap.
///
/// * a Feed card hands over its live preview player ([LivePlayer]): the
///   video plays on through the animation, and goes back to the card on
///   close.
///
/// Memory: the last launch only (one small record) and at most one
/// offered player.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repos/entities/entity_repositories.dart' show SceneDetail;
import '../../../ui/ui.dart' show TappedThumbnail, TappedThumbnailRecord;
import '../../scene/state/scene_detail_controller.dart';
import '../service/player_service.dart';

/// How a tapped card opened the player.
@immutable
class PlayerLaunch {
  const PlayerLaunch({
    required this.sceneId,
    this.origin,
    this.window,
    this.poster,
    this.posterUrl,
    this.fullscreen = false,
    this.live,
  });

  final String sceneId;

  /// The tapped thumbnail's rect in global coordinates, or null.
  final Rect? origin;

  /// The window size at the tap: [origin] is only valid in it (not after
  /// a rotation).
  final Size? window;

  /// The card's picture as the card drew it (already decoded), shown by
  /// the stage until the first frame is on screen.
  final ImageProvider<Object>? poster;

  /// The card's picture URL (the scene's screenshot), when [poster] is
  /// not known.
  final String? posterUrl;

  /// The player opens straight into fullscreen (a Feed tap, D66.10): the
  /// video sits in the middle of the page instead of at its top.
  final bool fullscreen;

  /// The card's live player handed over with the tap ([LivePlayer]): the
  /// page shows its video from its first frame (review r1 P1-2).
  final PlayerService? live;

  /// [origin] when the window still has the size it had at the tap.
  Rect? originIn(Size window) {
    final Rect? o = origin;
    if (o == null || o.isEmpty || this.window != window) return null;
    return o;
  }
}

/// A player already playing the scene, offered to the player page (the
/// Feed's inline preview, D71.5): the page plays it on (same native
/// player and texture; no second stream, no rebuffer) instead of opening
/// the scene again.
class LivePlayer {
  LivePlayer(this.sceneId, this.service, {this.returnTo, this.dropped});

  final String sceneId;
  final PlayerService service;

  /// Takes the player back when the page closes on this scene (the Feed
  /// card plays on from there); null: the player is released.
  final void Function(PlayerService service)? returnTo;

  /// The page released the player instead of giving it back (it moved on
  /// to another scene): where it came from forgets it.
  final VoidCallback? dropped;

  /// Gives the player back ([returnTo]) or releases it. The hand back
  /// runs after the current frame (the page closes while the tree is
  /// being torn down, when nothing may rebuild).
  void giveBack() {
    final void Function(PlayerService)? back = returnTo;
    if (back != null) {
      scheduleMicrotask(() => back(service));
    } else {
      unawaited(service.dispose());
    }
  }
}

/// The latest [PlayerLaunch], and the hold on its scene's lookup until
/// the player page watches it.
class PlayerLaunches {
  PlayerLaunch? _last;
  ProviderSubscription<Object?>? _hold;
  LivePlayer? _live;

  /// Offers [live] to the player page about to open (an earlier offer
  /// nobody took goes back to where it came from).
  void offerLive(LivePlayer live) {
    final LivePlayer? old = _live;
    _live = live;
    if (old != null && !identical(old.service, live.service)) old.giveBack();
  }

  /// The live player offered for [sceneId], left on offer; null when none
  /// (the page shows it before it adopts it: review r1 P3-2).
  LivePlayer? peekLive(String sceneId) =>
      _live?.sceneId == sceneId ? _live : null;

  /// The live player offered for [sceneId], once; null when none.
  LivePlayer? takeLive(String sceneId) {
    final LivePlayer? l = _live;
    if (l == null || l.sceneId != sceneId) return null;
    _live = null;
    return l;
  }

  void record(PlayerLaunch launch, {ProviderSubscription<Object?>? hold}) {
    _hold?.close();
    _hold = hold;
    _last = launch;
  }

  /// The player page watches the scene now (or never will): the tap's
  /// hold on the lookup ends.
  void releaseHold() {
    _hold?.close();
    _hold = null;
  }

  /// The launch that opened [sceneId] (the latest tap), or null.
  PlayerLaunch? of(String sceneId) => _last?.sceneId == sceneId ? _last : null;

  /// The launch of the player page [page] (for [sceneId]): the one seen
  /// when the page was first built, so its transition stays the same for
  /// its whole life (the router rebuilds pages often). The last
  /// [pageMemory] pages are remembered.
  PlayerLaunch? forPage(Object page, String sceneId) {
    if (_pages.containsKey(page)) return _pages[page];
    if (_inFlight == sceneId) _inFlight = null;
    final PlayerLaunch? launch = of(sceneId);
    _pages[page] = launch;
    // One page per tap: a later opening of the scene another way (the
    // scene page's Play, a link) does not grow out of this card.
    if (launch != null) {
      _last = PlayerLaunch(
        sceneId: sceneId,
        poster: launch.poster,
        posterUrl: launch.posterUrl,
      );
    }
    if (_pages.length > pageMemory) _pages.remove(_pages.keys.first);
    return launch;
  }

  static const int pageMemory = 8;

  /// How long a launch can stay "in flight" (its page not built yet).
  static const Duration doubleTapWindow = Duration(milliseconds: 600);
  String? _inFlight;
  DateTime? _inFlightAt;

  /// True when a launch of [sceneId] may go ahead; false for a repeat of
  /// a launch whose page is not built yet and started under
  /// [doubleTapWindow] ago (a double tap would stack two player pages).
  /// Once the page is built, or after the window, nothing is blocked.
  bool claim(String sceneId) {
    final DateTime now = DateTime.now();
    final DateTime? at = _inFlightAt;
    if (_inFlight == sceneId &&
        at != null &&
        now.difference(at) < doubleTapWindow) {
      return false;
    }
    _inFlight = sceneId;
    _inFlightAt = now;
    return true;
  }
  final Map<Object, PlayerLaunch?> _pages = <Object, PlayerLaunch?>{};
}

final Provider<PlayerLaunches> playerLaunchesProvider =
    Provider<PlayerLaunches>((Ref ref) => PlayerLaunches());

/// Records the launch of [sceneId] and starts the player's preparation
/// (see the library comment). Call it right before pushing the player
/// route. The origin is [thumbnail] (a laid-out widget) or else the card
/// tap being handled ([TappedThumbnail]).
void preparePlayerLaunch(
  BuildContext context, {
  required String sceneId,
  BuildContext? thumbnail,
  String? posterUrl,
  SceneDetail? detail,
  LivePlayer? live,
  bool fullscreen = false,
}) {
  final ProviderContainer c = ProviderScope.containerOf(context, listen: false);
  if (live != null) c.read(playerLaunchesProvider).offerLive(live);
  final TappedThumbnailRecord? tapped = TappedThumbnail.take();
  final Rect? rect = thumbnail != null
      ? TappedThumbnail.globalRectOf(thumbnail)
      : tapped?.rect;
  final Size? window = thumbnail != null && thumbnail.mounted
      ? MediaQuery.sizeOf(thumbnail)
      : tapped?.window;
  final provider = sceneDetailControllerProvider(sceneId);
  // Keeps the (auto-disposed) lookup alive until the player page, built
  // on the next frame, watches it (PlayerRouteBody releases the hold).
  final ProviderSubscription<SceneDetailState> hold = c.listen(
    provider,
    (SceneDetailState? _, SceneDetailState _) {},
  );
  c
      .read(playerLaunchesProvider)
      .record(
        PlayerLaunch(
          sceneId: sceneId,
          origin: rect,
          window: rect == null ? null : window,
          poster: thumbnail == null ? tapped?.image : null,
          posterUrl: posterUrl,
          fullscreen: fullscreen,
          live: live?.service,
        ),
        hold: hold,
      );
  final SceneDetailController ctl = c.read(provider.notifier);
  if (detail != null) {
    ctl.seed(detail);
  } else {
    unawaited(ctl.start());
  }
}

/// False when this launch of [sceneId] repeats one made a moment ago (a
/// double tap): the caller then skips the launch and the push.
bool claimPlayerLaunch(BuildContext context, String sceneId) =>
    ProviderScope.containerOf(context, listen: false)
        .read(playerLaunchesProvider)
        .claim(sceneId);
