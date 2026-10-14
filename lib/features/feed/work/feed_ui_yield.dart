/// How the app's background For you build yields to the UI between two
/// chunks (repair r2, P2-4).
///
/// A chunk costs the UI isolate a few ms (graphql's result handling, the
/// generated `fromJson`, the row mapping, the drift call). Measured on
/// the phone emulator in profile mode, chunks started back to back while
/// Home scrolled raised the missed frames from ≈ 9 % to ≈ 25 %
/// (`BACKGROUND-BUILD.md`, Repair r2). So the next chunk starts only when
/// the UI is idle: no animation running (a scroll fling, a transition, a
/// ticker) and no frame pending, looked at once per [feedYieldPoll]. So
/// that the build still finishes under an animation that never stops (a
/// video player's ticker), the wait is capped at [feedYieldMaxWait]: at
/// worst one chunk per cap, and a stop predicate ends the wait at the
/// next poll. Only timers are awaited, never a frame (in
/// the background, or in a test that pumps none, a frame may never come).
/// O(1) per poll; schedules no frame.
///
/// (Not `SchedulerBinding.scheduleTask(Priority.idle)`: while an animation
/// runs, the binding re-posts its task check on every event-loop turn,
/// which starved the frames on the emulator.)
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';

/// Longest a chunk waits for the UI to be idle.
const Duration feedYieldMaxWait = Duration(milliseconds: 300);

/// How often the wait looks at the UI (about one 60 Hz frame).
const Duration feedYieldPoll = Duration(milliseconds: 16);

/// Whether nothing is animating or about to draw.
bool _uiIdle(SchedulerBinding b) =>
    b.transientCallbackCount == 0 &&
    !b.hasScheduledFrame &&
    b.schedulerPhase == SchedulerPhase.idle;

/// Completes when the UI is idle, or after [max]; returns at once when
/// [stopped] turns true (the run was disposed or backgrounded), checked on
/// every poll. Without a scheduler binding (plain Dart): the next
/// event-loop turn. The worker isolate does have a binding
/// (`feed_index_worker.dart`: `WidgetsFlutterBinding.ensureInitialized()`)
/// but does not use this yield, and must not be wired into it: a headless
/// engine that ever called `scheduleFrame` would leave `hasScheduledFrame`
/// true, so every chunk would wait the full cap (review r3, R3-N6).
Future<void> feedYieldToUi([
  bool Function()? stopped,
  Duration max = feedYieldMaxWait,
]) async {
  final SchedulerBinding binding;
  try {
    binding = SchedulerBinding.instance;
  } catch (_) {
    return Future<void>.delayed(Duration.zero);
  }
  // Counted in polls (timer time), not a stopwatch.
  final int polls = max.inMicroseconds ~/ feedYieldPoll.inMicroseconds;
  for (int i = 0; !_uiIdle(binding); i++) {
    if (i >= polls || (stopped?.call() ?? false)) return;
    await Future<void>.delayed(feedYieldPoll);
  }
}

/// Longest the build waits for the screens' own network work (their
/// GraphQL reads, the pictures they show) before it asks for its next page
/// anyway (first-load fix): under traffic that never stops, at most one
/// index page per this long, so the build still ends.
const Duration feedForegroundMaxWait = Duration(seconds: 2);

/// How often that wait looks.
const Duration feedForegroundPoll = Duration(milliseconds: 50);

/// Completes when [busy] is false (no foreground request in flight), after
/// [max], or at once when [stopped] turns true; checked every
/// [feedForegroundPoll]. Timers only. O(1) per poll plus [busy]'s cost.
Future<void> feedYieldToForeground(
  bool Function() busy, [
  bool Function()? stopped,
  Duration max = feedForegroundMaxWait,
]) async {
  final int polls = max.inMicroseconds ~/ feedForegroundPoll.inMicroseconds;
  for (int i = 0; busy(); i++) {
    if (i >= polls || (stopped?.call() ?? false)) return;
    await Future<void>.delayed(feedForegroundPoll);
  }
}
