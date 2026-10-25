// Read-failed mode retries (see FeedController._loadSavedState), and the
// session start with the like bookkeeping (D231), split out of
// feed_controller.dart by job. Same library: the extension uses the
// controller's private state.
part of 'feed_controller.dart';

/// The newest like or unlike not saved yet (D231), as its op number
/// ([_OpLog.lastSeq]; 0: none). The first save that covers it bumps
/// [forYouStateRevisionProvider], so Home, Reels and Up next rank their next
/// page with it (they read the saved state again; no list restarts). Only a
/// save that started after the like carries it (its `upTo` is taken with the
/// snapshot it saves); an older save leaves the mark for the next.
class _LikeBump {
  int _seq = 0;

  /// A like or unlike was just made.
  void mark() => _seq = _OpLog.lastSeq;

  /// A rebuild (server switch): nothing is pending.
  void reset() => _seq = 0;

  /// A save of every op up to [upTo] finished.
  void saved(int upTo, Ref ref) {
    if (_seq == 0 || upTo < _seq) return;
    _seq = 0;
    ref.read(forYouStateRevisionProvider.notifier).bump();
  }
}

/// Session start and the like bookkeeping, split out of
/// feed_controller.dart (size rule).
extension FeedControllerSession on FeedController {
  /// The liked set changed by a like or unlike made here: the likes
  /// provider adopts it and the next save bumps the For you revision.
  void _likesChanged() {
    _syncLikes();
    _likeBump.mark();
  }

  /// Session start (spec §8): profile, precomputed lifts and coverage from
  /// the index, a new session seed, the blend with the learned overlay.
  Future<void> _startSession(FeedIndexStore store, int run) async {
    final int now = _clock.nowMs();
    final List<ProfileRow> rows = await store.profileRows();
    final FeedPrecomputedAggregate pre = await store.precomputed();
    final DbState db = await store.coverage(
      DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
    );
    if (!_live(run)) return; // L1: never onto the state of a newer run
    final FeedSessionStart start = startSession(
      savedState: _algo.toJson(),
      profileRows: rows,
      tagPlayRates: pre.tagPlayRates,
      performerPlayRates: pre.performerPlayRates,
      studioPlayRates: pre.studioPlayRates,
      shares: pre.shares,
      basePlayRate: pre.basePlayRate,
      dbState: db,
      sessionSeed: generateSessionSeed(_random),
      nowMs: now,
    );
    _algo = start.state;
    _base = start.baseProfile;
    _inputs = FeedRankInputs(
      profile: start.blendedProfile,
      precomputed: start.precomputed,
      dbState: db,
    );
    if (_ref.mounted) _emit(_now.copyWith(dbState: db));
  }

  /// Light cards of saved pages; false when nothing is left to show.
  bool _paint(List<List<FeedPost>> pages) {
    final Set<String> hidden = _now.hidden;
    final NeverShowList never = NeverShowList.savedIn(_algo);
    final List<FeedItem> items = <FeedItem>[
      for (final List<FeedPost> pg in pages)
        for (final FeedPost p in pg)
          if (!hidden.contains(p.key) && !never.blocks(p)) FeedItem.light(p),
    ];
    if (items.isEmpty) return false;
    _emit(
      _now.copyWith(
        phase: FeedPhase.ready,
        items: items,
        fromCache: true,
        exhausted: false,
      ),
    );
    return true;
  }

  /// An unfiltered ranked first page came back empty while the shown
  /// history holds keys (a small library shown in full): the history is
  /// cleared, as [_reset] does, and true asks for the page again. Once per
  /// generation [gen], so an empty library, or one whose every item is
  /// hidden, still ends on the empty state (DIVERGENCES D53).
  bool _recycleShown(int gen) {
    if (!_rankedUnconstrained ||
        _algo.recentlyShown.isEmpty ||
        _recycledGen == gen) {
      return false;
    }
    _recycledGen = gen;
    _algo = _algo.copyWith(recentlyShown: const <String>[]);
    _pipeline?.reset(_constraints());
    _markChanged();
    return true;
  }
}

