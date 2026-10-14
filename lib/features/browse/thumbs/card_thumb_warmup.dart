/// Bounded thumbnail read-ahead for card lists (D113.1): the thumbnails of
/// the cards just past the built edge are fetched at
/// [ImageFetchPriority.background], so a card usually shows its picture on
/// the first frame it scrolls into view instead of popping in.
///
/// * Bounded: at most [ahead] items past the built edge (≈ half a screen of
///   cards), never the whole list, and never the cards already built (their
///   own foreground load started).
/// * One band at a time: a new band is issued before the previous one is
///   cancelled ([ImageFetchCancel]), so URLs both bands want keep going;
///   work the user flung past stops, and at most one band downloads.
/// * Fast flings ([noteScroll] over [fastSpeedNow]) issue no band at all and
///   cancel the one running; [settle] warms where the list lands, so a fling
///   never fires a band per frame at the server.
/// * Background priority: a card on screen (foreground) always goes first
///   ([SessionImageLoader] promotes it), and the loader's own limits (6
///   downloads at once, 64 MiB a response) are unchanged.
/// * No decode and no widget: only bytes into the disk cache (or an
///   in-flight job the card later joins); nothing changes visually.
///
/// A list calls [noteBuilt] from its item builder with the index being
/// built, a URL lookup, and [noteScroll]/[settle] from its scroll
/// notifications. The band follows the leading edge down and the trailing
/// edge up. The direction comes from the scroll ([noteScroll]'s sign) and
/// from builds past the edges seen so far; a rebuild of cards already built
/// (a page landing, a list state change) changes neither, so the live band
/// stays. Cost: O(ahead) per new band, O(1) per built item or scroll.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;

import '../../../data/media/session_images.dart';

class CardThumbWarmup {
  CardThumbWarmup({required this.loader, this.ahead = 8}) : assert(ahead > 0);

  /// Scroll speed (logical px/s) over which the list counts as flinging:
  /// no band is issued, the running one is cancelled. The floor: on a fast
  /// link it scales with the loader's scroll-load threshold ([fastSpeedNow]).
  static const double fastSpeed = 1500;

  /// [fastSpeed] times the session's scroll-load threshold (screens per
  /// second, 1 on a slow or unmeasured link; thumbnail-speed fix 4): on a
  /// LAN the band keeps warming through the scrolls whose on-screen cards
  /// also keep loading. O(1).
  double fastSpeedNow() {
    final double s = loader()?.scrollLoadScreensPerSecond() ?? 1;
    return fastSpeed * (s > 1 ? s : 1);
  }

  /// The session's image loader, read fresh each band (null without a
  /// session: nothing warms).
  final SessionImageLoader? Function() loader;

  /// Most items fetched past the built edge.
  final int ahead;

  ImageFetchCancel? _batch;

  /// Highest index built so far (a down band follows it).
  int _high = -1;

  /// Lowest index built so far (an up band follows it).
  int _low = 1 << 30;

  /// Highest index a down band was issued through.
  int _through = -1;

  /// Lowest index an up band was issued down to.
  int _before = 1 << 30;

  /// The edge that advanced last: a down band, or an up one.
  bool _down = true;

  /// Something was built (a band can be issued).
  bool _built = false;

  /// Builds move the edges but issue no band ([hold]) until [settle] or
  /// [release]: a programmatic jump's build sweep, a replaced list.
  bool _held = false;

  // Speed window (≥ 30 ms: two frames).
  Duration? _speedStart;
  double _speedTravel = 0;
  bool _fast = false;

  /// Bands issued so far (tests, diagnostics).
  @visibleForTesting
  int bands = 0;

  /// URLs of the current band (tests, diagnostics).
  @visibleForTesting
  final List<Uri> warmed = <Uri>[];

  /// Whether a fast fling is on (tests).
  bool get fast => _fast;

  /// The list scrolled [delta] px since the last call (positive: toward
  /// the end, negative: back toward the start; a caller that passes only
  /// the distance keeps the build-driven direction). Over [fastSpeed] the
  /// fling's bands are skipped.
  void noteScroll(double delta) {
    if (delta < 0 && _down) {
      // Turned back up: the up edge is wherever the next build lands.
      _down = false;
      _low = 1 << 30;
      _before = 1 << 30;
    } else if (delta > 0 && !_down) {
      // Turned down again: the down edge is wherever the next build lands.
      _down = true;
      _high = -1;
      _through = -1;
    }
    final double travel = delta.abs();
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final Duration? start = _speedStart;
    if (start == null || now < start) {
      _speedStart = now;
      _speedTravel = travel;
      return;
    }
    _speedTravel += travel;
    final int us = (now - start).inMicroseconds;
    if (us < 30000) return;
    _fast = _speedTravel / (us / 1e6) > fastSpeedNow();
    _speedStart = now;
    _speedTravel = 0;
  }

