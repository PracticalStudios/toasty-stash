/// What each hub module asks the server for (D72.3), built only from what
/// the app already reads from Stash: sorts (created_at, rating, random,
/// last_played_at, date), `resume_time`, `rating100`, `date` and the
/// markers list. Every shelf is one page of the module's card count
/// (D83.14, the default [hubShelfSize]); the Saved filters module reads one
/// item per filter card (its cover and count) and Library stats reads the
/// counts of the numbers the user chose. Modules read only when they are
/// built, which a lazy sliver list does as they scroll near the screen.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../data/browse_source.dart';
import '../domain/criterion.dart';
import '../domain/criterion_modifier.dart';
import '../domain/filter_entity.dart';
import '../domain/object_filter.dart';
import '../domain/saved_filter.dart';
import '../domain/sort.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';
import '../state/browse_query.dart';
import '../state/library_counts.dart';
import 'hub_modules.dart';

/// Items per hub shelf (the default; a module's own card count overrides it).
const int hubShelfSize = hubDefaultCardCount;

/// Past years "On this day" looks back over (one OR branch each; Stash's
/// SQL parser refuses much deeper OR chains).
const int hubOnThisDayYears = 20;

/// Most recently played galleries one shelf asks for (one OR branch each).
const int hubRecentGalleriesShown = 20;

SortSpec _desc(String key) => SortSpec(key, SortDirection.desc);

BrowseQuery _scenes(List<Criterion> criteria, SortSpec sort) => BrowseQuery(
  kind: BrowseKind.scene,
  filter: ObjectFilter(FilterEntity.scene, criteria),
  sort: sort,
);

/// [criteria] joined with OR, as Stash nests it: `{a, OR: {b, OR: {c}}}`.
List<Criterion> _anyOf(FilterEntity entity, List<Criterion> criteria) {
  if (criteria.isEmpty) return const <Criterion>[];
  // Built back to front so the first criterion sits at the top level.
  ObjectFilter? chain;
  for (int i = criteria.length - 1; i >= 1; i--) {
    chain = ObjectFilter(entity, <Criterion>[
      criteria[i],
      if (chain != null) SubFilterCriterion(id: 'OR', filter: chain),
    ]);
  }
  return <Criterion>[
    criteria.first,
    if (chain != null) SubFilterCriterion(id: 'OR', filter: chain),
  ];
}

String _two(int n) => n.toString().padLeft(2, '0');

/// `created_at` after [day] (a `YYYY-MM-DD` timestamp bound).
Criterion createdSince(DateTime day) => DateCriterion(
  id: 'created_at',
  isTimestamp: true,
  modifier: CriterionModifier.greaterThan,
  value: '${day.year}-${_two(day.month)}-${_two(day.day)}',
);

/// Scenes dated on [now]'s month and day in the [hubOnThisDayYears] years
/// before it (29 February only in leap years).
List<Criterion> onThisDayCriteria(DateTime now) =>
    _anyOf(FilterEntity.scene, <Criterion>[
      for (int y = now.year - 1; y >= now.year - hubOnThisDayYears; y--)
        if (DateTime(y, now.month, now.day).month == now.month)
          DateCriterion(
            id: 'date',
            isTimestamp: false,
            modifier: CriterionModifier.equals,
            value: '$y-${_two(now.month)}-${_two(now.day)}',
          ),
    ]);

/// The list a module shows, or null for the modules that are not one list
/// (Saved filters, Saved filter shelf, Library stats) and for Recently
/// played galleries with no history yet. [seed] is Random picks' shuffle;
/// [galleryIds] the gallery history, newest first. The module's own
/// settings (D83.14) — sort override and time range — are applied on top.
BrowseQuery? hubModuleQuery(
  HubModule m, {
  required DateTime now,
  int seed = 1,
  List<String> galleryIds = const <String>[],
}) {
  final BrowseQuery? base = _baseModuleQuery(
    m,
    now: now,
    seed: seed,
    galleryIds: galleryIds,
  );
  return base == null ? null : _applyModuleSettings(m, base, now);
}

/// `created_at` before [range]'s start, or null for all time.
Criterion? hubTimeRangeCriterion(HubTimeRange range, DateTime now) =>
    switch (range) {
      HubTimeRange.all => null,
      HubTimeRange.days30 => createdSince(
        now.subtract(const Duration(days: 30)),
      ),
      HubTimeRange.year => createdSince(DateTime(now.year)),
    };

