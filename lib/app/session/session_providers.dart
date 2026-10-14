import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/logging.dart';
import '../../core/offline/connectivity.dart';
import '../../core/result.dart';
import '../../data/connection/connection_tester.dart';
import '../../data/connection/credential_store.dart';
import '../../data/connection/login_service.dart';
import '../../data/connection/proxy_settings.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/server_registry.dart';
import '../../data/connection/stash_server.dart';
import '../../data/connection/subscription_probe.dart';
import '../../data/connection/tls_trust.dart';
import '../../data/graphql/schema_probe.dart' show SchemaProbeResult;
import '../../data/graphql/schema_snapshot_store.dart';
import '../../data/local/json_snapshot_store.dart'
    show
        JsonSnapshotStore,
        forgetSignInSnapshots,
        libraryCountsSnapshotName,
        queueSnapshotWrite,
        ratingSystemSnapshotName;
import '../../data/models/server_info.dart';
import '../../features/browse/state/library_counts.dart'
    show LibraryBooksMemory, libraryBooksMemoryProvider, libraryCountsProvider;
import '../../features/feed/state/feed_pending_queues.dart'
    show FeedPendingQueues, feedPendingQueuesProvider;
import 'feed_index_wipe.dart' show wipeServerFeedIndex;
import 'image_providers.dart' show wipeServerImages;
import 'video_start_providers.dart' show wipeServerVideoStarts;
import 'server_capabilities.dart';
import 'server_identity.dart'
    show
        ServerIdentity,
        ServerIdentityTarget,
        provenSameServer,
        rememberServerIdentity,
        serverIdentityStoreProvider;
import 'server_session.dart';
import 'server_wipe.dart' show finishServerWipes, wipeBeforeAddingBack;
import 'snapshot_providers.dart' show jsonSnapshotStoreProvider;

// ---------------------------------------------------------------------------
// Services (overridable with fakes in tests — ADR-02).
// ---------------------------------------------------------------------------

/// The redacting logger (SECURITY-PRIVACY §3). Defaults to the app-wide
/// instance; override it to capture or silence logs.
final Provider<RedactingLogger> loggerProvider =
    Provider<RedactingLogger>((Ref ref) => logger);

final Provider<ServerRegistry> serverRegistryProvider =
    Provider<ServerRegistry>((Ref ref) => ServerRegistry());

final Provider<CredentialStore> credentialStoreProvider =
    Provider<CredentialStore>(
      // D129: one secure-storage read per key per process.
      (Ref ref) => CachingCredentialStore(SecureCredentialStore()),
    );

final Provider<ServerHttpClientFactory> serverHttpClientFactoryProvider =
    Provider<ServerHttpClientFactory>((Ref ref) => createServerHttpClient);

final Provider<ConnectionTester> connectionTesterProvider =
    Provider<ConnectionTester>((Ref ref) => ConnectionTester(
        httpClientFactory: ref.watch(serverHttpClientFactoryProvider)));

final Provider<LoginService> loginServiceProvider = Provider<LoginService>(
    (Ref ref) => LoginService(
        httpClientFactory: ref.watch(serverHttpClientFactoryProvider)));

final Provider<SubscriptionProbe> subscriptionProbeProvider =
    Provider<SubscriptionProbe>(
        (Ref ref) => const WebSocketSubscriptionProbe());

// ---------------------------------------------------------------------------
// Configured servers.
// ---------------------------------------------------------------------------

/// Configured servers plus the failure of the last load, if any.
class ServersState {
  const ServersState(this.registry, {this.loadFailure});
  final ServerRegistryState registry;
  final Failure? loadFailure;

  List<StashServer> get servers => registry.servers;
  StashServer? get active => registry.active;
}

/// Owns the server list and the active-server choice (A1, A12).
class ServersController extends AsyncNotifier<ServersState> {
  ServerRegistry get _registry => ref.read(serverRegistryProvider);
  CredentialStore get _credentials => ref.read(credentialStoreProvider);

