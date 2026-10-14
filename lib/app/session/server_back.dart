import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/connectivity.dart';
import 'session_providers.dart';

/// True when the active server answers again after it could not be
/// reached (D57.7–8): the moment to reload what failed, quietly.
bool serverCameBack(ConnectivityState? before, ConnectivityState now) =>
    now == ConnectivityState.online &&
    before != null &&
    before != ConnectivityState.online;

/// Calls [reload] each time [serverCameBack]. The session's quiet retry
/// (`QuietRetry`) is what usually brings the state back; any request that
/// reaches the server does too. Call from a notifier's `build`; widgets
/// use `ref.listen(connectivityProvider, ...)` with [serverCameBack].
void listenServerBack(Ref ref, void Function() reload) {
  ref.listen<ConnectivityState>(connectivityProvider, (
    ConnectivityState? before,
    ConnectivityState now,
  ) {
    if (serverCameBack(before, now)) reload();
  });
}

/// Counts the times the server came back this session ([serverCameBack]);
/// a widget that shows something loaded outside Riverpod (an image) can
/// watch it and reload what failed.
class ServerBackCount extends Notifier<int> {
  @override
  int build() {
    listenServerBack(ref, () => state++);
    return 0;
  }
}

final NotifierProvider<ServerBackCount, int> serverBackCountProvider =
    NotifierProvider<ServerBackCount, int>(ServerBackCount.new);
