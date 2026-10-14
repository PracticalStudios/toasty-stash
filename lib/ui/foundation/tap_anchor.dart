/// Where the last tap landed, so a window opened by that tap can hang
/// from the control that was tapped (D60.5) even when the code that opens
/// it only holds its screen's context. [StashPressable] switches the
/// tracking on; it is one global pointer route that stores one offset and
/// one time per pointer-down (no hit test until a window asks).
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

abstract final class StashTapAnchor {
  static bool _tracking = false;
  static Offset? _at;
  static DateTime? _stamp;

  /// A tap older than this no longer names the control that opened a
  /// window (the window was opened by something else, e.g. a key).
  static const Duration fresh = Duration(milliseconds: 1500);

  /// Starts recording pointer-downs (idempotent).
  static void ensureTracking() {
    if (_tracking) return;
    _tracking = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onEvent);
  }

  static void _onEvent(PointerEvent e) {
    if (e is PointerDownEvent) {
      _at = e.position;
      _stamp = DateTime.now();
    }
  }

  /// Forgets the last tap (tests).
  @visibleForTesting
  static void reset() {
    _at = null;
    _stamp = null;
  }

  /// The global rect of the control under the last fresh tap: the
  /// smallest box on the hit path that is at least [minSide] on both
  /// sides (a touch target, not the icon glyph inside it) and smaller
  /// than half the screen (not the page). Null when there is none.
  static Rect? lastTarget({double minSide = 32}) {
    final Offset? at = _at;
    final DateTime? stamp = _stamp;
    if (at == null || stamp == null) return null;
    if (DateTime.now().difference(stamp) > fresh) return null;
    final WidgetsBinding b = WidgetsBinding.instance;
    final Iterable<RenderView> views = b.renderViews;
    if (views.isEmpty) return null;
    final RenderView view = views.first;
    final Size screen = view.size;
    final HitTestResult result = HitTestResult();
    b.hitTestInView(result, at, view.flutterView.viewId);
    Rect? best;
    for (final HitTestEntry entry in result.path) {
      final HitTestTarget t = entry.target;
      if (t is! RenderBox || !t.attached || !t.hasSize) continue;
      final Size s = t.size;
      if (s.width < minSide || s.height < minSide) continue;
      if (s.width * s.height > screen.width * screen.height / 2) continue;
      final Rect r = t.localToGlobal(Offset.zero) & s;
      if (best == null || r.width * r.height < best.width * best.height) {
        best = r;
      }
    }
    return best;
  }
}
