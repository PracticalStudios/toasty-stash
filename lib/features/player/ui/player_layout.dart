/// The player's page layout (D43, player mockup "Proposed blend"):
///
/// * [PlayerLayoutMode.portrait] — phones upright and tablets in portrait:
///   the video flush at the top, directly under the status bar, full
///   width with square corners (D58.5–6), as tall as the video needs up
///   to 75 % of the screen, giving that back as the page scrolls (D89 3a,
///   `player_video_fit.dart`), then the title and facts, the performers
///   and the action pills (two rows on a phone, D89 1a; one row on a
///   tablet, D89 1b, [PlayerWatchRow]) and the Up next cards (edge to
///   edge on a phone, D71.1). Only the part under the video scrolls, so
///   the video stays pinned.
/// * [PlayerLayoutMode.wide] — tablets in landscape: the video (square
///   corners, D58.5)
///   with the title and the one performers + pills row under it, and the
///   Up next side panel next to it: the same big cards, one column
///   (D71.1).
/// * [PlayerLayoutMode.fullscreen] — the video fills the window (phone
///   landscape, or fullscreen entered by hand).
///
/// The stage is passed in whole (it carries the one [GlobalKey] that keeps
/// playback running across layouts, E6). An embedded stage sees its own
/// box as the window, with no system insets: the page around it takes
/// them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../ui/ui.dart';
import '../service/player_types.dart' show PlayerSnapshot;
import '../upnext/up_next_feed.dart';
import 'player_play_list.dart';
import 'player_action_row.dart';
import 'player_fullscreen_morph.dart';
import 'player_panels.dart';
import 'player_tokens.dart';
import 'player_video_fit.dart';
import 'player_watch_row.dart';

enum PlayerLayoutMode { portrait, wide, fullscreen }

/// Which layout a window of [size] gets.
PlayerLayoutMode playerLayoutOf(Size size, {required bool fullscreen}) {
  if (fullscreen) return PlayerLayoutMode.fullscreen;
  if (size.width > size.height &&
      classifyWindow(size) == WindowClass.expanded) {
    return PlayerLayoutMode.wide;
  }
  return PlayerLayoutMode.portrait;
}

/// Largest share of the height the embedded video takes in the wide
/// layout (the title and pills stay in view under it).
const double _wideVideoMaxShare = 0.72;

/// Where [PlayerSurround] puts the video in a [window] with system insets
/// [safe] (the open's picture lands there, D71.5), at rest (not scrolled).
/// Upright, a known [videoAspect] fits the box (D89 3a,
/// [playerFitHeight]). Pure; O(1).
Rect playerStageRect(
  Size window,
  EdgeInsets safe,
  PlayerLayoutMode mode, {
  double videoAspect = StashTokens.aspectLandscape,
}) {
  const double aspect = StashTokens.aspectLandscape;
  switch (mode) {
    case PlayerLayoutMode.fullscreen:
      return Offset.zero & window;
    case PlayerLayoutMode.portrait:
      final double w = window.width - safe.left - safe.right;
      final double h = playerFitHeight(
        width: w,
        screenHeight: window.height,
        aspect: videoAspect,
      );
      return Rect.fromLTWH(safe.left, safe.top, w, h);
    case PlayerLayoutMode.wide:
      const double gap = PlayerTokens.surroundGap;
      final double column =
          window.width -
          safe.left -
          safe.right -
          3 * gap -
          PlayerTokens.sidePanelWidth;
      double h = column / aspect;
      if (h > window.height * _wideVideoMaxShare) {
        h = window.height * _wideVideoMaxShare;
      }
      return Rect.fromLTWH(
        gap + safe.left,
        StashTokens.space3 + safe.top,
        h * aspect,
        h,
      );
  }
}

class PlayerSurround extends StatefulWidget {
  const PlayerSurround({
    super.key,
    required this.mode,
    required this.stage,
    required this.detail,
    required this.actions,
    required this.onPickUpNext,
    this.loading = false,
    this.onPerformer,
    this.chrome = kAlwaysCompleteAnimation,
    this.video,
    this.videoAspectHint,
  });