/// The least wait between automatic retries started by a save.
const int _stateRetryEveryMs = 5000;

/// How long a leave-save that failed waits for the saves still in flight.
const Duration _leaveSavesWait = Duration(seconds: 5);

/// One deliberate action not yet known to be in the stored state: [run]
/// replays it; [key] collapses repeats of one item's like / Meh; [edit] (a
/// Meh, a For you or settings edit) or [likeEdit] (a like) lets a rebuild
/// hand it to the per-server queue as an edit, in order with the others;
/// [own]: one of the Feed's own actions (settings, playback, hide / Undo,
/// Show hidden, reset, and its like / Meh). An own op with an [edit] counts
/// with the other ops ([kept] false), except a Meh: it carries own: true
/// too, but its [key] makes it kept (never pushed out, L5).
///
/// A like / Meh that collapsed earlier ones of its item keeps them in
/// [earlier] (oldest first): each Meh or like add while learning is on is a
/// learning step, so the replay gives the same result as the same taps on a
/// verified Feed (path-independent, D13). [seq] numbers every op in the
/// order made (one counter for both logs, never reused), so a save that
/// covered a step drops it from [earlier] too ([_OpLog.dropUpTo]).
class _UnverifiedOp {
  _UnverifiedOp(this.run, this.key, this.edit, this.own, [this.likeEdit]);

  final void Function() run;
  final String? key;
  final ForYouStateEdit? edit;
  final bool own;

  /// A like as an edit of a saved state: queued as an edit, in order.
  final ForYouStateEdit? likeEdit;
  List<_UnverifiedOp> earlier = const <_UnverifiedOp>[];
  int seq = 0;

  /// Replays the earlier steps of this item, then this one. A like / Meh
  /// step runs only when its item does not show that choice yet; the other
  /// ops run as made ([FeedController.applySettings] itself skips a change
  /// that changes nothing).
  void replay() {
    for (final _UnverifiedOp e in earlier) {
      e.run();
    }
    run();
  }

  /// This step as an edit of a saved state.
  ForYouStateEdit? get step => edit ?? likeEdit;

  /// Like / unlike / Meh of one item, or a For you edit: never pushed out by
  /// the other ops (L5).
  bool get kept => key != null || (edit != null && !own);
}

/// The deliberate actions not yet in the stored state, oldest first.
///
/// What is bounded, exactly: a like / unlike / Meh of one item collapses with
/// the earlier one of that item (the last wins, at its new place), so there is
/// at most one per item, and none is ever dropped; For you edits keep the
/// newest [cap]; the other ops (settings, playback, hide / unhide / unhide
/// all, reset) are cut as the queue's own group ([capOwnGroup]: a newer
/// change of the same settings or card supersedes the older, a reset or Show
/// hidden is never dropped before the ops after it). Settings changes
/// therefore never push a like or a For you edit out. [cap] is the queue's,
/// so a log handed to the queue is not cut again differently.
class _OpLog {
  static const int cap = feedPendingQueueCap;

  /// The number of the newest op of any log (0: none yet); never reused.
  static int lastSeq = 0;

  final List<_UnverifiedOp> ops = <_UnverifiedOp>[];

  /// The saves in flight: the newest op each covers, and whether it was
  /// stored (true) or not (false). Read by a leave-save that fails.
  final List<(int, Future<bool>)> saving = <(int, Future<bool>)>[];

  bool get isEmpty => ops.isEmpty;
  bool get isNotEmpty => ops.isNotEmpty;

  /// The most earlier steps one item's op keeps (the oldest go first).
  static const int maxEarlier = 16;

