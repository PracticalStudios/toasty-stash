import 'dart:async';
import 'dart:io';

import 'package:gql/ast.dart' show DocumentNode;
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/logging.dart';
import '../../core/result.dart';
import '../graphql/__generated/operations/admin/admin.graphql.dart';
import '../graphql/__generated/schema/types/job.graphql.dart';
import '../graphql/__generated/schema/types/logging.graphql.dart';
import '../graphql/graphql_ws_client.dart';
import '../graphql/query_runner.dart';
import '../models/admin/server_activity.dart';

/// Read-only server activity (P5.2, P5.3; rows H2 and H1 about): the job
/// queue, single jobs, the server log, the latest-release lookup, and the
/// two live streams (`jobsSubscribe`, `loggingSubscribe`).
///
/// Reads only. Starting and stopping tasks (D94, D105) go through
/// `ServerTasksRepository`, sent only by the app's `TaskRunner`.
/// Generated GraphQL types stay inside this file.
class AdminRepository {
  AdminRepository(this._client, {this.live, this.log});

  final GraphQLClient _client;

  /// WebSocket client for subscriptions; null when the session has none
  /// (the live streams then fail at once and callers poll).
  final GraphqlWsClient? live;

  /// Session logger (E21).
  final RedactingLogger? log;

  /// Jobs in the server's queue (waiting, running, stopping). The server
  /// answers null for an empty queue.
  Future<Result<List<ServerJob>>> jobQueue() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$AdminJobQueue(
          Options$Query$AdminJobQueue(fetchPolicy: fetch, errorPolicy: errors),
        ),
    map: (Query$AdminJobQueue q) => <ServerJob>[
      for (final Fragment$AdminJob j
          in q.jobQueue ?? const <Fragment$AdminJob>[])
        mapJob(j),
    ],
  );

  /// One job by id, including finished jobs the server still remembers;
  /// null once the server has forgotten it.
  Future<Result<ServerJob?>> findJob(String id) => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) => _client.query$AdminFindJob(
      Options$Query$AdminFindJob(
        variables: Variables$Query$AdminFindJob(id: id),
        fetchPolicy: fetch,
        errorPolicy: errors,
      ),
    ),
    map: (Query$AdminFindJob q) =>
        q.findJob == null ? null : mapJob(q.findJob!),
  );

  /// The server's recent log lines, oldest first (the server keeps only
  /// its last few dozen lines for this query).
  Future<Result<List<ServerLogLine>>> logs() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) => _client.query$AdminLogs(
      Options$Query$AdminLogs(fetchPolicy: fetch, errorPolicy: errors),
    ),
    map: (Query$AdminLogs q) => <ServerLogLine>[
      for (final Fragment$AdminLogEntry e in q.logs.reversed) mapLogLine(e),
    ],
  );

  /// Asks the server to look up the newest Stash release. The server makes
  /// that request; the app only talks to its own server.
  Future<Result<LatestServerRelease>> latestRelease() => runTypedOperation(
    log: log,
    send: (FetchPolicy fetch, ErrorPolicy errors) =>
        _client.query$AdminLatestVersion(
          Options$Query$AdminLatestVersion(
            fetchPolicy: fetch,
            errorPolicy: errors,
          ),
        ),
    map: (Query$AdminLatestVersion q) => LatestServerRelease(
      version: q.latestversion.version,
      shortHash: q.latestversion.shorthash,
      releaseDate: q.latestversion.release_date,
      url: q.latestversion.url,
    ),
  );

  /// Live job changes (`jobsSubscribe`).
  Stream<LiveEvent<JobUpdate>> jobUpdates() => _live<JobUpdate>(
    documentNodeSubscriptionAdminJobsSubscribe,
    'AdminJobsSubscribe',
    (Map<String, dynamic> data) {
      final Subscription$AdminJobsSubscribe$jobsSubscribe u =
          Subscription$AdminJobsSubscribe.fromJson(data).jobsSubscribe;
      return JobUpdate(switch (u.type) {
        Enum$JobStatusUpdateType.ADD => JobUpdateKind.added,
        Enum$JobStatusUpdateType.REMOVE => JobUpdateKind.removed,
        Enum$JobStatusUpdateType.UPDATE ||
        Enum$JobStatusUpdateType.$unknown => JobUpdateKind.updated,
      }, mapJob(u.job));
    },
  );

  /// Live log lines (`loggingSubscribe`), each event a batch, oldest first.
  Stream<LiveEvent<List<ServerLogLine>>> logUpdates() =>
      _live<List<ServerLogLine>>(
        documentNodeSubscriptionAdminLoggingSubscribe,
        'AdminLoggingSubscribe',
        (Map<String, dynamic> data) {
          final List<ServerLogLine> lines = <ServerLogLine>[
            for (final Fragment$AdminLogEntry e
                in Subscription$AdminLoggingSubscribe.fromJson(data)
                    .loggingSubscribe)
              mapLogLine(e),
          ];
          lines.sort(
            (ServerLogLine a, ServerLogLine b) => a.time.compareTo(b.time),
          );
          return lines;
        },
      );

  Stream<LiveEvent<T>> _live<T>(
    DocumentNode document,
    String operationName,
    T Function(Map<String, dynamic> data) map,
  ) {
    final GraphqlWsClient? ws = live;
    if (ws == null) {
      return Stream<LiveEvent<T>>.value(
        LiveFailed<T>(
          const CapabilityMissingFailure('Live updates unavailable'),
        ),
      );
    }
    final RedactingLogger l = log ?? logger;
    late final StreamController<LiveEvent<T>> out;
    StreamSubscription<Map<String, dynamic>>? sub;
    void fail(Failure f) {
      if (out.isClosed) return;
      out.add(LiveFailed<T>(f));
      unawaited(sub?.cancel());
      unawaited(out.close());
    }

    out = StreamController<LiveEvent<T>>(
      onListen: () {
        sub = ws
            .subscribe(
              document,
              operationName: operationName,
              onReady: () {
                if (!out.isClosed) out.add(LiveReady<T>());
              },
            )
            .listen(
              (Map<String, dynamic> data) {
                if (out.isClosed) return;
                final T value;
                try {
                  value = map(data);
                } catch (e) {
                  l.error(
                    '$operationName event did not match the operation',
                    e,
                  );
                  fail(UnknownFailure('Unexpected server event', e));
                  return;
                }
                out.add(LiveData<T>(value));
              },
              onError: (Object e) {
                l.debug('$operationName stopped: ${l.redact('$e')}');
                fail(_failureOf(e));
              },
              onDone: () =>
                  fail(const CapabilityMissingFailure('Live updates ended')),
            );
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  static Failure _failureOf(Object e) => switch (e) {
    GraphqlWsOperationError(:final String message) => GraphQLValidationFailure(
      message,
    ),
    SocketException() => OfflineFailure('Server unreachable', e),
    TimeoutException() => TimeoutFailure('Live updates timed out', e),
    _ => CapabilityMissingFailure('Live updates unavailable', e),
  };

  static ServerJob mapJob(Fragment$AdminJob j) => ServerJob(
    id: j.id,
    status: switch (j.status) {
      Enum$JobStatus.READY => ServerJobStatus.ready,
      Enum$JobStatus.RUNNING => ServerJobStatus.running,
      Enum$JobStatus.FINISHED => ServerJobStatus.finished,
      Enum$JobStatus.STOPPING => ServerJobStatus.stopping,
      Enum$JobStatus.CANCELLED => ServerJobStatus.cancelled,
      Enum$JobStatus.FAILED => ServerJobStatus.failed,
      Enum$JobStatus.$unknown => ServerJobStatus.unknown,
    },
    description: j.description,
    subTasks: j.subTasks ?? const <String>[],
    progress: j.progress?.clamp(0, 1).toDouble(),
    addTime: j.addTime,
    startTime: j.startTime,
    endTime: j.endTime,
    error: j.error,
  );

  static ServerLogLine mapLogLine(Fragment$AdminLogEntry e) => ServerLogLine(
    time: e.time,
    level: switch (e.level) {
      Enum$LogLevel.Trace => ServerLogLevel.trace,
      Enum$LogLevel.Debug => ServerLogLevel.debug,
      Enum$LogLevel.Info => ServerLogLevel.info,
      Enum$LogLevel.Progress => ServerLogLevel.progress,
      Enum$LogLevel.Warning => ServerLogLevel.warning,
      Enum$LogLevel.Error => ServerLogLevel.error,
      Enum$LogLevel.$unknown => ServerLogLevel.unknown,
    },
    message: e.message,
  );
}
