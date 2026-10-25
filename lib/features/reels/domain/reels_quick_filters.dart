/// The Reels quick filters of D85.2 are gone (D253 Q2 A): no quick
/// toggles, pins, Edit or Clear, and no Settings page for them. Their
/// values live in the window's ordinary rows (Length, Orientation,
/// Favorites, Unwatched, Recently added).
///
/// Migration (D253, following D252 Q2 A): a quick toggle that was on
/// before the update stays on as its ordinary filter value, so it shows as
/// a chip and the list is the same as before. This file only reads the
/// old stored values for that; nothing else reads them, and the next
/// write removes them (`ReelsPrefs.toStored` writes null).
library;

import 'reels_picks.dart';

/// One D85.2 quick toggle, by its stored name.
enum ReelsQuickFilter {
  portrait('portrait'),
  short('short'),
  unwatched('unwatched'),
  favorites('favorites'),
  recent('recent');

  const ReelsQuickFilter(this.wire);

  /// Stored name (shared preferences).
  final String wire;

  static ReelsQuickFilter? fromWire(Object? value) {
    if (value == null) return null;
    final String s = value.toString();
    for (final ReelsQuickFilter f in values) {
      if (f.wire == s) return f;
    }
    return null;
  }
}

/// The old Short threshold's default and choices (seconds).
const int _defaultShortSeconds = 60;

/// The old Recently-added window's default and choices (days).
const int _defaultRecentDays = 30;

/// The quick toggles that were on in an old store: the stored list (even
/// empty: the server's own choice), or, when the server never chose, its
/// "On by default" toggles, as D85.2 read them. Unknown names and values
/// of the wrong type are ignored.
Set<ReelsQuickFilter> reelsStoredQuickFilters({
  required Object? active,
  required Object? defaults,
}) {
  Set<ReelsQuickFilter> set(Object? raw) => <ReelsQuickFilter>{
    if (raw is List)
      for (final Object? v in raw)
        if (ReelsQuickFilter.fromWire(v) case final ReelsQuickFilter f) f,
  };
  return active is List ? set(active) : set(defaults);
}

/// [picks] with the quick toggles in [on] moved into their rows: Portrait
/// only becomes Orientation Portrait, Short becomes Length under the old
/// threshold, Recently added the old window, Unwatched and Favorites
/// their rows. A row the picks already set is kept as it is.
ReelsPicks reelsMigrateQuickFilters(
  ReelsPicks picks,
  Set<ReelsQuickFilter> on, {
  Object? shortSeconds,
  Object? recentDays,
}) {
  if (on.isEmpty) return picks;
  final int short =
      shortSeconds is int && ReelsLength.presets.contains(shortSeconds)
      ? shortSeconds
      : _defaultShortSeconds;
  final int recent =
      recentDays is int && reelsRecentChoices.contains(recentDays)
      ? recentDays
      : _defaultRecentDays;
  ReelsPicks out = picks;
  if (on.contains(ReelsQuickFilter.portrait) && out.orientation == null) {
    out = out.copyWith(orientation: 'PORTRAIT');
  }
  if (on.contains(ReelsQuickFilter.short) &&
      (out.length == null || out.length!.isEmpty)) {
    out = out.copyWith(length: ReelsLength.under(short));
  }
  if (on.contains(ReelsQuickFilter.recent) && out.recentDays == null) {
    out = out.copyWith(recentDays: recent);
  }
  if (on.contains(ReelsQuickFilter.unwatched)) {
    out = out.copyWith(unwatched: true);
  }
  if (on.contains(ReelsQuickFilter.favorites)) {
    out = out.copyWith(favorites: true);
  }
  return out;
}