  /// The start sweep of wiped servers while it runs (D221): a save waits
  /// for it ([wipeBeforeAddingBack]).
  Future<void>? _sweep;

  @override
  Future<ServersState> build() async {
    final Result<ServerRegistryState> loaded = await _registry.load();
    if (loaded case Ok<ServerRegistryState>(:final value)) {
      // D221: what servers deleted with their data may have left behind
      // (a late write, an app killed half way) goes now.
      final Future<void> sweep = finishServerWipes(ref, _registry, value)
          .catchError((Object _) {});
      _sweep = sweep;
      unawaited(sweep.whenComplete(() {
        if (identical(_sweep, sweep)) _sweep = null;
      }));
    }
    return switch (loaded) {
      Ok<ServerRegistryState>(:final value) => ServersState(value),
      Err<ServerRegistryState>(:final failure) =>
        ServersState(ServerRegistryState.empty, loadFailure: failure),
    };
  }

  /// Saves a tested server and its API key, then makes it active.
  /// [replacingId] is the edited server's old id; when the address changed
  /// the old entry and its secrets are removed.
  ///
  /// [proxy] (D115) replaces the reverse-proxy settings; null keeps them.
  /// Kept settings follow an edited address only while its origin
  /// (scheme, host, port) stays the same: they are never sent anywhere
  /// else without the user entering them again.
  Future<Result<StashServer>> save({
    required ServerAddress address,
    required String name,
    String? apiKey,
    bool keepExistingKey = false,
    String? trustedCertSha256,
    String? replacingId,
    ProxySettings? proxy,
  }) async {
    final StashServer server = StashServer(
      id: address.id,
      baseUrl: address.canonical,
      name: name.trim().isEmpty ? address.display : name.trim(),
      trustedCertSha256: trustedCertSha256,
    );
    if (replacingId != null && replacingId != server.id && keepExistingKey) {
      final Result<String?> old = await _credentials.readApiKey(replacingId);
      // A failed or timed-out read is not "no key": stop before anything
      // is deleted or purged, so the stored key survives.
      if (old case Err<String?>(:final failure)) return Err(failure);
      apiKey = old.valueOrNull;
      keepExistingKey = false;
    }
    // Kept proxy settings are read before anything is written: a failed or
    // timed-out read is not "none", and the purge below would lose them.
    ProxySettings? proxyToWrite = proxy;
    if (proxy == null && replacingId != null && replacingId != server.id) {
      final StashServer? old = state.value?.registry.byId(replacingId);
      if (old != null && old.address.origin == address.origin) {
        final Result<ProxySettings> kept =
            await _credentials.readProxySettings(replacingId);
        if (kept case Err<ProxySettings>(:final failure)) return Err(failure);
        proxyToWrite = kept.valueOrNull;
      } else {
        proxyToWrite = ProxySettings.none;
      }
    }
    // D221: added back after a delete with its local data: whatever a late
    // write left of it is wiped first. After the reads above (a failed read
    // stops the save with the server still listed as wiped), before the
    // first write.
    final Result<void> fresh = await wipeBeforeAddingBack(
      ref,
      _registry,
      server.id,
      sweep: _sweep,
    );
    if (fresh case Err<void>(:final failure)) return Err(failure);
    if (!keepExistingKey) {
      final Result<void> keyResult = apiKey == null || apiKey.isEmpty
          ? await _credentials.deleteApiKey(server.id)
          : await _credentials.writeApiKey(server.id, apiKey);
      if (keyResult case Err<void>(:final failure)) return Err(failure);
    }
    if (proxyToWrite != null) {
      final Result<void> proxyResult =
          await _credentials.writeProxySettings(server.id, proxyToWrite);
      if (proxyResult case Err<void>(:final failure)) return Err(failure);
    }
    // Added (again): its library book takes answers once more.
    ref.read(libraryBooksMemoryProvider).unforget(server.id);
    // And its Feed queues take entries again (empty: cleared on delete).
    ref.read(feedPendingQueuesProvider).unforget(server.id);
    // D222: an edited address keeps its queued Feed / For you actions only
    // when the new address is proven to be the same Stash, proven before
    // anything moves (a proof that fails in any way is "not the same").
    final bool moved = replacingId != null &&
        replacingId != server.id &&
        await _provenSame(
          replacingId,
          server,
          apiKey: apiKey,
          proxy: proxyToWrite ?? ProxySettings.none,
        );
    Result<ServerRegistryState> saved = await _registry.upsert(server);
    if (saved case Err<ServerRegistryState>(:final failure)) {
      return Err(failure);
    }
    if (replacingId != null && replacingId != server.id) {
      final FeedPendingQueues queues = ref.read(feedPendingQueuesProvider);
      // Not proven the same: the old address's Feed queues go as on
      // [delete] (A10), refused before its Feed is torn down, dropped once
      // it is removed. Proven: they stay the old id's until the one step
      // that hands them to the new id, so no moment has both or neither.
      if (!moved) queues.forget(replacingId);
      await _credentials.purgeServer(replacingId);
      saved = await _registry.remove(replacingId);
      if (saved.isOk) {
        if (moved) {
          queues.moveServer(replacingId, server.id);
        } else {
          queues.clearServer(replacingId);
        }
      } else if (!moved) {
        queues.unforget(replacingId);
        if (queues.hasAny(replacingId)) queues.onQueued?.call();
      }
    }
    saved = await _registry.setActive(server.id);
    return _apply(saved).map((_) => server);
  }

