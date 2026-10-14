import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/connection/address_cleaner.dart';
import '../../../data/connection/local_network.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/connection/server_probe.dart';

/// What the connect screen says under the address field (D51.1).
sealed class LiveStatus {
  const LiveStatus();

  /// A settled answer TalkBack announces (never a keystroke's).
  bool get settled => true;
}

/// Empty field: how to find the address.
final class LiveHelp extends LiveStatus {
  const LiveHelp();

  @override
  bool get settled => false;
}

/// A usable address, before the check starts.
final class LiveReady extends LiveStatus {
  const LiveReady(this.clean);
  final CleanAccepted clean;

  @override
  bool get settled => false;
}

/// The check is running.
final class LiveSearching extends LiveStatus {
  const LiveSearching(this.clean);
  final CleanAccepted clean;

  @override
  bool get settled => false;
}

/// The input can't be used (partial, over 255, not a web address, ...).
final class LiveRejected extends LiveStatus {
  const LiveRejected(this.problem);
  final CleanRejected problem;
}

/// An address that means the phone itself (or only the emulator's host).
final class LiveWarning extends LiveStatus {
  const LiveWarning(this.clean);
  final CleanAccepted clean;
}

/// A Stash answered (open, locked, own certificate or unsupported).
final class LiveFound extends LiveStatus {
  const LiveFound(this.clean, this.found);
  final CleanAccepted clean;
  final ProbeFound found;
}

/// Something answered, but it isn't Stash.
final class LiveNotStash extends LiveStatus {
  const LiveNotStash(this.clean, this.outcome, {this.router = false});
  final CleanAccepted clean;
  final ProbeNotStash outcome;

  /// The address looks like the router (`x.x.x.1`).
  final bool router;
}

/// Nothing answered. [suggestion] is the same host number on the phone's
/// own network when the typed address is in a different range.
final class LiveNothing extends LiveStatus {
  const LiveNothing(this.clean, {this.suggestion, this.phonePrefix});
  final CleanAccepted clean;
  final String? suggestion;
  final String? phonePrefix;
}

/// The phone is on mobile data and the address is a local one.
final class LiveOffNetwork extends LiveStatus {
  const LiveOffNetwork(this.clean);
  final CleanAccepted clean;
}

/// The live check while typing (D51.1): it starts [pause] after the last
/// edit, each edit cancels the check in flight, good news shows at once
/// and bad news only after [quiet] without typing. TalkBack hears only
/// settled answers ([LiveStatus.settled]).
///
/// Cost: at most one probe in flight (see [ServerProbe]); two timers.
class LiveAddressCheck extends ChangeNotifier {
  LiveAddressCheck({
    required this.probe,
    required this.network,
    this.pause = const Duration(milliseconds: 700),
    this.quiet = const Duration(milliseconds: 1200),
  }) {
    unawaited(_readNetwork());
  }

  final ServerProbe probe;
  final LocalNetwork network;
  final Duration pause;
  final Duration quiet;

  LiveStatus _status = const LiveHelp();
  LiveStatus get status => _status;

  LocalNetworkInfo _net = LocalNetworkInfo.unknown;

  /// The phone's own network (prefix quick key, scan range).
  LocalNetworkInfo get net => _net;

  String _text = '';
  ProbeRun? _run;
  Timer? _start;
  Timer? _quietTimer;
  bool _isQuiet = true;
  LiveStatus? _pendingBad;
  bool _disposed = false;

  /// [_text] was only described ([preview]); the first real edit of the
  /// same text still starts the check.
  bool _previewOnly = false;

  /// The Stash found for the text as it is now, if any.
  LiveFound? get found => switch (_status) {
    final LiveFound f => f,
    _ => null,
  };

  Future<void> _readNetwork() async {
    final LocalNetworkInfo n = await network.read();
    if (_disposed) return;
    _net = n;
    notifyListeners();
  }

  /// The field changed (typed, pasted, picked or a quick key).
  void edit(String text) {
    if (text == _text && !_previewOnly) return;
    _previewOnly = false;
    _text = text;
    _evaluate(pauseFirst: true);
  }

