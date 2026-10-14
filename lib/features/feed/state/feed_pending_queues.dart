// Likes and saved-state edits (For you edits, Meh, and the Feed's own
// settings, playback, hide / Undo, Show hidden and reset) whose saved state
// could not be read or saved, kept per SERVER ID until a read works (never
// written over an unread state). A deleted server's queues are emptied and
// refuse new entries until it is added again ([FeedPendingQueues.forget]).
//
// One holder for the whole app run: it outlives the Feed controller, the
// likes notifier and the For you writer (all re-created on a server switch),
// so a pending action is not thrown away by a switch. The queues live in
// memory only: they are lost if the process dies before a good read.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/feed_engine.dart';
import 'feed_queue_retry.dart';

/// An edit of the saved state (the same shape as `PendingStateEdit`).
typedef PendingStateEdit = FeedAlgorithmState Function(FeedAlgorithmState);

/// Cap of the queue (the oldest is dropped past it). Edits count in two
/// groups of this cap
/// each: the Feed's own edits ([feedOwnEdit]: settings, playback, hide /
/// Undo, Show hidden, reset) and the rest (For you edits, Meh, the Feed's
/// likes), so a run of the Feed's own changes never pushes out a For you
/// edit, a Meh or a like. In the rest, one item's like / Meh steps count as
/// one ([itemEdit]): past this many distinct items and For you edits (200+
/// distinct likes reach it too) the oldest go. The Feed's log of actions
/// not saved yet uses the same cap for the same groups.
const int feedPendingQueueCap = 200;

/// How long a Feed's first read waits for an earlier Feed's leave-save of
/// the same server ([FeedPendingQueues.leaveSettled]).
const Duration feedLeaveSaveWait = Duration(seconds: 10);

final Expando<bool> _ownEdits = Expando<bool>('feedOwnEdit');
final Expando<String> _editTags = Expando<String>('feedEditTag');
final Expando<String> _editItems = Expando<String>('feedEditItem');

/// Tag of a reset of the preferences (settings, overlay, interactions).
const String feedResetTag = 'reset';

/// Tag of Show hidden (every hidden card back).
const String feedUnhideAllTag = 'unhideAll';

/// [edit] tagged with [tag]: among the Feed's own edits, an older edit with
/// the same tag is superseded by a newer one (the last wins), so it is
/// dropped before the cap ([capOwnGroup]). Tags: `set:<leaf paths>`
/// (settings / playback, [feedSettingsTag]), `hide:<item key>` (hide /
/// Undo), [feedResetTag], [feedUnhideAllTag]. Returns [edit].
PendingStateEdit tagEdit(PendingStateEdit edit, String tag) {
  _editTags[edit] = tag;
  return edit;
}

/// The tag of [edit] ([tagEdit]), if any.
String? editTag(PendingStateEdit edit) => _editTags[edit];

/// [edit] marked as a step of one item's like / Meh, [key] (`liked:` or
/// `meh:` and the item key): the queue's cap counts all steps of one key
/// as one ([capEditGroups]). [edit] must be a fresh closure. Returns [edit].
PendingStateEdit itemEdit(PendingStateEdit edit, String key) {
  _editItems[edit] = key;
  return edit;
}

/// A like ([add]) / unlike of [post] as an edit of a saved state, with the
/// [strength] the like used (a like from another screen: no watch time).
/// Idempotent: a state that already has the choice is left as it is. Marked
/// as a step of the item ([itemEdit]: `liked:` and its key).
PendingStateEdit feedLikeEdit(
  FeedPost post, {
  required bool add,
  double? strength,
}) => itemEdit(
  (FeedAlgorithmState s) => s.likedItems.contains(post.key) == add
      ? s
      : FeedInteractionRecorder()
            .applyDeliberateReaction(
              s,
              itemKey: post.key,
              item: post,
              strength:
                  strength ?? (add ? InteractionSignals.likeStrength(null) : 0),
              list: ReactionList.liked,
              add: add,
            )
            .state,
  '${ReactionList.liked.name}:${post.key}',
);

/// The item key of [edit] ([itemEdit]), if any.
String? editItem(PendingStateEdit edit) => _editItems[edit];

