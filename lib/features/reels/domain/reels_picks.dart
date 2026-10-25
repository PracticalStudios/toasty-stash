/// What the Reels Filter window narrows the list by (D197, D229, D253;
/// mockup `mockups/decisions/reels-filter-prototype.html`).
///
/// * Titles, performers, studios, tags and groups: several each, with a
///   condition per kind (D253 Q5 A): includes (any of them), includes all
///   and excludes. Studios and groups have includes and excludes only (a
///   scene has one studio). Studios, tags and groups match the picked item
///   itself, not its children.
/// * The rows that replaced the quick toggles (D253 Q2 A): Length,
///   Orientation, Favorites (the app's likes), Unwatched and Recently
///   added.
/// * More filters: Favorite performer, Has markers, Interactive,
///   Organized, Rating and Resolution (D253; the owner's "no greyed-out
///   options").
/// * With a saved filter on, all of these narrow it, and the saved filter
///   stays one block under its name (D197 Q3 A, D253 Q3 B).
///
/// Stored per server with the other Reels prefs (D17.1, D49.3) as JSON
/// text with the labels, so the chips show the names at once. The query
/// is built in `reels_picks_query.dart`.
library;

import 'dart:convert';

import '../../browse/domain/browse_filter_domain.dart';

/// The kinds of pick, in the window's order (D244, D253 Q5 A); Title comes
/// before them.
enum ReelsPickKind {
  performer('performers', FilterEntity.performer, hierarchical: false),
  studio('studios', FilterEntity.studio, hierarchical: true),
  tag('tags', FilterEntity.tag, hierarchical: true),
  group('groups', FilterEntity.group, hierarchical: true);

  const ReelsPickKind(this.field, this.entity, {required this.hierarchical});

  /// `SceneFilterType` field, also the stored key.
  final String field;

  /// The entity the list searches.
  final FilterEntity entity;

  /// `HierarchicalMultiCriterionInput` (sent with depth 0: only the picked
  /// studio, group or tag, not its children).
  final bool hierarchical;

  /// The conditions the kind offers (D253 prototype: a scene has one
  /// studio, so "includes all" is left out for studios and groups).
  List<ReelsMatch> get matches => switch (this) {
    ReelsPickKind.performer || ReelsPickKind.tag => ReelsMatch.values,
    ReelsPickKind.studio || ReelsPickKind.group => const <ReelsMatch>[
      ReelsMatch.includes,
      ReelsMatch.excludes,
    ],
  };
}

/// The condition of a list kind (Title and the four pick kinds).
enum ReelsMatch {
  includes(CriterionModifier.includes),
  includesAll(CriterionModifier.includesAll),
  excludes(CriterionModifier.excludes);

  const ReelsMatch(this.modifier);

  /// Stash's modifier (also the stored name).
  final CriterionModifier modifier;

  static ReelsMatch? fromWire(Object? raw) {
    for (final ReelsMatch m in values) {
      if (m.modifier.wire == raw) return m;
    }
    return null;
  }
}

/// The Length row: one of the presets (shorter than [under] seconds) or a
/// custom range in whole seconds ([min] and [max], inclusive, either may
/// be open).
class ReelsLength {
  const ReelsLength.under(int seconds)
    : under = seconds,
      min = null,
      max = null;

  const ReelsLength.range({this.min, this.max}) : under = null;

  /// The presets, in seconds (the old Short threshold's choices).
  static const List<int> presets = <int>[30, 60, 90, 180];

  final int? under;
  final int? min;
  final int? max;

  bool get isCustom => under == null;

  /// A custom range with neither end set narrows nothing.
  bool get isEmpty => under == null && min == null && max == null;

  Map<String, Object?> toStored() => <String, Object?>{
    if (under != null) 'under': under,
    if (min != null) 'min': min,
    if (max != null) 'max': max,
  };