  /// D222: whether [next] is proven to be the Stash that was [oldId],
  /// asked with the key and proxy settings this save gives [next] (the
  /// values in hand, not a re-read of storage). On a proof, the remembered
  /// identity follows the new id.
  ///
  /// "Same" is the same database: a restored copy of that database at the
  /// new address counts as the same Stash (its ids name the same items, so
  /// the queued actions mean the same there). See [ServerIdentity].
  Future<bool> _provenSame(
    String oldId,
    StashServer next, {
    required String? apiKey,
    required ProxySettings proxy,
  }) async {
    final ServerIdentityTarget target = ServerIdentityTarget(
      address: next.address,
      apiKey: apiKey,
      proxyHeaders: ProxyHeaders.forServer(next.address, proxy),
      trustedCertSha256: next.trustedCertSha256,
    );
    if (!await provenSameServer(ref, oldId, target)) return false;
    final ServerIdentity? known =
        await ref.read(serverIdentityStoreProvider).read(oldId);
    if (known != null) {
      await ref.read(serverIdentityStoreProvider).write(next.id, known);
    }
    return true;
  }

  Future<Result<void>> switchTo(String serverId) async =>
      _apply(await _registry.setActive(serverId));

  /// Deletes a server. Its secrets are always purged; [wipeLocalData] also
  /// removes its per-server preferences and cached data (A1/A10).
  Future<Result<void>> delete(String serverId,
      {required bool wipeLocalData}) async {
    // D221: the start sweep ends first (it never throws, see build), before
    // anything of the server is removed, so it never unmarks or wipes this
    // server from a listing this delete changes. With no sweep running
    // there is no wait at all: the queues below close in this same turn.
    final Future<void>? sweep = _sweep;
    if (sweep != null) await sweep;
    // First of all: the library book drops this server's numbers and takes
    // no more answers for it (no write may recreate a wiped file).
    final LibraryBooksMemory library = ref.read(libraryBooksMemoryProvider)
      ..forget(serverId);
    if (ref.exists(libraryCountsProvider)) {
      ref.read(libraryCountsProvider.notifier).forget(serverId);
    }
    // Its Feed queues (likes and state edits not saved yet) refuse new
    // entries before the active Feed is torn down by the delete (its spill
    // is dropped); what was queued stays until the delete went through.
    ref.read(feedPendingQueuesProvider).forget(serverId);
    final Result<void> purge = await _credentials.purgeServer(serverId);
    if (purge case Err<void>(:final failure)) {
      _unforgetLibrary(library, serverId);
      return Err(failure);
    }
    // Its secrets are gone, so is what was read with them (folder tree).
    // The library book's file waits until the delete has gone through, so
    // a delete that fails below can read it back intact.
    unawaited(forgetSignInSnapshots(
      ref.read(jsonSnapshotStoreProvider),
      serverId,
      keep: const <String>{libraryCountsSnapshotName},
    ));
    bool addedMark = false;
    if (wipeLocalData) {
      // D221: the server stays in the wiped list until it is added again,
      // so what a late write leaves is wiped again (server_wipe.dart).
      final Result<bool> marked = await _registry.markWiped(serverId);
      if (marked case Err<bool>(:final failure)) {
        _unforgetLibrary(library, serverId);
        return Err(failure);
      }
      // N4: only a mark this call added is taken back on a failure (an
      // earlier delete's mark stays).
      addedMark = marked.valueOrNull ?? false;
      final Result<void> wipe = await _registry.wipeServerData(serverId);
      if (wipe case Err<void>(:final failure)) {
        if (addedMark) unawaited(_registry.unmarkWiped(serverId));
        _unforgetLibrary(library, serverId);
        return Err(failure);
      }
      // Its cached thumbnails too (images/<serverId>/, A10), in the
      // background: file deletion never holds up the server list.
      unawaited(wipeServerImages(ref, serverId));
      // And its cached video starts (video_start/<serverId>/, D44).
      unawaited(wipeServerVideoStarts(ref, serverId));
    }
    final Result<void> removed = _apply(await _registry.remove(serverId));
    if (!removed.isOk) {
      if (addedMark) unawaited(_registry.unmarkWiped(serverId));
      _unforgetLibrary(library, serverId);
    } else {
      // The delete went through: its queued Feed edits and likes are
      // server-side intent, dropped wiped or not (they would come back if
      // the server were added again at the same address, A10).
      ref.read(feedPendingQueuesProvider).clearServer(serverId);
      // Its library book goes too (deleted with
      // the local data, else emptied like the other sign-in snapshots).
      final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
      // D221: deleted with the local data, every snapshot that can show its
      // content goes (wipedSnapshotNames), and no later write brings one
      // back.
      unawaited(
        wipeLocalData
            ? forgetSignInSnapshots(store, serverId, wipe: true)
            : queueSnapshotWrite(
                store,
                libraryCountsSnapshotName,
                serverId,
                () => store.write(
                  libraryCountsSnapshotName,
                  serverId,
                  const <String, Object?>{},
                ),
              ),
      );
    }
    // Its Feed index files too, once the server is gone (so a Feed index
    // open for it has been closed by the switch away from it).
    if (wipeLocalData && removed.isOk) {
      unawaited(wipeServerFeedIndex(ref, serverId));
    }
    return removed;
  }

