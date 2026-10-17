import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../browse/ui/browse_strings.dart';
import '../../scene/ui/scene_format.dart';

/// Text formatting for the entity detail screens. Numbers, dates and
/// durations share the scene screen's `intl` formatting.
abstract final class EntityFormat {
  static String number(AppLocalizations l, num n) => SceneFormat.number(l, n);

  static String duration(double seconds) => SceneFormat.duration(seconds);

  static String partialDate(AppLocalizations l, PartialDate d) =>
      SceneFormat.partialDate(l, d);

  static String dateTime(AppLocalizations l, DateTime t) =>
      SceneFormat.dateTime(l, t);

  static String ratingValue(AppLocalizations l, int rating100) =>
      SceneFormat.ratingValue(l, rating100);

  static String customValue(Object? v) => SceneFormat.customValue(v);

  /// Server gender name as the web UI words it; unknown names as sent.
  static String gender(AppLocalizations l, String wire) =>
      BrowseStrings.gender(l, wire);

  static String circumcised(AppLocalizations l, String wire) => switch (wire) {
    'CUT' => l.entityCircumcisedCut,
    'UNCUT' => l.entityCircumcisedUncut,
    _ => wire,
  };

  /// Whole years from [birth] to [until] (death date, else [now]). Null
  /// when the birth date has no full day or lies after [until].
  static int? age(PartialDate birth, {PartialDate? death, DateTime? now}) {
    final DateTime? b = birth.precision == DatePrecision.day
        ? birth.parsed
        : null;
    if (b == null) return null;
    final DateTime? d = death?.parsed;
    final DateTime end = d ?? now ?? DateTime.now();
    int years = end.year - b.year;
    if (end.month < b.month || (end.month == b.month && end.day < b.day)) {
      years--;
    }
    return years < 0 ? null : years;
  }

  /// "Mar 4, 1990 (35)" or the date alone when no age applies.
  static String birthdate(
    AppLocalizations l,
    PartialDate birth, {
    PartialDate? death,
    DateTime? now,
  }) {
    final String date = partialDate(l, birth);
    final int? a = age(birth, death: death, now: now);
    return a == null ? date : l.entityBirthdateAge(date, a);
  }

  /// "2010 – 2015", "2010 – present", or null without a start.
  static String? career(
    AppLocalizations l,
    PartialDate? start,
    PartialDate? end,
  ) {
    if (start == null && end == null) return null;
    final String s = start == null ? '?' : partialDate(l, start);
    return end == null
        ? l.entityCareerOngoing(s)
        : l.browseRange(s, partialDate(l, end));
  }

  /// Screen-reader text of [career]: "2010 to 2015", "2010 to present".
  static String? careerSpoken(
    AppLocalizations l,
    PartialDate? start,
    PartialDate? end,
  ) {
    if (start == null && end == null) return null;
    final String s = start == null ? '?' : partialDate(l, start);
    return end == null
        ? l.spokenRangeOngoing(s)
        : l.spokenRange(s, partialDate(l, end));
  }

  /// Link label: the host of [url], or the text as given.
  static String host(String url) {
    final Uri? u = Uri.tryParse(url);
    return (u == null || u.host.isEmpty) ? url : u.host;
  }

  /// Marker start (and end) ("0:10" or "0:05 – 0:15").
  static String markerTimeSpoken(AppLocalizations l, SceneMarkerCard m) =>
      SceneFormat.markerTimeSpoken(l, m);

  static String markerTime(AppLocalizations l, SceneMarkerCard m) =>
      SceneFormat.markerTime(l, m);
}