  static ReelsLength? fromStored(Object? raw) {
    if (raw is! Map) return null;
    int? n(Object? v) => v is int && v >= 0 ? v : null;
    final int? under = n(raw['under']);
    if (under != null && under > 0) return ReelsLength.under(under);
    final ReelsLength r = ReelsLength.range(
      min: n(raw['min']),
      max: n(raw['max']),
    );
    return r.isEmpty ? null : r;
  }

  @override
  bool operator ==(Object other) =>
      other is ReelsLength &&
      other.under == under &&
      other.min == min &&
      other.max == max;

  @override
  int get hashCode => Object.hash(under, min, max);

  @override
  String toString() =>
      under != null ? 'ReelsLength(<$under)' : 'ReelsLength($min..$max)';
}

/// The Resolution condition (D253): at least, is, is not, less than.
enum ReelsResolutionMatch {
  atLeast('AT_LEAST'),
  equals('EQUALS'),
  notEquals('NOT_EQUALS'),
  lessThan('LESS_THAN');

  const ReelsResolutionMatch(this.wire);

  /// Stored name.
  final String wire;

  static ReelsResolutionMatch? fromWire(Object? raw) {
    for (final ReelsResolutionMatch m in values) {
      if (m.wire == raw) return m;
    }
    return null;
  }
}

/// One of Stash's resolution sizes (`ResolutionEnum`) with the range of
/// the video's shorter side it covers on the server
/// (`pkg/models/resolution.go`; checked on the 7777 test server, see
/// `.planning/flutter/test-records/TEST-PLAN-reels-filter-d253.md`).
class ReelsResolutionSize {
  const ReelsResolutionSize(
    this.wire,
    this.label,
    this.min,
    this.max, {
    this.usual = false,
  });

  /// `ResolutionEnum` value.
  final String wire;

  /// The label of the row and the chip.
  final String label;

  /// Shorter side, inclusive.
  final int min;
  final int max;

  /// Listed first; the rest sit under More sizes.
  final bool usual;

  /// Every size in Stash's order. 4K and 1920p overlap: 1920p is the
  /// lower part of 4K.
  static const List<ReelsResolutionSize> all = <ReelsResolutionSize>[
    ReelsResolutionSize('VERY_LOW', '144p', 144, 239),
    ReelsResolutionSize('LOW', '240p', 240, 359),
    ReelsResolutionSize('R360P', '360p', 360, 479, usual: true),
    ReelsResolutionSize('STANDARD', '480p', 480, 539, usual: true),
    ReelsResolutionSize('WEB_HD', '540p', 540, 719),
    ReelsResolutionSize('STANDARD_HD', '720p', 720, 1079, usual: true),
    ReelsResolutionSize('FULL_HD', '1080p', 1080, 1439, usual: true),
    ReelsResolutionSize('QUAD_HD', '1440p', 1440, 1919, usual: true),
    ReelsResolutionSize('VR_HD', '1920p', 1920, 2159),
    ReelsResolutionSize('FOUR_K', '4K', 1920, 2559, usual: true),
    ReelsResolutionSize('FIVE_K', '5K', 2560, 2999),
    ReelsResolutionSize('SIX_K', '6K', 3000, 3583),
    ReelsResolutionSize('SEVEN_K', '7K', 3584, 3839),
    ReelsResolutionSize('EIGHT_K', '8K', 3840, 6143),
    ReelsResolutionSize('HUGE', 'Huge', 6144, 9999),
  ];

  static ReelsResolutionSize? of(Object? wire) {
    for (final ReelsResolutionSize s in all) {
      if (s.wire == wire) return s;
    }
    return null;
  }

