import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart' show protected;
import 'package:gql/ast.dart';
import 'package:gql/language.dart' show parseString;
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../../core/logging.dart';
import '../../../core/result.dart';
import '../../graphql/query_runner.dart';
import '../../graphql/request_abort.dart';
import '../../media/media_url.dart';
import '../../models/entities/entity_common.dart';

/// Runs [document] with plain JSON [variables] and maps the raw `data` map.
///
/// Filters arrive from the Browse domain as plain `*FilterType` JSON, so
/// variables are passed through untouched instead of being rebuilt as
/// generated input classes (which would drop keys they do not know). The
/// mapper does the typed parse with the generated `Query$...fromJson`; a
/// shape mismatch becomes a typed [Failure] through [runTypedOperation].
///
/// [timeout] replaces the client's end-to-end query deadline
/// (`stashQueryTimeout`) for a read the server is known to take long on
/// (the duplicate finder at low accuracy).
Future<Result<R>> runRawOperation<R>({
  required GraphQLClient client,
  required DocumentNode document,
  required String operationName,
  Map<String, dynamic> variables = const <String, dynamic>{},
  required R Function(Map<String, dynamic> data) map,
  bool mutation = false,
  RedactingLogger? log,
  Duration? timeout,
  RequestAbortToken? cancel,
}) => runTypedOperation<Map<String, dynamic>, R>(
  log: log,
  send: (FetchPolicy fetch, ErrorPolicy errors) => mutation
      ? client.mutate(
          MutationOptions<Map<String, dynamic>>(
            document: document,
            operationName: operationName,
            variables: variables,
            fetchPolicy: fetch,
            errorPolicy: errors,
            parserFn: (Map<String, dynamic> d) => d,
            queryRequestTimeout: timeout,
            context: cancel == null
                ? const Context()
                : Context().withEntry(cancel),
          ),
        )
      : client.query(
          QueryOptions<Map<String, dynamic>>(
            document: document,
            operationName: operationName,
            variables: variables,
            fetchPolicy: fetch,
            errorPolicy: errors,
            parserFn: (Map<String, dynamic> d) => d,
            queryRequestTimeout: timeout,
            context: cancel == null
                ? const Context()
                : Context().withEntry(cancel),
          ),
        ),
  map: map,
);

/// Documents and mappers that make one entity type readable.
class EntityOperations<C, D> {
  const EntityOperations({
    required this.filterVariable,
    required this.listDocument,
    required this.listOperationName,
    required this.countDocument,
    required this.countOperationName,
    required this.detailDocument,
    required this.detailOperationName,
    required this.readList,
    required this.readCount,
    required this.readDetail,
    this.detailVariables,
    this.names,
  });

  /// Name of the entity filter variable, e.g. `scene_filter`.
  final String filterVariable;
  final DocumentNode listDocument;
  final String listOperationName;
  final DocumentNode countDocument;
  final String countOperationName;
  final DocumentNode detailDocument;
  final String detailOperationName;

  final List<C> Function(Map<String, dynamic> data, MediaUrlResolver media)
  readList;
  final ListTotals Function(Map<String, dynamic> data) readCount;

  /// Null when the server has no entity with that id.
  final D? Function(Map<String, dynamic> data, MediaUrlResolver media)
  readDetail;

  /// Detail variables for an id; defaults to `{id: id}`.
  final Map<String, dynamic> Function(String id)? detailVariables;

  /// The names-only list of this type ([EntityRepository.names]); null
  /// for a type that has none.
  final EntityNamesOperation? names;
}

