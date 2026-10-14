/// The shell's "Browse tab entered" signal (D154).
///
/// The bottom bar pings [BrowseTabEntryController.entered] when the Browse
/// destination becomes active from another tab; a Browse list on top with
/// a random sort listens and draws a fresh seed. A list below a pushed
/// page ignores it, so coming Back keeps its order. A plain
/// [ChangeNotifier]: the shell holds it, the Browse lists listen.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifies Browse lists that the Browse tab was entered from another tab.
class BrowseTabEntryController extends ChangeNotifier {
  /// Browse became the active destination (from another destination).
  void entered() => notifyListeners();
}

/// One per app session: the shell holds it, the Browse lists listen.
final Provider<BrowseTabEntryController> browseTabEntryProvider =
    Provider<BrowseTabEntryController>((Ref ref) {
      final BrowseTabEntryController controller = BrowseTabEntryController();
      ref.onDispose(controller.dispose);
      return controller;
    });
