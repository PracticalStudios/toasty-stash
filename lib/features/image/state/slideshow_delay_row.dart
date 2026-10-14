import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/slideshow_delay.dart';

/// The glass menu's slideshow delay row (D160 Q3 A, D168.1): one slim
/// slider that slides open inside the glass menu, under the action row.
///
/// * Holding the Slideshow circle opens it ([openFromHold]); sliding the
///   held finger sideways moves the value ([holdMove]); letting go after
///   such a slide saves and collapses ([holdEnd]). Letting go without a
///   slide leaves it open for a touch on the slider.
/// * More → Slideshow delay is the second way in ([openFromMore]); the
///   slider then takes keyboard focus.
/// * Letting go of the slider saves and collapses ([release]); with no
///   touch or key for [idle] it collapses on its own (a moved value is
///   saved then too).
///
/// A changed value goes to [onCommit] once, on collapse. One timer at a
/// time; O(1) per call.
class SlideshowDelayRowController extends ChangeNotifier {
  SlideshowDelayRowController({this.idle = SlideshowDelay.idle});

  /// Quiet time after which the row collapses.
  final Duration idle;

  /// Saves a changed value (the shared server setting).
  ValueChanged<int>? onCommit;

  /// Width of the slider's track (dp), set by the row as it lays out; a
  /// held finger's sideways travel is measured against it.
  double trackWidth = 0;

  /// Track width assumed before the row has laid out once (a phone's
  /// action row less its gutters).
  static const double fallbackTrack = 300;

  /// Sideways travel (dp) a held finger needs before it moves the value:
  /// a resting finger's jitter does not.
  static const double holdSlop = 6;

  bool _open = false;
  bool _holding = false;
  bool _holdMoved = false;
  bool _focusRequest = false;
  double _holdFrom = SlideshowDelay.min.toDouble();
  int _base = SlideshowDelay.min;
  int? _draft;
  Timer? _timer;
  bool _disposed = false;

  bool get isOpen => _open;

  /// True while a finger is down on the Slideshow circle (set by the
  /// hold tracker around the button). A semantic long press (TalkBack)
  /// never puts a finger down, so the row opens in the More mode then.
  bool holdPointerDown = false;

  /// A finger still holds the Slideshow circle that opened the row.
  bool get holding => _holding;

  /// The value being chosen (not saved yet); null when untouched.
  int? get draft => _draft;

  /// Whether the idle timer is armed (tests).
  bool get armed => _timer?.isActive ?? false;

  /// Opened by holding the Slideshow circle on [seconds] (the value now).
  void openFromHold(int seconds) {
    _timer?.cancel();
    _base = seconds;
    _draft = null;
    _holdFrom = SlideshowDelay.position(seconds);
    _holding = true;
    _holdMoved = false;
    _focusRequest = false;
    _open = true;
    _notify();
  }

  /// Opened from More → Slideshow delay on [seconds]; the slider takes
  /// focus so arrow keys move it.
  void openFromMore(int seconds) {
    _base = seconds;
    _draft = null;
    _holding = false;
    _focusRequest = true;
    _open = true;
    _arm();
    _notify();
  }

  /// The held finger moved [dx] dp sideways (toward the larger values
  /// positive) since the hold began.
  void holdMove(double dx) {
    if (!_holding || !_open) return;
    if (!_holdMoved && dx.abs() < holdSlop) return;
    _holdMoved = true;
    final double w = trackWidth > 0 ? trackWidth : fallbackTrack;
    final double span = (SlideshowDelay.max - SlideshowDelay.min).toDouble();
    _set(SlideshowDelay.snap(_holdFrom + dx / w * span));
  }

  /// The finger that held the Slideshow circle let go.
  void holdEnd() {
    if (!_holding) return;
    _holding = false;
    if (_holdMoved) {
      collapse();
    } else {
      _arm();
    }
  }

  /// The slider moved to [seconds].
  void change(int seconds) {
    if (!_open) return;
    _set(seconds);
  }

  /// A touch or key on the row: the idle wait starts over.
  void touch() {
    if (_open && !_holding) _arm();
  }

  /// The slider was let go: save and collapse.
  void release() => collapse();

  /// True once after [openFromMore]: the row focuses its slider.
  bool takeFocusRequest() {
    final bool r = _focusRequest;
    _focusRequest = false;
    return r;
  }

  /// Closes the row; a moved value is saved first.
  void collapse() {
    _timer?.cancel();
    _timer = null;
    if (!_open) return;
    final int? d = _draft;
    _open = false;
    _holding = false;
    _holdMoved = false;
    _draft = null;
    _focusRequest = false;
    if (d != null && d != _base) onCommit?.call(d);
    _notify();
  }

  void _set(int seconds) {
    if (!_holding) _arm();
    if (_draft == seconds) return;
    _draft = seconds;
    _notify();
  }

  void _arm() {
    _timer?.cancel();
    if (_disposed) return;
    _timer = Timer(idle, collapse);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
