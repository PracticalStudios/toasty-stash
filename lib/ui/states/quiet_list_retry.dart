import 'dart:async';

import 'package:flutter/widgets.dart';

/// A failed list or detail read, retried quietly (media rework R6, D144.3,
/// D150): [child] is the loading look (a spinner, the quiet placeholder,
/// nothing), never failure text or a Retry button, and [onRetry] is called
/// on a backoff while the widget is shown.
///
/// * [timed] (the default): waits 1, 2, 4, 8, 16 and 30 s (6 tries), then
///   every 5 min (the slow lane: a read that fails the same way every time,
///   e.g. a GraphQL validation error on an older server).
/// * [timed] false (a connectivity failure): no timer of its own; the
///   session's `QuietRetry` probes and [serverBack] brings it back.
/// * A change of [serverBack] (the server answers again) retries at once
///   and starts the backoff over (the next wait is 1 s again).
/// * A change of [reads] (a read of the same source succeeded since the
///   last failure) starts the backoff over too, so one long outage does
///   not slow every later failure of that list. [reads] must count only
///   successes of the read this widget retries (its list page, its list):
///   a count that a read caused by [onRetry] itself can change would
///   reset the backoff on every try and read every 1-2 s forever (review
///   media-rework-step3-r2 P1-1).
/// * Nothing is retried while [TickerMode] is off (a covered route): a
///   timed or server-back retry that came due meanwhile goes when it is
///   back on.
///
/// [retryKey] (the list or controller object) keeps the try count across
/// remounts: a retry usually swaps this widget for the list's loading look,
/// and a new failure must continue the backoff, not start it over at 1 s.
/// [retrySlot] tells apart the reads of one [retryKey] (a list page): each
/// slot keeps its own tries and [reads], so two failed pages on screen
/// neither share a try count nor reset each other.
///
/// The name `QuietRetry` is the session's offline probe; this one belongs to
/// one failed read on screen. Memory: one timer, and per [retryKey] one
/// small record per [retrySlot] (weakly held).
class QuietListRetry extends StatefulWidget {
  const QuietListRetry({
    super.key,
    required this.onRetry,
    required this.child,
    this.timed = true,
    this.serverBack = 0,
    this.retryKey,
    this.retrySlot,
    this.reads,
  });

  final VoidCallback? onRetry;
  final Widget child;
  final bool timed;
  final int serverBack;
  final Object? retryKey;

  /// Which read of [retryKey] this is (e.g. a list page number); null:
  /// the whole source. Compared with `==`.
  final Object? retrySlot;

  /// How many reads of [retryKey]'s source have succeeded so far (any
  /// count that changes on a success); null: only [serverBack] resets the
  /// backoff.
  final int? reads;

  /// Tries per [retryKey] and [retrySlot], weakly held by the key.
  static final Expando<Map<Object?, _Backoff>> _backoffs =
      Expando<Map<Object?, _Backoff>>('quiet list retries');

  /// Waits of the fast lane; the last one repeats until [slowAfter] tries.
  static const List<Duration> backoff = <Duration>[
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 16),
    Duration(seconds: 30),
  ];
  static const int slowAfter = 6;
  static const Duration slow = Duration(minutes: 5);

  @override
  State<QuietListRetry> createState() => _QuietListRetryState();
}

/// One read's retry state: tries so far and the [QuietListRetry.reads]
/// value seen when they were counted.
class _Backoff {
  int tries = 0;
  int? reads;
}

class _QuietListRetryState extends State<QuietListRetry> {
  Timer? _timer;
  final _Backoff _own = _Backoff();

  _Backoff get _backoff {
    final Object? k = widget.retryKey;
    if (k == null) return _own;
    final Map<Object?, _Backoff> slots = QuietListRetry._backoffs[k] ??=
        <Object?, _Backoff>{};
    return slots[widget.retrySlot] ??= _Backoff();
  }

  int get _tries => _backoff.tries;
  set _tries(int v) => _backoff.tries = v;

  /// A read succeeded since the tries were counted: start over.
  void _syncReads() {
    final int? reads = widget.reads;
    if (reads == null) return;
    final _Backoff b = _backoff;
    if (b.reads == reads) return;
    if (b.reads != null) b.tries = 0;
    b.reads = reads;
  }

  bool _active = true;
  bool _due = false;

  /// Whether the retry that came due while covered is a backoff step (a
  /// timed one) or not (server-back).
  bool _dueCounts = true;

  @override
  void initState() {
    super.initState();
    _syncReads();
    _arm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool active = TickerMode.valuesOf(context).enabled;
    if (active == _active) return;
    _active = active;
    if (active && _due) {
      _due = false;
      final bool count = _dueCounts;
      _dueCounts = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _retry(count: count));
    }
  }

  @override
  void didUpdateWidget(QuietListRetry old) {
    super.didUpdateWidget(old);
    _syncReads();
    if (old.serverBack != widget.serverBack) {
      // The immediate retry is not a backoff step: the next wait is 1 s.
      _tries = 0;
      if (!_active) {
        // Covered: it goes when the route shows again (no own read now).
        _timer?.cancel();
        _timer = null;
        _due = true;
        _dueCounts = false;
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _retry(count: false));
    } else if (old.timed != widget.timed) {
      _arm();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _arm() {
    _timer?.cancel();
    _timer = null;
    if (!widget.timed) return;
    final Duration wait = _tries >= QuietListRetry.slowAfter
        ? QuietListRetry.slow
        : QuietListRetry.backoff[_tries.clamp(
            0,
            QuietListRetry.backoff.length - 1,
          )];
    _timer = Timer(wait, () {
      _timer = null;
      if (!mounted) return;
      if (!_active) {
        _due = true;
        return;
      }
      _retry();
    });
  }

  void _retry({bool count = true}) {
    if (!mounted) return;
    if (count) _tries++;
    widget.onRetry?.call();
    // Still failing after this read, the widget stays and the next wait
    // starts; a read that succeeds replaces this widget.
    _arm();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
