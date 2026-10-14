/// What the mini player window draws (D62): the video filling the
/// window, the controls overlaid on it and the always-visible progress
/// line, and the transform the window moves with. [MiniPlayerWindow] adds
/// the frame, the gestures and the motion.
///
/// Overlay: a light dim with expand (top start), close (top end) and
/// play / pause (centre), white glyphs with the on-media shadow. Hit areas
/// stay 48 dp or more however small the window, and grow with it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../service/caption_style.dart';
import '../service/player_service.dart';
import '../ui/player_poster.dart';
import '../ui/player_stage.dart' show SnapshotSelect;
import '../ui/player_tokens.dart';
import 'mini_player_geometry.dart';

/// Keys of the mini player's parts (tests, the navigation tester).
abstract final class MiniPlayerKeys {
  static const Key window = ValueKey<String>('mini-player');
  static const Key video = ValueKey<String>('mini-player-video');
  static const Key overlay = ValueKey<String>('mini-player-overlay');
  static const Key play = ValueKey<String>('mini-player-play');
  static const Key expand = ValueKey<String>('mini-player-expand');
  static const Key close = ValueKey<String>('mini-player-close');
  static const Key progress = ValueKey<String>('mini-player-progress');
  static const Key loading = ValueKey<String>('mini-player-loading');
}

/// The video, letterboxed with the surface colour (D51.4); the poster
/// until the first picture is really on the surface (D71.5, the
/// [PlayerPoster] the full player uses: its first-frame gate, never
/// "ready" alone). The poster is drawn with [MediaImage], so the decode
/// the full player's stage just painted shows on the first frame instead
/// of an empty (black) window while a full-size decode runs (black-blip
/// fix: the dock at "Continue watching?").
class MiniPlayerVideo extends StatelessWidget {
  const MiniPlayerVideo({
    super.key,
    required this.service,
    required this.poster,
    required this.captionStyle,
    this.surfaceKey,
  });

  final PlayerService? service;
  final ImageProvider? poster;
  final CaptionStyle captionStyle;

  /// The player screen's one key for its video surface, so the surface
  /// element moves between the full player and the mini player instead of
  /// being built again.
  final Key? surfaceKey;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final PlayerService? s = service;
    final ImageProvider? still = poster;
    return ColoredBox(
      key: MiniPlayerKeys.video,
      color: p.surface,
      child: s == null
          ? (still == null
                ? const SizedBox.expand()
                : StashSurface(
                    color: p.surface,
                    child: MediaImage(image: still, bestFit: true),
                  ))
          : Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CaptionStyleScope(
                  style: captionStyle,
                  surfaceDraws: false,
                  child: s.buildSurface(key: surfaceKey),
                ),
                if (still != null)
                  PlayerPoster(
                    key: const ValueKey<String>('mini-player-poster'),
                    poster: still,
                    service: s,
                    ground: p.surface,
                  ),
              ],
            ),
    );
  }
}

/// The controls over the video. [shown]: visible (fades); [active]: the
/// buttons take touches (not while hidden, nor just after the tap that
/// showed them, so a double tap expands instead of pressing a button).
class MiniPlayerControls extends StatelessWidget {
  const MiniPlayerControls({
    super.key,
    required this.size,
    required this.shown,
    required this.active,
    required this.playing,
    required this.onPlayPause,
    required this.onExpand,
    required this.onClose,
    this.loading = false,
  });

  final Size size;
  final bool shown;
  final bool active;
  final bool playing;

