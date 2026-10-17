/// D242: the ids of the queued edits already in a saved state, kept IN that
/// state (`extras`), so applying an edit and remembering that it was
/// applied are one save: a replay after a crash (a save that worked, then
/// the app died before the queue file was rewritten) skips what the state
/// already has, so More / Less like this, their Undo, a reset or a new
/// style never apply twice.
///
/// Bounded by each save, which drops the ids no queue, held take or queue
/// file of the server may still replay ([pruneAppliedEdits]). No id is
/// ever dropped for the count (D242 r1 F2: a queue file has no fixed bound,
/// one item's like / Meh steps are not capped, and an id dropped while its
/// entry may still replay lets a crash apply that entry twice). Between
/// two saves the list grows by the edits applied meanwhile. Cost: about 20
/// bytes per id (a card liked and unliked 1000 times while its state was
/// unreadable: about 20 KB until those entries leave the device); usually
/// none.
library;

import '../engine/feed_engine.dart';

/// State key of the applied ids (an unknown key the add-on keeps).
const String feedAppliedEditsKey = 'pendingApplied';

List<String> _ids(FeedAlgorithmState s) {
  final Object? v = s.extras[feedAppliedEditsKey];
  return v is List
      ? <String>[for (final Object? e in v) ?(e is String ? e : null)]
      : const <String>[];
}

/// Whether [s] already has the edit [id].
bool editApplied(FeedAlgorithmState s, String id) {
  final Object? v = s.extras[feedAppliedEditsKey];
  return v is List && v.contains(id);
}

/// [s] with [ids] recorded as applied (once each, newest last).
FeedAlgorithmState markEditsApplied(
  FeedAlgorithmState s,
  Iterable<String> ids,
) {
  final List<String> add = <String>[
    for (final String id in ids)
      if (!editApplied(s, id)) id,
  ];
  if (add.isEmpty) return s;
  return s.copyWith(
    extras: <String, Object?>{
      ...s.extras,
      feedAppliedEditsKey: <String>[..._ids(s), ...add.toSet()],
    },
  );
}

/// [s] keeping only the applied ids in [keep] (the ids a queue, a held
/// take or the queue file of the server may still replay), and those
/// [keepIf] accepts. No list, or nothing to drop: [s] itself.
FeedAlgorithmState pruneAppliedEdits(
  FeedAlgorithmState s,
  Set<String> keep, {
  bool Function(String id)? keepIf,
}) {
  if (s.extras[feedAppliedEditsKey] is! List) return s;
  final List<String> ids = _ids(s);
  final List<String> kept = <String>[
    for (final String id in ids)
      if (keep.contains(id) || (keepIf?.call(id) ?? false)) id,
  ];
  if (kept.isNotEmpty && kept.length == ids.length) return s;
  final Map<String, Object?> extras = <String, Object?>{...s.extras};
  if (kept.isEmpty) {
    extras.remove(feedAppliedEditsKey);
  } else {
    extras[feedAppliedEditsKey] = kept;
  }
  return s.copyWith(extras: extras);
}
