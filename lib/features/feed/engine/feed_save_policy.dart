/// When to save the Feed state (spec §10.3, `AO:src/features/algorithm/engine.ts:350-369`,
/// `AO:src/core/init.ts:73-120`). Pure timing rules; the host owns real timers
/// and calls [FeedSavePolicy.poll] when [FeedSavePolicy.nextDeadlineMs] passes.
library;

import 'feed_constants.dart';

/// Source of the current time in epoch milliseconds (injectable for tests).
abstract interface class FeedClock {
  int nowMs();
}

/// Wall-clock [FeedClock].
final class SystemFeedClock implements FeedClock {
  const SystemFeedClock();

  @override
  int nowMs() => DateTime.now().millisecondsSinceEpoch;
}

/// Why a save is due.
enum FeedSaveReason {
  /// The single 30 s timer armed by the first unsaved change fired.
  debounce,

  /// Like / meh: save at once and cancel the timer.
  deliberate,

  /// The 5-minute interval tick while the page is visible.
  interval,

  /// The page was hidden (send-and-forget save).
  hidden,

  /// The user left the feed (send-and-forget save).
  leaveFeed,
}

/// Save timing rules:
/// - the first change arms one timer at now + 30 s; later changes do not move
///   it;
/// - a like/meh saves at once and cancels the timer;
/// - an interval tick every 5 minutes from creation saves only while visible;
/// - hiding the page and leaving the feed each save at once and leave the
///   timer alone.
final class FeedSavePolicy {
  FeedSavePolicy({
    required FeedClock clock,
    this.debounceMs = FeedConstants.saveDebounceMs,
    this.intervalMs = FeedConstants.periodicSaveMs,
  })  : _clock = clock,
        _nextIntervalMs = clock.nowMs() + intervalMs;

  final FeedClock _clock;
  final int debounceMs;
  final int intervalMs;
  int? _debounceDeadlineMs;
  int _nextIntervalMs;

  /// Time the armed debounce timer fires, or null.
  int? get debounceDeadlineMs => _debounceDeadlineMs;

  /// Earliest time [poll] can return a reason.
  int get nextDeadlineMs {
    final d = _debounceDeadlineMs;
    return d == null || d > _nextIntervalMs ? _nextIntervalMs : d;
  }

  /// An unsaved change happened. Arms the timer when not armed; returns the
  /// time it fires.
  int markChanged() => _debounceDeadlineMs ??= _clock.nowMs() + debounceMs;

  /// A like/meh happened: cancel the timer and save now.
  FeedSaveReason markDeliberate() {
    _debounceDeadlineMs = null;
    return FeedSaveReason.deliberate;
  }

  /// Saves due at the current time. A due timer is disarmed; passed interval
  /// ticks advance to the next future tick and count only when [visible].
  List<FeedSaveReason> poll({required bool visible}) {
    final now = _clock.nowMs();
    final due = <FeedSaveReason>[];
    final d = _debounceDeadlineMs;
    if (d != null && now >= d) {
      _debounceDeadlineMs = null;
      due.add(FeedSaveReason.debounce);
    }
    if (now >= _nextIntervalMs) {
      while (now >= _nextIntervalMs) {
        _nextIntervalMs += intervalMs;
      }
      if (visible) due.add(FeedSaveReason.interval);
    }
    return due;
  }

  /// The page was hidden.
  FeedSaveReason onHidden() => FeedSaveReason.hidden;

  /// The user left the feed.
  FeedSaveReason onLeaveFeed() => FeedSaveReason.leaveFeed;
}
