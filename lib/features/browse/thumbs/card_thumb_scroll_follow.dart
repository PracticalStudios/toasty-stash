/// The scroll signal of a [CardThumbWarmup] for a list that is a sliver
/// inside someone else's scroll view (EntityChannelGrid, ForYouSliver): it
/// follows the enclosing [Scrollable]'s position and passes the signed
/// pixel delta to [CardThumbWarmup.noteScroll], and the end of a scroll to
/// [CardThumbWarmup.settle], as Browse does from its own controller
/// (browse_thumb_warmup.dart). Without it such a list only built cards, and
/// after D113.1 (the low edge seeded at the first build) never warmed
/// upward when scrolled back up. A rebuild without scrolling moves no
/// pixels, so the live band stays.
///
/// A programmatic jump (jumpTo: a Home re-tap, a refresh, a Reshuffle, a
/// restored offset) builds every item between where it left and where it
/// lands; the warm-up is held through that sweep (no band per few items on
/// the way) and settles once after the frame, past the edge the list will
/// be read from: at the top downward (the built window is measured by one
/// rebuild of the list, as the sweep ran upward), elsewhere onward in the
/// jump's direction. A replaced list ([reset]) warms the same way, after
/// the frame that built it, so a jump that follows issues the only band.
library;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart';

import 'card_thumb_warmup.dart';

class CardThumbScrollFollow {
  CardThumbScrollFollow(this.warmup);

  final CardThumbWarmup warmup;

  ScrollPosition? _position;
  double? _lastPixels;
  String? Function(int index)? _urlOf;
  int? _ahead;

  /// The list's context (rebuilt to measure its built window at the top).
  BuildContext? _context;

  /// Latest after-frame check; older ones do nothing.
  int _token = 0;

  /// A jump landed since the last after-frame check.
  bool _jumped = false;

  /// Called from the list's build: follows the [Scrollable] around
  /// [context] (a new position is followed instead of the old one) and
  /// keeps [urlOf]/[ahead] for the band [settle] warms.
  void follow(
    BuildContext context,
    String? Function(int index) urlOf, {
    int? ahead,
  }) {
    _urlOf = urlOf;
    _ahead = ahead;
    _context = context;
    final ScrollPosition? p = Scrollable.maybeOf(context)?.position;
    if (identical(p, _position)) return;
    _detach();
    _position = p;
    if (p == null) return;
    _lastPixels = p.hasPixels ? p.pixels : null;
    p.addListener(_onScroll);
    p.isScrollingNotifier.addListener(_onScrolling);
  }

  /// The list was replaced (a new generation, a Reshuffle): forgets the
  /// bands and warms the new list once, after the frame that builds it
  /// (or after the jump that follows it in that frame's callbacks).
  void reset() {
    warmup.reset();
    warmup.hold();
    _afterFrame();
  }

  /// Stops following (the list is gone).
  void dispose() {
    _token++;
    _context = null;
    _detach();
  }

  void _detach() {
    final ScrollPosition? p = _position;
    p?.removeListener(_onScroll);
    p?.isScrollingNotifier.removeListener(_onScrolling);
    _position = null;
    _lastPixels = null;
  }

  void _onScroll() {
    final ScrollPosition? p = _position;
    if (p == null || !p.hasPixels) return;
    final double pixels = p.pixels;
    final double? last = _lastPixels;
    _lastPixels = pixels;
    if (last == null || pixels == last) return;
    warmup.noteScroll(pixels - last);
    // A jump (jumpTo, a restored offset) moves without a scroll activity:
    // it ends where it lands, like Browse's ScrollEndNotification, but
    // its builds come in the next layout: settle after that frame.
    if (!p.isScrollingNotifier.value) {
      _jumped = true;
      warmup.hold();
      _afterFrame();
    }
  }

  /// Checks once after the coming frame (a later request replaces an
  /// earlier one, so a jump inside another request's callbacks waits for
  /// its own sweep).
  void _afterFrame() {
    final int token = ++_token;
    final SchedulerBinding b = SchedulerBinding.instance;
    b.addPostFrameCallback((_) {
      if (token == _token) _check();
    });
    b.ensureVisualUpdate();
  }

  void _check() {
    final ScrollPosition? p = _position;
    if (p == null || p.isScrollingNotifier.value) {
      // Gone from a scroll view, or a drag took over (its end settles).
      _jumped = false;
      warmup.release();
      return;
    }
    if (_jumped) {
      _jumped = false;
      final BuildContext? c = _context;
      if (p.hasPixels &&
          p.pixels <= p.minScrollExtent &&
          c is Element &&
          c.mounted) {
        // At the top the list is read downward, but the sweep ran upward
        // and the cards it built last are not the window's bottom: one
        // rebuild notes exactly the built cards, then settle.
        warmup.restartEdges(down: true);
        c.markNeedsBuild();
        _afterFrame();
        return;
      }
    }
    _settle();
  }

  /// A drag or fling ended.
  void _onScrolling() {
    final ScrollPosition? p = _position;
    if (p == null || p.isScrollingNotifier.value) return;
    _settle();
  }

  void _settle() {
    final String? Function(int index)? urlOf = _urlOf;
    if (urlOf != null) {
      warmup.settle(urlOf, ahead: _ahead);
    } else {
      warmup.release();
    }
  }
}
