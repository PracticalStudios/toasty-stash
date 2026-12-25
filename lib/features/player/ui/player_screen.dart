/// Player overlay screen (P2.4c + P2.5; FEATURE-PARITY E1–E4, E6, E7),
/// ported from the owner's fork (D27: `PlaybackPageContent.kt`,
/// `PlaybackPage.kt`) in the "Proposed blend" of the player mockup and its
/// surrounding interface (D43):
///
/// * Layout ([PlayerSurround]): upright phones and portrait tablets show
///   the video on top with the title, action pills and Up next under it;
///   landscape tablets put Up next in a side panel; phone landscape and
///   fullscreen fill the window with the video.
/// * Up next is For you for the scene the player opened with (D45.5,
///   [UpNextFeed]); there is no queue. The end card, autoplay and Next
///   take its first scene; a tap on a row plays that one; Previous goes
///   back through the scenes played in this player (restart past 3 s).
/// * Controls hide [playerControlsHideDelay] after the last touch while
///   playing; timeline drags pause and seek after [playerScrubSeekDelay];
///   the speed stays for every scene; keyboard / D-pad and media keys work
///   as in the fork; Back leaves a fullscreen entered by hand, then docks
///   the player into the mini player (D52.8, `player_screen_mini.dart`):
///   the same state moves to the shell and back ([PlayerPresentation]).
///
/// The [PlayerService] is held by this screen's state and the stage keeps
/// one [GlobalKey], so rotation, resizing and a layout change never
/// restart playback (E6).
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/session/session_providers.dart' show connectivityProvider;
import '../../../app/theme/tokens.dart';
import '../../../core/data_stamp.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../mini/mini_player.dart';
import '../mini/mini_player_window.dart';
import '../mini/player_dock_motion.dart';
import '../../browse/browse_routes.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/scene_card_actions.dart';
import '../../edit/ui/edit_entry.dart';
import '../../edit/data/edit_source.dart' show editSourceProvider;
import '../../edit/ui/tag_picker.dart' show editItemTags;
import '../../entities/state/entity_channel.dart' show EntityChannelChip;
import '../../feed/state/feed_likes.dart';
import '../../playlists/state/playlist_playback.dart';
import '../../playlists/ui/save_button.dart';
import '../../scene/data/scene_detail_source.dart';
import '../../scene/state/scene_detail_controller.dart';
import '../../scene/ui/scene_format.dart';
import '../../../app/shell/window_class.dart';
import '../../settings/catalog/setting_definitions.dart' show SettingsSectionId;
import '../../settings/prefs/app_preferences.dart';
import '../../settings/settings_routes.dart';
import '../domain/ab_loop.dart';
import '../domain/play_queue.dart' show ConsecutiveErrorPolicy;
import '../domain/play_accounting.dart';
import '../domain/stream_fallback.dart' show quietRetryDelay, quietRetryLimit;
import '../domain/stream_models.dart';
import '../domain/stream_selection.dart';
import '../queue/player_server_scope.dart';
import '../service/audio_noisy.dart';
import '../service/caption_style.dart';
import '../service/playable_scene_mapper.dart';
import '../service/player_levels.dart';
import '../service/player_providers.dart' show mediaRelayProvider;
import '../service/player_service.dart';
import '../upnext/next_scene_prefetch.dart';
import '../upnext/up_next_feed.dart';
import 'first_frame_gate.dart';
import 'player_accounting.dart';
import 'player_action_row.dart';
import 'player_actions.dart';
import 'player_badges.dart';
import 'player_chapters.dart';
import 'player_details.dart';
import 'player_gestures.dart';
import 'player_launch.dart';
import 'player_layout.dart';
import 'player_pager.dart';
import 'player_panels.dart';
import 'player_resume_prompt.dart';
import 'player_screen_providers.dart';
import 'player_session_prefs.dart';
import 'player_settings_menu.dart';
import 'player_side_sheet.dart';
import 'player_sheets.dart';
import 'player_speed.dart';
import 'player_sprite_load.dart';
import 'player_stage.dart';
import 'player_swipe_levels.dart';
import 'player_tokens.dart';

