/// The Home chip switch (`mockups/home-chips` `swap`; ux-motion r1 P2-7):
/// the old list fades out ([switchOut], ease-in), the new one fades and
/// slides in ([switchIn], the bars' curve) from the side of the chip.
///
/// Unlike an [AnimatedSwitcher]:
/// * a list shown for the first time is built and laid out offstage two
///   frames before the fade starts (build before move, as [PageOpenMotion]
///   does; its rows land a frame after its first build), so no frame of
///   the fade mounts a whole list;
/// * the last [keep] lists stay alive offstage (tickers off, no focus, no
///   semantics), so going back to a chip just seen mounts nothing;
/// * each list sits in its own [RepaintBoundary], so the fade and slide
///   only move and blend layers.
/// Reduced motion: the new list shows at once.
///
/// A kept list that comes back is told by its own widget (Home passes a
/// new `shownAt`; a row list then goes back to its top, D47).
library;

import 'package:flutter/material.dart';

import '../../../ui/ui.dart';

class HomeChipSwitcher extends StatefulWidget {
  const HomeChipSwitcher({
    super.key,
    required this.child,
    required this.switchIn,
    required this.switchOut,
    required this.inCurve,
    required this.slide,
    this.keep = 2,
  });

  /// The shown list; its key names it.
  final Widget child;
  final Duration switchIn;
  final Duration switchOut;
  final Curve inCurve;

  /// Horizontal slide of the incoming list (dp; its sign is the side).
  final double slide;

  /// Lists kept alive, the shown one included.
  final int keep;

  @override
  State<HomeChipSwitcher> createState() => _HomeChipSwitcherState();
}

class _Entry {
  _Entry(this.child);
  Widget child;
}

class _HomeChipSwitcherState extends State<HomeChipSwitcher>
    with TickerProviderStateMixin {
  /// Alive lists by key, most recently shown last.
  final Map<Key, _Entry> _alive = <Key, _Entry>{};

  /// The list on screen (or fading in), the one fading out, and the one
  /// built offstage for a frame before its fade.
  Key? _shown;
  Key? _leaving;
  Key? _pending;

  late final AnimationController _in = AnimationController(
    vsync: this,
    value: 1,
  );
  late final AnimationController _out = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _inCurved = CurvedAnimation(
    parent: _in,
    curve: widget.inCurve,
  );

  /// The leaving list's presence, 1 → 0: the switcher's ease-in exit,
  /// as [AnimatedSwitcher] ran it (its curve over the reversed time).
  late final CurvedAnimation _outOpacity = CurvedAnimation(
    parent: ReverseAnimation(_out),
    curve: Curves.easeIn,
  );
  double _slide = 0;

  static Key _keyOf(Widget w) => w.key ?? const ValueKey<String>('_');

  @override
  void initState() {
    super.initState();
    final Key k = _keyOf(widget.child);
    _alive[k] = _Entry(widget.child);
    _shown = k;
    _out.addStatusListener((AnimationStatus s) {
      if (s == AnimationStatus.completed && mounted) {
        setState(() {
          _leaving = null;
          _trim();
        });
      }
    });
  }

  @override
  void didUpdateWidget(HomeChipSwitcher old) {
    super.didUpdateWidget(old);
    final Key k = _keyOf(widget.child);
    final _Entry? had = _alive.remove(k);
    _alive[k] = (had ?? _Entry(widget.child))..child = widget.child;
    if (k == _shown || k == _pending) {
      _trim();
      return;
    }
    final bool reduced = StashMotion.reduced(context);
    if (had != null || reduced) {
      // Kept alive (already laid out) or no motion: switch now.
      _start(k, reduced: reduced);
    } else {
      // Built and laid out offstage for two frames (the list's first
      // build, then its rows as its cached page lands); the fade starts
      // after them.
      _pending = k;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _pending != k) return;
        WidgetsBinding.instance
          ..scheduleFrame()
          ..addPostFrameCallback((_) {
            if (!mounted || _pending != k) return;
            setState(() => _start(k, reduced: StashMotion.reduced(context)));
          });
      });
    }
    _trim();
  }

  void _start(Key k, {required bool reduced}) {
    _pending = null;
    _leaving = _shown == k ? null : _shown;
    _shown = k;
    _slide = widget.slide;
    if (reduced) {
      _in.value = 1;
      _out.value = 1;
      _leaving = null;
      return;
    }
    // A switch during a switch: the list fading in leaves from about
    // where it got to, not from fully shown.
    final double from = _in.isAnimating ? 1 - _in.value : 0;
    _in
      ..duration = widget.switchIn
      ..forward(from: 0);
    _out
      ..duration = widget.switchOut
      ..forward(from: from);
  }

  /// Keeps the shown, leaving and pending lists and the most recent
  /// others up to [HomeChipSwitcher.keep].
  void _trim() {
    int extra = widget.keep;
    for (final Key k in _alive.keys.toList().reversed) {
      final bool busy = k == _shown || k == _leaving || k == _pending;
      if (busy) {
        if (k == _shown || k == _pending) extra--;
        continue;
      }
      if (extra > 0) {
        extra--;
      } else {
        _alive.remove(k);
      }
    }
  }

  @override
  void dispose() {
    _inCurved.dispose();
    _outOpacity.dispose();
    _in.dispose();
    _out.dispose();
    super.dispose();
  }

  Widget _slot(Key k, _Entry e) {
    final bool shown = k == _shown;
    final bool leaving = k == _leaving;
    final bool onstage = shown || leaving;
    final Animation<double> opacity = shown
        ? _inCurved
        : (leaving ? _outOpacity : kAlwaysCompleteAnimation);
    return KeyedSubtree(
      key: k,
      child: Offstage(
        offstage: !onstage,
        child: TickerMode(
          // The pending list ticks too: its providers deliver its rows
          // only with tickers on (a muted consumer is paused).
          enabled: onstage || k == _pending,
          child: ExcludeFocus(
            excluding: !shown,
            child: IgnorePointer(
              ignoring: !shown,
              child: RepaintBoundary(
                child: FadeTransition(
                  opacity: opacity,
                  child: _Slide(
                    presence: opacity,
                    dx: shown ? _slide : -0.7 * _slide,
                    child: e.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Offstage lists first, then the leaving one, the shown one on top.
    final List<Widget> back = <Widget>[];
    Widget? leaving;
    Widget? shown;
    _alive.forEach((Key k, _Entry e) {
      final Widget w = _slot(k, e);
      if (k == _shown) {
        shown = w;
      } else if (k == _leaving) {
        leaving = w;
      } else {
        back.add(w);
      }
    });
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[...back, ?leaving, ?shown],
    );
  }
}

/// Moves [child] by [dx] × (1 − presence), as the switch did before
/// (only the [Transform] rebuilds per frame, not the list).
class _Slide extends AnimatedWidget {
  const _Slide({
    required Animation<double> presence,
    required this.dx,
    required this.child,
  }) : super(listenable: presence);

  final double dx;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double t = (listenable as Animation<double>).value;
    return Transform.translate(offset: Offset(dx * (1 - t), 0), child: child);
  }
}
