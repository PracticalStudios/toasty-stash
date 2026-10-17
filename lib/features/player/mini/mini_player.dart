/// The YouTube-style mini player (D52.8; supersedes D4's "no
/// miniplayer"): one player, two presentations.
///
/// The full player is a route (`/player/scene/:id`) above the shell; the
/// mini player is a floating video window (the video's own aspect ratio, D98.6) the shell draws over the
/// app in a corner (D62; was a bar above the bottom bar). Both show
/// the same [PlayerScreen] state: the route builds it under a
/// [GlobalKey] ([MiniPlayerSlot.key]); docking hands that key to the
/// shell's [MiniPlayerDock] in the same frame as the route pops, and
/// expanding hands it back to a new route. Flutter moves the element
/// (its state, its player service lease and the native player) instead
/// of building a new one, so nothing reloads and the position is kept:
/// one native player, never two (D44).
///
/// [PlayerPresentation] tells the moved screen where it is (full or mini)
/// and what it may do there (dock, expand, close).
///
/// Memory: one slot (a key and a widget) at a time; the controller is a
/// plain listenable. Cost: a dock or an expand rebuilds the route body
/// and the dock once.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import 'mini_player_geometry.dart';

export 'mini_player_geometry.dart';

/// One player screen that can move between the full and mini places.
class MiniPlayerSlot {
  MiniPlayerSlot({required this.sceneId, required this.child})
    : key = GlobalKey(debugLabel: 'player-slot-$sceneId');

  /// Keeps the player's element (and so its state) across the move.
  final GlobalKey key;

  /// The player screen widget (built as is in both places).
  final Widget child;

  /// Scene the player opened with; [MiniPlayerController.sceneId] follows
  /// the scene now playing.
  final String sceneId;
}

/// Where the player is and who holds it.
class MiniPlayerController extends ChangeNotifier {
  int _docks = 0;
  bool _mediaTab = false;
  MiniPlayerSlot? _docked;
  MiniPlayerSlot? _expanding;
  String? _playing;

  /// Scene of the full player opened from the Feed (D57.4), null otherwise.
  /// Survives a replace without docking so the new route keeps its origin.
  String? _fullFromFeedScene;

  /// The mini player now shown was opened from the Feed (D57.4).
  bool _dockedFromFeed = false;

  /// Bottom of the mini player above the window's bottom edge: the bar's
  /// top, which moves with auto-hide. The dock keeps it current whether a
  /// window is shown or not (F1: the first dock of a session landed about
  /// 45 dp under the bar, then jumped up, when it was still 0).
  double dockBottom = 0;

  /// Where the window sits (D62) and how big it is (D69): kept for the
  /// session (this controller lives as long as the app), not across
  /// restarts. Null corner: the bottom end one. The size is a share of the
  /// app window's width, remembered per orientation.
  MiniPlayerCorner? get corner => _corner;
  MiniPlayerCorner? _corner;
  double _portraitShare = MiniPlayerSize.portrait.defaultShare;
  double _landscapeShare = MiniPlayerSize.landscape.defaultShare;

  /// The window's width share in [size]'s orientation, clamped (D69).
  double shareFor(Size size) {
    final MiniPlayerSize s = MiniPlayerSize.of(size);
    return s.clamp(size.width > size.height ? _landscapeShare : _portraitShare);
  }

  /// The window was moved or resized ([size]: the app window).
  void place(MiniPlayerCorner corner, double share, Size size) {
    final MiniPlayerSize s = MiniPlayerSize.of(size);
    final double f = s.clamp(share);
    final bool landscape = size.width > size.height;
    if (corner == _corner &&
        f == (landscape ? _landscapeShare : _portraitShare)) {
      return;
    }
    _corner = corner;
    if (landscape) {
      _landscapeShare = f;
    } else {
      _portraitShare = f;
    }
    notifyListeners();
  }

  /// The playing video's width / height, from the scene's file metadata
  /// as soon as the scene is known and confirmed by the first frame that
  /// reported a size (D98.6, D119.3), null while neither is known (the
  /// window is 16:9 then). Set by the player screen; the mini player
  /// takes this shape.
  double? get videoAspect => _videoAspect;
  double? _videoAspect;

  /// Relative difference under which two video shapes are the same.
  static const double aspectTolerance = 0.015;

  /// The aspect the window has, 16:9 while unknown.
  double get aspect => _videoAspect ?? StashTokens.aspectLandscape;

