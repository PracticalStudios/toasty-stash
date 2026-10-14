/// The shell's "Home tab re-tapped" signal (D73).
///
/// The bottom bar pings [HomeRetapController.retap] when the Home tab is
/// tapped while Home is already the active destination; the Home root's
/// list listens and jumps to its top at once. A plain [ChangeNotifier] so
/// the listeners run inside the tap handler itself: one frame later the
/// list is already at 0, with no timer and no extra frame.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifies Home's lists that the Home tab was tapped again.
class HomeRetapController extends ChangeNotifier {
  /// Home was tapped while already the active destination.
  void retap() => notifyListeners();
}

/// One per app session: the shell holds it, the Home lists listen.
final Provider<HomeRetapController> homeRetapProvider =
    Provider<HomeRetapController>((Ref ref) {
      final HomeRetapController controller = HomeRetapController();
      ref.onDispose(controller.dispose);
      return controller;
    });
