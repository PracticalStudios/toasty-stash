import '../../../core/result.dart';

/// Life cycle of a server job (`JobStatus`).
enum ServerJobStatus {
  ready,
  running,
  finished,
  stopping,
  cancelled,
  failed,
  unknown;

  /// Waiting or working: the job is still in the server's queue.
  bool get isActive => this == ready || this == running || this == stopping;
}

/// One server job (H2). Tasks are started and stopped through the app's
/// `TaskRunner` (D94, D105).
class ServerJob {
  const ServerJob({
    required this.id,
    required this.status,
    required this.description,
    required this.addTime,
    this.subTasks = const <String>[],
    this.progress,
    this.startTime,
    this.endTime,
    this.error,
  });

  final String id;
  final ServerJobStatus status;
  final String description;

  /// Current steps the server reports for the job (may be empty).
  final List<String> subTasks;

  /// 0..1 when the server knows it; null while it cannot tell.
  final double? progress;
  final DateTime addTime;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? error;
}

/// What a `jobsSubscribe` event did to a job.
enum JobUpdateKind { added, updated, removed }

/// One `jobsSubscribe` event. A removed job carries its final status.
class JobUpdate {
  const JobUpdate(this.kind, this.job);
  final JobUpdateKind kind;
  final ServerJob job;
}

/// Server log level (`LogLevel`), lowest first.
enum ServerLogLevel { trace, debug, info, progress, warning, error, unknown }

/// One server log line.
class ServerLogLine {
  const ServerLogLine({
    required this.time,
    required this.level,
    required this.message,
  });

  final DateTime time;
  final ServerLogLevel level;
  final String message;

  /// Same moment, level and text: the same line seen twice (a poll and a
  /// live event can both deliver it).
  bool sameAs(ServerLogLine other) =>
      time == other.time && level == other.level && message == other.message;

  @override
  bool operator ==(Object other) => other is ServerLogLine && sameAs(other);

  @override
  int get hashCode => Object.hash(time, level, message);
}

/// The newest Stash release as the server looked it up (`latestversion`).
class LatestServerRelease {
  const LatestServerRelease({
    required this.version,
    required this.shortHash,
    required this.releaseDate,
    required this.url,
  });

  final String version;
  final String shortHash;
  final String releaseDate;
  final String url;
}

/// One item of a live (subscription) stream.
sealed class LiveEvent<T> {
  const LiveEvent();
}

/// The server accepted the subscription; updates will follow.
final class LiveReady<T> extends LiveEvent<T> {
  const LiveReady();
}

/// An update from the server.
final class LiveData<T> extends LiveEvent<T> {
  const LiveData(this.value);
  final T value;
}

/// The subscription failed or ended; no more items follow.
final class LiveFailed<T> extends LiveEvent<T> {
  const LiveFailed(this.failure);
  final Failure failure;
}
