import 'dart:async';

import 'package:flutter/foundation.dart';

/// Viewer slideshow (fork `ImageDetailsViewModel` slideshow / pulse):
///
/// * [enabled] is slideshow mode; [paused] holds it while the details
///   overlay is open; it runs only when enabled and not paused.
/// * Every image shows for [interval] once it is on screen. While the
///   current image is still loading the timer waits ([imageLoading]); if
///   it never shows, the slideshow moves on after [loadTimeout] plus the
///   interval (fork: 10 s timeout, then pulse).
/// * Any user action on the viewer restarts the wait ([pulse]).
/// * At the last image the slideshow stops and [onEnded] runs (the fork
///   stayed on the last image; the viewer also says so).
///
/// One timer at a time; O(1) per call.
class ImageSlideshow extends ChangeNotifier {
  ImageSlideshow({
    required this.advance,
    this.interval = defaultInterval,
    this.loadTimeout = const Duration(seconds: 10),
  });

  /// Fork default slideshow duration (5 s).
  static const Duration defaultInterval = Duration(seconds: 5);

  /// Moves to the next image; false at the end of the list.
  final bool Function() advance;

  /// Called when the slideshow stopped at the last image.
  VoidCallback? onEnded;

  Duration interval;
  final Duration loadTimeout;

  bool _enabled = false;
  bool _paused = false;

  /// A clip on screen is playing; no timer runs until it ends.
  bool _clipPlaying = false;
  Timer? _timer;
  bool _disposed = false;

  bool get enabled => _enabled;
  bool get paused => _paused;
  bool get active => _enabled && !_paused;

  /// Whether a timer is armed (tests).
  bool get armed => _timer?.isActive ?? false;

  void start() {
    _enabled = true;
    _paused = false;
    _notify();
    pulse();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (!_enabled) return;
    _enabled = false;
    _paused = false;
    _notify();
  }

  void toggle() => _enabled ? stop() : start();

  /// Holds the slideshow (details overlay open).
  void pause() {
    if (!_enabled || _paused) return;
    _paused = true;
    _timer?.cancel();
    _notify();
  }

  void resume() {
    if (!_enabled || !_paused) return;
    _paused = false;
    _notify();
    pulse();
  }

  /// The current image is loading: wait for it, at most [loadTimeout].
  void imageLoading() {
    if (!active || _clipPlaying) return;
    _timer?.cancel();
    _timer = Timer(loadTimeout, pulse);
  }

  /// The current image is on screen (or failed): count [interval] from now.
  void imageShown() => pulse();

  /// A video clip on screen is playing: the slideshow waits for its end
  /// (fork: the clip plays out, then the slideshow delay runs).
  void clipPlaying() {
    _clipPlaying = true;
    _timer?.cancel();
    _timer = null;
  }

  /// The clip ended (or failed, or left the screen): count [interval] from
  /// now.
  void clipEnded() {
    _clipPlaying = false;
    pulse();
  }

  /// The page on screen changed: a clip no longer holds the slideshow.
  void clipCleared() => _clipPlaying = false;

  /// (Re)starts the wait for the next image.
  void pulse([Duration? wait]) {
    _timer?.cancel();
    _timer = null;
    if (!active || _disposed || _clipPlaying) return;
    _timer = Timer(wait ?? interval, _tick);
  }

  void _tick() {
    _timer = null;
    if (!active || _disposed) return;
    if (advance()) {
      // The next image re-arms the timer when it loads or shows; this is
      // the fallback when neither is reported.
      pulse();
    } else {
      stop();
      onEnded?.call();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
