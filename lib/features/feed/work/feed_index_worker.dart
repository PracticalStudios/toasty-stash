/// Background Feed index work (ADR-09, D15(b), FEED-PORT-SPEC §3; B2-2):
/// the Flutter side of the Kotlin `FeedWorkers`.
///
/// * **Build** (one-off, any network, at most [feedWorkerMaxRetries]
///   retries): finishes a full build that the app could not finish (the
///   Feed was left, the app went to the background or was killed). The
///   build resumes from its last written page ([FeedBuildCheckpoint]), so
///   an interruption costs at most one page, not the whole walk.
/// * **Update** (periodic, daily, on any network (D61) while
///   charging and idle): the incremental update; it builds when the index
///   is still empty.
///
/// Job input carries the server id only, never a key (ADR-09, handoff
/// §7): the worker reads the key from secure storage when it runs.
///
/// Cost per run: one server session, one index file handle, one server
/// page (≤ 1,000 items) in memory at a time.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../app/session/address_in_use.dart'
    show AddressMemory, addressInUseProvider;
import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart'
    show credentialStoreProvider;
import '../../../core/logging.dart';
import '../../../data/connection/credential_store.dart';
import '../../../data/connection/proxy_settings.dart' show ProxyHeaders;
import '../../../data/connection/server_registry.dart';
import '../../../data/connection/stash_server.dart';
import '../data/feed_source.dart';
import '../index/feed_index_database.dart';
import '../index/feed_index_lease.dart';
import '../index/feed_index_store.dart';
import '../index/feed_index_sync.dart';
import '../index/feed_user_store.dart' show FeedUserStore;

/// Task name of the one-off build.
const String feedBuildTask = 'champ.feedIndexBuild';

/// Task name of the periodic update.
const String feedUpdateTask = 'champ.feedIndexUpdate';

/// How long an in-app build runs before the background worker may take
/// it over (it only resumes what the app did not finish).
const Duration feedBuildHandOverDelay = Duration(minutes: 15);

/// Retries of a failing run before it gives up (Kotlin: `runAttemptCount
/// < 2`).
const int feedWorkerMaxRetries = 2;

/// Unique work names, one per server and kind.
String feedBuildWorkName(String serverId) => 'feed-build-$serverId';
String feedUpdateWorkName(String serverId) => 'feed-update-$serverId';

/// The job input: the server id only.
Map<String, dynamic> feedWorkInput(String serverId) => <String, dynamic>{
  'serverId': serverId,
};

/// Schedules the background work (a fake in tests; Android WorkManager in
/// the app, see [WorkmanagerFeedScheduler]).
abstract interface class FeedWorkScheduler {
  /// The build for [serverId] runs in the background if the app does not
  /// finish it. [delay] leaves the app time to finish it itself.
  Future<void> enqueueBuild(String serverId, {Duration delay = Duration.zero});

  /// The daily update for [serverId] (kept if already scheduled).
  Future<void> schedulePeriodicUpdate(String serverId);

  /// Drops [serverId]'s work (server removed).
  Future<void> cancel(String serverId);
}

/// The scheduler the Feed uses. Schedules nothing unless the app
/// overrides it with [WorkmanagerFeedScheduler] (`main.dart`), so tests
/// never reach a platform channel.
final Provider<FeedWorkScheduler> feedWorkSchedulerProvider =
    Provider<FeedWorkScheduler>((Ref ref) => const NoFeedWorkScheduler());

/// Schedules nothing (tests, platforms without WorkManager).
class NoFeedWorkScheduler implements FeedWorkScheduler {
  const NoFeedWorkScheduler();

  @override
  Future<void> enqueueBuild(
    String serverId, {
    Duration delay = Duration.zero,
  }) async {}

  @override
  Future<void> schedulePeriodicUpdate(String serverId) async {}

  @override
  Future<void> cancel(String serverId) async {}
}

/// Android WorkManager through the `workmanager` package.
class WorkmanagerFeedScheduler implements FeedWorkScheduler {
  WorkmanagerFeedScheduler({Workmanager? workmanager})
    : _wm = workmanager ?? Workmanager();

  final Workmanager _wm;
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _wm.initialize(feedWorkDispatcher);

  @override
  Future<void> enqueueBuild(
    String serverId, {
    Duration delay = Duration.zero,
  }) async {
    try {
      await _init();
      await _wm.registerOneOffTask(
        feedBuildWorkName(serverId),
        feedBuildTask,
        inputData: feedWorkInput(serverId),
        initialDelay: delay,
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: delay == Duration.zero
            ? ExistingWorkPolicy.replace
            : ExistingWorkPolicy.keep,
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(minutes: 1),
      );
    } catch (e) {
      logger.warn('Feed build work not scheduled: $e');
    }
  }

