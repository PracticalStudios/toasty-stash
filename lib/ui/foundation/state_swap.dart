import 'package:flutter/widgets.dart';

import '../../app/theme/tokens.dart';
import 'motion.dart';

/// D182 Q2 A: a whole-state swap (loading, empty, error, quiet placeholder,
/// content) crossfades over 150 ms ([StashTokens.durPaneFade]) with the
/// look of [StashPaneCrossfade]: the new state is at full strength at once
/// under the old one, which fades off linearly on top (never a blank
/// frame). The leaving state takes no touches and is hidden from screen
/// readers. Reduced motion swaps in one frame.
///
/// ```dart
/// return StashStateSwap(phase: 'loading', child: spinner);
/// ```
///
/// [phase] names the state; when null the child's own key is used, else
/// one shared content identity. Only a change of phase is a swap: data
/// arriving in the same state rebuilds it in place. The content's own
/// reveal (D172: [LoadReveal]'s hold and fade, the 260 ms picture fade,
/// the delayed spinner) is not touched: screens whose loading-to-content
/// reveal D172 already animates do not route that swap through here.
///
/// Keys per state (the duplicate-key rule): every layer is keyed by its
/// own phase, and at most one layer per phase is ever in the tree. When
/// the state coming in is the one still fading out (content, loading,
/// content again inside 150 ms), that same element is brought back to the
/// front and keeps its state; no second copy is built, so a [GlobalKey]
/// or restoration id inside a state is never claimed twice. A third swap
/// during a fade drops the oldest leaving layer at once. Two DIFFERENT
/// states must not share one GlobalKey (they are both in the tree while
/// one fades out).
///
/// The layers sit in a pass-through [Stack]: the current state gets
/// exactly the constraints the parent gives, as if unwrapped.
class StashStateSwap extends StatefulWidget {
  const StashStateSwap({super.key, required this.child, this.phase});

  /// The current state's widget.
  final Widget child;

  /// Identity of the state; defaults to the child's key, else content.
  final Object? phase;

  /// Identity used for a state that has no phase and no key.
  static const Object contentPhase = 'state-swap-content';

  @override
  State<StashStateSwap> createState() => _StashStateSwapState();
}

class _StashStateSwapState extends State<StashStateSwap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: StashTokens.durPaneFade,
  )..addStatusListener(_fadeStatus);

  late final Animation<double> _leavingOpacity = ReverseAnimation(_fade);

  late Object _shown;

  /// The state fading out (null: none) and its last widget.
  Object? _leaving;
  Widget? _leavingChild;

  /// The current state's last widget, kept so it can fade out as it was.
  late Widget _shownChild;

  Object _phaseOf(StashStateSwap w) =>
      w.phase ?? w.child.key ?? StashStateSwap.contentPhase;

  @override
  void initState() {
    super.initState();
    _shown = _phaseOf(widget);
    _shownChild = widget.child;
  }

  void _fadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _leaving != null && mounted) {
      setState(() {
        _leaving = null;
        _leavingChild = null;
      });
    }
  }

  @override
  void didUpdateWidget(StashStateSwap old) {
    super.didUpdateWidget(old);
    final Object now = _phaseOf(widget);
    if (now == _shown) {
      _shownChild = widget.child;
      return;
    }
    if (StashMotion.reduced(context)) {
      _fade.stop();
      _leaving = null;
      _leavingChild = null;
    } else {
      // The state now shown starts to fade out; if the state coming in is
      // the one that was fading, it is the same element, so no copy.
      _leaving = _shown;
      _leavingChild = _shownChild;
      _fade.forward(from: 0);
    }
    _shown = now;
    _shownChild = widget.child;
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  Widget _layer(Object phase, Widget child, {required bool leaving}) =>
      KeyedSubtree(
        key: ValueKey<Object>(phase),
        // The same shape for the current and the leaving layer, so a state
        // keeps its element (and its state) when it changes sides.
        child: IgnorePointer(
          ignoring: leaving,
          child: ExcludeSemantics(
            excluding: leaving,
            child: FadeTransition(
              opacity: leaving ? _leavingOpacity : kAlwaysCompleteAnimation,
              child: child,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final Object? leaving = _leaving;
    return Stack(
      fit: StackFit.passthrough,
      alignment: AlignmentDirectional.topStart,
      children: <Widget>[
        _layer(_shown, widget.child, leaving: false),
        if (leaving != null && leaving != _shown)
          _layer(leaving, _leavingChild!, leaving: true),
      ],
    );
  }
}

/// Sliver counterpart for the states of a scrolling list (empty and
/// error blocks inside a `CustomScrollView`): the state fades in over
/// 150 ms ([StashTokens.durPaneFade]) as it appears. A sliver cannot hold
/// the old state on top of the new one (the scroll extents differ), so
/// the leaving side is not faded; content slivers are NOT wrapped (they
/// keep D172's own reveal). Give it a key per state so a new state
/// mounts a new fade. Reduced motion shows it at once.
class StashSliverStateFade extends StatefulWidget {
  const StashSliverStateFade({super.key, required this.sliver});

  final Widget sliver;

  @override
  State<StashSliverStateFade> createState() => _StashSliverStateFadeState();
}

class _StashSliverStateFadeState extends State<StashSliverStateFade>
    with SingleTickerProviderStateMixin, _FadeInOnce {
  @override
  Widget build(BuildContext context) =>
      SliverFadeTransition(opacity: _c, sliver: widget.sliver);
}

/// Box counterpart for a state that fills a sliver (the Feed's empty and
/// error blocks inside a `SliverFillRemaining`): fades in over 150 ms as
/// it appears, at once under reduced motion. Same rule as
/// [StashSliverStateFade]: only the arriving state fades.
class StashStateFadeIn extends StatefulWidget {
  const StashStateFadeIn({super.key, required this.child});

  final Widget child;

  @override
  State<StashStateFadeIn> createState() => _StashStateFadeInState();
}

class _StashStateFadeInState extends State<StashStateFadeIn>
    with SingleTickerProviderStateMixin, _FadeInOnce {
  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _c, child: widget.child);
}

/// One 150 ms fade-in from the first frame (none under reduced motion).
mixin _FadeInOnce<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: StashTokens.durPaneFade,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (StashMotion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
}