part 'player_screen_controls.dart';
part 'player_screen_edits.dart';
part 'player_screen_fullscreen.dart';
part 'player_screen_handoff.dart';
part 'player_screen_keys.dart';
part 'player_screen_levels.dart';
part 'player_screen_menu.dart';
part 'player_screen_menu_pages.dart';
part 'player_screen_mini.dart';
part 'player_screen_page.dart';
part 'player_screen_pager.dart';
part 'player_screen_pickers.dart';
part 'player_screen_resume.dart';
part 'player_screen_retry.dart';
part 'player_screen_service.dart';
part 'player_screen_settings.dart';
part 'player_screen_shared.dart';
part 'player_screen_stage.dart';
part 'player_screen_stats.dart';
part 'player_screen_upnext.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({
    super.key,
    required this.sceneId,
    this.startSeconds,
    this.askResume = false,
    this.fullscreen = false,
    this.restored,
    this.listRequest,
  });

  /// Whether this page was restored after Android killed the app: it then
  /// comes back paused at the saved resume point. Read once, when the screen
  /// is made.
  final bool Function()? restored;

  /// The video list this page was opened to play ("Play all", D260).
  final PlaylistPlayRequest? listRequest;

  /// Opens in fullscreen, and Back closes it (a Feed tap, D66.10).
  final bool fullscreen;

  /// Scene the player was opened for.
  final String sceneId;

  /// Start point from the route (`?t=`); null = resume rule.
  final double? startSeconds;

  /// The entry may show the resume prompt (`?resume=ask`, O-F35).
  final bool askResume;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final GlobalKey _stageKey = GlobalKey(debugLabel: 'player-stage');
  final GlobalKey _surfaceKey = GlobalKey(debugLabel: 'player-surface');
  late final ProviderContainer _container;
  late final PlayActivitySender _sender;

  /// Scene now in the player (changes with Up next).
  late String _sceneId;
  bool _firstScene = true;

  /// The restored scene that has not played yet: it opens paused.
  String? _restoredScene;

  /// Missing files passed over in a row in a video list (D260).
  final ConsecutiveErrorPolicy _missing = ConsecutiveErrorPolicy();
  String? _captionsAutoFor; // Captions turned on once per scene (D50).

  /// The scene about to open may show the resume prompt (O-F35): the
  /// entry's own scene when it asks, and a scene tapped in Up next; never
  /// autoplay, Next or Previous.
  late bool _askResumeNow;

  PlayerLease? _lease;
  final _Live _live = _Live(); // A Feed card's player (D71.5).
  final _Pager _pg = _Pager(); // The Feed pager (D194).
  PlayerService? _service;
  String? _serviceId;

  /// Scene id opened in [_service] (null = open pending).
  String? _openedId;
  SceneDetail? _detail;
  PlayableScene? _playable;
  MediaFailure? _localFailure;
  final _Choice _choice = _Choice(); // Stream pick, quiet retry (D150).
  final SpriteLoad _sprites = SpriteLoad(); // Lazy scrub sprites (B3).
  PlayAccountingRun? _run;
  final Set<String> _savedScenes = <String>{};

  late final NextScenePrefetch _nextPre = _makeNextPrefetch(); // F5
  bool _controlsVisible = false;
  bool _controlsInstant = false; // D168.3: the last change skips the fade.
  bool? _stageFullscreen; // Full screen at the last stage build (D168.3).
  bool _sheetOpen = false;
  final _PlayerMenu _menu = _PlayerMenu(); // Settings window (D60.3).
  bool? _immersiveApplied;
  Timer? _hideTimer;
  bool _disposed = false;

  // Timeline drag (fork: pause while dragging, resume after).
  Duration? _scrub;
  bool _scrubWasPlaying = false;
  Timer? _scrubSeek;

  VideoScale _scale = VideoScale.fit;

  /// "Stats for nerds" shown over the video.
  bool _showDebug = false;

  /// Loop video (settings sheet); kept for every scene of this player.
  bool _loop = false;
  final AbLoop _ab = AbLoop(); // A-B / chapter loop (R22, E8)

  /// Press-and-hold 2x speed is active.
  bool _holding = false;

  /// Fullscreen entered by hand where the orientation does not say it
  /// (tablets; portrait videos on phones).
  late bool _fullscreenFlag = widget.fullscreen;
  _OrientationLock _lock = _OrientationLock.none;

  /// Opened from a Feed tap and still in that fullscreen (D66.10).
  late bool _feedFull = widget.fullscreen;
  final _Levels _lv = _Levels(); // Swipe brightness / volume (D67).

  /// Brief indicator over the video (mute, autoplay).
  PlayerFlash? _flash;
  int _flashSerial = 0;

  /// Playback speed for every scene of this player (null = the "default
  /// speed" setting until the user picks one).
  double? _speed;

  /// O-count shown next to its button (null = the scene's own count).
  int? _oCount;
  bool _oSaving = false;

  // Keyboard skip indicator (fork `skipIndicatorDuration`).
  int _skipSeconds = 0;
  int _skipSerial = 0;

  PlayerSnapshot _last = const PlayerSnapshot();

  /// Resume point offered by the resume prompt while it is shown (O-F35);
  /// the scene opens once a choice is made.
  Duration? _resumeAsk;
  StreamSubscription<MediaFailure>? _failureSub;
  StreamSubscription<void>? _noisySub;

  /// Full route or mini player (D52.8), the dock motion, the app showing
  /// under the page while it moves, a pause while the mini player is
  /// covered.
  PlayerPresentation? _pres;
  PlayerDockMotion? _dockMotion;
  bool _seeThrough = false;
  bool _coverPaused = false;
  bool _landingControls = false; // D158: the landed window shows controls.

  /// This screen opened over another copy of its scene (docked in the
  /// mini player, or another player page on it; a reopen): it plays that
  /// copy's player on ([_continueShared]).
  bool _overDocked = false;
  final _Shared _sh = _Shared();

  @override
  void initState() {
    super.initState();
    _sceneId = widget.sceneId;
    _askResumeNow = widget.askResume;
    if (widget.restored?.call() ?? false) _restoredScene = widget.sceneId;
    // B16 (D124): every newly opened video starts on the video alone, no
    // dim, buttons or bars; a tap shows the controls.
    _controlsVisible = false;
    WidgetsBinding.instance.addObserver(this);
    _container = ProviderScope.containerOf(context, listen: false);
    _sender = ref.read(playActivitySenderProvider);
    _registerScreen();
    // E7: headphones unplugged pause (audio focus is native, audio_noisy).
    _noisySub = ref
        .read(audioNoisyProvider)
        .becomingNoisy
        .listen((_) => unawaited(_service?.pause()));
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _scrubSeek?.cancel();
    _choice.cancel();
    _failureSub?.cancel();
    _noisySub?.cancel();
    _dockMotion?.dispose();
    _lv.levels?.dispose();
    _nextPre.dispose();
    if (_seeThrough) _pres?.controller.uncovering = false;
    _pres?.controller.withdrawExpand(this);
    _closeOut();
    if (_immersiveApplied ?? false) _restoreSystemUi();
    if (_lock != _OrientationLock.none) _releaseOrientation();
    super.dispose();
  }

  /// [setState] for the parts of this screen (its extensions in the
  /// `player_screen_*.dart` part files).
  void _rebuild(VoidCallback fn) => setState(fn);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // E7: leaving the app pauses (and the pause saves play time).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(_service?.pause());
      _lv.levels?.restore();
    } else if (state == AppLifecycleState.resumed && _lv.fullscreen) {
      // Still full screen: the swiped brightness comes back.
      _lv.levels?.enterFullscreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<PlayerLease?> lease = ref.watch(playerLeaseProvider);
    final SceneDetailState st = _watchSceneDetail();
    final UpNextState upNext = ref.watch(upNextFeedProvider(_upNextKey));
    final PlaybackPreferences prefs = ref.watch(playbackPreferencesProvider);
    // Keep the accounting inputs live while the player is open.
    ref.watch(playAccountingPolicyProvider);
    ref.watch(playActivityWriterProvider);
    final SceneDetail? detail = st.detail;
    _openWhenReady(st, lease.value);

    final PlayerPresentation? pres = PlayerPresentation.maybeOf(context);
    final bool wasMini = _isMini;
    _pres = pres;
    if (pres != null) _dockMotion ??= PlayerDockMotion(this);
    if (pres != null && pres.mini) {
      _levelsAfterFrame(fullscreen: false);
      return _miniPlayer(context, pres);
    }
    if (wasMini) {
      pres?.controller.withdrawExpand(this);
      _grow();
    }

    // YouTube: fullscreen keeps the system bars away even with the
    // controls shown; the embedded video (portrait, tablet page) keeps
    // them, so the page never jumps when the controls hide.
    final bool fullscreen = _fullscreenIn(context);
    final bool immersive = fullscreen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _applySystemUi(immersive);
    });
    _levelsAfterFrame(fullscreen: fullscreen);

    final PlayerLayoutMode mode = playerLayoutOf(
      MediaQuery.sizeOf(context),
      fullscreen: fullscreen,
    );
    final PlayerActionData actions = _actionData(detail);
    final Widget stage = _dockVideo(
      _withResumePrompt(
        _stage(
          context,
          l,
          st: st,
          upNext: upNext,
          prefs: prefs,
          lease: lease,
          fullscreen: fullscreen,
          inline: mode != PlayerLayoutMode.fullscreen,
          actions: actions,
        ),
        compact: mode != PlayerLayoutMode.fullscreen,
      ),
    );

    return _page(
      context,
      mode: mode,
      stage: stage,
      detail: detail,
      actions: actions,
      upNext: upNext,
      loading: st.phase == SceneDetailPhase.loading && lease.value != null,
    );
  }
}