  /// The video's width / height from the scene's file metadata, before the
  /// player reports its size (D158: the watch page opens at the video's
  /// real shape, not 16:9 first). A size the player reported wins.
  final double? videoAspectHint;

  /// [videoAspectHint] of [detail]: its first file's width / height, null
  /// when unknown. Pure; O(1).
  static double? metadataAspectOf(SceneDetail? detail) {
    final int w = detail?.card.primaryFile?.width ?? 0;
    final int h = detail?.card.primaryFile?.height ?? 0;
    return w > 0 && h > 0 ? w / h : null;
  }

  /// The player's state: its video size fits the upright box (D89 3a).
  /// Null (no player yet) keeps 16:9.
  final ValueListenable<PlayerSnapshot>? video;

  /// Opacity of everything but the video: it fades out as the player
  /// shrinks into the mini player and back in as it grows (D52.8).
  final Animation<double> chrome;

  /// The scene is still loading (the header shows a skeleton).
  final bool loading;

  final PlayerLayoutMode mode;
  final Widget stage;
  final SceneDetail? detail;
  final PlayerActionData actions;
  final ValueChanged<SceneCard> onPickUpNext;
  final ValueChanged<PerformerRef>? onPerformer;

  static const ValueKey<String> portraitKey = ValueKey<String>(
    'player-layout-portrait',
  );
  static const ValueKey<String> wideKey = ValueKey<String>(
    'player-layout-wide',
  );
  static const ValueKey<String> fullscreenKey = ValueKey<String>(
    'player-layout-fullscreen',
  );

  /// The page while a rotation into full screen grows the video (D180).
  static const ValueKey<String> turningKey = ValueKey<String>(
    'player-layout-turning',
  );

  @override
  State<PlayerSurround> createState() => _PlayerSurroundState();
}