/// The liked item [edit] is a like / unlike step of ([itemEdit]), if any.
String? likedItemOf(PendingStateEdit edit) {
  final String? key = _editItems[edit];
  return key != null && key.startsWith('liked:') ? key.substring(6) : null;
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

/// [edit] marked as one of the Feed's own (a fresh closure, so a shared
/// tear-off such as `resetAll` is never marked for other callers); its
/// tag ([tagEdit]) is kept.
PendingStateEdit feedOwnEdit(PendingStateEdit edit) {
  if (isFeedOwnEdit(edit)) return edit;
  FeedAlgorithmState own(FeedAlgorithmState s) => edit(s);
  _ownEdits[own] = true;
  final String? tag = editTag(edit);
  if (tag != null) _editTags[own] = tag;
  return own;
}

/// Whether [edit] was marked with [feedOwnEdit].
bool isFeedOwnEdit(PendingStateEdit edit) => _ownEdits[edit] ?? false;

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

/// One leave-save of a Feed in flight ([FeedPendingQueues.beginLeaveSave]).
class FeedLeaveSave {
  FeedLeaveSave._(this._queues, this.serverId);

  final FeedPendingQueues _queues;
  final String serverId;
  final Completer<void> _done = Completer<void>();

  /// A newer Feed of this server stopped waiting for it: its own edits may
  /// be older than what that Feed saved since, so a failure no longer
  /// queues them (they would override newer ones).
  bool late = false;

  /// The server was deleted meanwhile: a failure queues nothing.
  bool cancelled = false;

  /// Like / Meh keys ([itemEdit]) a newer Feed of this server changed since
  /// this save began: when [late], their older choice here is not queued.
  final Set<String> touched = <String>{};

  /// The save ended (either way); call after queuing what failed.
  void done() {
    if (!_done.isCompleted) _done.complete();
    _queues._leaving[serverId]?.remove(this);
    // Moved with its server's queues (D222): registered under the new id.
    _queues._leaving[_queues._owner(serverId)]?.remove(this);
  }
}

class FeedPendingQueues {
  /// Called after anything is queued (R1: the retry arms its timer).
  void Function()? onQueued;

  final Map<String, List<PendingStateEdit>> _edits =
      <String, List<PendingStateEdit>>{};
  final Map<String, List<FeedLeaveSave>> _leaving =
      <String, List<FeedLeaveSave>>{};

  /// Servers being deleted (or deleted): nothing is queued, taken or
  /// reported for them until [unforget].
  final Set<String> _forgotten = <String>{};

  /// D222: old server id -> the id its queues moved to ([moveServer]).
  final Map<String, String> _movedTo = <String, String>{};

  /// The id that owns [serverId]'s queues: itself, or where they moved.
  String _owner(String serverId) {
    String id = serverId;
    for (int i = 0; i <= _movedTo.length; i++) {
      final String? next = _movedTo[id];
      if (next == null) break;
      id = next;
    }
    return id;
  }

  /// D222: the server [from] was proven to be the same Stash as [to] (its
  /// address was edited): its queued edits (likes are edits among them,
  /// [feedLikeEdit]) move to [to] in one step (in front of anything [to]
  /// has, in order), its leave-saves in
  /// flight queue for [to], and whatever is still queued for [from] later
  /// (a Feed of the old address torn down after this) goes to [to] too.
  /// Call only once the edit went through and [from] is gone.
  void moveServer(String from, String to) {
    if (from == to || _owner(to) == from) return;
    final List<PendingStateEdit> edits = <PendingStateEdit>[
      ...?_edits.remove(from),
      ...?_edits.remove(to),
    ];
    final List<FeedLeaveSave> leaving = <FeedLeaveSave>[
      ...?_leaving.remove(from),
    ];
    _forgotten.remove(from);
    for (final String k in _movedTo.keys.toList()) {
      if (_movedTo[k] == from) _movedTo[k] = to;
    }
    _movedTo[from] = to;
    final bool closed = _forgotten.contains(to);
    for (final FeedLeaveSave l in leaving) {
      l.cancelled = closed;
    }
    if (leaving.isNotEmpty) {
      (_leaving[to] ??= <FeedLeaveSave>[]).addAll(leaving);
    }
    if (edits.isNotEmpty) setEdits(to, edits);
  }

  /// A delete of [serverId] begins: refuse new entries (the Feed torn down
  /// by the delete spills into this) and hide what is queued; leave-saves
  /// in flight queue nothing when they fail. What was queued is kept until
  /// [clearServer], so a delete that fails can [unforget] it intact.
  void forget(String serverId) {
    _forgotten.add(serverId);
    for (final FeedLeaveSave l in <FeedLeaveSave>[...?_leaving[serverId]]) {
      l.cancelled = true;
    }
  }

  /// [serverId] is added again, or its delete failed: queues work again,
  /// leave-saves still in flight too (a delete that went through has
  /// detached them for good, [clearServer]).
  void unforget(String serverId) {
    _forgotten.remove(serverId);
    // Added (again) as its own server: no longer an alias of a moved one.
    _movedTo.remove(serverId);
    for (final FeedLeaveSave l in <FeedLeaveSave>[...?_leaving[serverId]]) {
      l.cancelled = false;
    }
  }

  /// The delete of [serverId] went through: its queued edits are
  /// dropped (they are server-side intent of a server that is gone), and
  /// its leave-saves in flight never queue (not even once it is added
  /// again).
  void clearServer(String serverId) {
    _edits.remove(serverId);
    for (final FeedLeaveSave l in <FeedLeaveSave>[
      ...?_leaving.remove(serverId),
    ]) {
      l.cancelled = true;
    }
  }

  /// A Feed of [serverId] changed the like / Meh [key]: leave-saves of that
  /// server in flight learn it ([FeedLeaveSave.touched]).
  void touch(String server, String key) {
    final String serverId = _owner(server);
    for (final FeedLeaveSave l in <FeedLeaveSave>[...?_leaving[serverId]]) {
      l.touched.add(key);
    }
  }

  /// Registers a Feed's leave-save of [serverId] (call [FeedLeaveSave.done]
  /// when it ends).
  FeedLeaveSave beginLeaveSave(String server) {
    final String serverId = _owner(server);
    final FeedLeaveSave l = FeedLeaveSave._(this, server)
      ..cancelled = _forgotten.contains(serverId);
    (_leaving[serverId] ??= <FeedLeaveSave>[]).add(l);
    return l;
  }

  /// Null when no leave-save of [serverId] is in flight; else a future that
  /// completes once they all ended (a failure has queued its actions by
  /// then), or after [feedLeaveSaveWait]: those still in flight are then
  /// [FeedLeaveSave.late].
  Future<void>? leaveSettled(String server) {
    final String serverId = _owner(server);
    final List<FeedLeaveSave> pending = <FeedLeaveSave>[...?_leaving[serverId]];
    if (pending.isEmpty) return null;
    return Future.wait(<Future<void>>[
      for (final FeedLeaveSave l in pending) l._done.future,
    ]).timeout(
      feedLeaveSaveWait,
      onTimeout: () {
        for (final FeedLeaveSave l in pending) {
          if (!l._done.isCompleted) l.late = true;
        }
        return const <void>[];
      },
    );
  }

  /// Whether anything is queued for [serverId].
  bool hasAny(String server) {
    final String serverId = _owner(server);
    return !_forgotten.contains(serverId) &&
        (_edits[serverId]?.isNotEmpty ?? false);
  }

  List<PendingStateEdit> edits(String server) {
    final String serverId = _owner(server);
    return <PendingStateEdit>[
      if (!_forgotten.contains(serverId)) ...?_edits[serverId],
    ];
  }

  void setEdits(String server, Iterable<PendingStateEdit> edits) {
    final String serverId = _owner(server);
    if (_forgotten.contains(serverId)) return;
    final List<PendingStateEdit> all = edits.toList();
    _edits[serverId] = capEditGroups(all, feedPendingQueueCap);
    if (all.isNotEmpty) onQueued?.call();
  }

  void addEdits(String server, Iterable<PendingStateEdit> edits) {
    final String serverId = _owner(server);
    setEdits(serverId, <PendingStateEdit>[...?_edits[serverId], ...edits]);
  }

  void clearEdits(String server) => _edits.remove(_owner(server));

  List<PendingStateEdit> takeEdits(String server) {
    final String serverId = _owner(server);
    return _forgotten.contains(serverId)
        ? <PendingStateEdit>[]
        : _edits.remove(serverId) ?? <PendingStateEdit>[];
  }

  /// Puts [edits] (taken with [takeEdits], not saved) back in front of what
  /// was queued for [serverId] meanwhile, in order.
  void putBackEdits(String serverId, Iterable<PendingStateEdit> edits) =>
      setEdits(serverId, <PendingStateEdit>[...edits, ...takeEdits(serverId)]);
}

/// The one holder (lives as long as the app), with its retry (R1).
final Provider<FeedPendingQueues> feedPendingQueuesProvider =
    Provider<FeedPendingQueues>((Ref ref) {
      final FeedPendingQueues q = FeedPendingQueues();
      final FeedQueueRetry retry = FeedQueueRetry(ref, q);
      q.onQueued = retry.queued;
      ref.onDispose(retry.dispose);
      return q;
    });
