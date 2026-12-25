/// Merge of two saved servers that turned out to be one Stash reached at
/// two addresses (multi-address, A8; spec 3.2 to 3.4). The survivor (S)
/// keeps its id and takes everything of the merged server (L); L's
/// addresses become S's extra addresses and L disappears.
///
/// Call [ServerMerger.mergeServers] (or [mergeServers] with a `Ref`) with
/// the survivor's id and the merged server's id AFTER the identity proof
/// said "same server". The caller tears down the Feed of both ids first (an
/// open Feed would keep writing the files this replaces) and refreshes the
/// server list afterwards (`ref.invalidate(serversProvider)`). Call
/// [resumeServerMerge] once at every start: an interrupted merge continues.
///
/// ## Journal and steps (spec 3.4)
/// The journal (`champ.merge.v1`, [MergeJournal]) is written first and names
/// the first step still to run. Steps run in this fixed order, each is
/// idempotent, and the journal moves on after a step's work is written
/// (steps 0 and 5 and 6 read it back; the light preferences, the Feed files
/// and the queues are written and awaited, not read back):
///
/// | # | step | what it does |
/// |---|------|--------------|
/// | 0 | credentials | API key: S's, else L's (read back). Proxy settings: each of L's addresses without settings of its own at S gets L's under `servers/S/proxy/<address id>`. |
/// | 1 | lightPrefs | `servers/<L>/...` into `servers/<S>/...` ([mergeLightPrefs]); L's "not this server" marks are copied for the addresses that stay extras on S, never onto S's primary. |
/// | 2 | feedUser | likes and For you learning ([mergeFeedUserFiles]). |
/// | 3 | feedIndex | the fresher index file ([pickFeedIndex]). |
/// | 4 | pendingQueues | queued Feed actions, no duplicates ([FeedPendingQueues.mergeServer]). |
/// | 5 | registry | ONE write: S gets L's addresses, L is removed, active moves ([ServerRegistry.absorb]). |
/// | 6 | retire | L's secrets, preferences, snapshots, image and video-start caches, Feed files and failed-run counters go; L stays in the wiped-servers list so a late write is wiped at the next start. |
///
/// L's data is deleted only in step 6, after steps 0 to 5 were read back. A
/// crash anywhere leaves L's data in place and listed (until step 5), or
/// both entries merged with L's data intact (steps 5 to 6); the next start
/// resumes at the journal's step and ends equal to an uninterrupted run.
///
/// ## Per-server items (spec 3.3) and where each goes
/// * server entry, active id: step 5.
/// * API key, proxy settings: step 0. L's certificate pin travels with its
///   address entry (step 5).
/// * light preferences under `servers/<id>/` (Feed instant cache, play
///   queue, sort memory, hub modules, recent galleries and scenes, search
///   history, edit drafts, recent tags, image filters, playlists last and
///   ids, Reels settings, identity, fingerprint, version-notice dismissal):
///   step 1 (lists united, otherwise S wins).
/// * Feed user store (likes, More / Less, For you learning, history,
///   settings): step 2.
/// * Feed index: step 3 (no row merge).
/// * pending Feed actions (`feed-pending` snapshot and the in-memory
///   queues): step 4.
/// * snapshots `home-foryou`, `favorites`, `library-counts`, `folder-tree`,
///   `gallery-covers`, `task-pairs`, `task-sends`, `rating-system`: DROPPED
///   at step 6, rebuilt on next load. Reasons: they are caches of the
///   server's answers (home page, favorite ids, library numbers, folder
///   tree, rating scale); `gallery-covers` holds image addresses of L's
///   address and is refilled by one batch fetch; `task-pairs` pairs a
///   running Stash job with its launch, meaningless after a switch;
///   `task-sends` is a note that a Tasks send did not go out (reported once
///   at the next start; the send itself is not resumed). S's own copies of
///   these stay.
/// * image cache `images/<L>/`, video-start cache `video_start/<L>/`:
///   DROPPED at step 6, rebuilt on demand (S's caches are keyed without
///   the host, A10).
/// * `schema/` snapshot: nothing to do (shared by version).
/// * `feed_work_failed_<task>:<L>` counters: removed at step 6.
/// * recent add-server addresses (`champ.connection.recent.v1`): not
///   per server, untouched.
///
/// Cost: a few dozen small preference reads and writes, two ~70 KB user
/// file reads and one write, one 2-row read of each index file; when L's
/// index is fresher one sequential copy of that file (tens to hundreds of
/// MB for a large library).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../../data/connection/credential_store.dart';
import '../../data/connection/proxy_settings.dart';
import '../../data/connection/server_registry.dart';
import '../../data/connection/stash_server.dart';
import '../../features/feed/index/feed_index_database.dart'
    show deleteFeedIndexFiles, feedIndexFileName;