/// The list query of one entity type with `id`, `name` and the one image
/// path field (an id picker's page) and the `count` of the whole answer:
/// the arguments of the card list query, none of its other fields.
/// The image path is a plain string (the server builds it, no file is read
/// for it), and it comes in the same answer: no request per row. Written by hand, so it
/// needs no generated code; `id`, `name`, `count` (the field the Count
/// queries read) and the two arguments exist on every supported server.
class EntityNamesOperation {
  EntityNamesOperation({
    required this.operationName,
    required this.root,
    required this.list,
    required String filterVariable,
    required String filterType,
    required this.imageField,
    this.countField,
  }) : document = parseString(
         'query $operationName(\$filter: FindFilterType, '
         '\$$filterVariable: $filterType) { '
         '$root(filter: \$filter, $filterVariable: \$$filterVariable) '
         '{ count $list { id name $imageField } } }',
       ),
       documentWithCounts = countField == null
           ? null
           : parseString(
               'query $operationName(\$filter: FindFilterType, '
               '\$$filterVariable: $filterType) { '
               '$root(filter: \$filter, $filterVariable: \$$filterVariable) '
               '{ count $list { id name $imageField $countField } } }',
             );

  final String operationName;

  /// The root field (`findPerformers`) and its list (`performers`).
  final String root;
  final String list;

  /// The entity's picture field: `image_path`, or `front_image_path` for a
  /// group.
  final String imageField;
  final DocumentNode document;

  /// The per-row scene count field (`scene_count`), asked only by a
  /// caller that shows it (the Reels Filter window, D253); null for a
  /// type without one. Browse's pickers never ask for it: the server
  /// counts scenes for every row it returns.
  final String? countField;

  /// [document] with [countField] in each row; null without one.
  final DocumentNode? documentWithCounts;

  /// The per-row counts of an answer of [documentWithCounts], by id.
  Map<String, int> readCounts(Map<String, dynamic> data) {
    final Object? rows = (data[root] as Map<String, dynamic>?)?[list];
    final String? field = countField;
    if (rows is! List<Object?> || field == null) return const <String, int>{};
    return <String, int>{
      for (final Object? row in rows)
        if (row case {'id': final String id})
          if (row[field] case final int n) id: n,
    };
  }

  /// The rows of an answer, in server order. A row without an id or a
  /// name is left out; an answer without the list is a shape mismatch.
  List<EntityRef> read(Map<String, dynamic> data, MediaUrlResolver media) {
    final Object? rows = (data[root] as Map<String, dynamic>?)?[list];
    if (rows is! List<Object?>) {
      throw FormatException('$root.$list is missing');
    }
    return <EntityRef>[
      for (final Object? row in rows)
        if (row case {'id': final String id, 'name': final String name})
          EntityRef(
            id: id,
            name: name,
            imageUrl: media.resolve(switch (row[imageField]) {
              final String path => path,
              _ => null,
            }),
          ),
    ];
  }

  /// How many rows match in all (every page), or null when the answer
  /// does not say.
  int? readCount(Map<String, dynamic> data) =>
      switch ((data[root] as Map<String, dynamic>?)?['count']) {
        final int n => n,
        _ => null,
      };
}

/// A page of [EntityRepository.namesPage]: its rows, and how many rows
/// match in all pages (null when the server did not say).
class EntityNames {
  const EntityNames(this.rows, {this.count, this.sceneCounts});

  final List<EntityRef> rows;
  final int? count;

  /// Scene count per row id, when they were asked for
  /// ([EntityRepository.namesPage] `withSceneCounts`); null otherwise.
  final Map<String, int>? sceneCounts;
}

/// Read side of one entity type (P2.0): paged list with a memoized count,
/// and detail by id. Session-scoped: build one per server session so the
/// count memo never crosses servers.
class EntityRepository<C, D> {
  EntityRepository(
    this._client,
    this.media,
    this._ops, {
    this.maxPerPage = 1000,
    this.countMemoLimit = 64,
    this.log,
  });

  final GraphQLClient _client;

  /// Session logger for failures of this repository's operations (E21).
  final RedactingLogger? log;
  final MediaUrlResolver media;
  final EntityOperations<C, D> _ops;