/// [q] with the module's sort and time-range settings (D83.14) applied.
BrowseQuery _applyModuleSettings(HubModule m, BrowseQuery q, DateTime now) {
  BrowseQuery out = q;
  if (m.sort != null && m.kind.hasSort) {
    out = out.copyWith(
      sort: SortSpec(m.sort!, m.sortDir ?? SortDirection.desc),
    );
  }
  final HubTimeRange? range = m.range;
  if (range != null && m.kind.hasTimeRange) {
    final Criterion? c = hubTimeRangeCriterion(range, now);
    if (c != null) out = out.copyWith(filter: out.filter.withCriterion(c));
  }
  return out;
}

BrowseQuery? _baseModuleQuery(
  HubModule m, {
  required DateTime now,
  int seed = 1,
  List<String> galleryIds = const <String>[],
}) {
  switch (m.kind) {
    case HubModuleKind.saved:
    case HubModuleKind.savedFilter:
    case HubModuleKind.stats:
      return null;
    case HubModuleKind.recent:
      return _scenes(const <Criterion>[], _desc('created_at'));
    case HubModuleKind.continueWatching:
      return _scenes(const <Criterion>[
        NumberCriterion(
          id: 'resume_time',
          isFloat: false,
          modifier: CriterionModifier.greaterThan,
          value: 0,
        ),
      ], _desc('last_played_at'));
    case HubModuleKind.random:
      return _scenes(
        const <Criterion>[],
        SortSpec('random', SortDirection.desc, randomSeed: seed),
      );
    case HubModuleKind.top:
      return _scenes(const <Criterion>[
        NumberCriterion(
          id: 'rating100',
          isFloat: false,
          modifier: CriterionModifier.notNull,
          hasValueObject: false,
        ),
      ], _desc('rating'));
    case HubModuleKind.performer:
    case HubModuleKind.shelf:
      final BrowseKind? target = m.target;
      final String? id = m.targetId;
      if (target == null || id == null) return null;
      final (String field, FilterEntity entity, int? depth) = switch (target) {
        BrowseKind.performer => ('performers', FilterEntity.performer, null),
        BrowseKind.studio => ('studios', FilterEntity.studio, 0),
        _ => ('tags', FilterEntity.tag, 0),
      };
      return _scenes(<Criterion>[
        IdsCriterion(
          id: field,
          hierarchical: depth != null,
          modifier: CriterionModifier.includes,
          items: <IdLabel>[IdLabel(id, m.targetName)],
          depth: depth,
          targetEntity: entity,
        ),
      ], _desc(m.kind == HubModuleKind.performer ? 'date' : 'created_at'));
    case HubModuleKind.onThisDay:
      return _scenes(onThisDayCriteria(now), _desc('date'));
    case HubModuleKind.unrated:
      return _scenes(const <Criterion>[
        NumberCriterion(
          id: 'rating100',
          isFloat: false,
          modifier: CriterionModifier.isNull,
          hasValueObject: false,
        ),
      ], _desc('created_at'));
    case HubModuleKind.galleries:
      final List<Criterion> ids = <Criterion>[
        for (final String id in galleryIds.take(hubRecentGalleriesShown))
          if (int.tryParse(id) case final int n)
            NumberCriterion(
              id: 'id',
              isFloat: false,
              modifier: CriterionModifier.equals,
              value: n,
            ),
      ];
      if (ids.isEmpty) return null;
      return BrowseQuery(
        kind: BrowseKind.gallery,
        filter: ObjectFilter(
          FilterEntity.gallery,
          _anyOf(FilterEntity.gallery, ids),
        ),
        sort: _desc('created_at'),
      );
    case HubModuleKind.markers:
      return BrowseQuery(kind: BrowseKind.marker, sort: _desc('created_at'));
  }
}

/// One shelf read: [query], for gallery history the order to show
/// ([order], newest first; the server returns its own order), and how many
/// cards to ask for ([count], a module's D83.14 card count).
@immutable
class HubShelfSpec {
  HubShelfSpec(
    this.query, {
    this.order = const <String>[],
    this.count = hubShelfSize,
  }) : key = '${jsonEncode(query.toJson())}|${order.join(',')}|$count';

  final BrowseQuery query;
  final List<String> order;
  final int count;
  final String key;