  @override
  Future<void> schedulePeriodicUpdate(String serverId) async {
    try {
      await _init();
      await _wm.registerPeriodicTask(
        feedUpdateWorkName(serverId),
        feedUpdateTask,
        frequency: const Duration(days: 1),
        inputData: feedWorkInput(serverId),
        constraints: Constraints(
          // D61: local server only, no metered gate.
          networkType: NetworkType.connected,
          requiresCharging: true,
          requiresDeviceIdle: true,
        ),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      logger.warn('Feed update work not scheduled: $e');
    }
  }

  @override
  Future<void> cancel(String serverId) async {
    try {
      await _init();
      await _wm.cancelByUniqueName(feedBuildWorkName(serverId));
      await _wm.cancelByUniqueName(feedUpdateWorkName(serverId));
    } catch (_) {}
  }
}

/// What one run asks WorkManager to do next.
enum FeedWorkOutcome {
  /// Finished (or nothing to do).
  done,

  /// Failed; try again with backoff.
  retry,

  /// Failed [feedWorkerMaxRetries] + 1 times, or cannot run at all.
  failed,
}

/// An index opened for one run, with how to close it.
class FeedWorkTarget {
  const FeedWorkTarget({
    required this.store,
    required this.sync,
    required this.close,
  });

  final FeedIndexStore store;
  final FeedIndexSync sync;
  final Future<void> Function() close;
}

/// Counts failed runs per server and task (persisted: each run may be a
/// new process).
abstract interface class FeedWorkAttempts {
  Future<int> failed(String key);
  Future<void> setFailed(String key, int count);
}

class PrefsFeedWorkAttempts implements FeedWorkAttempts {
  const PrefsFeedWorkAttempts();

  String _k(String key) => 'feed_work_failed_$key';

  @override
  Future<int> failed(String key) async =>
      (await SharedPreferences.getInstance()).getInt(_k(key)) ?? 0;

  @override
  Future<void> setFailed(String key, int count) async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    if (count == 0) {
      await p.remove(_k(key));
    } else {
      await p.setInt(_k(key), count);
    }
  }
}

/// Servers whose build runs in this isolate right now: a background run
/// for one of them waits (retries). Across isolates (WorkManager runs in
/// its own engine) the index's build lease does the same (D58.3).
final Set<String> feedBuildsInProcess = <String>{};

/// This isolate's lease owner name for background runs; carries the
/// process id (repair r2, P3-N3: a lease left by a dead process is free
/// at once, [feedLeaseOwnerGone]).
final String feedWorkLeaseOwner =
    'work-$feedLeaseProcessTag-'
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

int _workRuns = 0;

/// How often a run waiting for someone else's lease looks at it again.
const Duration feedWorkLeasePoll = Duration(seconds: 10);

