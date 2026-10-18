import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Cold start reveal (owner decision 2026-10-18): the Android splash stays
/// on screen until the first screen is ready, then its normal exit reveals
/// that screen in place. No slide, and nothing animates in right after.
///
/// How: Flutter's first frame is deferred ([WidgetsBinding.deferFirstFrame])
/// from [hold] in `main`. Frames are still built, laid out and painted, but
/// none reaches the engine, and the Android embedding keeps the window from
/// drawing until Flutter shows its first frame. So the system splash
/// (Android 12+) or the launch theme's background (older Android) stays up.
/// The screen that is ready calls [ready]; the next frame is the first one
/// shown, and the splash exit runs over it.
///
/// * Ready means: the start gate routed to setup or the server list and that
///   page was built; or the shell and Home were built and For you shows the
///   cards saved on the device, or its loading placeholders when nothing is
///   saved. Nothing waits for the network.
/// * [holdCap]: the hold never lasts more than this past the end of the
///   first frame (the moment the splash left before this change). A slow or
///   unreachable server, a slow disk or a screen that never reports in is
///   then shown as it is.
/// * [settled] turns true once the first frame was drawn and the system's
///   splash exit had time to run ([exitAllowance]); motion that should not
///   start during the reveal (the For you preview video) waits for it.
///
/// Without [hold] (tests, or after the reveal) [ready] does nothing and
/// [settled] is true.
abstract final class LaunchReveal {
  /// Longest the splash is held past the first frame.
  static const Duration holdCap = Duration(milliseconds: 1500);

  /// The cap timer fires this much before [holdCap]: a timer runs only
  /// between frames, and a long frame behind the splash made it fire up to
  /// about 130 ms late on the emulator. Part of [holdCap], not a second cap.
  static const Duration _capSlack = Duration(milliseconds: 150);

  /// Time given to the system's splash exit after the first frame is drawn.
  /// The exit belongs to the system (no exit listener in MainActivity), so
  /// this is an allowance, not a signal.
  static const Duration exitAllowance = Duration(milliseconds: 700);

  /// `extra` of the start gate's hop to the first destination: that page
  /// appears with no transition (no push slide at launch).
  static const String hopExtra = 'launch-hop';

  static bool _started = false;
  static bool _holding = false;
  static Timer? _cap;
  static final Stopwatch _since = Stopwatch();
  static int? _firstFrameMs;
  static final ValueNotifier<bool> _settled = ValueNotifier<bool>(true);

  /// The first frame is held back.
  static bool get holding => _holding;

  /// False from [hold] until the reveal has finished.
  static ValueListenable<bool> get settled => _settled;

  /// Whether [extra] marks the start gate's hop ([hopExtra]).
  static bool isHop(Object? extra) => extra == hopExtra;

  /// Defers the first frame. Call once in `main`, before `runApp`; later
  /// calls do nothing.
  static void hold() {
    if (_started) return;
    _started = true;
    _holding = true;
    _settled.value = false;
    _since.start();
    developer.Timeline.instantSync('LaunchReveal hold');
    WidgetsBinding.instance.deferFirstFrame();
    // The cap counts from the end of the first frame: before the hold, that
    // frame took the splash down.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_holding) return;
      _firstFrameMs = _since.elapsedMilliseconds;
      _cap ??= Timer(holdCap - _capSlack, () => _release('cap'));
    });
  }

  /// The first screen is ready ([reason] names it in the timeline): the
  /// next frame is shown. Does nothing when nothing is held.
  static void ready(String reason) {
    if (!_holding) return;
    // Outside the frame: a warm-up frame cannot be scheduled from inside
    // one, and the frame that reported ready has been built by then.
    Timer.run(() => _release(reason));
  }

  /// [ready] after the frame in progress (or the next one) is built.
  static void readyAfterFrame(String reason) {
    if (!_holding) return;
    SchedulerBinding.instance.addPostFrameCallback((_) => ready(reason));
    SchedulerBinding.instance.scheduleFrame();
  }

  static void _release(String reason) {
    if (!_holding) return;
    _holding = false;
    _cap?.cancel();
    _cap = null;
    developer.Timeline.instantSync(
      'LaunchReveal release',
      arguments: <String, String>{'reason': reason},
    );
    // Profile and debug builds say when and why (device timing checks).
    if (!kReleaseMode) {
      final int now = _since.elapsedMilliseconds;
      final int? first = _firstFrameMs;
      debugPrint(
        'LaunchReveal: shown ($reason) $now ms after hold, '
        '${first == null ? '-' : now - first} ms held past the first frame',
      );
    }
    WidgetsBinding.instance.allowFirstFrame();
    unawaited(
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
        Timer(exitAllowance, () {
          developer.Timeline.instantSync('LaunchReveal settled');
          _settled.value = true;
        });
      }),
    );
  }
}
