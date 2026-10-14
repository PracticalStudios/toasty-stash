import 'dart:async';

import '../result.dart';

/// Reachability of the active server as seen by real request outcomes
/// (D12/O10, ARCHITECTURE §6). There is no background pinging: the state
/// only changes when a request succeeds or fails.
enum ConnectivityState {
  /// The last request reached the server.
  online,

  /// The last request failed because the server could not be reached.
  offline,

  /// Offline, and a new request is in flight to find out whether the
  /// server is back.
  reconnecting,
}

/// True for failures that mean "the server could not be reached" (as
/// opposed to the server answering with an error).
bool isConnectivityFailure(Failure failure) =>
    failure is OfflineFailure ||
    failure is TimeoutFailure ||
    failure is DnsFailure;

/// Tracks [ConnectivityState] for one server session from request outcomes.
///
/// Owned by the session (never global). Repositories run requests through
/// [track]; the UI listens to [changes] for the offline/reconnecting banner.
class ConnectivityTracker {
  ConnectivityTracker([ConnectivityState initial = ConnectivityState.online])
      : _state = initial;

  ConnectivityState _state;
  final StreamController<ConnectivityState> _changes =
      StreamController<ConnectivityState>.broadcast(sync: true);
  int _inFlight = 0;

  ConnectivityState get state => _state;
  Stream<ConnectivityState> get changes => _changes.stream;
  bool get isOnline => _state == ConnectivityState.online;

  void recordSuccess() => _set(ConnectivityState.online);

  /// Only reachability failures flip the state to offline; any other
  /// failure proves the server answered, so the state becomes online.
  void recordFailure(Failure failure) {
    if (failure is CancelledFailure) {
      _settleIfIdle();
      return;
    }
    _set(isConnectivityFailure(failure)
        ? ConnectivityState.offline
        : ConnectivityState.online);
  }

  /// Records a finished request's [result] (partial data counts as reached).
  void record(Result<Object?> result) => switch (result) {
        Ok<Object?>() => recordSuccess(),
        Err<Object?>(:final failure) => recordFailure(failure),
      };

  /// Runs [request], moving offline -> reconnecting while it is in flight,
  /// then records its outcome.
  Future<Result<T>> track<T>(Future<Result<T>> Function() request) async {
    _inFlight++;
    if (_state == ConnectivityState.offline) {
      _set(ConnectivityState.reconnecting);
    }
    try {
      final Result<T> result = await request();
      _inFlight--;
      record(result);
      return result;
    } catch (_) {
      _inFlight--;
      _settleIfIdle();
      rethrow;
    }
  }

  void _settleIfIdle() {
    if (_inFlight == 0 && _state == ConnectivityState.reconnecting) {
      _set(ConnectivityState.offline);
    }
  }

  void _set(ConnectivityState next) {
    if (next == _state || _changes.isClosed) return;
    _state = next;
    _changes.add(next);
  }

  void dispose() {
    _changes.close();
  }
}
