/// Info panel formatters (FEED-PORT-SPEC §15,
/// `AO:src/features/feed/postInfo.ts:16-69`; vectors TV-220..224).
/// Values may arrive as numbers or numeric strings; anything missing,
/// zero or unreadable shows [feedInfoMissing].
library;

import 'dart:math' as math;

import '../../../core/empty_value.dart';

/// Shown for a missing value.
const String feedInfoMissing = emptyValueText;

double? _num(Object? v) {
  if (v is num) return v.isFinite ? v.toDouble() : null;
  if (v is String) return double.tryParse(v.trim());
  return null;
}

/// 1024-based size: bytes without decimals; KB and up with 2 decimals
/// below 10, 1 below 100, none otherwise.
String formatBytes(Object? value) {
  final double? n = _num(value);
  if (n == null || n <= 0) return feedInfoMissing;
  const List<String> units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
  int u = 0;
  double v = n;
  while (v >= 1024 && u < units.length - 1) {
    v /= 1024;
    u++;
  }
  if (u == 0) return '${v.round()} B';
  final int decimals = v < 10 ? 2 : (v < 100 ? 1 : 0);
  return '${v.toStringAsFixed(decimals)} ${units[u]}';
}

/// Bits per second as `x.xx Mbps`.
String formatBitrate(Object? value) {
  final double? n = _num(value);
  if (n == null || n <= 0) return feedInfoMissing;
  return '${(n / 1000000).toStringAsFixed(2)} Mbps';
}

/// `W × H`.
String formatDimensions(Object? width, Object? height) {
  final double? w = _num(width);
  final double? h = _num(height);
  if (w == null || h == null || w <= 0 || h <= 0) return feedInfoMissing;
  return '${w.round()} × ${h.round()}';
}

/// Frames per second rounded to 2 decimals, trailing zeros dropped.
String formatFps(Object? value) {
  final double? n = _num(value);
  if (n == null || n <= 0) return feedInfoMissing;
  final double r = (n * 100).roundToDouble() / 100;
  final String s = r == r.roundToDouble()
      ? r.round().toString()
      : r.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
  return '$s fps';
}

/// `H:MM:SS`, or `M:SS` under an hour.
String formatDurationLong(Object? seconds) {
  final double? n = _num(seconds);
  if (n == null || n <= 0) return feedInfoMissing;
  final int t = n.floor();
  final int h = t ~/ 3600;
  final int m = (t % 3600) ~/ 60;
  final int s = t % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// `m:ss` of a playback position (the inline time badge).
String formatClock(Duration d) {
  final int t = math.max(0, d.inSeconds);
  final int h = t ~/ 3600;
  final int m = (t % 3600) ~/ 60;
  final int s = t % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}