import '../../features/feed/index/feed_index_pick.dart';
import '../../features/feed/index/feed_user_merge.dart';
import '../../features/feed/state/feed_pending_queues.dart';
import '../../features/feed/work/feed_index_worker.dart'
    show feedWorkSchedulerProvider;
import '../../features/settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;
import 'feed_index_wipe.dart' show feedIndexFolderProvider;
import 'server_merge_prefs.dart';
import 'server_wipe.dart' show wipeServerFiles;
import 'session_providers.dart'
    show credentialStoreProvider, serverRegistryProvider;

/// The steps of a merge, in the order they run (the journal stores the
/// index).
enum MergeStep {
  credentials,
  lightPrefs,
  feedUser,
  feedIndex,
  pendingQueues,
  registry,
  retire,
}

/// Where a test can simulate a crash: [afterWork] is after a step's work
/// and before the journal moves on (the step runs again on resume);
/// [afterJournal] is after the journal moved on.
enum MergePoint { afterWork, afterJournal }

/// Called at every [MergePoint] of every step; a throw simulates the app
/// being killed there. Production passes none.
typedef MergeFault = FutureOr<void> Function(MergeStep step, MergePoint point);

/// What a finished merge left.
class MergeOutcome {
  const MergeOutcome({
    required this.survivor,
    required this.mergedId,
    required this.resumed,
  });

  /// The survivor as saved after the merge (its `more` holds L's
  /// addresses); null only when the list could not be read back.
  final StashServer? survivor;

  /// The id that was merged away.
  final String mergedId;

  /// True when this call finished a merge an earlier run began.
  final bool resumed;
}

/// Merges two saved servers; see the library comment.
class ServerMerger {
  ServerMerger({
    required this.registry,
    required this.credentials,
    required this.preferences,
    required this.queues,
    required this.feedFolder,
    required this.wipeFiles,
    this.cancelFeedWork,
    RedactingLogger? log,
    this.fault,
  }) : _log = log ?? logger;

  final ServerRegistry registry;
  final CredentialStore credentials;
  final Future<SharedPreferences> Function() preferences;
  final FeedPendingQueues queues;

  /// The folder of the Feed index and user files.
  final Future<Directory> Function() feedFolder;

  /// Deletes an id's snapshots, image cache, video-start cache and Feed
  /// files (`wipeServerFiles`); false when it could not run to the end
  /// (the wiped-servers list makes the next start do it again).
  final Future<bool> Function(String serverId) wipeFiles;

  /// Cancels the background Feed jobs (WorkManager `feed-build-<id>` and
  /// `feed-update-<id>`) of an id; the merge calls it for both servers
  /// before it touches their files. S's update job is scheduled again by
  /// its next background run.
  final Future<void> Function(String serverId)? cancelFeedWork;
  final RedactingLogger _log;

  /// Test hook; see [MergeFault].
  final MergeFault? fault;

