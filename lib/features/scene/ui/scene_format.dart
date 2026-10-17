import 'dart:convert';

import 'package:intl/intl.dart';

import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_strings.dart';

/// Text and number formatting for the scene detail screen. Numbers, dates
/// and durations go through `intl` with the active locale.
abstract final class SceneFormat {
  static String duration(double seconds) => BrowseStrings.duration(seconds);

  static String bytes(AppLocalizations l, num bytes) =>
      BrowseStrings.bytes(l, bytes.toDouble());

  static String number(AppLocalizations l, num n) => BrowseStrings.number(l, n);

  /// Stars out of five ("4", "4.5").
  static String stars(AppLocalizations l, int rating100) =>
      BrowseStrings.stars(l, rating100);

  static String ratingValue(AppLocalizations l, int rating100) => rating100 <= 0
      ? l.sceneRatingNone
      : l.sceneRatingValue(stars(l, rating100));

  /// Partial date shown at its own precision (year, month, or full day).
  static String partialDate(AppLocalizations l, PartialDate d) {
    final DateTime? t = d.parsed;
    if (t == null) return d.raw;
    return switch (d.precision) {
      DatePrecision.day => DateFormat.yMMMd(l.localeName).format(t),
      DatePrecision.month => DateFormat.yMMM(l.localeName).format(t),
      _ => DateFormat.y(l.localeName).format(t),
    };
  }

  static String dateTime(AppLocalizations l, DateTime t) =>
      DateFormat.yMMMd(l.localeName).add_jm().format(t.toLocal());

  static String date(AppLocalizations l, DateTime t) =>
      DateFormat.yMMMd(l.localeName).format(t.toLocal());

  /// Resolution label from the file's shorter side ("1080p").
  static String? resolution(MediaFileInfo? f) {
    if (f == null || f.width <= 0 || f.height <= 0) return null;
    return BrowseStrings.resolution(f.width < f.height ? f.width : f.height);
  }

  /// Watched fraction 0–1, or null when there is no resume point or no
  /// known duration.
  static double? progress(SceneCard c) {
    final double? r = c.resumeTimeSeconds;
    final double? d = c.durationSeconds;
    if (r == null || r <= 0 || d == null || d <= 0) return null;
    return (r / d).clamp(0.0, 1.0).toDouble();
  }

  /// Marker color index: stable per primary tag (tablet mockup `mkColor`,
  /// same string hash), so one tag keeps one color on every surface.
  static int markerColor(SceneMarkerCard m) {
    final String key = m.primaryTag.id.isEmpty ? m.id : m.primaryTag.id;
    int h = 0;
    for (final int c in key.codeUnits) {
      h = ((h << 5) - h + c).toSigned(32);
    }
    return h.abs() % 6;
  }

  /// Ribbon markers for [markers] over [durationSeconds]; empty when the
  /// duration is unknown.
  static List<RibbonMarker> ribbonMarkers(
    List<SceneMarkerCard> markers,
    double? durationSeconds,
  ) {
    final double? d = durationSeconds;
    if (d == null || d <= 0) return const <RibbonMarker>[];
    return <RibbonMarker>[
      for (final SceneMarkerCard m in markers)
        RibbonMarker(
          position: (m.seconds / d).clamp(0.0, 1.0).toDouble(),
          colorIndex: markerColor(m),
          label: m.displayTitle,
        ),
    ];
  }

  /// Screen-reader text for the ribbon ("Watched 40%, 3 markers").
  static String ribbonLabel(AppLocalizations l, SceneDetail d) {
    final double? p = progress(d.card);
    final String watched = p == null
        ? l.sceneNotStarted
        : l.sceneWatchedPercent((p * 100).round());
    return l.sceneRibbonLabel(watched, l.sceneMarkersCount(d.markers.length));
  }

  /// Start (and end) of a marker ("0:10" or "0:05 – 0:15").
  static String markerTime(AppLocalizations l, SceneMarkerCard m) {
    final double? end = m.endSeconds;
    return end == null || end <= m.seconds
        ? duration(m.seconds)
        : l.browseRange(duration(m.seconds), duration(end));
  }

  /// Screen-reader text of [markerTime]: "0:05 to 0:15" (D240 Q5 B).
  static String markerTimeSpoken(AppLocalizations l, SceneMarkerCard m) {
    final double? end = m.endSeconds;
    return end == null || end <= m.seconds
        ? duration(m.seconds)
        : l.spokenRange(duration(m.seconds), duration(end));
  }

  /// Custom field value as text (lists and maps as JSON).
  static String customValue(Object? v) {
    if (v == null) return '';
    if (v is Map || v is List) return jsonEncode(v);
    return '$v';
  }
}
