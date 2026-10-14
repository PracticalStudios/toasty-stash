import 'dart:async';

import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/offline/connectivity.dart' show isConnectivityFailure;
import '../../core/result.dart';
import '../models/server_info.dart';
import '__generated/operations/system.graphql.dart';
import 'query_runner.dart';
import 'schema_compat.dart';
import 'schema_snapshot.dart';
import 'schema_snapshot_store.dart';

/// Context entry that sends a request past [SchemaCompatLink] untouched
/// (the probe's own requests).
class SchemaCompatBypass extends ContextEntry {
  const SchemaCompatBypass();

  @override
  List<Object?> get fieldsForEquality => const <Object?>[];
}

/// What the probe learned about a server.
class SchemaProbeResult {
  const SchemaProbeResult(this.version, this.snapshot, this.compat);

  /// Null when the server's `version` answer could not be read.
  final ServerVersionInfo? version;

  /// Null when the introspection answer could not be read; the app then
  /// sends documents unchanged.
  final SchemaSnapshot? snapshot;
  final SchemaCompat? compat;
}

/// The schema probe of one session (D31, COMPAT-RANGE §3.1): one `version`
/// read, then one introspection query unless a snapshot for this server,
/// version and build hash is already cached. [ensure] runs it once; every
/// caller (the compat link, the capability loader) shares the answer.
///
/// A server that answers but not as expected (no introspection, unreadable
/// version) is remembered as "no snapshot": documents go out unchanged. A
/// server that cannot be reached is not remembered; the probe is tried
/// again after [retryAfter], and until then requests go out unchanged
/// instead of each waiting for another failing probe.
///
/// Also keeps the sort keys the server refused this session ("invalid
/// sort"), which the Browse sort menu hides.
class SchemaProbe {
  SchemaProbe({
    required this.serverId,
    required this.client,
    RedactingLogger? log,
    this.retryAfter = const Duration(seconds: 20),
    DateTime Function()? clock,
    this.store,
  }) : _log = log ?? logger,
       _clock = clock ?? DateTime.now;

  final String serverId;

  /// The session's GraphQL client (late-bound: the client's own link
  /// chain holds this probe).
  final GraphQLClient Function() client;
  final RedactingLogger _log;
  final Duration retryAfter;
  final DateTime Function() _clock;

  /// On-disk snapshots (B2-8): a cold start reuses the stored answer for
  /// the same server, version and build hash instead of introspecting.
  final SchemaSnapshotStore? store;

  Future<Result<SchemaProbeResult>>? _running;
  SchemaProbeResult? _done;

  /// Bumped each time [revalidate] drops an answer for a changed server
  /// (R10): a result of an older generation is not kept.
  int _generation = 0;
  int get generation => _generation;
  ({DateTime at, Failure failure})? _failed;

  /// The finished probe, or null while it has not completed.
  SchemaProbeResult? get current => _done;

  /// `entity:key` of each sort key the server refused this session, to
  /// the key sent in its place (null: no sort, the server's own order).
  final Map<String, String?> _invalidSorts = <String, String?>{};

  /// `entity:key` sort keys the server refused this session.
  Set<String> get invalidSorts => Set<String>.unmodifiable(_invalidSorts.keys);

  bool isSortRefused(String entity, String key) =>
      _invalidSorts.containsKey('$entity:$key');

  /// The sort key the server is sent instead of the refused [key] (null:
  /// no sort, the server's own order). Only meaningful when
  /// [isSortRefused].
  String? sortUsedInstead(String entity, String key) =>
      _invalidSorts['$entity:$key'];

  void markInvalidSort(String entity, String key, {String? usedInstead}) {
    final String id = '$entity:$key';
    if (_invalidSorts.containsKey(id)) return;
    _invalidSorts[id] = usedInstead;
    _log.warn(
      'Server refused sort "$key" for $entity; '
      'using ${usedInstead ?? 'its default order'}',
    );
  }

  /// Snapshots by `serverId|version|hash`, shared by every session of this
  /// process. At most [_maxCached] (one per server version seen).
  static final Map<String, SchemaSnapshot> _cache = <String, SchemaSnapshot>{};
  static const int _maxCached = 8;

  /// Drops every cached snapshot (tests).
  static void clearCache() => _cache.clear();

  /// R10: [info] is what the server reports now (a reconnect's `version`
  /// read). The same version and build hash as the finished probe: nothing
  /// happens (O(1), no request). A different one (upgrade or downgrade at
  /// the same address): the remembered answer, the retry wait and the
  /// refused sort keys are dropped together and the probe runs again for
  /// the new build, reusing [info] (no second `version` read) and a stored
  /// snapshot for that build when there is one, else one introspection
  /// (O(T) for T schema types). Every later [ensure] (the compat link, the
  /// capability loader, subscriptions) gets the new answer, whose
  /// [SchemaCompat] prepares documents afresh. Returns whether the server
  /// changed.
  Future<bool> revalidate(ServerVersionInfo info) async {
    final SchemaProbeResult? done = _done;
    if (done == null) {
      // The first probe never finished (offline at start): adopt the
      // reconnect's version read and probe now instead of waiting for the
      // next `ensure` past `retryAfter`. An in-flight probe keeps running.
      if (_running != null) return false;
      _generation++;
      _failed = null;
      // Sort keys the server refused this session stay remembered (they
      // come from real refusals, not from the probe).
      await _start(known: info);
      return true;
    }
    final ServerVersionInfo? had = done.version;
    if (had != null && had.version == info.version && had.hash == info.hash) {
      return false;
    }
    _log.info(
      'Server changed from ${had?.version ?? 'unknown'} to ${info.version}; '
      'probing its schema again',
    );
    _generation++;
    _done = null;
    _failed = null;
    _running = null;
    _invalidSorts.clear();
    await _start(known: info);
    return true;
  }

