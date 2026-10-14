/// Playback queue as a list of scene ids (FEATURE-PARITY E5).
///
/// Holds only ids plus a play order; scene data and media sources live
/// elsewhere, bounded to the active item. Page-refill and error-skip rules
/// come from Kotlin `playback/PlaylistFragment.kt`.
///
/// Memory O(Q) for Q queued ids; every operation is at most O(Q).
library;

import 'dart:math';

import 'package:champ/core/result.dart';

/// What happens when an item ends or next/previous passes an edge.
enum RepeatMode {
  /// Stop at the end (Kotlin default, `PlaylistFragment.kt:132`).
  off,

  /// Replay the current item when it ends (Kotlin "repeat" finish
  /// behavior, `PlaybackSceneFragment.kt:47-49`).
  one,

  /// Wrap from last to first.
  all,
}

/// Outcome of an item finishing on its own.
sealed class QueueAdvance {
  const QueueAdvance();
}

/// Play the id at [index] (same index when repeating one).
final class PlayIndex extends QueueAdvance {
  const PlayIndex(this.index);
  final int index;
  @override
  bool operator ==(Object other) => other is PlayIndex && other.index == index;
  @override
  int get hashCode => index;
  @override
  String toString() => 'PlayIndex($index)';
}

/// Nothing left to play.
final class QueueFinished extends QueueAdvance {
  const QueueFinished();
  @override
  bool operator ==(Object other) => other is QueueFinished;
  @override
  int get hashCode => 0;
}

/// Ordered scene ids with a current item, repeat and shuffle.
class PlayQueue {
  PlayQueue({
    Iterable<String> ids = const [],
    int currentIndex = 0,
    this.repeatMode = RepeatMode.off,
    bool shuffle = false,
    Random? random,
  })  : _ids = List<String>.of(ids),
        _random = random ?? Random() {
    _current = _ids.isEmpty ? -1 : currentIndex.clamp(0, _ids.length - 1);
    _shuffle = shuffle;
    _rebuildOrder();
  }

  /// 2 adds the play order while shuffled (R4-3); version 1 queues are
  /// still read (their shuffle order is regenerated).
  static const int persistVersion = 2;

  final List<String> _ids;
  final Random _random;

  /// What happens at item end and at the queue edges.
  RepeatMode repeatMode;
  bool _shuffle = false;
  int _current = -1;

  /// Play order as indexes into [_ids]; identity unless shuffled.
  List<int> _order = [];

  List<String> get ids => List.unmodifiable(_ids);
  int get length => _ids.length;
  bool get isEmpty => _ids.isEmpty;

  /// Index into [ids] of the current item, or null when empty.
  int? get currentIndex => _current < 0 ? null : _current;
  String? get currentId => _current < 0 ? null : _ids[_current];
  bool get shuffle => _shuffle;

  /// Indexes into [ids] in the order they will play.
  List<int> get playOrder => List.unmodifiable(_order);

  int get _pos => _current < 0 ? -1 : _order.indexOf(_current);

  void _rebuildOrder() {
    _order = List<int>.generate(_ids.length, (i) => i);
    if (_shuffle && _current >= 0) {
      // Current item first so playback continues, the rest shuffled.
      _order
        ..remove(_current)
        ..shuffle(_random)
        ..insert(0, _current);
    }
  }

  /// Turning shuffle on keeps the current item and shuffles the rest after
  /// it; turning it off restores list order.
  void setShuffle(bool enabled) {
    if (enabled == _shuffle) return;
    _shuffle = enabled;
    _rebuildOrder();
  }

  /// Index that [next] would move to, or null.
  /// User skips ignore [RepeatMode.one] and wrap only with [RepeatMode.all].
  int? peekNext() {
    final p = _pos;
    if (p < 0) return null;
    if (p + 1 < _order.length) return _order[p + 1];
    return repeatMode == RepeatMode.all ? _order.first : null;
  }

  /// Index that [previous] would move to, or null.
  int? peekPrevious() {
    final p = _pos;
    if (p < 0) return null;
    if (p > 0) return _order[p - 1];
    return repeatMode == RepeatMode.all ? _order.last : null;
  }

  bool get hasNext => peekNext() != null;
  bool get hasPrevious => peekPrevious() != null;

  /// Moves to the next item; false when there is none.
  bool next() {
    final n = peekNext();
    if (n == null) return false;
    _current = n;
    return true;
  }

