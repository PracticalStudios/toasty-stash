import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/session/snapshot_providers.dart'
    show jsonSnapshotStoreProvider;
import '../../../core/result.dart';
import '../../../data/local/json_snapshot_store.dart' show JsonSnapshotStore;
import '../../../data/graphql/request_abort.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../domain/criterion.dart';
import '../domain/filter_entity.dart';
import '../domain/saved_filter.dart';
import '../../gallery/data/gallery_cover_choice.dart' show GalleryCoverPick;
import '../../gallery/data/gallery_cover_picker.dart';
import '../model/browse_item.dart';
import '../model/browse_kind.dart';

/// One page of a Browse list.
class BrowsePage {
  const BrowsePage({
    required this.items,
    required this.page,
    required this.perPage,
    required this.count,
    this.totals = const ListTotals(),
  });

  final List<BrowseItem> items;
  final int page;
  final int perPage;

  /// Total matching items on the server (memoized count query).
  final int count;
  final ListTotals totals;
}

/// Everything the Browse screens read and write, for one server session.
/// The real implementation is [SessionBrowseSource]; tests pass a fake.
abstract class BrowseSource {
  /// One page. [filter] is the `*FilterType` GraphQL input, [sort] the raw
  /// sort key (`random_<seed>` included) and [direction] `ASC`/`DESC`.
  Future<Result<BrowsePage>> list(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
  });

  /// Total items of [kind] matching [q] and [filter] (memoized per shape).
  Future<Result<int>> count(
    BrowseKind kind, {
    String? q,
    Map<String, dynamic>? filter,
  });

  /// Saved filters of [kind], or of every kind when null.
  Future<Result<List<SavedFilter>>> savedFilters({BrowseKind? kind});

  /// One saved filter, or `Ok(null)` when it no longer exists.
  Future<Result<SavedFilter?>> savedFilter(String id);

  /// The server's default filter for [kind], or `Ok(null)`.
  Future<Result<SavedFilter?>> defaultFilter(BrowseKind kind);

  /// Creates ([SavedFilter.id] null) or overwrites a saved filter. Blocked
  /// while offline.
  Future<Result<SavedFilter>> saveFilter(SavedFilter filter);

  /// Deletes a saved filter. Blocked while offline.
  Future<Result<bool>> deleteFilter(String id);

  /// Makes [filter] the server's default filter for its mode, the one the
  /// web UI uses too (D41.4). Blocked while offline.
  Future<Result<void>> setDefaultFilter(SavedFilter filter);

  /// Name search used by id pickers (tags, performers, studios, ...).
  Future<Result<List<IdLabel>>> lookup(FilterEntity target, String q);

  /// Drops memoized counts (pull to refresh).
  void invalidateCounts();
}

/// A [BrowseSource] that can drop just the unfiltered kind totals of its
/// count memo (the library book's stale-visit pass), keeping the filtered
/// counts. Other sources (tests' fakes) fall back to
/// [BrowseSource.invalidateCounts].
abstract interface class KindTotalsSource implements BrowseSource {
  void invalidateKindTotals();
}

/// A [BrowseSource] that can drop the memoized count of one filter of one
/// kind (the hub's week / organized / favorites / unrated counts, which a
/// stale-visit pass asks again together with the scene total).
abstract interface class FilteredCountsSource implements BrowseSource {
  void invalidateFilteredCount(BrowseKind kind, Map<String, dynamic>? filter);
}

/// A [BrowseSource] whose count query can be aborted with a
/// [RequestAbortToken] (the filter panel's "Show N scenes" count, D90 1b:
/// each edit supersedes the count still in flight). Other sources (tests
/// inject a plain fake) are counted through [BrowseSource.count].
abstract interface class AbortableCountSource implements BrowseSource {
  /// [BrowseSource.count], torn down when [cancel] is aborted.
  Future<Result<int>> countAbortable(
    BrowseKind kind, {
    String? q,
    Map<String, dynamic>? filter,
    required RequestAbortToken cancel,
  });
}

/// An [IdLabel] of a picker page with the entity's picture URL as the
/// server named it (it may be Stash's generated default). The URL is for
/// the row only: it is not saved with a filter and not part of equality.
class PickerIdLabel extends IdLabel {
  const PickerIdLabel(super.id, super.label, this.imageUrl, {this.sceneCount});

  final String? imageUrl;

  /// How many scenes the item has, when the read asked for it (the Reels
  /// Filter window, D253); null otherwise.
  final int? sceneCount;
}

