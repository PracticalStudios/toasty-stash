part of 'stash_windows.dart';

/// Places the window under its anchor (above it when it only fits there;
/// over it, kept on screen, when it fits on neither side),
/// lined up with the anchor's nearer side edge, always on screen with 8 dp
/// margins, capped at [AnchoredWindowLook.maxHeightFraction] of the screen
/// and the room on the chosen side. No anchor: centred. With
/// [keepAnchorClear] the window is also capped to the room on the roomier
/// side of the anchor (below when that is at least as roomy), so it never
/// slides over the anchor; content past the cap scrolls inside.
class _AnchorLayout extends SingleChildLayoutDelegate {
  _AnchorLayout({
    required this.anchor,
    required this.room,
    required this.maxWidth,
    required this.dir,
    this.keepAnchorClear = false,
  });

  final Rect? anchor;
  final EdgeInsets room;
  final double maxWidth;
  final TextDirection dir;
  final bool keepAnchorClear;

  static const double _m = AnchoredWindowLook.margin;
  static const double _gap = 6;
  static const double _shortCap = 360;

  double _below(Size s) =>
      s.height - room.bottom - _m - (anchor!.bottom + _gap);
  double _above(Size s) => anchor!.top - _gap - room.top - _m;

  /// Width of the window on a screen [screenWidth] wide.
  static double widthFor(
    double screenWidth,
    EdgeInsets room,
    double maxWidth,
  ) => math.max(0, math.min(maxWidth, screenWidth - room.horizontal - _m * 2));

  /// Left edge of the window: lined up with the control's nearer side
  /// edge (menus open inward), kept on screen with the margins.
  static double leftFor({
    required Rect anchor,
    required double screenWidth,
    required EdgeInsets room,
    required double width,
    required TextDirection dir,
  }) {
    final double minX = room.left + _m;
    final double maxX = math.max(minX, screenWidth - room.right - _m - width);
    final bool startHalf = dir == TextDirection.ltr
        ? anchor.center.dx < screenWidth / 2
        : anchor.center.dx > screenWidth / 2;
    final double x = (dir == TextDirection.ltr) == startHalf
        ? anchor.left
        : anchor.right - width;
    return x.clamp(minX, maxX);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) {
    final Size s = c.biggest;
    final double width = widthFor(s.width, room, maxWidth);
    // Capped at 60 % of the screen and the screen minus its margins; when
    // it fits on neither side of the anchor it slides over the anchor
    // rather than scrolling in a sliver (getPositionForChild).
    // Short windows (landscape phones) still get 360 dp, so a short menu
    // is not a scroll box.
    double height = math.min(
      math.max(s.height * AnchoredWindowLook.maxHeightFraction, _shortCap),
      s.height - room.vertical - _m * 2,
    );
    if (keepAnchorClear && anchor != null) {
      height = math.min(height, math.max(_below(s), _above(s)));
    }
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: math.max(0, height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final Rect? a = anchor;
    if (a == null) {
      return Offset(
        (size.width - child.width) / 2,
        (size.height - child.height) / 2,
      );
    }
    // A control in the start half lines the window up with its start
    // edge, one in the end half with its end edge (menus open inward).
    final double x = leftFor(
      anchor: a,
      screenWidth: size.width,
      room: room,
      width: child.width,
      dir: dir,
    );
    final double below = _below(size);
    final double above = _above(size);
    final bool down = child.height <= below || below >= above;
    final double y = down ? a.bottom + _gap : a.top - _gap - child.height;
    final double minY = room.top + _m;
    final double maxY = math.max(
      minY,
      size.height - room.bottom - _m - child.height,
    );
    return Offset(x, y.clamp(minY, maxY));
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      old.anchor != anchor ||
      old.room != room ||
      old.maxWidth != maxWidth ||
      old.dir != dir ||
      old.keepAnchorClear != keepAnchorClear;
}
