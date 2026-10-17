/// The player stage (the video and everything drawn on it), ported from
/// the owner's fork (D27: `PlaybackPageContent.kt`, `PlaybackOverlay.kt`,
/// `PlaybackControls.kt`) in the "Proposed blend" of the player mockup
/// (D43), with the YouTube-player features of owner finding O-F10.
///
/// * The video (scale Fit / Crop / Stretch) with pinch zoom on top (fit,
///   fill, free zoom with pan; [PlayerZoomController]). Fullscreen fills
///   the window; embedded ([PlayerStageModel.inline]) it is the 16:9 box
///   at the top of the page.
/// * One touch layer ([PlayerGestureLayer]): tap toggles the controls;
///   double-tap on a half seeks with the "+10" / "−10" feedback (D63) and
///   never shows the controls (D84.13); each further pair adds one step
///   (D207). Single taps during feedback do nothing;
///   hold plays at 2x; a vertical swipe enters / leaves fullscreen; up in
///   fullscreen opens Up next (D80.1; TalkBack: an "Up next" action).
///   A transparent drag layer around the stage (OC85,
///   [PlayerGestureLayer.overlay]) gives those drags to a touch that
///   starts on a control button (the controls are above the touch layer);
///   a tap on a button still belongs to the button.
/// * The controls fade and rise in: top bar, previous / play / next in the
///   middle, the time row, seek bar (and the fullscreen action row) at the
///   bottom; a drag on it shows the sprite frame, time and chapter. The
///   embedded video's bar is outside the controls (D173, `_edgeBar`).
/// * At the end of a scene with an Up next, the "Up next" card.
/// * Text on the video is plain shadowed text (D18); markers on the
///   timeline are YouTube-style segments (D26).
///
/// Rebuilds: the stage rebuilds when the player's status, playing,
/// buffering, end, size, caption choice, failure or duration change, never
/// on a position update. Only the timeline and its time labels follow the
/// position (2-4 updates per second), and only while shown; the keyboard
/// skip line and the embedded bar follow it while shown. Zoom and swipe
/// offsets repaint only the video transform.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../scene/ui/scene_format.dart';
import '../service/caption_style.dart';
import '../service/player_service.dart';
import '../service/sprite_scrubber.dart';
import 'player_action_row.dart';
import 'player_badges.dart';
import 'player_chapters.dart';
import 'player_gestures.dart';
import 'player_poster.dart';
import 'player_seek_bar.dart';
import 'player_seek_feedback.dart';
import 'player_tokens.dart';
import 'player_zoom.dart';

part 'player_stage_autoplay.dart';
part 'player_stage_controls.dart';
part 'player_stage_model.dart';
part 'player_stage_overlays.dart';
part 'player_stage_preview.dart';
part 'player_stage_seek.dart';
part 'player_stage_snapshot.dart';
part 'player_stage_timeline.dart';

/// How the video fills the window (fork `playbackScaleOptions`).
enum VideoScale { fit, crop, fill }

List<Shadow> _shadow(StashPalette p) => <Shadow>[
  Shadow(color: p.mediaShadow, blurRadius: StashTokens.mediaShadowBlur * 2),
];

class PlayerStage extends StatefulWidget {
  const PlayerStage({
    super.key,
    required this.service,
    required this.model,
    required this.actions,
    this.surfaceKey,
  });

  /// Null while no player is available (loading, no server).
  final PlayerService? service;
  final PlayerStageModel model;
  final PlayerStageActions actions;

  /// The screen's surface key (moves to the mini player); null: local.
  final Key? surfaceKey;

  /// Phones get two button rows below this width.
  static const double wideButtonsWidth = 600;

  @override
  State<PlayerStage> createState() => _PlayerStageState();
}

