/// Whether any video is playing or preparing right now, app-wide
/// (perf/reels-feed-load, item 6 of the 2026-10-04 Reels loading
/// research): the background For you index build waits while one is, so
/// the server and the link serve the video alone.
///
/// Every `DefaultPlayerService` reports its snapshots and volume
/// ([report]); a player counts while its status is opening or it plays,
/// and stops counting when it pauses, stops, fails or is disposed ([end]).
/// D201 (and its note): the Watch page (a foreground player) and Reels
/// ([alwaysCounting]) count muted or not; a Feed preview or any other
/// preview clip counts only with sound (volume above 0), so muting it
/// stops counting and unmuting starts again.
///
/// Memory: one entry per active player (at most the native player limit,
/// 5), plus one weak flag per Reels player. O(1) per report.
library;

import 'dart:async';

import 'native_player_budget.dart' show BudgetOwner, PlayerPriority;
import 'player_types.dart';

class VideoActivity {
  VideoActivity();

  /// The app's one instance.
  static final VideoActivity shared = VideoActivity();

  final Set<Object> _active = <Object>{};

  /// Players that count muted or not (Reels); weak, so no leak.
  final Expando<bool> _always = Expando<bool>('videoActivityAlways');

  /// Marks [owner] (a Reels player) as counting muted or not; returns it.
  T alwaysCounting<T extends Object>(T owner) {
    _always[owner] = true;
    return owner;
  }

  /// Whether [owner] counts at [volume]: always for the Watch page (a
  /// foreground player) and Reels, otherwise only with sound.
  bool _counts(Object owner, double volume) =>
      volume > 0 ||
      (_always[owner] ?? false) ||
      (owner is BudgetOwner && owner.priority == PlayerPriority.foreground);

  /// A video is playing or preparing.
  bool get busy => _active.isNotEmpty;

  /// [owner]'s latest snapshot, at output [volume] (0 = muted).
  void report(Object owner, PlayerSnapshot s, {double volume = 1}) {
    final bool on = s.playing || s.status == PlayerStatus.opening;
    if (on && _counts(owner, volume)) {
      _active.add(owner);
    } else {
      _active.remove(owner);
    }
  }

  /// [owner] is gone.
  void end(Object owner) => _active.remove(owner);
}

/// How often [waitForVideoIdle] looks.
const Duration videoIdlePoll = Duration(milliseconds: 250);

/// Longest [waitForVideoIdle] waits: a guard so a build cannot stall
/// forever behind a player that never reports its end (a bug); at most
/// one index page per this long while videos play (a page is ~100 scene
/// rows, tens of KB, next to a video's MB per second).
const Duration videoIdleMaxWait = Duration(seconds: 30);

/// Completes when no video is playing or preparing ([activity]), after
/// [max], or at once when [stopped] turns true; checked every
/// [videoIdlePoll]. Timers only. O(1) per poll.
Future<void> waitForVideoIdle([
  bool Function()? stopped,
  VideoActivity? activity,
  Duration max = videoIdleMaxWait,
]) async {
  final VideoActivity a = activity ?? VideoActivity.shared;
  final int polls = max.inMicroseconds ~/ videoIdlePoll.inMicroseconds;
  for (int i = 0; a.busy; i++) {
    if (i >= polls || (stopped?.call() ?? false)) return;
    await Future<void>.delayed(videoIdlePoll);
  }
}