  /// The loading ring shows at the centre: the play button steps aside
  /// (its slot keeps its size).
  final bool loading;
  final VoidCallback onPlayPause;
  final VoidCallback onExpand;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    const double min = StashTokens.minTouchTarget;
    final double corner = math.max(min, size.shortestSide * 0.4);
    final double centre = math.max(min, size.height * 0.5);
    final double cornerGlyph = (size.width * 0.1).clamp(20.0, 28.0);
    final double playGlyph = (size.width * 0.18).clamp(32.0, 56.0);
    return AnimatedOpacity(
      key: MiniPlayerKeys.overlay,
      opacity: shown ? 1 : 0,
      duration: StashMotion.of(context, MiniPlayerTokens.overlayFade),
      child: IgnorePointer(
        ignoring: !shown || !active,
        child: ExcludeSemantics(
          excluding: !shown,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ColoredBox(
                color: StashTokens.playerBackground.withValues(
                  alpha: PlayerTokens.controlsDim,
                ),
              ),
              PositionedDirectional(
                start: 0,
                top: 0,
                child: _Glyph(
                  key: MiniPlayerKeys.expand,
                  box: corner,
                  glyph: cornerGlyph,
                  icon: Icons.open_in_full_rounded,
                  label: l.miniPlayerExpand,
                  onTap: onExpand,
                  align: AlignmentDirectional.topStart,
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                child: _Glyph(
                  key: MiniPlayerKeys.close,
                  box: corner,
                  glyph: cornerGlyph,
                  icon: Icons.close_rounded,
                  label: l.scenePlayerClose,
                  onTap: onClose,
                  align: AlignmentDirectional.topEnd,
                ),
              ),
              if (loading)
                Center(child: SizedBox.square(dimension: centre))
              else
                Center(
                  child: _Glyph(
                    key: MiniPlayerKeys.play,
                    box: centre,
                    glyph: playGlyph,
                    icon: playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    label: playing ? l.playerPause : l.playerPlay,
                    onTap: onPlayPause,
                    align: AlignmentDirectional.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A white glyph in a (larger) square hit area.
class _Glyph extends StatelessWidget {
  const _Glyph({
    super.key,
    required this.box,
    required this.glyph,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.align,
  });

  final double box;
  final double glyph;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final AlignmentGeometry align;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        excludeFromSemantics: true,
        child: SizedBox.square(
          dimension: box,
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space2),
            child: Align(
              alignment: align,
              child: Icon(
                icon,
                size: glyph,
                color: p.textPrimary,
                shadows: <Shadow>[
                  Shadow(
                    color: p.mediaShadow,
                    blurRadius: StashTokens.mediaShadowBlur * 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The thin progress line along the bottom edge (YouTube; accent, D57.3):
/// shown with or without the overlay.
class MiniPlayerProgress extends StatelessWidget {
  const MiniPlayerProgress({super.key, required this.service});

  final PlayerService? service;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final PlayerService? s = service;
    if (s == null) return const SizedBox.shrink();
    return ExcludeSemantics(
      // ux-motion r1 P2-6: glides between the player's reports.
      child: SnapshotSelect<(Duration, Duration, bool)>(
        listenable: s.state,
        select: (PlayerSnapshot v) =>
            (v.position, v.duration, v.playing && !v.buffering),
        builder: (BuildContext context, (Duration, Duration, bool) v) =>
            ProgressGlide(
              position: v.$1,
              duration: v.$2,
              gliding: v.$3,
              builder: (BuildContext context, Duration at) {
                final double f = v.$2 <= Duration.zero
                    ? 0
                    : (at.inMilliseconds / v.$2.inMilliseconds)
                          .clamp(0.0, 1.0)
                          .toDouble();
                return SizedBox(
                  key: MiniPlayerKeys.progress,
                  height: MiniPlayerTokens.progressHeight,
                  child: ColoredBox(
                    color: p.seekRail,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: f,
                        heightFactor: 1,
                        child: ColoredBox(color: p.action),
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}

/// Paints [child] moved and scaled onto [target] (global), measured at
/// paint time so the shell moving the resting window never shows a
/// stale frame. Null: drawn where it is laid out. With [live] the target
/// is read from it at paint time and a change only repaints (ux-motion r1
/// P3-10: a drag or a snap no longer rebuilds the window).
class MiniPlayerTransform extends SingleChildRenderObjectWidget {
  const MiniPlayerTransform({super.key, this.target, this.live, super.child});

  final Rect? target;

  /// The target while touched or moving (wins over [target]).
  final ValueListenable<Rect?>? live;

  @override
  RenderMiniPlayerTransform createRenderObject(BuildContext context) =>
      RenderMiniPlayerTransform(target, live);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMiniPlayerTransform renderObject,
  ) => renderObject
    ..target = target
    ..live = live;
}

class RenderMiniPlayerTransform extends RenderProxyBox {
  RenderMiniPlayerTransform(this._target, this._live);

  Rect? _target;
  set target(Rect? v) {
    if (v == _target) return;
    _target = v;
    markNeedsPaint();
  }

  ValueListenable<Rect?>? _live;
  set live(ValueListenable<Rect?>? v) {
    if (identical(v, _live)) return;
    if (attached) _live?.removeListener(markNeedsPaint);
    _live = v;
    if (attached) _live?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _live?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _live?.removeListener(markNeedsPaint);
    super.detach();
  }

  Matrix4? _matrix() {
    final Rect? t = _live?.value ?? _target;
    if (t == null || !hasSize || size.isEmpty) return null;
    final Offset at = localToGlobal(Offset.zero);
    final double k = t.width / size.width;
    return Matrix4.translationValues(t.left - at.dx, t.top - at.dy, 0)
      ..multiply(Matrix4.diagonal3Values(k, k, 1));
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final Matrix4? m = _matrix();
    if (m == null) return super.hitTest(result, position: position);
    return result.addWithPaintTransform(
      transform: m,
      position: position,
      hitTest: (BoxHitTestResult r, Offset p) => super.hitTest(r, position: p),
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final Matrix4? m = _matrix();
    if (m != null) transform.multiply(m);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final Matrix4? m = _matrix();
    if (m == null) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      m,
      super.paint,
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }
}