  Future<void> _tail = Future<void>.value();
  /// Whether a merge runs or waits now, or an unfinished
  /// journal may exist (read after every merge job and at the start
  /// resume). A delete that sees this waits for [dropJournalFor] before it
  /// purges the server's key, so a crash cannot resume a merge of a server
  /// whose key is gone, and a running merge never loses the key under it.
  /// False (the usual case): nothing to wait for, the purge starts at once.
  bool get mergeMayBeInvolved => _running > 0 || _journalPossible;
  int _running = 0;
  bool _journalPossible = false;

  Future<void> _noteJournal() async {
    try {
      final SharedPreferences p = await preferences();
      _journalPossible =
          readMergeJournal(p) != null || mergeJournalUnreadable(p);
    } catch (_) {
      _journalPossible = true;
    }
  }


  /// A server named by an unfinished merge was deleted (or replaced
  /// by an unproven edit). The journal is cleared at once when it has not
  /// reached the registry step yet, so a different Stash added back at the
  /// same address (the same id) can never be taken for the server the
  /// journal named. Both servers stay as they are, as in [_abandonIfDead]
  /// for a deleted server. Past the registry step the merged server is
  /// already gone from the list and a re-add is caught there. Runs after a
  /// merge that is running now. Never throws.
  Future<void> dropJournalFor(String serverId) async {
    final Completer<void> done = Completer<void>();
    _tail = _tail.then((_) async {
      try {
        final SharedPreferences prefs = await preferences();
        final MergeJournal? j = readMergeJournal(prefs);
        if (j != null &&
            (j.from == serverId || j.into == serverId) &&
            j.step <= MergeStep.registry.index) {
          _log.warn('An unfinished server merge was dropped: a server of it '
              'was deleted');
          await clearMergeJournal(prefs);
          await prefs.remove(mergeAttemptsKey);
        }
      } catch (_) {
        // The next start's resume checks that both servers are saved.
      }
      await _noteJournal();
      done.complete();
    });
    return done.future;
  }

  /// Merges [mergedId] into [survivorId]. An unfinished merge of another
  /// pair is finished first. Never throws: an Err leaves the journal and
  /// all data in place, and the same call (or [resumePendingMerge]) runs
  /// again later.
  Future<Result<MergeOutcome>> mergeServers(
    String survivorId,
    String mergedId,
  ) => _serial(() => _merge(survivorId, mergedId));

  /// At start: finishes a merge an earlier run began. Ok(null) when none.
  Future<Result<MergeOutcome?>> resumePendingMerge() =>
      _serial<MergeOutcome?>(() async {
        final SharedPreferences prefs;
        try {
          prefs = await preferences();
        } catch (e) {
          return Err<MergeOutcome?>(UnknownFailure('No preferences', e));
        }
        final MergeJournal? j = readMergeJournal(prefs);
        if (j == null) {
          return mergeJournalUnreadable(prefs) &&
                  !await _abandonUnreadable(prefs)
              ? const Err<MergeOutcome?>(
                  UnknownFailure('The merge journal is unreadable'),
                )
              : const Ok<MergeOutcome?>(null);
        }
        if (await _abandonIfDead(prefs, j)) return const Ok<MergeOutcome?>(null);
        final Result<MergeOutcome> r = await _run(prefs, j, resumed: true);
        return r.map<MergeOutcome?>((MergeOutcome o) => o);
      });

  Future<Result<T>> _serial<T>(Future<Result<T>> Function() run) {
    final Completer<Result<T>> done = Completer<Result<T>>();
    _running++;
    _tail = _tail.then((_) async {
      try {
        done.complete(await run());
      } catch (e) {
        done.complete(Err<T>(UnknownFailure('The merge failed', e.runtimeType)));
      }
      await _noteJournal();
      _running--;
    });
    return done.future;
  }

