/// Reels screen (packet P4.4b; parity G1-G7), ported from the owner's
/// fork `ui/pages/ReelsPage.kt` and adapted to phone and tablet touch:
///
/// * a vertical full-screen swipe list of scenes driven by the Reels
///   controller's effects ([ReelsRuntime]), full screen on every device
///   as in the fork (O-F30; no tablet stage);
/// * three players reused by page (`page mod 3`), prepared around the
///   page a swipe heads to and released when the screen is hidden;
/// * the owner's pick B3 (D51.2, `mockups/reels/round2.html`): a tap
///   pauses / plays, a double tap in the middle third likes with a heart
///   burst at the finger (it never unlikes), on the left / right third it
///   seeks back / forward by the skip settings with the player's "+10"
///   chevrons (D71.9), press and hold plays at 2x with a small "2×"
///   label; the fork's long-press scrub is gone from Reels;
/// * a top row with the speaker (mute, slide-out level bar) and the
///   labelled Filter control; the compact 48 dp info row on the video
///   (title, "performer · studio · date", Like on the right) that opens
///   the Details sheet; a conventional scrub bar with a time bubble. The
///   controls no longer fade after 3 s; they hide only while scrubbing or
///   at 2x. Hardware volume keys control the system volume;
/// * the "Filter & sort" and Details sheets (a side panel on tablets);
/// * the app's bottom bar stays (D29) and auto-hides like X's (D33,
///   D36.1): it follows the swipe, and the info row and scrub bar ride on
///   top of it so it never covers them.
///
/// The screen is "shown" while its tab is active, no page covers it and
/// the app is in front. Hiding it releases every player and saves watch
/// time (Kotlin leaves the page); showing it again restores the last page
/// (D17 fix 4). Rotation and resizing keep the players (they live in the
/// runtime, and each surface widget is built once per player).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/session/server_back.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/shell/auto_hide_bars.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/browse_filter_domain.dart' show SortSpec;
import '../../browse/domain/saved_filter.dart';
import '../../feed/engine/feed_models.dart' show FeedPost;
import '../../feed/state/feed_likes.dart';
import '../../feed/ui/feed_like_button.dart';
import '../../playlists/ui/save_button.dart' show SaveIconButton;
import '../../player/service/audio_noisy.dart';
import '../../player/service/player_service.dart';
import '../../player/service/sprite_scrubber.dart';
import '../../player/ui/player_accounting.dart';
import '../../scene/ui/scene_format.dart';
import '../../settings/prefs/app_preferences.dart';
import '../data/reels_source.dart';
import '../domain/reels_domain.dart';
import 'reels_auto_hide.dart';
import 'reels_chrome.dart';
import 'reels_details_sheet.dart';
import 'reels_hearts.dart';
import 'reels_landing.dart';
import 'reels_seek_feedback.dart';
import 'reels_page.dart';
import 'reels_filter_window.dart';
import 'reels_pinch.dart';
import 'reels_play_pause.dart';
import 'reels_players.dart';
import 'reels_progress_bar.dart';
import 'reels_providers.dart';
import 'reels_routes.dart';
import 'reels_runtime.dart';
import 'reels_sheets.dart';
import 'reels_volume.dart';
import 'reels_windows.dart';

part 'reels_screen_chrome.dart';
part 'reels_screen_hide.dart';
part 'reels_screen_scroll.dart';
part 'reels_screen_views.dart';

/// Reels' system bars (D40, D218): light status-bar icons over the dark
/// video. The navigation bar keeps the app's own style (the gesture bar
/// sits on the app's bottom bar, as on every other tab).
SystemUiOverlayStyle reelsSystemBarStyle(BuildContext context) {
  final ThemeData theme = Theme.of(context);
  final SystemUiOverlayStyle page =
      theme.appBarTheme.systemOverlayStyle ??
      (theme.brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light);
  return page.copyWith(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );
}