  /// A delete failed: the book takes answers again and, when the server is
  /// the shown one, reads its intact file once more.
  /// Its Feed queues take entries again, with what was queued kept.
  void _unforgetLibrary(LibraryBooksMemory library, String serverId) {
    library.unforget(serverId);
    final FeedPendingQueues queues = ref.read(feedPendingQueuesProvider)
      ..unforget(serverId);
    if (queues.hasAny(serverId)) queues.onQueued?.call();
    if (ref.exists(libraryCountsProvider)) {
      ref.read(libraryCountsProvider.notifier).unforget(serverId);
    }
  }

  /// Signs out of a server (A12): removes the saved API key. With
  /// [revokeOnServer] the key is first invalidated server-side through
  /// `generateAPIKey(clear: true)` — every client using it loses access.
  Future<Result<void>> signOut(String serverId,
      {bool revokeOnServer = false}) async {
    final StashServer? server = state.value?.registry.byId(serverId);
    if (server == null) return const Err(UnknownFailure('Unknown server'));
    if (revokeOnServer) {
      // An unread key is not "no key": skipping the revoke and purging
      // would leave a live key on the server that the user asked to reset.
      final Result<String?> read = await _credentials.readApiKey(serverId);
      if (read case Err<String?>(:final failure)) return Err(failure);
      final String? key = read.valueOrNull;
      if (key != null && key.isNotEmpty) {
        final Result<void> revoked =
            await ref
                .read(loginServiceProvider)
                .withProxy(
                    await readProxyHeaders(_credentials, server))
                .revokeApiKeyOnServer(
                  address: server.address,
                  apiKey: key,
                  trustedCertSha256: server.trustedCertSha256,
                );
        if (revoked case Err<void>(:final failure)) return Err(failure);
      }
    }
    final Result<void> purge = await _credentials.purgeServer(serverId);
    if (purge case Err<void>(:final failure)) return Err(failure);
    // The open session still holds the old key: reopen it without one.
    ref.read(credentialsRevisionProvider.notifier).bump(serverId);
    return const Ok<void>(null);
  }