/// A [PagedLookupSource] that can also give each row its scene count
/// (`scene_count`) in the same answer. Only the Reels Filter window asks
/// for it (D253 prototype: "N scenes" under each name); Browse's pickers
/// read names alone, as the server counts scenes for every row.
abstract interface class SceneCountLookupSource implements PagedLookupSource {
  /// [PagedLookupSource.lookupPage] with [PickerIdLabel.sceneCount] set
  /// on each row of a performer, studio, tag or group page.
  Future<Result<LookupPage>> lookupPageWithSceneCounts(
    FilterEntity target,
    String q, {
    required int page,
    RequestAbortToken? cancel,
  });
}

/// One page of an id picker's name search.
class LookupPage {
  const LookupPage(this.items, {required this.hasMore, this.total});

  /// Names per page of a paged picker search: what the source asks the
  /// server for and how far ahead of its last loaded row the picker asks
  /// for the next page. 100, so a fast fling (about 90 rows a second)
  /// has a second of rows in hand while the next page is read; 50,000
  /// names are 500 requests.
  static const int pageSize = 100;

  final List<IdLabel> items;

  /// The server may hold a further page (this one came back full).
  final bool hasMore;

  /// How many names match in all, when the reader knows it without a
  /// further query: a list held in memory, or a names-only page of
  /// performers, studios, groups or tags (the server sends the count in
  /// the same answer; for groups it leaves out the playlists the rows
  /// leave out). Null otherwise.
  final int? total;
}

/// A [BrowseSource] whose picker name search can be read page by page, so
/// a picker reaches every performer, studio, group or tag of a library of
/// any size (the first page alone is [BrowseSource.lookup]). Other
/// sources (tests inject a plain fake) are read whole through
/// [lookupPageOf].
abstract interface class PagedLookupSource implements BrowseSource {
  /// Page [page] (from 1) of the names matching [q], sorted by name on
  /// the server; aborted when [cancel] is.
  Future<Result<LookupPage>> lookupPage(
    FilterEntity target,
    String q, {
    required int page,
    RequestAbortToken? cancel,
  });
}

/// Page [page] of [src]'s name search: through [PagedLookupSource] when
/// [src] is one, else the whole [BrowseSource.lookup] answer as the only
/// page.
Future<Result<LookupPage>> lookupPageOf(
  BrowseSource src,
  FilterEntity target,
  String q, {
  required int page,
  RequestAbortToken? cancel,
}) async {
  if (src is PagedLookupSource) {
    return src.lookupPage(target, q, page: page, cancel: cancel);
  }
  if (page > 1) {
    return const Ok<LookupPage>(LookupPage(<IdLabel>[], hasMore: false));
  }
  final Result<List<IdLabel>> r = await src.lookup(target, q);
  return r.map((List<IdLabel> l) => LookupPage(l, hasMore: false));
}

/// A [BrowseSource] that can read a page without asking the server to count
/// the whole matching set, for screens that never show the total (filter
/// picker lookups, suggestions, For you's favourites, Reels). The page's
/// [BrowsePage.count] is then a lower bound (exact for a short page, one
/// more than shown for a full one). At a million scenes a count is a scan
/// of up to seconds on the server. Other sources (tests inject a plain
/// fake) are read through [BrowseSource.list] by [listWithoutCount].
abstract interface class CountlessBrowseSource implements BrowseSource {
  /// One page like [BrowseSource.list], no count request; aborted when
  /// [cancel] completes.
  Future<Result<BrowsePage>> listPage(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    RequestAbortToken? cancel,
  });
}

/// One page of [kind] for a screen that does not show the total: through
/// [CountlessBrowseSource] when [src] is one, else [BrowseSource.list].
Future<Result<BrowsePage>> listWithoutCount(
  BrowseSource src,
  BrowseKind kind, {
  required int page,
  required int perPage,
  String? sort,
  String? direction,
  String? q,
  Map<String, dynamic>? filter,
  RequestAbortToken? cancel,
}) => src is CountlessBrowseSource
    ? src.listPage(
        kind,
        page: page,
        perPage: perPage,
        sort: sort,
        direction: direction,
        q: q,
        filter: filter,
        cancel: cancel,
      )
    : src.list(
        kind,
        page: page,
        perPage: perPage,
        sort: sort,
        direction: direction,
        q: q,
        filter: filter,
      );

