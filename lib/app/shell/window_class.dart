import 'package:flutter/widgets.dart';

/// Width classes from ADAPTIVE-LAYOUT-SPEC §1. Decided from the available
/// logical window size only — never from device type or orientation.
enum WindowClass { compact, medium, expanded }

/// Breakpoints (logical pixels). Tests pin these values.
abstract final class WindowBreakpoints {
  /// Below this width the shell uses the bottom navigation bar (D2).
  static const double medium = 600;

  /// At or above this width the rail shows labels and panes may triple.
  static const double expanded = 840;

  /// Below this height the compact-height rule overrides a wide
  /// classification (ADAPTIVE-LAYOUT-SPEC §1 short-height row).
  static const double shortHeight = 480;
}

/// Pure classification so it can be unit-tested without widgets.
WindowClass classifyWindow(Size size) {
  if (size.height < WindowBreakpoints.shortHeight) return WindowClass.compact;
  if (size.width >= WindowBreakpoints.expanded) return WindowClass.expanded;
  if (size.width >= WindowBreakpoints.medium) return WindowClass.medium;
  return WindowClass.compact;
}

/// Reads the current class from the nearest [MediaQuery]; recomputed on every
/// build, never cached at launch.
WindowClass windowClassOf(BuildContext context) =>
    classifyWindow(MediaQuery.sizeOf(context));
