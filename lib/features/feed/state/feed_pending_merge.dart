// Multi-address merge of two servers' pending queues (A9), a part of
// `feed_pending_queues.dart` (size rule; it needs the queues' own state).
part of 'feed_pending_queues.dart';

/// [edits] with an edit of an id seen before dropped (the first stays):
/// the same edit read from two files (a merge of two servers, A9) is one
/// edit. Edits without an id are all kept.
List<PendingStateEdit> _withoutRepeats(Iterable<PendingStateEdit> edits) {
  final Set<String> ids = <String>{};
  return <PendingStateEdit>[
    for (final PendingStateEdit e in edits)
      if (editId(e) == null || ids.add(editId(e)!)) e,
  ];
}

extension FeedPendingMerge on FeedPendingQueues {
  /// Multi-address merge (A9): [from] was saved as a second address of the
  /// same Stash as [to]. Like [moveServer] (the queued edits of [from] go in
  /// front of [to]'s, nothing twice: an edit with the same id is kept once,
  /// so a run that is repeated after an interruption adds nothing), then
  /// waits until the files of both ids are written. True once [to]'s file
  /// holds everything and [from]'s is gone; false when a file could not be
  /// read or written (nothing is lost: [from]'s file stays), so the caller
  /// keeps its journal and runs this again later.
  ///
  /// Safe to call again for the same pair, also in a later app run (the
  /// files are read back first, [ready]).
  Future<bool> mergeServer(String from, String to) async {
    moveServer(from, to);
    if (disk == null) return true;
    for (int i = 0; i < 4; i++) {
      await Future.wait(<Future<void>>[
        ready(from),
        ready(to),
        ?_diskChains[from],
        ?_diskChains[to],
      ]);
      if (!_writeDue.contains(from) && !_writeDue.contains(to)) break;
    }
    return !_unreadable.contains(from) &&
        !_unreadable.contains(to) &&
        !_writeFailed.contains(from) &&
        !_writeFailed.contains(to) &&
        !_behind.contains(from);
  }
}
