/// One Reels page (`ReelsPage.kt:496-571`): black ground, the video, and
/// the gesture layer (D51.2, D71.9): a tap
/// pauses / plays, a double tap in the middle third likes (the screen
/// draws the heart burst), on the left / right third it seeks back /
/// forward (mirrored right-to-left; the screen draws the player's "+10"
/// chevrons), press and hold plays at 2x. Plus the list states shown in
/// place of pages.
///
/// The video's look (D90 2a, mockup D90 batch A): by default it is
/// fitted whole with even margins, between the status bar and the app's
/// bottom bar (2c-B); "Fill the screen" on brings back D85.3's edge to
/// edge (a portrait video covers, a landscape one is fitted and centred;
/// never stretched).
///
/// Loading (owner finding O-F25 over the fork's plain black): the scene's
/// screenshot stays up until the first video frame, the video crossfades
/// in over it, and the shared thin buffering ring shows only after 300 ms
/// of loading or buffering on the settled page. No play glyph while
/// loading.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/media/session_images.dart';
import '../../../app/theme/accent_controller.dart' show playerThemeProvider;
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../../player/service/player_service.dart';
import '../../player/ui/player_stage.dart' show SnapshotSelect;
import 'reels_chrome.dart';
import 'reels_pinch.dart';

/// Gestures of the video layer; the screen applies them to the settled
/// page only.
class ReelsPageGestures {
  const ReelsPageGestures({
    required this.onTap,
    required this.onDoubleTap,
    required this.onHoldStart,
    required this.onHoldEnd,
    this.onDoubleTapSeek,
  });

  final VoidCallback onTap;

  /// Double tap in the middle third at [global] (screen coordinates): like
  /// + heart burst.
  final ValueChanged<Offset> onDoubleTap;

  /// Double tap on the left / right third (D71.9): seek; true = forward
  /// (the end side). Null: every double tap likes.
  final ValueChanged<bool>? onDoubleTapSeek;

  /// Press and hold: 2x until the finger lifts.
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;
}

class ReelsPage extends StatefulWidget {
  const ReelsPage({
    super.key,
    required this.card,
    required this.service,
    required this.images,
    required this.gestures,
    this.current = false,
    this.fillScreen = false,
    this.pinching = false,
    this.paused = false,
  });

  final SceneCard? card;

  /// The settled page: the only page that shows the buffering ring.
  final bool current;

  /// D90 2a: true = edge to edge, false (default) = fitted with even
  /// margins between the status bar and the bottom bar (2c-B).
  final bool fillScreen;

  /// D101: true from the second finger down until every finger is up.
  /// Hold-to-2x is off then: a pinch or two resting fingers is not a
  /// press and hold.
  final bool pinching;

  /// D163: this reel is paused. The video's semantics then carry the
  /// value "Paused" (the glyph that used to say so is gone).
  final bool paused;

  /// The player holding this page's scene, when its surface is shown.
  final PlayerService? service;
  final SessionImageLoader? images;
  final ReelsPageGestures gestures;

  @override
  State<ReelsPage> createState() => _ReelsPageState();
}

class _ReelsPageState extends State<ReelsPage> {
  Offset? _doubleTapAt;
  double? _doubleTapX;

  /// D101 C1: how many pointers are down on the video, and whether a
  /// second one went down during the current gesture. A pinch (or two
  /// fingers resting) must not fire the tap (play / pause): the tap is
  /// dropped while [_secondPointer] is set, which clears when every
  /// pointer is up. A single tap is unchanged.
  int _pointers = 0;
  bool _secondPointer = false;

  void _pointerDown(PointerDownEvent e) {
    // A fresh gesture (no finger was down) starts single-finger; the flag
    // clears here, never on the last finger's up: the tap resolves after
    // every finger is up, so it must still see the two-finger gesture.
    if (_pointers == 0) _secondPointer = false;
    _pointers++;
    if (_pointers > 1) _secondPointer = true;
  }

  void _pointerUp(PointerEvent e) {
    if (_pointers > 0) _pointers--;
  }

  /// The tap (play / pause), dropped when the gesture was a two-finger
  /// one (during it or handled by the pinch layer).
  void _tap() {
    if (_secondPointer || widget.pinching) return;
    widget.gestures.onTap();
  }

  @override
  void didUpdateWidget(ReelsPage old) {
    super.didUpdateWidget(old);
    // D101: a second finger landed while the hold-to-2x was already on:
    // end it (harmless when it never started).
    if (widget.pinching && !old.pinching) widget.gestures.onHoldEnd();
  }