/// One background run of [task] with [input] (the testable core of the
/// worker). [open] opens the server's index and a session; null when the
/// server is gone.
///
/// Lease (repair r1): while someone else holds it, the run watches it on
/// its own monotonic clock ([leaseWatch], polled every [leasePoll] with
/// [pause]): a lease that moves (its owner writes) → `retry` at once, not
/// counted as a failure; one that stood still for [feedLeaseTtl] (its
/// owner died) is taken over. The run then writes under the lease: every
/// page renews it in the page's own transaction, and a lost lease stops
/// the run within one chunk (P1-1, P1-2).
Future<FeedWorkOutcome> runFeedIndexWork({
  required String task,
  required Map<String, dynamic>? input,
  required Future<FeedWorkTarget?> Function(String serverId) open,
  required FeedWorkAttempts attempts,
  FeedLeaseWatch? leaseWatch,
  Future<void> Function(Duration)? pause,
  Duration leasePoll = feedWorkLeasePoll,
}) async {
  final Object? id = input?['serverId'];
  if (id is! String || id.isEmpty) return FeedWorkOutcome.failed;
  if (task != feedBuildTask && task != feedUpdateTask) {
    return FeedWorkOutcome.failed;
  }
  if (feedBuildsInProcess.contains(id)) return FeedWorkOutcome.retry;
  final String attemptKey = '$task:$id';
  final String owner = '$feedWorkLeaseOwner-${_workRuns++}';
  FeedWorkTarget? target;
  bool ok;
  bool leased = false;
  bool built = false;
  try {
    target = await open(id);
    if (target == null) return FeedWorkOutcome.failed;
    try {
      leased = await _claim(
        target.store,
        owner,
        leaseWatch ?? FeedLeaseWatch(),
        pause ?? (Duration d) => Future<void>.delayed(d),
        leasePoll,
      );
    } catch (e) {
      // Repair r2 (P3-N7): another connection held the write lock past
      // `busy_timeout`: busy, not a failed run (not counted).
      if (isFeedLockError(e)) return FeedWorkOutcome.retry;
      rethrow;
    }
    // The app (or another run) is writing this index: try again later,
    // without counting it as a failure.
    if (!leased) return FeedWorkOutcome.retry;
    final FeedIndexSync sync = target.sync..leaseOwner = owner;
    final bool empty = (await target.store.counts()).isEmpty;
    final bool resumable = await target.store.resumableBuild() != null;
    if (task == feedBuildTask || empty || resumable) {
      if (!empty && !resumable && task == feedBuildTask) {
        // The app finished the build itself.
        ok = true;
      } else {
        ok = built = (await sync.build()).isOk;
      }
    } else {
      final FeedIncrementalResult r = await sync.incremental(force: true);
      if (r.playsFailed) logger.warn('Feed play sync did not finish');
      ok = !r.needsBuild && !r.failed;
    }
    // Someone else took over: its run, not a failure of this one.
    if (sync.leaseLost) return FeedWorkOutcome.retry;
    // R81 (F2): the For you aggregates stored here too, so the app's next
    // session start finds them current.
    if (ok) await sync.refreshAggregates();
  } catch (e) {
    logger.warn('Feed background work failed: $e');
    ok = false;
  } finally {
    if (leased) {
      await target?.store.releaseBuildLease(owner).catchError((Object _) {});
    }
    // P3-8: the build's WAL folded back and truncated.
    if (built) await target?.store.truncateWal();
    await target?.close();
  }
  if (ok) {
    await attempts.setFailed(attemptKey, 0);
    return FeedWorkOutcome.done;
  }
  final int failed = await attempts.failed(attemptKey) + 1;
  if (failed > feedWorkerMaxRetries) {
    await attempts.setFailed(attemptKey, 0);
    return FeedWorkOutcome.failed;
  }
  await attempts.setFailed(attemptKey, failed);
  return FeedWorkOutcome.retry;
}

/// Takes the lease, or watches the holder's for [feedLeaseTtl]: false as
/// soon as it moves (the holder is alive), true once it is free or stood
/// still for the TTL (the holder died).
Future<bool> _claim(
  FeedIndexStore store,
  String owner,
  FeedLeaseWatch watch,
  Future<void> Function(Duration) pause,
  Duration poll,
) async {
  final int tries = feedLeaseTtl.inMicroseconds ~/ poll.inMicroseconds + 2;
  String? first;
  for (int i = 0; i < tries; i++) {
    if (await store.claimBuildLease(
      owner,
      DateTime.now().toUtc(),
      watch: watch,
    )) {
      return true;
    }
    final String? now = await store.buildLease();
    if (now == null) continue; // Just released: claim it.
    first ??= now;
    if (now != first) return false;
    await pause(poll);
  }
  return false;
}

/// The copy of [server] a background run connects to. A
/// server with extra addresses is built from the address that answers now,
/// chosen as the app's session does (ranked, eligible, raced). An address a
/// foreground identity check marked "not this server" (kept on disk) is never
/// used: the primary stays. A one-address server skips this, and any failure
/// keeps the saved primary.
@visibleForTesting
Future<StashServer> chooseFeedWorkAddress(
  StashServer server, {
  ProviderContainer Function()? containerFactory,
  AddressMemory? memory,
  // The store the address probes read their proxy settings from
  // (the same one the key and headers are read from).
  CredentialStore? credentials,
}) async => (await chooseFeedWorkAddressAndKey(
  server,
  containerFactory: containerFactory,
  memory: memory,
  credentials: credentials,
)).server;

/// [chooseFeedWorkAddress], and whether the key and proxy headers may be
/// sent to the chosen address (rule B: [AddressInUse.mayReceiveKey],
/// the same rule as the app's session, so a private primary on mobile data
/// or a marked address gets neither).
Future<({StashServer server, bool keyAllowed})> chooseFeedWorkAddressAndKey(
  StashServer server, {
  ProviderContainer Function()? containerFactory,
  AddressMemory? memory,
  CredentialStore? credentials,
}) async {
  if (server.more.isEmpty) return (server: server, keyAllowed: true);
  final ProviderContainer container = (containerFactory ??
      () => ProviderContainer(
            overrides: credentials == null
                ? <Override>[]
                : <Override>[credentialStoreProvider.overrideWithValue(credentials)],
          ))();
  try {
    // This may be another isolate than the app's; its
    // preferences cache would not see a mark the app wrote later.
    await (memory ?? AddressMemory()).reload();
    final String url = await container
        .read(addressInUseProvider.notifier)
        .resolve(server)
        .timeout(const Duration(seconds: 12));
    final Set<String> marked = await (memory ?? AddressMemory()).excluded(
      server.id,
    );
    final StashServer chosen =
        url != server.primaryAddress && marked.contains(url)
        ? server
        : server.atAddress(url) ?? server;
    return (
      server: chosen,
      keyAllowed: await container
          .read(addressInUseProvider.notifier)
          .mayReceiveKey(server, chosen.baseUrl),
    );
  } catch (_) {
    // The primary is kept; it still has to pass the key rule.
    bool allowed = true;
    try {
      allowed = await container
          .read(addressInUseProvider.notifier)
          .mayReceiveKey(server, server.primaryAddress);
    } catch (_) {
      // Unreadable network: as before multi-address.
    }
    return (server: server, keyAllowed: allowed);
  } finally {
    container.dispose();
  }
}

