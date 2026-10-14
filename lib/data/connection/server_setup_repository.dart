import 'dart:async';
import 'dart:io' show HandshakeException, TlsException;

import 'package:gql/ast.dart';
import 'package:http/http.dart' as http;

import '../../core/logging.dart';
import '../../core/offline/connectivity.dart';
import '../../core/offline/mutation_guard.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/server_setup.graphql.dart';
import '../graphql/__generated/schema/types/config.graphql.dart';
import '../graphql/__generated/schema/types/job.graphql.dart';
import '../graphql/__generated/schema/types/metadata.graphql.dart';
import '../graphql/failure_mapper.dart';
import '../graphql/stash_client.dart' show NoRedirectHttpClient;
import 'proxy_settings.dart';
import 'raw_graphql.dart';
import 'server_address.dart';
import 'server_setup_models.dart';
import 'tls_trust.dart';

/// How to reach a server that is not saved yet: the address, the key the
/// connection check succeeded with, and the pinned certificate.
typedef ServerAccess = ({
  ServerAddress address,
  String? apiKey,
  String? trustedCertSha256,
});

/// Talks to a Stash server's own setup and migration operations (P5.6,
/// rows A6/A7): `systemStatus`, `directory`, `setup`, `migrate`,
/// `downloadFFMpeg`, `findJob`. Runs before a session exists, with the
/// same trust hook and `ApiKey` rules as the connection check.
///
/// Writes go through a [MutationGuard] (D12/O10): once a request finds the
/// server unreachable, `setup`/`migrate`/`downloadFFMpeg` are refused
/// without being sent until a read reaches it again.
class ServerSetupRepository {
  ServerSetupRepository({
    ServerHttpClientFactory? httpClientFactory,
    this.timeout = const Duration(seconds: 15),
    this.setupTimeout = const Duration(minutes: 3),
    this.pollInterval = const Duration(milliseconds: 750),
    this.maxPollFailures = 20,
    this.proxyHeaders = ProxyHeaders.none,
  }) : _httpClientFactory = httpClientFactory ?? createServerHttpClient;

  final ServerHttpClientFactory _httpClientFactory;
  final Duration timeout;

  /// Reverse-proxy headers (D115) sent to their own origin.
  final ProxyHeaders proxyHeaders;

  /// A repository sending [headers] too; this one when there are none (so
  /// an injected fake keeps answering). Keep the result for the whole
  /// flow: its reachability state belongs to it.
  ServerSetupRepository withProxy(ProxyHeaders headers) =>
      headers.isEmpty && proxyHeaders.isEmpty
      ? this
      : ServerSetupRepository(
          httpClientFactory: _httpClientFactory,
          timeout: timeout,
          setupTimeout: setupTimeout,
          pollInterval: pollInterval,
          maxPollFailures: maxPollFailures,
          proxyHeaders: headers,
        );

  /// `setup` creates the database before it answers.
  final Duration setupTimeout;
  final Duration pollInterval;

  /// Consecutive failed job polls before the job is reported lost.
  final int maxPollFailures;

  final ConnectivityTracker _connectivity = ConnectivityTracker();

  /// False after a request found the server unreachable.
  bool get writesAllowed => _connectivity.isOnline;

  // -------------------------------------------------------------------------
  // Reads.
  // -------------------------------------------------------------------------

  Future<Result<ServerSetupStatus>> status(ServerAccess access) =>
      _connectivity.track(() async {
        final Result<Map<String, dynamic>> r = await _post(
          access,
          documentNodeQueryServerSetupStatus,
        );
        return r.flatMap(_parseStatus);
      });

  /// Sub-folders of [path] on the server; null lists its home folder.
  Future<Result<ServerDirectory>> directory(
    ServerAccess access,
    String? path,
  ) => _connectivity.track(() async {
    final Result<Map<String, dynamic>> r = await _post(
      access,
      documentNodeQueryServerSetupDirectory,
      variables: Variables$Query$ServerSetupDirectory(
        path: (path == null || path.isEmpty) ? null : path,
      ).toJson(),
    );
    return r.flatMap((Map<String, dynamic> data) {
      final Query$ServerSetupDirectory$directory d =
          Query$ServerSetupDirectory.fromJson(data).directory;
      final String? parent = d.parent;
      return Ok(
        ServerDirectory(
          path: d.path,
          // Stash reports `X:.` / `.` above a root; there is nothing there.
          parent: parent == null || parent == d.path || parent.endsWith('.')
              ? null
              : parent,
          directories: d.directories,
        ),
      );
    });
  });

