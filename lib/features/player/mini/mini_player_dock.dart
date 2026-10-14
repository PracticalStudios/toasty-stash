/// Where the shell shows the mini player (D52.8).
///
/// [MiniPlayerDock] sits over the shell's page and draws the docked
/// player ([MiniPlayerController.docked]) as a floating 16:9 window in
/// the corner the user left it in (D62), clear of the safe area, the
/// keyboard and the bottom bar. The bar auto-hides (D39); a window in a
/// bottom corner rides on its top edge, so it moves down with it and
/// ends on the window's bottom inset, always fully shown.
///
/// It closes the mini player when Reels comes on top, when a media tab
/// shows a player that did not come from the Feed (they play media
/// themselves: one audible player only) and when the server changes. A
/// Feed video docks over the Feed like everywhere (D57.4).
/// [MiniPlayerInset] gives the tab pages bottom padding only while the
/// window sits in a bottom corner, where it covers the end of their
/// lists; in a top corner it floats over the content with no padding.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/shell/auto_hide_bars.dart';
import '../../../app/theme/accent_controller.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/connection/stash_server.dart';
import 'mini_player.dart';

class MiniPlayerDock extends ConsumerStatefulWidget {
  const MiniPlayerDock({
    super.key,
    required this.mediaTab,
    required this.child,
  });

  /// Feed or Reels is on top: no mini player there.
  final bool mediaTab;

  /// The shell's page.
  final Widget child;

  @override
  ConsumerState<MiniPlayerDock> createState() => _MiniPlayerDockState();
}

