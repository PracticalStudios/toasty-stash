/// Which server the sessions have been for, so what a screen keeps through
/// a new session of the SAME server (the other address of a home/away
/// pair, a new sign-in) is never kept across a server switch.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServerRun {
  String? _serverId;

  /// Goes up each time a session opens for another server than the last.
  int get count => _count;
  int _count = 0;

  /// Kept through new sessions of one server; emptied for another.
  final Map<Object, Object?> kept = <Object, Object?>{};

  /// Called while the session still open is about to go.
  final Set<void Function()> closing = <void Function()>{};

  void opened(String? serverId) {
    if (serverId == _serverId) return;
    _serverId = serverId;
    _count++;
    kept.clear();
  }

  void sessionClosing() {
    for (final void Function() f in closing.toList()) {
      f();
    }
  }
}

final Provider<ServerRun> serverRunProvider = Provider<ServerRun>(
  (Ref ref) => ServerRun(),
);
