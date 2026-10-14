import 'package:flutter/services.dart';

/// What a key press does in the viewer.
enum ViewerKeyAction {
  none,
  previous,
  next,

  /// Zoomed: look further left / right / up / down (the image moves the
  /// other way).
  panLeft,
  panRight,
  panUp,
  panDown,
  zoomIn,
  zoomOut,

  /// Holding up / down: small zoom steps (fork long press).
  holdZoomIn,
  holdZoomOut,
  resetZoom,
  showOverlay,
  hideOverlay,
  close,
}

/// D-pad and keyboard rules of the viewer (fork `ImagePage` key handler),
/// for tablets with a keyboard or remote:
///
/// * Overlay open: Back / Escape closes it; every other key moves focus
///   inside the overlay.
/// * Holding Up / Down zooms in / out in small steps; releasing after a
///   hold does nothing else.
/// * Zoomed: arrows pan, Back / Escape returns to fit.
/// * Not zoomed: Left / Right go to the previous / next image; a short
///   Up / Down, Enter, Space or Select opens the overlay; Escape closes
///   the viewer.
/// * `+` / `-` zoom in / out by the button step.
///
/// Holds one flag (whether Up / Down is being held); O(1) per event.
class ViewerKeys {
  bool _holding = false;

  static bool _isBack(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.escape ||
      k == LogicalKeyboardKey.goBack ||
      k == LogicalKeyboardKey.browserBack;

  static bool _isActivate(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.enter ||
      k == LogicalKeyboardKey.numpadEnter ||
      k == LogicalKeyboardKey.select ||
      k == LogicalKeyboardKey.space ||
      k == LogicalKeyboardKey.gameButtonA;

  ViewerKeyAction handle(
    KeyEvent e, {
    required bool zoomed,
    required bool overlay,
  }) {
    final LogicalKeyboardKey k = e.logicalKey;
    final bool vertical =
        k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowDown;
    if (overlay) {
      _holding = false;
      if (e is KeyDownEvent && _isBack(k)) return ViewerKeyAction.hideOverlay;
      return ViewerKeyAction.none;
    }
    if (vertical && e is KeyRepeatEvent) {
      _holding = true;
      return k == LogicalKeyboardKey.arrowUp
          ? ViewerKeyAction.holdZoomIn
          : ViewerKeyAction.holdZoomOut;
    }
    if (vertical && e is KeyUpEvent) {
      if (_holding) {
        _holding = false;
        return ViewerKeyAction.none;
      }
      if (zoomed) return ViewerKeyAction.none;
      return ViewerKeyAction.showOverlay;
    }
    if (e is KeyUpEvent) return ViewerKeyAction.none;
    if (zoomed) {
      if (k == LogicalKeyboardKey.arrowLeft) return ViewerKeyAction.panLeft;
      if (k == LogicalKeyboardKey.arrowRight) return ViewerKeyAction.panRight;
      if (k == LogicalKeyboardKey.arrowUp && e is KeyDownEvent) {
        return ViewerKeyAction.panUp;
      }
      if (k == LogicalKeyboardKey.arrowDown && e is KeyDownEvent) {
        return ViewerKeyAction.panDown;
      }
      if (e is KeyDownEvent && _isBack(k)) return ViewerKeyAction.resetZoom;
    } else if (e is KeyDownEvent) {
      if (k == LogicalKeyboardKey.arrowLeft) return ViewerKeyAction.previous;
      if (k == LogicalKeyboardKey.arrowRight) return ViewerKeyAction.next;
      if (_isBack(k)) return ViewerKeyAction.close;
    }
    if (e is! KeyDownEvent) return ViewerKeyAction.none;
    if (_isActivate(k)) return ViewerKeyAction.showOverlay;
    if (k == LogicalKeyboardKey.equal ||
        k == LogicalKeyboardKey.add ||
        k == LogicalKeyboardKey.numpadAdd) {
      return ViewerKeyAction.zoomIn;
    }
    if (k == LogicalKeyboardKey.minus ||
        k == LogicalKeyboardKey.numpadSubtract) {
      return ViewerKeyAction.zoomOut;
    }
    return ViewerKeyAction.none;
  }
}
