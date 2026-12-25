import 'dart:async';

import '../../core/result.dart';
import 'address_ranking.dart';
import 'connection_tester.dart';
import 'server_address.dart';
import 'server_probe.dart';

/// Asks one address whether it answers as Stash; true when it does.
/// [abort] completes when the race no longer needs the answer (someone else
/// won, the limit passed, or the race was cancelled): the implementation
/// must then close its socket and return. An unreachable address returns
/// false; a throw also counts as "no answer".
typedef AddressProbeFn = Future<bool> Function(
  RankedAddress address,
  Duration timeout,
  Future<void> abort,
);

/// A one-shot timer, injected so tests drive time with a fake clock.
typedef OneShotTimer = Timer Function(Duration after, void Function() fire);

Timer _realTimer(Duration after, void Function() fire) => Timer(after, fire);

const Duration kProbeStagger = Duration(milliseconds: 600);
const int kProbeMaxInFlight = 3;

/// The result of one race.
class AddressRaceResult {
  const AddressRaceResult.won(RankedAddress this.winner) : cancelled = false;
  const AddressRaceResult.none({this.cancelled = false}) : winner = null;

  /// The first address that answered; null when none did.
  final RankedAddress? winner;

  /// The race was cancelled from outside.
  final bool cancelled;
}

/// A running race. [result] completes exactly once.
class AddressRace {
  AddressRace._(this.result, this._cancel);
  final Future<AddressRaceResult> result;
  final void Function() _cancel;

  /// Stops everything; [result] becomes a cancelled "none" unless a winner
  /// was already found. Safe to call more than once.
  void cancel() => _cancel();
}

/// The staggered race of spec 2.3: start the best address; if it has not
/// answered after [stagger] start the next in parallel (at most [maxInFlight]
/// at once); an address that fails or times out starts the next at once; the
/// first good answer wins and every other probe is aborted.
///
/// Uses only one-shot timers (one stagger timer and one limit per probe),
/// all cancelled when the race ends, so nothing keeps running afterwards.
class AddressProber {
  AddressProber({
    required this.probe,
    this.stagger = kProbeStagger,
    this.maxInFlight = kProbeMaxInFlight,
    OneShotTimer? timer,
  }) : _timer = timer ?? _realTimer;

  final AddressProbeFn probe;
  final Duration stagger;
  final int maxInFlight;
  final OneShotTimer _timer;

  /// Races [ranked] (already in order, e.g. from [rankAddresses]).
  AddressRace race(List<RankedAddress> ranked) {
    final Completer<AddressRaceResult> done = Completer<AddressRaceResult>();
    final Map<int, Completer<void>> aborts = <int, Completer<void>>{};
    final Map<int, Timer> limits = <int, Timer>{};
    Timer? staggerTimer;
    int next = 0;
    int finished = 0;

    void finish(AddressRaceResult r) {
      if (done.isCompleted) return;
      staggerTimer?.cancel();
      staggerTimer = null;
      for (final Timer t in limits.values) {
        t.cancel();
      }
      limits.clear();
      for (final Completer<void> a in aborts.values) {
        if (!a.isCompleted) a.complete();
      }
      aborts.clear();
      done.complete(r);
    }

    late void Function() startNext;

    void settle(int i, bool ok) {
      if (done.isCompleted || !aborts.containsKey(i)) return;
      limits.remove(i)?.cancel();
      final Completer<void> a = aborts.remove(i)!;
      if (!a.isCompleted) a.complete();
      if (ok) {
        finish(AddressRaceResult.won(ranked[i]));
        return;
      }
      finished++;
      if (finished >= ranked.length) {
        finish(const AddressRaceResult.none());
      } else if (next < ranked.length) {
        // A failure starts the next one without waiting for the stagger.
        startNext();
      }
    }

    startNext = () {
      if (done.isCompleted || next >= ranked.length) return;
      // Full: settle() starts the next one when a slot frees.
      if (aborts.length >= maxInFlight) return;
      final int i = next++;
      final RankedAddress address = ranked[i];
      final Completer<void> abort = Completer<void>();
      aborts[i] = abort;
      limits[i] = _timer(address.timeout, () => settle(i, false));
      staggerTimer?.cancel();
      staggerTimer = null;
      if (next < ranked.length) {
        staggerTimer = _timer(stagger, () {
          staggerTimer = null;
          startNext();
        });
      }
      Future<bool> run;
      try {
        run = probe(address, address.timeout, abort.future);
      } catch (_) {
        run = Future<bool>.value(false);
      }
      run.then(
        (bool ok) => settle(i, ok),
        onError: (Object _) => settle(i, false),
      );
    };

    if (ranked.isEmpty) {
      done.complete(const AddressRaceResult.none());
    } else {
      startNext();
    }
    return AddressRace._(
      done.future,
      () => finish(const AddressRaceResult.none(cancelled: true)),
    );
  }
}

/// An [AddressProbeFn] over the app's [ConnectionTester]: the
/// unauthenticated `version` read, no key, no cookie. "Answers as Stash"
/// is the setup probe's own rule ([ServerProbe.outcomeFor]), except that a
/// proxy Stash doesn't trust is not usable: another address may work.
///
/// [trustedCertFor] gives the pinned self-signed certificate fingerprint of
/// an address, if the user trusted one.
AddressProbeFn testerAddressProbe(
  ConnectionTester tester, {
  String? Function(RankedAddress address)? trustedCertFor,
}) {
  return (RankedAddress address, Duration timeout, Future<void> abort) async {
    final ServerAddress? a = ServerAddress.tryParse(address.baseUrl);
    if (a == null) return false;
    final ConnectionResult r = await tester.test(
      address: a,
      trustedCertSha256: trustedCertFor?.call(address),
      timeout: timeout,
      abort: abort,
    );
    if (r case ConnectionError(
      failure: StashBlockedFailure(block: StashBlock.untrustedProxy),
    )) {
      return false;
    }
    return ServerProbe.outcomeFor(a, r) is ProbeFound;
  };
}