  /// The aspect the docked window is drawn with: [aspect], or on the way
  /// to it while the window reshapes ([MiniPlayerTokens.reshape]; the
  /// dock animates it). While the full player is shown it is [aspect].
  /// A listenable, so the list insets follow the reshape frame by frame
  /// (P1-C2), not just the notifications of [setVideoAspect].
  final ValueNotifier<double> shownAspectListenable = ValueNotifier<double>(
    StashTokens.aspectLandscape,
  );

  double get shownAspect => shownAspectListenable.value;
  set shownAspect(double v) => shownAspectListenable.value = v;

  /// The video's aspect ([width] / [height]; null or empty: unknown).
  /// Docked, the window reshapes to it; else it is only remembered for
  /// the dock motion's landing. A window that already has it does not
  /// move (the reshape is skipped), so a card that appears with the
  /// video's own shape never resizes after it (D119.3). A difference under
  /// [aspectTolerance] (1920x1088 vs 1920x1080, a decoder's padding) counts
  /// as the same shape (P3-5).
  void setVideoAspect(double? v) {
    final double? a = v != null && v.isFinite && v > 0 ? v : null;
    final double? old = _videoAspect;
    if (a == old) return;
    if (a != null && old != null && (a - old).abs() / old < aspectTolerance) {
      return;
    }
    _videoAspect = a;
    if (_docked == null) {
      shownAspect = aspect;
    } else {
      notifyListeners();
    }
  }

  /// The slot shown as the mini player (null = none).
  MiniPlayerSlot? get docked => _docked;

  /// The full player is see-through and moving (a pull down, or the dock
  /// motion of Back / the chevron): the app shows under it and its tickers
  /// run again, but the page is still on screen and most often docks a
  /// moment later. Home card previews wait (blips level 1, s02b: a preview
  /// started under the closing page and stopped one frame later when the
  /// mini player docked). Not notified: the dock that ends it is. Ended
  /// without a dock (a pull that springs back, the screen disposed in the
  /// middle of the motion), it ticks [uncoverEnded] instead, so a preview
  /// refused meanwhile is tried again; nothing ticks while it moves.
  bool get uncovering => _uncovering;
  set uncovering(bool on) {
    if (on == _uncovering) return;
    _uncovering = on;
    if (!on && _docked == null) _uncoverEnded.value++;
  }

  bool _uncovering = false;
  final ValueNotifier<int> _uncoverEnded = ValueNotifier<int>(0);

  /// Ticks when [uncovering] ends with nothing docked (see there).
  Listenable get uncoverEnded => _uncoverEnded;

  /// Scene playing in the mini player (follows Up next).
  String? get sceneId => _docked == null ? null : _playing;

  /// The full player opened for [sceneId] from the Feed: it docks like
  /// everywhere (D57.4), even with the Feed tab under it. Reels never
  /// reaches this (there a swipe down is the previous reel).
  void openedFromFeed(String sceneId) => _fullFromFeedScene = sceneId;

  /// The mini player now shown came from the Feed (D57.4).
  bool get dockedFromFeed => _dockedFromFeed;

  /// A shell dock is on screen and the full player [sceneId] may dock: the
  /// tab under it is not a media tab, or the video was opened from the Feed
  /// (D57.4: Feed docks, Reels does not — its tab stays a media tab).
  bool canDockFor(String sceneId) =>
      _docks > 0 && (!_mediaTab || _fullFromFeedScene == sceneId);

  /// The dock (shell) registers while mounted.
  void attachDock() => _docks++;
  void detachDock() => _docks = (_docks - 1).clamp(0, 1 << 20);

  /// The shell's current tab plays media (Feed, Reels).
  set mediaTab(bool on) => _mediaTab = on;

  /// The full player's scene changed (Up next).
  void playing(String id) => _playing = id;

  /// The full player [slot] becomes the mini player.
  void dock(MiniPlayerSlot slot, String playingId) {
    _uncovering = false; // This notify ends it.
    _expanding = null;
    _docked = slot;
    shownAspect = aspect;
    _dockedFromFeed = _fullFromFeedScene == slot.sceneId;
    _fullFromFeedScene = null;
    _playing = playingId;
    notifyListeners();
  }

