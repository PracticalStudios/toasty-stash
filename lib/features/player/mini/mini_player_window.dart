/// The mini player as a floating video window (D62; supersedes the R44
/// phone bar and the tablet card): YouTube's current mini player. The
/// window is the video alone, in the video's own aspect ratio (D98.6), with the controls overlaid on it.
///
/// Touch: a tap shows or hides the overlay (it hides by itself after
/// [MiniPlayerTokens.overlayDwell]); a double tap or expand goes back to
/// the full player; a drag moves the window and on release it springs to
/// the nearest corner (a flick carries it across); a two-finger pinch
/// resizes it continuously (D69: any width between the min and the max,
/// kept where the fingers leave it); a fling off the
/// side it is on, or a drag half off an edge, closes it like the X.
/// A window the dock motion just landed shows its controls (fading in),
/// which then hide as after a tap (D158); until the first tap on the
/// window, a double tap on their centre button still expands (a single
/// tap there plays or pauses after [MiniPlayerTokens.doubleTap]).
/// Corner and size are kept for the session ([MiniPlayerController]).
///
/// Screen readers: the window is "Mini player, <title>" (a double tap
/// expands) with the actions Play / Pause, Expand player and Close
/// player; with accessibility navigation on, the overlay stays shown.
/// Reduced motion: no springs or slides, the window lands at once.
///
/// Cost: moving and pinching repaint the window with one transform (its
/// layout never changes until release); the shell lays it out again once
/// per release.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../service/caption_style.dart';
import '../service/player_service.dart';
import '../ui/player_stage.dart' show SnapshotSelect;
import 'mini_player_geometry.dart';
import 'mini_player_overlay.dart';

export 'mini_player_overlay.dart' show MiniPlayerKeys;

class MiniPlayerWindow extends StatefulWidget {
  const MiniPlayerWindow({
    super.key,
    required this.geometry,
    required this.live,
    required this.title,
    required this.service,
    required this.poster,
    required this.captionStyle,
    required this.onPlayPause,
    required this.onExpand,
    required this.onClose,
    required this.onPlace,
    this.surfaceKey,
    this.showControlsOnStart = false,
    this.waitingForChoice = false,
  });

  /// The player waits for the resume choice (play answers it), so the
  /// window shows its play button, never the loading ring.
  final bool waitingForChoice;

  /// The dock motion just landed the video here (D158): the controls fade
  /// in ([MiniPlayerTokens.overlayFade]; at once under reduced motion)
  /// and hide after [MiniPlayerTokens.overlayDwell] as after a tap. Read
  /// once, when the window appears.
  final bool showControlsOnStart;

  /// Where the window rests (its size; the position follows the bottom
  /// bar, read through [live] when touched).
  final MiniPlayerGeometry geometry;
  final MiniPlayerGeometry Function() live;
  final String title;

  /// Null while no player is available (the poster shows).
  final PlayerService? service;
  final ImageProvider? poster;
  final CaptionStyle captionStyle;
  final VoidCallback onPlayPause;
  final VoidCallback onExpand;
  final VoidCallback onClose;

  /// The window was moved or resized (kept for the session).
  final void Function(MiniPlayerCorner corner, double share, Size size) onPlace;

  /// The player screen's key for its video surface ([MiniPlayerVideo]).
  final Key? surfaceKey;

  @override
  State<MiniPlayerWindow> createState() => _MiniPlayerWindowState();
}

