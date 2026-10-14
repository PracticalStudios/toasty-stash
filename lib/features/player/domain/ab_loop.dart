/// A-B repeat and marker (chapter) loop (R22; FEATURE-PARITY E8 and D2).
///
/// The owner's fork has neither (only whole-scene repeat), so this
/// follows the Stash web UI v0.31.1 (`abLoopPlugin` in its scene player):
/// * one control cycles: set A at the current time → set B (the loop
///   starts) → clear;
/// * a marker's "Loop" plays from the marker's start and repeats its
///   range (the web offers it for markers with an end time; here a
///   marker without one repeats its chapter, up to the next marker or the
///   end of the scene);
/// * while the loop is on, playback past B or before A jumps to A
///   (`loopIfAfterEnd` / `loopIfBeforeStart`), and the end of the scene
///   inside the loop plays A again instead of ending;
/// * picking a marker outside the loop turns the loop off.
///
/// Pure state plus a guard against seek storms; the player screen applies
/// the seeks. O(1) per position update.
library;

import 'package:flutter/foundation.dart';

import '../../../data/repos/entities/entity_repositories.dart';

/// The loop points; both null = off.
@immutable
class AbRange {
  const AbRange({this.start, this.end});

  /// Both points, sorted; B at least [AbLoop.minLength] after A.
  factory AbRange.of(Duration a, Duration b) {
    final Duration lo = a < b ? a : b;
    Duration hi = a < b ? b : a;
    if (hi - lo < AbLoop.minLength) hi = lo + AbLoop.minLength;
    return AbRange(start: lo, end: hi);
  }

  static const AbRange off = AbRange();

  /// A (null: not set).
  final Duration? start;

  /// B (null: not set; the loop runs only with both).
  final Duration? end;

  bool get active => start != null && end != null;

  @override
  bool operator ==(Object other) =>
      other is AbRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// What one press of the A-B control did.
enum AbStep { setStart, looping, cleared }

class AbLoop {
  /// Shortest loop (a B pressed right after A still loops something).
  static const Duration minLength = Duration(seconds: 1);

  /// Slack before A before the loop pulls playback back (a seek to A can
  /// land a little early on key frames).
  static const Duration beforeStartSlack = Duration(milliseconds: 500);

  /// Position updates a jump to A may take to land before another jump
  /// is allowed (a transcode reopen reports 0 for a moment).
  static const int landingUpdates = 20;

  AbRange _range = AbRange.off;
  int _pending = 0;

  AbRange get range => _range;
  bool get active => _range.active;

  /// The A-B control at [now]: A → B → off.
  AbStep cycle(Duration now) {
    final Duration? a = _range.start;
    if (a == null) {
      _set(AbRange(start: now));
      return AbStep.setStart;
    }
    if (_range.end == null) {
      _set(AbRange.of(a, now));
      return AbStep.looping;
    }
    clear();
    return AbStep.cleared;
  }

  /// Loops [a]..[b] (a marker's range); the caller seeks to A.
  void loopRange(Duration a, Duration b) {
    _set(AbRange.of(a, b));
    _pending = landingUpdates;
  }

  void clear() => _set(AbRange.off);

  /// A jump to [at] outside the loop (a marker picked) turns it off,
  /// like the web UI's marker click.
  void jumpedTo(Duration at) {
    final Duration? a = _range.start, b = _range.end;
    if (a != null && b != null && (at < a || at > b)) clear();
  }

  void _set(AbRange r) {
    _range = r;
    _pending = 0;
  }

  /// Where playback must jump now, or null. [completed]: the scene
  /// ended (inside the loop it plays A again).
  Duration? seekFor(Duration position, {bool completed = false}) {
    final Duration? a = _range.start, b = _range.end;
    if (a == null || b == null) return null;
    final bool outside =
        completed || position >= b || position < a - beforeStartSlack;
    if (!outside) {
      _pending = 0;
      return null;
    }
    if (_pending > 0 && !completed) {
      _pending--;
      return null;
    }
    _pending = landingUpdates;
    return a;
  }
}

/// The range a marker loops: its own end when it has one, else up to the
/// next marker's start, else to [sceneEnd]. Null when that range is
/// empty.
({Duration start, Duration end})? markerLoopRange(
  SceneMarkerCard m,
  List<SceneMarkerCard> sorted,
  Duration sceneEnd,
) {
  Duration ms(double s) => Duration(milliseconds: (s * 1000).round());
  final Duration start = ms(m.seconds);
  Duration end;
  final double? e = m.endSeconds;
  if (e != null && e > m.seconds) {
    end = ms(e);
  } else {
    final SceneMarkerCard? next = sorted
        .where((SceneMarkerCard x) => x.seconds > m.seconds)
        .firstOrNull;
    end = next != null ? ms(next.seconds) : sceneEnd;
  }
  if (end <= start) return null;
  return (start: start, end: end);
}
