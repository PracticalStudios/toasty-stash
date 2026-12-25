import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;

import '../../core/logging.dart';
import '../../core/offline/cached_read.dart';
import '../../core/offline/connectivity.dart';
import '../../core/offline/mutation_guard.dart';
import '../../core/offline/quiet_retry.dart';
import '../../core/result.dart';
import '../../data/connection/proxy_settings.dart';
import '../../data/connection/stash_server.dart';
import '../../data/connection/tls_trust.dart';
import '../../data/graphql/failure_mapper.dart';
import '../../data/graphql/foreground_traffic.dart';
import '../../data/graphql/schema_compat_link.dart';
import '../../data/graphql/schema_probe.dart';
import '../../data/graphql/schema_snapshot_store.dart';
import '../../data/graphql/stash_client.dart';
import '../../data/models/server_info.dart';
import '../../data/repos/entities/entity_repositories.dart';
import '../../data/repos/feed_repository.dart' show FeedRepository;
import '../../data/repos/system_repository.dart';
import '../../features/browse/domain/filter_entity.dart';
import '../../features/browse/domain/sort.dart';

/// A value produced by the session with id [sessionId].
class SessionTagged<T> {
  const SessionTagged(this.sessionId, this.value);
  final String sessionId;
  final T value;
}

/// Everything that talks to exactly one server (ARCHITECTURE §3): the
/// GraphQL client, its HTTP client (with the server's own trust hook),
/// connectivity tracking, and repositories.
///
/// Provided through Riverpod scope — never a global. Switching servers
/// disposes the old session: its HTTP client is closed (aborting in-flight
/// requests) and every response that finishes afterwards is dropped as
/// [CancelledFailure].
class ServerSession {
  ServerSession({
    required this.server,
    required String? apiKey,
    required this.sessionId,
    this.proxyHeaders = ProxyHeaders.none,
    ServerHttpClientFactory? httpClientFactory,
    GraphQLClient Function(http.Client httpClient)? clientBuilder,
    RedactingLogger? log,
    SchemaSnapshotStore? schemaSnapshotStore,
    this.credentialsUnread = false,
    this.keyWithheld = false,
  }) : connectivity = ConnectivityTracker(),
       log = log ?? logger {
    final CertificateTrustHook trust =
        trustFor(server.address.base, server.trustedCertSha256);
    _httpClient = (httpClientFactory ?? createServerHttpClient)(
      trust: trust,
      // D246 Q5: remembers a certificate the session refused, so a TLS
      // failure can name the change. Never widens trust.
      onRejectedCertificate: (CertificateInfo c) {
        if (!trust.trustsRejectedCertificate(c)) _refusedCertificate = true;
      },
    );
    final String key = apiKey ?? '';
    schemaProbe = SchemaProbe(
      serverId: server.id,
      client: () => client,
      log: this.log,
      store: schemaSnapshotStore,
    );
    client = clientBuilder?.call(_httpClient) ??
        createStashClient(
          endpoint: server.address.graphqlEndpoint,
          apiKeyProvider: () => key,
          allowedOrigins: server.allOrigins,
          proxyHeaders: proxyHeaders,
          httpClient: _httpClient,
          log: this.log,
          compatLink: SchemaCompatLink(
            schemaProbe,
            log: this.log,
            fallbackSorts: fallbackSortKeys,
          ),
          foreground: foregroundTraffic,
          backgroundOperations: FeedRepository.backgroundOperations,
        );
    mutationGuard = MutationGuard(connectivity);
    system = SystemRepository(client, log: this.log);
    entities = EntityRepositories(client, server.address, log: this.log);
    // D57.7–8: while the server can't be reached, a quiet version read
    // retries with backoff; its answer flips the state back to online.
    quietRetry = QuietRetry(
      connectivity,
      probe: () => run<ServerVersionInfo>(system.version),
    );
  }

  final StashServer server;

  /// A key or proxy read failed (timeout or other error), as opposed to
  /// "no key stored": the session's sign-in was never read (D223).
  final bool credentialsUnread;

  /// Round 5 (rule B): the session's address may not receive the key (it is
  /// marked "not this server", or private and not eligible here), so the
  /// session was opened without it and no other consumer (capabilities, images,
  /// player relay, live subscriptions, export) may read and send it either.
  final bool keyWithheld;

  /// The server's reverse-proxy headers (D115), bound to its origin: every
  /// request path of this session (GraphQL, images, exports, the media
  /// relay, WebSocket subscriptions and probe) adds them per request and
  /// per redirect hop through [ProxyHeaders.forUrl].
  final ProxyHeaders proxyHeaders;

  /// Sort key sent in place of one the server refused ("invalid sort"),
  /// per entity: each Browse kind's default sort (D31).
  static final Map<String, String> fallbackSortKeys = <String, String>{
    for (final MapEntry<FilterEntity, SortSpec> e
        in SortCatalog.defaults.entries)
      e.key.name: e.value.key,
  };

