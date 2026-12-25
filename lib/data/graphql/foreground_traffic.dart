/// What the user is waiting for on the network right now (first-load fix):
/// the session's GraphQL requests in flight, except the background ones
/// (the For you index build, update and verify). The index build waits
/// for this to be idle before it asks for its next page, so a screen's
/// own reads never share the server or the UI isolate with an index page
/// they could have gone before.
library;

import 'dart:async';

import 'package:graphql_flutter/graphql_flutter.dart';

import 'stash_client.dart' show stashQueryTimeout;

/// Count of foreground GraphQL requests in flight for one session. O(1).
class ForegroundTraffic {
  ForegroundTraffic({
    this.quiet = const Duration(milliseconds: 100),
    this.timeout = stashQueryTimeout,
    this.clock = DateTime.now,
  });

  /// How long after the last foreground answer the traffic still counts
  /// as busy: a screen's reads come in quick bursts (a page, then its
  /// rows), and an index page must not slip into the gaps between them.
  final Duration quiet;

  /// How long one request counts while it has no answer. graphql's own
  /// timeout only reports an error and leaves the stream open, and the
  /// HTTP chain has no read timeout, so a request the server never
  /// answers would otherwise keep the traffic busy forever and hold the
  /// index build to one page per 2 s. After this the request stops
  /// counting (as if it had failed); a late answer changes nothing.
  final Duration timeout;

  /// Now; injectable so tests can use fake time.
  final DateTime Function() clock;

  DateTime? _lastEnd;
  int _inFlight = 0;

  /// Foreground requests sent and not yet answered, failed or timed out.
  int get inFlight => _inFlight;

  /// A foreground request is in flight, or one ended less than [quiet]
  /// ago. The default clock is the wall clock: if the device clock is set
  /// back, the gap reads negative and counts as quiet, so a clock change
  /// never holds the build back.
  bool get busy {
    if (_inFlight > 0) return true;
    final DateTime? last = _lastEnd;
    if (last == null) return false;
    final Duration since = clock().difference(last);
    return !since.isNegative && since < quiet;
  }

  /// Counts one request of the user's that is not a GraphQL request of its
  /// own (for example a wait on a page a background read is making). The
  /// returned function ends it; call it once (a second call changes
  /// nothing). Times out like a request.
  void Function() hold() {
    final _Counted c = _begin();
    return () => _end(c);
  }

  _Counted _begin() {
    _inFlight++;
    final _Counted c = _Counted();
    c.timer = Timer(timeout, () => _end(c));
    return c;
  }

  void _end(_Counted c) {
    if (c.ended) return;
    c.ended = true;
    c.timer?.cancel();
    _inFlight--;
    _lastEnd = clock();
  }
}

/// One counted request: ended once, by its stream or by its timeout.
class _Counted {
  bool ended = false;
  Timer? timer;
}

/// Counts every request that passes it in [traffic], unless its operation
/// is one of [background]. First in the session's link chain, so a request
/// counts from the moment it is made (also while it waits for the schema
/// probe) until its answer or failure.
class ForegroundTrafficLink extends Link {
  ForegroundTrafficLink(this.traffic, {required this.background});

  final ForegroundTraffic traffic;

  /// Operation names that never count (index reads).
  final Set<String> background;

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    final String? op = request.operation.operationName;
    // Read in the caller's zone, before the stream starts: a request made
    // inside [runAsBackgroundTraffic] never counts.
    final bool background =
        (op != null && this.background.contains(op)) ||
        Zone.current[_backgroundZoneKey] == true;
    return _forward(request, forward!, background);
  }

  Stream<Response> _forward(
    Request request,
    NextLink forward,
    bool background,
  ) async* {
    if (background) {
      yield* forward(request);
      return;
    }
    final _Counted counted = traffic._begin();
    try {
      yield* forward(request);
    } finally {
      traffic._end(counted);
    }
  }
}

const Object _backgroundZoneKey = #stashBackgroundTraffic;

/// Runs [body] so that every GraphQL request it starts is background
/// traffic: it does not hold back the index build ([ForegroundTraffic.busy]
/// stays as it is). For reads the user did not ask for (the Home chip
/// prefetch). A zone value reaches the link through the async chain of the
/// request.
T runAsBackgroundTraffic<T>(T Function() body) =>
    runZoned<T>(body, zoneValues: <Object?, Object?>{_backgroundZoneKey: true});

/// Runs [body] so that every GraphQL request it starts counts as the
/// user's again, even when the caller itself runs as background traffic.
T runAsForegroundTraffic<T>(T Function() body) =>
    runZoned<T>(body, zoneValues: <Object?, Object?>{_backgroundZoneKey: false});

/// The calling code runs inside [runAsBackgroundTraffic] (and not inside a
/// later [runAsForegroundTraffic]).
bool get isBackgroundTraffic => Zone.current[_backgroundZoneKey] == true;
