import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';

import '../theme/tokens.dart';
import 'tab_pages.dart';

/// Rapid-input navigation rules (INTERACTION-MOTION-SPEC §2, ADR-03):
/// * an identical push onto an identical top route is a no-op;
/// * forward intents issued while a push transition runs are queued and
///   the LAST one wins (never silently dropped);
/// * switching destination clears pending forward intents.
/// Backs are handled by the platform navigator and accumulate naturally.
class NavIntents {
  NavIntents(this._router, {Duration? settle})
    : _settle = settle ?? StashTokens.durPush;

  final GoRouter _router;
  final Duration _settle;
  Timer? _transition;
  String? _pending;

  /// Location currently on top of the active branch stack.
  String get currentLocation => topLocation(_router);

  bool get isTransitioning => _transition?.isActive ?? false;

  /// Pushes [location] honoring the queue semantics above.
  void push(String location) {
    if (isTransitioning) {
      _pending = location; // last forward intent wins
      return;
    }
    if (location == currentLocation) return; // identical push: no-op
    // On the tab shown now, overlays above the tabs closed first; a page
    // of another tab too, so Back returns here (cross-tab jumps).
    openTabPage(_router, location);
    _transition = Timer(_settle, _flush);
  }

  void _flush() {
    final String? next = _pending;
    _pending = null;
    if (next != null) push(next);
  }

  /// Called when the user switches destination: pending forwards are dropped
  /// because they belonged to the previous destination's stack.
  void clearPending() {
    _pending = null;
  }

  void dispose() {
    _transition?.cancel();
    _pending = null;
  }
}

/// App-wide navigation intents bound to the active router.
final Provider<NavIntents> navIntentsProvider = Provider<NavIntents>((ref) {
  final NavIntents intents = NavIntents(ref.watch(appRouterProvider));
  ref.onDispose(intents.dispose);
  return intents;
});