class _MiniPlayerDockState extends ConsumerState<MiniPlayerDock>
    with SingleTickerProviderStateMixin {
  late final MiniPlayerController _ctl = ref.read(miniPlayerProvider);

  @override
  void initState() {
    super.initState();
    _ctl
      ..attachDock()
      ..mediaTab = widget.mediaTab
      ..addListener(_changed);
  }

  @override
  void didUpdateWidget(MiniPlayerDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ctl.mediaTab = widget.mediaTab;
    if (_hides() && _ctl.docked != null) _closeLater();
  }

  /// Moves the drawn aspect from [_shapeFrom] to the video's when the
  /// first frame reports its size while docked (D98.6).
  late final AnimationController _shape = AnimationController(
    vsync: this,
    duration: MiniPlayerTokens.reshape,
  )..addListener(_reshaping);
  double _shapeFrom = StashTokens.aspectLandscape;

  void _reshaping() {
    final double t = StashTokens.easeSheet.transform(_shape.value);
    _ctl.shownAspect = _shapeFrom + (_ctl.aspect - _shapeFrom) * t;
    if (mounted) setState(() {});
  }

  /// The controller's aspect changed under a docked window: reshape.
  void _followAspect() {
    if (_ctl.docked == null) {
      _shape.stop();
      return;
    }
    if (_ctl.shownAspect == _ctl.aspect) return;
    if ((MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _shape.stop();
      _ctl.shownAspect = _ctl.aspect;
      return;
    }
    _shapeFrom = _ctl.shownAspect;
    unawaited(_shape.forward(from: 0));
  }

  /// The bottom bar's hide animation followed while no window is shown
  /// (F1, the first-dock hop): [MiniPlayerController.dockBottom] is the
  /// bar's top edge at every moment, so a dock motion that starts before
  /// any window was ever shown lands on the bar, not under it.
  Animation<double>? _barsHidden;
  ShellBars? _bars;
  double _viewBottom = 0;

  /// The window's floor: the bar's top edge (it moves with auto-hide), at
  /// least the system's bottom inset.
  static double _bottomOf(ShellBars? bars, double viewBottom) {
    final bool on = bars != null && bars.active;
    final double extent = bars?.barExtent ?? 0;
    return math.max(
      on ? extent * (1 - bars.controller.hidden.value) : extent,
      viewBottom,
    );
  }

  void _syncBottom() => _ctl.dockBottom = _bottomOf(_bars, _viewBottom);

  void _followBars(ShellBars? bars, double viewBottom) {
    _bars = bars;
    _viewBottom = viewBottom;
    final Animation<double>? hidden = bars != null && bars.active
        ? bars.controller.hidden
        : null;
    if (!identical(hidden, _barsHidden)) {
      _barsHidden?.removeListener(_syncBottom);
      _barsHidden = hidden?..addListener(_syncBottom);
    }
    _syncBottom();
  }

  @override
  void dispose() {
    _barsHidden?.removeListener(_syncBottom);
    _shape.dispose();
    _ctl
      ..removeListener(_changed)
      ..detachDock();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    _followAspect();
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // A change during a build (a route body adopting) lands next frame.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  /// After this frame: the player was already left out of this build.
  void _closeLater() =>
      SchedulerBinding.instance.addPostFrameCallback((_) => _ctl.close());

  /// The tab under the mini player plays its own media and the player must
  /// leave. A media tab (Feed or Reels) always hides a player that did not
  /// come from the Feed; a Feed video docks over the Feed (D57.4), but
  /// Reels never keeps a mini player (there a swipe down is the previous
  /// reel), so a Feed-origin one leaves there too.
  bool _hides() {
    if (!widget.mediaTab) return false;
    if (!_ctl.dockedFromFeed) return true;
    final String path = GoRouter.maybeOf(context)?.state.uri.path ?? '';
    return path == AppRoutes.reels || path.startsWith('${AppRoutes.reels}/');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StashServer?>(activeServerProvider, (
      StashServer? before,
      StashServer? now,
    ) {
      if (before?.id != now?.id) _closeLater();
    });
    // Feed or Reels on top: the player leaves the tree now (it pauses and
    // saves as it closes), the controller follows after the frame.
    final MiniPlayerSlot? slot = _hides() ? null : _ctl.docked;
    final ShellBars? bars = ShellBars.maybeOf(context);
    final bool on = bars != null && bars.active;
    _followBars(bars, MediaQuery.viewPaddingOf(context).bottom);
    // D96.3C / OC194 F3: the mini player keeps the watch page's cinema
    // theme in a light look, exactly like player_route.dart.
    final ThemeData? cinema = ref.watch(playerThemeProvider);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        if (slot != null)
          AnimatedBuilder(
            animation: on ? bars.controller.hidden : kAlwaysDismissedAnimation,
            child: KeyedSubtree(key: slot.key, child: slot.child),
            builder: (BuildContext context, Widget? player) {
              final double bottom = _bottomOf(
                bars,
                MediaQuery.viewPaddingOf(context).bottom,
              );
              _ctl.dockBottom = bottom;
              final Size size = MediaQuery.sizeOf(context);
              final MiniPlayerGeometry g = MiniPlayerGeometry.of(
                size: size,
                padding: MediaQuery.paddingOf(context),
                bottom: bottom,
                keyboard: MediaQuery.viewInsetsOf(context).bottom,
                corner: _ctl.corner,
                share: _ctl.shareFor(size),
                aspect: _ctl.shownAspect,
                direction: Directionality.of(context),
              );
              final Widget presentation = PlayerPresentation(
                mini: true,
                controller: _ctl,
                slot: slot,
                geometry: g,
                child: player!,
              );
              return Positioned.fromRect(
                rect: g.box,
                child: cinema == null
                    ? presentation
                    : Theme(data: cinema, child: presentation),
              );
            },
          ),
      ],
    );
  }
}

/// Bottom padding for the tab pages while the mini player window covers
/// the end of their lists (a bottom corner, D62). The same widgets with
/// or without it, so the pages never rebuild from scratch.
class MiniPlayerInset extends ConsumerWidget {
  const MiniPlayerInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MiniPlayerController ctl = ref.watch(miniPlayerProvider);
    return ListenableBuilder(
      // P1-C2: the reshape animation changes [shownAspect] every frame;
      // the inset follows it, not only the controller's notifications.
      listenable: Listenable.merge(<Listenable>[
        ctl,
        ctl.shownAspectListenable,
      ]),
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double extra = ctl.docked == null
            ? 0
            : MiniPlayerGeometry.of(
                size: MediaQuery.sizeOf(context),
                padding: MediaQuery.paddingOf(context),
                bottom: 0,
                corner: ctl.corner,
                share: ctl.shareFor(MediaQuery.sizeOf(context)),
                aspect: ctl.shownAspect,
                direction: Directionality.of(context),
              ).inset;
        final MediaQueryData mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            padding: mq.padding.copyWith(bottom: mq.padding.bottom + extra),
          ),
          child: ShellBottomOverlay(extent: extra, child: child!),
        );
      },
    );
  }
}