class _PlayerSurroundState extends State<PlayerSurround>
    with TickerProviderStateMixin {
  /// Up next is held back on the page's first frame (review r1 P1-1: the
  /// open's heavy frame stays light). Every later layout swap (fullscreen,
  /// rotation) has the cards from its first frame: the scroll offset
  /// restored from the page storage would otherwise be clamped by the
  /// short list, and the cards would come back a frame late (D84.16).
  bool _upNextReady = false;

  /// The upright box's fitted height and the list's scroll (D89 3a).
  late final PlayerVideoFit _fit = PlayerVideoFit(vsync: this);

  /// When the page's first frame was drawn (null before it): a metadata
  /// shape that comes while the page is still opening jumps (the open's
  /// own motion hides it), a later one moves like a reported size.
  Duration? _firstFrameAt;

  /// The open (the page sliding up, 160 ms) plus the scene lookup's usual
  /// time: a metadata shape known within this of the first frame jumps.
  static const Duration _hintJumpWindow = Duration(milliseconds: 400);

  /// Two shapes this close (relative) are the same (a decoder's padding,
  /// 1920x1088 for 1920x1080: no move, D119 P3-5).
  static const double _sameShape = 0.015;

  /// D180: the watch page ↔ full screen morph (one stage, its box
  /// interpolated, `player_fullscreen_morph.dart`).
  late final PlayerFullscreenMorph _morph;

  /// The page around the video: the dock's fade (D52.8) and the morph's.
  late Animation<double> _chrome;

  /// The window at the last build (a rotation is told from it).
  Size? _window;

  /// The watch-page layout being drawn (portrait or wide; also while the
  /// morph runs toward full screen).
  PlayerLayoutMode _page = PlayerLayoutMode.portrait;

  /// Inside [didUpdateWidget]: the morph's start must not set state.
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _morph = PlayerFullscreenMorph(
      vsync: this,
      fullscreen: widget.mode == PlayerLayoutMode.fullscreen,
    )..addStatusListener(_morphStatus);
    _chrome = AnimationMin<double>(widget.chrome, _morph.chrome);
    WidgetsBinding.instance.addPostFrameCallback((Duration at) {
      _firstFrameAt = at;
      if (mounted) setState(() => _upNextReady = true);
    });
    // Known already (the mini player growing back, a handed-over
    // player, the scene's metadata): the box starts fitted, no move.
    widget.video?.addListener(_onVideo);
    _fitHint(animate: false);
    _fitVideo(animate: false);
  }

  @override
  void didUpdateWidget(PlayerSurround old) {
    super.didUpdateWidget(old);
    if (old.chrome != widget.chrome) {
      _chrome = AnimationMin<double>(widget.chrome, _morph.chrome);
    }
    final bool full = widget.mode == PlayerLayoutMode.fullscreen;
    if ((old.mode == PlayerLayoutMode.fullscreen) != full) {
      _startMorph(full);
    } else if (full) {
      _turnMidway();
    }
    if (old.video != widget.video) {
      old.video?.removeListener(_onVideo);
      widget.video?.addListener(_onVideo);
      _onVideo();
    }
    if (old.videoAspectHint != widget.videoAspectHint) {
      final Duration? first = _firstFrameAt;
      final bool opening =
          first == null ||
          SchedulerBinding.instance.currentFrameTimeStamp - first <
              _hintJumpWindow;
      _fitHint(
        animate:
            !opening &&
            widget.mode == PlayerLayoutMode.portrait &&
            !StashMotion.reduced(context),
      );
    }
  }

  @override
  void dispose() {
    widget.video?.removeListener(_onVideo);
    _fit.dispose();
    _morph.dispose();
    super.dispose();
  }

  /// D180: the layout went to or from full screen (button, swipe, F key,
  /// Back, rotation): the box grows or shrinks; the controls were already
  /// hidden at once by the screen (D179).
  void _startMorph(bool full) {
    final Size now = MediaQuery.sizeOf(context);
    final Size? was = _window;
    final bool turned =
        was != null && (was.width > was.height) != (now.width > now.height);
    Rect? place;
    if (full) {
      // Where the box is on the page now (the last layout's, before the
      // system bars leave).
      final Rect? at = _morph.place();
      if (at != null && !at.isEmpty) place = turned ? _turned(at, now) : at;
    }
    _updating = true;
    _morph.go(
      full ? 1 : 0,
      // A turn into full screen with no box to grow from: a cut.
      reduced:
          StashMotion.reduced(context) || (full && turned && place == null),
      place: place,
      chromeOff: full && turned,
    );
    _updating = false;
  }

  /// Review r1 F7: the window turned while the box grows toward full
  /// screen (a tablet turned mid-morph, a phone turned during a button
  /// morph): the place it grows from belongs to the other orientation. It
  /// goes on from where it is like a rotation into full screen: that
  /// place turned (centred in the new window), the page hidden (laid out
  /// for the other orientation), under the system turn.
  void _turnMidway() {
    final Size? was = _window;
    final Size now = MediaQuery.sizeOf(context);
    if (!_morph.moving || _morph.target != 1 || was == null) return;
    if ((was.width > was.height) == (now.width > now.height)) return;
    final Rect? at = _morph.fixedPlace ?? _morph.place();
    _updating = true;
    _morph.go(
      1,
      reduced: StashMotion.reduced(context) || at == null || at.isEmpty,
      place: at == null || at.isEmpty ? null : _turned(at, now),
      chromeOff: true,
    );
    _updating = false;
  }

  /// A rotation into full screen: the box starts at its size on the page
  /// (smaller if it does not fit), centred in the turned [window].
  static Rect _turned(Rect at, Size window) {
    final double k = math.min(
      1,
      math.min(window.width / at.width, window.height / at.height),
    );
    return Rect.fromCenter(
      center: window.center(Offset.zero),
      width: at.width * k,
      height: at.height * k,
    );
  }

  /// The box filled the window: the full-screen layout takes over.
  void _morphStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _updating || !mounted) return;
    if (_morph.target == 1) setState(() {});
  }

  void _onVideo() => _fitVideo(
    animate:
        mounted &&
        widget.mode == PlayerLayoutMode.portrait &&
        !StashMotion.reduced(context),
  );

  /// Fits the box to the video once its size is known. An unknown size
  /// (before the first frame, a new source loading) keeps the box as it
  /// is: 16:9 on a fresh page.
  void _fitVideo({required bool animate}) {
    final PlayerSnapshot? s = widget.video?.value;
    if (s == null || s.size.width <= 0 || s.size.height <= 0) return;
    _fitShape(s.aspectRatio, animate: animate);
  }

  /// Fits the box to the scene's metadata shape while the player has not
  /// reported a size (D158): the page opens at the video's real shape.
  void _fitHint({required bool animate}) {
    final double? a = widget.videoAspectHint;
    if (a == null || !a.isFinite || a <= 0) return;
    final PlayerSnapshot? s = widget.video?.value;
    if (s != null && s.size.width > 0 && s.size.height > 0) return;
    _fitShape(a, animate: animate);
  }

  void _fitShape(double aspect, {required bool animate}) {
    final double now = _fit.aspect;
    if (now > 0 && (aspect - now).abs() / now < _sameShape) return;
    _fit.fitTo(aspect, animate: animate);
  }

  /// One performers + pills row (tablets, D89 1b) or two rows (phones).
  bool _oneRow(BuildContext context) =>
      _page == PlayerLayoutMode.wide ||
      windowClassOf(context) != WindowClass.compact;

  /// At rest the layout of [PlayerSurround.mode]; while the morph runs,
  /// the watch page's (the stage drawn over it, D180).
  @override
  Widget build(BuildContext context) {
    final Size window = MediaQuery.sizeOf(context);
    _window = window;
    final bool full =
        widget.mode == PlayerLayoutMode.fullscreen && !_morph.moving;
    _page = playerLayoutOf(window, fullscreen: false);
    return PlayerMorphFrame(
      morph: _morph,
      // Review r1 F8: the page keeps its own layer; the morph's frames
      // repaint the moving stage, not the page.
      child: RepaintBoundary(
        child: full
            ? KeyedSubtree(
                key: PlayerSurround.fullscreenKey,
                child: SizedBox.expand(child: widget.stage),
              )
            : _morph.chromeOff && _morph.fixedPlace != null
            ? _turning(_morph.fixedPlace!)
            : _page == PlayerLayoutMode.wide
            ? _wide(context)
            : _portrait(context),
      ),
    );
  }

  /// A rotation into full screen: no page (it was laid out for the other
  /// orientation), only the stage's slot at the box's start, on black.
  Widget _turning(Rect at) => KeyedSubtree(
    key: PlayerSurround.turningKey,
    child: Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fromRect(rect: at, child: _embedded(widget.stage)),
      ],
    ),
  );

  Widget _portrait(BuildContext context) => Consumer(
    builder: (BuildContext context, WidgetRef ref, _) => _upright(
      context,
      // Phone: the playing list, opened, takes the page under the video.
      panel:
          MediaQuery.sizeOf(context).width < 600 &&
          ref.watch(
            upNextFeedProvider(UpNextScope.of(context))
                .select((UpNextState s) => s.playlist != null && s.listOpen),
          ),
    ),
  );

  Widget _upright(BuildContext context, {required bool panel}) {
    final StashPalette p = StashPalette.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Size window = MediaQuery.sizeOf(context);
    final double width = window.width - safe.left - safe.right;
    final bool oneRow = _oneRow(context);
    return _backdrop(
      PlayerSurround.portraitKey,
      p.wall,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // The status bar strip stays dark over the video (YouTube).
          FadeTransition(
            opacity: _chrome,
            child: SizedBox(
              height: safe.top,
              child: const ColoredBox(color: StashTokens.playerBackground),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: safe.left, right: safe.right),
            // Fits the video, shrinking toward 16:9 as the page scrolls
            // (D89 3a C).
            child: PlayerFitBox(
              fit: _fit,
              width: width,
              // With the list open a tall video is at its 16:9, as after
              // a scroll, so the list has room.
              screenHeight: panel ? 0 : window.height,
              child: _embedded(widget.stage),
            ),
          ),
          if (panel)
            Expanded(
              child: FadeTransition(
                opacity: _chrome,
                child: PlayPanel(
                  onRow: UpNextListActions.maybeOf(context)?.onRow,
                ),
              ),
            )
          else
            Expanded(
              child: FadeTransition(
                opacity: _chrome,
                child: KeyedSubtree(
                  // The handle scripts and tests know the list by.
                  key: const ValueKey<String>('player-surround-list'),
                  child: CustomScrollView(
                    // The offset comes back in the same frame after a
                    // fullscreen round trip (D84.16).
                    key: const PageStorageKey<String>(
                      'player-surround-list-portrait',
                    ),
                    controller: _fit.scroll,
                    slivers: <Widget>[
                      // The first fit − 16:9 pixels of scroll shrink the
                      // video instead (D89 3a C); none for a 16:9 video.
                      PlayerScrollRoom(
                        fit: _fit,
                        width: width,
                        screenHeight: window.height,
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          StashTokens.gutterCompact + safe.left,
                          StashTokens.space3,
                          StashTokens.gutterCompact + safe.right,
                          0,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _about(performers: !oneRow),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: oneRow ? _watchRow(safe) : _pills(safe),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.only(
                          bottom: StashTokens.space4 + safe.bottom,
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: <Widget>[
                            SliverToBoxAdapter(child: _upNextStart()),
                            // D71.1: on a phone the frames run edge to edge;
                            // tablets keep the cards inside the gutters.
                            _NextFrameSliver(
                              ready: _upNextReady,
                              child: UpNextSliver(
                                onPick: widget.onPickUpNext,
                                pending:
                                    widget.loading || widget.detail != null,
                                inset: EdgeInsets.only(
                                  left: StashTokens.gutterCompact + safe.left,
                                  right: StashTokens.gutterCompact + safe.right,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// [child] over the page colour, which fades with [chrome].
  Widget _backdrop(Key key, Color color, Widget child) => Stack(
    key: key,
    fit: StackFit.expand,
    children: <Widget>[
      FadeTransition(
        opacity: _chrome,
        child: ColoredBox(color: color),
      ),
      child,
    ],
  );

  Widget _wide(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double height = MediaQuery.sizeOf(context).height;
    const double gap = PlayerTokens.surroundGap;
    return _backdrop(
      PlayerSurround.wideKey,
      p.wall,
      Padding(
        padding: EdgeInsets.fromLTRB(
          gap + safe.left,
          StashTokens.space3 + safe.top,
          gap + safe.right,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: height * _wideVideoMaxShare,
                    ),
                    // YouTube's tablet watch page: the video starts at the
                    // column's top-left, square corners (D58.5), and the
                    // title follows right under it. (This was a Center:
                    // with the 72 % cap taller than the video it centred
                    // the video vertically in that box, leaving empty
                    // bands above it and under it, D58.6.)
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      heightFactor: 1,
                      child: AspectRatio(
                        aspectRatio: StashTokens.aspectLandscape,
                        child: _embedded(widget.stage),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FadeTransition(
                      opacity: _chrome,
                      child: KeyedSubtree(
                        // The handle scripts and tests know the list by.
                        key: const ValueKey<String>('player-surround-list'),
                        child: SingleChildScrollView(
                          // Restored in place across a rotation (D84.16).
                          key: const PageStorageKey<String>(
                            'player-surround-list-wide',
                          ),
                          padding: EdgeInsets.only(
                            top: StashTokens.space4,
                            bottom: StashTokens.space4 + safe.bottom,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _about(large: true, performers: false),
                              _watchRow(EdgeInsets.zero),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: gap),
            SizedBox(
              width: PlayerTokens.sidePanelWidth,
              child: FadeTransition(
                opacity: _chrome,
                child: KeyedSubtree(
                  // The handle scripts and tests know the panel by.
                  key: const ValueKey<String>('player-up-next-panel'),
                  child: CustomScrollView(
                    // Restored in place across a rotation (D84.16).
                    key: const PageStorageKey<String>(
                      'player-up-next-panel-scroll',
                    ),
                    slivers: <Widget>[
                      SliverToBoxAdapter(child: _upNextStart()),
                      SliverPadding(
                        padding: EdgeInsets.only(
                          bottom: StashTokens.space4 + safe.bottom,
                        ),
                        sliver: _NextFrameSliver(
                          ready: _upNextReady,
                          child: UpNextSliver(
                            onPick: widget.onPickUpNext,
                            side: true,
                            pending: widget.loading || widget.detail != null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Where Up next starts: a small gap, no title (YouTube, D52.1).
  Widget _upNextStart() => const SizedBox(height: StashTokens.space3);

  Widget _about({bool large = false, bool performers = true}) =>
      PlayerSceneHeader(
        detail: widget.detail,
        onPerformer: widget.onPerformer,
        large: large,
        performers: performers,
      );

  /// Phone upright: the pills' own row under the performers (D89 1a: the
  /// padding around it trimmed a smidge, 8 → 4 dp above and 4 → 0 dp
  /// below; the 32 dp faces keep 8 dp inside their 48 dp targets).
  ///
  /// D108: when the pills don't fit, Details, then Chapters, fold into ⋯
  /// (like the tablet row); Save stays.
  Widget _pills(EdgeInsets safe) {
    final EdgeInsets pad = EdgeInsets.fromLTRB(
      safe.left + StashTokens.gutterCompact,
      StashTokens.space1,
      safe.right + StashTokens.gutterCompact,
      0,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => PlayerActionRow(
        data: widget.actions,
        order: PlayerActionRow.fitOrder(
          context,
          widget.actions,
          playerPillOrder,
          width: box.maxWidth - pad.horizontal,
        ),
        style: PlayerActionStyle.pill,
        padding: pad,
      ),
    );
  }

  /// Tablets: performers left, pills at the right end, one 48 dp row 4 dp
  /// under the facts and 12 dp above what follows (D89 1b); inside the
  /// gutters upright, the column's edges in the wide layout.
  Widget _watchRow(EdgeInsets safe) {
    final double side = _page == PlayerLayoutMode.wide
        ? 0
        : StashTokens.gutterCompact;
    return PlayerWatchRow(
      performers: widget.detail?.card.performers ?? const <PerformerRef>[],
      actions: widget.actions,
      onPerformer: widget.onPerformer,
      padding: EdgeInsets.fromLTRB(
        safe.left + side,
        StashTokens.space1,
        safe.right + side,
        StashTokens.space3,
      ),
    );
  }

  /// The embedded stage sees its box as the window, without insets. Its
  /// slot is where the morph grows it from and shrinks it into (D180); a
  /// repaint boundary, so its own frames update wherever it is drawn.
  Widget _embedded(Widget stage) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: box.biggest,
        padding: EdgeInsets.zero,
        viewPadding: EdgeInsets.zero,
        viewInsets: EdgeInsets.zero,
      ),
      child: PlayerMorphSlot(
        morph: _morph,
        child: RepaintBoundary(child: stage),
      ),
    ),
  );
}

/// [child] once [ready], an empty sliver on the frame before (the Up next
/// cards are the heaviest part of the page's first build, review r1 P1-1;
/// see [_PlayerSurroundState._upNextReady] for every later swap).
class _NextFrameSliver extends StatelessWidget {
  const _NextFrameSliver({required this.ready, required this.child});

  final bool ready;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ready ? child : const SliverToBoxAdapter(child: SizedBox.shrink());
}