  /// Upper bound for one page. `per_page: -1` ("everything") is never sent.
  final int maxPerPage;

  /// Most query shapes whose count is kept.
  final int countMemoLimit;

  final LinkedHashMap<String, Future<Result<ListTotals>>> _counts =
      LinkedHashMap<String, Future<Result<ListTotals>>>();

  Failure? _pageArgumentFailure(int page, int perPage, String? direction) {
    if (page < 1) {
      return GraphQLValidationFailure('page must be >= 1 (got $page)');
    }
    if (perPage < 1 || perPage > maxPerPage) {
      return GraphQLValidationFailure(
        'per_page must be between 1 and $maxPerPage (got $perPage)',
      );
    }
    final String? dir = direction?.toUpperCase();
    if (dir != null && dir != 'ASC' && dir != 'DESC') {
      return GraphQLValidationFailure(
        'direction must be ASC or DESC ($direction)',
      );
    }
    return null;
  }

  /// One page of ids and names, without the cards: what an id picker
  /// shows. Same rows in the same order as [list] with these arguments
  /// (the same `filter` and entity filter are sent); no count request (the count comes in the same answer). A
  /// partial list arrives as [PartialDataFailure] whose `partialData` is
  /// the rows that came. [UnknownFailure] for a type without a names
  /// query.
  Future<Result<EntityNames>> namesPage({
    int page = 1,
    int perPage = 25,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    RequestAbortToken? cancel,
    bool withSceneCounts = false,
  }) async {
    final EntityNamesOperation? op = _ops.names;
    if (op == null) {
      return const Err<EntityNames>(
        UnknownFailure('No names query for this type'),
      );
    }
    // The row counts only for a caller that shows them (D253 Reels
    // window), and only for a type that has them.
    final DocumentNode? counted = withSceneCounts
        ? op.documentWithCounts
        : null;
    final Failure? bad = _pageArgumentFailure(page, perPage, direction);
    if (bad != null) return Err<EntityNames>(bad);
    final String? dir = direction?.toUpperCase();
    final String? query = (q == null || q.isEmpty) ? null : q;
    return runRawOperation<EntityNames>(
      client: _client,
      log: log,
      document: counted ?? op.document,
      // The same operation name: only the rows' fields differ.
      operationName: op.operationName,
      variables: <String, dynamic>{
        'filter': <String, dynamic>{
          'q': ?query,
          'page': page,
          'per_page': perPage,
          if (sort != null && sort.isNotEmpty) 'sort': sort,
          'direction': ?dir,
        },
        _ops.filterVariable: ?filter,
      },
      cancel: cancel,
      map: (Map<String, dynamic> d) => EntityNames(
        op.read(d, media),
        count: op.readCount(d),
        sceneCounts: counted == null ? null : op.readCounts(d),
      ),
    );
  }

  /// The rows of [namesPage] alone.
  Future<Result<List<EntityRef>>> names({
    int page = 1,
    int perPage = 25,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    RequestAbortToken? cancel,
  }) async {
    final Result<EntityNames> r = await namesPage(
      page: page,
      perPage: perPage,
      sort: sort,
      direction: direction,
      q: q,
      filter: filter,
      cancel: cancel,
    );
    return switch (r) {
      Ok<EntityNames>(:final EntityNames value) => Ok<List<EntityRef>>(
        value.rows,
      ),
      Err<EntityNames>(
        failure: PartialDataFailure(
          :final String message,
          :final List<String> affectedFields,
          partialData: final EntityNames part,
        ),
      ) =>
        Err<List<EntityRef>>(
          PartialDataFailure(
            message,
            affectedFields: affectedFields,
            partialData: part.rows,
          ),
        ),
      Err<EntityNames>(:final Failure failure) => Err<List<EntityRef>>(failure),
    };
  }

