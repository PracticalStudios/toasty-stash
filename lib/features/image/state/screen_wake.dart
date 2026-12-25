import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/logging.dart';
import 'image_slideshow.dart';

/// Keeps the screen on or lets it sleep again.
abstract class ScreenWake {
  Future<void> keepOn(bool on);
}

/// [ScreenWake] through the platform wakelock (Android `FLAG_KEEP_SCREEN_ON`,
/// as the fork's `keepScreenOn`).
class PlatformScreenWake implements ScreenWake {
  const PlatformScreenWake();

  @override
  Future<void> keepOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (e) {
      logger.warn('Screen wake could not be changed: $e');
    }
  }
}

final Provider<ScreenWake> screenWakeProvider = Provider<ScreenWake>(
  (Ref ref) => const PlatformScreenWake(),
);

/// One owner of the screen-on flag, which is a single global switch used by
/// the slideshow and by every video player: the screen stays on while at
/// least one [hold] asks for it. O(1) per change, one entry per holder.
class ScreenWakeHolds {
  ScreenWakeHolds(this._wake);

  final ScreenWake _wake;
  final Set<Object> _on = <Object>{};

  /// A new holder; its `keepOn` only adds or drops its own wish.
  ScreenWake hold() => _ScreenHold(this);

  Future<void> _set(Object holder, bool on) async {
    final bool was = _on.isNotEmpty;
    on ? _on.add(holder) : _on.remove(holder);
    if (_on.isNotEmpty != was) await _wake.keepOn(!was);
  }
}

class _ScreenHold implements ScreenWake {
  _ScreenHold(this._holds);

  final ScreenWakeHolds _holds;

  @override
  Future<void> keepOn(bool on) => _holds._set(this, on);
}

final Provider<ScreenWakeHolds> screenWakeHoldsProvider =
    Provider<ScreenWakeHolds>(
      (Ref ref) => ScreenWakeHolds(ref.watch(screenWakeProvider)),
    );

/// Keeps the screen on exactly while [slideshow] runs (enabled and not
/// paused by the details overlay), like the fork's
/// `keepScreenOn(slideshowActive)`; releases it on [dispose]. O(1) per
/// slideshow change.
class SlideshowWakeLock {
  SlideshowWakeLock(this.slideshow, this.wake) {
    slideshow.addListener(_sync);
    _sync();
  }

  final ImageSlideshow slideshow;
  final ScreenWake wake;
  bool _held = false;

  /// Whether the screen is being kept on (tests).
  @visibleForTesting
  bool get held => _held;

  void _sync() => _set(slideshow.active);

  void _set(bool on) {
    if (on == _held) return;
    _held = on;
    wake.keepOn(on);
  }

  void dispose() {
    slideshow.removeListener(_sync);
    _set(false);
  }
}