  /// One reading of job [id]; null when the server no longer knows it.
  Future<Result<ServerJobProgress?>> job(ServerAccess access, String id) =>
      _connectivity.track(() async {
        final Result<Map<String, dynamic>> r = await _post(
          access,
          documentNodeQueryServerSetupFindJob,
          variables: Variables$Query$ServerSetupFindJob(id: id).toJson(),
        );
        return r.flatMap((Map<String, dynamic> data) {
          final Query$ServerSetupFindJob$findJob? j =
              Query$ServerSetupFindJob.fromJson(data).findJob;
          if (j == null) return const Ok<ServerJobProgress?>(null);
          return Ok<ServerJobProgress?>(
            ServerJobProgress(
              state: switch (j.status) {
                Enum$JobStatus.READY => ServerJobState.queued,
                Enum$JobStatus.RUNNING ||
                Enum$JobStatus.STOPPING => ServerJobState.running,
                Enum$JobStatus.FINISHED => ServerJobState.finished,
                Enum$JobStatus.FAILED => ServerJobState.failed,
                Enum$JobStatus.CANCELLED => ServerJobState.cancelled,
                Enum$JobStatus.$unknown => ServerJobState.running,
              },
              progress: j.progress,
              subTasks: j.subTasks ?? const <String>[],
              description: j.description,
              error: (j.error?.isEmpty ?? true) ? null : j.error,
            ),
          );
        });
      });

  /// Polls job [id] until it is done. A job the server forgot is reported
  /// as finished (the caller re-reads the status to confirm). After
  /// [maxPollFailures] failed polls in a row the stream ends with an error
  /// carrying the last [Failure].
  Stream<ServerJobProgress> watchJob(ServerAccess access, String id) async* {
    int failures = 0;
    while (true) {
      final Result<ServerJobProgress?> r = await job(access, id);
      switch (r) {
        case Ok<ServerJobProgress?>(:final value):
          failures = 0;
          if (value == null) {
            yield const ServerJobProgress(state: ServerJobState.finished);
            return;
          }
          yield value;
          if (value.isDone) return;
        case Err<ServerJobProgress?>(:final failure):
          if (++failures >= maxPollFailures) throw failure;
      }
      await Future<void>.delayed(pollInterval);
    }
  }

  // -------------------------------------------------------------------------
  // Writes (blocked while the server is unreachable).
  // -------------------------------------------------------------------------

  /// Runs the server's first-run setup with [plan].
  Future<Result<void>> setup(ServerAccess access, ServerSetupPlan plan) =>
      MutationGuard(_connectivity).run(() async {
        final Input$SetupInput input = Input$SetupInput(
          configLocation: plan.configLocation,
          stashes: <Input$StashConfigInput>[
            for (final LibraryFolder f in plan.folders)
              Input$StashConfigInput(
                path: f.path,
                excludeVideo: f.excludeVideo,
                excludeImage: f.excludeImage,
              ),
          ],
          sfwContentMode: plan.sfwContentMode,
          databaseFile: plan.databaseFile.trim(),
          generatedLocation: plan.generatedLocation.trim(),
          cacheLocation: plan.cacheLocation.trim(),
          storeBlobsInDatabase: plan.storeBlobsInDatabase,
          blobsLocation: plan.storeBlobsInDatabase
              ? ''
              : plan.blobsLocation.trim(),
        );
        final Result<Map<String, dynamic>> r = await _post(
          access,
          documentNodeMutationServerSetup,
          variables: Variables$Mutation$ServerSetup(input: input).toJson(),
          timeout: setupTimeout,
        );
        return r.flatMap((Map<String, dynamic> data) {
          final bool ok = Mutation$ServerSetup.fromJson(data).setup;
          return ok
              ? const Ok<void>(null)
              : const Err<void>(
                  UnknownFailure('The server did not finish the setup'),
                );
        });
      });

  /// Starts the schema migration; returns the job id. An empty
  /// [backupPath] skips the backup.
  Future<Result<String>> migrate(ServerAccess access, String backupPath) =>
      MutationGuard(_connectivity).run(() async {
        final Result<Map<String, dynamic>> r = await _post(
          access,
          documentNodeMutationServerMigrate,
          variables: Variables$Mutation$ServerMigrate(
            input: Input$MigrateInput(backupPath: backupPath.trim()),
          ).toJson(),
        );
        return r.flatMap(
          (Map<String, dynamic> data) =>
              Ok(Mutation$ServerMigrate.fromJson(data).migrate),
        );
      });

  /// Starts the server's ffmpeg/ffprobe download; returns the job id.
  Future<Result<String>> downloadFFMpeg(ServerAccess access) =>
      MutationGuard(_connectivity).run(() async {
        final Result<Map<String, dynamic>> r = await _post(
          access,
          documentNodeMutationServerDownloadFFMpeg,
        );
        return r.flatMap(
          (Map<String, dynamic> data) =>
              Ok(Mutation$ServerDownloadFFMpeg.fromJson(data).downloadFFMpeg),
        );
      });