  Future<Result<MergeOutcome>> _merge(String survivorId, String mergedId) async {
    if (survivorId.isEmpty || mergedId.isEmpty || survivorId == mergedId) {
      return const Err<MergeOutcome>(
        UnknownFailure('A merge needs two different servers'),
      );
    }
    final SharedPreferences prefs = await preferences();
    MergeJournal? journal = readMergeJournal(prefs);
    if (journal == null &&
        mergeJournalUnreadable(prefs) &&
        !await _abandonUnreadable(prefs)) {
      return const Err<MergeOutcome>(
        UnknownFailure('The merge journal is unreadable'),
      );
    }
    if (journal != null && await _abandonIfDead(prefs, journal)) {
      journal = null;
    }
    bool resumed = false;
    if (journal != null &&
        !(journal.into == survivorId && journal.from == mergedId)) {
      // Another merge is half done: it is finished first, and this one
      // starts only if that worked.
      final Result<MergeOutcome> other = await _run(prefs, journal, resumed: true);
      if (other case Err<MergeOutcome>()) return other;
      journal = null;
    } else if (journal != null) {
      resumed = true;
    }
    if (journal == null) {
      final Result<ServerRegistryState> loaded = await registry.load();
      if (loaded case Err<ServerRegistryState>(:final failure)) {
        return Err<MergeOutcome>(failure);
      }
      final ServerRegistryState state = loaded.valueOrNull!;
      if (state.byId(survivorId) == null || state.byId(mergedId) == null) {
        return const Err<MergeOutcome>(UnknownFailure('Unknown server'));
      }
      journal = MergeJournal(
        from: mergedId,
        into: survivorId,
        wasActive: state.activeId == mergedId,
      );
      await prefs.remove(mergeAttemptsKey);
      await writeMergeJournal(prefs, journal);
    }
    return _run(prefs, journal, resumed: resumed);
  }

  /// A journal that can never finish is given up, so it does not
  /// block every later merge for the life of the install. Given up when:
  ///
  /// * before the registry step, either server is no longer saved (deleted
  ///   meanwhile): both stay as they are (S may hold copies of L's light
  ///   data; nothing of L was deleted);
  /// * at the registry step, the survivor is no longer saved (L stays
  ///   listed; the queued Feed actions of L that the earlier step moved into
  ///   S went with S's delete, as the user deleted S with its local data);
  /// * after the registry step, L is saved again (added back by the user):
  ///   nothing of L is deleted;
  /// * it already ran [kMergeAttempts] times without finishing (a file that
  ///   stays unreadable): before the registry step both stay saved; after
  ///   it, L goes on the wiped list so the D221 start sweep removes what is
  ///   left of it.
  ///
  /// Counts this run as one attempt. True when the journal was cleared.
  Future<bool> _abandonIfDead(SharedPreferences prefs, MergeJournal j) async {
    final ServerRegistryState? state = (await registry.load()).valueOrNull;
    if (state == null) return false; // cannot tell now; the run says why
    final bool hasS = state.byId(j.into) != null;
    final bool hasL = state.byId(j.from) != null;
    final int registryStep = MergeStep.registry.index;
    String? why;
    if (j.step < registryStep && (!hasS || !hasL)) {
      why = 'a server of it is no longer saved';
    } else if (j.step == registryStep && !hasS) {
      why = 'the surviving server is no longer saved';
    } else if (j.step > registryStep && hasL) {
      why = 'the merged server was saved again';
    } else {
      final int tries = (prefs.getInt(mergeAttemptsKey) ?? 0) + 1;
      if (tries > kMergeAttempts) {
        why = 'it did not finish in $kMergeAttempts runs';
      } else {
        await prefs.setInt(mergeAttemptsKey, tries);
      }
    }
    if (why == null) return false;
    _log.warn('An unfinished server merge was given up: $why');
    // L is gone from the list from the registry step on (absorb
    // ran, or a retire never finished): what is left of it belongs to
    // nobody. Its secrets are purged and it is listed as wiped for the D221
    // start sweep. Only when both worked is the journal cleared; else the
    // next run tries again.
    if (j.step >= registryStep && !hasL && !await _orphanLeftovers(j.from)) {
      return false;
    }
    await _dropMergeCopy(j.into);
    await clearMergeJournal(prefs);
    await prefs.remove(mergeAttemptsKey);
    return true;
  }