  /// One page. [page] and [perPage] are 1-based / positive. [sort] is the
  /// raw sort key (`created_at`, `random_<seed>`, ...), [direction] `ASC` or
  /// `DESC`. [filter] is the entity `*FilterType` JSON, sent as-is. [ids]
  /// limits the result to those ids.
  ///
  /// The count is fetched with a separate query and memoized per query
  /// shape (q + filter + ids); change sort or page and the count is reused.
  /// A partial list arrives as [PartialDataFailure] whose `partialData` is
  /// an [EntityPage].
  ///
  /// With [withCount] false no count request is sent (a screen that never
  /// shows the total: Reels, suggestions, pickers). The page then carries a
  /// lower bound: exact when the page is short, "at least one more" when it
  /// is full, so [EntityPage.hasMore] still answers "is there a next page".
  ///
  /// [cancel] aborts this read and its count request when the token is
  /// aborted (D88.8): the HTTP requests are torn down and fail with
  /// [CancelledFailure].
  Future<Result<EntityPage<C>>> list({
    int page = 1,
    int perPage = 25,
    String? sort,
    String? direction,
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
    RequestAbortToken? cancel,
    bool withCount = true,
  }) async {
    final Failure? bad = _pageArgumentFailure(page, perPage, direction);
    if (bad != null) return Err<EntityPage<C>>(bad);
    final String? dir = direction?.toUpperCase();
    final String? query = (q == null || q.isEmpty) ? null : q;

    final Map<String, dynamic> listVars = <String, dynamic>{
      'filter': <String, dynamic>{
        'q': ?query,
        'page': page,
        'per_page': perPage,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
        'direction': ?dir,
      },
      _ops.filterVariable: ?filter,
      'ids': ?ids,
    };

    final Future<Result<ListTotals>>? countFuture = withCount
        ? count(q: query, filter: filter, ids: ids, cancel: cancel)
        : null;
    final Result<List<C>> items = await runRawOperation<List<C>>(
      client: _client,
      log: log,
      document: _ops.listDocument,
      operationName: _ops.listOperationName,
      variables: listVars,
      cancel: cancel,
      map: (Map<String, dynamic> d) => _ops.readList(d, media),
    );
    final Result<ListTotals> totals;
    if (countFuture != null) {
      totals = await countFuture;
    } else {
      final int seen = items.valueOrNull?.length ?? 0;
      totals = Ok<ListTotals>(
        ListTotals(
          count: seen < perPage
              ? (page - 1) * perPage + seen
              : page * perPage + 1,
        ),
      );
    }

    EntityPage<C> pageOf(List<C> list, ListTotals t) => EntityPage<C>(
      items: list,
      page: page,
      perPage: perPage,
      count: t.count,
      totals: t,
    );

    switch (items) {
      case Ok<List<C>>(:final List<C> value):
        return switch (totals) {
          Ok<ListTotals>(value: final ListTotals t) => Ok<EntityPage<C>>(
            pageOf(value, t),
          ),
          Err<ListTotals>(:final Failure failure) => Err<EntityPage<C>>(
            failure,
          ),
        };
      case Err<List<C>>(:final Failure failure):
        if (failure is PartialDataFailure) {
          final Object? partial = failure.partialData;
          final ListTotals? t = totals.valueOrNull;
          return Err<EntityPage<C>>(
            PartialDataFailure(
              failure.message,
              affectedFields: failure.affectedFields,
              partialData: partial is List<C> && t != null
                  ? pageOf(partial, t)
                  : null,
            ),
          );
        }
        return Err<EntityPage<C>>(failure);
    }
  }