  /// Moves to the previous item; false when there is none.
  bool previous() {
    final n = peekPrevious();
    if (n == null) return false;
    _current = n;
    return true;
  }

  /// Makes [index] current; false when out of range.
  bool jumpTo(int index) {
    if (index < 0 || index >= _ids.length) return false;
    _current = index;
    return true;
  }

  /// The current item finished by itself: repeat one replays it, otherwise
  /// the queue advances (wrapping only for repeat all).
  QueueAdvance onItemEnded() {
    if (_current < 0) return const QueueFinished();
    if (repeatMode == RepeatMode.one) return PlayIndex(_current);
    return next() ? PlayIndex(_current) : const QueueFinished();
  }

  /// Adds ids at the end (next server page). When shuffled, the new ids are
  /// shuffled among themselves and placed after the existing order.
  void append(Iterable<String> newIds) {
    final start = _ids.length;
    _ids.addAll(newIds);
    if (_ids.isEmpty) return;
    if (_current < 0) {
      _current = 0;
      _rebuildOrder();
      return;
    }
    final added = List<int>.generate(_ids.length - start, (i) => start + i);
    if (_shuffle) added.shuffle(_random);
    _order.addAll(added);
  }

  /// Adds ids at the start (the list's previous page) and keeps the
  /// current item. When shuffled, the shuffled order is kept and the new
  /// ids, shuffled among themselves, play after it. O(Q).
  void prepend(Iterable<String> newIds) {
    final List<String> added = List<String>.of(newIds);
    final int n = added.length;
    if (n == 0) return;
    if (_ids.isEmpty) {
      append(added);
      return;
    }
    _ids.insertAll(0, added);
    _current += n;
    if (!_shuffle) {
      _order = List<int>.generate(_ids.length, (i) => i);
      return;
    }
    final List<int> fresh = List<int>.generate(n, (i) => i)..shuffle(_random);
    _order = <int>[for (final i in _order) i + n, ...fresh];
  }

  /// Drops the first [count] ids (never the current one). O(Q).
  void trimFront(int count) {
    final int n = count.clamp(0, _current < 0 ? 0 : _current);
    if (n == 0) return;
    _ids.removeRange(0, n);
    _current -= n;
    _order = <int>[
      for (final i in _order)
        if (i >= n) i - n,
    ];
  }

  /// Drops the last [count] ids (never the current one). O(Q).
  void trimBack(int count) {
    final int keep = _ids.length - count;
    final int newLength = keep <= _current ? _current + 1 : keep;
    if (newLength >= _ids.length) return;
    _ids.removeRange(newLength, _ids.length);
    _order = <int>[
      for (final i in _order)
        if (i < newLength) i,
    ];
  }

  /// Removes the item at [index]. When it was current, the item after it in
  /// play order becomes current (else the one before; empty queue has
  /// none). False when out of range.
  bool removeAt(int index) {
    if (index < 0 || index >= _ids.length) return false;
    var newCurrent = _current;
    if (index == _current) {
      final p = _pos;
      if (p + 1 < _order.length) {
        newCurrent = _order[p + 1];
      } else if (p > 0) {
        newCurrent = _order[p - 1];
      } else {
        newCurrent = -1;
      }
    }
    _ids.removeAt(index);
    _order = [
      for (final i in _order)
        if (i != index) i > index ? i - 1 : i,
    ];
    _current = newCurrent < 0
        ? (_ids.isEmpty ? -1 : 0)
        : (newCurrent > index ? newCurrent - 1 : newCurrent);
    if (_ids.isEmpty) _order = [];
    return true;
  }

  /// Moves the item at [from] to position [to] in the list. The current
  /// item stays current. When shuffled, play order follows the same items.
  bool move(int from, int to) {
    if (from < 0 || from >= _ids.length || to < 0 || to >= _ids.length) {
      return false;
    }
    if (from == to) return true;
    int remap(int i) {
      if (i == from) return to;
      if (from < to && i > from && i <= to) return i - 1;
      if (from > to && i >= to && i < from) return i + 1;
      return i;
    }

    final id = _ids.removeAt(from);
    _ids.insert(to, id);
    _current = _current < 0 ? -1 : remap(_current);
    _order = _shuffle
        ? [for (final i in _order) remap(i)]
        : List<int>.generate(_ids.length, (i) => i);
    return true;
  }

