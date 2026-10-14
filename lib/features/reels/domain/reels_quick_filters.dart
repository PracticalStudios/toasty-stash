/// Reels quick filters (D85.2; mockup `mockups/decisions/d84-batch.html`
/// section 9, option A): five toggles in the Filter window that narrow the
/// Reels query, off by default, combinable with each other and with the
/// saved filter.
///
/// * Portrait / Short / Unwatched / Recently added are Stash scene-filter
///   criteria, merged into the same `SceneFilterType` input as the saved
///   filter (Stash ANDs them; a saved criterion on the same field is kept
///   in an `AND` sub-filter, so nothing is dropped).
/// * Favorites is the app's own like list (D36.6 — Stash has no favourite
///   flag on scenes); the ids travel as `findScenes(ids: ...)`, which
///   Stash ANDs with the scene filter.
///
/// The D85 settings (Settings > Feed & Reels > Reels): which toggles the
/// Filter window shows, the Short threshold (30/60/90/180 s), the
/// Recently-added window (7/30/90 days) and which toggles are on for a
/// server that has not chosen yet.
library;

import '../../browse/domain/browse_filter_domain.dart';

/// One built-in Reels filter (D84.9 pick A).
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

/// Settings of the five quick filters (D85.2 owner note), stored per
/// server with the rest of the Reels prefs.
class ReelsQuickFilterSettings {
  const ReelsQuickFilterSettings({
    this.hidden = const <ReelsQuickFilter>{},
    this.defaultOn = const <ReelsQuickFilter>{},
    this.shortSeconds = defaultShortSeconds,
    this.recentDays = defaultRecentDays,
  });

  /// Short threshold choices (seconds).
  static const List<int> shortChoices = <int>[30, 60, 90, 180];

  /// Recently-added window choices (days).
  static const List<int> recentChoices = <int>[7, 30, 90];

  static const int defaultShortSeconds = 60;
  static const int defaultRecentDays = 30;

  /// Toggles the Filter window does not show.
  final Set<ReelsQuickFilter> hidden;

  /// Toggles that are on when the server has never chosen.
  final Set<ReelsQuickFilter> defaultOn;

  /// `duration < shortSeconds`.
  final int shortSeconds;

  /// `created_at` within the last [recentDays] days.
  final int recentDays;

  /// The toggles the Filter window shows, in enum order.
  List<ReelsQuickFilter> get visible => <ReelsQuickFilter>[
    for (final ReelsQuickFilter f in ReelsQuickFilter.values)
      if (shows(f)) f,
  ];

  bool shows(ReelsQuickFilter f) => !hidden.contains(f);

  ReelsQuickFilterSettings copyWith({
    Set<ReelsQuickFilter>? hidden,
    Set<ReelsQuickFilter>? defaultOn,
    int? shortSeconds,
    int? recentDays,
  }) => ReelsQuickFilterSettings(
    hidden: hidden ?? this.hidden,
    defaultOn: defaultOn ?? this.defaultOn,
    shortSeconds: shortSeconds ?? this.shortSeconds,
    recentDays: recentDays ?? this.recentDays,
  );

  Map<String, Object?> toStored() => <String, Object?>{
    'hidden': <String>[for (final ReelsQuickFilter f in hidden) f.wire],
    'defaults': <String>[for (final ReelsQuickFilter f in defaultOn) f.wire],
    'short_seconds': shortSeconds,
    'recent_days': recentDays,
  };

  /// Reads [toStored] values; a bad or missing value keeps the default.
  factory ReelsQuickFilterSettings.fromStored(Map<String, Object?> stored) {
    Set<ReelsQuickFilter> set(Object? raw) => <ReelsQuickFilter>{
      if (raw is List)
        for (final Object? v in raw)
          if (ReelsQuickFilter.fromWire(v) case final ReelsQuickFilter f) f,
    };
    final Object? short = stored['short_seconds'];
    final Object? recent = stored['recent_days'];
    return ReelsQuickFilterSettings(
      hidden: set(stored['hidden']),
      defaultOn: set(stored['defaults']),
      shortSeconds: short is int && shortChoices.contains(short)
          ? short
          : defaultShortSeconds,
      recentDays: recent is int && recentChoices.contains(recent)
          ? recent
          : defaultRecentDays,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReelsQuickFilterSettings &&
      _sameSet(other.hidden, hidden) &&
      _sameSet(other.defaultOn, defaultOn) &&
      other.shortSeconds == shortSeconds &&
      other.recentDays == recentDays;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(hidden),
    Object.hashAllUnordered(defaultOn),
    shortSeconds,
    recentDays,
  );

  @override
  String toString() =>
      'ReelsQuickFilterSettings(hidden=$hidden, defaults=$defaultOn, '
      'short=$shortSeconds, recent=$recentDays)';
}

bool _sameSet(Set<ReelsQuickFilter> a, Set<ReelsQuickFilter> b) =>
    a.length == b.length && a.every(b.contains);

/// `YYYY-MM-DD` bound for [days] before [now] (the `created_at` width the
/// web UI stores).
String reelsRecentBoundary(DateTime now, int days) {
  final DateTime d = now.subtract(Duration(days: days));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// The scene criteria of the active quick filters (every toggle except
/// [ReelsQuickFilter.favorites], which narrows by scene ids). Saved as
/// ordinary `object_filter` criteria in the request's `scene_filter`.
List<Criterion> reelsQuickFilterCriteria(
  Set<ReelsQuickFilter> active,
  ReelsQuickFilterSettings settings, {
  required DateTime now,
}) => <Criterion>[
  if (active.contains(ReelsQuickFilter.portrait))
    EnumListCriterion(
      id: 'orientation',
      kind: CriterionKind.orientation,
      labels: const <String>['PORTRAIT'],
    ),
  if (active.contains(ReelsQuickFilter.short))
    NumberCriterion(
      id: 'duration',
      isFloat: true,
      modifier: CriterionModifier.lessThan,
      value: settings.shortSeconds,
    ),
  if (active.contains(ReelsQuickFilter.unwatched))
    NumberCriterion(
      id: 'play_count',
      isFloat: false,
      modifier: CriterionModifier.equals,
      value: 0,
    ),
  if (active.contains(ReelsQuickFilter.recent))
    DateCriterion(
      id: 'created_at',
      isTimestamp: true,
      modifier: CriterionModifier.greaterThan,
      value: reelsRecentBoundary(now, settings.recentDays),
    ),
];

/// [base] with the quick criteria merged in. A criterion on the same field
/// as a quick toggle is kept in an `AND` sub-filter, so Stash ANDs the two
/// (the decision page's "nothing is dropped").
ObjectFilter reelsQuickFilterSceneFilter(
  ObjectFilter base,
  Set<ReelsQuickFilter> active,
  ReelsQuickFilterSettings settings, {
  required DateTime now,
}) {
  ObjectFilter out = base;
  for (final Criterion c in reelsQuickFilterCriteria(
    active,
    settings,
    now: now,
  )) {
    final Criterion? existing = out[c.id];
    if (existing == null) {
      out = out.withCriterion(c);
      continue;
    }
    final Criterion? and = out['AND'];
    final ObjectFilter nested = and is SubFilterCriterion
        ? and.filter
        : ObjectFilter(FilterEntity.scene);
    out = out.withCriterion(
      SubFilterCriterion(
        id: 'AND',
        filter: nested.withCriterion(existing).withCriterion(c),
      ),
    );
  }
  return out;
}
