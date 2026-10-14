import 'dart:async';

import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/models/admin/server_activity.dart';

/// Where a live view currently gets its updates.
enum LiveSource {
  /// Opening the subscription.
  connecting,

  /// Subscription open: the server pushes changes.
  live,

  /// No subscription (WebSocket unavailable or dropped): the view asks
  /// the server again every poll interval.
  polling,
}

/// Health of a live view, for its status strip and states.
class LiveStatus {
  const LiveStatus({
    this.source = LiveSource.connecting,
    this.loaded = false,
    this.failure,
    this.retrying = false,
  });

  final LiveSource source;

  /// At least one full answer (snapshot) has arrived.
  final bool loaded;

  /// Why the last request failed; null after a success.
  final Failure? failure;

  /// A request is in flight after a failure.
  final bool retrying;

  /// The last request could not reach the server.
  bool get offline => failure != null && isConnectivityFailure(failure!);

  LiveStatus copyWith({
    LiveSource? source,
    bool? loaded,
    Failure? failure,
    bool clearFailure = false,
    bool? retrying,
  }) => LiveStatus(
    source: source ?? this.source,
    loaded: loaded ?? this.loaded,
    failure: clearFailure ? null : (failure ?? this.failure),
    retrying: retrying ?? this.retrying,
  );
}

/// Creates the poll timer (tests pass a manual one).
typedef PeriodicTimerFactory = Timer Function(
  Duration period,
  void Function(Timer timer) tick,
);

/// Drives one live view: a subscription when the server offers one, with
/// a fallback to polling (GRAPHQL-OPERATIONS-MATRIX §Subscriptions).
///
/// * [start] fetches a snapshot ([fetch]) and then opens [subscribe]
///   when it is given (the session has a WebSocket); without it the feed
///   polls from the start.
/// * Once the subscription is ready, polling stops and a fresh snapshot is
///   fetched to cover the moment between the first snapshot and the
///   subscription.
/// * When the subscription fails or ends, the feed polls every
///   [pollEvery]; while polling it tries the subscription again at most
///   every [retryLiveAfter], only after a successful poll (the server is
///   reachable).
/// * [pause] stops everything (app in background); [resume] starts again.
///
/// Compute per poll: one snapshot request plus the caller's merge. Memory:
/// what the callbacks keep; the feed itself holds O(1).
class LiveFeed<S, U> {
  LiveFeed({
    required this.fetch,
    required this.onSnapshot,
    required this.onUpdate,
    required this.onStatus,
    this.subscribe,
    this.pollEvery = const Duration(seconds: 5),
    this.retryLiveAfter = const Duration(seconds: 30),
    PeriodicTimerFactory? timerFactory,
    DateTime Function()? clock,
  }) : _timerFactory = timerFactory ?? Timer.periodic,
       _clock = clock ?? DateTime.now;

  final Future<Result<S>> Function() fetch;
  final Stream<LiveEvent<U>> Function()? subscribe;
  final void Function(S snapshot) onSnapshot;
  final void Function(U update) onUpdate;
  final void Function(LiveStatus status) onStatus;
  final Duration pollEvery;
  final Duration retryLiveAfter;
  final PeriodicTimerFactory _timerFactory;
  final DateTime Function() _clock;

  LiveStatus _status = const LiveStatus();
  LiveStatus get status => _status;

  StreamSubscription<LiveEvent<U>>? _sub;
  Timer? _timer;
  DateTime? _lastLiveAttempt;
  bool _inFlight = false;
  bool _running = false;
  bool _disposed = false;

  bool get isRunning => _running;

  void _emit(LiveStatus next) {
    _status = next;
    if (!_disposed) onStatus(next);
  }

  /// Starts (or restarts after [pause]).
  Future<void> start() async {
    if (_disposed || _running) return;
    _running = true;
    if (subscribe == null) {
      _startPolling();
      await _fetchOnce();
      return;
    }
    _emit(_status.copyWith(source: LiveSource.connecting));
    await _fetchOnce();
    if (_running && !_disposed) _goLive();
  }

  /// Asks the server now; when the subscription is down and allowed, tries
  /// it again too (the Refresh action).
  Future<void> refresh() async {
    if (_disposed) return;
    if (!_running) {
      await start();
      return;
    }
    await _fetchOnce();
    if (subscribe != null && _status.source == LiveSource.polling && _running) {
      _goLive();
    }
  }

  /// Stops the subscription and the timer; kept data stays with the caller.
  void pause() {
    _running = false;
    _stopPolling();
    _dropLive();
  }

  void resume() => unawaited(start());

  void dispose() {
    pause();
    _disposed = true;
  }

  void _goLive() {
    _dropLive();
    _lastLiveAttempt = _clock();
    if (_status.source != LiveSource.polling) {
      _emit(_status.copyWith(source: LiveSource.connecting));
    }
    _sub = subscribe!().listen(
      (LiveEvent<U> e) {
        if (_disposed || !_running) return;
        switch (e) {
          case LiveReady<U>():
            _stopPolling();
            _emit(
              _status.copyWith(source: LiveSource.live, clearFailure: true),
            );
            unawaited(_fetchOnce());
          case LiveData<U>(:final U value):
            if (_status.source != LiveSource.live) {
              _stopPolling();
              _emit(_status.copyWith(source: LiveSource.live));
            }
            onUpdate(value);
          case LiveFailed<U>():
            _fallBack();
        }
      },
      onError: (Object _) => _fallBack(),
      onDone: _fallBack,
    );
  }

  void _fallBack() {
    _dropLive();
    if (_disposed || !_running) return;
    if (_status.source != LiveSource.polling) {
      _emit(_status.copyWith(source: LiveSource.polling));
    }
    _startPolling();
  }

  void _dropLive() {
    final StreamSubscription<LiveEvent<U>>? s = _sub;
    _sub = null;
    if (s != null) unawaited(s.cancel());
  }

  void _startPolling() {
    if (_timer != null) return;
    if (_status.source != LiveSource.polling) {
      _emit(_status.copyWith(source: LiveSource.polling));
    }
    _timer = _timerFactory(pollEvery, (_) => unawaited(_poll()));
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _poll() async {
    final bool ok = await _fetchOnce();
    if (!ok || subscribe == null || !_running || _sub != null) return;
    final DateTime? last = _lastLiveAttempt;
    if (last == null || _clock().difference(last) >= retryLiveAfter) {
      _goLive();
    }
  }

  /// One snapshot request. Returns whether it succeeded.
  Future<bool> _fetchOnce() async {
    if (_inFlight || _disposed) return false;
    _inFlight = true;
    if (_status.failure != null) _emit(_status.copyWith(retrying: true));
    final Result<S> r = await fetch();
    _inFlight = false;
    if (_disposed) return false;
    switch (r) {
      case Ok<S>(:final S value):
        onSnapshot(value);
        _emit(
          _status.copyWith(loaded: true, clearFailure: true, retrying: false),
        );
        return true;
      case Err<S>(failure: CancelledFailure()):
        _emit(_status.copyWith(retrying: false));
        return false;
      case Err<S>(:final Failure failure):
        _emit(_status.copyWith(failure: failure, retrying: false));
        return false;
    }
  }
}