  /// Total for a query shape; memoized until [invalidateCounts]. Failures
  /// are not memoized. [cancel] aborts the count request with the token
  /// (D88.8), like [list].
  ///
  /// A cancellable count does not join an in-flight future: an abort would
  /// fail it for a reader whose own text is still current. It owns its
  /// request and joins the memo only once the answer lands (D88.8: each
  /// keystroke round supersedes the last). Counts without a token keep
  /// coalescing on the in-flight future.
  Future<Result<ListTotals>> count({
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
    RequestAbortToken? cancel,
  }) {
    final String? query = (q == null || q.isEmpty) ? null : q;
    final String key = countKey(q: query, filter: filter, ids: ids);
    final Future<Result<ListTotals>>? cached = _counts.remove(key);
    if (cached != null) {
      _counts[key] = cached; // most recently used last
      return cached;
    }
    final Future<Result<ListTotals>> fresh = runRawOperation<ListTotals>(
      client: _client,
      log: log,
      document: _ops.countDocument,
      operationName: _ops.countOperationName,
      variables: <String, dynamic>{
        // Only the count fields are selected; one item per page keeps the
        // server's paging work minimal.
        'filter': <String, dynamic>{'q': ?query, 'page': 1, 'per_page': 1},
        _ops.filterVariable: ?filter,
        'ids': ?ids,
      },
      cancel: cancel,
      map: _ops.readCount,
    );
    if (cancel == null) {
      _memoizeCount(key, fresh);
      unawaited(
        fresh.then((Result<ListTotals> r) {
          if (!r.isOk && identical(_counts[key], fresh)) _counts.remove(key);
        }),
      );
    } else {
      unawaited(
        fresh.then((Result<ListTotals> r) {
          if (r.isOk && !_counts.containsKey(key)) _memoizeCount(key, fresh);
        }),
      );
    }
    return fresh;
  }

  void _memoizeCount(String key, Future<Result<ListTotals>> fresh) {
    _counts[key] = fresh;
    while (_counts.length > countMemoLimit) {
      _counts.remove(_counts.keys.first);
    }
  }

  /// Drops every memoized count (after a write that can change totals).
  void invalidateCounts() => _counts.clear();

  /// Drops only the memoized unfiltered total (no query, filter or ids),
  /// leaving the filtered counts of list pages and Home rows in place.
  void invalidateKindTotal() => _counts.remove(countKey());

  /// Drops the memoized count of one [filter] (no query or ids).
  void invalidateCountFor(Map<String, dynamic>? filter) =>
      _counts.remove(countKey(filter: filter));

  /// Number of memoized counts (tests / diagnostics).
  int get memoizedCountEntries => _counts.length;

  /// Full detail, or `Ok(null)` when no entity has [id].
  Future<Result<D?>> detail(String id) => runRawOperation<D?>(
    client: _client,
    log: log,
    document: _ops.detailDocument,
    operationName: _ops.detailOperationName,
    variables: _ops.detailVariables?.call(id) ?? <String, dynamic>{'id': id},
    map: (Map<String, dynamic> d) => _ops.readDetail(d, media),
  );

  /// Runs one generated single-field write (rating or favorite, E8) and
  /// reads the stored value back with [read]. Callers send it through
  /// `session.mutate` (offline block, late-response drop).
  @protected
  Future<Result<R>> writeField<R>(
    DocumentNode document,
    String operationName,
    Map<String, dynamic> variables,
    R Function(Map<String, dynamic> data) read,
  ) => runRawOperation<R>(
    client: _client,
    log: log,
    document: document,
    operationName: operationName,
    variables: variables,
    mutation: true,
    map: read,
  );

  /// Canonical memo key: map keys sorted at every level so two equal
  /// filters built in different key order share one entry.
  static String countKey({
    String? q,
    Map<String, dynamic>? filter,
    List<String>? ids,
  }) => jsonEncode(
    _canonical(<String, dynamic>{'q': q, 'filter': filter, 'ids': ids}),
  );

  static Object? _canonical(Object? v) {
    if (v is Map) {
      final List<String> keys = v.keys.map((Object? k) => '$k').toList()
        ..sort();
      return <String, Object?>{
        for (final String k in keys) k: _canonical(v[k]),
      };
    }
    if (v is List) return v.map(_canonical).toList();
    return v;
  }
}
