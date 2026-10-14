/// System back at the shell (D47): back never leaves the app by surprise
/// and never shows a "press again to exit" toast.
///
/// Back unwinds one visible step at a time. The first steps belong to
/// what is open, before the shell sees anything: a dialog, sheet, menu or
/// full-screen overlay (player, image viewer, search) closes; a screen's
/// selection or search ends (its own `PopScope`); the current tab's page
/// stack pops. Only when the tab is at its root does back reach this
/// ladder:
///
/// 1. the bars are hidden: they come back, and the list goes to its
///    start (not on Feed and Reels, where the card or reel in view
///    stays);
/// 2. another tab: Home, on "For you" when Home is at its root;
/// 3. Home on another chip: "For you";
/// 4. Home's list below its start: the start;
/// 5. otherwise (Home, For you, at the start, bars shown, nothing open)
///    the system handles back and the app goes to the background.
///
/// Step 5 is reported to Android ahead of time through the shell page's
/// [PopScope] (`canPop`), so predictive back shows the home preview only
/// then; on every other state the app keeps the gesture. The ladder reads
/// the current state only (tab, stacks, chip, bars, list offset), so it
/// works the same after rotation and after the process was restored.
///
/// Cost: a few boolean listeners; the scope rebuilds only when the
/// answer to "may the system take back?" flips.
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/state/home_controller.dart'
    show homeForYouChip, homeSelectedChipProvider;
import '../../ui/foundation/motion.dart';
import '../router/app_router.dart' show homeBranchIndex;
import '../router/nav_intents.dart';
import '../theme/tokens.dart';
import 'auto_hide_bars.dart';

/// Wraps the shell's page in the D47 back ladder.
class ShellBackLadder extends ConsumerStatefulWidget {
  const ShellBackLadder({
    super.key,
    required this.navigationShell,
    required this.bars,
    required this.child,
  });

  final StatefulNavigationShell navigationShell;
  final ShellBarsController bars;
  final Widget child;

  @override
  ConsumerState<ShellBackLadder> createState() => _ShellBackLadderState();
}

class _ShellBackLadderState extends ConsumerState<ShellBackLadder> {
  bool _systemMayExit = false;

  @override
  void initState() {
    super.initState();
    _listen(widget.bars);
    // The branch navigators exist after the first frame.
    SchedulerBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void didUpdateWidget(ShellBackLadder old) {
    super.didUpdateWidget(old);
    if (!identical(old.bars, widget.bars)) {
      _unlisten(old.bars);
      _listen(widget.bars);
    }
  }

  @override
  void dispose() {
    _unlisten(widget.bars);
    super.dispose();
  }

  void _listen(ShellBarsController b) {
    b.barsDown.addListener(_refresh);
    b.listAtTop.addListener(_refresh);
  }

  void _unlisten(ShellBarsController b) {
    b.barsDown.removeListener(_refresh);
    b.listAtTop.removeListener(_refresh);
  }

  StatefulNavigationShell get _shell => widget.navigationShell;

  /// The page stack of tab [index] has more than its root.
  bool _stackDeep(int index) =>
      _shell.route.branches[index].navigatorKey.currentState?.canPop() ??
      false;

  /// Nothing is left for back to undo: the system may take it.
  bool _atRest(String chip) =>
      _shell.currentIndex == homeBranchIndex &&
      !_stackDeep(homeBranchIndex) &&
      chip == homeForYouChip &&
      !widget.bars.barsDown.value &&
      widget.bars.listAtTop.value;

  /// Rebuilds the scope when [_atRest] flips.
  void _refresh() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _refresh());
      return;
    }
    if (_atRest(ref.read(homeSelectedChipProvider)) != _systemMayExit) {
      setState(() {});
    }
  }

  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    final ShellBarsController bars = widget.bars;
    final int index = _shell.currentIndex;
    // 1. Hidden bars come back (and the list goes to its start).
    if (bars.barsDown.value) {
      bars.show();
      if (bars.frontScrollsToTop) _toTop();
      return;
    }
    // 2. Another tab: Home.
    if (index != homeBranchIndex) {
      ref.read(navIntentsProvider).clearPending();
      _shell.goBranch(homeBranchIndex);
      if (!_stackDeep(homeBranchIndex)) _forYou();
      return;
    }
    // 3. Home on another chip: For you.
    if (ref.read(homeSelectedChipProvider) != homeForYouChip) {
      _forYou();
      return;
    }
    // 4. Home below the start of its list: the start.
    if (!bars.listAtTop.value) {
      _toTop();
      return;
    }
    // 5. Nothing left (the scope had not caught up yet): leave the app
    // as the system would have.
    unawaited(SystemNavigator.pop());
  }

  void _forYou() {
    ref.read(homeSelectedChipProvider.notifier).select(homeForYouChip);
    widget.bars.show();
  }

  void _toTop() => widget.bars.scrollFrontToTop(
    duration: StashMotion.of(context, StashTokens.durPush),
    curve: StashTokens.easeSheet,
  );

  @override
  Widget build(BuildContext context) {
    _systemMayExit = _atRest(ref.watch(homeSelectedChipProvider));
    return NotificationListener<NavigationNotification>(
      // A tab's page stack grew or shrank.
      onNotification: (_) {
        _refresh();
        return false;
      },
      child: PopScope<Object?>(
        canPop: _systemMayExit,
        onPopInvokedWithResult: _onBack,
        child: widget.child,
      ),
    );
  }
}
