import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/tokens.dart';
import '../foundation/state_swap.dart';
import 'spinner.dart';

/// What a [SpinnerGate] draws right now.
enum SpinnerGatePhase {
  /// Loading, under [StashTokens.durSpinnerDelay]: nothing yet.
  waiting,

  /// The spinner is on screen (loading, or held for its minimum time).
  spinning,

  /// The content.
  content,
}

/// The one spinner rule of the app (D172 Q4 C): while [loading], nothing
/// shows for the first [StashTokens.durSpinnerDelay] (0.3 s), so a fast
/// load never flashes a spinner; after that the [spinner] shows, and once
/// shown it stays at least [StashTokens.durSpinnerMin] (0.5 s) before
/// the content replaces it.
///
/// * [builder] draws the content; it is called only when the gate shows
///   the content (never while [loading]).
/// * [waiting] fills the first 0.3 s (default: nothing, the same box the
///   spinner would sit in is left empty).
/// * A gate that starts with [loading] false shows the content at once.
/// * No failure look (D150): what a failed load shows is the caller's.
/// * Reduced motion changes nothing here: the rule is about time, and
///   [StashSpinner] already stands still.
///
/// Timing runs on frame time stamps with a ticker (not a timer) only
/// while waiting (≤ 0.3 s) or while a shown spinner finishes its minimum
/// (≤ 0.5 s), so it pauses with its route (TickerMode) and widget tests can
/// settle. Cost: one ticker callback per frame in those windows; nothing
/// while the spinner simply spins or the content is up.
class SpinnerGate extends StatefulWidget {
  const SpinnerGate({
    super.key,
    required this.loading,
    required this.builder,
    this.spinner = const StashSpinner(),
    this.waiting = const SizedBox.shrink(),
    this.holdMinimum = true,
    this.swap = false,
  });

  /// D182 Q2 A: true crossfades the spinner and the content (150 ms,
  /// [StashStateSwap]) instead of cutting; the 0.3 s delay and the 0.5 s
  /// hold (D172 Q4 C) are unchanged. Off for a spinner drawn over the
  /// content it waits for, and where a [LoadReveal] already reveals.
  final bool swap;

  /// True (the rule): once shown, the spinner stays at least
  /// [StashTokens.durSpinnerMin] after the load ends. False: it goes the
  /// moment the load ends. For a spinner that sits OVER the content it
  /// waits for (the viewer's picture layers): holding it would draw it on
  /// top of a picture that already painted. The 0.3 s delay still applies.
  /// Read live: a parent may change it between builds.
  final bool holdMinimum;

  /// The content is still loading.
  final bool loading;

  /// The content, drawn once the gate lets it through.
  final WidgetBuilder builder;

  /// The spinner (usually centered, with a semantic label).
  final Widget spinner;

  /// Drawn during the first [StashTokens.durSpinnerDelay] of a load.
  final Widget waiting;

  @override
  State<SpinnerGate> createState() => _SpinnerGateState();
}

class _SpinnerGateState extends State<SpinnerGate>
    with SingleTickerProviderStateMixin {
  late final SpinnerRule _rule = SpinnerRule(
    onChange: _changed,
    holdMinimum: widget.holdMinimum,
  );
  late final Ticker _ticker = createTicker((_) => _rule.tick(_frameNow()!));

  @override
  void initState() {
    super.initState();
    _rule.start(loading: widget.loading, now: _frameNow());
    _syncTicker();
  }

  @override
  void didUpdateWidget(SpinnerGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.holdMinimum != widget.holdMinimum) {
      _rule.setHoldMinimum(widget.holdMinimum, notify: false);
    }
    if (oldWidget.loading != widget.loading) {
      // Rebuilt right after this; no extra setState.
      _rule.setLoading(widget.loading, now: _frameNow(), notify: false);
    }
    _syncTicker();
  }

  void _changed() {
    if (!mounted) return;
    _syncTicker();
    setState(() {});
  }

  void _syncTicker() {
    if (_rule.needsClock) {
      if (!_ticker.isActive) _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget child = switch (_rule.phase) {
      SpinnerGatePhase.waiting => widget.waiting,
      SpinnerGatePhase.spinning => widget.spinner,
      SpinnerGatePhase.content => widget.builder(context),
    };
    if (!widget.swap) return child;
    return StashStateSwap(phase: _rule.phase, child: child);
  }
}