  void add(_UnverifiedOp op) {
    if (op.key != null) {
      final List<_UnverifiedOp> merged = <_UnverifiedOp>[];
      ops.removeWhere((_UnverifiedOp o) {
        if (o.key != op.key) return false;
        merged
          ..addAll(o.earlier)
          ..add(o);
        o.earlier = const <_UnverifiedOp>[];
        return true;
      });
      if (merged.isNotEmpty) {
        merged.addAll(op.earlier);
        op.earlier = merged.length > maxEarlier
            ? merged.sublist(merged.length - maxEarlier)
            : merged;
      }
    }
    // An op moved from the other log keeps its number.
    if (op.seq == 0) op.seq = ++lastSeq;
    ops.add(op);
    if (op.key != null) return;
    if (op.kept) {
      bool same(_UnverifiedOp o) => o.key == null && o.kept;
      if (ops.where(same).length > cap) ops.removeAt(ops.indexWhere(same));
      return;
    }
    final List<_UnverifiedOp> group = <_UnverifiedOp>[
      for (final _UnverifiedOp o in ops)
        if (!o.kept) o,
    ];
    final Set<_UnverifiedOp> keep = Set<_UnverifiedOp>.identity()
      ..addAll(
        capOwnGroup(
          group,
          cap,
          (_UnverifiedOp o) => o.edit == null ? null : editTag(o.edit!),
        ),
      );
    if (keep.length != group.length) {
      ops.removeWhere((_UnverifiedOp o) => !o.kept && !keep.contains(o));
    }
  }

  /// Ops and steps up to [upTo] are in the stored state now (a step folded
  /// into a newer op's [_UnverifiedOp.earlier] too: it must not learn
  /// twice).
  void dropUpTo(int upTo) {
    ops.removeWhere((_UnverifiedOp o) => o.seq <= upTo);
    for (final _UnverifiedOp o in ops) {
      if (o.earlier.any((_UnverifiedOp e) => e.seq <= upTo)) {
        o.earlier = <_UnverifiedOp>[
          for (final _UnverifiedOp e in o.earlier)
            if (e.seq > upTo) e,
        ];
      }
    }
  }

  /// Runs [save], a save of every op up to [upTo], kept in [saving] while
  /// it runs.
  Future<void> tracked(int upTo, Future<void> save) {
    final (int, Future<bool>) entry = (
      upTo,
      save.then((_) => true, onError: (Object _) => false),
    );
    saving.add(entry);
    return save.whenComplete(() => saving.remove(entry));
  }

  List<_UnverifiedOp> takeAll() {
    final List<_UnverifiedOp> out = <_UnverifiedOp>[...ops];
    ops.clear();
    return out;
  }

  void clear() => ops.clear();

  /// Every op's edits for the edit queue, in order (likes too: in order
  /// with the edits around them). A like / Meh hands its earlier steps too
  /// (each add a learning step, as on a verified Feed).
  List<ForYouStateEdit> get edits => editsAfter(ops, 0, 0);

  /// The edits of [ops] not stored yet: steps up to [stored] are; steps up
  /// to [unsure] may be (a save whose outcome is unknown). Of an item's
  /// steps the last unsure one goes (idempotent: a no-op when it was
  /// stored), then every later one. The ops the log may push out are capped
  /// as the queue's own group ([feedOwnEdit]).
  static List<ForYouStateEdit> editsAfter(
    List<_UnverifiedOp> ops,
    int stored,
    int unsure,
  ) => <ForYouStateEdit>[
    for (final _UnverifiedOp o in ops)
      if (o.key != null)
        ..._stepsAfter(o, stored, unsure)
      else if (o.seq > stored && o.edit != null)
        o.kept ? o.edit! : feedOwnEdit(o.edit!),
  ];

  static List<ForYouStateEdit> _stepsAfter(
    _UnverifiedOp o,
    int stored,
    int unsure,
  ) {
    final List<_UnverifiedOp> left = <_UnverifiedOp>[
      for (final _UnverifiedOp s in <_UnverifiedOp>[...o.earlier, o])
        if (s.seq > stored) s,
    ];
    if (left.isEmpty) return const <ForYouStateEdit>[];
    final int sure = left.indexWhere((_UnverifiedOp s) => s.seq > unsure);
    final int from = sure < 0 ? left.length - 1 : math.max(0, sure - 1);
    return <ForYouStateEdit>[
      for (final _UnverifiedOp s in left.skip(from)) ?s.step,
    ];
  }
}

