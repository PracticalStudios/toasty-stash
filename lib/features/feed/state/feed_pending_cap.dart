// D242: the cap of the pending queues (the oldest go past it) and the
// settings tag it collapses by, moved out of
// `feed_pending_queues.dart` (D242 r1, to keep files under 800 lines).
// Part of that library's public names (it exports this file).
import 'dart:math' as math;

import 'feed_pending_queues.dart';

bool _isBarrier(String? tag) => tag == feedResetTag || tag == feedUnhideAllTag;

/// The Feed's own changes [items] (oldest first) cut to at most [cap]:
///  - an item whose tag ([tagOf]) a newer item has is dropped first (the
///    last wins: settings per leaf set, hide / Undo per card, the newest
///    reset, the newest Show hidden);
///  - then the oldest go, except a reset or a Show hidden: the newer
///    surviving items were made after it and count on it, so it stays (in
///    order, before the rest) and one more item goes instead.
List<T> capOwnGroup<T>(List<T> items, int cap, String? Function(T) tagOf) {
  final Set<String> seen = <String>{};
  final List<T> newestFirst = <T>[];
  for (final T e in items.reversed) {
    final String? tag = tagOf(e);
    if (tag != null && !seen.add(tag)) continue;
    newestFirst.add(e);
  }
  final List<T> out = newestFirst.reversed.toList();
  if (out.length <= cap) return out;
  final int drop = out.length - cap;
  // At most one reset and one Show hidden are left after the collapse, so
  // this settles in at most three rounds.
  List<T> kept = <T>[];
  for (;;) {
    final int upTo = math.min(drop + kept.length, out.length);
    final List<T> next = <T>[
      for (int i = 0; i < upTo; i++)
        if (_isBarrier(tagOf(out[i]))) out[i],
    ];
    if (next.length == kept.length) break;
    kept = next;
  }
  return <T>[...kept, ...out.sublist(math.min(drop + kept.length, out.length))];
}

/// [all] with each group (own / other) cut to its newest [cap], in order;
/// the own group as [capOwnGroup], the other as [capItemUnits].
List<PendingStateEdit> capEditGroups(List<PendingStateEdit> all, int cap) {
  final List<PendingStateEdit> own = <PendingStateEdit>[];
  final List<PendingStateEdit> other = <PendingStateEdit>[];
  for (final PendingStateEdit e in all) {
    (isFeedOwnEdit(e) ? own : other).add(e);
  }
  final List<PendingStateEdit> ownKept = capOwnGroup(own, cap, editTag);
  final List<PendingStateEdit> otherKept = capItemUnits(other, cap);
  if (ownKept.length == own.length && otherKept.length == other.length) {
    return all;
  }
  final Set<PendingStateEdit> keep = Set<PendingStateEdit>.identity()
    ..addAll(ownKept)
    ..addAll(otherKept);
  return <PendingStateEdit>[
    for (final PendingStateEdit e in all)
      if (keep.contains(e)) e,
  ];
}

/// [edits] cut to at most [cap] units, in order: all steps of one item's
/// like / Meh ([itemEdit]) are one unit, any other edit is one. The units
/// whose newest step is oldest go first (with all their steps), so a few
/// items toggled many times never push out older For you edits or Mehs.
List<PendingStateEdit> capItemUnits(List<PendingStateEdit> edits, int cap) {
  Object unitOf(PendingStateEdit e) => editItem(e) ?? e;
  final Map<Object, int> newest = <Object, int>{};
  for (int i = 0; i < edits.length; i++) {
    newest[unitOf(edits[i])] = i;
  }
  if (newest.length <= cap) return edits;
  final List<Object> oldestFirst = newest.keys.toList()
    ..sort((Object a, Object b) => newest[a]!.compareTo(newest[b]!));
  final Set<Object> drop = oldestFirst.take(newest.length - cap).toSet();
  return <PendingStateEdit>[
    for (final PendingStateEdit e in edits)
      if (!drop.contains(unitOf(e))) e,
  ];
}

/// The tag of a settings edit of [partial]: its sorted leaf paths, so two
/// edits share it only when the newer one sets every value the older did.
String feedSettingsTag(Map<String, Object?> partial) {
  final List<String> leaves = <String>[];
  void walk(String at, Object? v) {
    if (v is Map && v.isNotEmpty) {
      for (final MapEntry<Object?, Object?> e in v.entries) {
        walk(at.isEmpty ? '${e.key}' : '$at.${e.key}', e.value);
      }
    } else {
      leaves.add(at);
    }
  }

  walk('', partial);
  leaves.sort();
  return 'set:${leaves.join(',')}';
}