/// The time of the frame being drawn, or null outside a frame.
Duration? _frameNow() {
  final SchedulerBinding b = SchedulerBinding.instance;
  return b.schedulerPhase == SchedulerPhase.idle
      ? null
      : b.currentFrameTimeStamp;
}

/// The timing of [SpinnerGate] (D172 Q4 C), apart from widgets so a
/// list that owns its own spinner row (a load-more footer) can share it.
///
/// Times are frame time stamps: the wait counts from the frame the load
/// began in (not from the ticker's first tick a frame later). Feed it
/// [setLoading] changes and [tick] it from a ticker that runs while
/// [needsClock]; read [phase].
class SpinnerRule {
  SpinnerRule({this.onChange, bool holdMinimum = true})
    : _holdMinimum = holdMinimum;

  /// False: a shown spinner goes the moment the load ends (see
  /// [SpinnerGate.holdMinimum]). Change it with [setHoldMinimum].
  bool get holdMinimum => _holdMinimum;
  bool _holdMinimum;

  /// Called when [phase] changes on a [tick] (or a notifying
  /// [setLoading]).
  final VoidCallback? onChange;

  SpinnerGatePhase _phase = SpinnerGatePhase.content;
  bool _loading = false;

  /// When the delay window started (null: the next tick).
  Duration? _waitStart;

  /// When the spinner appeared.
  Duration _spinStart = Duration.zero;

  /// What to draw now.
  SpinnerGatePhase get phase => _phase;

  /// A ticker must run: waiting for the delay, or the load ended while the
  /// spinner has not yet had its minimum time. Not while the spinner simply
  /// spins (an endless load ticks nothing extra, and tests can settle).
  bool get needsClock =>
      _phase == SpinnerGatePhase.waiting ||
      (_phase == SpinnerGatePhase.spinning && !_loading && holdMinimum);

  /// Whether the content is loading now.
  bool get loading => _loading;

  /// Sets the first state without notifying; [now] is the current frame
  /// time (null: the first tick's).
  void start({required bool loading, Duration? now}) {
    _loading = loading;
    _phase = loading ? SpinnerGatePhase.waiting : SpinnerGatePhase.content;
    _waitStart = loading ? now : null;
  }

  /// The load started or ended at [now] (frame time; null: the next
  /// tick's).
  void setLoading(bool value, {Duration? now, bool notify = true}) {
    if (value == _loading) return;
    _loading = value;
    if (value && _phase == SpinnerGatePhase.content) {
      _waitStart = now;
      _set(SpinnerGatePhase.waiting, notify);
    } else if (!value && _phase == SpinnerGatePhase.waiting) {
      _set(SpinnerGatePhase.content, notify);
    } else if (!value &&
        _phase == SpinnerGatePhase.spinning &&
        (!holdMinimum ||
            (now != null && now - _spinStart >= StashTokens.durSpinnerMin))) {
      // Shown long enough already (or no minimum): the content at once.
      _set(SpinnerGatePhase.content, notify);
    }
    // Otherwise the minimum time is checked on the next ticks.
  }

  /// Turns the minimum time on or off. Turned off while a spinner is only
  /// being held (the load already ended), the content shows at once.
  void setHoldMinimum(bool value, {bool notify = true}) {
    if (value == _holdMinimum) return;
    _holdMinimum = value;
    if (!value && !_loading && _phase == SpinnerGatePhase.spinning) {
      _set(SpinnerGatePhase.content, notify);
    }
  }

  /// One clock step at frame time [now].
  void tick(Duration now) {
    switch (_phase) {
      case SpinnerGatePhase.waiting:
        final Duration start = _waitStart ??= now;
        if (now - start >= StashTokens.durSpinnerDelay) {
          _spinStart = now;
          _set(SpinnerGatePhase.spinning, true);
        }
      case SpinnerGatePhase.spinning:
        if (!_loading && now - _spinStart >= StashTokens.durSpinnerMin) {
          _set(SpinnerGatePhase.content, true);
        }
      case SpinnerGatePhase.content:
        break;
    }
  }

  void _set(SpinnerGatePhase next, bool notify) {
    _phase = next;
    if (notify) onChange?.call();
  }
}