extension FeedControllerUnverified on FeedController {
  /// Records [op] for replay: in the unverified log while the state is
  /// unread, else in the log of actions not saved yet (dropped once a save
  /// that covers them succeeded). The caller still applies the change.
  /// [edit]: the same change as an edit of a saved state, handed to this
  /// server's queue when the Feed goes away unreplayed; [own]: see
  /// [_UnverifiedOp.own].
  ///
  /// A like / Meh ([collapseKey]) also marks its edit as one item's step
  /// ([itemEdit]) and tells a late leave-save of this server that the item
  /// has a newer choice ([FeedPendingQueues.touch]).
  void _recordUnverified(
    void Function() op, {
    String? collapseKey,
    ForYouStateEdit? edit,
    ForYouStateEdit? likeEdit,
    bool own = false,
  }) {
    if (collapseKey != null) {
      if (edit != null) itemEdit(edit, collapseKey);
      if (likeEdit != null) itemEdit(likeEdit, collapseKey);
      _queues?.touch(_queueServer, collapseKey);
    }
    (_stateUnverified ? _unverifiedOps : _sinceSave).add(
      _UnverifiedOp(op, collapseKey, edit, own, likeEdit),
    );
    if (_stateUnverified) _mirrorSoon();
  }

  /// D242: the log of actions made while the state is unread is kept on
  /// the device too ([FeedPendingQueues.mirror], once per moment), so a
  /// kill (after a pause, or any time) does not lose them; it leaves the
  /// device as this Feed's takes do. No failure shows (D150).
  void _mirrorSoon() {
    if (_mirrorDue || _queues?.disk == null) return;
    _mirrorDue = true;
    final int run = _run;
    scheduleMicrotask(() {
      _mirrorDue = false;
      if (!_live(run) || !_stateUnverified) return;
      try {
        _queues?.mirror(
          _queueServer,
          holder: this,
          edits: _OpLog.editsAfter(_unverifiedOps.ops, 0, 0),
        );
      } catch (_) {
        // Kept in memory as before.
      }
    });
  }

  /// Sets read-failed mode and shows it in the Feed's state, so the For you
  /// settings page waits instead of offering defaults for edit (W2).
  void _setUnverified(bool on) {
    _stateUnverified = on;
    if (_ref.mounted && _now.stateUnverified != on) {
      _emit(_now.copyWith(stateUnverified: on));
    }
  }

  /// The saved state JSON. A read that fails at runtime never breaks the
  /// Feed (D150: no failure UI): damage is recovered once (a `.damaged` copy
  /// is kept, the user store starts again from the old index's state or
  /// empty); any other error is retried once, and then the Feed starts with
  /// the default state, in "read failed" mode: [_stateUnverified] stops every
  /// save (the stored state may be intact, just unread) until a later load
  /// succeeds ([_retryStateLoad]: on the next show of the Feed, and from a
  /// save at most every 5 s; a new open starts from the load again).
  /// Deliberate changes made meanwhile are recorded ([_recordUnverified]) and
  /// replayed on the stored state after a good read, then saved: likes are
  /// never lost. The pending queues (per server, [FeedPendingQueues]) are
  /// kept on the device too (D242); the actions recorded here are not
  /// until they reach a queue (as this Feed goes away).
  /// Implicit learning made meanwhile (watch time, skips, scroll position,
  /// impressions) is dropped on purpose: it is not replayable
  /// without the stored profile, and the stored state is not overwritten.
  /// Only the current [run] touches the flags (L1: a load of a server the
  /// user left ends without effect).
  ///
  /// The read waits first for a leave-save of an earlier Feed of this server
  /// still in flight ([FeedPendingQueues.leaveSettled], at most
  /// [feedLeaveSaveWait]): when it fails it queues its actions before this
  /// read, so they are applied after it and before anything newer here.
  Future<String?> _loadSavedState(FeedIndexStore store, int run) async {
    if (_live(run)) _setUnverified(false);
    final Future<void>? leaving = _queues?.leaveSettled(_queueServer);
    if (leaving != null) {
      await leaving;
      if (!_live(run)) return null;
    }
    try {
      return await store.loadState();
    } catch (e) {
      try {
        if (isFeedCorruption(e) && await store.user.recover()) {
          return await store.loadState();
        }
        if (!isFeedCorruption(e)) {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          if (!_live(run)) return null;
          return await store.loadState();
        }
      } catch (_) {
        // Fall through to the default state.
      }
      if (_live(run)) {
        _setUnverified(true);
        _lastStateTryMs = _clock.nowMs();
      }
      return null;
    }
  }