class _MiniPlayerWindowState extends State<MiniPlayerWindow>
    with SingleTickerProviderStateMixin {
  /// Drives the corner snap and the throw-away (0 → 1 between [_from] and
  /// [_to]).
  late final AnimationController _anim = AnimationController.unbounded(
    vsync: this,
  )..addListener(_tick);

  /// Where the window is drawn (global) while touched or moving; null at
  /// rest in its corner. Read at paint time ([MiniPlayerTransform.live]):
  /// moving the window repaints its layer, it does not rebuild (P3-10).
  final ValueNotifier<Rect?> _live = ValueNotifier<Rect?>(null);

  /// A finger is down on the window: the press state layer shows at once
  /// (the tap itself waits for the up, and a second tap may follow).
  final ValueNotifier<bool> _pressed = ValueNotifier<bool>(false);

  /// The window's opacity while it closes (1 → 0).
  final ValueNotifier<double> _alpha = ValueNotifier<double>(1);
  Rect _from = Rect.zero;
  Rect _to = Rect.zero;

  /// The gesture: its start, the width share it started from / reached, and
  /// whether two fingers resized it.
  Rect _start = Rect.zero;
  // The screen size when the gesture started; a turn mid-drag changes it.
  Size _dragApp = Size.zero;
  double _startShare = 0;
  double _liveShare = 0;
  bool _pinch = false;
  bool _leaving = false;

  bool _overlay = false;
  Timer? _hide;

  /// Runs for [MiniPlayerTokens.doubleTap] after a tap on the window.
  Timer? _tapWindow;

  /// The controls are showing because the dock motion landed the window
  /// (D158), with no tap on the window since: the centre button is under
  /// the user's first tap, so a double tap there must still expand (D62).
  bool _landing = false;

  /// While [_landing]: a tap on the centre button waits
  /// [MiniPlayerTokens.doubleTap] for a second tap (expand) before it
  /// plays or pauses.
  Timer? _playTap;

  @override
  void initState() {
    super.initState();
    if (widget.showControlsOnStart) {
      // After the first frame, which draws them hidden: they fade in.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_leaving) {
          _landing = true;
          _setOverlay(true);
        }
      });
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    _tapWindow?.cancel();
    _playTap?.cancel();
    _anim.dispose();
    _live.dispose();
    _pressed.dispose();
    _alpha.dispose();
    super.dispose();
  }

  bool get _reduced => StashMotion.reduced(context);

  void _tick() {
    final double t = _anim.value.clamp(0.0, 1.0);
    _live.value = Rect.lerp(_from, _to, t);
    if (_leaving) _alpha.value = 1 - t;
  }

  /// D91 6b: the device turned; the window keeps its corner relative to
  /// the screen and springs from where it was to its new place.
  @override
  void didUpdateWidget(MiniPlayerWindow old) {
    super.didUpdateWidget(old);
    if (old.geometry.app == widget.geometry.app ||
        _leaving ||
        _live.value != null ||
        _reduced ||
        !mounted) {
      return;
    }
    final Rect from = _rest();
    final Rect to = widget.geometry.box;
    if (from == to) return;
    _from = from;
    _to = to;
    _live.value = from;
    _anim.value = 0;
    unawaited(
      _anim
          .animateWith(
            SpringSimulation(
              MiniPlayerTokens.spring,
              0,
              1,
              0,
              tolerance: const Tolerance(distance: 0.002, velocity: 0.01),
            ),
          )
          .orCancel
          .then((_) {
            if (mounted) _live.value = null;
          }, onError: (Object _) {}),
    );
  }

  // ----------------------------------------------------------- overlay

  void _setOverlay(bool on) {
    _hide?.cancel();
    if (!on) _landing = false;
    if (on && !MediaQuery.accessibleNavigationOf(context)) {
      _hide = Timer(MiniPlayerTokens.overlayDwell, () {
        if (mounted) _setOverlay(false);
      });
    }
    if (on != _overlay) setState(() => _overlay = on);
  }

  void _tap() {
    // A first tap on the landed controls' centre button, then this one.
    if (_playTap?.isActive ?? false) {
      _playTap!.cancel();
      widget.onExpand();
      return;
    }
    _landing = false;
    if (_tapWindow?.isActive ?? false) {
      _tapWindow!.cancel();
      widget.onExpand();
      return;
    }
    _tapWindow = Timer(MiniPlayerTokens.doubleTap, () {
      if (mounted) setState(() {});
    });
    _setOverlay(!_overlay);
  }

  /// The centre button while [_landing]: a second tap within
  /// [MiniPlayerTokens.doubleTap] expands; a single tap plays or pauses
  /// once that time is over.
  VoidCallback _landedPlay(VoidCallback play) => () {
    if (_playTap?.isActive ?? false) {
      _playTap!.cancel();
      widget.onExpand();
      return;
    }
    _playTap = Timer(MiniPlayerTokens.doubleTap, () {
      if (mounted) play();
    });
  };

  /// A button was used: the overlay stays a while longer.
  VoidCallback _keep(VoidCallback f) => () {
    _setOverlay(true);
    f();
  };

  // ----------------------------------------------------------- gestures

  Rect _rest() {
    final RenderBox box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _scaleStart(ScaleStartDetails d) {
    if (_leaving) return;
    _anim.stop();
    _pressed.value = false;
    _start = _live.value ?? _rest();
    _dragApp = widget.live().app;
    _startShare = widget.live().share;
    _liveShare = _startShare;
    _pinch = d.pointerCount > 1;
    _live.value = _start;
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    final Rect? now = _live.value;
    if (_leaving || now == null) return;
    if (d.pointerCount > 1 || _pinch) {
      if (d.pointerCount > 1) _pinch = true;
      if (d.pointerCount < 2) return;
      final MiniPlayerGeometry g = widget.live();
      // D69: scale the width share, clamped to the min / max.
      final double share = g.sizes.clamp(_startShare * d.scale);
      _liveShare = share;
      final Size sz = MiniPlayerGeometry.sizeFor(
        g.bounds,
        g.app,
        share,
        g.aspect,
      );
      final double w = sz.width;
      final double h = sz.height;
      // Grows or shrinks from its corner.
      final MiniPlayerCorner c = g.corner;
      _live.value = Rect.fromLTWH(
        c.left ? _start.left : _start.right - w,
        c.bottom ? _start.bottom - h : _start.top,
        w,
        h,
      );
      return;
    }
    _live.value = now.shift(d.focalPointDelta);
  }

  void _scaleEnd(ScaleEndDetails d) {
    final Rect? r = _live.value;
    if (_leaving || r == null) return;
    final MiniPlayerGeometry g = widget.live();
    if (_pinch) {
      // D69: leave the size where the fingers left it (no snapping).
      _place(g, g.corner, _liveShare, r);
      return;
    }
    final Offset v = d.velocity.pixelsPerSecond;
    final Rect b = g.bounds;
    // D91 fix: a turn mid-drag leaves the held rect in the old layout. Judge
    // it inside the new screen, so only a real throw closes the window. The
    // spring still starts from [r], so nothing moves until release.
    final Rect j = _dragApp == g.app ? r : _fitInside(r, b);
    const double out = MiniPlayerTokens.dismissOutside;
    final bool onRight = j.center.dx >= b.center.dx;
    final bool flungOut =
        v.dx.abs() >= MiniPlayerTokens.dismissVelocity &&
        v.dx.abs() > v.dy.abs() &&
        (v.dx > 0) == onRight;
    if ((b.left - j.left) / j.width > out ||
        (j.right - b.right) / j.width > out ||
        flungOut) {
      _close();
      return;
    }
    if ((j.bottom - b.bottom) / j.height > out) {
      _close();
      return;
    }
    final Offset aim = j.center + v * MiniPlayerTokens.flingProjection;
    _place(g, g.nearest(aim), g.share, r);
  }

  /// [r] moved (not resized) so it lies inside [b]; if [r] is larger than
  /// [b] it is pinned to the top-left.
  static Rect _fitInside(Rect r, Rect b) {
    double fit(double v, double lo, double size, double extent) {
      final double hi = lo + extent - size;
      if (v > hi) return hi < lo ? lo : hi;
      return v < lo ? lo : v;
    }

    return Rect.fromLTWH(
      fit(r.left, b.left, r.width, b.width),
      fit(r.top, b.top, r.height, b.height),
      r.width,
      r.height,
    );
  }

  /// Keeps [corner] / width share and flies from [from] into it.
  void _place(
    MiniPlayerGeometry g,
    MiniPlayerCorner corner,
    double share,
    Rect from,
  ) {
    widget.onPlace(corner, share, g.app);
    final Rect to = g.at(corner, share).box;
    if (_reduced) {
      _live.value = null;
      return;
    }
    _from = from;
    _to = to;
    _anim.value = 0;
    unawaited(
      _anim
          .animateWith(
            SpringSimulation(
              MiniPlayerTokens.spring,
              0,
              1,
              0,
              tolerance: const Tolerance(distance: 0.002, velocity: 0.01),
            ),
          )
          .orCancel
          .then((_) {
            if (mounted) _live.value = null;
          }, onError: (Object _) {}),
    );
  }

  /// D91 6a: the X and the swipe-away close the same way: the window
  /// fades and shrinks toward its corner in [MiniPlayerTokens.closeTime],
  /// then closes (the video surface stays alive until then). Reduced
  /// motion: at once.
  void _close() {
    if (_leaving) return;
    _leaving = true;
    if (_reduced) {
      widget.onClose();
      return;
    }
    _anim.stop();
    final Rect r = _live.value ?? _rest();
    final MiniPlayerCorner c = widget.live().corner;
    const double k = MiniPlayerTokens.closeScale;
    final double w = r.width * k;
    final double h = r.height * k;
    _from = r;
    _to = Rect.fromLTWH(
      c.left ? r.left : r.right - w,
      c.bottom ? r.bottom - h : r.top,
      w,
      h,
    );
    _live.value = r;
    _anim.value = 0;
    unawaited(
      _anim
          .animateTo(
            1,
            duration: MiniPlayerTokens.closeTime,
            curve: StashTokens.easeOut,
          )
          .orCancel
          .then((_) => widget.onClose(), onError: (Object _) {}),
    );
  }

  // -------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final PlayerService? s = widget.service;
    // No player yet (the scene's details or the player are still on
    // their way): it is loading, unless the resume choice waits.
    if (s == null) {
      return _window(context, false, !widget.waitingForChoice, false);
    }
    return SnapshotSelect<(bool, bool, bool)>(
      listenable: s.state,
      select: (PlayerSnapshot v) =>
          (v.playing, _loading(v), v.status == PlayerStatus.ready),
      builder: (BuildContext context, (bool, bool, bool) v) =>
          _window(context, v.$1, v.$2, v.$3),
    );
  }

  /// Opening, buffering while it should play, or failed (D150: a failed
  /// video keeps the loading look, never a dead play button): the one
  /// loading ring shows (O-F25) and the play button steps aside, as in the
  /// player. Not while waiting for the resume choice; a stopped video
  /// keeps its play button (play prepares it again).
  bool _loading(PlayerSnapshot v) {
    if (widget.waitingForChoice) return false;
    return switch (v.status) {
      PlayerStatus.idle || PlayerStatus.opening => true,
      PlayerStatus.failed => true,
      PlayerStatus.ready => v.buffering && v.playing,
      _ => false,
    };
  }

  Widget _window(BuildContext context, bool playing, bool loading, bool ready) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Size size = widget.geometry.box.size;
    final VoidCallback keepPlay = _keep(widget.onPlayPause);
    // Screen readers activate with one action: no waiting there.
    final VoidCallback play =
        _landing && !MediaQuery.accessibleNavigationOf(context)
        ? _landedPlay(keepPlay)
        : keepPlay;
    final VoidCallback expand = widget.onExpand;
    final VoidCallback close = _close;
    return MiniPlayerTransform(
      live: _live,
      // The window moves as one layer (its shadow and clip included).
      child: ValueListenableBuilder<double>(
        valueListenable: _alpha,
        builder: (BuildContext context, double a, Widget? child) =>
            a >= 1 ? child! : Opacity(opacity: a, child: child),
        child: RepaintBoundary(
          child: Listener(
            onPointerDown: (_) => _pressed.value = true,
            onPointerUp: (_) => _pressed.value = false,
            onPointerCancel: (_) => _pressed.value = false,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: l.miniPlayerLabel(widget.title),
              hint: l.miniPlayerExpand,
              onTap: expand,
              customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
                // No play / pause while loading: nothing could play yet.
                if (!loading)
                  CustomSemanticsAction(
                    label: playing ? l.playerPause : l.playerPlay,
                  ): widget.onPlayPause,
                CustomSemanticsAction(label: l.miniPlayerExpand): expand,
                CustomSemanticsAction(label: l.scenePlayerClose): close,
              },
              child: GestureDetector(
                key: MiniPlayerKeys.window,
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: _tap,
                onScaleStart: _scaleStart,
                onScaleUpdate: _scaleUpdate,
                onScaleEnd: _scaleEnd,
                child: Material(
                  color: p.surface,
                  elevation: 4,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(StashTokens.radiusThumb),
                  ),
                  child: SizedBox.fromSize(
                    size: size,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        MiniPlayerVideo(
                          service: widget.service,
                          poster: widget.poster,
                          captionStyle: widget.captionStyle,
                          surfaceKey: widget.surfaceKey,
                        ),
                        Center(
                          child: BufferingIndicator(
                            key: MiniPlayerKeys.loading,
                            active: loading,
                            semanticLabel: ready
                                ? l.playerBuffering
                                : l.playerLoading,
                          ),
                        ),
                        MiniPlayerControls(
                          size: size,
                          loading: loading,
                          shown:
                              _overlay ||
                              MediaQuery.accessibleNavigationOf(context),
                          active: !(_tapWindow?.isActive ?? false),
                          playing: playing,
                          onPlayPause: play,
                          onExpand: expand,
                          onClose: close,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: MiniPlayerProgress(service: widget.service),
                        ),
                        // Press state layer (ux-motion r1 friction: a response
                        // within 100 ms, before the double-tap window ends).
                        IgnorePointer(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _pressed,
                            builder:
                                (BuildContext context, bool down, Widget? _) =>
                                    AnimatedOpacity(
                                      opacity: down ? 1 : 0,
                                      duration: StashMotion.of(
                                        context,
                                        StashTokens.durPressMin,
                                      ),
                                      child: ColoredBox(
                                        color: p.textPrimary.withValues(
                                          alpha: StashTokens.statePressOpacity,
                                        ),
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
