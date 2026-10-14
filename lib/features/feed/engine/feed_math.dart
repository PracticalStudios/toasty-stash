/// Small numeric and time helpers shared by the Feed engine
/// (FEED-PORT-SPEC §0 and §9.2, `AO:src/shared/utils.ts`).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'feed_constants.dart';

/// JavaScript `Math.round`: `floor(x + 0.5)`. Dart's `round()` rounds halves
/// away from zero, which differs for negative halves (spec §0).
double jsRound(double x) => (x + 0.5).floorToDouble();

/// [jsRound] as an int.
int jsRoundInt(double x) => (x + 0.5).floor();

/// Constrain [n] to the inclusive [min]..[max] range (`utils.ts:10-12`).
double clampNum(double n, double min, double max) =>
    math.max(min, math.min(max, n));

/// Division that returns 0 when the divisor is 0 or not finite, or when the
/// result is not finite (`utils.ts:15-19`).
double safeDivide(double a, double b) {
  if (b == 0 || !b.isFinite) return 0;
  final result = a / b;
  return result.isFinite ? result : 0;
}

/// `0.5^(days / halfLife)`; a half-life of 0 or less gives 0 (`utils.ts:36-39`).
double exponentialDecay(double days, double halfLifeDays) {
  if (halfLifeDays <= 0) return 0;
  return math.pow(0.5, days / halfLifeDays).toDouble();
}

final RegExp _dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Parse a date string the way JavaScript's `Date.parse` does for the formats
/// the server sends, returning epoch milliseconds or null when unparseable.
/// A date without a time (`2024-01-10`) is read as UTC, as JavaScript does.
int? parseJsDateMs(String? s) {
  if (s == null || s.isEmpty) return null;
  final text = _dateOnly.hasMatch(s) ? '${s}T00:00:00Z' : s;
  return DateTime.tryParse(text)?.millisecondsSinceEpoch;
}

/// Days from [s] to [nowMs]; unparseable → null; a future date → 0
/// (`utils.ts:44-48`).
double? daysSince(String? s, int nowMs) {
  final t = parseJsDateMs(s);
  if (t == null) return null;
  final result = (nowMs - t) / FeedConstants.msPerDay;
  if (!result.isFinite) return null;
  return math.max(0, result);
}

/// Seconds as `M:SS`; negative or not finite → `0:00` (`utils.ts:2-7`).
String formatTime(double seconds) {
  if (!seconds.isFinite || seconds < 0) return '0:00';
  final m = (seconds / 60).floor();
  final s = (seconds % 60).floor();
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// In-place Fisher–Yates shuffle driven by [rng] (`utils.ts:22-28`).
/// O(n) time, O(1) extra memory.
List<T> shuffleInPlace<T>(List<T> list, math.Random rng) {
  for (var i = list.length - 1; i > 0; i--) {
    final j = (rng.nextDouble() * (i + 1)).floor();
    final tmp = list[i];
    list[i] = list[j];
    list[j] = tmp;
  }
  return list;
}

/// Epoch milliseconds as the ISO string JavaScript's `toISOString` produces
/// (`2024-01-01T00:00:00.000Z`).
String isoFromMs(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();

/// Keep the last [max] entries, matching JavaScript `list.slice(-max)`:
/// a positive [max] keeps the tail, 0 keeps everything, and a negative value
/// drops the first `-max` entries.
List<T> jsSliceFromEnd<T>(List<T> list, int max) {
  if (max > 0) {
    return list.length <= max ? List<T>.of(list) : list.sublist(list.length - max);
  }
  if (max == 0) return List<T>.of(list);
  final drop = -max;
  return drop >= list.length ? <T>[] : list.sublist(drop);
}

/// `JSON.stringify` for JSON-like values: whole doubles print without a
/// fraction (`50` not `50.0`) and NaN/Infinity print as `null`, as in
/// JavaScript. Throws [JsonUnsupportedObjectError] for values JSON cannot hold.
String jsJsonEncode(Object? value) => jsonEncode(_jsNormalize(value));

Object? _jsNormalize(Object? v) {
  if (v is double) {
    if (!v.isFinite) return null;
    if (v == v.truncateToDouble() && v.abs() < 9007199254740992) return v.toInt();
    return v;
  }
  if (v is Map) {
    return <String, Object?>{
      for (final e in v.entries) e.key.toString(): _jsNormalize(e.value),
    };
  }
  if (v is List) return [for (final e in v) _jsNormalize(e)];
  return v;
}

/// Read a JSON number as a double (null when absent or not a number).
double? jsonDouble(Object? v) => v is num ? v.toDouble() : null;

/// Read a JSON number as an int (null when absent or not a number).
int? jsonInt(Object? v) => v is num && v.isFinite ? v.toInt() : null;