  @override
  bool operator ==(Object other) => other is HubShelfSpec && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// One shelf's items and its total.
@immutable
class HubShelf {
  const HubShelf(this.items, this.total);
  final List<BrowseItem> items;
  final int total;
}

Future<Result<BrowsePage>> _page(BrowseSource src, BrowseQuery q, int perPage) {
  final Map<String, dynamic> filter = q.filter.isEmpty
      ? const <String, dynamic>{}
      : q.filter.toGraphQL().input;
  return src.list(
    q.kind,
    page: 1,
    perPage: perPage,
    sort: q.sort.sortKey,
    direction: q.sort.direction.wire,
    q: q.trimmedQ,
    filter: filter.isEmpty ? null : filter,
  );
}

/// A module's shelf, read when the module is first built.
final hubShelfProvider = FutureProvider.autoDispose
    .family<Result<HubShelf>, HubShelfSpec>((Ref ref, HubShelfSpec spec) async {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const Ok<HubShelf>(HubShelf(<BrowseItem>[], 0));
      final Result<BrowsePage> r = await _page(src, spec.query, spec.count);
      return r.map((BrowsePage p) {
        if (spec.order.isEmpty) return HubShelf(p.items, p.count);
        final Map<String, BrowseItem> byId = <String, BrowseItem>{
          for (final BrowseItem i in p.items) i.id: i,
        };
        final List<BrowseItem> ordered = <BrowseItem>[
          for (final String id in spec.order) ?byId[id],
        ];
        return HubShelf(ordered, ordered.length);
      });
    });

/// A saved filter card's cover (its first item) and match count.
final hubSavedCoverProvider = FutureProvider.autoDispose
    .family<Result<HubShelf>, SavedFilter>((Ref ref, SavedFilter f) async {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      final BrowseKind? kind = BrowseKind.fromModeWire(f.modeWire);
      if (src == null || kind == null) {
        return const Ok<HubShelf>(HubShelf(<BrowseItem>[], 0));
      }
      final Result<BrowsePage> r = await _page(
        src,
        BrowseQuery.fromSaved(kind, f),
        1,
      );
      if (r case Ok<BrowsePage>(:final BrowsePage value) when ref.mounted) {
        ref.read(libraryCountsProvider.notifier).record(
          librarySourceServer(src),
          <String, num>{librarySavedKey(f): value.count},
        );
      }
      return r.map((BrowsePage p) => HubShelf(p.items, p.count));
    });

/// The Library stats numbers a stats module reads (D83.14): only the chosen
/// ones are fetched.
@immutable
class HubStatsRequest {
  HubStatsRequest(Iterable<HubStatKind> stats)
    : stats = List<HubStatKind>.unmodifiable(stats),
      key = stats.map((HubStatKind k) => k.wire).join(',');

  final List<HubStatKind> stats;
  final String key;

  @override
  bool operator ==(Object other) =>
      other is HubStatsRequest && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// Result marker of a Library stats read (D83.14). The numbers themselves
/// go to the library book, which is what the cells show; this carries none.
@immutable
class HubStats {
  const HubStats();
}

/// Scenes marked organized.
const Criterion hubOrganizedCriterion = BooleanCriterion(
  id: 'organized',
  value: true,
);

/// A scene counts as a favorite at or above this rating (Stash's heart).
const int hubFavoriteRating = 80;

/// Scenes at or above [hubFavoriteRating].
const Criterion hubFavoritesCriterion = NumberCriterion(
  id: 'rating100',
  isFloat: false,
  modifier: CriterionModifier.greaterThan,
  value: hubFavoriteRating - 1,
);

/// Scenes with no rating yet.
const Criterion hubUnratedCriterion = NumberCriterion(
  id: 'rating100',
  isFloat: false,
  modifier: CriterionModifier.isNull,
  hasValueObject: false,
);

/// The day a week before [now] ("This week").
DateTime hubWeekStart(DateTime now) =>
    DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));

/// Clock of the hub's date-based modules (tests override it).
final Provider<DateTime Function()> hubClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

Map<String, dynamic> _sceneFilter(List<Criterion> c) =>
    ObjectFilter(FilterEntity.scene, c).toGraphQL().input;

/// The scene filters of the hub's four filtered counts; a stale pass drops
/// their memo entries together with the scene total.
Map<String, dynamic> hubWeekFilter(DateTime now) =>
    _sceneFilter(<Criterion>[createdSince(hubWeekStart(now))]);
Map<String, dynamic> hubOrganizedFilter() =>
    _sceneFilter(<Criterion>[hubOrganizedCriterion]);
Map<String, dynamic> hubFavoritesFilter() =>
    _sceneFilter(<Criterion>[hubFavoritesCriterion]);
Map<String, dynamic> hubUnratedFilter() =>
    _sceneFilter(<Criterion>[hubUnratedCriterion]);

Failure? _firstFailure(List<Result<int>> results) {
  for (final Result<int> r in results) {
    if (r case Err<int>(:final Failure failure)) return failure;
  }
  return null;
}