class _PlayerStageState extends State<PlayerStage>
    with SingleTickerProviderStateMixin {
  // Double-tap overlay (fork: seekOverlayVisible / Forward / Seconds).
  bool _tapForward = true;
  int _tapSeconds = 0;
  bool _tapVisible = false;
  Timer? _tapTimer;

  /// A single tap that began during feedback stays ignored after it hides.
  _TapStart _tapStart = _TapStart.toggle;

  /// A run outlived its scene (R79): its leftover taps do nothing.
  bool _tapSwallow = false;

  /// The run revealed the paused controls (r4 P2-1): tap-through till done.
  bool _tapRevealed = false;

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _seekKey = GlobalKey();

  late final PlayerZoomController _zoom = PlayerZoomController(vsync: this);

  /// The indicator shown now: the screen's (mute, speed) or the zoom's,
  /// whichever came last.
  PlayerFlash? _flash;
  int _flashSerial = 0;

  // Marker fractions, sorted once per marker list and duration.
  List<SceneMarkerCard>? _fractionsOf;
  Duration _fractionsTotal = Duration.zero;
  List<double> _fractions = const <double>[];

  PlayerChapters _chapters = PlayerChapters.none;

  /// A pinch turned "Crop" / "Stretch" back to "Fit" (keep its zoom).
  bool _pinchSetFit = false;

  /// The time shows "-remaining" instead of the elapsed time (tap on the
  /// time, mockup blend); kept for this player.
  bool _showRemaining = false;

  void _toggleRemaining() => setState(() => _showRemaining = !_showRemaining);

  @override
  void initState() {
    super.initState();
    _takeFlash(widget.model.flash);
  }

  @override
  void didUpdateWidget(PlayerStage old) {
    super.didUpdateWidget(old);
    // Picking a scale in the settings, or a new scene, ends the zoom (not
    // the "Fit" a pinch itself asked for).
    final bool scaleChanged = old.model.scale != widget.model.scale;
    if ((scaleChanged && !_pinchSetFit) ||
        old.model.title != widget.model.title) {
      _zoom.reset();
    }
    if (scaleChanged) _pinchSetFit = false;
    if (widget.model.flash?.serial != old.model.flash?.serial) {
      _takeFlash(widget.model.flash);
    }
    // A scene change (a skip past the end, Up next, autoplay) ends the
    // run of taps; its leftover taps are swallowed (D84.13, r2 R1).
    if (old.service != widget.service ||
        old.model.title != widget.model.title) {
      _resetTapFeedback();
    }
  }

  void _takeFlash(PlayerFlash? f) {
    if (f == null) return;
    _flash = PlayerFlash(f.icon, f.text, ++_flashSerial);
  }

  /// [setState] for the double-tap logic in `player_stage_seek.dart`: an
  /// extension cannot call the protected [State.setState] itself.
  void _setTapState(VoidCallback fn) => setState(fn);

  @override
  void dispose() {
    _tapTimer?.cancel();
    _zoom.dispose();
    super.dispose();
  }

  void _pinchStart() {
    final VideoScale scale = widget.model.scale;
    if (scale == VideoScale.fit) return;
    // "Crop" continues as the fill zoom; "Stretch" starts from fit.
    _pinchSetFit = true;
    widget.actions.scaleToFit?.call();
    if (scale == VideoScale.crop) _zoom.jumpToFill();
    _zoom.begin();
  }

  void _zoomSettled(PlayerZoomMode mode) {
    final AppLocalizations l = AppLocalizations.of(context);
    final double z = _zoom.scale;
    final (IconData icon, String text) = switch (mode) {
      PlayerZoomMode.original => (
        Icons.fit_screen_rounded,
        l.playerZoomOriginal,
      ),
      PlayerZoomMode.fill => (Icons.zoom_out_map_rounded, l.playerZoomFill),
      PlayerZoomMode.free => (
        Icons.zoom_in_rounded,
        l.playerZoomFree(z.toStringAsFixed(1)),
      ),
    };
    setState(() => _flash = PlayerFlash(icon, text, ++_flashSerial));
  }

  @override
  Widget build(BuildContext context) {
    _zoom.settleDuration = StashMotion.of(context, PlayerTokens.zoomSettle);
    final PlayerService? service = widget.service;
    return ColoredBox(
      color: StashTokens.playerBackground,
      child: service == null
          ? _layers(context, const PlayerSnapshot())
          : SnapshotSelect<_StageView>(
              listenable: service.state,
              select: _StageView.new,
              builder: (BuildContext context, _StageView _) =>
                  _layers(context, service.state.value),
            ),
    );
  }

  /// Rebuilds [builder] with the live position of the service while
  /// [active]; when inactive it keeps the last built frame.
  Widget _positioned(
    PlayerSnapshot s, {
    required bool active,
    required Widget Function(BuildContext context, PlayerSnapshot s) builder,
  }) {
    final PlayerService? service = widget.service;
    if (service == null) return builder(context, s);
    return SnapshotSelect<(Duration, Duration)>(
      listenable: service.state,
      active: active,
      select: (PlayerSnapshot v) => (v.position, v.duration),
      builder: (BuildContext context, (Duration, Duration) _) =>
          builder(context, service.state.value),
    );
  }

  Widget _layers(BuildContext context, PlayerSnapshot s) {
    final AppLocalizations l = AppLocalizations.of(context);
    final PlayerStageModel m = widget.model;
    final PlayerStageActions a = widget.actions;
    // D150: a video that fails shows the loading look (poster and ring)
    // with every control still working; no failure text (the screen
    // retries quietly).
    final bool ready = s.status == PlayerStatus.ready;
    final bool placeholder = !ready;
    final bool edgeBar = m.inline; // D173
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double w = box.maxWidth;
        _zoom.layout(box.biggest, s.aspectRatio);
        final double badgeTop =
            MediaQuery.paddingOf(context).top + PlayerTokens.badgeTop;
        Widget badge(Widget child) => Positioned(
          top: badgeTop,
          left: StashTokens.space4,
          right: StashTokens.space4,
          child: Center(child: child),
        );
        final Widget stack = Stack(
          key: _stackKey,
          fit: StackFit.expand,
          clipBehavior: m.inline ? Clip.none : Clip.hardEdge, // D173 thumb
          children: <Widget>[
            if (widget.service != null)
              PlayerZoomView(controller: _zoom, child: _surface(s)),
            // The poster until the first frame is on the surface (D71.5).
            if (m.poster != null)
              PlayerPoster(
                // Keyed: an unkeyed poster was rebuilt when the surface came
                // before it (its picture faded in again: a grey flash).
                key: const ValueKey<String>('player-poster-slot'),
                poster: m.poster!,
                service: widget.service,
              ),
            if (widget.service != null)
              _captionLayer(context, box.biggest, s.aspectRatio),
            // Touch layer (below the controls).
            // A container: its own node, sized to the stage. Without it the
            // label merged into a page-wide ancestor node and TalkBack
            // saw one button over the whole window (the side pane too).
            Semantics(
              container: true,
              // Controls shown: the node only carries the Up next action (the
              // controls have no other way to the panel), so it is named by it.
              label: m.controlsVisible
                  ? (a.upNext == null ? null : l.playerUpNext)
                  : l.playerShowControls,
              button: !m.controlsVisible,
              onTap: m.controlsVisible ? null : a.toggleControls,
              customSemanticsActions: _upNextAction(l, a),
              // Record feedback before delayed single-tap recognition.
              child: Listener(
                onPointerDown: (PointerDownEvent e) {
                  _tapStart = _tapStartNow;
                },
                child: PlayerGestureLayer(
                  zoom: _zoom,
                  onTap: _onTap,
                  // Each seek step needs a complete pair (D207).
                  onDoubleTap: ready && !_tapSwallow
                      ? (Offset at) => _doubleTap(at, w)
                      : null,
                  onHoldStart: ready && s.playing && a.hold != null
                      ? () => a.hold!(true)
                      : null,
                  onHoldEnd: () => a.hold?.call(false),
                  onPinchStart: _pinchStart,
                  onSwipe: (PlayerSwipe d) => a.swipe?.call(d),
                  onPullDown: a.pullDown,
                  onPullEnd: a.pullEnd,
                  sideSwipe: a.sideSwipe,
                  onZoomSettled: _zoomSettled,
                ),
              ),
            ),
            if (_tapVisible)
              DoubleTapSeekOverlay(
                // One widget per run of taps on a side: a further pair adds
                // up and replays the chevrons (D63).
                key: ValueKey<bool>(_tapForward),
                forward: _tapForward,
                seconds: _tapSeconds,
                large: !m.inline,
              ),
            if (placeholder) _placeholder(context, l, m),
            // One ring for loading and buffering, after 300 ms (O-F25).
            Center(
              child: BufferingIndicator(
                key: const ValueKey<String>('player-buffering'),
                active:
                    m.placeholderMessage == null &&
                    !m.awaitingStart &&
                    (!ready || s.buffering),
                semanticLabel: ready ? l.playerBuffering : l.playerLoading,
              ),
            ),
            if (m.debugLines.isNotEmpty)
              _debug(context, m.debugLines, m.debugLinesSpoken),
            if (!m.controlsVisible && m.skipIndicatorSeconds != 0)
              ..._skipFeedback(context, s),
            badge(
              PlayerHoldBadge(
                visible: m.holding,
                text: l.playerSpeedOption(_speedText(PlayerTokens.holdSpeed)),
                announcement: l.playerHoldSpeedOn(
                  _speedText(PlayerTokens.holdSpeed),
                ),
              ),
            ),
            if (!m.holding) badge(PlayerFlashBadge(flash: _flash)),
            _controls(context, l, s, w, ready: ready),
            if (edgeBar) _edgeBar(context, l, s, ready: ready),
            if (m.scrubPosition != null) _scrubFeedback(context, s, w),
          ],
        );
        // OC85: the controls are above the touch layer, so a vertical drag
        // that starts on a control button never reaches it (on a tablet
        // the centre buttons cover much of where a pull down is made).
        // This transparent layer takes those drags; taps keep going to the
        // buttons under it, and a touch on the video itself is still won
        // by the touch layer inside the stack (earlier in the arena).
        return PlayerGestureLayer.overlay(
          zoom: _zoom,
          onSwipe: (PlayerSwipe d) => a.swipe?.call(d),
          onPullDown: a.pullDown,
          onPullEnd: a.pullEnd,
          sideSwipe: a.sideSwipe,
          onPinchStart: _pinchStart,
          onZoomSettled: _zoomSettled,
          child: stack,
        );
      },
    );
  }

  static String _speedText(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
}