/// Only the swipe list drives the auto-hiding bars (not the overlays'
/// lists).
bool _reelsDrivesBars(ScrollNotification n) =>
    n.depth == 0 && n.metrics is PageMetrics && n.metrics.axis == Axis.vertical;

class ReelsView extends ConsumerStatefulWidget {
  const ReelsView({super.key});

  @override
  ConsumerState<ReelsView> createState() => _ReelsViewState();
}

class _ReelsViewState extends ConsumerState<ReelsView>
    with WidgetsBindingObserver
    implements ReelsScreenHost {
  ReelsRuntime? _rt;
  PageController? _pager;

  /// D263: the controls leave while a reel is watched.
  late final ReelsAutoHide _autoHide = ReelsAutoHide(watching: _reelCount);

  /// The reel the controls were last brought back for.
  (int, String)? _hideReel;

  late final VoidCallback _hideListener = _syncAutoHide;

  /// The last Filter or Sort tap made before the screen state existed
  /// (a return to Reels, a slow start). It opens that window once the
  /// screen is entered; leaving Reels or losing the server drops it.
  ReelsIntent? _earlyTap;

  /// When [_earlyTap] was made; a tap older than [_earlyTapMaxAgeMs] is
  /// dropped (a window opening long after the tap would be a surprise).
  int _earlyTapAtMs = 0;
  static const int _earlyTapMaxAgeMs = 5000;
  bool _shown = false;

  /// The app left the screen (hidden or paused) and is not resumed yet; or
  /// this screen was made while it was not in front. `inactive` alone
  /// (shade, split screen, a system window) changes nothing.
  bool _away = false;
  int _awaySerial = 0;
  ValueListenable<TickerModeData>? _ticker;
  final FocusNode _focus = FocusNode(debugLabel: 'reels');
  StreamSubscription<void>? _noisy;

  /// Heart bursts of double-tap likes (D51.2).
  final ReelsHeartBursts _hearts = ReelsHeartBursts();
  final GlobalKey _heartLayer = GlobalKey(debugLabel: 'reels-hearts');

  /// The player's double-tap seek feedback (D71.9).
  final ReelsSeekFeedback _seekFeedback = ReelsSeekFeedback();

  /// The "Filled" / "Fitted" note of a pinch (D101).
  final ReelsPinchNote _pinchNote = ReelsPinchNote();

  /// D163: the pause / play flash a tap puts on the video (the Feed's own
  /// indicator, briefly).
  final ReelsPlayPauseFlash _playPause = ReelsPlayPauseFlash();

  /// D101: true while two or more fingers are on the video (a pinch, or
  /// two fingers resting), so the "2×" label stays out of the way.
  final ValueNotifier<bool> _pinching = ValueNotifier<bool>(false);

  /// Anchors of the two top-end pills' windows (D60.4).
  final LayerLink _sortLink = LayerLink();
  final LayerLink _filterLink = LayerLink();

  /// The Filter window, for system back (one view back, D253).
  final GlobalKey<ReelsFilterWindowState> _filterWindow =
      GlobalKey<ReelsFilterWindowState>();
  final GlobalKey _sortAnchor = GlobalKey(debugLabel: 'reels-sort-anchor');
  final GlobalKey _filterAnchor = GlobalKey(debugLabel: 'reels-filter-anchor');

  /// Sprite frames of the settled scene for the scrub bubble, loaded on
  /// the first drag of the bar (one scene at a time).
  SpriteScrubber? _scrubber;
  String? _scrubberFor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final AppLifecycleState? life = WidgetsBinding.instance.lifecycleState;
    _away = life != null && life != AppLifecycleState.resumed;
    // E7: headphones unplugged pause the reel playing (R22).
    _noisy = ref.read(audioNoisyProvider).becomingNoisy.listen((_) {
      if (_shown) {
        _dispatch(const ReelsAudioBecomingNoisy());
      } else {
        _rt?.holdPlace();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ValueListenable<TickerModeData> t = TickerMode.getValuesNotifier(
      context,
    );
    if (!identical(t, _ticker)) {
      _ticker?.removeListener(_syncLater);
      _ticker = t;
      t.addListener(_syncLater);
    }
    _syncLater();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final ReelsRuntime? rt = _rt;
      // Not aloud over another app's audio or a call: ask first.
      if (_away && (rt?.placeWouldSound ?? false)) {
        final int asked = ++_awaySerial;
        unawaited(
          ref.read(audioNoisyProvider).otherAudioActive().then((bool other) {
            if (!mounted || asked != _awaySerial) return;
            if (other) rt!.holdPlace();
            _away = false;
            _syncLater();
          }),
        );
        return;
      }
      _away = false;
    } else if (state != AppLifecycleState.inactive) {
      _awaySerial++;
      _away = true;
    }
    _syncLater();
  }

  @override
  void dispose() {
    _hearts.dispose();
    _seekFeedback.dispose();
    _pinchNote.dispose();
    _playPause.dispose();
    _pinching.dispose();
    _scrubber?.dispose();
    _noisy?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.removeListener(_syncLater);
    _rt?.removeListener(_flushEarlyTap);
    _rt?.removeListener(_hideListener);
    _autoHide.dispose();
    if (_shown) _rt?.leaveScreen();
    _setEdgeToEdge();
    _pager?.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ shown

  void _syncLater() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _sync());
    } else {
      _sync();
    }
  }

  /// The tab is the one in view and the app is in front.
  bool get _tabActive {
    return mounted && (_ticker?.value.enabled ?? false) && !_away;
  }

  bool get _wantShown {
    return _tabActive &&
        ref.read(reelsSourceProvider) != null &&
        ref.read(reelsPlayerFactoryProvider).value != null &&
        !_sessionOpening;
  }

  /// A list not started yet waits for a session being opened (a server
  /// switch): until then source and players are the closed session's.
  bool get _sessionOpening =>
      !_shown &&
      !(_rt?.started ?? false) &&
      ((ref.read(serverSessionProvider).value?.isDisposed ?? false) ||
          ref.read(reelsPlayerFactoryProvider).isLoading);

  void _sync() {
    if (!mounted) return;
    final ReelsRuntime rt = ref.read(reelsRuntimeProvider);
    if (!identical(rt, _rt)) {
      // Server switch: the old runtime's screen goes away with it.
      if (_shown) _hide();
      _rt?.removeListener(_flushEarlyTap);
      _rt?.removeListener(_hideListener);
      _earlyTap = null;
      _rt = rt
        ..addListener(_flushEarlyTap)
        ..addListener(_hideListener);
    }
    // A kept tap lives only while Reels is in view with a server.
    if (!_tabActive || ref.read(reelsSourceProvider) == null) _earlyTap = null;
    if (!_away && !(_ticker?.value.enabled ?? false)) rt.dropPlace();
    final bool want = _wantShown;
    if (want && !_shown) {
      _show();
    } else if (!want && _shown) {
      _hide();
    }
  }

  void _show() {
    final ReelsRuntime rt = _rt!;
    final PlayerService Function()? create = ref
        .read(reelsPlayerFactoryProvider)
        .value;
    if (create == null) return;
    _shown = true;
    rt.enterScreen(this, _inputs(create));
    // D85.2 Favorites: the query narrows by the app's like list; seed it
    // now and follow changes below.
    _dispatch(ReelsLikesChanged(_likedSceneIds()));
    final ReelsState s = rt.state;
    final int start =
        s.screen?.settledPage ??
        ReelsPoolPolicy.initialPage(s.currentIndex, s.sceneIds.length);
    setState(() => _pager = PageController(initialPage: start));
    _setEdgeToEdge();
    _focus.requestFocus();
    _hideReel = null;
    _syncAutoHide();
    _autoHide.active = true;
  }

  void _hide() {
    _shown = false;
    _earlyTap = null;
    _autoHide.active = false;
    _rt?.leaveScreen(keepPlace: _away);
    _setEdgeToEdge();
    final PageController? old = _pager;
    if (mounted) setState(() => _pager = null);
    if (old != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  ReelsScreenInputs _inputs(PlayerService Function() create) {
    final PlaybackPreferences prefs = ref.read(playbackPreferencesProvider);
    final PlayAccountingPolicy? policy = ref
        .read(playAccountingPolicyProvider)
        .value;
    return ReelsScreenInputs(
      createPlayer: create,
      maxLivePlayers: ref.read(reelsMaxLivePlayersProvider),
      skip: ReelsSkipAmounts.fromSeconds(
        forward: prefs.skipForwardSeconds,
        back: prefs.skipBackSeconds,
      ),
      savePlayHistory: prefs.savePlayHistory,
      serverTrackActivity:
          (policy ?? const PlayAccountingPolicy()).serverTrackActivity,
      tracking: ReelsTracking(
        sender: ref.read(playActivitySenderProvider),
        serverId:
            ref.read(playActivityWriterProvider)?.serverId ??
            ref.read(activeServerProvider)?.id,
        config: (policy ?? const PlayAccountingPolicy()).config,
        now: ref.read(playAccountingClockProvider),
      ),
    );
  }

  /// D218 (like YouTube Shorts): Reels never hides the system bars. The
  /// status bar and the gesture bar stay visible over the video, so the
  /// app's bottom bar keeps its gesture room and is as tall as on every
  /// other tab. Sets edge-to-edge, the app's normal mode (Flutter's default;
  /// the watch page's fullscreen sets immersive and restores manual), so a
  /// bar hidden by another screen comes back. The light icons come from
  /// [reelsSystemBarStyle].
  void _setEdgeToEdge() {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  }

  /// Liked scene ids of the app's like list (D36.6), for the Favorites
  /// quick filter (D85.2).
  Set<String> _likedSceneIds() => <String>{
    for (final String key in ref.read(feedLikesProvider))
      if (key.startsWith('scene-')) key.substring('scene-'.length),
  };

  void _trackingChanged() {
    if (!_shown) return;
    final PlaybackPreferences prefs = ref.read(playbackPreferencesProvider);
    final PlayAccountingPolicy? policy = ref
        .read(playAccountingPolicyProvider)
        .value;
    _rt?.trackingChanged(
      savePlayHistory: prefs.savePlayHistory,
      serverTrackActivity:
          (policy ?? const PlayAccountingPolicy()).serverTrackActivity,
    );
  }

  // ------------------------------------------------------------ host

  @override
  void jumpToPage(int page) {
    final PageController? p = _pager;
    if (p == null) return;
    void go() {
      if (p.hasClients && identical(p, _pager)) p.jumpToPage(page);
    }

    if (p.hasClients) {
      go();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => go());
    }
  }

  @override
  void animateToPage(int page) {
    final PageController? p = _pager;
    if (p == null || !p.hasClients || !mounted) return;
    // Keys, the tablet buttons, the end of a reel: settled at the start of
    // the 400 ms slide like a released swipe (instant play).
    _land(page.toDouble());
    final Duration d = StashMotion.of(context, StashTokens.durPop);
    if (d == Duration.zero) {
      p.jumpToPage(page);
    } else {
      unawaited(
        p.animateToPage(page, duration: d, curve: StashTokens.easeSheet),
      );
    }
  }

  @override
  void navigateBack() {
    // Escape / the Back key: the same one step as system back, through
    // the shell's back ladder (D47) — it reveals the bar or goes to Home,
    // and never leaves the app from Reels.
    final RouterDelegate<Object?>? router = Router.maybeOf(context)
        ?.routerDelegate;
    unawaited(router != null ? router.popRoute() : Navigator.maybePop(context));
  }

  @override
  void navigate(Object destination) {
    if (destination is! ReelsDestination) return;
    ref
        .read(navIntentsProvider)
        .push(
          ReelsRoutes.detail(
            destination.kind,
            destination.id,
            title: destination.name,
          ),
        );
  }

  /// Fork: `HapticFeedbackType.LongPress` (now on hold for 2x); Flutter's
  /// `vibrate` is Android's LONG_PRESS constant (Settings > General >
  /// Haptics, D50.3).
  @override
  void haptic() => StashHaptics.longPress();

  // ------------------------------------------------------------ input

  void _dispatch(ReelsIntent i) => _rt?.dispatch(i);

  /// A Filter or Sort tap. Before the screen state exists the overlay
  /// cannot open, so the last such tap is kept and opens once the
  /// screen is entered (no visible change on the pill meanwhile).
  void _tapOrKeep(ReelsIntent i) {
    final ReelsRuntime? rt = _rt;
    if (rt != null && rt.state.screen != null) {
      rt.dispatch(i);
    } else if (_tabActive && ref.read(reelsSourceProvider) != null) {
      _earlyTap = i;
      _earlyTapAtMs = ref.read(reelsClockProvider)();
    }
  }

  void _flushEarlyTap() {
    if (_earlyTap == null) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _flushEarlyTap());
      return;
    }
    final ReelsIntent? tap = _earlyTap;
    final ReelsRuntime? rt = _rt;
    if (tap == null ||
        rt == null ||
        !_shown ||
        !_tabActive ||
        rt.state.screen == null) {
      return;
    }
    _earlyTap = null;
    final int age = ref.read(reelsClockProvider)() - _earlyTapAtMs;
    if (age > _earlyTapMaxAgeMs) return;
    rt.dispatch(tap);
  }

  /// D163: dispatches [i] and, if it paused or resumed the settled reel
  /// (the controller's own `isPaused` flipped), flashes the indicator for
  /// the state the reel is in now.
  void _dispatchFlashing(ReelsIntent i) {
    final bool? before = _rt?.state.screen?.isPaused;
    _dispatch(i);
    final bool? after = _rt?.state.screen?.isPaused;
    if (before != null && after != null && before != after) {
      _playPause.show(playing: !after);
    }
  }

  PlayerSnapshot? get _settledSnapshot {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (rt == null || sc == null) return null;
    return rt.players?.serviceOf(sc.settledPage)?.state.value;
  }

  /// A finger is dragging the pager (updates carry drag details).
  bool _dragging = false;

  /// The early settle of the running swipe (`reels_screen_scroll.dart`).
  final ReelsLanding _landing = ReelsLanding();

  /// Runs [f] now, or after the frame when called during layout.
  void _later(VoidCallback f) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) f();
      });
    } else {
      f();
    }
  }

  // ------------------------------------------------------ auto-hide (D263)

  ReelsPageGestures _gestures(int page) {
    bool settled() => _rt?.state.screen?.settledPage == page;
    return ReelsPageGestures(
      onTap: () {
        if (!settled()) return;
        // D263: a tap brings everything back.
        _autoHide.revealAll();
        // D163: the flash follows what the controller did (it ignores a
        // tap while an overlay is open or the player is still opening).
        _dispatchFlashing(
          ReelsTap(isPlaying: _settledSnapshot?.playing ?? false),
        );
      },
      onDoubleTap: (Offset global) {
        if (settled()) _like(global);
      },
      onDoubleTapSeek: (bool forward) {
        if (settled()) _doubleTapSeek(forward);
      },
      onHoldStart: () {
        if (!settled()) return;
        _dispatch(const ReelsHoldStart());
      },
      onHoldEnd: () => _dispatch(const ReelsHoldEnd()),
    );
  }

  /// Double tap anywhere (D51.2): a heart bursts at the finger and the
  /// settled reel is liked; a liked reel stays liked (never unliked).
  void _like(Offset global) {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (rt == null || sc == null || sc.overlay != ReelsOverlay.none) return;
    final String? id = rt.sceneAt(sc.settledPage);
    if (id == null) return;
    final RenderObject? box = _heartLayer.currentContext?.findRenderObject();
    _hearts.burst(
      box is RenderBox && box.hasSize ? box.globalToLocal(global) : global,
    );
    final SceneCard? c = rt.card(id);
    final FeedPost post = feedLikePostOfScene(
      id,
      card: c,
      title: c?.displayTitle ?? '',
    );
    if (ref.read(feedLikesProvider).contains(post.key)) return;
    StashHaptics.light();
    ref.read(feedLikesProvider.notifier).set(post, liked: true);
  }

  /// Double tap on the left / right third (D71.9): seek the settled reel
  /// by the skip setting and show the player's "+10" / "−10" feedback.
  void _doubleTapSeek(bool forward) {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (rt == null || sc == null || sc.overlay != ReelsOverlay.none) return;
    final PlayerSnapshot? s = _settledSnapshot;
    if (s == null) return;
    final PlaybackPreferences prefs = ref.read(playbackPreferencesProvider);
    final int secs = forward ? prefs.skipForwardSeconds : prefs.skipBackSeconds;
    final String? id = rt.sceneAt(sc.settledPage);
    final double known =
        (id == null ? null : rt.card(id)?.durationSeconds) ?? 0;
    final int duration = s.duration > Duration.zero
        ? s.duration.inMilliseconds
        : (known * 1000).round();
    _dispatch(
      ReelsDoubleTapSeek(
        forward: forward,
        positionMs: s.position.inMilliseconds,
        durationMs: duration,
      ),
    );
    _seekFeedback.tapped(forward: forward, secs: secs);
  }

  /// "Open in player" in Details: the full player at the reel's position.
  void _openInPlayer(String id) {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    final bool settled = sc != null && rt!.sceneAt(sc.settledPage) == id;
    final PlayerSnapshot? s = settled ? _settledSnapshot : null;
    _dispatch(const ReelsInfoDismissed());
    ref
        .read(navIntentsProvider)
        .push(
          AppRoutes.playerScene(
            id,
            startSeconds: s == null ? null : s.position.inMilliseconds / 1000,
          ),
        );
  }

  /// Loads the settled scene's sprite frames for the scrub bubble once.
  void _loadScrubber() {
    final ReelsRuntime? rt = _rt;
    final ReelsScreen? sc = rt?.state.screen;
    if (rt == null || sc == null) return;
    final String? id = rt.sceneAt(sc.settledPage);
    if (id == null || id == _scrubberFor) return;
    _scrubberFor = id;
    final String? vtt = (rt.detail(id)?.card ?? rt.card(id))?.paths.vtt;
    final Uri? url = vtt == null ? null : Uri.tryParse(vtt);
    final PlayerService? svc = rt.players?.serviceOf(sc.settledPage);
    if (url == null || !url.hasScheme || svc == null) return;
    unawaited(
      svc.loadScrubber(url).then((Result<SpriteScrubber> r) {
        final SpriteScrubber? s = r.valueOrNull;
        if (!mounted || _scrubberFor != id) {
          s?.dispose();
          return;
        }
        final SpriteScrubber? old = _scrubber;
        setState(() => _scrubber = s);
        old?.dispose();
      }),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey k = e.logicalKey;
    final ReelsKey? key = switch (k) {
      LogicalKeyboardKey.arrowUp => ReelsKey.up,
      LogicalKeyboardKey.arrowDown => ReelsKey.down,
      LogicalKeyboardKey.arrowLeft => ReelsKey.left,
      LogicalKeyboardKey.arrowRight => ReelsKey.right,
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter ||
      LogicalKeyboardKey.select ||
      LogicalKeyboardKey.space ||
      LogicalKeyboardKey.mediaPlayPause => ReelsKey.enter,
      LogicalKeyboardKey.escape => ReelsKey.back,
      _ => null,
    };
    if (key == null) {
      // Fork: any other key still shows the controls and is passed on
      // (`ReelsPage.kt:427-428,480`).
      _dispatch(const ReelsKeyDown(ReelsKey.other));
      // D263: except the phone's volume keys.
      if (k != LogicalKeyboardKey.audioVolumeUp &&
          k != LogicalKeyboardKey.audioVolumeDown &&
          k != LogicalKeyboardKey.audioVolumeMute) {
        _autoHide.revealAll();
      }
      return KeyEventResult.ignored;
    }
    final PlayerSnapshot? s = _settledSnapshot;
    // D163: Enter / select is the tap on a keyboard or remote, so it
    // flashes the same indicator.
    _dispatchFlashing(
      ReelsKeyDown(
        key,
        isPlaying: s?.playing ?? false,
        positionMs: s?.position.inMilliseconds ?? 0,
        durationMs: s?.duration.inMilliseconds ?? 0,
      ),
    );
    return KeyEventResult.handled;
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final ReelsRuntime rt = ref.watch(reelsRuntimeProvider);
    ref.watch(reelsSourceProvider);
    ref.watch(reelsPlayerFactoryProvider);
    ref.listen<Object?>(reelsSourceProvider, (_, _) => _syncLater());
    ref.listen<Object?>(reelsPlayerFactoryProvider, (_, _) => _syncLater());
    ref.listen<Object?>(reelsRuntimeProvider, (_, _) => _syncLater());
    ref.listen<PlaybackPreferences>(playbackPreferencesProvider, (
      PlaybackPreferences? a,
      PlaybackPreferences b,
    ) {
      if (a?.savePlayHistory != b.savePlayHistory) _trackingChanged();
    });
    ref.listen<AsyncValue<PlayAccountingPolicy>>(
      playAccountingPolicyProvider,
      (_, _) => _trackingChanged(),
    );
    // D57.7–8: a list that couldn't reach the server loads again, quietly.
    ref.listen<int>(serverBackCountProvider, (_, _) {
      final Failure? f = rt.loadFailure;
      if (f != null && isConnectivityFailure(f)) unawaited(rt.retry());
    });
    ref.listen<Set<String>>(
      feedLikesProvider,
      (_, _) => _dispatch(ReelsLikesChanged(_likedSceneIds())),
    );
    if (!identical(rt, _rt)) _syncLater();

    return AutoHideBarsRegion(
      // Back reveals the bar only: the reel in view stays and keeps
      // playing (D47).
      backScrollsToTop: false,
      accepts: _reelsDrivesBars,
      // Always-dark video surface: light status bar icons on every app
      // theme (Natural Light included, D40). The navigation bar keeps the
      // app's style (it sits on the app's own bottom bar).
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: reelsSystemBarStyle(context),
        child: ColoredBox(
          color: ReelsLook.background,
          child: _ReelsSelect<ReelsOverlay>(
            runtime: rt,
            select: (ReelsRuntime r) =>
                r.state.screen?.overlay ?? ReelsOverlay.none,
            builder: (BuildContext context, ReelsOverlay overlay) => PopScope(
              canPop: overlay == ReelsOverlay.none,
              onPopInvokedWithResult: (bool didPop, Object? _) {
                if (didPop) return;
                // D253: back inside the Filter window goes one view back
                // first, then closes the window.
                if (overlay == ReelsOverlay.filter &&
                    (_filterWindow.currentState?.back() ?? false)) {
                  return;
                }
                _dispatch(const ReelsSystemBack());
              },
              child: Focus(
                focusNode: _focus,
                onKeyEvent: _onKey,
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) =>
                      _layout(context, rt, box),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Full screen on every device (fork `Destination.Reels` is a full
  /// screen page); the video is fitted inside, never stretched.
  Widget _layout(BuildContext context, ReelsRuntime rt, BoxConstraints box) =>
      _content(context, rt, box);
}
