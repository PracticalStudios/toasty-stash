part of 'player_stage.dart';

/// Callbacks from the stage to the screen.
class PlayerStageActions {
  const PlayerStageActions({
    required this.togglePlay,
    required this.seekBy,
    required this.toggleControls,
    required this.scrubStart,
    required this.scrubUpdate,
    required this.scrubEnd,
    required this.captions,
    required this.settings,
    required this.more,
    required this.addO,
    required this.close,
    required this.skipIndicatorDone,
    this.previous,
    this.next,
    this.toggleFullscreen,
    this.swipe,
    this.hold,
    this.scaleToFit,
    this.toggleAutoplay,
    this.chapters,
    this.toggleLike,
    this.closeLabel,
    this.pullDown,
    this.pullEnd,
    this.captionsAnchor,
    this.settingsAnchor,
    this.sideSwipe,
    this.upNext,
  });

  /// Opens the fullscreen Up next panel (D80.1): the TalkBack action on
  /// the video (the gesture is a swipe up, [swipe]); null outside
  /// fullscreen.
  final VoidCallback? upNext;

  /// Vertical swipes on a half set brightness / volume (D67, fullscreen
  /// only); null = plain swipes.
  final PlayerSideSwipe? sideSwipe;

  /// Label of the collapse chevron ([close]): "Minimize player" where it
  /// docks into the mini player (D52.8); null = "Close player".
  final String? closeLabel;

  /// A one-finger pull down on the video, followed live (distance), and
  /// its release (distance, velocity): the dock into the mini player
  /// (D52.8). Null: a swipe down goes to [swipe] as before.
  final ValueChanged<double>? pullDown;
  final void Function(double dy, double vy)? pullEnd;

  final VoidCallback togglePlay;

  /// Like / unlike the scene (the Feed's like, D36.6); null hides it.
  final VoidCallback? toggleLike;

  /// Relative seek (buttons, double-tap).
  final ValueChanged<Duration> seekBy;
  final VoidCallback toggleControls;
  final VoidCallback scrubStart;
  final ValueChanged<Duration> scrubUpdate;
  final ValueChanged<Duration> scrubEnd;
  final VoidCallback captions;
  final VoidCallback settings;

  /// The captions and settings buttons carry these so their windows hang
  /// under them (D60.3).
  final AnchoredWindowAnchor? captionsAnchor;
  final AnchoredWindowAnchor? settingsAnchor;
  final VoidCallback more;
  final VoidCallback addO;
  final VoidCallback close;
  final VoidCallback skipIndicatorDone;

  /// Null disables the button.
  final VoidCallback? previous;
  final VoidCallback? next;

  /// Fullscreen button and the F key; null hides the button.
  final VoidCallback? toggleFullscreen;

  /// Vertical swipe on the video.
  final ValueChanged<PlayerSwipe>? swipe;

  /// Press-and-hold 2x speed: true when the hold starts, false at release.
  final ValueChanged<bool>? hold;

  /// A pinch started while the "Crop" / "Stretch" setting is on: the
  /// setting returns to "Fit" (the pinch takes over).
  final VoidCallback? scaleToFit;

  /// Autoplay switch in the top bar.
  final VoidCallback? toggleAutoplay;

  /// Opens the chapter list (the chapter title next to the time).
  final VoidCallback? chapters;
}

/// Everything the stage shows besides the live player state.
class PlayerStageModel {
  const PlayerStageModel({
    required this.title,
    required this.skipBackSeconds,
    required this.skipForwardSeconds,
    required this.controlsVisible,
    required this.durationHint,
    this.controlsInstant = false,
    this.subtitle,
    this.markers = const <SceneMarkerCard>[],
    this.scrubber,
    this.scrubPosition,
    this.placeholderMessage,
    this.startsAt,
    this.awaitingStart = false,
    this.captionsAvailable = false,
    this.oCount = 0,
    this.oSaving = false,
    this.scale = VideoScale.fit,
    this.debugLines = const <String>[],
    this.debugLinesSpoken = const <String>[],
    this.skipIndicatorSeconds = 0,
    this.skipIndicatorSerial = 0,
    this.fullscreen = false,
    this.holding = false,
    this.flash,
    this.captionStyle = const CaptionStyle(),
    this.autoplayAvailable = false,
    this.autoplayNext = true,
    this.liked = false,
    this.poster,
    this.inline = false,
    this.actionRow,
  });

  /// The video is embedded in the page (portrait, tablet): compact
  /// controls, the bar on the bottom edge, no title or action row on the
  /// video (they are under it).
  final bool inline;

  /// The fullscreen action row (null: none).
  final PlayerActionData? actionRow;

  /// The scene's screenshot: shown while the video loads, then crossfaded
  /// into the first frame (O-F25: never a play glyph while loading).
  final ImageProvider<Object>? poster;

  final String title;

  /// The scene is liked (the Feed's like, D36.6).
  final bool liked;

  /// Second line under the fullscreen title (studio and performers).
  final String? subtitle;
  final int skipBackSeconds;
  final int skipForwardSeconds;
  final bool controlsVisible;

  /// The last change of [controlsVisible] happens at once, with no fade
  /// (D168.3: entering or leaving full screen hides the controls
  /// instantly). False: the shared quick fade (D167).
  final bool controlsInstant;

  /// Scene duration from metadata, used until the player knows it.
  final Duration durationHint;
  final List<SceneMarkerCard> markers;
  final SpriteScrubber? scrubber;

  /// Point being scrubbed (null when not scrubbing).
  final Duration? scrubPosition;

  /// Shown in the stage placeholder (no server, scene missing).
  final String? placeholderMessage;

  /// "Starts at 0:25" in the placeholder, when the start is not 0.
  final String? startsAt;

  /// The scene waits for the resume prompt's choice (O-F35): the poster
  /// shows without the loading ring.
  final bool awaitingStart;

  final bool captionsAvailable;
  final int oCount;
  final bool oSaving;
  final VideoScale scale;

  /// "Stats for nerds" lines (empty = hidden).
  final List<String> debugLines;

  /// [debugLines] as a screen reader says them (same length, or empty).
  final List<String> debugLinesSpoken;

  /// Keyboard / D-pad skip feedback while the controls are hidden
  /// (0 = none); a new serial restarts it.
  final int skipIndicatorSeconds;
  final int skipIndicatorSerial;

  /// Fullscreen (landscape on phones, or entered by hand).
  final bool fullscreen;

  /// The video is held (2x speed badge).
  final bool holding;

  /// A brief indicator from the screen (mute, speed ...).
  final PlayerFlash? flash;
  final CaptionStyle captionStyle;

  /// There is an Up next: the autoplay switch shows.
  final bool autoplayAvailable;
  final bool autoplayNext;
}