  /// Takes the state edits (likes from elsewhere, For you edits, Meh, the
  /// Feed's own changes) queued for THIS Feed's server (while no Feed ran and
  /// the read failed, or handed back by an earlier Feed) and applies them in
  /// order through [FeedController.applyStateEdit] (recorded for replay when
  /// the state is unread). Called after a load of the saved state and after
  /// every good save (a queue filled while this Feed runs). D242: what is
  /// taken stays on the device until a save that covers it worked, or it
  /// went back to the queue as this Feed went away ([_settleQueued]).
  void _applyQueuedFromElsewhere() {
    final FeedPendingQueues? q = _queues;
    if (q == null || !q.hasAny(_queueServer)) return;
    final List<ForYouStateEdit> edits = q.takeEdits(_queueServer, holder: this);
    _inOneSave(() {
      for (final ForYouStateEdit e in edits) {
        applyStateEdit(e);
      }
    });
  }

  /// The Feed goes away (rebuild or dispose) with actions still unreplayed:
  /// the state edits (likes made elsewhere before the first load, then the
  /// Feed's likes and Meh, For you edits and the Feed's own settings,
  /// playback and hide / Undo, in order; made before the first load, or
  /// while the state was unread) go back to the server's queue so a server
  /// switch does not drop them (L3: an edit from elsewhere before the first
  /// load too). With saves of this Feed still in flight (ops a
  /// refusal moved here may be in one), they are queued once those ended,
  /// as on [_saveOnLeave], so a stored step does not learn twice.
  ///
  /// D242: queue entries this Feed took leave the device once their
  /// unsaved part is queued again here (an unverified or unread Feed; a
  /// verified one hands them on with [_saveOnLeave]).
  void _spillToQueues() {
    final FeedPendingQueues? q = _queues;
    if (q == null) return;
    final String server = _queueServer;
    final int held = _queueMark();
    final bool hands = !_stateLoaded || _stateUnverified;
    final List<ForYouStateEdit> before = <ForYouStateEdit>[
      if (!_stateLoaded) ...<ForYouStateEdit>[
        for (final (FeedPost post, bool add) in _pendingLikes)
          feedLikeEdit(post, add: add),
        for (final (void Function(), ForYouStateEdit?) p in _pendingSettings)
          ?p.$2,
      ],
    ];
    final List<_UnverifiedOp> ops = _unverifiedOps.takeAll();
    final List<(int, Future<bool>)> saving = <(int, Future<bool>)>[
      ..._sinceSave.saving,
    ];
    _pendingLikes.clear();
    _pendingSettings.clear();
    if (saving.isEmpty || ops.isEmpty) {
      final List<ForYouStateEdit> edits = <ForYouStateEdit>[
        ...before,
        ..._OpLog.editsAfter(ops, 0, 0),
      ];
      if (edits.isNotEmpty) q.addEdits(server, edits);
      if (hands) q.settle(server, holder: this, upTo: held);
      return;
    }
    final FeedLeaveSave leave = q.beginLeaveSave(server);
    unawaited(
      _queueAfterSaves(q, leave, ops, saving, before).whenComplete(() {
        leave.done();
        if (hands) q.settle(server, holder: this, upTo: held);
      }),
    );
  }

  /// D242: the mark of the queue entries taken so far ([takeMark]).
  int _queueMark() => _queues?.takeMark ?? 0;

