import 'dart:collection';

import '../../../data/models/admin/server_activity.dart';

/// One kept log line with its arrival number.
class LogRecord {
  const LogRecord(this.seq, this.line, {this.gapBefore = false});

  /// Increases by one per kept line; never reused, so it identifies a line
  /// across trims (selection, pause point).
  final int seq;
  final ServerLogLine line;

  /// Lines may be missing just before this one: a poll found no overlap
  /// with what was already kept (the server keeps only its last few dozen
  /// lines, so a burst between two polls can be lost).
  final bool gapBefore;
}

/// Bounded, in-memory log of server lines, oldest first.
///
/// Memory: O(C) records with C = [capacity] (default 1,000 lines; a line
/// is a timestamp, a level and a message of typically ~100–200 characters,
/// so about 0.2–0.4 MB at the cap). When full, each new line drops the
/// oldest. Adding k lines costs O(k + R) with R = [recentWindow] (64) for
/// duplicate checks; [records] copies the list, O(C).
class LogBuffer {
  LogBuffer({this.capacity = defaultCapacity})
    : assert(capacity > 0, 'capacity must be positive');

  static const int defaultCapacity = 1000;

  /// Newest lines checked for duplicates when lines arrive.
  static const int recentWindow = 64;

  final int capacity;
  final ListQueue<LogRecord> _records = ListQueue<LogRecord>();
  final ListQueue<ServerLogLine> _recent = ListQueue<ServerLogLine>();
  int _nextSeq = 0;
  int _dropped = 0;

  int get length => _records.length;
  bool get isEmpty => _records.isEmpty;

  /// Lines dropped because the buffer was full.
  int get dropped => _dropped;

  /// Sequence number of the newest kept line; -1 when nothing was kept.
  int get lastSeq => _nextSeq - 1;

  /// Kept lines, oldest first (a copy).
  List<LogRecord> get records => List<LogRecord>.of(_records);

  /// Newest line ever kept (survives [clear], so a cleared view does not
  /// refill with lines it already showed).
  ServerLogLine? get newest => _newest;
  ServerLogLine? _newest;

  bool _seenRecently(ServerLogLine line) {
    for (final ServerLogLine r in _recent) {
      if (r.sameAs(line)) return true;
    }
    return false;
  }

  void _keep(ServerLogLine line, {bool gapBefore = false}) {
    _records.addLast(LogRecord(_nextSeq++, line, gapBefore: gapBefore));
    if (_records.length > capacity) {
      _records.removeFirst();
      _dropped++;
    }
    _recent.addLast(line);
    if (_recent.length > recentWindow) _recent.removeFirst();
    _newest = line;
  }

  /// Appends live lines ([lines] oldest first), skipping any line already
  /// among the newest [recentWindow]. Returns how many were kept.
  int addLive(Iterable<ServerLogLine> lines) {
    int added = 0;
    for (final ServerLogLine line in lines) {
      if (_seenRecently(line)) continue;
      _keep(line);
      added++;
    }
    return added;
  }

  /// Merges a polled snapshot of the server's recent lines ([snapshot]
  /// oldest first). Lines already kept are skipped; lines older than the
  /// newest kept line are skipped too (they were before this view's
  /// window). When nothing in the snapshot overlaps what is kept and the
  /// buffer was not empty, the first new line is marked [LogRecord.gapBefore].
  /// Returns how many were kept.
  int mergeSnapshot(List<ServerLogLine> snapshot) {
    final ServerLogLine? last = newest;
    if (last == null) return addLive(snapshot);
    final bool overlaps = snapshot.any(_seenRecently);
    int added = 0;
    for (final ServerLogLine line in snapshot) {
      if (_seenRecently(line) || line.time.isBefore(last.time)) continue;
      _keep(line, gapBefore: !overlaps && added == 0);
      added++;
    }
    return added;
  }

  /// Empties the view. The duplicate window and [newest] are kept, so
  /// later polls add only lines newer than what was cleared.
  void clear() => _records.clear();
}
