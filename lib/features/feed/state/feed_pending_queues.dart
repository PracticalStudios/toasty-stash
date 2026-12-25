// Likes and saved-state edits (For you edits, Meh, and the Feed's own
// settings, playback, hide / Undo, Show hidden and reset) whose saved state
// could not be read or saved, kept per SERVER ID until a read works (never
// written over an unread state). A deleted server's queues are emptied and
// refuse new entries until it is added again ([FeedPendingQueues.forget]).
//
// One holder for the whole app run: it outlives the Feed controller, the
// likes notifier and the For you writer (all re-created on a server switch),
// so a pending action is not thrown away by a switch. D242: the queues are
// also kept on the device per server ([FeedPendingDisk], the app's
// per-server snapshot files), so they survive the app being killed: read
// back before the first replay of that server ([FeedPendingQueues.ready]),
// rewritten after each change, removed with a deleted server. Each entry is
// kept as data ([describeEdit]), not as the closure.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/snapshot_providers.dart'
    show jsonSnapshotStoreProvider;
import '../engine/feed_engine.dart';
import 'feed_applied_edits.dart';
import 'feed_pending_cap.dart';
import 'feed_pending_disk.dart';
import 'feed_queue_retry.dart';

export 'feed_pending_cap.dart';

part 'feed_pending_merge.dart';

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
final Expando<PendingEditData> _editData = Expando<PendingEditData>(
  'feedEditData',
);

/// What a queued edit does, as JSON data (D242: kept on the device and
/// turned back into the same edit at the next start, `feed_pending_codec`).
/// Read when the queue is written, so an edit whose data changes after it
/// was made (the Undo of a More / Less like this learns what to put back
/// once that ran) is kept as it is then.
typedef PendingEditData = Map<String, Object?> Function();

/// The stable id of a described edit (kept with it on the device).
final class _EditId {
  _EditId(this.id);
  String id;

  /// Was in a queue kept on the device: its entry may replay ([describeEdit]).
  bool kept = false;
}

void _keptOnDevice(Iterable<PendingStateEdit> edits) {
  for (final PendingStateEdit e in edits) {
    _editIds[e]?.kept = true;
  }
}

final Expando<_EditId> _editIds = Expando<_EditId>('feedEditId');
final String _runPrefix = math.Random().nextInt(1 << 32).toRadixString(36);
int _idCount = 0;

/// Whether [id] was made in this app run ([describeEdit]: this run's
/// prefix) at or after [since] (microseconds since the epoch). An id it
/// cannot tell (another run's, or of another shape) is not.
bool _madeSince(String id, int since) {
  if (!id.startsWith('$_runPrefix.')) return false;
  final int dash = id.indexOf('-', _runPrefix.length + 1);
  if (dash < 0) return false;
  final int? at = int.tryParse(
    id.substring(_runPrefix.length + 1, dash),
    radix: 36,
  );
  return at != null && at >= since;
}

/// [edit] described by [data] ([PendingEditData]), with a new id
/// ([editId]): the returned edit runs [edit] once per saved state, then
/// records its id there ([markEditsApplied]); on a state that has the id
/// already it changes nothing (a replay after a crash, D242).
///
/// A no-op records its id too once the edit was in a queue kept on the
/// device, else a replay after a crash on the state a later edit left
/// would undo that edit (an Undo of a hide that hid nothing, then the
/// hide). Pruned as the others. Never queued: the same state back.
PendingStateEdit describeEdit(PendingStateEdit edit, PendingEditData data) {
  final _EditId box = _EditId(
    '$_runPrefix.${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '-${(_idCount++).toRadixString(36)}',
  );
  FeedAlgorithmState once(FeedAlgorithmState s) {
    if (editApplied(s, box.id)) return s;
    final FeedAlgorithmState next = edit(s);
    if (identical(next, s) && !box.kept) return s;
    return markEditsApplied(next, <String>[box.id]);
  }

  _editData[once] = data;
  _editIds[once] = box;
  return once;
}

