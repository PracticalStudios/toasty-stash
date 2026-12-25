import 'dart:async';

import '../../core/offline/connectivity.dart' show isConnectivityFailure;
import '../../core/result.dart';
import 'connection_tester.dart';
import 'server_address.dart';

/// Outcome of one parallel probe (D51.1): which of the cleaned address's
/// candidates answered as Stash.
sealed class ProbeOutcome {
  const ProbeOutcome();
}

/// A Stash answered at [address]. [result] is a [ConnectionSuccess],
/// [ConnectionAuthRequired], [ConnectionSelfSignedCertRequired] or
/// [ConnectionUnsupportedVersion].
final class ProbeFound extends ProbeOutcome {
  const ProbeFound(this.address, this.result);
  final ServerAddress address;
  final ConnectionResult result;

  /// The server's version when it answered without sign-in.
  String? get version => switch (result) {
    ConnectionSuccess(:final version) => version.version,
    ConnectionUnsupportedVersion(:final serverVersion) => serverVersion,
    _ => null,
  };
}

/// Something answered at [address], but not like Stash (a router page, a
/// proxy error, another web app, a redirect).
final class ProbeNotStash extends ProbeOutcome {
  const ProbeNotStash(this.address, this.result);
  final ServerAddress address;
  final ConnectionResult result;
}

/// Nothing answered at any candidate; [failure] is the first candidate's.
final class ProbeNothing extends ProbeOutcome {
  const ProbeNothing(this.address, this.failure);
  final ServerAddress address;
  final Failure failure;
}

/// The probe was cancelled (the user typed again or left).
final class ProbeCancelled extends ProbeOutcome {
  const ProbeCancelled();
}

/// One running probe.
class ProbeRun {
  ProbeRun(this.outcome, this._cancel, this.candidates);

  /// Completes once with the winner (or why there is none).
  final Future<ProbeOutcome> outcome;

  final List<ServerAddress> candidates;
  final void Function() _cancel;

  /// Stops every request still in flight; [outcome] becomes
  /// [ProbeCancelled] unless it already completed.
  void cancel() => _cancel();
}

/// Tries every candidate address at the same time with a short timeout and
/// picks the first one, in list order, that answers as Stash (D51.1,
/// replaces the single 15 s check). Only the unauthenticated `version`
/// query is sent; no key, password or cookie ever goes to a candidate.
///
/// Cost: one small POST (~0.3 KB up, ~0.2 KB down) per candidate, at most
/// eight candidates (a single-word host); every socket is closed as soon
/// as the winner is known or the probe is cancelled.
class ServerProbe {
  ServerProbe({
    required this.tester,
    this.privateTimeout = const Duration(seconds: 4),
    this.publicTimeout = const Duration(seconds: 8),
  });

  final ConnectionTester tester;

  /// Per-request limit on the local network (a LAN answers in ms).
  final Duration privateTimeout;

  /// Per-request limit for an address outside the local network.
  final Duration publicTimeout;

  Duration timeoutFor(ServerAddress a) =>
      a.isPrivate ? privateTimeout : publicTimeout;

  /// How one candidate's answer counts.
  static ProbeOutcome outcomeFor(ServerAddress a, ConnectionResult r) =>
      switch (r) {
        ConnectionSuccess() ||
        ConnectionAuthRequired() ||
        ConnectionSelfSignedCertRequired() ||
        ConnectionUnsupportedVersion() => ProbeFound(a, r),
        ConnectionSslRequired() => ProbeNotStash(a, r),
        // A reverse proxy answered for the server (D115): found, and the
        // setup names the proxy's refusal.
        ConnectionError(failure: ProxyFailure()) => ProbeFound(a, r),
        // Stash answered and said why it refuses.
        ConnectionError(failure: StashBlockedFailure()) => ProbeFound(a, r),
        ConnectionError(:final failure) =>
          isConnectivityFailure(failure) || failure is TlsFailure
              ? ProbeNothing(a, failure)
              : ProbeNotStash(a, r),
      };

  ProbeRun start(List<ServerAddress> candidates) {
    final Completer<void> abort = Completer<void>();
    void cancel() {
      if (!abort.isCompleted) abort.complete();
    }

    final List<Future<ConnectionResult>> answers =
        <Future<ConnectionResult>>[
          for (final ServerAddress a in candidates)
            tester
                .test(address: a, timeout: timeoutFor(a), abort: abort.future)
                .catchError(
                  (Object e) => ConnectionError(UnknownFailure('probe', e)),
                ),
        ];

    Future<ProbeOutcome> decide() async {
      ProbeNotStash? answered;
      ProbeNothing? nothing;
      for (int i = 0; i < candidates.length; i++) {
        // A cancel wins at once, even over a request that ignores it.
        final ConnectionResult? r = await Future.any<ConnectionResult?>(
          <Future<ConnectionResult?>>[
            answers[i],
            abort.future.then((_) => null),
          ],
        );
        if (r == null || abort.isCompleted) return const ProbeCancelled();
        switch (outcomeFor(candidates[i], r)) {
          case final ProbeFound found:
            cancel();
            return found;
          case final ProbeNotStash n:
            answered ??= n;
          case final ProbeNothing n:
            nothing ??= n;
          case ProbeCancelled():
            break;
        }
      }
      cancel();
      if (answered != null) return answered;
      return nothing ??
          ProbeNothing(
            candidates.first,
            const UnknownFailure('No candidate to try'),
          );
    }

    if (candidates.isEmpty) {
      return ProbeRun(
        Future<ProbeOutcome>.value(const ProbeCancelled()),
        cancel,
        candidates,
      );
    }
    return ProbeRun(decide(), cancel, candidates);
  }
}
