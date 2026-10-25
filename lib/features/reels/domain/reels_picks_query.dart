/// The Stash `scene_filter` of the Reels picks (D197, D229, D253). Every
/// shape here was checked on the 7777 test server; the requests and the
/// answers are in
/// `.planning/flutter/test-records/TEST-PLAN-reels-filter-d253.md`.
///
/// * Different kinds and rows all apply (AND). Picks of one kind follow
///   the kind's condition: includes (any), includes all, excludes.
/// * Titles are sent in double quotes: unquoted, Stash's INCLUDES matches
///   any word of the text ("scene 1" unquoted finds all 10 test scenes,
///   quoted 2). One title per filter level, so several titles nest:
///   "includes all" is one INCLUDES per title and "excludes" one EXCLUDES
///   per title, each level ANDed with the next; "includes" (any of them)
///   is an OR group, `{title: a, OR: {title: b, OR: {title: c}}}`, nested
///   under AND.
/// * Stash refuses AND and OR at the same level ("cannot have AND and OR
///   in the same filter"), so a level holds its own criteria and at most
///   one of them. The OR group is therefore the deepest level. With a
///   saved filter on, the saved filter is the AND sub-filter of the picks'
///   last level and the OR group goes at the end of its AND chain; when
///   the saved filter's chain ends in its own OR or NOT, there is no room
///   left, and the titles are sent as one case-insensitive
///   MATCHES_REGEX instead (the same matches, one criterion).
/// * Resolution compares the video's shorter side. "is" is Stash's EQUALS
///   (inside the size's range), "is not" NOT_EQUALS (outside it), "less
///   than" LESS_THAN (under the range's start), and "at least" is
///   GREATER_THAN the size whose range ends just under this one; at least
///   144p narrows nothing.
library;

import '../../browse/domain/browse_filter_domain.dart';
import 'reels_picks.dart';