  /// Purges the secrets of [mergedId] and lists it as wiped; false when
  /// either failed.
  Future<bool> _orphanLeftovers(String mergedId) async {
    try {
      final Result<void> purged = await credentials.purgeServer(mergedId);
      if (!purged.isOk) return false;
      final Result<bool> marked = await registry.markWiped(mergedId);
      return marked.isOk;
    } catch (_) {
      return false;
    }
  }

  /// The survivor's `<index>.merging` copy a stopped merge left
  /// (the pick writes it under the survivor's name). Never throws.
  Future<void> _dropMergeCopy(String survivorId) async {
    try {
      final Directory dir = await feedFolder();
      await deleteFeedIndexFiles(
        File(
          '${dir.path}${Platform.pathSeparator}'
          '${feedIndexFileName(survivorId)}$feedIndexMergeSuffix',
        ),
      );
    } catch (_) {
      // A file that stays is overwritten by the next merge's copy.
    }
  }

  /// A journal that cannot be read names no merge that could ever resume:
  /// it is kept for [kMergeAttempts] runs (logged), then cleared. True when
  /// it was cleared.
  Future<bool> _abandonUnreadable(SharedPreferences prefs) async {
    final int tries = (prefs.getInt(mergeAttemptsKey) ?? 0) + 1;
    if (tries <= kMergeAttempts) {
      await prefs.setInt(mergeAttemptsKey, tries);
      return false;
    }
    _log.warn('An unreadable server merge journal was given up');
    await clearMergeJournal(prefs);
    await prefs.remove(mergeAttemptsKey);
    return true;
  }

  Future<Result<MergeOutcome>> _run(
    SharedPreferences prefs,
    MergeJournal start, {
    required bool resumed,
  }) async {
    MergeJournal j = start;
    final int count = MergeStep.values.length;
    try {
      // A background job of either server would write files the steps
      // replace (and L's would run for a server that is going away).
      await _cancelWork(j.from);
      await _cancelWork(j.into);
      // A step at or past the last one names no merge that can
      // finish; it is never reported as done.
      if (j.step >= count) {
        return const Err<MergeOutcome>(
          UnknownFailure('The merge journal is unreadable'),
        );
      }
      // A journal written past the lightPrefs step (also by
      // an earlier build) never runs the mark copy below; L's marks are
      // copied before L is retired and wiped. Idempotent.
      // Not into a survivor that is no longer saved (it was
      // deleted): its id's preferences take nothing.
      if (j.step > MergeStep.lightPrefs.index) {
        final ServerRegistryState? loaded = (await registry.load()).valueOrNull;
        final StashServer? survivor = loaded?.byId(j.into);
        if (loaded == null || survivor != null) {
          await copyMergeMarks(
            await preferences(),
            j.into,
            j.from,
            survivor?.persisted.primaryAddress,
          );
        }
      }
      for (int i = j.step; i < count; i++) {
        final MergeStep step = MergeStep.values[i];
        final Failure? failed = await _step(step, j);
        if (failed != null) return Err<MergeOutcome>(failed);
        await fault?.call(step, MergePoint.afterWork);
        if (i + 1 < count) {
          j = j.atStep(i + 1);
          await writeMergeJournal(prefs, j);
        } else {
          await clearMergeJournal(prefs);
          await prefs.remove(mergeAttemptsKey);
        }
        await fault?.call(step, MergePoint.afterJournal);
      }
    } catch (e) {
      _log.warn('A server merge stopped; it continues at the next start');
      return Err<MergeOutcome>(
        UnknownFailure('The merge was interrupted', e.runtimeType),
      );
    }
    final ServerRegistryState? after = (await registry.load()).valueOrNull;
    return Ok<MergeOutcome>(
      MergeOutcome(
        survivor: after?.byId(j.into),
        mergedId: j.from,
        resumed: resumed,
      ),
    );
  }

