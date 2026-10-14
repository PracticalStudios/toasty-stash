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
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    final String? op = request.operation.operationName;
    if (op != null && background.contains(op)) {
      yield* forward!(request);
      return;
    }
    final _Counted counted = traffic._begin();
    try {
      yield* forward!(request);
    } finally {
      traffic._end(counted);
    }
  }
}