  // -------------------------------------------------------------------------
  // Internals.
  // -------------------------------------------------------------------------

  Result<ServerSetupStatus> _parseStatus(Map<String, dynamic> data) {
    final Query$ServerSetupStatus q = Query$ServerSetupStatus.fromJson(data);
    final Query$ServerSetupStatus$systemStatus s = q.systemStatus;
    final Query$ServerSetupStatus$configuration$general g =
        q.configuration.general;
    return Ok(
      ServerSetupStatus(
        status: switch (s.status) {
          Enum$SystemStatusEnum.SETUP => ServerSystemStatus.setup,
          Enum$SystemStatusEnum.NEEDS_MIGRATION =>
            ServerSystemStatus.needsMigration,
          Enum$SystemStatusEnum.OK => ServerSystemStatus.ok,
          Enum$SystemStatusEnum.$unknown => ServerSystemStatus.unknown,
        },
        appSchema: s.appSchema,
        databaseSchema: s.databaseSchema,
        databasePath: s.databasePath ?? '',
        configPath: s.configPath ?? '',
        os: s.os,
        workingDir: s.workingDir,
        homeDir: s.homeDir,
        ffmpegPath: s.ffmpegPath ?? '',
        ffprobePath: s.ffprobePath ?? '',
        fixedDatabasePath: s.status == Enum$SystemStatusEnum.SETUP
            ? g.databasePath
            : '',
        fixedGeneratedPath: s.status == Enum$SystemStatusEnum.SETUP
            ? g.generatedPath
            : '',
        fixedCachePath: s.status == Enum$SystemStatusEnum.SETUP
            ? g.cachePath
            : '',
        fixedBlobsPath: s.status == Enum$SystemStatusEnum.SETUP
            ? g.blobsPath
            : '',
      ),
    );
  }

  /// One POST; GraphQL errors, HTTP errors and transport errors become a
  /// typed [Failure]. Server error text is kept (the steps show it) but
  /// only logged redacted.
  Future<Result<Map<String, dynamic>>> _post(
    ServerAccess access,
    DocumentNode document, {
    Map<String, dynamic> variables = const <String, dynamic>{},
    Duration? timeout,
  }) async {
    final ServerAddress address = access.address;
    // Never follow a redirect: the ApiKey header would travel with it (E2).
    final http.Client client = NoRedirectHttpClient(
      _httpClientFactory(
        trust: trustFor(address.base, access.trustedCertSha256),
      ),
    );
    final String? key = access.apiKey;
    final Map<String, String> proxy =
        proxyHeaders.forUrl(address.graphqlEndpoint);
    try {
      final RawGraphQLResponse r = await postGraphQL(
        client: client,
        endpoint: address.graphqlEndpoint,
        document: document,
        variables: variables,
        headers: <String, String>{
          ...proxy,
          if (key != null && key.isNotEmpty) 'ApiKey': key,
        },
        timeout: timeout ?? this.timeout,
      );
      final ProxyFailure? refused = proxyRefusalOf(
        status: r.statusCode,
        headers: r.headers,
        requestUrl: address.graphqlEndpoint,
        proxyHeadersSent: proxy.isNotEmpty,
        graphQLBody: r.isJson,
      );
      if (refused != null) return Err(refused);
      if (r.statusCode == 401) return const Err(AuthFailure());
      if (r.statusCode == 403) return const Err(ForbiddenFailure());
      if (r.errorMessages.isNotEmpty) {
        final String message = r.errorMessages.join('; ');
        logger.warn('Server setup request failed: ${logger.redact(message)}');
        return Err(GraphQLValidationFailure(message));
      }
      if (r.statusCode < 200 || r.statusCode >= 300 || r.data == null) {
        return Err(UnknownFailure('Server answered HTTP ${r.statusCode}'));
      }
      return Ok(r.data!);
    } on HandshakeException catch (e) {
      return Err(TlsFailure('TLS/certificate error', e));
    } on TlsException catch (e) {
      return Err(TlsFailure('TLS/certificate error', e));
    } catch (e) {
      return Err(mapGraphQLFailure(e));
    } finally {
      client.close();
    }
  }
}

extension on Result<Map<String, dynamic>> {
  /// Maps the data with [f]; a parse error becomes an [UnknownFailure].
  Result<T> flatMap<T>(Result<T> Function(Map<String, dynamic> data) f) =>
      switch (this) {
        Ok<Map<String, dynamic>>(:final value) => _guard(() => f(value)),
        Err<Map<String, dynamic>>(:final failure) => Err<T>(failure),
      };

  Result<T> _guard<T>(Result<T> Function() f) {
    try {
      return f();
    } catch (e) {
      return Err<T>(
        UnknownFailure('The server answered in an unexpected way', e),
      );
    }
  }
}