  Future<void> _cancelWork(String serverId) async {
    final Future<void> Function(String)? cancel = cancelFeedWork;
    if (cancel == null) return;
    try {
      await cancel(serverId);
    } catch (_) {
      // A job that could not be cancelled re-checks feedWorkServerWanted.
    }
  }

  /// Runs one step; null when it is done and read back, else why not.
  Future<Failure?> _step(MergeStep step, MergeJournal j) async {
    switch (step) {
      case MergeStep.credentials:
        return _credentials(j);
      case MergeStep.lightPrefs:
        final String? survivorPrimary = (await registry.load())
            .valueOrNull
            ?.byId(j.into)
            ?.persisted
            .primaryAddress;
        await mergeLightPrefs(
          await preferences(),
          j.into,
          j.from,
          survivorPrimary: survivorPrimary,
        );
        return null;
      case MergeStep.feedUser:
        await mergeFeedUserFiles(j.into, j.from, directory: await feedFolder());
        return null;
      case MergeStep.feedIndex:
        await pickFeedIndex(j.into, j.from, directory: await feedFolder());
        return null;
      case MergeStep.pendingQueues:
        return await queues.mergeServer(j.from, j.into)
            ? null
            : const UnknownFailure('The queued Feed actions are not saved yet');
      case MergeStep.registry:
        // L active at the start moves the choice to S only while no
        // other server was chosen since (absorb itself moves it when L is
        // still the active one).
        final Result<ServerRegistryState> loaded = await registry.load();
        // A list that cannot be read is not "no active server".
        if (loaded case Err<ServerRegistryState>(:final failure)) return failure;
        final String? activeNow = loaded.valueOrNull?.activeId;
        final Result<ServerRegistryState> r = await registry.absorb(
          j.into,
          j.from,
          makeActive: j.wasActive && activeNow == null,
        );
        return r.failureOrNull;
      case MergeStep.retire:
        return _retire(j);
    }
  }

  // ---- step 0 ----

  Future<Failure?> _credentials(MergeJournal j) async {
    final StashServer? from = (await registry.load()).valueOrNull?.byId(j.from);
    if (from == null) return const UnknownFailure('Unknown server');

    // API key: S's wins; L's only when S has none.
    final Result<String?> sKey = await credentials.readApiKey(j.into);
    if (sKey case Err<String?>(:final failure)) return failure;
    final Result<String?> lKey = await credentials.readApiKey(j.from);
    if (lKey case Err<String?>(:final failure)) return failure;
    final String? lk = lKey.valueOrNull;
    if ((sKey.valueOrNull ?? '').isEmpty && lk != null && lk.isNotEmpty) {
      final Result<void> w = await credentials.writeApiKey(j.into, lk);
      if (w case Err<void>(:final failure)) return failure;
      final Result<String?> back = await credentials.readApiKey(j.into);
      if (back case Err<String?>(:final failure)) return failure;
      if (back.valueOrNull != lk) {
        return const UnknownFailure('The API key was not saved');
      }
    }

    // Proxy settings are per address: each address L brings keeps its own.
    final StashServer? into = (await registry.load()).valueOrNull?.byId(j.into);
    if (into == null) return const UnknownFailure('Unknown server');
    final List<ServerAddressEntry> brought = from.persisted.allAddresses;
    for (int i = 0; i < brought.length; i++) {
      final ServerAddressEntry e = brought[i];
      // S's primary keeps its own settings. An address
      // S lists as an extra with no settings of its own takes L's (the
      // check below keeps any S already has).
      if (e.baseUrl == into.persisted.primaryAddress) continue;
      final String addressId = e.address.id;
      final Result<ProxySettings> mine = i == 0
          ? await credentials.readProxySettings(j.from)
          : await credentials.readAddressProxySettings(j.from, addressId);
      if (mine case Err<ProxySettings>(:final failure)) return failure;
      final ProxySettings p = mine.valueOrNull ?? ProxySettings.none;
      if (p.isEmpty) continue;
      final Result<ProxySettings> there = await credentials
          .readAddressProxySettings(j.into, addressId);
      if (there case Err<ProxySettings>(:final failure)) return failure;
      if (there.valueOrNull?.isNotEmpty ?? false) continue;
      final Result<void> w = await credentials.writeAddressProxySettings(
        j.into,
        addressId,
        p,
      );
      if (w case Err<void>(:final failure)) return failure;
      final Result<ProxySettings> back = await credentials
          .readAddressProxySettings(j.into, addressId);
      if (back case Err<ProxySettings>(:final failure)) return failure;
      if (back.valueOrNull?.encode() != p.encode()) {
        return const UnknownFailure('The proxy settings were not saved');
      }
    }
    return null;
  }