  /// Removes the per-server self-signed certificate exception (A5).
  Future<Result<void>> revokeCertificateTrust(String serverId) async {
    final StashServer? server = state.value?.registry.byId(serverId);
    if (server == null) return const Err(UnknownFailure('Unknown server'));
    return _apply(await _registry
        .upsert(server.copyWith(trustedCertSha256: null)));
  }

  Result<void> _apply(Result<ServerRegistryState> result) {
    switch (result) {
      case Ok<ServerRegistryState>(:final value):
        state = AsyncData<ServersState>(ServersState(value));
        return const Ok<void>(null);
      case Err<ServerRegistryState>(:final failure):
        return Err<void>(failure);
    }
  }
}

final AsyncNotifierProvider<ServersController, ServersState> serversProvider =
    AsyncNotifierProvider<ServersController, ServersState>(
        ServersController.new);

/// The active server, or null (no server configured / none chosen).
final Provider<StashServer?> activeServerProvider = Provider<StashServer?>(
    (Ref ref) => ref.watch(
        serversProvider.select((AsyncValue<ServersState> s) => s.value?.active)));

/// Bumped whenever saved credentials change outside a server switch, so
/// the session reopens with the current key.
class CredentialsRevision extends Notifier<int> {
  @override
  int build() => 0;

  /// [serverId] = whose credentials changed: its sign-in snapshots (the
  /// task folder picker's tree) are emptied on disk too, even when nothing
  /// that watches this revision is alive (D113.2 r1 P3-5).
  void bump([String? serverId]) {
    state++;
    if (serverId != null) {
      unawaited(
        forgetSignInSnapshots(ref.read(jsonSnapshotStoreProvider), serverId),
      );
    }
  }
}

final NotifierProvider<CredentialsRevision, int> credentialsRevisionProvider =
    NotifierProvider<CredentialsRevision, int>(CredentialsRevision.new);

// ---------------------------------------------------------------------------
// Session scope.
// ---------------------------------------------------------------------------

int _sessionsOpened = 0;

/// Schema probe answers kept per server / version / build hash (B2-8).
/// The app overrides this with [appSchemaSnapshotStore] (on disk, see
/// `main.dart`); the default keeps them in memory only, so a widget test
/// never waits on a platform folder.
final Provider<SchemaSnapshotStore> schemaSnapshotStoreProvider =
    Provider<SchemaSnapshotStore>((Ref ref) => MemorySchemaSnapshotStore());

/// The on-disk store in the app support folder's `schema/`.
SchemaSnapshotStore appSchemaSnapshotStore() => FileSchemaSnapshotStore(
  () async => Directory(
    '${(await getApplicationSupportDirectory()).path}'
    '${Platform.pathSeparator}schema',
  ),
);

