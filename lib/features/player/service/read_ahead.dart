/// How far a player reads ahead of its playhead (D71.5 r3 B1, D84.12:
/// bandwidth goes to what the user watches first).
///
/// video_player_android runs media3's default load control (50 s ahead,
/// also while paused; see `platform_player_backend.dart`), so a prepared but
/// unwatched Feed card downloaded ~50 s of its original file. The policy
/// is applied by the loopback relay ([ReadAheadRouter]) to the player's
/// start-cached direct file opens:
///
/// * [ReadAhead.held] — a card that is not playing (the Feed's next card):
///   [ReadAhead.heldBytes] (3 MiB, the file's index at the front) plus
///   [ReadAhead.heldAhead] (2 s) of the file's average rate per request,
///   enough for its first frame and media3's 1 s start buffer (the 2 MiB
///   start cache covers part of it); then only a trickle until it becomes
///   current. With no duration known, [ReadAhead.heldBytesNoRate]. A fixed
///   3 MiB is under 1 s above ~25 Mbit/s (4K): such a neighbour never
///   became ready, and its open then waited out the 20 s timeout when it
///   was swiped to (instant play, 2026-10-03); the larger of 3 MiB and 2 s
///   still missed a long high-frame-rate file whose index alone is over
///   1 s of media (instant-play review r1 B3).
/// * [ReadAhead.window] — the card that plays: up to [ReadAhead.ahead]
///   (30 s) past the playhead, and every request (a start, a seek) gets
///   [ReadAhead.floor] (15 s) at once — the old app's 15 s / 30 s buffer
///   (`reels_pool_policy.dart`), so start and seek are never held.
/// * [ReadAhead.unlimited] — the player's own default (the watch page).
///
/// Seconds become bytes by the file's average rate (bytes × seconds /
/// duration); with no duration yet the window does not cap.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../relay/media_relay.dart'
    show MediaRouter, ReadAheadCap, ReadAheadRouter;
import 'player_types.dart';

enum ReadAheadMode { unlimited, held, window }

@immutable
class ReadAhead {
  const ReadAhead._(this.mode);

  static const ReadAhead unlimited = ReadAhead._(ReadAheadMode.unlimited);
  static const ReadAhead held = ReadAhead._(ReadAheadMode.held);
  static const ReadAhead window = ReadAhead._(ReadAheadMode.window);

  final ReadAheadMode mode;

  /// Per-request allowance of a held player for the file's index (MP4
  /// `moov`), on top of [heldAhead].
  static const int heldBytes = 3 * 1024 * 1024;

  /// Media a held player may read per request on top of [heldBytes]:
  /// twice media3's 1 s start buffer (`DEFAULT_BUFFER_FOR_PLAYBACK_MS`,
  /// media3 1.9.2), so it reaches ready. Data per held neighbour: 3 MiB +
  /// 2 s, e.g. 5.6 MB at 10 Mbit/s, 13.1 MB at 40 Mbit/s, 23.1 MB at
  /// 80 Mbit/s.
  static const Duration heldAhead = Duration(seconds: 2);

  /// Held allowance when the file's duration (so its rate) is unknown:
  /// 3 MiB + 2 s at ~33 Mbit/s. Such a neighbour that still does not get
  /// ready gets its full window the moment it settles, so it never stalls.
  static const int heldBytesNoRate = 11 * 1024 * 1024;

  /// Most a playing player reads past its playhead.
  static const Duration ahead = Duration(seconds: 30);

  /// What every request of a playing player may read at once.
  static const Duration floor = Duration(seconds: 15);

  @override
  String toString() => 'ReadAhead.${mode.name}';
}

/// A player service whose reading ahead can be capped.
abstract interface class PlayerReadAhead {
  void setReadAhead(ReadAhead policy);
}

/// Keeps the relay's cap of a player service's current open in step with
/// its [ReadAhead] policy and playhead. One cap message per policy change
/// and at most one per second of playback (the window moves in whole
/// seconds). O(1) per state change.
class ReadAheadDriver {
  ReadAheadDriver(this._router, this._state);

  final MediaRouter _router;
  final ValueListenable<PlayerSnapshot> _state;

  ReadAhead _policy = ReadAhead.unlimited;
  Uri? _url;

  /// The scene's duration from its metadata (the player's own is not
  /// known before it is ready, when a held cap is already needed).
  Duration _mediaDuration = Duration.zero;
  ReadAheadCap? _sent;
  bool _listening = false;

  ReadAhead get policy => _policy;

  set policy(ReadAhead p) {
    _policy = p;
    final bool listen = p.mode == ReadAheadMode.window;
    if (listen != _listening) {
      _listening = listen;
      listen ? _state.addListener(_push) : _state.removeListener(_push);
    }
    _push();
  }

  /// The service opened [startUrl] (a start-cached direct file) of a
  /// scene of [duration] (metadata, when known): its cap is sent before
  /// the native player makes its first request.
  void opened(Uri startUrl, {Duration? duration}) {
    _url = startUrl;
    _mediaDuration = duration ?? Duration.zero;
    _sent = null;
    _push();
  }

  /// The cap for the policy and the playhead now (null: no cap).
  ReadAheadCap? capNow() {
    switch (_policy.mode) {
      case ReadAheadMode.unlimited:
        return null;
      case ReadAheadMode.held:
        // The open's metadata first: the snapshot may still carry the
        // slot's previous scene while this one opens.
        final int ms =
            (_mediaDuration > Duration.zero
                    ? _mediaDuration
                    : _state.value.duration)
                .inMilliseconds;
        if (ms <= 0) {
          return const ReadAheadCap(floorBytes: ReadAhead.heldBytesNoRate);
        }
        return ReadAheadCap(
          floorBytes: ReadAhead.heldBytes,
          // A file shorter than 2 s may be read whole.
          floorFraction: math.min(1, ReadAhead.heldAhead.inMilliseconds / ms),
        );
      case ReadAheadMode.window:
        final PlayerSnapshot s = _state.value;
        final int d = s.duration.inSeconds;
        if (d <= 0) return null;
        final int until = s.position.inSeconds + ReadAhead.ahead.inSeconds;
        if (until >= d) return null;
        return ReadAheadCap(
          floorFraction: ReadAhead.floor.inSeconds / d,
          untilFraction: until / d,
        );
    }
  }

  void _push() {
    final Uri? url = _url;
    final MediaRouter r = _router;
    if (url == null || r is! ReadAheadRouter) return;
    final ReadAheadCap? cap = capNow();
    if (cap == _sent) return;
    _sent = cap;
    (r as ReadAheadRouter).capReadAhead(url, cap);
  }

  /// Stops following the playhead and lifts the cap of the last open.
  void dispose() {
    if (_listening) _state.removeListener(_push);
    _listening = false;
    final Uri? url = _url;
    final MediaRouter r = _router;
    if (url != null && _sent != null && r is ReadAheadRouter) {
      (r as ReadAheadRouter).capReadAhead(url, null);
    }
    _url = null;
  }
}