/// The session of a background Feed run at the address [at]: rule B, no key and
/// no proxy headers for an address that may not have them ([keyAllowed] false:
/// marked, or private and not eligible here). Split out so the gate can be
/// pinned.
@visibleForTesting
Future<ServerSession> feedWorkSession(
  StashServer at, {
  required bool keyAllowed,
  required String? key,
  required CredentialStore credentials,
  required String serverId,
}) async {
  return ServerSession(
    server: at,
    apiKey: keyAllowed ? key : null,
    // D115: the index build talks to the server like the app does (at an
    // extra address, with that address's own settings).
    proxyHeaders: keyAllowed
        ? await readProxyHeaders(credentials, at)
        : ProxyHeaders.none,
    sessionId: '$serverId#feed-work',
  );
}

/// Opens [serverId]'s saved server, key (secure storage) and index for a
/// background run.
Future<FeedWorkTarget?> openFeedWorkTarget(
  String serverId, {
  // Seam for tests: the store the key and proxy headers are read
  // from. Default: the device's secure storage, with bounded reads.
  CredentialStore? credentials,
}) async {
  final ServerRegistryState? saved =
      (await ServerRegistry().load()).valueOrNull;
  StashServer? server;
  for (final StashServer s in saved?.servers ?? const <StashServer>[]) {
    if (s.id == serverId) server = s;
  }
  if (server == null) return null;
  // Bounded reads (stuck-UI 11): a hung Keystore fails this run (retried
  // later) instead of holding the background task forever.
  final CredentialStore creds =
      credentials ?? CachingCredentialStore(SecureCredentialStore());
  final String? key = (await creds.readApiKey(serverId)).valueOrNull;
  // Multi-address: a server with extra addresses is built from the
  // address that answers now, chosen as the app's session does (ranked,
  // eligible, raced). A one-address server skips this. Any failure keeps
  // the saved primary, as before.
  final ({StashServer server, bool keyAllowed}) chosen =
      await chooseFeedWorkAddressAndKey(server, credentials: creds);
  final StashServer at = chosen.server;
  final ServerSession session = await feedWorkSession(
    at,
    keyAllowed: chosen.keyAllowed,
    key: key,
    credentials: creds,
    serverId: serverId,
  );
  final FeedIndexStore store = FeedIndexStore(
    await openFeedIndexDatabase(serverId),
    serverId: serverId,
    // Index-only work: it never reads or saves the user's state, and any
    // attempt to throws instead of silently losing data.
    user: FeedUserStore.none(),
  );
  return FeedWorkTarget(
    store: store,
    sync: FeedIndexSync(
      store: store,
      remote: SessionFeedSource(session).indexRemote,
      stillWanted: () => feedWorkServerWanted(serverId),
    ),
    close: () async {
      session.dispose();
      await store.close();
    },
  );
}

/// D221: whether [serverId] is still a saved server and not listed as
/// wiped, read fresh from disk (this may be another isolate than the app's,
/// whose preferences cache would not see the app's delete).
Future<bool> feedWorkServerWanted(String serverId) async {
  await (await SharedPreferences.getInstance()).reload();
  final ServerRegistry registry = ServerRegistry();
  final ServerRegistryState? saved = (await registry.load()).valueOrNull;
  if (saved?.byId(serverId) == null) return false;
  return !(await registry.wipedIds()).contains(serverId);
}

/// WorkManager's entry point (runs in the app's engine or a background
/// one).
@pragma('vm:entry-point')
void feedWorkDispatcher() {
  WidgetsFlutterBinding.ensureInitialized();
  Workmanager().executeTask((String task, Map<String, dynamic>? input) async {
    final FeedWorkOutcome outcome = await runFeedIndexWork(
      task: task,
      input: input,
      open: openFeedWorkTarget,
      attempts: const PrefsFeedWorkAttempts(),
    );
    // true: finished (also after giving up); false: retry with backoff.
    return outcome != FeedWorkOutcome.retry;
  });
}
