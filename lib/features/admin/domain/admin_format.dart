import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';

/// Number, size, duration and time formatting for the admin views.

/// Whole number with grouping (`12,345`).
String formatCount(String locale, num value) =>
    NumberFormat.decimalPattern(locale).format(value);

/// 1024-based size: `0 B`, `512 B`, `1.5 KB`, `12.3 GB`, `4 TB`. One
/// decimal below 100 in a unit, none from 100.
String formatSize(String locale, num bytes) {
  const List<String> units = <String>['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
  double v = bytes <= 0 ? 0 : bytes.toDouble();
  int u = 0;
  while (v >= 1024 && u < units.length - 1) {
    v /= 1024;
    u++;
  }
  final NumberFormat f = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = (u == 0 || v >= 100) ? 0 : 1
    ..minimumFractionDigits = 0;
  return '${f.format(v)} ${units[u]}';
}

/// Long spans in the two largest units: `3 d 4 h`, `5 h 12 min`,
/// `4 min 3 s`, `9 s`.
String formatSpan(AppLocalizations l, num seconds) {
  final int t = seconds <= 0 ? 0 : seconds.floor();
  final int days = t ~/ 86400;
  final int hours = (t % 86400) ~/ 3600;
  final int minutes = (t % 3600) ~/ 60;
  final int secs = t % 60;
  if (days > 0) return l.adminDurationDays(days, hours);
  if (hours > 0) return l.adminDurationHours(hours, minutes);
  if (minutes > 0) return l.adminDurationMinutes(minutes, secs);
  return l.adminDurationSeconds(secs);
}

/// Clock time of a log line (`14:03:22`), in local time.
String formatClockTime(String locale, DateTime t) =>
    DateFormat.Hms(locale).format(t.toLocal());

/// Date and time for job and log details (`Sep 25, 2026 14:03:22`).
String formatDateTime(String locale, DateTime t) =>
    DateFormat.yMMMd(locale).add_Hms().format(t.toLocal());

/// Short moment for list rows: the clock time today, else date and time.
String formatMoment(String locale, DateTime t, {DateTime? now}) {
  final DateTime local = t.toLocal();
  final DateTime today = (now ?? DateTime.now()).toLocal();
  final bool sameDay =
      local.year == today.year &&
      local.month == today.month &&
      local.day == today.day;
  return sameDay
      ? DateFormat.Hms(locale).format(local)
      : DateFormat.MMMd(locale).add_Hm().format(local);
}