/// The session for the active server. Changing the active server (or its
/// address/trust) rebuilds this provider: the previous session is disposed
/// first, which aborts its in-flight requests and drops late responses.
final FutureProvider<ServerSession?> serverSessionProvider =
    FutureProvider<ServerSession?>((Ref ref) async {
  final StashServer? server = ref.watch(activeServerProvider);
  ref.watch(credentialsRevisionProvider);
  if (server == null) return null;
  final RedactingLogger log = ref.read(loggerProvider);
  ServerSession? created;
  ref.onDispose(() => created?.dispose());
  final CredentialStore store = ref.read(credentialStoreProvider);
  // Read side by side with the key: the session opens no later than before.
  final Future<Result<ProxySettings>> proxyRead =
      store.readProxySettings(server.id);
  final Result<String?> key = await store.readApiKey(server.id);
  final Result<ProxySettings> proxy = await proxyRead;
  if (!ref.mounted) return null;
  if (key case Err<String?>(:final failure)) {
    log.warn('Opening session without a key: ${failure.id}');
  }
  if (proxy case Err<ProxySettings>(:final failure)) {
    log.warn('Proxy settings unreadable: ${failure.id}');
  }
  if (key.failureOrNull is TimeoutFailure ||
      proxy.failureOrNull is TimeoutFailure) {
    _rereadCredentials(ref, store, server.id, log);
  }
  created = ServerSession(
    server: server,
    apiKey: key.valueOrNull,
    proxyHeaders: ProxyHeaders.forServer(
      server.address,
      proxy.valueOrNull ?? ProxySettings.none,
    ),
    sessionId: '${server.id}#${++_sessionsOpened}',
    httpClientFactory: ref.read(serverHttpClientFactoryProvider),
    log: log,
    schemaSnapshotStore: ref.read(schemaSnapshotStoreProvider),
    credentialsUnread: !key.isOk || !proxy.isOk,
  );
  return created;
});

/// Whether the open session's saved sign-in was never read (D223): a key or
/// proxy read failed, which is not the same as "no key stored".
final Provider<bool> credentialsUnreadProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(serverSessionProvider).value?.credentialsUnread ?? false,
);

/// Retry for an unread sign-in: reads the key and proxy settings again and,
/// when both answer, reopens the session (bumps
/// [credentialsRevisionProvider]). Only reads: never writes, deletes or
/// re-pairs. Returns whether both reads answered.
final Provider<Future<bool> Function()> retryCredentialReadProvider =
    Provider<Future<bool> Function()>(
      (Ref ref) =>
          () => _retryCredentialRead(ref),
    );

Future<bool> _retryCredentialRead(Ref ref) async {
  final StashServer? server = ref.read(activeServerProvider);
  if (server == null) return false;
  final CredentialStore store = ref.read(credentialStoreProvider);
  final Result<String?> key = await store.readApiKey(server.id);
  final Result<ProxySettings> proxy = await store.readProxySettings(server.id);
  if (!ref.mounted) return false;
  if (key.isOk && proxy.isOk) {
    ref.read(credentialsRevisionProvider.notifier).bump();
    return true;
  }
  return false;
}

/// Waits before each re-read of a saved sign-in whose read timed out
/// (stuck-UI 11); overridable so tests need not wait. Bounded: after the
/// last one the session stays as it opened.
final Provider<List<Duration>> credentialRereadDelaysProvider =
    Provider<List<Duration>>(
      (Ref ref) => const <Duration>[
        Duration(seconds: 2),
        Duration(seconds: 5),
        Duration(seconds: 10),
        Duration(seconds: 20),
        Duration(seconds: 30),
      ],
    );