  /// While shuffled: moves the item at play position [from] to play
  /// position [to], so what plays next follows the drag (R3-4). The ids
  /// and the current item stay. Not shuffled, play order is list order and
  /// this is [move]. O(Q).
  bool movePlayOrder(int from, int to) {
    if (!_shuffle) return move(from, to);
    if (from < 0 || from >= _order.length || to < 0 || to >= _order.length) {
      return false;
    }
    if (from == to) return true;
    final int i = _order.removeAt(from);
    _order.insert(to, i);
    return true;
  }

  /// Items left after the current one in play order.
  int get remainingAfterCurrent {
    final p = _pos;
    return p < 0 ? 0 : _order.length - 1 - p;
  }

  /// Fetch the next server page when the server has more and the queue is
  /// running low. Kotlin fetched 25 per page (`PlaylistFragment.kt:351`)
  /// when `count - currentIndex <= 5` (`PlaylistFragment.kt:289-304`), i.e.
  /// four or fewer items after the current one.
  bool shouldFetchMore({required bool serverHasMore, int threshold = 5}) =>
      serverHasMore && (remainingAfterCurrent + 1) <= threshold;

  /// Persisted form: ids, current index, repeat and shuffle flag, and —
  /// while shuffled — the play order, so a hand-edited shuffle order
  /// ([movePlayOrder]) survives a restart. O(Q).
  Map<String, Object?> toJson() => {
        'v': persistVersion,
        'ids': List<String>.of(_ids),
        'current': _current < 0 ? 0 : _current,
        'repeat': repeatMode.name,
        'shuffle': _shuffle,
        if (_shuffle) 'order': List<int>.of(_order),
      };

  /// Whether [order] is a permutation of `0 .. length - 1`. O(Q).
  static bool _isPermutation(List<Object?> order, int length) {
    if (order.length != length) return false;
    final List<bool> seen = List<bool>.filled(length, false);
    for (final Object? i in order) {
      if (i is! int || i < 0 || i >= length || seen[i]) return false;
      seen[i] = true;
    }
    return true;
  }

  /// Restores a persisted queue; malformed input is a
  /// [CacheCorruptFailure] instead of a throw.
  static Result<PlayQueue> fromJson(Object? json, {Random? random}) {
    if (json is! Map) {
      return const Err(CacheCorruptFailure('Saved queue is not an object'));
    }
    final v = json['v'];
    if (v != 1 && v != persistVersion) {
      return Err(CacheCorruptFailure('Saved queue version $v not supported'));
    }
    final rawIds = json['ids'];
    if (rawIds is! List || rawIds.any((e) => e is! String)) {
      return const Err(CacheCorruptFailure('Saved queue ids are malformed'));
    }
    final current = json['current'];
    if (current is! int) {
      return const Err(CacheCorruptFailure('Saved queue index is malformed'));
    }
    final repeat = RepeatMode.values
        .where((m) => m.name == json['repeat'])
        .firstOrNull;
    final shuffle = json['shuffle'];
    if (repeat == null || shuffle is! bool) {
      return const Err(CacheCorruptFailure('Saved queue modes are malformed'));
    }
    final Object? rawOrder = json['order'];
    if (rawOrder != null &&
        (rawOrder is! List || !_isPermutation(rawOrder, rawIds.length))) {
      return const Err(CacheCorruptFailure('Saved queue order is malformed'));
    }
    final PlayQueue q = PlayQueue(
      ids: rawIds.cast<String>(),
      currentIndex: current,
      repeatMode: repeat,
      shuffle: shuffle,
      random: random,
    );
    if (shuffle && rawOrder is List) q._order = rawOrder.cast<int>().toList();
    return Ok(q);
  }
}

/// Skip-on-error rule for queues.
///
/// Each error bumps a counter; while it is below [maxConsecutiveErrors] and
/// a next item exists, skip to it; otherwise stop and show the error. Any
/// successful playback resets the counter. Kotlin:
/// `PlaylistFragment.kt:104-127`, limit 3 at `PlaylistFragment.kt:352`.
class ConsecutiveErrorPolicy {
  ConsecutiveErrorPolicy({this.maxConsecutiveErrors = 3});

  final int maxConsecutiveErrors;
  int _count = 0;

  int get consecutiveErrors => _count;

  /// True when the queue should skip to the next item.
  bool onError({required bool hasNext}) {
    _count++;
    return _count < maxConsecutiveErrors && hasNext;
  }

  void onPlaying() => _count = 0;
}
