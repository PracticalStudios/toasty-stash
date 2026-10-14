import '../../../data/models/admin/server_activity.dart';

/// A poll answer: the queue, plus final states of jobs that left it.
class JobsSnapshot {
  const JobsSnapshot(this.queue, {this.departed = const <ServerJob>[]});
  final List<ServerJob> queue;

  /// Jobs that were in the queue last time and are gone now, as the server
  /// still reports them (finished, failed or cancelled).
  final List<ServerJob> departed;
}

/// The jobs a view shows: the server queue plus recently ended jobs.
///
/// Memory: O(Q + [keepEnded]) jobs, Q = jobs in the server queue (a
/// handful; the server runs a few at a time). Each change costs O(Q + E)
/// to rebuild the ordered list.
class JobBoard {
  JobBoard({this.keepEnded = defaultKeepEnded});

  /// Ended jobs kept for reading their result.
  static const int defaultKeepEnded = 50;
  final int keepEnded;

  final Map<String, ServerJob> _jobs = <String, ServerJob>{};

  /// Ids of jobs still in the server queue.
  Iterable<String> get activeIds => _jobs.values
      .where((ServerJob j) => j.status.isActive)
      .map((ServerJob j) => j.id);

  ServerJob? byId(String id) => _jobs[id];

  /// Applies a poll: queue jobs replace what is kept; departed jobs are
  /// kept with their final state; active jobs that vanished without a
  /// final state are dropped.
  void applySnapshot(JobsSnapshot s) {
    final Set<String> inQueue = <String>{
      for (final ServerJob j in s.queue) j.id,
    };
    final Set<String> departed = <String>{
      for (final ServerJob j in s.departed) j.id,
    };
    _jobs.removeWhere(
      (String id, ServerJob j) =>
          j.status.isActive && !inQueue.contains(id) && !departed.contains(id),
    );
    for (final ServerJob j in s.queue) {
      _jobs[j.id] = j;
    }
    for (final ServerJob j in s.departed) {
      _jobs[j.id] = j;
    }
    _trim();
  }

  /// Applies one live change. A removed job keeps its final state.
  void applyUpdate(JobUpdate u) {
    _jobs[u.job.id] = u.job;
    _trim();
  }

  void _trim() {
    final List<ServerJob> ended =
        _jobs.values.where((ServerJob j) => !j.status.isActive).toList()
          ..sort(_endedFirst);
    for (final ServerJob j in ended.skip(keepEnded)) {
      _jobs.remove(j.id);
    }
  }

  /// Running and stopping jobs first, then waiting ones by when they were
  /// added, then ended ones newest first.
  List<ServerJob> ordered() {
    int rank(ServerJobStatus s) => switch (s) {
      ServerJobStatus.running || ServerJobStatus.stopping => 0,
      ServerJobStatus.ready => 1,
      _ => 2,
    };
    return _jobs.values.toList()..sort((ServerJob a, ServerJob b) {
      final int r = rank(a.status).compareTo(rank(b.status));
      if (r != 0) return r;
      if (rank(a.status) == 2) return _endedFirst(a, b);
      return a.addTime.compareTo(b.addTime);
    });
  }

  static int _endedFirst(ServerJob a, ServerJob b) =>
      (b.endTime ?? b.addTime).compareTo(a.endTime ?? a.addTime);
}