/// The session opened without its key or proxy settings because a secure-
/// storage read timed out (a cold Keystore after boot). Reads them again on
/// [credentialRereadDelaysProvider]'s schedule; once both answer, reopens
/// the session (bumps [credentialsRevisionProvider]) so it, and the image
/// loader that kept its first answer, carry them. Stops when the session
/// is disposed. Logs failure ids only, never values.
void _rereadCredentials(
  Ref ref,
  CredentialStore store,
  String serverId,
  RedactingLogger log,
) {
  final List<Duration> delays = ref.read(credentialRereadDelaysProvider);
  bool live = true;
  Timer? timer;
  ref.onDispose(() {
    live = false;
    timer?.cancel();
  });
  int attempt = 0;
  void next() {
    if (!live) return;
    if (attempt >= delays.length) {
      log.warn('Saved sign-in still unreadable; not retrying');
      return;
    }
    timer = Timer(delays[attempt++], () async {
      final Result<String?> key = await store.readApiKey(serverId);
      final Result<ProxySettings> proxy =
          await store.readProxySettings(serverId);
      if (!live) return;
      if (key.isOk && proxy.isOk) {
        ref.read(credentialsRevisionProvider.notifier).bump();
      } else {
        next();
      }
    });
  }

  next();
}

/// Connectivity of the active session (online / offline / reconnecting),
/// fed by request outcomes (O10). Online when no session is open.
class ConnectivityNotifier extends Notifier<ConnectivityState> {
  @override
  ConnectivityState build() {
    final ServerSession? session = ref.watch(serverSessionProvider).value;
    if (session == null) return ConnectivityState.online;
    final StreamSubscription<ConnectivityState> sub =
        session.connectivity.changes.listen((ConnectivityState s) {
      state = s;
    });
    ref.onDispose(sub.cancel);
    return session.connectivity.state;
  }
}

final NotifierProvider<ConnectivityNotifier, ConnectivityState>
    connectivityProvider =
    NotifierProvider<ConnectivityNotifier, ConnectivityState>(
        ConnectivityNotifier.new);

/// Builds [ServerCapabilities] for [session] from `version` + the schema
/// probe + `configuration` + a WebSocket probe (A8, ADR-10, D31). The probe
/// runs first, so `configuration` already goes out adapted to the server's
/// schema. A configuration answer with partial errors still yields
/// capabilities from what arrived.
Future<Result<ServerCapabilities>> loadServerCapabilities(
    ServerSession session, SubscriptionProbe probe,
    {String? apiKey}) async {
  final Result<SchemaProbeResult> schema =
      await session.run(session.schemaProbe.ensure);
  ServerVersionInfo? versionInfo;
  switch (schema) {
    case Ok<SchemaProbeResult>(:final value):
      versionInfo = value.version;
    case Err<SchemaProbeResult>(:final failure):
      return Err(failure);
  }
  if (versionInfo == null) {
    // The probe could not read the version; ask once more the usual way
    // so the failure (if any) is the one callers expect.
    final Result<ServerVersionInfo> version =
        await session.run(session.system.version);
    switch (version) {
      case Ok<ServerVersionInfo>(:final value):
        versionInfo = value;
      case Err<ServerVersionInfo>(:final failure):
        return Err(failure);
    }
  }
  final Result<ServerConfigSnapshot> config =
      await session.run(session.system.configuration);
  final ServerConfigSnapshot snapshot;
  switch (config) {
    case Ok<ServerConfigSnapshot>(:final value):
      snapshot = value;
    case Err<ServerConfigSnapshot>(
        failure: PartialDataFailure(partialData: final ServerConfigSnapshot p)
      ):
      snapshot = p;
    case Err<ServerConfigSnapshot>(:final failure):
      return Err(failure);
  }
  final bool ws = await probe.webSocketReachable(
    session.server.address,
    apiKey: apiKey,
    trustedCertSha256: session.server.trustedCertSha256,
    proxyHeaders: session.proxyHeaders,
  );
  if (session.isDisposed) return const Err(CancelledFailure());
  return Ok(ServerCapabilities.derive(
    version: versionInfo,
    config: snapshot,
    webSocketReachable: ws,
    schema: schema.valueOrNull?.snapshot,
  ));
}

