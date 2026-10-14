/// Size of Flutter's decoded-image memory cache (D71.5 r3 B5).
///
/// Flutter keeps 100 MB of decoded images by default. On the owner's
/// 3048×2032 tablet one screen-sized decode is 3048 × 2032 × 4 B ≈ 24.8 MB,
/// so four full-resolution viewer or theater decodes filled it and pushed
/// out the Home / Browse grid thumbnails, which then decoded again (from
/// disk: CPU and a blank-cell risk) on Back. The cache is sized once at
/// start from the display: [screens] screens of pixels, never below
/// Flutter's default (phones keep ~100 MB) and never above [maxBytes].
///
/// | Display              | 1 screen | budget |
/// |----------------------|----------|--------|
/// | 1080×2400 phone      | 10.4 MB  | 100 MB (floor) |
/// | 1440×3120 phone      | 18.0 MB  | 126 MB |
/// | 3048×2032 tablet     | 24.8 MB  | 173 MB |
/// | 3840×2160 and above  | ≥ 33 MB  | 200 MB (cap) |
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

abstract final class ImageCacheBudget {
  /// Screens of decoded pixels kept.
  static const int screens = 7;

  /// Flutter's default, kept as the floor.
  static const int minBytes = 100 << 20;

  /// Upper bound whatever the display.
  static const int maxBytes = 200 << 20;

  /// Bytes for a display of [physical] pixels (RGBA, 4 B per pixel).
  static int bytesFor(ui.Size physical) {
    if (!physical.isFinite || physical.isEmpty) return minBytes;
    final int screen = (physical.width * physical.height * 4).round();
    return math.max(minBytes, math.min(maxBytes, screen * screens));
  }

  /// Sizes [cache] (the app's image cache by default) for the largest
  /// display the platform reports (or the first view's size). Once at
  /// start; O(displays). Returns the budget applied.
  static int apply({ImageCache? cache, ui.PlatformDispatcher? platform}) {
    final ui.PlatformDispatcher p = platform ?? ui.PlatformDispatcher.instance;
    ui.Size best = ui.Size.zero;
    for (final ui.Display d in p.displays) {
      if (d.size.width * d.size.height > best.width * best.height) {
        best = d.size;
      }
    }
    if (best.isEmpty && p.views.isNotEmpty) best = p.views.first.physicalSize;
    final int bytes = bytesFor(best);
    (cache ?? PaintingBinding.instance.imageCache).maximumSizeBytes = bytes;
    return bytes;
  }
}