  /// "Try again": checks the current text right away.
  void retry() => _evaluate(pauseFirst: false);

  /// Describes [text] without contacting anything (a prefilled or kept
  /// address the user hasn't touched yet).
  void preview(String text) {
    stop();
    _text = text;
    _previewOnly = true;
    switch (cleanAddress(text)) {
      case CleanEmpty():
        _set(const LiveHelp());
      case final CleanRejected r:
        _set(LiveRejected(r));
      case final CleanAccepted c when c.warning != null:
        _set(LiveWarning(c));
      case final CleanAccepted c:
        _set(LiveReady(c));
    }
  }

  /// Stops everything (Connect takes over, or the screen closes).
  void stop() {
    _start?.cancel();
    _run?.cancel();
    _run = null;
    _pendingBad = null;
  }

  void _evaluate({required bool pauseFirst}) {
    stop();
    _isQuiet = !pauseFirst;
    _quietTimer?.cancel();
    if (pauseFirst) _quietTimer = Timer(quiet, _onQuiet);
    switch (cleanAddress(_text)) {
      case CleanEmpty():
        _set(const LiveHelp());
      case final CleanRejected r:
        _bad(LiveRejected(r));
      case final CleanAccepted c when c.warning != null:
        _bad(LiveWarning(c));
      case final CleanAccepted c:
        _set(LiveReady(c));
        if (c.safeCandidates.isEmpty) return;
        if (pauseFirst) {
          _start = Timer(pause, () => _probe(c));
        } else {
          _probe(c);
        }
    }
  }

  void _probe(CleanAccepted c) {
    _set(LiveSearching(c));
    final ProbeRun run = probe.start(c.safeCandidates);
    _run = run;
    unawaited(
      run.outcome.then((ProbeOutcome o) {
        if (_disposed || !identical(_run, run)) return;
        _run = null;
        _settle(c, o);
      }),
    );
  }

  void _settle(CleanAccepted c, ProbeOutcome o) {
    switch (o) {
      case final ProbeFound f:
        _set(LiveFound(c, f));
      case final ProbeNotStash n:
        _bad(
          LiveNotStash(
            c,
            n,
            router: RegExp(r'^\d+\.\d+\.\d+\.1$').hasMatch(c.host),
          ),
        );
      case ProbeNothing():
        final bool local = isPrivateHost(c.host);
        if (local && _net.offLocalNetwork) {
          _bad(LiveOffNetwork(c));
        } else {
          _bad(
            LiveNothing(
              c,
              suggestion: sameSubnetSuggestion(c, _net.prefix),
              phonePrefix: _net.prefix,
            ),
          );
        }
      case ProbeCancelled():
        break;
    }
  }

  /// Bad news waits for [quiet] without typing; until then the help line
  /// stays up instead of an error that flickers per keystroke.
  void _bad(LiveStatus s) {
    if (_isQuiet) {
      _set(s);
    } else {
      _pendingBad = s;
      if (_status is! LiveSearching && _status is! LiveReady) {
        _set(const LiveHelp());
      }
    }
  }

  void _onQuiet() {
    _isQuiet = true;
    final LiveStatus? s = _pendingBad;
    _pendingBad = null;
    if (s != null) _set(s);
  }

  void _set(LiveStatus s) {
    if (_disposed) return;
    _status = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    _quietTimer?.cancel();
    super.dispose();
  }
}

/// "Try 192.168.1.20": the same host number on the phone's own /24 when
/// [c] is a private IPv4 address in a different range; null otherwise.
String? sameSubnetSuggestion(CleanAccepted c, String? phonePrefix) {
  if (phonePrefix == null) return null;
  final Match? m = RegExp(r'^(\d+\.\d+\.\d+\.)(\d+)$').firstMatch(c.host);
  if (m == null || !isPrivateHost(c.host)) return null;
  if (m[1] == phonePrefix) return null;
  final String port = c.port == null ? '' : ':${c.port}';
  return '$phonePrefix${m[2]}$port${c.prefix}';
}