/// The id of [edit] ([describeEdit]); null for an edit without data.
String? editId(PendingStateEdit edit) => _editIds[edit]?.id;

/// Gives [edit] the [id] it was kept with (the codec, at a read back).
void setEditId(PendingStateEdit edit, String id) => _editIds[edit]?.id = id;

/// The data of [edit] ([describeEdit]); null: it cannot be kept on the
/// device (an edit made outside the app's own factories, such as a test's).
PendingEditData? editData(PendingStateEdit edit) => _editData[edit];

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
  _describedLike(post, add, strength),
  '${ReactionList.liked.name}:${post.key}',
);

/// [feedLikeEdit]'s step without its item mark (the codec marks it again).
PendingStateEdit feedLikeStep(FeedPost post, {required bool add, double? s}) =>
    _describedLike(post, add, s);

PendingStateEdit _describedLike(FeedPost post, bool add, double? strength) =>
    describeEdit(
      (FeedAlgorithmState s) => s.likedItems.contains(post.key) == add
          ? s
          : FeedInteractionRecorder()
                .applyDeliberateReaction(
                  s,
                  itemKey: post.key,
                  item: post,
                  strength:
                      strength ??
                      (add ? InteractionSignals.likeStrength(null) : 0),
                  list: ReactionList.liked,
                  add: add,
                )
                .state,
      () => <String, Object?>{
        'k': 'like',
        'post': post.light().toJson(),
        'add': add,
        's': ?strength,
      },
    );

/// The item key of [edit] ([itemEdit]), if any.
String? editItem(PendingStateEdit edit) => _editItems[edit];

/// The liked item [edit] is a like / unlike step of ([itemEdit]), if any.
String? likedItemOf(PendingStateEdit edit) {
  final String? key = _editItems[edit];
  return key != null && key.startsWith('liked:') ? key.substring(6) : null;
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
  final PendingEditData? data = editData(edit);
  if (data != null) _editData[own] = data;
  final _EditId? id = _editIds[edit];
  if (id != null) _editIds[own] = id;
  return own;
}

/// Whether [edit] was marked with [feedOwnEdit].
bool isFeedOwnEdit(PendingStateEdit edit) => _ownEdits[edit] ?? false;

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

/// Edits taken from a queue by [holder] ([FeedPendingQueues.takeEdits])
/// and not known to be saved yet: still kept on the device.
class _Held {
  _Held(this.holder, this.at, this.edits, {this.mirror = false});

  final Object holder;
  final int at;
  final List<PendingStateEdit> edits;

  /// A copy of an open Feed's own log ([FeedPendingQueues.mirror]).
  final bool mirror;
}

class FeedPendingQueues {
  /// [disk]: where the queues are kept on the device (D242); none (tests,
  /// the For you writer's own default): memory only.
  FeedPendingQueues({this.disk});

  final FeedPendingDisk? disk;

  /// When this holder (one per app run) was made: ids made since are not
  /// in a file written before it ([pruneApplied] of an unreadable file).
  final int _born = DateTime.now().microsecondsSinceEpoch;

  /// Called after anything is queued (R1: the retry arms its timer).
  void Function()? onQueued;

  final Map<String, List<PendingStateEdit>> _edits =
      <String, List<PendingStateEdit>>{};
  final Map<String, List<FeedLeaveSave>> _leaving =
      <String, List<FeedLeaveSave>>{};

  /// One write order per server for the whole app run ([serialWrite]).
  final Map<String, Future<void>> _writeChains = <String, Future<void>>{};

  /// Servers being deleted (or deleted): nothing is queued, taken or
  /// reported for them until [unforget].
  final Set<String> _forgotten = <String>{};

  /// D222: old server id -> the id its queues moved to ([moveServer]).
  final Map<String, String> _movedTo = <String, String>{};

