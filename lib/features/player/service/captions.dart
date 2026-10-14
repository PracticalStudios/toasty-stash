/// Sidecar caption files (WebVTT and SubRip), parsed in Dart so caption
/// timing follows the service's own position. That position is correct for
/// server MP4/WEBM transcodes too, where the backend's clamped position is
/// not (spike finding).
library;

import 'package:flutter/foundation.dart';

/// One caption cue.
@immutable
class CaptionCue {
  const CaptionCue(this.start, this.end, this.text);
  final Duration start;
  final Duration end;
  final String text;

  @override
  String toString() =>
      'CaptionCue(${start.inMilliseconds}-${end.inMilliseconds}ms "$text")';
}

final RegExp _timing = RegExp(
  r'((?:\d+:)?\d{1,2}:\d{2}[.,]\d{1,3})\s*-->\s*((?:\d+:)?\d{1,2}:\d{2}[.,]\d{1,3})',
);
final RegExp _tags = RegExp(r'<[^>]*>');

/// `hh:mm:ss.mmm`, `mm:ss.mmm` or the SubRip `hh:mm:ss,mmm` form.
Duration? parseCueTime(String s) {
  final List<String> parts = s.trim().replaceAll(',', '.').split(':');
  double secs = 0;
  for (final String p in parts) {
    final double? v = double.tryParse(p);
    if (v == null) return null;
    secs = secs * 60 + v;
  }
  return Duration(microseconds: (secs * 1e6).round());
}

/// Parses WebVTT or SubRip text into cues sorted by start. Markup tags are
/// removed; cue settings after the end time are ignored.
List<CaptionCue> parseCaptions(String text) {
  final List<String> lines = text.replaceAll('\r', '').split('\n');
  final List<CaptionCue> cues = <CaptionCue>[];
  for (int i = 0; i < lines.length; i++) {
    final Match? m = _timing.firstMatch(lines[i]);
    if (m == null) continue;
    final Duration? start = parseCueTime(m[1]!);
    final Duration? end = parseCueTime(m[2]!);
    if (start == null || end == null) continue;
    final List<String> body = <String>[];
    int j = i + 1;
    while (j < lines.length && lines[j].trim().isNotEmpty) {
      body.add(lines[j].replaceAll(_tags, '').trim());
      j++;
    }
    cues.add(CaptionCue(start, end, body.join('\n')));
    i = j;
  }
  cues.sort((CaptionCue a, CaptionCue b) => a.start.compareTo(b.start));
  return cues;
}

/// Text of every cue active at [t] (overlapping cues joined by a newline),
/// or an empty string. O(log C + k) for C cues and k matches.
String captionAt(List<CaptionCue> cues, Duration t) {
  // Last cue whose start <= t.
  int lo = 0, hi = cues.length - 1, idx = -1;
  while (lo <= hi) {
    final int mid = (lo + hi) >> 1;
    if (cues[mid].start <= t) {
      idx = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  if (idx < 0) return '';
  final List<String> active = <String>[];
  for (int i = idx; i >= 0 && idx - i < 8; i--) {
    final CaptionCue c = cues[i];
    if (t >= c.start && t < c.end) active.insert(0, c.text);
  }
  return active.join('\n');
}