  Future<Result<SchemaProbeResult>> ensure() {
    final SchemaProbeResult? done = _done;
    if (done != null) return Future<Result<SchemaProbeResult>>.value(Ok(done));
    final ({DateTime at, Failure failure})? failed = _failed;
    if (_running == null &&
        failed != null &&
        _clock().difference(failed.at) < retryAfter) {
      return Future<Result<SchemaProbeResult>>.value(Err(failed.failure));
    }
    return _running ?? _start();
  }

  Future<Result<SchemaProbeResult>> _start({ServerVersionInfo? known}) {
    final int generation = _generation;
    late final Future<Result<SchemaProbeResult>> started;
    started = _probe(known: known).then((Result<SchemaProbeResult> r) {
      // A newer [revalidate] replaced this run: its answer is not kept.
      if (generation != _generation) return r;
      if (identical(_running, started)) _running = null;
      switch (r) {
        case Ok<SchemaProbeResult>(:final value):
          _done = value;
          _failed = null;
        case Err<SchemaProbeResult>(:final failure):
          _failed = (at: _clock(), failure: failure);
      }
      return r;
    });
    return _running = started;
  }

  static final Context _bypass = Context.fromList(const <ContextEntry>[
    SchemaCompatBypass(),
  ]);

  Future<Result<SchemaProbeResult>> _probe({ServerVersionInfo? known}) async {
    final Result<ServerVersionInfo> version = known != null
        ? Ok<ServerVersionInfo>(known)
        : await runTypedOperation(
            log: _log,
            send: (FetchPolicy fetch, ErrorPolicy errors) =>
                client().query$Version(
                  Options$Query$Version(
                    fetchPolicy: fetch,
                    errorPolicy: errors,
                    context: _bypass,
                  ),
                ),
            map: (Query$Version q) => ServerVersionInfo(
              version: q.version.version,
              hash: q.version.hash,
              buildTime: q.version.build_time,
            ),
          );
    final ServerVersionInfo info;
    switch (version) {
      case Ok<ServerVersionInfo>(:final value):
        info = value;
      case Err<ServerVersionInfo>(:final failure):
        if (_unreachable(failure)) return Err(failure);
        _log.warn(
          'Schema probe: unreadable version (${failure.id}); '
          'sending documents unchanged',
        );
        return const Ok(SchemaProbeResult(null, null, null));
    }
    final String key = '$serverId|${info.version}|${info.hash}';
    SchemaSnapshot? snapshot = _cache[key];
    if (snapshot == null && store != null) {
      snapshot = await store!.read(serverId, info.version ?? '', info.hash);
      if (snapshot != null) _remember(key, snapshot);
    }
    if (snapshot == null) {
      final Result<SchemaSnapshot> fetched = await runTypedOperation(
        log: _log,
        send: (FetchPolicy fetch, ErrorPolicy errors) => client().query(
          QueryOptions<Map<String, dynamic>>(
            document: probeDocument,
            operationName: probeOperationName,
            fetchPolicy: fetch,
            errorPolicy: errors,
            context: _bypass,
            parserFn: (Map<String, dynamic> d) => d,
          ),
        ),
        map: (Map<String, dynamic> data) => SchemaSnapshot.fromIntrospection(
          data['__schema'] as Map<String, dynamic>,
        ),
      );
      switch (fetched) {
        case Ok<SchemaSnapshot>(:final value):
          snapshot = value;
          _remember(key, value);
          await store?.write(serverId, info.version ?? '', info.hash, value);
        case Err<SchemaSnapshot>(:final failure):
          // Transport problems are retried on the next request; a server
          // that refuses introspection is used with unchanged documents.
          if (_unreachable(failure)) return Err(failure);
          _log.warn(
            'Schema probe failed (${failure.id}); '
            'sending documents unchanged',
          );
      }
    }
    return Ok(
      SchemaProbeResult(
        info,
        snapshot,
        snapshot == null ? null : SchemaCompat(snapshot),
      ),
    );
  }

  static void _remember(String key, SchemaSnapshot snapshot) {
    if (_cache.length >= _maxCached) _cache.remove(_cache.keys.first);
    _cache[key] = snapshot;
  }

  static bool _unreachable(Failure f) =>
      isConnectivityFailure(f) || f is CancelledFailure;
}
