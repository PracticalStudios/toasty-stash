import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/connectivity.dart';
import '../../core/result.dart';
import '../../data/models/server_info.dart';
import 'server_session.dart';
import 'session_providers.dart';

/// Whether the active server reports NEEDS_MIGRATION (row A7, in session):
/// the owner upgraded Stash while the app kept a session open, or the app
/// opened a saved server that was upgraded since. The shell shows a banner
/// that opens the setup flow's migration branch for that server.
///
/// `systemStatus` is asked once when a session opens and again each time
/// the session comes back online after being offline (a reconnect is when
/// an upgrade most likely happened). There is no polling: the app sends
/// nothing while idle. A status that can't be read keeps the last answer.
///
/// Cost: one small query per session start and per reconnect; O(1) state.
class MigrationWatch extends Notifier<bool> {
  /// The session is offline or reconnecting; the next online state is a
  /// reconnect.
  bool _away = false;

  /// A check running for this session; a second request waits for it.
  Future<void>? _running;

  @override
  bool build() {
    final ServerSession? session = ref.watch(serverSessionProvider).value;
    _running = null;
    if (session == null) return false;
    _away = session.connectivity.state != ConnectivityState.online;
    final StreamSubscription<ConnectivityState> sub = session
        .connectivity
        .changes
        .listen((ConnectivityState s) {
          if (s != ConnectivityState.online) {
            _away = true;
          } else if (_away) {
            _away = false;
            unawaited(_check(session));
          }
        });
    ref.onDispose(sub.cancel);
    // After build: the answer may arrive while this build is running.
    scheduleMicrotask(() => unawaited(_check(session)));
    return false;
  }

  Future<void> _check(ServerSession session) {
    final Future<void>? running = _running;
    if (running != null) return running;
    late final Future<void> started;
    started = _ask(session).whenComplete(() {
      if (identical(_running, started)) _running = null;
    });
    return _running = started;
  }

  Future<void> _ask(ServerSession session) async {
    if (!ref.mounted || session.isDisposed) return;
    final Result<SystemStatusInfo> status = await session.run(
      session.system.systemStatus,
    );
    if (!ref.mounted ||
        session.isDisposed ||
        ref.read(serverSessionProvider).value != session) {
      return;
    }
    switch (status) {
      case Ok<SystemStatusInfo>(:final value):
        state = value.state == ServerSetupState.migrationRequired;
      case Err<SystemStatusInfo>():
        break;
    }
  }
}

/// True while the active server needs its database migrated.
final NotifierProvider<MigrationWatch, bool> migrationNeededProvider =
    NotifierProvider<MigrationWatch, bool>(MigrationWatch.new);