  /// [index] was built by a lazy list; [urlOf] gives an item's thumbnail
  /// URL or null. Warms the band past the built edge once per band. [ahead]
  /// overrides the instance default (a wide grid warms a wider band, so it
  /// still covers about half a screen).
  void noteBuilt(int index, String? Function(int index) urlOf, {int? ahead}) {
    final int n = ahead ?? this.ahead;
    _built = true;
    if (index > _high) {
      _high = index;
      // Both edges start at the first build (D113.1 fix): otherwise the
      // first rebuild of a built card, with `_low` still unset, read as an
      // upward move and cancelled the live down band.
      if (index < _low) _low = index;
      _down = true;
      if (_held) return;
      if (_fast) {
        _through = index + n;
        cancel();
      } else if (index > _through) {
        _through = index + n;
        _warm(index + 1, _through, urlOf);
      }
    } else if (index < _low) {
      _low = index;
      _down = false;
      if (_held) return;
      if (_fast) {
        _before = index - n;
        cancel();
      } else if (index < _before) {
        _before = index - n;
        _warm(_before, index - 1, urlOf);
      }
    }
  }

  /// The list settled (a scroll or fling ended): warms the band past the
  /// built edge now, for the bands a fast scroll skipped. O(ahead).
  void settle(String? Function(int index) urlOf, {int? ahead}) {
    _held = false;
    _fast = false;
    _speedStart = null;
    _speedTravel = 0;
    if (!_built) return;
    // Turned, nothing built since: the new edge is not known yet; the live
    // band stays.
    if (_down ? _high < 0 : _low == 1 << 30) return;
    final int n = ahead ?? this.ahead;
    if (_down) {
      _through = _high + n;
      _warm(_high + 1, _through, urlOf);
    } else {
      _before = _low - n;
      _warm(_before, _low - 1, urlOf);
    }
  }

  /// Builds from now on move the edges but issue no band, and do not
  /// cancel the live one, until [settle] (which warms past the edge they
  /// reached) or [release]. A programmatic jump builds every item between
  /// where it left and where it lands (descending on a jump up): without
  /// this it issued a band per [ahead] items on the way.
  void hold() => _held = true;

  /// Ends a [hold] without a band (a drag took over: its end settles).
  void release() => _held = false;

  /// Forgets the edges (the live band stays) so the next builds measure
  /// the cards built now, read toward the end ([down]) or the start; with
  /// [hold] and a rebuild of the list, the next [settle] warms past the
  /// built window's edge in that direction. O(1).
  void restartEdges({required bool down}) {
    _down = down;
    _high = -1;
    _low = 1 << 30;
    _through = -1;
    _before = 1 << 30;
  }

  /// Forgets the bands: the next [noteBuilt] warms afresh (a new list
  /// generation). Cancels what is in flight.
  void reset() {
    _held = false;
    _high = -1;
    _low = 1 << 30;
    _through = -1;
    _before = 1 << 30;
    _down = true;
    _built = false;
    _fast = false;
    _speedStart = null;
    _speedTravel = 0;
    cancel();
  }

  /// Cancels the band in flight (the list is gone).
  void cancel() {
    _batch?.cancel();
    _batch = null;
    warmed.clear();
  }

  void _warm(int from, int to, String? Function(int index) urlOf) {
    final SessionImageLoader? l = loader();
    if (l == null || l.isClosed) {
      cancel();
      return;
    }
    final ImageFetchCancel batch = ImageFetchCancel();
    bands++;
    warmed.clear();
    for (int i = math.max(0, from); i <= to; i++) {
      final String? url = urlOf(i);
      final Uri? u = url == null || url.isEmpty ? null : Uri.tryParse(url);
      if (u == null || !(u.isScheme('http') || u.isScheme('https'))) continue;
      // Stash's generated default is an SVG Flutter cannot decode: never
      // fetched by a card, so never warmed (the card shows its name).
      if (SessionImageLoader.isDefaultImageUrl(u)) continue;
      warmed.add(u);
      l
          .fetch(u, priority: ImageFetchPriority.background, cancel: batch)
          .ignore();
    }
    // Issued after the new band, so work both bands want goes on.
    final ImageFetchCancel? old = _batch;
    _batch = batch;
    old?.cancel();
  }
}
