/// Card previews (D54.2, D68), the player side: a card plays its Stash
/// preview clip (`/scene/<id>/preview`, a muted looping mp4), one at a
/// time: the card nearest the centre of a one-column list after it
/// settles, like YouTube Home, or the card a finger holds, anywhere.
///
/// * One player service at most, holding at most one native player; it is
///   released (not just paused) whenever no card plays, so nothing runs
///   when idle.
/// * Budget (D44/ADR-08): a preview starts only while the device's native
///   player budget has room, never while the mini player is shown (the
///   mini player has priority), and as a preview player it is the first
///   one stopped when the user starts playback.
/// * Setting: "Preview videos on Home" (On / Off, [previewsAllowed]); Off
///   stops autoplay and hold to preview alike (D68.4).
///   This is a local app, so previews never consult the metered-network
///   rule or Android's Data Saver (D59.9/10). Clips go through the session
///   relay (key-scoped, like every source), not the start cache: generated
///   previews carry no file fingerprint, and D44.3 never serves stale
///   bytes.
///
/// Cost: a switch is O(1) player work; a clip is ≈ 0.8 MB on the fixture
/// server (12 × 0.75 s segments at 640 px).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../player/service/native_player_budget.dart';
import '../../player/service/player_service.dart';
import '../../settings/prefs/app_preferences.dart' show HomePreviews;

/// Whether previews may play under [mode]: only "Off" stops them. This is
/// a local app, so metering and Data Saver never apply (D59.9/10).
bool previewsAllowed(HomePreviews mode) => mode != HomePreviews.off;

/// Share of [card] inside [viewport] (0..1).
double visibleShare(Rect card, Rect viewport) {
  final double area = card.width * card.height;
  if (area <= 0) return 0;
  final Rect i = card.intersect(viewport);
  if (i.width <= 0 || i.height <= 0) return 0;
  return (i.width * i.height) / area;
}

/// Whether the cards in view form one column (D68.1): every card that
/// shows in [viewport] has the same left edge and width, and there are
/// two or more of them, or the one card is wider than half the list (no
/// room for a second column). Decided from the layout, not the device, so
/// a one-column tablet list qualifies and any grid does not. O(cards).
bool singleColumn(Iterable<Rect> cards, Rect viewport) {
  Rect? first;
  int shown = 0;
  for (final Rect r in cards) {
    if (visibleShare(r, viewport) <= 0) continue;
    shown++;
    final Rect f = first ??= r;
    if ((r.left - f.left).abs() > 1 || (r.width - f.width).abs() > 1) {
      return false;
    }
  }
  if (first == null) return false;
  return shown >= 2 || first.width > viewport.width / 2;
}

/// The card nearest the centre of [viewport] (D68.1): of the cards at
/// least [minShare] in view, the one whose centre is closest to the
/// viewport's centre; on a tie the upper one. O(cards).
T? nearestCentre<T>(
  Iterable<(T, Rect)> cards,
  Rect viewport, {
  double minShare = CardPreviews.minShare,
}) {
  T? best;
  double bestDistance = double.infinity;
  Rect? bestRect;
  for (final (T id, Rect r) in cards) {
    if (visibleShare(r, viewport) < minShare) continue;
    final double d = (r.center - viewport.center).distance;
    final bool better =
        best == null ||
        d < bestDistance - 0.5 ||
        ((d - bestDistance).abs() <= 0.5 && r.top < bestRect!.top);
    if (better) {
      best = id;
      bestDistance = d;
      bestRect = r;
    }
  }
  return best;
}

/// The one preview player of a Home or Browse list.
class CardPreviews {
  CardPreviews({
    required this.create,
    required this.budget,
    required this.allowed,
    required this.blocked,
  });

  /// Least share of a card in view for it to play.
  static const double minShare = 0.6;

  /// Makes a preview player service (the session's preview factory).
  final PlayerService Function() create;

  /// The shared native player budget (null: not known yet; nothing
  /// plays).
  final NativePlayerBudget? Function() budget;

  /// Setting and network allow previews now.
  final Future<bool> Function() allowed;

  /// Something with priority is showing (the mini player).
  final bool Function() blocked;

  /// The card (its layer token) that plays, or null.
  final ValueNotifier<Object?> active = ValueNotifier<Object?>(null);

  PlayerService? _svc;
  int _serial = 0;
  bool _paused = false;
  bool _disposed = false;

  /// Players started so far (tests, diagnostics).
  int started = 0;

  /// The player of the card playing, or null.
  PlayerService? get player => _svc;

  /// Whether a player is held (native or opening).
  bool get holding => _svc != null;

  /// Whether a preview could start now (a hold asks before it takes the
  /// gesture): nothing with priority shows and the budget has room, or
  /// this list already holds the player it would reuse.
  bool get canStart {
    if (_disposed || blocked()) return false;
    final NativePlayerBudget? b = budget();
    return b != null && (holding || !b.atCap);
  }

  /// Plays [url] muted and looping for card [token]. The card playing
  /// before is released first (break before make), so this list never
  /// holds two native players.
  Future<void> play(Object token, String id, String url) async {
    if (_disposed) return;
    if (identical(active.value, token) && _svc != null) {
      if (_paused) {
        _paused = false;
        await _svc!.play();
      }
      return;
    }
    final int serial = ++_serial;
    await _release();
    if (blocked()) return;
    if (!await allowed() || _disposed || serial != _serial || blocked()) {
      return;
    }
    final NativePlayerBudget? b = budget();
    if (b == null || b.atCap) return;
    final PlayerService svc = create();
    _svc = svc;
    _paused = false;
    started++;
    active.value = token;
    if (svc is PlayerVolumeControl) {
      await (svc as PlayerVolumeControl).setVolume(0);
    }
    await svc.setLooping(true);
    if (serial != _serial || _disposed) return;
    await svc.open(PlayerOpenRequest.directUrl(id: id, url: url));
  }

  /// Pauses the card playing (fast scroll); [play] on the same card
  /// resumes it.
  void pause() {
    final PlayerService? s = _svc;
    if (s == null || _paused) return;
    _paused = true;
    unawaited(s.pause());
  }

  /// The app is back: the card playing goes on (one that opened while the
  /// app was away was held).
  void resume() {
    if (!_disposed && !_paused) unawaited(_svc?.play());
  }

  /// Stops and releases the player (card left, list hidden, Off).
  Future<void> release() async {
    _serial++;
    await _release();
  }

  Future<void> _release() async {
    final PlayerService? s = _svc;
    _svc = null;
    _paused = false;
    if (!_disposed) active.value = null;
    if (s != null) await s.dispose();
  }

  void dispose() {
    if (_disposed) return;
    _serial++;
    final PlayerService? s = _svc;
    _svc = null;
    _disposed = true;
    active.dispose();
    if (s != null) unawaited(s.dispose());
  }
}