  /// The mini player (now playing [playingId]) goes back to a full
  /// player route: the next route body built for that scene takes it
  /// ([takeExpanding]).
  void expand(String playingId) {
    final MiniPlayerSlot? slot = _docked;
    if (slot == null) return;
    _docked = null;
    _expanding = slot;
    _fullFromFeedScene = _dockedFromFeed ? slot.sceneId : null;
    _dockedFromFeed = false;
    _playing = playingId;
    notifyListeners();
  }

  /// The slot a new route body for [sceneId] adopts, if an expand is under
  /// way for that scene.
  MiniPlayerSlot? takeExpanding(String sceneId) {
    final MiniPlayerSlot? slot = _expanding;
    if (slot == null || _playing != sceneId) return null;
    _expanding = null;
    return slot;
  }

  /// An expand is under way for [sceneId] (the route opens without its
  /// own transition; the player grows out of the mini bar).
  bool expandingTo(String sceneId) => _expanding != null && _playing == sceneId;

  /// The expand of the screen shown as the mini player (the same as its
  /// expand button), offered by that screen while it is docked; false
  /// when it can not expand now (not mounted, not shown as the mini).
  bool Function()? _expander;
  Object? _expanderOwner;

  /// The screen [owner], shown as the mini player, offers [expand].
  void offerExpand(Object owner, bool Function() expand) {
    _expanderOwner = owner;
    _expander = expand;
  }

  /// [owner] is no longer the mini player (expanded or closing).
  void withdrawExpand(Object owner) {
    if (!identical(_expanderOwner, owner)) return;
    _expanderOwner = null;
    _expander = null;
  }

  /// D241: [sceneId] is opened again from a list (a card, a row, a link)
  /// while it plays (or sits paused) in the mini player: the mini player
  /// grows back into the full player with its expand motion, the same
  /// running player at its live position (no scene page, no resume
  /// prompt, no seek, no second player). True when it did, or an expand
  /// to [sceneId] is already under way (a second tap); false when
  /// [sceneId] is not the docked scene: the caller opens it as usual.
  bool expandIfShowing(String sceneId) {
    if (expandingTo(sceneId)) return true;
    final bool Function()? go = _expander;
    if (_docked == null || go == null || _playing != sceneId) return false;
    return go();
  }

  @override
  void dispose() {
    shownAspectListenable.dispose();
    _uncoverEnded.dispose();
    super.dispose();
  }

  /// Closes the mini player (its screen is disposed: the play time is
  /// saved and the player released).
  void close() {
    uncovering = false;
    if (_docked == null && _expanding == null) return;
    _docked = null;
    _expanding = null;
    _dockedFromFeed = false;
    _videoAspect = null;
    shownAspect = StashTokens.aspectLandscape;
    notifyListeners();
  }
}

/// The app's one mini player controller.
final Provider<MiniPlayerController> miniPlayerProvider =
    Provider<MiniPlayerController>((Ref ref) {
      final MiniPlayerController c = MiniPlayerController();
      ref.onDispose(c.dispose);
      return c;
    });

/// Tells a [PlayerScreen] where it is shown and what it may do there.
class PlayerPresentation extends InheritedWidget {
  const PlayerPresentation({
    super.key,
    required this.mini,
    required this.controller,
    required this.slot,
    this.geometry,
    required super.child,
  });

  /// Shown as the mini player (else the full player route).
  final bool mini;
  final MiniPlayerController controller;
  final MiniPlayerSlot slot;

  /// Mini: where the mini player is.
  final MiniPlayerGeometry? geometry;

  static PlayerPresentation? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlayerPresentation>();

  /// The full player may dock now (D57.4: from the Feed too).
  bool get canDock => !mini && controller.canDockFor(slot.sceneId);

  /// Where the video lands in a window of [size] (global coordinates).
  MiniPlayerGeometry target(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return MiniPlayerGeometry.of(
      size: size,
      padding: MediaQuery.paddingOf(context),
      bottom: controller.dockBottom,
      keyboard: MediaQuery.viewInsetsOf(context).bottom,
      corner: controller.corner,
      share: controller.shareFor(size),
      aspect: mini ? controller.shownAspect : controller.aspect,
      direction: Directionality.of(context),
    );
  }

  @override
  bool updateShouldNotify(PlayerPresentation old) =>
      old.mini != mini ||
      !identical(old.slot, slot) ||
      // Not the position: it follows the bottom bar every frame while the
      // bar slides; the window reads it live ([target]) when touched.
      old.geometry?.box.size != geometry?.box.size ||
      old.geometry?.corner != geometry?.corner;
}