  /// Taken and not yet saved, per server (kept on the device, first).
  final Map<String, List<_Held>> _held = <String, List<_Held>>{};
  int _takeSeq = 0;

  /// Per server id: its file read back ([ready]); then its writes, in order.
  final Map<String, Future<void>> _loads = <String, Future<void>>{};
  final Map<String, Future<void>> _diskChains = <String, Future<void>>{};
  final Set<String> _writeDue = <String>{};

  /// Bumped by [clearServer]: a read of the file begun before it is dropped.
  final Map<String, int> _clears = <String, int>{};

  /// Edit ids in the last file written (or read back), and in a write
  /// under way, per server: kept in a saved state's applied list
  /// ([pruneApplied]) while they may still replay.
  final Map<String, Set<String>> _onDisk = <String, Set<String>>{};
  final Map<String, Set<String>> _writing = <String, Set<String>>{};

  /// D242 r1 F1: servers whose last write of the file failed (the file may
  /// hold the old entries or the new ones: [_onDisk] keeps the ids of
  /// both until a write works). The next change writes the whole file
  /// again; there is no timed retry (a full disk would loop).
  final Set<String> _writeFailed = <String>{};

  /// D242 r1 F5: ids whose file is there but could not be read (an I/O
  /// error, a locked file; not a missing or damaged one, D150). Their file
  /// is left untouched until a read works: each change of that server's
  /// queues tries the read again first ([_readAgain]). Until then what is
  /// queued for it is in memory only (as before D242), and its ids made in
  /// earlier runs are all kept in a saved state ([pruneApplied]). Known
  /// limit: a file that never reads again keeps that server's queues off
  /// the device for good.
  /// A file read later (or at the next start) replays its older entries
  /// after newer edits made meanwhile (an old unlike can undo a newer like).
  final Set<String> _unreadable = <String>{};