  /// The queue entries this Feed took up to [mark] are saved (or queued
  /// again): they leave the device.
  void _settleQueued(int mark) =>
      _queues?.settle(_queueServer, holder: this, upTo: mark);

  /// The last save as the Feed goes away (verified only): [json] and the
  /// actions not saved yet ([_sinceSave]). No ref or state is used (it runs
  /// during disposal). When the save is refused or fails, those actions go
  /// to the server's queue as state edits ([_queueAfterSaves]): likes, Meh,
  /// For you edits and the Feed's own changes (settings, playback, hide /
  /// Undo, Show hidden, reset). The next Feed of that server, or the next
  /// write from another screen, applies them (L4).
  ///
  /// The save is registered with the queues ([FeedLeaveSave]): the next
  /// Feed of this server reads only after it ended, so a failure queues
  /// before that read.
  void _saveOnLeave(FeedIndexStore store, String json) {
    final FeedPendingQueues? q = _queues;
    final List<_UnverifiedOp> ops = _sinceSave.takeAll();
    final List<(int, Future<bool>)> saving = <(int, Future<bool>)>[
      ..._sinceSave.saving,
    ];
    final FeedLeaveSave? leave = q?.beginLeaveSave(_queueServer);
    final String server = _queueServer;
    final int held = _queueMark();
    unawaited(
      store
          .saveState(json)
          .then<void>(
            (_) {},
            onError: (Object _) async {
              if (q != null && leave != null) {
                await _queueAfterSaves(q, leave, ops, saving);
              }
            },
          )
          .whenComplete(() {
            leave?.done();
            // Saved, or its unsaved part queued again (D242).
            q?.settle(server, holder: this, upTo: held);
          }),
    );
  }

  /// Queues [ops] (after [before]) for [leave]'s server once the saves in
  /// [saving] ended (at most [_leaveSavesWait]): what one stored is not
  /// queued again (its learning must not count twice); an item's steps
  /// under one whose outcome is unknown go as its last such step
  /// ([_OpLog.editsAfter]). If the next Feed of that server stopped waiting
  /// ([FeedLeaveSave.late]) the Feed's own edits are not queued (newer ones
  /// may be saved by then and must not be overridden), nor a like / Meh of
  /// an item that Feed changed since ([FeedLeaveSave.touched]); the others
  /// still are. A server deleted meanwhile gets nothing
  /// ([FeedLeaveSave.cancelled]).
  static Future<void> _queueAfterSaves(
    FeedPendingQueues q,
    FeedLeaveSave leave,
    List<_UnverifiedOp> ops,
    List<(int, Future<bool>)> saving, [
    List<ForYouStateEdit> before = const <ForYouStateEdit>[],
  ]) async {
    if (leave.cancelled) return;
    final (int stored, int unsure) = await _savedUpTo(saving);
    if (leave.cancelled) return;
    final List<_UnverifiedOp> left = leave.late
        ? <_UnverifiedOp>[
            for (final _UnverifiedOp o in ops)
              if (o.kept && !leave.touched.contains(o.key)) o,
          ]
        : ops;
    final List<ForYouStateEdit> edits = <ForYouStateEdit>[
      ...before,
      ..._OpLog.editsAfter(left, stored, unsure),
    ];
    if (edits.isNotEmpty) q.addEdits(leave.serverId, edits);
  }

  /// The newest op a save in [saving] stored, and the newest one a save
  /// still running after [_leaveSavesWait] covers (0: none).
  static Future<(int, int)> _savedUpTo(List<(int, Future<bool>)> saving) async {
    int stored = 0;
    int unsure = 0;
    await Future.wait(<Future<void>>[
      for (final (int upTo, Future<bool> ok) in saving)
        ok
            .then<bool?>((bool b) => b)
            .timeout(_leaveSavesWait, onTimeout: () => null)
            .then((bool? b) {
              if (b == true) stored = math.max(stored, upTo);
              if (b == null) unsure = math.max(unsure, upTo);
            }),
    ]);
    return (stored, unsure);
  }