  /// A double tap: the outer thirds seek (the end side forward), the
  /// middle likes (D71.9).
  void _doubleTap(ReelsPageGestures g, double width) {
    final Offset? at = _doubleTapAt;
    final double? x = _doubleTapX;
    if (at == null) return;
    final ValueChanged<bool>? seek = g.onDoubleTapSeek;
    if (seek != null && x != null && width > 0) {
      final bool rtl = Directionality.of(context) == TextDirection.rtl;
      final double third = width / ReelsLook.doubleTapZones;
      if (x < third) return seek(rtl);
      if (x > width - third) return seek(!rtl);
    }
    g.onDoubleTap(at);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SceneCard? c = widget.card;
    final String? shot = c?.paths.screenshot;
    // D85.3: the poster follows the video's shape rule; the card's file
    // size is known before the first frame.
    final MediaFileInfo? file = c?.primaryFile;
    final bool portrait =
        file != null && file.width > 0 && file.height > file.width;
    return ColoredBox(
      color: ReelsLook.background,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double w = box.maxWidth;
          final ReelsPageGestures g = widget.gestures;
          final ImageProvider<Object>? poster = shot == null
              ? null
              : widget.images?.provider(shot);
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (poster != null)
                _Poster(
                  image: poster,
                  width: w,
                  cover: widget.fillScreen && portrait,
                  margins: widget.fillScreen
                      ? EdgeInsets.zero
                      : reelsEvenMargins(context),
                ),
              if (widget.service != null)
                _Video(
                  service: widget.service!,
                  current: widget.current,
                  fillScreen: widget.fillScreen,
                )
              else if (widget.current)
                // The settled page's player is not there yet: loading.
                const _Buffering(active: true),
              Semantics(
                label: c?.displayTitle ?? l.reelsLoadingScene,
                hint: l.reelsVideoHint,
                value: widget.paused ? l.reelsPaused : null,
                onTap: g.onTap,
                child: Listener(
                  onPointerDown: _pointerDown,
                  onPointerUp: _pointerUp,
                  onPointerCancel: _pointerUp,
                  child: GestureDetector(
                    key: const ValueKey<String>('reels-gesture-layer'),
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: _tap,
                    onDoubleTapDown: (TapDownDetails d) {
                      _doubleTapAt = d.globalPosition;
                      _doubleTapX = d.localPosition.dx;
                    },
                    onDoubleTap: () => _doubleTap(g, w),
                    onLongPressStart: (_) {
                      // D101: two or more pointers down (a pinch, or two
                      // fingers resting) is not a press and hold.
                      if (widget.pinching) return;
                      g.onHoldStart();
                    },
                    onLongPressEnd: (_) => g.onHoldEnd(),
                    onLongPressCancel: g.onHoldEnd,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The scene's screenshot under the video until its first frame (O-F25),
/// fitted like the video; black while it loads or when it fails. Decoded
/// at the page width.
class _Poster extends StatelessWidget {
  const _Poster({
    required this.image,
    required this.width,
    this.cover = false,
    this.margins = EdgeInsets.zero,
  });

  final ImageProvider<Object> image;
  final double width;

  /// Portrait scene with "Fill the screen" on (D85.3/D90): cover the
  /// page like the video will.
  final bool cover;

  /// D90 2c-B: the even margins the fitted video leaves (zero when
  /// filling).
  final EdgeInsets margins;

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final int px = (width * dpr).round();
    // Step 2: claimed, asked for again quietly; black (nothing drawn) while
    // it loads and after a failure, as before (D150).
    final Widget poster = StashPicture(
      key: const ValueKey<String>('reels-poster'),
      image: px > 0
          ? ResizeImage(image, width: px, allowUpscaling: false)
          : image,
      fit: cover ? BoxFit.cover : BoxFit.contain,
    );
    return margins == EdgeInsets.zero
        ? poster
        : Padding(padding: margins, child: poster);
  }
}

/// D90 2c-B: the fitted look's even margins, fitting the video between
/// the status bar and the app's bottom bar. The page's padding already
/// carries the bar's room from the shell (with `extendBody` the Scaffold
/// reserves the bar's height in the body's bottom padding, shown or slid
/// away), so it is used as is: adding the bar's height again fitted the
/// video 28 dp too high.
EdgeInsets reelsEvenMargins(BuildContext context) {
  final EdgeInsets safe = MediaQuery.paddingOf(context);
  return EdgeInsets.only(top: safe.top, bottom: safe.bottom);
}

/// The shared delayed buffering ring (O-F25), centered.
class _Buffering extends StatelessWidget {
  const _Buffering({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => Center(
    child: BufferingIndicator(
      key: const ValueKey<String>('reels-buffering'),
      active: active,
      semanticLabel: AppLocalizations.of(context).playerBuffering,
    ),
  );
}

/// The player surface, fitted by the video's shape once a frame is known;
/// a failure shows the error in place of the video.
class _Video extends StatelessWidget {
  const _Video({
    required this.service,
    required this.current,
    required this.fillScreen,
  });

  final PlayerService service;
  final bool current;
  final bool fillScreen;

  @override
  Widget build(BuildContext context) {
    // ux-motion r1 P3-14: rebuilt when what it draws changes, not on
    // every position tick. "Has a frame" is the service's real-frame
    // signal, not "the size is known" (blips level 1: the video layer and
    // its black ground faded in over the poster before any picture).
    return SnapshotSelect<(PlayerStatus, double, bool, bool)>(
      listenable: service.state,
      select: (PlayerSnapshot s) => (
        s.status,
        s.aspectRatio,
        s.firstFrame ?? s.size != Size.zero,
        s.buffering,
      ),
      builder: (BuildContext context, (PlayerStatus, double, bool, bool) s) =>
          _VideoBody(
            service: service,
            current: current,
            status: s.$1,
            aspect: s.$2,
            hasFrame: s.$3,
            buffering: s.$4,
            fillScreen: fillScreen,
          ),
    );
  }
}

class _VideoBody extends StatefulWidget {
  const _VideoBody({
    required this.service,
    required this.current,
    required this.status,
    required this.aspect,
    required this.hasFrame,
    required this.buffering,
    required this.fillScreen,
  });

  final PlayerService service;
  final bool current;
  final PlayerStatus status;
  final double aspect;
  final bool hasFrame;
  final bool buffering;
  final bool fillScreen;

  @override
  State<_VideoBody> createState() => _VideoBodyState();
}

class _VideoBodyState extends State<_VideoBody>
    with SingleTickerProviderStateMixin {
  final GlobalKey _surfaceKey = GlobalKey(debugLabel: 'reels-surface');
  Widget? _surface;
  PlayerService? _for;

  /// D101: the fill / fit switch slides the picture (240 ms, sheet curve);
  /// zero under reduced motion. Only a change of look animates, never a
  /// resize or the first frame.
  late final AnimationController _switch = AnimationController(vsync: this);
  Rect? _shown;
  Rect _from = Rect.zero;

  @override
  void didUpdateWidget(_VideoBody old) {
    super.didUpdateWidget(old);
    if (old.fillScreen != widget.fillScreen && _shown != null) {
      _from = _shown!;
      _switch.duration = StashMotion.of(context, ReelsPinchLook.switchTime);
      if (_switch.duration == Duration.zero) {
        _switch.value = 1;
      } else {
        _switch.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _switch.dispose();
    super.dispose();
  }

  /// The video fades in over the poster in this long (O-F25; 200 ms
  /// until perf/reels-feed-load: half of it shows the first frame 100 ms
  /// sooner on a cold start, still a fade, never a cut).
  static const Duration _crossfade = Duration(milliseconds: 100);

  @override
  Widget build(BuildContext context) {
    // D150: a reel that failed shows the loading look (poster, and the
    // ring on the settled page); no failure text.
    final bool ready = widget.status == PlayerStatus.ready;
    final bool showing = ready && widget.hasFrame;
    // Loading (no frame yet) or buffering, on the settled page only.
    final bool waiting = widget.current && (!showing || widget.buffering);
    // One surface widget per service: rebuilding the page, resizing or
    // rotating never recreates it.
    if (ready && !identical(_for, widget.service)) {
      _for = widget.service;
      _surface = widget.service.buildSurface(key: _surfaceKey);
    }
    final Widget? surface = ready ? _surface : null;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        if (surface != null)
          AnimatedOpacity(
            key: const ValueKey<String>('reels-video'),
            opacity: showing ? 1 : 0,
            duration: StashMotion.of(context, _crossfade),
            curve: StashTokens.easeSheet,
            // The fork's black page ground comes in with the video, so a
            // poster of another shape never peeks around it.
            child: ColoredBox(
              color: ReelsLook.background,
              child: _fitted(surface),
            ),
          ),
        _Buffering(active: waiting),
      ],
    );
  }

  /// The video's look. "Fill the screen" on (D85.3): a portrait video
  /// covers the whole page edge to edge like Shorts / TikTok, a landscape
  /// one keeps the fit-and-centre rule. Off (D90 2a, the default): the
  /// whole video is fitted and centred between the status bar and the
  /// app's bottom bar, leaving even margins (2c-B). The keyed box is the
  /// video's rect on screen (clipped to the page); a change of look slides
  /// it there (D101).
  Widget _fitted(Widget surface) {
    final EdgeInsets margins = reelsEvenMargins(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final Size box = c.biggest;
        final Rect target = reelsVideoRect(
          box: box,
          margins: margins,
          aspect: widget.aspect,
          fill: widget.fillScreen,
        );
        return AnimatedBuilder(
          animation: _switch,
          builder: (BuildContext context, _) {
            final bool sliding = _switch.isAnimating;
            final Rect rect = sliding
                ? Rect.lerp(
                    _from,
                    target,
                    StashTokens.easeSheet.transform(_switch.value),
                  )!
                : target;
            _shown = rect;
            final Rect visible = rect.intersect(Offset.zero & box);
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: <Widget>[
                Positioned.fromRect(
                  rect: visible.isEmpty ? Rect.zero : visible,
                  child: ClipRect(
                    key: const ValueKey<String>('reels-video-fit'),
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: rect.width,
                      maxWidth: rect.width,
                      minHeight: rect.height,
                      maxHeight: rect.height,
                      child: Transform.translate(
                        offset: Offset(
                          rect.left - visible.left,
                          rect.top - visible.top,
                        ),
                        transformHitTests: false,
                        child: surface,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// What the swipe list shows while it has no scene.
enum ReelsListState { noServer, loading, offline, error, empty }

ReelsListState reelsListStateOf({
  required bool hasSource,
  required bool started,
  required bool loading,
  required Failure? failure,
}) {
  if (!hasSource) return ReelsListState.noServer;
  if (failure != null && !loading) {
    return isConnectivityFailure(failure)
        ? ReelsListState.offline
        : ReelsListState.error;
  }
  if (!started || loading) return ReelsListState.loading;
  return ReelsListState.empty;
}

/// The page shown in place of scenes. Fork: black with a centered "No
/// results found" (`ReelsPage.kt:572-579`, bodyLarge, white). While the
/// first load runs: black and the delayed buffering ring (O-F25). The
/// fork has no offline state, and neither has this (D57.7–8): an
/// unreachable server leaves the page black and quiet until it answers;
/// an error keeps a block with a retry, or "Edit server" (in the dark
/// look) for a rejected sign-in.
class ReelsListStatePage extends StatelessWidget {
  const ReelsListStatePage({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onChangeFilter,
    this.failure,
  });

  final ReelsListState state;
  final VoidCallback onRetry;

  /// Why the load failed ([ReelsListState.error]); a rejected sign-in
  /// offers "Edit server" (A11).
  final Failure? failure;

  /// Kept for callers; the fork's empty page has no action.
  final VoidCallback onChangeFilter;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    Widget plain(String key, String text) => Center(
      child: Padding(
        padding: const EdgeInsets.all(StashTokens.space5),
        child: Text(
          text,
          key: ValueKey<String>(key),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: ReelsLook.onMedia),
        ),
      ),
    );
    final Widget child = switch (state) {
      ReelsListState.loading => Semantics(
        label: l.reelsLoadingScene,
        child: const _Buffering(active: true),
      ),
      ReelsListState.noServer => plain('reels-no-server', l.reelsNoServer),
      ReelsListState.offline => const SizedBox.expand(
        key: ValueKey<String>('reels-quiet'),
      ),
      ReelsListState.error
          when failure != null && isAuthRecoveryFailure(failure!) =>
        _DarkLook(child: AuthRecoveryBlock(failure: failure!)),
      // The page is black in every look: the block takes the dark look.
      ReelsListState.error => _DarkLook(
        child: StateBlock(
          key: const ValueKey<String>('reels-error'),
          kind: StateBlockKind.error,
          title: l.reelsErrorTitle,
          actionLabel: l.reelsRetry,
          onAction: onRetry,
        ),
      ),
      ReelsListState.empty => plain('reels-empty', l.reelsNoResults),
    };
    // D182 Q2 A: the list states crossfade.
    return ColoredBox(
      color: ReelsLook.background,
      child: StashStateSwap(phase: state, child: child),
    );
  }
}

/// [child] in the look the watch page uses in a light theme (D96.3C).
class _DarkLook extends ConsumerWidget {
  const _DarkLook({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Theme(
    data: ref.watch(playerThemeProvider) ?? Theme.of(context),
    child: child,
  );
}