  // ---- step 6 ----

  Future<Failure?> _retire(MergeJournal j) async {
    // Nothing of L is deleted before S holds its own data: the steps
    // before this one were read back. A survivor deleted since no
    // longer needs them, and L's leftovers then belong to nobody: they go.
    final ServerRegistryState? state = (await registry.load()).valueOrNull;
    if (state == null) {
      return const UnknownFailure('The saved servers could not be read');
    }
    if (state.byId(j.from) != null) {
      return const UnknownFailure('The merge is not in the saved list yet');
    }
    final Result<void> purged = await credentials.purgeServer(j.from);
    if (purged case Err<void>(:final failure)) return failure;
    // Listed first: a write that lands later is wiped at the next start
    // (D221), and the list is what that sweep reads.
    final Result<bool> marked = await registry.markWiped(j.from);
    if (marked case Err<bool>(:final failure)) return failure;
    final Result<void> prefsWiped = await registry.wipeServerData(j.from);
    if (prefsWiped case Err<void>(:final failure)) return failure;
    await removeFeedWorkCounters(await preferences(), j.from);
    // Snapshots, image and video-start caches, Feed files. A false is not
    // an error: L is on the wiped list, the next start wipes it again.
    await wipeFiles(j.from);
    return null;
  }
}

/// The merger of the running app.
final Provider<ServerMerger> serverMergerProvider = Provider<ServerMerger>(
  (Ref ref) => ServerMerger(
    registry: ref.read(serverRegistryProvider),
    credentials: ref.read(credentialStoreProvider),
    preferences: ref.read(appPreferencesStorageProvider),
    queues: ref.read(feedPendingQueuesProvider),
    feedFolder: ref.read(feedIndexFolderProvider),
    wipeFiles: (String id) => wipeServerFiles(ref, id),
    cancelFeedWork: (String id) => ref.read(feedWorkSchedulerProvider).cancel(id),
  ),
);

/// Finishes a merge an earlier run began, once per app start, before the
/// server list is read (and so before any session starts). A merge that
/// cannot finish stays journaled and is tried again at the next start.
final FutureProvider<void> startupMergeResumeProvider = FutureProvider<void>((
  Ref ref,
) async {
  try {
    await resumeServerMerge(ref);
  } catch (_) {
    // The journal stays; the next start tries again.
  }
});

/// [ServerMerger.mergeServers] of the app's merger: the entry point.
Future<Result<MergeOutcome>> mergeServers(
  Ref ref,
  String survivorId,
  String mergedId,
) => ref.read(serverMergerProvider).mergeServers(survivorId, mergedId);

/// [ServerMerger.resumePendingMerge] of the app's merger: call once at
/// every start.
Future<Result<MergeOutcome?>> resumeServerMerge(Ref ref) =>
    ref.read(serverMergerProvider).resumePendingMerge();
