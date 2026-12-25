import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/player/mini/mini_player.dart' show miniPlayerProvider;
import '../app.dart';

import '../theme/tokens.dart';
import 'tab_pages.dart';

/// Rapid-input navigation rules (INTERACTION-MOTION-SPEC §2, ADR-03):
/// * an identical push onto an identical top route is a no-op;
/// * forward intents issued while a push transition runs are queued and
///   the LAST one wins (never silently dropped);
/// * switching destination clears pending forward intents.
/// * D241: opening the player for the scene docked in the mini player
///   with no start point (a list, card or link) grows the mini player
///   back instead ([expandDocked]); a start point (a marker) still opens
///   the player page, which seeks the running video.
/// Backs are handled by the platform navigator and accumulate naturally.
class NavIntents {
  NavIntents(this._router, {Duration? settle, this.expandDocked})
    : _settle = settle ?? StashTokens.durPush;

  final GoRouter _router;

  /// Grows the mini player back when it shows [sceneId]; false when it
  /// does not (the push goes ahead). Null: no mini player (tests).
  final bool Function(String sceneId)? expandDocked;
  final Duration _settle;
  Timer? _transition;
  (String, void Function()?)? _pending;

  /// Location currently on top of the active branch stack.
  String get currentLocation => topLocation(_router);

  bool get isTransitioning => _transition?.isActive ?? false;

  /// Pushes [location] honoring the queue semantics above.
  ///
  /// [onNewPage] (D260, "Play all") asks for a player page of its own even
  /// when the mini player shows that video. It runs right before the page is
  /// pushed, and never when this intent is dropped, so what it records
  /// belongs to that page alone.
  void push(String location, {void Function()? onNewPage}) {
    if (isTransitioning) {
      _pending = (location, onNewPage); // last forward intent wins
      return;
    }
    if (location == currentLocation) return; // identical push: no-op
    final String? scene = playerSceneWithoutStart(location);
    if (onNewPage == null &&
        scene != null &&
        (expandDocked?.call(scene) ?? false)) {
      return;
    }
    onNewPage?.call();
    // On the tab shown now, overlays above the tabs closed first; a page
    // of another tab too, so Back returns here (cross-tab jumps).
    openTabPage(_router, location);
    _transition = Timer(_settle, _flush);
  }

  void _flush() {
    final (String, void Function()?)? next = _pending;
    _pending = null;
    if (next != null) push(next.$1, onNewPage: next.$2);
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

/// The scene of a player location (`/player/scene/<id>`) that names no
/// start point (`t`), else null. O(length of [location]).
String? playerSceneWithoutStart(String location) {
  final Uri? uri = Uri.tryParse(location);
  if (uri == null || uri.queryParameters.containsKey('t')) return null;
  final List<String> parts = uri.pathSegments;
  if (parts.length != 3 || parts[0] != 'player' || parts[1] != 'scene') {
    return null;
  }
  return parts[2].isEmpty ? null : parts[2];
}

/// App-wide navigation intents bound to the active router.
final Provider<NavIntents> navIntentsProvider = Provider<NavIntents>((ref) {
  final NavIntents intents = NavIntents(
    ref.watch(appRouterProvider),
    expandDocked: (String id) =>
        ref.read(miniPlayerProvider).expandIfShowing(id),
  );
  ref.onDispose(intents.dispose);
  return intents;
});