/// [BrowseSource] over the active [ServerSession]'s entity repositories.
/// Reads go through `session.run`, writes through `session.mutate`, so the
/// offline tracking and late-response dropping of the session apply.
class SessionBrowseSource
    implements
        AbortableCountSource,
        CountlessBrowseSource,
        KindTotalsSource,
        FilteredCountsSource,
        SceneCountLookupSource {
  SessionBrowseSource(this.session, {this.coverStore});

  final ServerSession session;

  /// Where the D97.1 cover picks are remembered (binds the session's one
  /// picker); null keeps them in memory.
  final JsonSnapshotStore? coverStore;

  EntityRepositories get _repos => session.entities;

  @override
  Future<Result<BrowsePage>> list(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
  }) => readPage(
    kind,
    page: page,
    perPage: perPage,
    sort: sort,
    direction: direction,
    q: q,
    filter: filter,
  );

  @override
  Future<Result<BrowsePage>> listPage(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    RequestAbortToken? cancel,
  }) => readPage(
    kind,
    page: page,
    perPage: perPage,
    sort: sort,
    direction: direction,
    q: q,
    filter: filter,
    cancel: cancel,
    withCount: false,
  );

  /// The one page read behind [list], [listPage] and the search source's
  /// abortable read. The read-cache key names the count mode (a page
  /// without a count carries a lower bound, never mixed with an exact one).
  Future<Result<BrowsePage>> readPage(
    BrowseKind kind, {
    required int page,
    required int perPage,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    RequestAbortToken? cancel,
    bool withCount = true,
    bool cached = true,
  }) async {
    Future<Result<BrowsePage>> run<C>(
      EntityRepository<C, Object?> repo,
      BrowseItem Function(C) map,
    ) async {
      Future<Result<EntityPage<C>>> read() => repo.list(
        page: page,
        perPage: perPage,
        sort: sort,
        direction: direction,
        q: q,
        filter: filter,
        cancel: cancel,
        withCount: withCount,
      );
      // [cached] false: the answer is not kept as an offline fallback
      // (and evicts no other screen's answer from the session's cache).
      final Result<EntityPage<C>> r = cached
          ? await session.runCached(
              '${withCount ? 'list' : 'list0'}:${kind.segment}:'
              '${jsonEncode(<String, Object?>{'page': page, 'per_page': perPage, 'sort': sort, 'direction': direction, 'q': q, 'filter': filter})}',
              read,
            )
          : await session.run(read);
      BrowsePage toPage(EntityPage<C> p) => BrowsePage(
        items: <BrowseItem>[for (final C c in p.items) map(c)],
        page: p.page,
        perPage: p.perPage,
        count: p.count,
        totals: p.totals,
      );
      return switch (r) {
        Ok<EntityPage<C>>(:final EntityPage<C> value) => Ok<BrowsePage>(
          toPage(value),
        ),
        // A partial page still shows what arrived.
        Err<EntityPage<C>>(
          failure: PartialDataFailure(partialData: final EntityPage<C> p),
        ) =>
          Ok<BrowsePage>(toPage(p)),
        Err<EntityPage<C>>(:final Failure failure) => Err<BrowsePage>(failure),
      };
    }

    return switch (kind) {
      BrowseKind.scene => run(_repos.scenes, BrowseItem.fromScene),
      BrowseKind.image => run(_repos.images, BrowseItem.fromImage),
      BrowseKind.gallery => _withCovers(
        run(_repos.galleries, BrowseItem.fromGallery),
      ),
      BrowseKind.performer => run(_repos.performers, BrowseItem.fromPerformer),
      BrowseKind.studio => run(_repos.studios, BrowseItem.fromStudio),
      BrowseKind.tag => run(_repos.tags, BrowseItem.fromTag),
      BrowseKind.group => run(_repos.groups, BrowseItem.fromGroup),
      BrowseKind.marker => run(_repos.sceneMarkers, BrowseItem.fromMarker),
    };
  }

  /// A page of galleries is handed on only once the D97.1 covers of its
  /// landscape-cover galleries are decided (one batched read, at most the
  /// picker's cap; never fails the page), so no card paints the Stash
  /// cover and then switches to a portrait image.
  Future<Result<BrowsePage>> _withCovers(
    Future<Result<BrowsePage>> read,
  ) async {
    final Result<BrowsePage> r = await read;
    if (r case Ok<BrowsePage>(:final BrowsePage value)) {
      await GalleryCoverPicker.of(session, store: coverStore).settle(
        <GalleryCoverPick>[
          for (final BrowseItem i in value.items) ?GalleryCoverPick.maybeOf(i),
        ],
      );
    }
    return r;
  }

  EntityRepository<Object?, Object?> _repo(BrowseKind kind) => switch (kind) {
    BrowseKind.scene => _repos.scenes,
    BrowseKind.image => _repos.images,
    BrowseKind.gallery => _repos.galleries,
    BrowseKind.performer => _repos.performers,
    BrowseKind.studio => _repos.studios,
    BrowseKind.tag => _repos.tags,
    BrowseKind.group => _repos.groups,
    BrowseKind.marker => _repos.sceneMarkers,
  };

  @override
  Future<Result<int>> count(
    BrowseKind kind, {
    String? q,
    Map<String, dynamic>? filter,
  }) async {
    final Result<ListTotals> r = await session.run(
      () => _repo(kind).count(q: q, filter: filter),
    );
    return r.map((ListTotals t) => t.count);
  }

  @override
  Future<Result<int>> countAbortable(
    BrowseKind kind, {
    String? q,
    Map<String, dynamic>? filter,
    required RequestAbortToken cancel,
  }) async {
    final Result<ListTotals> r = await session.run(
      () => _repo(kind).count(q: q, filter: filter, cancel: cancel),
    );
    return r.map((ListTotals t) => t.count);
  }

  @override
  Future<Result<List<SavedFilter>>> savedFilters({BrowseKind? kind}) async {
    final Result<List<SavedFilterRecord>> r = await session.run(
      () => _repos.savedFilters.list(mode: kind?.mode.wire),
    );
    return r.map(
      (List<SavedFilterRecord> list) => <SavedFilter>[
        for (final SavedFilterRecord f in list)
          SavedFilter.parse(f.toSavedJson()),
      ],
    );
  }

  @override
  Future<Result<SavedFilter?>> savedFilter(String id) async {
    final Result<SavedFilterRecord?> r = await session.run(
      () => _repos.savedFilters.get(id),
    );
    return r.map(
      (SavedFilterRecord? f) =>
          f == null ? null : SavedFilter.parse(f.toSavedJson()),
    );
  }

  @override
  Future<Result<SavedFilter?>> defaultFilter(BrowseKind kind) async {
    final Result<SavedFilterRecord?> r = await session.run(
      () => _repos.savedFilters.defaultFilter(kind.mode.wire),
    );
    return r.map(
      (SavedFilterRecord? f) =>
          f == null ? null : SavedFilter.parse(f.toSavedJson()),
    );
  }

  @override
  Future<Result<SavedFilter>> saveFilter(SavedFilter filter) async {
    final Result<SavedFilterRecord> r = await session.mutate(
      () => _repos.savedFilters.save(filter.toSaveFilterInput()),
    );
    return r.map((SavedFilterRecord f) => SavedFilter.parse(f.toSavedJson()));
  }

  @override
  Future<Result<bool>> deleteFilter(String id) =>
      session.mutate(() => _repos.savedFilters.destroy(id));

  @override
  Future<Result<void>> setDefaultFilter(SavedFilter filter) => session.mutate(
    () => _repos.savedFilters.setDefault(
      filter.modeWire,
      filter.toSetDefaultFilterInput(),
    ),
  );

  /// The first [lookupPageSize] names, as before paging: read through the
  /// session's cache, so the last answer shows while the server is away.
  @override
  Future<Result<List<IdLabel>>> lookup(FilterEntity target, String q) async =>
      (await _lookup(
        target,
        q,
        page: 1,
        perPage: lookupPageSize,
        cached: true,
      )).map((LookupPage p) => p.items);

  /// [LookupPage.pageSize] names per page. Page 1 is read through the
  /// session's cache like [lookup] (the picker opens on the last answer
  /// while the server is away). Later pages are not: a long scroll would
  /// push the other screens' answers out of the cache for pages nobody
  /// reads offline. Performers, studios, groups and tags are read by id
  /// and name alone ([EntityRepository.names]): the picker shows nothing
  /// else, and a page of 100 is about 4 KB (decoded on the UI isolate,
  /// under `stashOffIsolateDecodeBytes`) where the cards are 40 to 55 KB
  /// with their counts worked out for every row.
  @override
  Future<Result<LookupPage>> lookupPage(
    FilterEntity target,
    String q, {
    required int page,
    RequestAbortToken? cancel,
  }) => _lookup(
    target,
    q,
    page: page,
    perPage: LookupPage.pageSize,
    cached: page <= 1,
    cancel: cancel,
    namesOnly: true,
  );

  @override
  Future<Result<LookupPage>> lookupPageWithSceneCounts(
    FilterEntity target,
    String q, {
    required int page,
    RequestAbortToken? cancel,
  }) => _lookup(
    target,
    q,
    page: page,
    perPage: LookupPage.pageSize,
    cached: page <= 1,
    cancel: cancel,
    namesOnly: true,
    withSceneCounts: true,
  );

  Future<Result<LookupPage>> _lookup(
    FilterEntity target,
    String q, {
    required int page,
    required int perPage,
    required bool cached,
    RequestAbortToken? cancel,
    bool namesOnly = false,
    bool withSceneCounts = false,
  }) async {
    final BrowseKind? kind = BrowseKind.fromEntity(target);
    if (kind == null) {
      return const Ok<LookupPage>(LookupPage(<IdLabel>[], hasMore: false));
    }
    final String? text = q.trim().isEmpty ? null : q.trim();
    if (namesOnly && _namedKinds.contains(kind)) {
      return _lookupNames(
        kind,
        text,
        page: page,
        perPage: perPage,
        cached: cached,
        cancel: cancel,
        withSceneCounts: withSceneCounts,
      );
    }
    final String sort = switch (kind) {
      BrowseKind.scene ||
      BrowseKind.image ||
      BrowseKind.gallery ||
      BrowseKind.marker => 'title',
      _ => 'name',
    };
    // Names only: no count of the whole set for a picker.
    final Result<BrowsePage> r = await readPage(
      kind,
      page: page,
      perPage: perPage,
      sort: sort,
      direction: 'ASC',
      q: text,
      cancel: cancel,
      withCount: false,
      cached: cached,
    );
    return r.map(
      (BrowsePage p) => LookupPage(<IdLabel>[
        for (final BrowseItem i in p.items) IdLabel(i.id, i.title),
      ], hasMore: p.items.length >= perPage),
    );
  }

  /// The kinds a picker page reads by id and name alone.
  static const Set<BrowseKind> _namedKinds = <BrowseKind>{
    BrowseKind.performer,
    BrowseKind.studio,
    BrowseKind.group,
    BrowseKind.tag,
  };

  /// [_lookup] for [_namedKinds] without the cards: the same sort, text
  /// and filter as the card page ([readPage]), so the same names in the
  /// same order.
  Future<Result<LookupPage>> _lookupNames(
    BrowseKind kind,
    String? q, {
    required int page,
    required int perPage,
    required bool cached,
    RequestAbortToken? cancel,
    bool withSceneCounts = false,
  }) async {
    Future<Result<EntityNames>> read() => _repo(kind).namesPage(
      page: page,
      perPage: perPage,
      sort: 'name',
      direction: 'ASC',
      q: q,
      cancel: cancel,
      withSceneCounts: withSceneCounts,
    );
    final Result<EntityNames> r = cached
        ? await session.runCached(
            'names${withSceneCounts ? '+counts' : ''}:${kind.segment}:'
            '${jsonEncode(<String, Object?>{'page': page, 'per_page': perPage, 'q': q})}',
            read,
          )
        : await session.run(read);
    LookupPage toPage(EntityNames n) => LookupPage(
      <IdLabel>[
        for (final EntityRef e in n.rows)
          PickerIdLabel(
            e.id,
            e.name,
            e.imageUrl,
            sceneCount: n.sceneCounts?[e.id],
          ),
      ],
      hasMore: n.rows.length >= perPage,
      total: n.count,
    );
    return switch (r) {
      Ok<EntityNames>(:final EntityNames value) => Ok<LookupPage>(
        toPage(value),
      ),
      // A partial page still shows what arrived.
      Err<EntityNames>(
        failure: PartialDataFailure(partialData: final EntityNames rows),
      ) =>
        Ok<LookupPage>(toPage(rows)),
      Err<EntityNames>(:final Failure failure) => Err<LookupPage>(failure),
    };
  }

  /// Names of [lookup] (the first page only) and of the Edit pickers.
  static const int lookupPageSize = 40;

  @override
  void invalidateCounts() => _repos.invalidateCounts();

  @override
  void invalidateKindTotals() => _repos.invalidateKindTotals();

  @override
  void invalidateFilteredCount(BrowseKind kind, Map<String, dynamic>? filter) =>
      _repo(kind).invalidateCountFor(filter);
}

/// The active session's [BrowseSource]; null while no server is open.
/// Override in tests with a fake.
final Provider<BrowseSource?> browseSourceProvider = Provider<BrowseSource?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  return session == null
      ? null
      : SessionBrowseSource(
          session,
          coverStore: ref.read(jsonSnapshotStoreProvider),
        );
});