final hubStatsProvider = FutureProvider.autoDispose
    .family<Result<HubStats>, HubStatsRequest>((
      Ref ref,
      HubStatsRequest request,
    ) async {
      final BrowseSource? src = ref.watch(browseSourceProvider);
      if (src == null) return const Err<HubStats>(UnknownFailure('no server'));
      // During a server switch the source can still be the previous server's
      // session for a moment: ask nothing there (its answers would be dropped
      // by the book anyway). The module ignores this Err (another server).
      final String? from = librarySourceServer(src);
      final String? active = ref.watch(activeServerProvider)?.id;
      // No active server at all counts as a mismatch too (a lingering old
      // session must get no requests).
      if (from != null && from != active) {
        return const Err<HubStats>(UnknownFailure('previous server'));
      }
      final Set<HubStatKind> need = request.stats.toSet();
      final DateTime now = ref.watch(hubClockProvider)();
      final Map<String, dynamic> week = hubWeekFilter(now);
      final Map<String, dynamic> organized = hubOrganizedFilter();
      final Map<String, dynamic> favorites = hubFavoritesFilter();
      final Map<String, dynamic> unrated = hubUnratedFilter();
      // The all-scenes read also gives the organized share its denominator.
      final bool needList =
          need.contains(HubStatKind.runtime) ||
          need.contains(HubStatKind.storage) ||
          need.contains(HubStatKind.scenes) ||
          need.contains(HubStatKind.organized);
      Future<Result<BrowsePage>> scenePage() => needList
          ? src.list(BrowseKind.scene, page: 1, perPage: 1)
          : Future<Result<BrowsePage>>.value(
              const Ok<BrowsePage>(
                BrowsePage(
                  items: <BrowseItem>[],
                  page: 1,
                  perPage: 1,
                  count: 0,
                ),
              ),
            );
      Future<Result<int>> countIf(
        HubStatKind k,
        BrowseKind kind,
        Map<String, dynamic>? f,
      ) => need.contains(k)
          ? src.count(kind, filter: f)
          : Future<Result<int>>.value(const Ok<int>(0));
      final (
        Result<BrowsePage> all,
        Result<int> w,
        Result<int> o,
        Result<int> gal,
        Result<int> img,
        Result<int> perf,
        Result<int> fav,
        Result<int> unr,
      ) = await (
        scenePage(),
        countIf(HubStatKind.week, BrowseKind.scene, week),
        countIf(HubStatKind.organized, BrowseKind.scene, organized),
        countIf(HubStatKind.galleries, BrowseKind.gallery, null),
        countIf(HubStatKind.images, BrowseKind.image, null),
        countIf(HubStatKind.performers, BrowseKind.performer, null),
        countIf(HubStatKind.favorites, BrowseKind.scene, favorites),
        countIf(HubStatKind.unrated, BrowseKind.scene, unrated),
      ).wait;
      // The library book gets only what was asked for and answered: a
      // stat not shown (the Ok(0) above) or a failed read writes nothing.
      if (ref.mounted) {
        final Map<String, num> answered = <String, num>{};
        if (needList) {
          if (all case Ok<BrowsePage>(:final BrowsePage value)) {
            answered[libraryKindKey(BrowseKind.scene)] = value.count;
            final double? sec = value.totals.durationSeconds;
            final double? bytes = value.totals.sizeBytes;
            if (sec != null) answered[libraryRuntimeKey] = sec;
            if (bytes != null) answered[libraryStorageKey] = bytes;
          }
        }
        void put(HubStatKind k, String key, Result<int> r) {
          if (!need.contains(k)) return;
          if (r case Ok<int>(:final int value)) answered[key] = value;
        }

        put(HubStatKind.week, libraryWeekKey, w);
        put(HubStatKind.organized, libraryOrganizedKey, o);
        put(HubStatKind.galleries, libraryKindKey(BrowseKind.gallery), gal);
        put(HubStatKind.images, libraryKindKey(BrowseKind.image), img);
        put(HubStatKind.performers, libraryKindKey(BrowseKind.performer), perf);
        put(HubStatKind.favorites, libraryFavoritesKey, fav);
        put(HubStatKind.unrated, libraryUnratedKey, unr);
        ref
            .read(libraryCountsProvider.notifier)
            .record(librarySourceServer(src), answered);
      }
      final Failure? fail =
          switch (all) {
            Err<BrowsePage>(:final Failure failure) => failure,
            _ => null,
          } ??
          _firstFailure(<Result<int>>[w, o, gal, img, perf, fav, unr]);
      if (fail != null) return Err<HubStats>(fail);
      return const Ok<HubStats>(HubStats());
    });