  /// The size whose range ends right under this one's start: "at least"
  /// this size is sent as GREATER_THAN that one. Null for 144p (at least
  /// 144p narrows nothing).
  ReelsResolutionSize? get below {
    for (final ReelsResolutionSize s in all) {
      if (s.max == min - 1) return s;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ReelsResolutionSize && other.wire == wire;

  @override
  int get hashCode => wire.hashCode;
}

/// The Resolution row's value.
class ReelsResolution {
  const ReelsResolution(this.match, this.size);

  final ReelsResolutionMatch match;
  final ReelsResolutionSize size;

  Map<String, Object?> toStored() => <String, Object?>{
    'modifier': match.wire,
    'value': size.wire,
  };

  static ReelsResolution? fromStored(Object? raw) {
    if (raw is! Map) return null;
    final ReelsResolutionMatch? m = ReelsResolutionMatch.fromWire(
      raw['modifier'],
    );
    final ReelsResolutionSize? s = ReelsResolutionSize.of(raw['value']);
    return m == null || s == null ? null : ReelsResolution(m, s);
  }

  @override
  bool operator ==(Object other) =>
      other is ReelsResolution && other.match == match && other.size == size;

  @override
  int get hashCode => Object.hash(match, size);

  @override
  String toString() => 'ReelsResolution(${match.wire} ${size.wire})';
}

/// The Rating row's value: greater than, equals or less than a number of
/// stars (Stash's `rating100`, 20 a star).
class ReelsRating {
  const ReelsRating(this.modifier, this.value100);

  /// The conditions offered (D253 prototype).
  static const List<CriterionModifier> modifiers = <CriterionModifier>[
    CriterionModifier.greaterThan,
    CriterionModifier.equals,
    CriterionModifier.lessThan,
  ];

  final CriterionModifier modifier;
  final int value100;

  int get stars => (value100 / 20).round();

  Map<String, Object?> toStored() => <String, Object?>{
    'modifier': modifier.wire,
    'value': value100,
  };

  static ReelsRating? fromStored(Object? raw) {
    if (raw is! Map) return null;
    final CriterionModifier? m = CriterionModifier.fromWire(raw['modifier']);
    final Object? v = raw['value'];
    if (m == null || !modifiers.contains(m) || v is! int) return null;
    if (v < 20 || v > 100) return null;
    return ReelsRating(m, v);
  }

  @override
  bool operator ==(Object other) =>
      other is ReelsRating &&
      other.modifier == modifier &&
      other.value100 == value100;

  @override
  int get hashCode => Object.hash(modifier, value100);

  @override
  String toString() => 'ReelsRating(${modifier.wire} $value100)';
}

/// The yes / no rows of More filters, with their `SceneFilterType` field,
/// in the window's (alphabetical) order.
enum ReelsFlag {
  favoritePerformer('performer_favorite'),
  hasMarkers('has_markers'),
  interactive('interactive'),
  organized('organized');

  const ReelsFlag(this.field);

  final String field;
}

/// Orientations offered (`OrientationEnum`).
const List<String> reelsOrientations = <String>[
  'PORTRAIT',
  'LANDSCAPE',
  'SQUARE',
];

/// Recently added choices, in days.
const List<int> reelsRecentChoices = <int>[7, 30, 90];

/// Everything the window narrows by. Immutable; every change makes a copy.
class ReelsPicks {
  const ReelsPicks({
    this.titles = const <String>[],
    this.performers = const <IdLabel>[],
    this.studios = const <IdLabel>[],
    this.groups = const <IdLabel>[],
    this.tags = const <IdLabel>[],
    this.matches = const <String, ReelsMatch>{},
    this.length,
    this.orientation,
    this.recentDays,
    this.favorites = false,
    this.unwatched = false,
    this.rating,
    this.flags = const <ReelsFlag, bool>{},
    this.resolution,
  });

  static const ReelsPicks none = ReelsPicks();

  /// Stored key of the titles and of their condition.
  static const String titlesField = 'titles';

  /// Words or phrases the title contains (any case), in the order added.
  final List<String> titles;
  final List<IdLabel> performers;
  final List<IdLabel> studios;
  final List<IdLabel> groups;
  final List<IdLabel> tags;

  /// Condition per kind ([titlesField] or [ReelsPickKind.field]); a kind
  /// that is not here is "includes". Kept while the kind has no picks, so
  /// a condition chosen first applies to the first pick.
  final Map<String, ReelsMatch> matches;

  final ReelsLength? length;

  /// `OrientationEnum` value.
  final String? orientation;

  /// Added in the last this many days.
  final int? recentDays;

  /// Only scenes liked in this app (D36.6; Stash has no scene favorite).
  final bool favorites;

  /// Never played (`play_count` 0).
  final bool unwatched;

  final ReelsRating? rating;

  /// Yes (true) or No (false) per flag; a flag that is not here is Any.
  final Map<ReelsFlag, bool> flags;

  final ReelsResolution? resolution;

  List<IdLabel> of(ReelsPickKind kind) => switch (kind) {
    ReelsPickKind.performer => performers,
    ReelsPickKind.studio => studios,
    ReelsPickKind.group => groups,
    ReelsPickKind.tag => tags,
  };

  ReelsMatch matchOf(ReelsPickKind kind) {
    final ReelsMatch m = matches[kind.field] ?? ReelsMatch.includes;
    return kind.matches.contains(m) ? m : ReelsMatch.includes;
  }

  ReelsMatch get titleMatch => matches[titlesField] ?? ReelsMatch.includes;

  /// Nothing narrows the list (conditions alone narrow nothing).
  bool get isEmpty =>
      titles.isEmpty &&
      performers.isEmpty &&
      studios.isEmpty &&
      groups.isEmpty &&
      tags.isEmpty &&
      (length == null || length!.isEmpty) &&
      orientation == null &&
      recentDays == null &&
      !favorites &&
      !unwatched &&
      rating == null &&
      flags.isEmpty &&
      resolution == null;

  /// Something under More filters is set (the row's dot).
  bool get hasMore => rating != null || flags.isNotEmpty || resolution != null;

  /// Every pick with its kind, in chip order (the "Filter by" chips).
  List<(ReelsPickKind, IdLabel)> get entries => <(ReelsPickKind, IdLabel)>[
    for (final ReelsPickKind k in ReelsPickKind.values)
      for (final IdLabel i in of(k)) (k, i),
  ];

  /// Whether [title] is one of [titles], ignoring case.
  bool hasTitle(String title) {
    final String t = title.trim().toLowerCase();
    return titles.any((String x) => x.toLowerCase() == t);
  }

  bool has(ReelsPickKind kind, String id) =>
      of(kind).any((IdLabel i) => i.id == id);

  /// Copy without the pick [id] of [kind] (a chip's cross).
  ReelsPicks without(ReelsPickKind kind, String id) => withKind(kind, <IdLabel>[
    for (final IdLabel i in of(kind))
      if (i.id != id) i,
  ]);

  /// Copy with [item] added at the end of [kind] (once).
  ReelsPicks adding(ReelsPickKind kind, IdLabel item) =>
      has(kind, item.id) ? this : withKind(kind, <IdLabel>[...of(kind), item]);

  /// Copy with [title] added (trimmed, once, ignoring case); the same
  /// picks when it is blank or already there.
  ReelsPicks addingTitle(String title) {
    final String t = title.trim();
    if (t.isEmpty || hasTitle(t)) return this;
    return copyWith(titles: <String>[...titles, t]);
  }

  /// Copy without [title] (ignoring case).
  ReelsPicks withoutTitle(String title) {
    final String t = title.trim().toLowerCase();
    return copyWith(
      titles: <String>[
        for (final String x in titles)
          if (x.toLowerCase() != t) x,
      ],
    );
  }

  /// Copy with the picks of [kind] replaced by [items] (repeated ids are
  /// kept once, first one wins).
  ReelsPicks withKind(ReelsPickKind kind, List<IdLabel> items) {
    final Set<String> seen = <String>{};
    final List<IdLabel> list = <IdLabel>[
      for (final IdLabel i in items)
        if (seen.add(i.id)) IdLabel(i.id, i.label),
    ];
    return copyWith(
      performers: kind == ReelsPickKind.performer ? list : null,
      studios: kind == ReelsPickKind.studio ? list : null,
      groups: kind == ReelsPickKind.group ? list : null,
      tags: kind == ReelsPickKind.tag ? list : null,
    );
  }

  /// Copy with the condition of [field] ([titlesField] or a kind's field).
  ReelsPicks withMatch(String field, ReelsMatch match) {
    final Map<String, ReelsMatch> next = <String, ReelsMatch>{...matches};
    if (match == ReelsMatch.includes) {
      next.remove(field);
    } else {
      next[field] = match;
    }
    return copyWith(matches: next);
  }

  /// Copy with [flag] set to [value] (null: Any).
  ReelsPicks withFlag(ReelsFlag flag, bool? value) {
    final Map<ReelsFlag, bool> next = <ReelsFlag, bool>{...flags};
    if (value == null) {
      next.remove(flag);
    } else {
      next[flag] = value;
    }
    return copyWith(flags: next);
  }

  ReelsPicks copyWith({
    List<String>? titles,
    List<IdLabel>? performers,
    List<IdLabel>? studios,
    List<IdLabel>? groups,
    List<IdLabel>? tags,
    Map<String, ReelsMatch>? matches,
    Object? length = _unset,
    Object? orientation = _unset,
    Object? recentDays = _unset,
    bool? favorites,
    bool? unwatched,
    Object? rating = _unset,
    Map<ReelsFlag, bool>? flags,
    Object? resolution = _unset,
  }) => ReelsPicks(
    titles: titles ?? this.titles,
    performers: performers ?? this.performers,
    studios: studios ?? this.studios,
    groups: groups ?? this.groups,
    tags: tags ?? this.tags,
    matches: matches ?? this.matches,
    length: identical(length, _unset) ? this.length : length as ReelsLength?,
    orientation: identical(orientation, _unset)
        ? this.orientation
        : orientation as String?,
    recentDays: identical(recentDays, _unset)
        ? this.recentDays
        : recentDays as int?,
    favorites: favorites ?? this.favorites,
    unwatched: unwatched ?? this.unwatched,
    rating: identical(rating, _unset) ? this.rating : rating as ReelsRating?,
    flags: flags ?? this.flags,
    resolution: identical(resolution, _unset)
        ? this.resolution
        : resolution as ReelsResolution?,
  );

  /// Stored JSON text; null when there is nothing to keep (removes the
  /// key).
  String? toStored() {
    if (isEmpty && matches.isEmpty) return null;
    return jsonEncode(<String, Object?>{
      for (final ReelsPickKind k in ReelsPickKind.values)
        if (of(k).isNotEmpty)
          k.field: <Map<String, String>>[
            for (final IdLabel i in of(k))
              <String, String>{'id': i.id, 'label': i.label ?? i.id},
          ],
      if (titles.isNotEmpty) titlesField: titles,
      if (matches.isNotEmpty)
        'match': <String, String>{
          for (final MapEntry<String, ReelsMatch> e in matches.entries)
            e.key: e.value.modifier.wire,
        },
      if (length case final ReelsLength l when !l.isEmpty)
        'length': l.toStored(),
      if (orientation != null) 'orientation': orientation,
      if (recentDays != null) 'recent_days': recentDays,
      if (favorites) 'favorites': true,
      if (unwatched) 'unwatched': true,
      if (rating != null) 'rating': rating!.toStored(),
      for (final MapEntry<ReelsFlag, bool> e in flags.entries)
        e.key.field: e.value,
      if (resolution != null) 'resolution': resolution!.toStored(),
    });
  }

  /// Reads [toStored] (and the D229 store, which held the four kinds
  /// only); anything unreadable is dropped.
  factory ReelsPicks.fromStored(Object? raw) {
    if (raw is! String) return none;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return none;
    }
    if (decoded is! Map) return none;
    final Map<dynamic, dynamic> d = decoded;
    List<IdLabel> list(Object? v) => <IdLabel>[
      if (v is List)
        for (final Object? e in v)
          if (e is Map && e['id'] is String)
            IdLabel(e['id'] as String, e['label']?.toString()),
    ];
    final Object? rawTitles = d[titlesField];
    final Object? rawMatch = d['match'];
    final Object? orientation = d['orientation'];
    final Object? recent = d['recent_days'];
    ReelsPicks out = ReelsPicks(
      matches: <String, ReelsMatch>{
        if (rawMatch is Map)
          for (final MapEntry<dynamic, dynamic> e in rawMatch.entries)
            if (_matchFields.contains(e.key))
              if (ReelsMatch.fromWire(e.value) case final ReelsMatch m
                  when m != ReelsMatch.includes)
                e.key as String: m,
      },
      length: ReelsLength.fromStored(d['length']),
      orientation:
          orientation is String && reelsOrientations.contains(orientation)
          ? orientation
          : null,
      recentDays: recent is int && recent > 0 ? recent : null,
      favorites: d['favorites'] == true,
      unwatched: d['unwatched'] == true,
      rating: ReelsRating.fromStored(d['rating']),
      flags: <ReelsFlag, bool>{
        for (final ReelsFlag f in ReelsFlag.values)
          if (d[f.field] case final bool b) f: b,
      },
      resolution: ReelsResolution.fromStored(d['resolution']),
    );
    if (rawTitles is List) {
      for (final Object? t in rawTitles) {
        if (t is String) out = out.addingTitle(t);
      }
    }
    for (final ReelsPickKind k in ReelsPickKind.values) {
      out = out.withKind(k, list(d[k.field]));
    }
    return out;
  }

  static final Set<String> _matchFields = <String>{
    titlesField,
    for (final ReelsPickKind k in ReelsPickKind.values) k.field,
  };

  @override
  bool operator ==(Object other) =>
      other is ReelsPicks &&
      _sameList(other.titles, titles) &&
      _sameList(other.performers, performers) &&
      _sameList(other.studios, studios) &&
      _sameList(other.groups, groups) &&
      _sameList(other.tags, tags) &&
      _sameMap(other.matches, matches) &&
      other.length == length &&
      other.orientation == orientation &&
      other.recentDays == recentDays &&
      other.favorites == favorites &&
      other.unwatched == unwatched &&
      other.rating == rating &&
      _sameMap(other.flags, flags) &&
      other.resolution == resolution;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(titles),
    Object.hashAll(performers),
    Object.hashAll(studios),
    Object.hashAll(groups),
    Object.hashAll(tags),
    Object.hashAllUnordered(<String>[
      for (final MapEntry<String, ReelsMatch> e in matches.entries)
        '${e.key}=${e.value.name}',
    ]),
    length,
    orientation,
    recentDays,
    favorites,
    unwatched,
    rating,
    Object.hashAllUnordered(<String>[
      for (final MapEntry<ReelsFlag, bool> e in flags.entries)
        '${e.key.name}=${e.value}',
    ]),
    resolution,
  );

  @override
  String toString() =>
      'ReelsPicks(titles=$titles, '
      'performers=${performers.map((IdLabel i) => i.id)}, '
      'studios=${studios.map((IdLabel i) => i.id)}, '
      'groups=${groups.map((IdLabel i) => i.id)}, '
      'tags=${tags.map((IdLabel i) => i.id)}, matches=$matches, '
      'length=$length, orientation=$orientation, recent=$recentDays, '
      'favorites=$favorites, unwatched=$unwatched, rating=$rating, '
      'flags=$flags, resolution=$resolution)';
}

const Object _unset = Object();

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameMap<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length &&
    a.entries.every((MapEntry<K, V> e) => b[e.key] == e.value);