/// `YYYY-MM-DD` bound for [days] before [now] (the `created_at` width the
/// web UI stores).
String reelsRecentBoundary(DateTime now, int days) {
  final DateTime d = now.subtract(Duration(days: days));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// [title] as Stash's text search reads it as one phrase.
String reelsQuotedTitle(String title) => '"${title.trim()}"';

/// Whether Stash's quoted LIKE search finds exactly [title]. It does not
/// when the title holds `%` or `_` (LIKE wildcards: `"Scene_1"` finds
/// "Scene 1" on 7777) or starts or ends with a double quote (Stash trims
/// every quote at the ends of the text).
bool reelsTitleLikeSafe(String title) {
  final String t = title.trim();
  return !t.contains('%') &&
      !t.contains('_') &&
      !t.startsWith('"') &&
      !t.endsWith('"');
}

/// [text] as a literal for Stash's regex engine (Go regexp, RE2): every
/// ASCII punctuation mark gets a backslash, which RE2 reads as the mark
/// itself (all 32 checked on 7777); other characters are literal as they
/// are.
String reelsRegexLiteral(String text) {
  final StringBuffer b = StringBuffer();
  for (final int c in text.trim().runes) {
    final bool punct =
        (c >= 0x21 && c <= 0x2f) ||
        (c >= 0x3a && c <= 0x40) ||
        (c >= 0x5b && c <= 0x60) ||
        (c >= 0x7b && c <= 0x7e);
    if (punct) b.writeCharCode(0x5c);
    b.writeCharCode(c);
  }
  return b.toString();
}

/// One case-insensitive pattern that matches any of [titles] anywhere in
/// the title (the fallback for "includes" under a saved filter whose own
/// chain ends in OR or NOT).
String reelsTitlesPattern(List<String> titles) =>
    '(?i)(${titles.map(reelsRegexLiteral).join('|')})';

/// The criterion for one title: the quoted LIKE search, or, for a title
/// that LIKE would not find exactly, the same match as a case-insensitive
/// regex.
Criterion reelsTitleCriterion(String title, {required bool exclude}) =>
    reelsTitleLikeSafe(title)
    ? StringCriterion(
        id: 'title',
        modifier: exclude
            ? CriterionModifier.excludes
            : CriterionModifier.includes,
        value: reelsQuotedTitle(title),
      )
    : StringCriterion(
        id: 'title',
        modifier: exclude
            ? CriterionModifier.notMatchesRegex
            : CriterionModifier.matchesRegex,
        value: '(?i)${reelsRegexLiteral(title)}',
      );

extension ReelsPicksQuery on ReelsPicks {
  /// The criteria of the kinds and rows that sit on one level (titles
  /// excluded), in the window's order.
  List<Criterion> rowCriteria({required DateTime now}) => <Criterion>[
    for (final ReelsPickKind k in ReelsPickKind.values)
      if (of(k).isNotEmpty)
        IdsCriterion(
          id: k.field,
          hierarchical: k.hierarchical,
          modifier: matchOf(k).modifier,
          items: List<IdLabel>.of(of(k)),
          depth: k.hierarchical ? 0 : null,
          targetEntity: k.entity,
        ),
    ?_lengthCriterion(length),
    if (orientation case final String o)
      EnumListCriterion(
        id: 'orientation',
        kind: CriterionKind.orientation,
        labels: <String>[o],
      ),
    if (unwatched)
      const NumberCriterion(
        id: 'play_count',
        isFloat: false,
        modifier: CriterionModifier.equals,
        value: 0,
      ),
    if (recentDays case final int days)
      DateCriterion(
        id: 'created_at',
        isTimestamp: true,
        modifier: CriterionModifier.greaterThan,
        value: reelsRecentBoundary(now, days),
      ),
    if (rating case final ReelsRating r)
      NumberCriterion(
        id: 'rating100',
        isFloat: false,
        modifier: r.modifier,
        value: r.value100,
      ),
    for (final ReelsFlag f in ReelsFlag.values)
      if (flags[f] case final bool on)
        f == ReelsFlag.hasMarkers
            ? StringValueCriterion(id: f.field, value: on ? 'true' : 'false')
            : BooleanCriterion(id: f.field, value: on, savedAsString: false),
    ?_resolutionCriterion(resolution),
  ];

  /// [base] (the active saved filter; empty for none) narrowed by the
  /// picks: the picks' levels first, [base] as the AND sub-filter of the
  /// last one. [base] alone when nothing is picked.
  ObjectFilter narrow(ObjectFilter base, {required DateTime now}) {
    if (isEmpty) return base;
    final List<List<Criterion>> levels = <List<Criterion>>[
      rowCriteria(now: now),
    ];
    final List<String> t = titles;
    ObjectFilter? tail = base.isEmpty ? null : base;
    if (t.isNotEmpty) {
      final ReelsMatch m = titleMatch;
      if (m == ReelsMatch.includes && t.length > 1) {
        final ObjectFilter group = _orGroup(t);
        if (tail == null) {
          tail = group;
        } else {
          final ObjectFilter? joined = _appendAnd(tail, group);
          if (joined != null) {
            tail = joined;
          } else {
            levels.first.add(
              StringCriterion(
                id: 'title',
                modifier: CriterionModifier.matchesRegex,
                value: reelsTitlesPattern(t),
              ),
            );
          }
        }
      } else {
        // One title per level (the first joins the row criteria).
        for (int i = 0; i < t.length; i++) {
          final Criterion c = reelsTitleCriterion(
            t[i],
            exclude: m == ReelsMatch.excludes,
          );
          if (i == 0) {
            levels.first.add(c);
          } else {
            levels.add(<Criterion>[c]);
          }
        }
      }
    }
    ObjectFilter? acc = tail;
    for (final List<Criterion> level in levels.reversed) {
      if (level.isEmpty) continue;
      acc = ObjectFilter(FilterEntity.scene, <Criterion>[
        ...level,
        if (acc != null) SubFilterCriterion(id: 'AND', filter: acc),
      ]);
    }
    return acc ?? base;
  }
}

/// `{title: a, OR: {title: b, OR: {title: c}}}`: any of [titles].
ObjectFilter _orGroup(List<String> titles) {
  ObjectFilter? acc;
  for (final String t in titles.reversed) {
    acc = ObjectFilter(FilterEntity.scene, <Criterion>[
      reelsTitleCriterion(t, exclude: false),
      if (acc != null) SubFilterCriterion(id: 'OR', filter: acc),
    ]);
  }
  return acc!;
}

/// [f] AND [tail], with [tail] at the end of [f]'s AND chain; null when
/// the chain ends in an OR or a NOT (no level left to hold [tail]).
ObjectFilter? _appendAnd(ObjectFilter f, ObjectFilter tail) {
  if (f['OR'] != null || f['NOT'] != null) return null;
  final Criterion? and = f['AND'];
  if (and is SubFilterCriterion) {
    final ObjectFilter? inner = _appendAnd(and.filter, tail);
    if (inner == null) return null;
    return f.withCriterion(SubFilterCriterion(id: 'AND', filter: inner));
  }
  return f.withCriterion(SubFilterCriterion(id: 'AND', filter: tail));
}

/// Length (`duration`, an `IntCriterionInput` in whole seconds on Stash
/// v0.31: a value like 60.0 is refused). The custom range includes both
/// ends: from and to is BETWEEN, from alone GREATER_THAN one less, to
/// alone LESS_THAN one more.
Criterion? _lengthCriterion(ReelsLength? l) {
  if (l == null || l.isEmpty) return null;
  NumberCriterion n(CriterionModifier m, int v, [int? v2]) => NumberCriterion(
    id: 'duration',
    isFloat: false,
    modifier: m,
    value: v,
    value2: v2,
  );
  if (l.under case final int s) return n(CriterionModifier.lessThan, s);
  final int? min = l.min;
  final int? max = l.max;
  if (min != null && max != null) {
    return min <= max
        ? n(CriterionModifier.between, min, max)
        : n(CriterionModifier.between, max, min);
  }
  if (min != null) return n(CriterionModifier.greaterThan, min - 1);
  return n(CriterionModifier.lessThan, max! + 1);
}

Criterion? _resolutionCriterion(ReelsResolution? r) {
  if (r == null) return null;
  final (CriterionModifier, ReelsResolutionSize)? sent = switch (r.match) {
    ReelsResolutionMatch.atLeast => switch (r.size.below) {
      final ReelsResolutionSize below => (CriterionModifier.greaterThan, below),
      null => null,
    },
    ReelsResolutionMatch.equals => (CriterionModifier.equals, r.size),
    ReelsResolutionMatch.notEquals => (CriterionModifier.notEquals, r.size),
    ReelsResolutionMatch.lessThan => (CriterionModifier.lessThan, r.size),
  };
  if (sent == null) return null;
  return ResolutionCriterion(
    id: 'resolution',
    modifier: sent.$1,
    label: ResolutionCriterion.labels[sent.$2.wire] ?? sent.$2.label,
    value: sent.$2.wire,
  );
}