  /// Unique per opened session (server id + open counter). Results tagged
  /// with an older id are stale.
  final String sessionId;

  late final http.Client _httpClient;
  final ConnectivityTracker connectivity;

  /// The server showed a certificate this session does not trust (a
  /// pinned one that no longer matches, or one the system refuses).
  bool _refusedCertificate = false;

  /// Logger for this session; the app-wide default unless injected.
  final RedactingLogger log;
  late final GraphQLClient client;

  /// The screens' GraphQL requests in flight (not the index's own reads):
  /// the For you build waits for it to be idle before its next page
  /// (first-load fix). Counts nothing for a client from [clientBuilder].
  final ForegroundTraffic foregroundTraffic = ForegroundTraffic();

  /// The server's schema, probed once per session (D31); drives the
  /// schema-compat link and the capability flags.
  late final SchemaProbe schemaProbe;
  late final MutationGuard mutationGuard;

  /// Quiet background reconnect while the server is unreachable (D57.7–8).
  late final QuietRetry quietRetry;
  late final SystemRepository system;

  /// Read repositories for the eight browsable entities plus saved filters,
  /// all bound to this server's client and media origin.
  late final EntityRepositories entities;

  bool _disposed = false;
  bool get isDisposed => _disposed;

  /// Runs a read through connectivity tracking. A response arriving after
  /// [dispose] is replaced by [CancelledFailure] and never reaches callers.
  Future<Result<T>> run<T>(Future<Result<T>> Function() request) async {
    if (_disposed) return Err<T>(const CancelledFailure());
    Result<T> result;
    try {
      result = await connectivity.track(request);
    } catch (e) {
      result = Err<T>(
          _disposed ? const CancelledFailure() : mapGraphQLFailure(e, log: log));
    }
    if (_disposed) {
      log.debug('Dropped a response from closed session $sessionId');
      return Err<T>(const CancelledFailure());
    }
    // D246 Q5: a TLS failure after a refused certificate is a changed
    // certificate; screens offer Review certificate for it.
    if (result case Err<T>(failure: final TlsFailure failure)
        when _refusedCertificate && failure is! CertificateChangedFailure) {
      return Err<T>(
        CertificateChangedFailure('The server certificate changed', failure),
      );
    }
    return result;
  }

  /// Last good answer per read (operation + variables) for this session:
  /// O10 cached reads. LRU, [readCacheEntries] answers at most.
  final MemoryReadCache<Object?> readCache =
      MemoryReadCache<Object?>(maxEntries: readCacheEntries);

  /// Answers kept by [readCache] (detail pages, list pages, shelves).
  static const int readCacheEntries = 256;

  /// [run] with the O10 cached-read policy ([readWithCache]): the network
  /// is always asked first; when it can't be reached (offline, timeout,
  /// DNS) the last answer for [key] is returned instead, shown without any
  /// offline notice (D57.7–8) while [quietRetry] waits for the server. Any
  /// other failure is returned as is. [key] names the
  /// operation and its variables.
  Future<Result<T>> runCached<T>(
      String key, Future<Result<T>> Function() request) async {
    final Result<CachedValue<Object?>> r = await readWithCache<Object?>(
      key: key,
      cache: readCache,
      fetch: () async => (await run<T>(request)).map((T v) => v as Object?),
    );
    if (_disposed) return Err<T>(const CancelledFailure());
    return r.map((CachedValue<Object?> c) => c.value as T);
  }

  /// Runs a write the user started. It is always sent (D57.7–8: the server
  /// may be back before the quiet retry noticed); a failure comes back as
  /// is, never a faked success. Dropped like [run] after [dispose].
  Future<Result<T>> mutate<T>(Future<Result<T>> Function() mutation) async {
    if (_disposed) return Err<T>(const CancelledFailure());
    return run<T>(mutation);
  }

  /// [run] with the result tagged by this session's id, for callers that
  /// hold results across frames and must reject stale ones.
  Future<SessionTagged<Result<T>>> runTagged<T>(
          Future<Result<T>> Function() request) async =>
      SessionTagged<Result<T>>(sessionId, await run(request));

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    quietRetry.dispose();
    _httpClient.close();
    connectivity.dispose();
  }
}

/// Accepts [tagged] only when it came from [current]; otherwise the value
/// is stale (server switched) and [CancelledFailure] is returned.
Result<T> acceptIfCurrent<T>(
    SessionTagged<Result<T>> tagged, ServerSession? current) {
  if (current == null ||
      current.isDisposed ||
      current.sessionId != tagged.sessionId) {
    return Err<T>(const CancelledFailure());
  }
  return tagged.value;
}