  /// A save of a verified Feed was refused because ANOTHER reader's read of
  /// the store failed (L4). Read again: when it works the store accepts
  /// saves again and this state is saved; when it fails the Feed goes to
  /// read-failed mode with every action not saved yet recorded for replay
  /// (the stored state is adopted and they are replayed after a good read).
  Future<void> _recheckAfterRefusal(FeedIndexStore store, int run) async {
    if (_recheckingRun == run) return;
    _recheckingRun = run;
    bool readOk;
    try {
      await store.loadState();
      readOk = true;
    } catch (_) {
      readOk = false;
    } finally {
      if (_recheckingRun == run) _recheckingRun = -1;
    }
    if (!_live(run) || !identical(_store, store) || _stateUnverified) return;
    if (readOk) {
      _dirty = true;
      unawaited(_save());
      return;
    }
    _setUnverified(true);
    _lastStateTryMs = _clock.nowMs();
    for (final _UnverifiedOp o in _sinceSave.takeAll()) {
      _unverifiedOps.add(o);
    }
    _mirrorSoon();
    _retryFromSave();
  }

  /// Read-failed mode only: try the load again; on success adopt the stored
  /// state, replay the recorded actions on it and resume saving.
  Future<void> _retryStateLoad() async {
    final FeedIndexStore? store = _store;
    final int run = _run;
    if (!_stateUnverified || store == null || _retryingRun == run) return;
    _retryingRun = run;
    _lastStateTryMs = _clock.nowMs();
    try {
      final FeedAlgorithmState stored = decodeState(await store.loadState());
      if (!_live(run) || !_stateUnverified || !identical(_store, store)) {
        return;
      }
      _algo = stored;
      _dirty = false;
      _setUnverified(false);
      _stateRetryTimer?.cancel();
      _stateRetryTimers = 0;
      _emit(
        _now.copyWith(
          settings: _algo.settings,
          liked: _algo.likedItems.toSet(),
          meh: _algo.mehItems.toSet(),
          hidden: FeedController._hiddenOf(_algo),
        ),
      );
      _syncLikes();
      final List<_UnverifiedOp> ops = _unverifiedOps.takeAll();
      // D242 r2: one save for the whole replay, with every id in it: the
      // copy on the device ([_mirrorSoon]) leaves only with that save, and
      // never applies them again (a reset without its id would).
      _inOneSave(() {
        for (final _UnverifiedOp o in ops) {
          o.replay();
        }
        _algo = markEditsApplied(_algo, <String>[
          for (final ForYouStateEdit e in _OpLog.editsAfter(ops, 0, 0))
            ?editId(e),
        ]);
        if (ops.isNotEmpty) {
          _dirty = true;
          unawaited(_save());
        }
        _applyQueuedFromElsewhere();
      });
    } catch (_) {
      // Still unreadable: stay in read-failed mode.
    } finally {
      if (_retryingRun == run) _retryingRun = -1;
    }
  }

  /// A save while unverified: no write, but a retry of the read, at most
  /// once every [_stateRetryEveryMs]; a one-shot timer covers the wait (a
  /// few times at most), so a like made right after an error still lands
  /// while the user stays on the Feed.
  void _retryFromSave() {
    final int wait = _lastStateTryMs + _stateRetryEveryMs - _clock.nowMs();
    if (wait <= 0) {
      unawaited(_retryStateLoad().then((_) => _afterTimer()));
      return;
    }
    if (_unverifiedOps.isEmpty || _stateRetryTimer?.isActive == true) return;
    if (_stateRetryTimers >= 20) return;
    _stateRetryTimers++;
    final int run = _run;
    _stateRetryTimer = Timer(
      const Duration(milliseconds: _stateRetryEveryMs),
      () {
        if (_live(run)) {
          unawaited(_retryStateLoad().then((_) => _afterTimer()));
        }
      },
    );
  }

  void _afterTimer() {
    if (_stateUnverified && _unverifiedOps.isNotEmpty) _retryFromSave();
  }
}
