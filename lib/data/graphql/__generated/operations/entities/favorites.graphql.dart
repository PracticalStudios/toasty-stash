import '../../schema/types/filters.graphql.dart';

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Variables$Query$FindFavoritePerformerIds {
  factory Variables$Query$FindFavoritePerformerIds({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => Variables$Query$FindFavoritePerformerIds._({
    if (filter != null) r'filter': filter,
    if (performer_filter != null) r'performer_filter': performer_filter,
  });

  Variables$Query$FindFavoritePerformerIds._(this._$data);

  factory Variables$Query$FindFavoritePerformerIds.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('performer_filter')) {
      final l$performer_filter = data['performer_filter'];
      result$data['performer_filter'] = l$performer_filter == null
          ? null
          : Input$PerformerFilterType.fromJson(
              (l$performer_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$FindFavoritePerformerIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$PerformerFilterType? get performer_filter =>
      (_$data['performer_filter'] as Input$PerformerFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('performer_filter')) {
      final l$performer_filter = performer_filter;
      result$data['performer_filter'] = l$performer_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindFavoritePerformerIds<
    Variables$Query$FindFavoritePerformerIds
  >
  get copyWith =>
      CopyWith$Variables$Query$FindFavoritePerformerIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindFavoritePerformerIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    final l$performer_filter = performer_filter;
    final lOther$performer_filter = other.performer_filter;
    if (_$data.containsKey('performer_filter') !=
        other._$data.containsKey('performer_filter')) {
      return false;
    }
    if (l$performer_filter != lOther$performer_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$performer_filter = performer_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('performer_filter') ? l$performer_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindFavoritePerformerIds<TRes> {
  factory CopyWith$Variables$Query$FindFavoritePerformerIds(
    Variables$Query$FindFavoritePerformerIds instance,
    TRes Function(Variables$Query$FindFavoritePerformerIds) then,
  ) = _CopyWithImpl$Variables$Query$FindFavoritePerformerIds;

  factory CopyWith$Variables$Query$FindFavoritePerformerIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindFavoritePerformerIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  });
}

class _CopyWithImpl$Variables$Query$FindFavoritePerformerIds<TRes>
    implements CopyWith$Variables$Query$FindFavoritePerformerIds<TRes> {
  _CopyWithImpl$Variables$Query$FindFavoritePerformerIds(
    this._instance,
    this._then,
  );

  final Variables$Query$FindFavoritePerformerIds _instance;

  final TRes Function(Variables$Query$FindFavoritePerformerIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? performer_filter = _undefined,
  }) => _then(
    Variables$Query$FindFavoritePerformerIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (performer_filter != _undefined)
        'performer_filter': (performer_filter as Input$PerformerFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindFavoritePerformerIds<TRes>
    implements CopyWith$Variables$Query$FindFavoritePerformerIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FindFavoritePerformerIds(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => _res;
}

class Query$FindFavoritePerformerIds {
  Query$FindFavoritePerformerIds({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$FindFavoritePerformerIds.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoritePerformerIds(
      findPerformers: Query$FindFavoritePerformerIds$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindFavoritePerformerIds$findPerformers findPerformers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformers = findPerformers;
    _resultData['findPerformers'] = l$findPerformers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformers = findPerformers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoritePerformerIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformers = findPerformers;
    final lOther$findPerformers = other.findPerformers;
    if (l$findPerformers != lOther$findPerformers) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoritePerformerIds
    on Query$FindFavoritePerformerIds {
  CopyWith$Query$FindFavoritePerformerIds<Query$FindFavoritePerformerIds>
  get copyWith => CopyWith$Query$FindFavoritePerformerIds(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoritePerformerIds<TRes> {
  factory CopyWith$Query$FindFavoritePerformerIds(
    Query$FindFavoritePerformerIds instance,
    TRes Function(Query$FindFavoritePerformerIds) then,
  ) = _CopyWithImpl$Query$FindFavoritePerformerIds;

  factory CopyWith$Query$FindFavoritePerformerIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFavoritePerformerIds;

  TRes call({
    Query$FindFavoritePerformerIds$findPerformers? findPerformers,
    String? $__typename,
  });
  CopyWith$Query$FindFavoritePerformerIds$findPerformers<TRes>
  get findPerformers;
}

class _CopyWithImpl$Query$FindFavoritePerformerIds<TRes>
    implements CopyWith$Query$FindFavoritePerformerIds<TRes> {
  _CopyWithImpl$Query$FindFavoritePerformerIds(this._instance, this._then);

  final Query$FindFavoritePerformerIds _instance;

  final TRes Function(Query$FindFavoritePerformerIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFavoritePerformerIds(
      findPerformers: findPerformers == _undefined || findPerformers == null
          ? _instance.findPerformers
          : (findPerformers as Query$FindFavoritePerformerIds$findPerformers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindFavoritePerformerIds$findPerformers<TRes>
  get findPerformers {
    final local$findPerformers = _instance.findPerformers;
    return CopyWith$Query$FindFavoritePerformerIds$findPerformers(
      local$findPerformers,
      (e) => call(findPerformers: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindFavoritePerformerIds<TRes>
    implements CopyWith$Query$FindFavoritePerformerIds<TRes> {
  _CopyWithStubImpl$Query$FindFavoritePerformerIds(this._res);

  TRes _res;

  call({
    Query$FindFavoritePerformerIds$findPerformers? findPerformers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindFavoritePerformerIds$findPerformers<TRes>
  get findPerformers =>
      CopyWith$Query$FindFavoritePerformerIds$findPerformers.stub(_res);
}

const documentNodeQueryFindFavoritePerformerIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindFavoritePerformerIds'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'performer_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findPerformers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'performer_filter'),
                value: VariableNode(name: NameNode(value: 'performer_filter')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'performers'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'id'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$FindFavoritePerformerIds _parserFn$Query$FindFavoritePerformerIds(
  Map<String, dynamic> data,
) => Query$FindFavoritePerformerIds.fromJson(data);
typedef OnQueryComplete$Query$FindFavoritePerformerIds =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Query$FindFavoritePerformerIds?,
    );

class Options$Query$FindFavoritePerformerIds
    extends graphql.QueryOptions<Query$FindFavoritePerformerIds> {
  Options$Query$FindFavoritePerformerIds({
    String? operationName,
    Variables$Query$FindFavoritePerformerIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFavoritePerformerIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindFavoritePerformerIds? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null
                     ? null
                     : _parserFn$Query$FindFavoritePerformerIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFindFavoritePerformerIds,
         parserFn: _parserFn$Query$FindFavoritePerformerIds,
       );

  final OnQueryComplete$Query$FindFavoritePerformerIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindFavoritePerformerIds
    extends graphql.WatchQueryOptions<Query$FindFavoritePerformerIds> {
  WatchOptions$Query$FindFavoritePerformerIds({
    String? operationName,
    Variables$Query$FindFavoritePerformerIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFavoritePerformerIds? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindFavoritePerformerIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindFavoritePerformerIds,
       );
}

class FetchMoreOptions$Query$FindFavoritePerformerIds
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindFavoritePerformerIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindFavoritePerformerIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindFavoritePerformerIds,
       );
}

extension ClientExtension$Query$FindFavoritePerformerIds
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindFavoritePerformerIds>>
  query$FindFavoritePerformerIds([
    Options$Query$FindFavoritePerformerIds? options,
  ]) async =>
      await this.query(options ?? Options$Query$FindFavoritePerformerIds());

  graphql.ObservableQuery<Query$FindFavoritePerformerIds>
  watchQuery$FindFavoritePerformerIds([
    WatchOptions$Query$FindFavoritePerformerIds? options,
  ]) =>
      this.watchQuery(options ?? WatchOptions$Query$FindFavoritePerformerIds());

  void writeQuery$FindFavoritePerformerIds({
    required Query$FindFavoritePerformerIds data,
    Variables$Query$FindFavoritePerformerIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindFavoritePerformerIds,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindFavoritePerformerIds? readQuery$FindFavoritePerformerIds({
    Variables$Query$FindFavoritePerformerIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindFavoritePerformerIds,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null
        ? null
        : Query$FindFavoritePerformerIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindFavoritePerformerIds>
useQuery$FindFavoritePerformerIds([
  Options$Query$FindFavoritePerformerIds? options,
]) => graphql_flutter.useQuery(
  options ?? Options$Query$FindFavoritePerformerIds(),
);
graphql.ObservableQuery<Query$FindFavoritePerformerIds>
useWatchQuery$FindFavoritePerformerIds([
  WatchOptions$Query$FindFavoritePerformerIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindFavoritePerformerIds(),
);

class Query$FindFavoritePerformerIds$Widget
    extends graphql_flutter.Query<Query$FindFavoritePerformerIds> {
  Query$FindFavoritePerformerIds$Widget({
    widgets.Key? key,
    Options$Query$FindFavoritePerformerIds? options,
    required graphql_flutter.QueryBuilder<Query$FindFavoritePerformerIds>
    builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindFavoritePerformerIds(),
         builder: builder,
       );
}

class Query$FindFavoritePerformerIds$findPerformers {
  Query$FindFavoritePerformerIds$findPerformers({
    required this.performers,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$FindFavoritePerformerIds$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoritePerformerIds$findPerformers(
      performers: (l$performers as List<dynamic>)
          .map(
            (e) =>
                Query$FindFavoritePerformerIds$findPerformers$performers.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FindFavoritePerformerIds$findPerformers$performers>
  performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoritePerformerIds$findPerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers.length != lOther$performers.length) {
      return false;
    }
    for (int i = 0; i < l$performers.length; i++) {
      final l$performers$entry = l$performers[i];
      final lOther$performers$entry = lOther$performers[i];
      if (l$performers$entry != lOther$performers$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoritePerformerIds$findPerformers
    on Query$FindFavoritePerformerIds$findPerformers {
  CopyWith$Query$FindFavoritePerformerIds$findPerformers<
    Query$FindFavoritePerformerIds$findPerformers
  >
  get copyWith =>
      CopyWith$Query$FindFavoritePerformerIds$findPerformers(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoritePerformerIds$findPerformers<TRes> {
  factory CopyWith$Query$FindFavoritePerformerIds$findPerformers(
    Query$FindFavoritePerformerIds$findPerformers instance,
    TRes Function(Query$FindFavoritePerformerIds$findPerformers) then,
  ) = _CopyWithImpl$Query$FindFavoritePerformerIds$findPerformers;

  factory CopyWith$Query$FindFavoritePerformerIds$findPerformers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FindFavoritePerformerIds$findPerformers;

  TRes call({
    List<Query$FindFavoritePerformerIds$findPerformers$performers>? performers,
    String? $__typename,
  });
  TRes performers(
    Iterable<Query$FindFavoritePerformerIds$findPerformers$performers> Function(
      Iterable<
        CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers<
          Query$FindFavoritePerformerIds$findPerformers$performers
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindFavoritePerformerIds$findPerformers<TRes>
    implements CopyWith$Query$FindFavoritePerformerIds$findPerformers<TRes> {
  _CopyWithImpl$Query$FindFavoritePerformerIds$findPerformers(
    this._instance,
    this._then,
  );

  final Query$FindFavoritePerformerIds$findPerformers _instance;

  final TRes Function(Query$FindFavoritePerformerIds$findPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFavoritePerformerIds$findPerformers(
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers
                as List<
                  Query$FindFavoritePerformerIds$findPerformers$performers
                >),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes performers(
    Iterable<Query$FindFavoritePerformerIds$findPerformers$performers> Function(
      Iterable<
        CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers<
          Query$FindFavoritePerformerIds$findPerformers$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) =>
            CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers(
              e,
              (i) => i,
            ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindFavoritePerformerIds$findPerformers<TRes>
    implements CopyWith$Query$FindFavoritePerformerIds$findPerformers<TRes> {
  _CopyWithStubImpl$Query$FindFavoritePerformerIds$findPerformers(this._res);

  TRes _res;

  call({
    List<Query$FindFavoritePerformerIds$findPerformers$performers>? performers,
    String? $__typename,
  }) => _res;

  performers(_fn) => _res;
}

class Query$FindFavoritePerformerIds$findPerformers$performers {
  Query$FindFavoritePerformerIds$findPerformers$performers({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Query$FindFavoritePerformerIds$findPerformers$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoritePerformerIds$findPerformers$performers(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoritePerformerIds$findPerformers$performers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoritePerformerIds$findPerformers$performers
    on Query$FindFavoritePerformerIds$findPerformers$performers {
  CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers<
    Query$FindFavoritePerformerIds$findPerformers$performers
  >
  get copyWith =>
      CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers<
  TRes
> {
  factory CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers(
    Query$FindFavoritePerformerIds$findPerformers$performers instance,
    TRes Function(Query$FindFavoritePerformerIds$findPerformers$performers)
    then,
  ) = _CopyWithImpl$Query$FindFavoritePerformerIds$findPerformers$performers;

  factory CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FindFavoritePerformerIds$findPerformers$performers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FindFavoritePerformerIds$findPerformers$performers<
  TRes
>
    implements
        CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers<
          TRes
        > {
  _CopyWithImpl$Query$FindFavoritePerformerIds$findPerformers$performers(
    this._instance,
    this._then,
  );

  final Query$FindFavoritePerformerIds$findPerformers$performers _instance;

  final TRes Function(Query$FindFavoritePerformerIds$findPerformers$performers)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindFavoritePerformerIds$findPerformers$performers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FindFavoritePerformerIds$findPerformers$performers<
  TRes
>
    implements
        CopyWith$Query$FindFavoritePerformerIds$findPerformers$performers<
          TRes
        > {
  _CopyWithStubImpl$Query$FindFavoritePerformerIds$findPerformers$performers(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$FindFavoriteStudioIds {
  factory Variables$Query$FindFavoriteStudioIds({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
  }) => Variables$Query$FindFavoriteStudioIds._({
    if (filter != null) r'filter': filter,
    if (studio_filter != null) r'studio_filter': studio_filter,
  });

  Variables$Query$FindFavoriteStudioIds._(this._$data);

  factory Variables$Query$FindFavoriteStudioIds.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('studio_filter')) {
      final l$studio_filter = data['studio_filter'];
      result$data['studio_filter'] = l$studio_filter == null
          ? null
          : Input$StudioFilterType.fromJson(
              (l$studio_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$FindFavoriteStudioIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$StudioFilterType? get studio_filter =>
      (_$data['studio_filter'] as Input$StudioFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('studio_filter')) {
      final l$studio_filter = studio_filter;
      result$data['studio_filter'] = l$studio_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindFavoriteStudioIds<
    Variables$Query$FindFavoriteStudioIds
  >
  get copyWith =>
      CopyWith$Variables$Query$FindFavoriteStudioIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindFavoriteStudioIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    final l$studio_filter = studio_filter;
    final lOther$studio_filter = other.studio_filter;
    if (_$data.containsKey('studio_filter') !=
        other._$data.containsKey('studio_filter')) {
      return false;
    }
    if (l$studio_filter != lOther$studio_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$studio_filter = studio_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('studio_filter') ? l$studio_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindFavoriteStudioIds<TRes> {
  factory CopyWith$Variables$Query$FindFavoriteStudioIds(
    Variables$Query$FindFavoriteStudioIds instance,
    TRes Function(Variables$Query$FindFavoriteStudioIds) then,
  ) = _CopyWithImpl$Variables$Query$FindFavoriteStudioIds;

  factory CopyWith$Variables$Query$FindFavoriteStudioIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindFavoriteStudioIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
  });
}

class _CopyWithImpl$Variables$Query$FindFavoriteStudioIds<TRes>
    implements CopyWith$Variables$Query$FindFavoriteStudioIds<TRes> {
  _CopyWithImpl$Variables$Query$FindFavoriteStudioIds(
    this._instance,
    this._then,
  );

  final Variables$Query$FindFavoriteStudioIds _instance;

  final TRes Function(Variables$Query$FindFavoriteStudioIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? studio_filter = _undefined,
  }) => _then(
    Variables$Query$FindFavoriteStudioIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (studio_filter != _undefined)
        'studio_filter': (studio_filter as Input$StudioFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindFavoriteStudioIds<TRes>
    implements CopyWith$Variables$Query$FindFavoriteStudioIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FindFavoriteStudioIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$StudioFilterType? studio_filter}) =>
      _res;
}

class Query$FindFavoriteStudioIds {
  Query$FindFavoriteStudioIds({
    required this.findStudios,
    this.$__typename = 'Query',
  });

  factory Query$FindFavoriteStudioIds.fromJson(Map<String, dynamic> json) {
    final l$findStudios = json['findStudios'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoriteStudioIds(
      findStudios: Query$FindFavoriteStudioIds$findStudios.fromJson(
        (l$findStudios as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindFavoriteStudioIds$findStudios findStudios;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findStudios = findStudios;
    _resultData['findStudios'] = l$findStudios.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findStudios = findStudios;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findStudios, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoriteStudioIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findStudios = findStudios;
    final lOther$findStudios = other.findStudios;
    if (l$findStudios != lOther$findStudios) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoriteStudioIds
    on Query$FindFavoriteStudioIds {
  CopyWith$Query$FindFavoriteStudioIds<Query$FindFavoriteStudioIds>
  get copyWith => CopyWith$Query$FindFavoriteStudioIds(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoriteStudioIds<TRes> {
  factory CopyWith$Query$FindFavoriteStudioIds(
    Query$FindFavoriteStudioIds instance,
    TRes Function(Query$FindFavoriteStudioIds) then,
  ) = _CopyWithImpl$Query$FindFavoriteStudioIds;

  factory CopyWith$Query$FindFavoriteStudioIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFavoriteStudioIds;

  TRes call({
    Query$FindFavoriteStudioIds$findStudios? findStudios,
    String? $__typename,
  });
  CopyWith$Query$FindFavoriteStudioIds$findStudios<TRes> get findStudios;
}

class _CopyWithImpl$Query$FindFavoriteStudioIds<TRes>
    implements CopyWith$Query$FindFavoriteStudioIds<TRes> {
  _CopyWithImpl$Query$FindFavoriteStudioIds(this._instance, this._then);

  final Query$FindFavoriteStudioIds _instance;

  final TRes Function(Query$FindFavoriteStudioIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudios = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFavoriteStudioIds(
      findStudios: findStudios == _undefined || findStudios == null
          ? _instance.findStudios
          : (findStudios as Query$FindFavoriteStudioIds$findStudios),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindFavoriteStudioIds$findStudios<TRes> get findStudios {
    final local$findStudios = _instance.findStudios;
    return CopyWith$Query$FindFavoriteStudioIds$findStudios(
      local$findStudios,
      (e) => call(findStudios: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindFavoriteStudioIds<TRes>
    implements CopyWith$Query$FindFavoriteStudioIds<TRes> {
  _CopyWithStubImpl$Query$FindFavoriteStudioIds(this._res);

  TRes _res;

  call({
    Query$FindFavoriteStudioIds$findStudios? findStudios,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FindFavoriteStudioIds$findStudios<TRes> get findStudios =>
      CopyWith$Query$FindFavoriteStudioIds$findStudios.stub(_res);
}

const documentNodeQueryFindFavoriteStudioIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindFavoriteStudioIds'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'studio_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'StudioFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findStudios'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'studio_filter'),
                value: VariableNode(name: NameNode(value: 'studio_filter')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'studios'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'id'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$FindFavoriteStudioIds _parserFn$Query$FindFavoriteStudioIds(
  Map<String, dynamic> data,
) => Query$FindFavoriteStudioIds.fromJson(data);
typedef OnQueryComplete$Query$FindFavoriteStudioIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindFavoriteStudioIds?,
);

class Options$Query$FindFavoriteStudioIds
    extends graphql.QueryOptions<Query$FindFavoriteStudioIds> {
  Options$Query$FindFavoriteStudioIds({
    String? operationName,
    Variables$Query$FindFavoriteStudioIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFavoriteStudioIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindFavoriteStudioIds? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null
                     ? null
                     : _parserFn$Query$FindFavoriteStudioIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFindFavoriteStudioIds,
         parserFn: _parserFn$Query$FindFavoriteStudioIds,
       );

  final OnQueryComplete$Query$FindFavoriteStudioIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindFavoriteStudioIds
    extends graphql.WatchQueryOptions<Query$FindFavoriteStudioIds> {
  WatchOptions$Query$FindFavoriteStudioIds({
    String? operationName,
    Variables$Query$FindFavoriteStudioIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFavoriteStudioIds? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindFavoriteStudioIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindFavoriteStudioIds,
       );
}

class FetchMoreOptions$Query$FindFavoriteStudioIds
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindFavoriteStudioIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindFavoriteStudioIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindFavoriteStudioIds,
       );
}

extension ClientExtension$Query$FindFavoriteStudioIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindFavoriteStudioIds>>
  query$FindFavoriteStudioIds([
    Options$Query$FindFavoriteStudioIds? options,
  ]) async =>
      await this.query(options ?? Options$Query$FindFavoriteStudioIds());

  graphql.ObservableQuery<Query$FindFavoriteStudioIds>
  watchQuery$FindFavoriteStudioIds([
    WatchOptions$Query$FindFavoriteStudioIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindFavoriteStudioIds());

  void writeQuery$FindFavoriteStudioIds({
    required Query$FindFavoriteStudioIds data,
    Variables$Query$FindFavoriteStudioIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindFavoriteStudioIds,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindFavoriteStudioIds? readQuery$FindFavoriteStudioIds({
    Variables$Query$FindFavoriteStudioIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindFavoriteStudioIds,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindFavoriteStudioIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindFavoriteStudioIds>
useQuery$FindFavoriteStudioIds([
  Options$Query$FindFavoriteStudioIds? options,
]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindFavoriteStudioIds());
graphql.ObservableQuery<Query$FindFavoriteStudioIds>
useWatchQuery$FindFavoriteStudioIds([
  WatchOptions$Query$FindFavoriteStudioIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindFavoriteStudioIds(),
);

class Query$FindFavoriteStudioIds$Widget
    extends graphql_flutter.Query<Query$FindFavoriteStudioIds> {
  Query$FindFavoriteStudioIds$Widget({
    widgets.Key? key,
    Options$Query$FindFavoriteStudioIds? options,
    required graphql_flutter.QueryBuilder<Query$FindFavoriteStudioIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindFavoriteStudioIds(),
         builder: builder,
       );
}

class Query$FindFavoriteStudioIds$findStudios {
  Query$FindFavoriteStudioIds$findStudios({
    required this.studios,
    this.$__typename = 'FindStudiosResultType',
  });

  factory Query$FindFavoriteStudioIds$findStudios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$studios = json['studios'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoriteStudioIds$findStudios(
      studios: (l$studios as List<dynamic>)
          .map(
            (e) => Query$FindFavoriteStudioIds$findStudios$studios.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FindFavoriteStudioIds$findStudios$studios> studios;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studios = studios;
    _resultData['studios'] = l$studios.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studios = studios;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$studios.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoriteStudioIds$findStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studios = studios;
    final lOther$studios = other.studios;
    if (l$studios.length != lOther$studios.length) {
      return false;
    }
    for (int i = 0; i < l$studios.length; i++) {
      final l$studios$entry = l$studios[i];
      final lOther$studios$entry = lOther$studios[i];
      if (l$studios$entry != lOther$studios$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoriteStudioIds$findStudios
    on Query$FindFavoriteStudioIds$findStudios {
  CopyWith$Query$FindFavoriteStudioIds$findStudios<
    Query$FindFavoriteStudioIds$findStudios
  >
  get copyWith =>
      CopyWith$Query$FindFavoriteStudioIds$findStudios(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoriteStudioIds$findStudios<TRes> {
  factory CopyWith$Query$FindFavoriteStudioIds$findStudios(
    Query$FindFavoriteStudioIds$findStudios instance,
    TRes Function(Query$FindFavoriteStudioIds$findStudios) then,
  ) = _CopyWithImpl$Query$FindFavoriteStudioIds$findStudios;

  factory CopyWith$Query$FindFavoriteStudioIds$findStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFavoriteStudioIds$findStudios;

  TRes call({
    List<Query$FindFavoriteStudioIds$findStudios$studios>? studios,
    String? $__typename,
  });
  TRes studios(
    Iterable<Query$FindFavoriteStudioIds$findStudios$studios> Function(
      Iterable<
        CopyWith$Query$FindFavoriteStudioIds$findStudios$studios<
          Query$FindFavoriteStudioIds$findStudios$studios
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindFavoriteStudioIds$findStudios<TRes>
    implements CopyWith$Query$FindFavoriteStudioIds$findStudios<TRes> {
  _CopyWithImpl$Query$FindFavoriteStudioIds$findStudios(
    this._instance,
    this._then,
  );

  final Query$FindFavoriteStudioIds$findStudios _instance;

  final TRes Function(Query$FindFavoriteStudioIds$findStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? studios = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindFavoriteStudioIds$findStudios(
          studios: studios == _undefined || studios == null
              ? _instance.studios
              : (studios
                    as List<Query$FindFavoriteStudioIds$findStudios$studios>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes studios(
    Iterable<Query$FindFavoriteStudioIds$findStudios$studios> Function(
      Iterable<
        CopyWith$Query$FindFavoriteStudioIds$findStudios$studios<
          Query$FindFavoriteStudioIds$findStudios$studios
        >
      >,
    )
    _fn,
  ) => call(
    studios: _fn(
      _instance.studios.map(
        (e) => CopyWith$Query$FindFavoriteStudioIds$findStudios$studios(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindFavoriteStudioIds$findStudios<TRes>
    implements CopyWith$Query$FindFavoriteStudioIds$findStudios<TRes> {
  _CopyWithStubImpl$Query$FindFavoriteStudioIds$findStudios(this._res);

  TRes _res;

  call({
    List<Query$FindFavoriteStudioIds$findStudios$studios>? studios,
    String? $__typename,
  }) => _res;

  studios(_fn) => _res;
}

class Query$FindFavoriteStudioIds$findStudios$studios {
  Query$FindFavoriteStudioIds$findStudios$studios({
    required this.id,
    this.$__typename = 'Studio',
  });

  factory Query$FindFavoriteStudioIds$findStudios$studios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoriteStudioIds$findStudios$studios(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoriteStudioIds$findStudios$studios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoriteStudioIds$findStudios$studios
    on Query$FindFavoriteStudioIds$findStudios$studios {
  CopyWith$Query$FindFavoriteStudioIds$findStudios$studios<
    Query$FindFavoriteStudioIds$findStudios$studios
  >
  get copyWith =>
      CopyWith$Query$FindFavoriteStudioIds$findStudios$studios(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoriteStudioIds$findStudios$studios<TRes> {
  factory CopyWith$Query$FindFavoriteStudioIds$findStudios$studios(
    Query$FindFavoriteStudioIds$findStudios$studios instance,
    TRes Function(Query$FindFavoriteStudioIds$findStudios$studios) then,
  ) = _CopyWithImpl$Query$FindFavoriteStudioIds$findStudios$studios;

  factory CopyWith$Query$FindFavoriteStudioIds$findStudios$studios.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FindFavoriteStudioIds$findStudios$studios;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FindFavoriteStudioIds$findStudios$studios<TRes>
    implements CopyWith$Query$FindFavoriteStudioIds$findStudios$studios<TRes> {
  _CopyWithImpl$Query$FindFavoriteStudioIds$findStudios$studios(
    this._instance,
    this._then,
  );

  final Query$FindFavoriteStudioIds$findStudios$studios _instance;

  final TRes Function(Query$FindFavoriteStudioIds$findStudios$studios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindFavoriteStudioIds$findStudios$studios(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FindFavoriteStudioIds$findStudios$studios<TRes>
    implements CopyWith$Query$FindFavoriteStudioIds$findStudios$studios<TRes> {
  _CopyWithStubImpl$Query$FindFavoriteStudioIds$findStudios$studios(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$FindFavoriteTagIds {
  factory Variables$Query$FindFavoriteTagIds({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
  }) => Variables$Query$FindFavoriteTagIds._({
    if (filter != null) r'filter': filter,
    if (tag_filter != null) r'tag_filter': tag_filter,
  });

  Variables$Query$FindFavoriteTagIds._(this._$data);

  factory Variables$Query$FindFavoriteTagIds.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('tag_filter')) {
      final l$tag_filter = data['tag_filter'];
      result$data['tag_filter'] = l$tag_filter == null
          ? null
          : Input$TagFilterType.fromJson(
              (l$tag_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$FindFavoriteTagIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$TagFilterType? get tag_filter =>
      (_$data['tag_filter'] as Input$TagFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('tag_filter')) {
      final l$tag_filter = tag_filter;
      result$data['tag_filter'] = l$tag_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindFavoriteTagIds<
    Variables$Query$FindFavoriteTagIds
  >
  get copyWith => CopyWith$Variables$Query$FindFavoriteTagIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindFavoriteTagIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    final l$tag_filter = tag_filter;
    final lOther$tag_filter = other.tag_filter;
    if (_$data.containsKey('tag_filter') !=
        other._$data.containsKey('tag_filter')) {
      return false;
    }
    if (l$tag_filter != lOther$tag_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$tag_filter = tag_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('tag_filter') ? l$tag_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindFavoriteTagIds<TRes> {
  factory CopyWith$Variables$Query$FindFavoriteTagIds(
    Variables$Query$FindFavoriteTagIds instance,
    TRes Function(Variables$Query$FindFavoriteTagIds) then,
  ) = _CopyWithImpl$Variables$Query$FindFavoriteTagIds;

  factory CopyWith$Variables$Query$FindFavoriteTagIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindFavoriteTagIds;

  TRes call({Input$FindFilterType? filter, Input$TagFilterType? tag_filter});
}

class _CopyWithImpl$Variables$Query$FindFavoriteTagIds<TRes>
    implements CopyWith$Variables$Query$FindFavoriteTagIds<TRes> {
  _CopyWithImpl$Variables$Query$FindFavoriteTagIds(this._instance, this._then);

  final Variables$Query$FindFavoriteTagIds _instance;

  final TRes Function(Variables$Query$FindFavoriteTagIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? tag_filter = _undefined}) =>
      _then(
        Variables$Query$FindFavoriteTagIds._({
          ..._instance._$data,
          if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
          if (tag_filter != _undefined)
            'tag_filter': (tag_filter as Input$TagFilterType?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$FindFavoriteTagIds<TRes>
    implements CopyWith$Variables$Query$FindFavoriteTagIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FindFavoriteTagIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$TagFilterType? tag_filter}) => _res;
}

class Query$FindFavoriteTagIds {
  Query$FindFavoriteTagIds({
    required this.findTags,
    this.$__typename = 'Query',
  });

  factory Query$FindFavoriteTagIds.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoriteTagIds(
      findTags: Query$FindFavoriteTagIds$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindFavoriteTagIds$findTags findTags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findTags = findTags;
    _resultData['findTags'] = l$findTags.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findTags = findTags;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findTags, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoriteTagIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findTags = findTags;
    final lOther$findTags = other.findTags;
    if (l$findTags != lOther$findTags) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoriteTagIds
    on Query$FindFavoriteTagIds {
  CopyWith$Query$FindFavoriteTagIds<Query$FindFavoriteTagIds> get copyWith =>
      CopyWith$Query$FindFavoriteTagIds(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoriteTagIds<TRes> {
  factory CopyWith$Query$FindFavoriteTagIds(
    Query$FindFavoriteTagIds instance,
    TRes Function(Query$FindFavoriteTagIds) then,
  ) = _CopyWithImpl$Query$FindFavoriteTagIds;

  factory CopyWith$Query$FindFavoriteTagIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFavoriteTagIds;

  TRes call({Query$FindFavoriteTagIds$findTags? findTags, String? $__typename});
  CopyWith$Query$FindFavoriteTagIds$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$FindFavoriteTagIds<TRes>
    implements CopyWith$Query$FindFavoriteTagIds<TRes> {
  _CopyWithImpl$Query$FindFavoriteTagIds(this._instance, this._then);

  final Query$FindFavoriteTagIds _instance;

  final TRes Function(Query$FindFavoriteTagIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFavoriteTagIds(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$FindFavoriteTagIds$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindFavoriteTagIds$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$FindFavoriteTagIds$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindFavoriteTagIds<TRes>
    implements CopyWith$Query$FindFavoriteTagIds<TRes> {
  _CopyWithStubImpl$Query$FindFavoriteTagIds(this._res);

  TRes _res;

  call({Query$FindFavoriteTagIds$findTags? findTags, String? $__typename}) =>
      _res;

  CopyWith$Query$FindFavoriteTagIds$findTags<TRes> get findTags =>
      CopyWith$Query$FindFavoriteTagIds$findTags.stub(_res);
}

const documentNodeQueryFindFavoriteTagIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindFavoriteTagIds'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'tag_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findTags'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'tag_filter'),
                value: VariableNode(name: NameNode(value: 'tag_filter')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'tags'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'id'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$FindFavoriteTagIds _parserFn$Query$FindFavoriteTagIds(
  Map<String, dynamic> data,
) => Query$FindFavoriteTagIds.fromJson(data);
typedef OnQueryComplete$Query$FindFavoriteTagIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindFavoriteTagIds?,
);

class Options$Query$FindFavoriteTagIds
    extends graphql.QueryOptions<Query$FindFavoriteTagIds> {
  Options$Query$FindFavoriteTagIds({
    String? operationName,
    Variables$Query$FindFavoriteTagIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFavoriteTagIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindFavoriteTagIds? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$FindFavoriteTagIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFindFavoriteTagIds,
         parserFn: _parserFn$Query$FindFavoriteTagIds,
       );

  final OnQueryComplete$Query$FindFavoriteTagIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindFavoriteTagIds
    extends graphql.WatchQueryOptions<Query$FindFavoriteTagIds> {
  WatchOptions$Query$FindFavoriteTagIds({
    String? operationName,
    Variables$Query$FindFavoriteTagIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFavoriteTagIds? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindFavoriteTagIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindFavoriteTagIds,
       );
}

class FetchMoreOptions$Query$FindFavoriteTagIds
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindFavoriteTagIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindFavoriteTagIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindFavoriteTagIds,
       );
}

extension ClientExtension$Query$FindFavoriteTagIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindFavoriteTagIds>>
  query$FindFavoriteTagIds([Options$Query$FindFavoriteTagIds? options]) async =>
      await this.query(options ?? Options$Query$FindFavoriteTagIds());

  graphql.ObservableQuery<Query$FindFavoriteTagIds>
  watchQuery$FindFavoriteTagIds([
    WatchOptions$Query$FindFavoriteTagIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindFavoriteTagIds());

  void writeQuery$FindFavoriteTagIds({
    required Query$FindFavoriteTagIds data,
    Variables$Query$FindFavoriteTagIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFindFavoriteTagIds,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindFavoriteTagIds? readQuery$FindFavoriteTagIds({
    Variables$Query$FindFavoriteTagIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFindFavoriteTagIds,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindFavoriteTagIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindFavoriteTagIds>
useQuery$FindFavoriteTagIds([Options$Query$FindFavoriteTagIds? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FindFavoriteTagIds());
graphql.ObservableQuery<Query$FindFavoriteTagIds>
useWatchQuery$FindFavoriteTagIds([
  WatchOptions$Query$FindFavoriteTagIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FindFavoriteTagIds(),
);

class Query$FindFavoriteTagIds$Widget
    extends graphql_flutter.Query<Query$FindFavoriteTagIds> {
  Query$FindFavoriteTagIds$Widget({
    widgets.Key? key,
    Options$Query$FindFavoriteTagIds? options,
    required graphql_flutter.QueryBuilder<Query$FindFavoriteTagIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindFavoriteTagIds(),
         builder: builder,
       );
}

class Query$FindFavoriteTagIds$findTags {
  Query$FindFavoriteTagIds$findTags({
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$FindFavoriteTagIds$findTags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoriteTagIds$findTags(
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$FindFavoriteTagIds$findTags$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FindFavoriteTagIds$findTags$tags> tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoriteTagIds$findTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags.length != lOther$tags.length) {
      return false;
    }
    for (int i = 0; i < l$tags.length; i++) {
      final l$tags$entry = l$tags[i];
      final lOther$tags$entry = lOther$tags[i];
      if (l$tags$entry != lOther$tags$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoriteTagIds$findTags
    on Query$FindFavoriteTagIds$findTags {
  CopyWith$Query$FindFavoriteTagIds$findTags<Query$FindFavoriteTagIds$findTags>
  get copyWith => CopyWith$Query$FindFavoriteTagIds$findTags(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoriteTagIds$findTags<TRes> {
  factory CopyWith$Query$FindFavoriteTagIds$findTags(
    Query$FindFavoriteTagIds$findTags instance,
    TRes Function(Query$FindFavoriteTagIds$findTags) then,
  ) = _CopyWithImpl$Query$FindFavoriteTagIds$findTags;

  factory CopyWith$Query$FindFavoriteTagIds$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFavoriteTagIds$findTags;

  TRes call({
    List<Query$FindFavoriteTagIds$findTags$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Query$FindFavoriteTagIds$findTags$tags> Function(
      Iterable<
        CopyWith$Query$FindFavoriteTagIds$findTags$tags<
          Query$FindFavoriteTagIds$findTags$tags
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindFavoriteTagIds$findTags<TRes>
    implements CopyWith$Query$FindFavoriteTagIds$findTags<TRes> {
  _CopyWithImpl$Query$FindFavoriteTagIds$findTags(this._instance, this._then);

  final Query$FindFavoriteTagIds$findTags _instance;

  final TRes Function(Query$FindFavoriteTagIds$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tags = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindFavoriteTagIds$findTags(
          tags: tags == _undefined || tags == null
              ? _instance.tags
              : (tags as List<Query$FindFavoriteTagIds$findTags$tags>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes tags(
    Iterable<Query$FindFavoriteTagIds$findTags$tags> Function(
      Iterable<
        CopyWith$Query$FindFavoriteTagIds$findTags$tags<
          Query$FindFavoriteTagIds$findTags$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$FindFavoriteTagIds$findTags$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindFavoriteTagIds$findTags<TRes>
    implements CopyWith$Query$FindFavoriteTagIds$findTags<TRes> {
  _CopyWithStubImpl$Query$FindFavoriteTagIds$findTags(this._res);

  TRes _res;

  call({
    List<Query$FindFavoriteTagIds$findTags$tags>? tags,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;
}

class Query$FindFavoriteTagIds$findTags$tags {
  Query$FindFavoriteTagIds$findTags$tags({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Query$FindFavoriteTagIds$findTags$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FindFavoriteTagIds$findTags$tags(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFavoriteTagIds$findTags$tags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$FindFavoriteTagIds$findTags$tags
    on Query$FindFavoriteTagIds$findTags$tags {
  CopyWith$Query$FindFavoriteTagIds$findTags$tags<
    Query$FindFavoriteTagIds$findTags$tags
  >
  get copyWith =>
      CopyWith$Query$FindFavoriteTagIds$findTags$tags(this, (i) => i);
}

abstract class CopyWith$Query$FindFavoriteTagIds$findTags$tags<TRes> {
  factory CopyWith$Query$FindFavoriteTagIds$findTags$tags(
    Query$FindFavoriteTagIds$findTags$tags instance,
    TRes Function(Query$FindFavoriteTagIds$findTags$tags) then,
  ) = _CopyWithImpl$Query$FindFavoriteTagIds$findTags$tags;

  factory CopyWith$Query$FindFavoriteTagIds$findTags$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFavoriteTagIds$findTags$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FindFavoriteTagIds$findTags$tags<TRes>
    implements CopyWith$Query$FindFavoriteTagIds$findTags$tags<TRes> {
  _CopyWithImpl$Query$FindFavoriteTagIds$findTags$tags(
    this._instance,
    this._then,
  );

  final Query$FindFavoriteTagIds$findTags$tags _instance;

  final TRes Function(Query$FindFavoriteTagIds$findTags$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FindFavoriteTagIds$findTags$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FindFavoriteTagIds$findTags$tags<TRes>
    implements CopyWith$Query$FindFavoriteTagIds$findTags$tags<TRes> {
  _CopyWithStubImpl$Query$FindFavoriteTagIds$findTags$tags(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}