  /// D222: moved ids whose file was not rewritten because their owner's
  /// file was not known to be written (unreadable, or its write failed):
  /// rewritten after the owner's next good write.
  final Set<String> _behind = <String>{};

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
    final List<PendingStateEdit> edits = _withoutRepeats(<PendingStateEdit>[
      ...?_edits.remove(from),
      ...?_edits.remove(to),
    ]);
    final List<FeedLeaveSave> leaving = <FeedLeaveSave>[
      ...?_leaving.remove(from),
    ];
    final List<_Held> held = <_Held>[...?_held.remove(from), ...?_held[to]];
    if (held.isNotEmpty) _held[to] = held;
    _forgotten.remove(from);
    for (final String k in _movedTo.keys.toList()) {
      if (_movedTo[k] == from) _movedTo[k] = to;
    }
    // One write order: [to]'s next step also waits for [from]'s in flight.
    final Future<void>? fromWrites = _writeChains.remove(from);
    if (fromWrites != null) {
      _writeChains[to] = Future.wait(<Future<void>>[fromWrites, writesIdle(to)])
          .then((_) {});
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
    // On the device: the file of [to] holds both, then the one of [from]
    // goes (read back first: what it holds lands in [to] too, [_load]).
    _persist(to);
    _persist(from);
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
    _held.remove(serverId);
    _clears[serverId] = (_clears[serverId] ?? 0) + 1;
    _unreadable.remove(serverId); // deleted whatever it holds
    _persist(serverId); // empty: its file is deleted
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

  /// Runs [step] after every step queued before for [server] (its queues'
  /// owner, D222), in one order for the whole app run: the For you writer
  /// is re-created on each server switch, so after A to B to A two writers
  /// of A can be alive, and an order kept per writer would let their
  /// read-edit-save steps run side by side (the later save drops the
  /// earlier one's edit). Another server's steps never wait for these. A
  /// step that throws does not stop the steps after it.
  ///
  /// Cost: one future per server ever used this run.
  /// D242: the first step waits for the server's file to be read back
  /// ([ready]), so a saved queue is replayed before anything newer.
  Future<T> serialWrite<T>(String server, Future<T> Function() step) {
    final String serverId = _owner(server);
    final Future<T> out = writesIdle(serverId).then((_) => step());
    _writeChains[serverId] = out.then(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return out;
  }

  /// Completes once every step queued so far for [server] has ended
  /// ([serialWrite]).
  Future<void> writesIdle(String server) {
    final String serverId = _owner(server);
    return _writeChains[serverId] ?? ready(serverId);
  }

  /// D242: completes once the queues of [server] kept on the device were
  /// read back into memory (in front of anything queued since, in order,
  /// under the cap). Read once per app run; a missing or damaged file adds
  /// nothing (D150: no failure UI). Without [disk]: at once.
  Future<void> ready(String server) {
    final FeedPendingDisk? d = disk;
    if (d == null) return Future<void>.value();
    return _loads[server] ??= _load(d, server);
  }

  /// Whether [ready] of [server] has completed (always, without [disk]).
  bool isReady(String server) => disk == null || _read.contains(server);

  final Set<String> _read = <String>{};

  Future<void> _load(FeedPendingDisk d, String id) async {
    final int clears = _clears[id] ?? 0;
    List<PendingStateEdit> saved;
    try {
      saved = await d.load(id);
    } catch (_) {
      // F5: there but unreadable: left as it is until a read works.
      if ((_clears[id] ?? 0) == clears) _unreadable.add(id);
      saved = const <PendingStateEdit>[];
    }
    _read.add(id);
    _takeSaved(id, saved, clears);
  }

  /// F5: reads the file of [id] again (it could not be read so far).
  /// False: still unreadable. True: read (its entries are queued in front,
  /// as at [_load]), or deleted meanwhile ([clearServer]).
  Future<bool> _readAgain(FeedPendingDisk d, String id) async {
    final int clears = _clears[id] ?? 0;
    final List<PendingStateEdit> saved;
    try {
      saved = await d.load(id);
    } catch (_) {
      return false;
    }
    if (!_unreadable.remove(id)) return true;
    _takeSaved(id, saved, clears);
    return true;
  }

  /// [saved], read from the file of [id], in front of what is queued.
  void _takeSaved(String id, List<PendingStateEdit> saved, int clears) {
    _keptOnDevice(saved);
    (_onDisk[id] ??= <String>{}).addAll(<String>[
      for (final PendingStateEdit e in saved) ?editId(e),
    ]);
    // The delete of [id] went through meanwhile: what it held is gone.
    if (saved.isEmpty || (_clears[id] ?? 0) != clears) return;
    final String owner = _owner(id);
    // Kept even while [owner] is being deleted (forget keeps what is
    // queued until [clearServer]); older than anything queued since.
    _edits[owner] = capEditGroups(
      _withoutRepeats(<PendingStateEdit>[...saved, ...?_edits[owner]]),
      feedPendingQueueCap,
    );
    if (owner != id) {
      _persist(owner);
      _persist(id);
    }
    if (!_forgotten.contains(owner)) onQueued?.call();
  }

  /// Rewrites the file of [serverId] from memory (what is held, then the
  /// queue), after its read back and the writes before; one write for the
  /// changes of one moment. Empty: the file is deleted. The file of an id
  /// whose queues moved (D222) goes only after the new id's file was
  /// written.
  void _persist(String serverId) {
    final FeedPendingDisk? d = disk;
    if (d == null || !_writeDue.add(serverId)) return;
    final Future<void> prev = _diskChains[serverId] ?? ready(serverId);
    final Future<void> next = prev
        .then((_) async {
          // F5: never written over entries that could not be read.
          if (_unreadable.contains(serverId) &&
              !await _readAgain(d, serverId)) {
            _writeDue.remove(serverId);
            return;
          }
          final String owner = _owner(serverId);
          if (owner != serverId) await _diskChains[owner];
          _writeDue.remove(serverId);
          // D222: what this file holds is in the owner's file only once
          // that was written.
          if (owner != serverId &&
              (_unreadable.contains(owner) || _writeFailed.contains(owner))) {
            _behind.add(serverId);
            return;
          }
          _behind.remove(serverId);
          // Once each (a Feed's log may be both held and queued again).
          final Set<String> ids = <String>{};
          final Set<PendingStateEdit> seen = Set<PendingStateEdit>.identity();
          final List<PendingStateEdit> all = <PendingStateEdit>[
            for (final PendingStateEdit e in <PendingStateEdit>[
              for (final _Held h in _held[serverId] ?? const <_Held>[])
                ...h.edits,
              ...?_edits[serverId],
            ])
              if (seen.add(e) && (editId(e) == null || ids.add(editId(e)!))) e,
          ];
          _writing[serverId] = ids;
          try {
            await (all.isEmpty ? d.delete(serverId) : d.save(serverId, all));
            _onDisk[serverId] = ids;
            _writeFailed.remove(serverId);
            _catchUp(serverId);
          } catch (_) {
            // F1: not known to be written: the file may hold either.
            (_onDisk[serverId] ??= <String>{}).addAll(ids);
            _writeFailed.add(serverId);
          } finally {
            _writing.remove(serverId);
          }
        })
        .catchError((Object _) {
          _writeDue.remove(serverId);
        });
    _diskChains[serverId] = next;
  }

  /// The moved ids of [owner] left [_behind] are rewritten now.
  void _catchUp(String owner) {
    for (final String id in _behind.toList()) {
      if (_owner(id) == owner && id != owner) _persist(id);
    }
  }

  /// Completes once every write of the file of [server] queued so far
  /// ended.
  Future<void> diskIdle(String server) =>
      _diskChains[_owner(server)] ?? ready(_owner(server));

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
    if (disk != null) _keptOnDevice(all);
    _edits[serverId] = capEditGroups(all, feedPendingQueueCap);
    _persist(serverId);
    if (all.isNotEmpty) onQueued?.call();
  }

  void addEdits(String server, Iterable<PendingStateEdit> edits) {
    final String serverId = _owner(server);
    setEdits(serverId, <PendingStateEdit>[...?_edits[serverId], ...edits]);
  }

  void clearEdits(String server) {
    final String serverId = _owner(server);
    _edits.remove(serverId);
    _persist(serverId);
  }

  /// Empties the queue of [server] and returns it. With a [holder] (D242)
  /// what was taken stays on the device until that holder says it was
  /// saved ([settle]) or puts it back ([putBackEdits]); without one it
  /// leaves the device with the next write.
  List<PendingStateEdit> takeEdits(String server, {Object? holder}) {
    final String serverId = _owner(server);
    if (_forgotten.contains(serverId)) return <PendingStateEdit>[];
    final List<PendingStateEdit> taken =
        _edits.remove(serverId) ?? <PendingStateEdit>[];
    if (taken.isNotEmpty && holder != null && disk != null) {
      (_held[serverId] ??= <_Held>[]).add(_Held(holder, ++_takeSeq, taken));
    } else if (taken.isNotEmpty) {
      _persist(serverId);
    }
    return taken;
  }

  /// D242: [edits], the open Feed [holder]'s own log of actions not in the
  /// saved state yet (its state is unread), kept on the device in place of
  /// its last copy (not queued: the Feed replays them itself). They leave
  /// the device as its takes do ([settle]): its replay's save, or its log
  /// queued again as it goes away. A crash meanwhile: they replay from the
  /// file at the next start, once ([pruneApplied]).
  void mirror(
    String server, {
    required Object holder,
    required List<PendingStateEdit> edits,
  }) {
    if (disk == null) return;
    final String serverId = _owner(server);
    if (_forgotten.contains(serverId)) return;
    final List<_Held> held = _held[serverId] ??= <_Held>[];
    held.removeWhere((_Held h) => h.mirror && identical(h.holder, holder));
    final List<PendingStateEdit> kept = <PendingStateEdit>[
      for (final PendingStateEdit e in edits)
        if (editData(e) != null) e,
    ];
    _keptOnDevice(kept);
    if (kept.isNotEmpty) {
      held.add(_Held(holder, ++_takeSeq, kept, mirror: true));
    }
    if (held.isEmpty) _held.remove(serverId);
    _persist(serverId);
  }

  /// [s], about to be saved for [server], with only the applied ids that
  /// may still replay: those queued, held, in its file or in a write of it
  /// under way. Before its file was read back: [s] as it is.
  FeedAlgorithmState pruneApplied(String server, FeedAlgorithmState s) {
    final String serverId = _owner(server);
    if (disk == null) return pruneAppliedEdits(s, const <String>{});
    if (!isReady(serverId)) return s;
    // F5: an unreadable file holds only ids made before this run (it is
    // not written in this one): all those are kept.
    final bool unread = _unreadable.any((String id) => _owner(id) == serverId);
    final Set<String> keep = <String>{
      for (final PendingStateEdit e in <PendingStateEdit>[
        ...?_edits[serverId],
        for (final _Held h in _held[serverId] ?? const <_Held>[]) ...h.edits,
      ])
        ?editId(e),
      ...?_onDisk[serverId],
      ...?_writing[serverId],
    };
    return pruneAppliedEdits(
      s,
      keep,
      keepIf: unread ? (String id) => !_madeSince(id, _born) : null,
    );
  }

  /// Numbers every take with a holder: a save that began at this mark
  /// covers the takes up to it ([settle]).
  int get takeMark => _takeSeq;

  /// The takes of [server] by [holder] (up to the mark [upTo], when given)
  /// are saved, or handed on: they leave the device.
  void settle(String server, {required Object holder, int? upTo}) {
    final String serverId = _owner(server);
    final List<_Held>? held = _held[serverId];
    if (held == null) return;
    final int before = held.length;
    held.removeWhere(
      (_Held h) =>
          identical(h.holder, holder) && (upTo == null || h.at <= upTo),
    );
    if (held.isEmpty) _held.remove(serverId);
    if (held.length != before) _persist(serverId);
  }

  /// Puts [edits] (taken with [takeEdits], not saved) back in front of what
  /// was queued for [serverId] meanwhile, in order.
  void putBackEdits(String serverId, Iterable<PendingStateEdit> edits) {
    final String owner = _owner(serverId);
    final List<PendingStateEdit> back = edits.toList();
    final Set<PendingStateEdit> ids = Set<PendingStateEdit>.identity()
      ..addAll(back);
    final List<_Held>? held = _held[owner];
    if (held != null) {
      for (final _Held h in held) {
        h.edits.removeWhere(ids.contains);
      }
      held.removeWhere((_Held h) => h.edits.isEmpty);
      if (held.isEmpty) _held.remove(owner);
    }
    if (_forgotten.contains(owner)) return _persist(owner);
    setEdits(owner, <PendingStateEdit>[...back, ...?_edits[owner]]);
  }
}

/// The one holder (lives as long as the app), with its retry (R1). Kept on
/// the device in the app's snapshot store (D242). A server's file is read
/// back on first use: the shared likes' read of the saved state (Home's
/// For you builds it at start), a Feed open, a For you write. No listener
/// of the server list here: the server list reads this holder (a cycle).
final Provider<FeedPendingQueues> feedPendingQueuesProvider =
    Provider<FeedPendingQueues>((Ref ref) {
      final FeedPendingQueues q = FeedPendingQueues(
        disk: SnapshotFeedPendingDisk(ref.read(jsonSnapshotStoreProvider)),
      );
      final FeedQueueRetry retry = FeedQueueRetry(ref, q);
      q.onQueued = retry.queued;
      ref.onDispose(retry.dispose);
      return q;
    });
