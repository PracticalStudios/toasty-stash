import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'address_probe.dart' show OneShotTimer;
import 'local_network.dart';

/// The phone's network changed in a way that matters for choosing a server
/// address: another transport (Wi-Fi, cellular, none), another local /24,
/// or Tailscale appearing or disappearing.
class NetworkChange {
  const NetworkChange({required this.previous, required this.current});

  final LocalNetworkInfo previous;
  final LocalNetworkInfo current;

  bool get transportChanged => previous.transport != current.transport;
  bool get subnetChanged => previous.prefix != current.prefix;
}

/// Lifecycle states as a stream; the default listens to the widgets binding
/// and removes its observer when the last listener leaves.
Stream<AppLifecycleState> appLifecycleStates() {
  late final _LifecycleObserver observer;
  late final StreamController<AppLifecycleState> controller;
  controller = StreamController<AppLifecycleState>(
    onListen: () {
      observer = _LifecycleObserver(controller.add);
      WidgetsBinding.instance.addObserver(observer);
    },
    onCancel: () {
      WidgetsBinding.instance.removeObserver(observer);
    },
  );
  return controller.stream;
}

class _LifecycleObserver with WidgetsBindingObserver {
  _LifecycleObserver(this._emit);
  final void Function(AppLifecycleState) _emit;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _emit(state);
}

Timer _realTimer(Duration after, void Function() fire) => Timer(after, fire);

/// A stream of [NetworkChange]s (spec 2.3, re-probe trigger 3).
///
/// The platform side (`MainActivity.kt`, a default-network callback on the
/// `toasty.stash/network/events` channel) only says "something changed".
/// This class then reads the real state once the burst has settled
/// ([debounce], default 500 ms; Android fires several callbacks for one
/// Wi-Fi switch) and emits only when the network really differs from the
/// last reading ([LocalNetworkInfo.sameNetworkAs]).
///
/// Lifecycle: nothing is registered until [changes] has a listener. While
/// the app is in the background the platform callback is unregistered; on
/// return to the foreground it is registered again and the state is
/// re-read once, so a change that happened while paused is not missed.
/// When the last listener leaves, everything (platform callback, lifecycle
/// observer, pending timer) is released. No periodic timers.
class NetworkEvents {
  NetworkEvents({
    this.debounce = const Duration(milliseconds: 500),
    Stream<dynamic> Function()? nativeEvents,
    Future<LocalNetworkInfo> Function()? read,
    Stream<AppLifecycleState> Function()? lifecycle,
    OneShotTimer? timer,
    bool startsInForeground = true,
  })  : _native = nativeEvents ?? _defaultNative,
        _read = read ?? LocalNetwork().read,
        _lifecycle = lifecycle ?? appLifecycleStates,
        _timer = timer ?? _realTimer,
        _foreground = startsInForeground {
    _controller = StreamController<NetworkChange>.broadcast(
      onListen: _attach,
      onCancel: _detach,
    );
  }

  static Stream<dynamic> _defaultNative() =>
      const EventChannel('toasty.stash/network/events').receiveBroadcastStream();

  final Duration debounce;
  final Stream<dynamic> Function() _native;
  final Future<LocalNetworkInfo> Function() _read;
  final Stream<AppLifecycleState> Function() _lifecycle;
  final OneShotTimer _timer;

  late final StreamController<NetworkChange> _controller;
  StreamSubscription<dynamic>? _nativeSub;
  StreamSubscription<AppLifecycleState>? _lifecycleSub;
  Timer? _pending;
  LocalNetworkInfo? _last;
  bool _foreground;
  // Bumped on every attach/detach and every scheduled read; a read that
  // finishes under an older number is stale and dropped.
  int _epoch = 0;

  /// Network changes. Broadcast; the first listener starts the watching.
  Stream<NetworkChange> get changes => _controller.stream;

  void _attach() {
    _epoch++;
    _lifecycleSub = _lifecycle().listen(_onLifecycle);
    if (_foreground) _watchNative(baselineOnly: true);
  }

  void _detach() {
    _epoch++;
    _pending?.cancel();
    _pending = null;
    _nativeSub?.cancel();
    _nativeSub = null;
    _lifecycleSub?.cancel();
    _lifecycleSub = null;
    _last = null;
  }

  void _watchNative({required bool baselineOnly}) {
    _nativeSub?.cancel();
    _nativeSub = _native().listen(
      (_) => _schedule(),
      // A platform without the channel: no events, nothing to do.
      onError: (Object _) {},
    );
    if (baselineOnly && _last == null) {
      _schedule(silentBaseline: true);
    } else {
      // Back from the background: compare against what we last knew.
      _schedule();
    }
  }

  void _onLifecycle(AppLifecycleState state) {
    final bool fg = state == AppLifecycleState.resumed;
    if (fg == _foreground) return;
    _foreground = fg;
    if (fg) {
      _watchNative(baselineOnly: false);
    } else {
      _epoch++;
      _pending?.cancel();
      _pending = null;
      _nativeSub?.cancel();
      _nativeSub = null;
    }
  }

  void _schedule({bool silentBaseline = false}) {
    _pending?.cancel();
    final int epoch = ++_epoch;
    // The baseline read needs no wait; a real change waits for the burst.
    final Duration wait = silentBaseline ? Duration.zero : debounce;
    _pending = _timer(wait, () {
      _pending = null;
      unawaited(_readAndEmit(epoch));
    });
  }

  Future<void> _readAndEmit(int epoch) async {
    LocalNetworkInfo now;
    try {
      now = await _read();
    } catch (_) {
      return;
    }
    if (epoch != _epoch || _controller.isClosed || !_controller.hasListener) {
      return;
    }
    final LocalNetworkInfo? before = _last;
    _last = now;
    if (before != null && !before.sameNetworkAs(now)) {
      _controller.add(NetworkChange(previous: before, current: now));
    }
  }
}