/// Capabilities of the active session; null when no session is open.
final FutureProvider<Result<ServerCapabilities>?> capabilitiesProvider =
    FutureProvider<Result<ServerCapabilities>?>((Ref ref) async {
  final ServerSession? session = await ref.watch(serverSessionProvider.future);
  if (session == null) return null;
  final String? key =
      (await ref.read(credentialStoreProvider).readApiKey(session.server.id))
          .valueOrNull;
  final Result<ServerCapabilities> caps = await loadServerCapabilities(
      session, ref.read(subscriptionProbeProvider),
      apiKey: key);
  final ServerCapabilities? loaded = caps.valueOrNull;
  if (loaded != null && !session.isDisposed) {
    // D222: what proves this is the same Stash if its address is edited.
    unawaited(rememberServerIdentity(
      ref,
      session.server.id,
      ServerIdentityTarget(
        address: session.server.address,
        apiKey: key,
        proxyHeaders: session.proxyHeaders,
        trustedCertSha256: session.server.trustedCertSha256,
      ),
    ));
  }
  if (loaded != null) {
    // Kept per server so the next start draws the right scale at once.
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    final Object wire = loaded.ratingSystem.toWire();
    unawaited(queueSnapshotWrite(
      store,
      _ratingSystemSnapshot,
      session.server.id,
      () => store.write(_ratingSystemSnapshot, session.server.id, wire),
    ));
  }
  return caps;
});

/// Snapshot name of the last known rating system of a server.
const String _ratingSystemSnapshot = ratingSystemSnapshotName;

/// The last rating system seen for the active server on an earlier start
/// (null: none kept, or no server).
final FutureProvider<RatingSystem?> cachedRatingSystemProvider =
    FutureProvider<RatingSystem?>((Ref ref) async {
  final String? id = ref.watch(activeServerProvider)?.id;
  if (id == null) return null;
  final Object? json =
      await ref.read(jsonSnapshotStoreProvider).read(_ratingSystemSnapshot, id);
  return json is Map ? RatingSystemWire.fromWire(json) : null;
});

/// A rating system read after the capabilities, for one server: the
/// Settings screen's fresh configuration (an in-app change of Settings >
/// Interface > Rating applies at once). [basis] is the capabilities it
/// was read against; a newer capabilities load wins over it.
typedef LearnedRatingSystem = ({
  String serverId,
  RatingSystem system,
  ServerCapabilities? basis,
});

class LearnedRatingSystemController extends Notifier<LearnedRatingSystem?> {
  @override
  LearnedRatingSystem? build() => null;

  /// Records [system] as the current one of [serverId] and keeps it for
  /// the next start.
  void learn(String serverId, RatingSystem system) {
    final ServerCapabilities? basis =
        ref.read(capabilitiesProvider).value?.valueOrNull;
    state = (serverId: serverId, system: system, basis: basis);
    final JsonSnapshotStore store = ref.read(jsonSnapshotStoreProvider);
    final Object wire = system.toWire();
    unawaited(queueSnapshotWrite(
      store,
      _ratingSystemSnapshot,
      serverId,
      () => store.write(_ratingSystemSnapshot, serverId, wire),
    ));
  }
}

final NotifierProvider<LearnedRatingSystemController, LearnedRatingSystem?>
    learnedRatingSystemProvider =
    NotifierProvider<LearnedRatingSystemController, LearnedRatingSystem?>(
  LearnedRatingSystemController.new,
);

/// The server's rating system (`ui.ratingSystemOptions`: stars with a
/// precision, or decimal; R22, H12, D153 Q1 C). In order: a fresher read
/// from the Settings screen, the live capabilities, the one kept from the
/// last start of this server, then the web UI's default (whole stars).
final Provider<RatingSystem> ratingSystemProvider = Provider<RatingSystem>(
  (Ref ref) {
    final ServerCapabilities? live =
        ref.watch(capabilitiesProvider).value?.valueOrNull;
    final LearnedRatingSystem? learned = ref.watch(learnedRatingSystemProvider);
    if (learned != null && identical(learned.basis, live)) {
      final String? id = ref.watch(activeServerProvider)?.id;
      if (id == learned.serverId) return learned.system;
    }
    if (live != null) return live.ratingSystem;
    return ref.watch(cachedRatingSystemProvider).value ?? const RatingSystem();
  },
);
